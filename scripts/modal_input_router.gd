class_name ModalInputRouter
extends Node

var main_ref: Node = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _unhandled_input(event: InputEvent) -> void:
	if is_instance_valid(main_ref) and main_ref.has_method("handle_global_unhandled_input"):
		main_ref.call("handle_global_unhandled_input", event)
