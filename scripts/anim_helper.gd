class_name AnimHelper
extends RefCounted

static var _cache: Dictionary = {}

static var _V5_WALK4_MAP: Dictionary = {
	"survivor_walk": ["res://assets/sprites/hero_base_walk4.png", "res://assets/sprites/hero_base.png"],
	"survivor_bio_walk": ["res://assets/sprites/hero_bio_walk4.png", "res://assets/sprites/hero_bio.png"],
	"survivor_demo_walk": ["res://assets/sprites/hero_demo_walk4.png", "res://assets/sprites/hero_demo.png"],
	"survivor_mech_walk": ["res://assets/sprites/hero_mech_walk4.png", "res://assets/sprites/hero_mech.png"],
	"survivor_phantom_walk": ["res://assets/sprites/hero_phantom_walk4.png", "res://assets/sprites/hero_phantom.png"],
	"survivor_infected_walk": ["res://assets/sprites/hero_infected_walk4.png", "res://assets/sprites/hero_infected.png"],
	"zombie_walker_walk": ["res://assets/sprites/z_walker_walk4.png", "res://assets/sprites/z_walker.png"],
	"monster_ghoul_walk": ["res://assets/sprites/z_runner_walk4.png", "res://assets/sprites/z_runner.png"],
	"monster_spitter_walk": ["res://assets/sprites/z_spitter_walk4.png", "res://assets/sprites/z_spitter.png"],
	"monster_bloater_walk": ["res://assets/sprites/z_bloater_walk4.png", "res://assets/sprites/z_bloater.png"],
	"monster_licker_walk": ["res://assets/sprites/z_stalker_walk4.png", "res://assets/sprites/z_stalker.png"],
	"monster_radbrute_walk": ["res://assets/sprites/z_brute_walk4.png", "res://assets/sprites/z_brute.png"],
	"monster_hunter_walk": ["res://assets/sprites/z_shield_walk4.png", "res://assets/sprites/z_shield.png"],
	"boss_tyrant_walk": ["res://assets/sprites/z_boss_tyrant_walk4.png", "res://assets/sprites/z_boss_tyrant.png"],
	"boss_amalgam_walk": ["res://assets/sprites/z_boss_hive_walk4.png", "res://assets/sprites/z_boss_hive.png"],
}

static func get_character_frames(walk_path: String, idle_path: String, walk_fps: float = 9.0) -> SpriteFrames:
	var key: String = "%s|%s|%.1f" % [walk_path, idle_path, walk_fps]
	if _cache.has(key):
		return _cache[key] as SpriteFrames

	var stem: String = walk_path.get_file().get_basename()
	var pair: Array = _V5_WALK4_MAP.get(stem, [walk_path, idle_path]) as Array
	var w_tex: Texture2D = load(str(pair[0])) as Texture2D
	var i_tex: Texture2D = load(str(pair[1])) as Texture2D

	var sf: SpriteFrames = SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")

	sf.add_animation(&"walk")
	sf.set_animation_loop(&"walk", true)
	sf.set_animation_speed(&"walk", clampf(walk_fps * 0.72, 6.0, 11.0))
	if w_tex != null:
		var fw: float = float(w_tex.get_width()) / 4.0
		var fh: float = float(w_tex.get_height())
		for i: int in range(4):
			var at: AtlasTexture = AtlasTexture.new()
			at.atlas = w_tex
			at.region = Rect2(float(i) * fw, 0.0, fw, fh)
			sf.add_frame(&"walk", at)

	sf.add_animation(&"idle")
	sf.set_animation_loop(&"idle", true)
	sf.set_animation_speed(&"idle", 4.0)
	if i_tex != null:
		sf.add_frame(&"idle", i_tex)
	elif w_tex != null:
		var at0: AtlasTexture = AtlasTexture.new()
		at0.atlas = w_tex
		at0.region = Rect2(0.0, 0.0, float(w_tex.get_width()) / 4.0, float(w_tex.get_height()))
		sf.add_frame(&"idle", at0)

	_cache[key] = sf
	return sf
