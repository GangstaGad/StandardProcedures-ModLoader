extends Control
class_name CustomizeTab

const COSMETIC_SELECTOR_BUTTON = preload("uid://b3f4gywrbqw21")

@export var team: GamemodeManager.TEAM = GamemodeManager.TEAM.NONE
@export var team_resource: TeamInfo

@onready var skincolor_slider: HSlider = $options_colors / skincolor_slider
@onready var eyecolor_slider: HSlider = $options_colors / eyecolor_slider

var top_color_check: CheckButton = null
var pants_color_check: CheckButton = null
var accessory_color_check: CheckButton = null
var top_color_picker: ColorPickerButton = null
var pants_color_picker: ColorPickerButton = null
var accessory_color_picker: ColorPickerButton = null

@onready var top_optionbutton_description: Label = $options_clothing / top / Description
@onready var top_flow_container: FlowContainer = $options_clothing / top / HBoxContainer / top_flow_container
@onready var top_pattern1: CustomPatternPicker = $options_clothing / top / HBoxContainer / pattern1
@onready var top_pattern2: CustomPatternPicker = $options_clothing / top / HBoxContainer / pattern2
@onready var top_pattern3: CustomPatternPicker = $options_clothing / top / HBoxContainer / pattern3
@onready var top_pattern4: CustomPatternPicker = $options_clothing / top / HBoxContainer / pattern4

@onready var pants_optionbutton_description: Label = $options_clothing / pants / Description
@onready var pants_flow_container: FlowContainer = $options_clothing / pants / HBoxContainer / pants_flow_container
@onready var pants_pattern1: CustomPatternPicker = $options_clothing / pants / HBoxContainer / pattern1
@onready var pants_pattern2: CustomPatternPicker = $options_clothing / pants / HBoxContainer / pattern2
@onready var pants_pattern3: CustomPatternPicker = $options_clothing / pants / HBoxContainer / pattern3
@onready var pants_pattern4: CustomPatternPicker = $options_clothing / pants / HBoxContainer / pattern4

@onready var accessory_optionbutton_description: Label = $options_clothing / accessory / Description
@onready var accessory_flow_container: FlowContainer = $options_clothing / accessory / HBoxContainer / accessory_flow_container
@onready var accessory_pattern1: CustomPatternPicker = $options_clothing / accessory / HBoxContainer / pattern1
@onready var accessory_pattern2: CustomPatternPicker = $options_clothing / accessory / HBoxContainer / pattern2
@onready var accessory_pattern3: CustomPatternPicker = $options_clothing / accessory / HBoxContainer / pattern3
@onready var accessory_pattern4: CustomPatternPicker = $options_clothing / accessory / HBoxContainer / pattern4

signal top_cosmetic_selected(index: int)
signal pants_cosmetic_selected(index: int)
signal accessory_cosmetic_selected(index: int)

func _ready() -> void :
	if team_resource:
		$faction_description / faction_description_label.text = team_resource.description
		$faction_icon.texture = team_resource.icon


		var parent: TabContainer = $".."
		parent.set_tab_title(parent.get_tab_idx_from_control(self), team_resource.name)

	update_all_cosmetics()
	setup_cloth_color_pickers()

func _make_color_row(container: VBoxContainer, label_text: String) -> Dictionary:
	var row: HBoxContainer = HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.custom_minimum_size = Vector2(0.0, 34.0)
	var check: CheckButton = CheckButton.new()
	check.text = label_text
	check.button_pressed = false
	check.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(check)
	var picker: ColorPickerButton = ColorPickerButton.new()
	picker.color = Color(1.0, 1.0, 1.0, 1.0)
	picker.edit_alpha = false
	picker.custom_minimum_size = Vector2(96.0, 32.0)
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(picker)
	container.add_child(row)
	return {"check": check, "picker": picker}

func setup_cloth_color_pickers() -> void:
	if top_color_picker != null:
		return
	var container: VBoxContainer = $options_colors
	var top_row: Dictionary = _make_color_row(container, "Top color")
	top_color_check = top_row.check as CheckButton
	top_color_picker = top_row.picker as ColorPickerButton
	var pants_row: Dictionary = _make_color_row(container, "Pants color")
	pants_color_check = pants_row.check as CheckButton
	pants_color_picker = pants_row.picker as ColorPickerButton
	var accessory_row: Dictionary = _make_color_row(container, "Accessory color")
	accessory_color_check = accessory_row.check as CheckButton
	accessory_color_picker = accessory_row.picker as ColorPickerButton

func _process(delta: float) -> void :
	$faction_icon.offset_transform_scale.x = sin(Globals.time * 0.25)

func get_cosmetic_references(type: CosmeticReference.TYPES) -> Array:
	match type:
		CosmeticReference.TYPES.PANTS:
			return CosmeticLayerManager.pants_type_lookup.get(team)
		CosmeticReference.TYPES.TOP:
			return CosmeticLayerManager.top_type_lookup.get(team)
		CosmeticReference.TYPES.ACCESSORY:
			return CosmeticLayerManager.accessory_type_lookup.get(team)
	return []

func get_cosmetic_reference(type: CosmeticReference.TYPES, index: int) -> CosmeticReference:
	return get_cosmetic_references(type).get(index)

func update_cosmetics(target: FlowContainer, types: CosmeticReference.TYPES):
	var i: int = 0
	for type: CosmeticReference in get_cosmetic_references(types):
		var cosmetic_selector_button: Button = COSMETIC_SELECTOR_BUTTON.instantiate()
		target.add_child(cosmetic_selector_button)
		cosmetic_selector_button.setup(types, i)
		cosmetic_selector_button.pressed.connect(_on_item_selected.bind(cosmetic_selector_button))
		cosmetic_selector_button.pressed.connect($equip_sfx.play)
		i += 1

func update_all_cosmetics() -> void :
	update_cosmetics(pants_flow_container, CosmeticReference.TYPES.PANTS)
	update_cosmetics(top_flow_container, CosmeticReference.TYPES.TOP)
	update_cosmetics(accessory_flow_container, CosmeticReference.TYPES.ACCESSORY)

func update_cosmetic_selector(cosmetic_selector_button: CosmeticSelectorButton) -> void :
	var cosmetic: CosmeticReference = get_cosmetic_reference(cosmetic_selector_button.type, cosmetic_selector_button.index)
	var parent: Control = cosmetic_selector_button.get_parent().get_parent()

	var description = parent.get_parent().get_node_or_null("Description")
	if is_instance_valid(description):
		description.text = cosmetic.description
	var title = parent.get_parent().get_node_or_null("Title")
	if is_instance_valid(title):
		title.text = cosmetic.name

	if cosmetic.type == CosmeticReference.TYPES.TOP:
		if cosmetic.forced_pants_resource:
			$options_clothing / pants.process_mode = Node.PROCESS_MODE_DISABLED
			$options_clothing / pants.modulate.v = 0.33
		else:
			$options_clothing / pants.process_mode = Node.PROCESS_MODE_INHERIT
			$options_clothing / pants.modulate.v = 1.0

	for patternmenu: Node in parent.get_children():
		if patternmenu is CustomPatternPicker and patternmenu.has_meta("patternidx"):
			var idx: int = patternmenu.get_meta("patternidx")
			var pattern_list: Array[StandardMaterial3D] = cosmetic["pattern_list_%d" % idx]
			var has_patterns = len(pattern_list) > 0
			if has_patterns and !(idx == 1 and cosmetic.pattern_top_locked):
				patternmenu.process_mode = Node.PROCESS_MODE_INHERIT
			else:
				patternmenu.process_mode = Node.PROCESS_MODE_DISABLED
			patternmenu.clear_patterns()
			if has_patterns:
				for pattern: StandardMaterial3D in pattern_list:
					var image = Image.create_empty(24, 24, false, Image.FORMAT_RGB8)
					if pattern.albedo_texture:
						image = pattern.albedo_texture.get_image()
						image.resize(384, 384)
						image.crop(24, 24)
					else:
						image.fill(pattern.albedo_color)
					patternmenu.add_pattern(image)

func _on_item_selected(cosmetic_selector_button: CosmeticSelectorButton):
	for other_button: CosmeticSelectorButton in cosmetic_selector_button.get_parent().get_children():
		if other_button != cosmetic_selector_button:
			other_button.button_pressed = false
		else:
			other_button.button_pressed = true
	match cosmetic_selector_button.type:
		CosmeticReference.TYPES.TOP:
			top_cosmetic_selected.emit(cosmetic_selector_button.index)
		CosmeticReference.TYPES.PANTS:
			pants_cosmetic_selected.emit(cosmetic_selector_button.index)
		CosmeticReference.TYPES.ACCESSORY:
			accessory_cosmetic_selected.emit(cosmetic_selector_button.index)
	update_cosmetic_selector(cosmetic_selector_button)

func find_cosmetic_selector(type: CosmeticReference.TYPES, index: int) -> CosmeticSelectorButton:
	match type:
		CosmeticReference.TYPES.TOP:
			return top_flow_container.get_child(index)
		CosmeticReference.TYPES.PANTS:
			return pants_flow_container.get_child(index)
		CosmeticReference.TYPES.ACCESSORY:
			return accessory_flow_container.get_child(index)
	return null

func get_selected_cosmetic(type: CosmeticReference.TYPES) -> CosmeticSelectorButton:
	var flow_container: FlowContainer = top_flow_container
	match type:
		CosmeticReference.TYPES.PANTS:
			flow_container = pants_flow_container
		CosmeticReference.TYPES.ACCESSORY:
			flow_container = accessory_flow_container

	for cosmetic_selector_button: CosmeticSelectorButton in flow_container.get_children():
		if cosmetic_selector_button.button_pressed:
			return cosmetic_selector_button
	return null

func _on_faction_info_button_pressed() -> void :
	$faction_description.visible = !$faction_description.visible

	# DEBUG_MARKER
