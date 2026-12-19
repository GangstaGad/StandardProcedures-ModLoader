extends Button

signal color_changed(color: Color)

var color: Color = Color.WHITE:
	set(value):
		color = value
		_refresh_color()

var picker_title: String = "Color"
var _picker_layer: CanvasLayer = null

func _ready() -> void:
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	custom_minimum_size = Vector2(96.0, 32.0)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pressed.connect(_on_pressed)
	_refresh_color()

func _refresh_color() -> void:
	if !is_inside_tree():
		return
	var normal: StyleBoxFlat = StyleBoxFlat.new()
	normal.bg_color = color
	normal.border_color = Color(0.85, 0.85, 0.85, 1.0)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(4)
	var hover: StyleBoxFlat = normal.duplicate()
	hover.border_color = Color(1.0, 1.0, 1.0, 1.0)
	hover.set_border_width_all(3)
	var pressed_style: StyleBoxFlat = normal.duplicate()
	pressed_style.border_color = Color(0.65, 0.9, 1.0, 1.0)
	pressed_style.set_border_width_all(3)
	add_theme_stylebox_override("normal", normal)
	add_theme_stylebox_override("hover", hover)
	add_theme_stylebox_override("pressed", pressed_style)
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	text = ""

func _on_pressed() -> void:
	if is_instance_valid(_picker_layer):
		return
	var picker_script: Script = load("res://rgb_mod/ps_color_picker.gd")
	if picker_script == null:
		return
	var picker = picker_script.new()
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 1000
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	_picker_layer = layer
	get_tree().root.add_child(layer)
	layer.add_child(picker)
	picker.setup(color, picker_title, layer, func(new_color: Color):
		color = new_color
		color_changed.emit(new_color)
	)
