extends Control

var _backdrop: ColorRect = null
var _panel: Panel = null
var _title_label: Label = null
var _close_button: Button = null
var _color_picker: ColorPicker = null
var _layer: CanvasLayer = null
var _on_changed: Callable = Callable()
var _closing: bool = false

func _ready() -> void:
	set_process(true)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP

	_backdrop = ColorRect.new()
	_backdrop.color = Color(0.0, 0.0, 0.0, 0.58)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_backdrop.gui_input.connect(_on_backdrop_input)
	add_child(_backdrop)

	_panel = Panel.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var panel_style: StyleBoxFlat = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.145, 0.145, 0.155, 0.99)
	panel_style.border_color = Color(0.36, 0.36, 0.40, 1.0)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(8)
	panel_style.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	panel_style.shadow_size = 12
	_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(_panel)

	_close_button = Button.new()
	_close_button.text = "X"
	_close_button.focus_mode = Control.FOCUS_NONE
	_close_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var close_normal: StyleBoxFlat = StyleBoxFlat.new()
	close_normal.bg_color = Color(0.78, 0.16, 0.14, 1.0)
	close_normal.border_color = Color(1.0, 0.45, 0.40, 1.0)
	close_normal.set_border_width_all(1)
	close_normal.set_corner_radius_all(4)
	var close_hover: StyleBoxFlat = close_normal.duplicate()
	close_hover.bg_color = Color(0.92, 0.22, 0.18, 1.0)
	close_hover.border_color = Color(1.0, 0.75, 0.70, 1.0)
	var close_pressed: StyleBoxFlat = close_normal.duplicate()
	close_pressed.bg_color = Color(0.58, 0.10, 0.09, 1.0)
	_close_button.add_theme_stylebox_override("normal", close_normal)
	_close_button.add_theme_stylebox_override("hover", close_hover)
	_close_button.add_theme_stylebox_override("pressed", close_pressed)
	_close_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_close_button.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	_close_button.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
	_close_button.add_theme_color_override("font_pressed_color", Color(1.0, 1.0, 1.0, 1.0))
	_close_button.pressed.connect(_close)
	_panel.add_child(_close_button)

	_title_label = Label.new()
	_title_label.text = "Color picker"
	_title_label.add_theme_color_override("font_color", Color(0.93, 0.93, 0.95, 1.0))
	_title_label.add_theme_font_size_override("font_size", 20)
	_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_panel.add_child(_title_label)

	_color_picker = ColorPicker.new()
	_color_picker.edit_alpha = false
	_color_picker.presets_visible = false
	_color_picker.color_changed.connect(_on_color_changed)
	_panel.add_child(_color_picker)

	get_viewport().size_changed.connect(_layout)
	_layout()

func setup(initial_color: Color, title_text: String, layer: CanvasLayer, on_changed: Callable) -> void:
	_layer = layer
	_on_changed = on_changed
	if _title_label:
		_title_label.text = title_text
	if _color_picker:
		_color_picker.set_block_signals(true)
		_color_picker.color = initial_color
		_color_picker.set_block_signals(false)

func _layout() -> void:
	if !is_inside_tree():
		return
	var viewport_size: Vector2 = get_viewport_rect().size
	position = Vector2.ZERO
	size = viewport_size
	if _backdrop:
		_backdrop.position = Vector2.ZERO
		_backdrop.size = viewport_size
	var panel_size: Vector2 = Vector2(700.0, 500.0)
	if viewport_size.x < panel_size.x + 24.0:
		panel_size.x = maxf(360.0, viewport_size.x - 24.0)
	if viewport_size.y < panel_size.y + 24.0:
		panel_size.y = maxf(300.0, viewport_size.y - 24.0)
	if _panel:
		_panel.size = panel_size
		_panel.position = ((viewport_size - panel_size) * 0.5).floor()
	if _close_button:
		_close_button.position = Vector2(12.0, 10.0)
		_close_button.size = Vector2(34.0, 34.0)
	if _title_label:
		_title_label.position = Vector2(58.0, 10.0)
		_title_label.size = Vector2(panel_size.x - 74.0, 34.0)
	if _color_picker:
		_color_picker.position = Vector2(16.0, 54.0)
		_color_picker.size = Vector2(panel_size.x - 32.0, panel_size.y - 70.0)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and !event.echo and event.keycode == KEY_ESCAPE:
		_close()
		get_viewport().set_input_as_handled()

func _on_backdrop_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_close()

func _on_color_changed(new_color: Color) -> void:
	if _on_changed.is_valid():
		_on_changed.call(new_color)

func _close() -> void:
	if _closing:
		return
	_closing = true
	if is_instance_valid(_layer):
		_layer.queue_free()
	else:
		queue_free()
