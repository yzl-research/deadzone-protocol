extends Node

var _passed: int = 0
var _failed: int = 0

func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("[V25 AUDIT FAIL] " + msg)

func _find_button(root: Node, target_text: String) -> Button:
	if root is Button and (root as Button).text == target_text:
		return root as Button
	for c: Node in root.get_children():
		var found: Button = _find_button(c, target_text)
		if found != null:
			return found
	return null

func _find_slot_button(root: Node, title_text: String) -> Button:
	if root is Button:
		for sub: Node in root.find_children("*", "Label", true, false):
			if (sub as Label).text == title_text:
				return root as Button
	for c: Node in root.get_children():
		var found: Button = _find_slot_button(c, title_text)
		if found != null:
			return found
	return null

func _ready() -> void:
	call_deferred("_run_all")

func _run_all() -> void:
	var orig_weapons: Array = SaveManager.owned_weapons.duplicate()
	var orig_pets: Array = SaveManager.owned_pets.duplicate()
	var orig_eq_w: String = SaveManager.equipped_weapon
	var orig_eq_p: String = SaveManager.equipped_pet
	var orig_coins: int = SaveManager.scrap_coins

	var main_sc: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var main_n: Node = main_sc.instantiate()
	get_tree().root.add_child(main_n)
	await get_tree().process_frame
	await get_tree().process_frame

	var vp_w: float = get_viewport().get_visible_rect().size.x

	# 1. Bottom dock button renamed from "军械" -> "商城"
	var shop_btn: Button = _find_button(main_n._menu_dock, "商城")
	var old_btn: Button = _find_button(main_n._menu_dock, "军械")
	_check(shop_btn != null, "Bottom dock button is renamed to '商城'")
	_check(old_btn == null, "Old '军械' button text is removed from bottom dock")
	if shop_btn != null:
		shop_btn.pressed.emit()
		await get_tree().process_frame
		_check(main_n._pet_shop_overlay.visible, "'商城' button opens combined shop overlay")
		main_n._pet_shop_overlay.visible = false

	# 2. Empty Weapon Warehouse via gear slot
	SaveManager.owned_weapons.clear()
	SaveManager.equipped_weapon = ""
	main_n._refresh_talent_menu()
	await get_tree().process_frame
	var wpn_slot: Button = _find_slot_button(main_n._talent_grid, "武器")
	_check(wpn_slot != null, "Found '武器' gear slot button")
	if wpn_slot != null:
		wpn_slot.pressed.emit()
		await get_tree().process_frame
	_check(main_n._warehouse_overlay.visible and main_n._warehouse_tab == "weapons", "'武器' slot opens weapon warehouse")
	_check(main_n._warehouse_title_lbl.text == "我的武器仓库", "Weapon warehouse title is '我的武器仓库'")
	_check(main_n._warehouse_box.find_child("WarehouseEmptyState", true, false) != null, "Empty weapon warehouse shows empty state card")
	var go_wpn: Button = main_n._warehouse_box.find_child("WarehouseGoShopBtn", true, false) as Button
	_check(go_wpn != null and go_wpn.custom_minimum_size.y >= 42.0, "Weapon warehouse has '前往商城' button >= 42px")
	if go_wpn != null:
		go_wpn.pressed.emit()
		await get_tree().process_frame
		_check(not main_n._warehouse_overlay.visible, "'前往商城' closes weapon warehouse")
		_check(main_n._pet_shop_overlay.visible and main_n._shop_main_tab == "weapons", "'前往商城' jumps to shop weapons tab")
		main_n._pet_shop_overlay.visible = false

	# 3. Non-empty Weapon Warehouse
	var wdefs: Array[Dictionary] = ArmoryWeaponSystem.get_weapon_defs()
	var test_wid: String = str(wdefs[0]["id"])
	SaveManager.owned_weapons = [test_wid]
	SaveManager.equipped_weapon = test_wid
	SaveManager.scrap_coins = 50000
	main_n._open_warehouse_modal("weapons")
	await get_tree().process_frame
	await get_tree().process_frame
	_check(main_n._warehouse_box.find_child("WarehouseEmptyState", true, false) == null, "Non-empty weapon warehouse hides empty state")
	var wh_cards: int = 0
	for c: Node in main_n._warehouse_box.get_children():
		if c is PanelContainer:
			wh_cards += 1
			var r: Rect2 = (c as Control).get_global_rect()
			_check(r.end.x <= vp_w + 2.0, "Weapon warehouse card fits within viewport width")
	_check(wh_cards == 1, "Weapon warehouse shows ONLY owned weapon count (got %d)" % wh_cards)
	main_n._warehouse_overlay.visible = false

	# 4. Empty Pet Warehouse via gear slot
	SaveManager.owned_pets.clear()
	SaveManager.equipped_pet = ""
	main_n._refresh_talent_menu()
	await get_tree().process_frame
	var pet_slot: Button = _find_slot_button(main_n._talent_grid, "宠物")
	_check(pet_slot != null, "Found '宠物' gear slot button")
	if pet_slot != null:
		pet_slot.pressed.emit()
		await get_tree().process_frame
	_check(main_n._warehouse_overlay.visible and main_n._warehouse_tab == "pets", "'宠物' slot opens pet warehouse")
	_check(main_n._warehouse_title_lbl.text == "我的宠物仓库", "Pet warehouse title is '我的宠物仓库'")
	_check(main_n._warehouse_box.find_child("WarehouseEmptyState", true, false) != null, "Empty pet warehouse shows empty state card")
	var go_pet: Button = main_n._warehouse_box.find_child("WarehouseGoShopBtn", true, false) as Button
	_check(go_pet != null and go_pet.custom_minimum_size.y >= 42.0, "Pet warehouse has '前往商城' button >= 42px")
	if go_pet != null:
		go_pet.pressed.emit()
		await get_tree().process_frame
		_check(not main_n._warehouse_overlay.visible, "'前往商城' closes pet warehouse")
		_check(main_n._pet_shop_overlay.visible and main_n._shop_main_tab == "pets", "'前往商城' jumps to shop pets tab")
		main_n._pet_shop_overlay.visible = false

	# 5. Non-empty Pet Warehouse
	var pdefs: Array[Dictionary] = PetSystem.get_pet_defs()
	var test_pid: String = str(pdefs[0]["id"])
	SaveManager.owned_pets = [test_pid]
	SaveManager.equipped_pet = test_pid
	main_n._open_warehouse_modal("pets")
	await get_tree().process_frame
	await get_tree().process_frame
	var pet_cards: int = 0
	for c: Node in main_n._warehouse_box.get_children():
		if c is PanelContainer:
			pet_cards += 1
			var r: Rect2 = (c as Control).get_global_rect()
			_check(r.end.x <= vp_w + 2.0, "Pet warehouse card fits within viewport width")
	_check(pet_cards == 1, "Pet warehouse shows ONLY owned pet count (got %d)" % pet_cards)
	main_n._warehouse_overlay.visible = false

	# 6. Chip slot still opens chip modal
	var chip_slot: Button = _find_slot_button(main_n._talent_grid, "芯片")
	_check(chip_slot != null, "Found '芯片' gear slot button")
	if chip_slot != null:
		chip_slot.pressed.emit()
		await get_tree().process_frame
		_check(main_n._chip_modal_overlay.visible, "'芯片' slot still opens random chip 3-pick modal")
		main_n._chip_modal_overlay.visible = false

	# 7. Backward compat: _open_pet_shop_modal() still exists
	main_n._open_pet_shop_modal()
	await get_tree().process_frame
	_check(main_n._pet_shop_overlay.visible and main_n._shop_main_tab == "pets", "_open_pet_shop_modal() remains compatible")
	main_n._pet_shop_overlay.visible = false

	# Restore save state
	SaveManager.owned_weapons = orig_weapons
	SaveManager.owned_pets = orig_pets
	SaveManager.equipped_weapon = orig_eq_w
	SaveManager.equipped_pet = orig_eq_p
	SaveManager.scrap_coins = orig_coins

	print("[V25 AUDIT] passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)
