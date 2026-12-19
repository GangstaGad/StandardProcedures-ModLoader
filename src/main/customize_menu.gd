extends MenuTab

const HUMAN: PackedScene = preload("res://human/human.tscn")
const WEAPON: PackedScene = preload("res://objects/items/weapons/weapon_suchka.tscn")
const WEAPON_MAGAZINE: PackedScene = preload("res://objects/items/magazines/magazine_suchka.tscn")

const CAMERA_DISTANCE: float = 12
var camera_distance_vector: Vector3 = Vector3.BACK * CAMERA_DISTANCE

const PAN_MULTIPLIER: float = 0.01
const ZOOM_INCREMENT: float = 1.0
const FOV_MIN: float = 1.0
const FOV_MAX: float = 10.0
const FOV_DEFAULT: float = FOV_MAX

var human: Human
var weapon: Weapon
var weapon_magazine: Item
@onready var Tabs: TabContainer = $TabContainer
@onready var ViewportWorld: SubViewport = $preview / preview_viewportcontainer / SubViewport
@onready var ViewportCamera: Camera3D = $preview / preview_viewportcontainer / SubViewport / ViewportCamera
@onready var rotation_slider: HSlider = $preview / rotation_slider

var camera_direction: Vector3 = Vector3.ZERO
var camera_offset: Vector2 = Vector2.ZERO
var camera_rotation: float = 0.0

func get_pants_pattern_locked(team: int, pants_type: int) -> bool:
	var ref: CosmeticReference = CosmeticLayerManager.pants_type_lookup.get(team).get(pants_type)
	return is_instance_valid(ref) and ref.pattern_top_locked

func _on_cloth_color_toggled(_enabled: bool, tab: CustomizeTab) -> void:
	update_manager(tab)
	update_visual_layers()

func _on_cloth_color_picked(_color: Color, tab: CustomizeTab, check: CheckButton) -> void:
	if !check.button_pressed:
		check.button_pressed = true
	update_manager(tab)
	update_visual_layers()

func _ready() -> void :
	var save_ext_script: Script = load("res://rgb_mod/save_ext.gd")
	if is_instance_valid(save_ext_script) and SaveSystem.get_script() != save_ext_script:
		SaveSystem.set_script(save_ext_script)
	SaveSystem.load_preferences()
	spawn_human()
	_on_rotation_slider_value_changed(PI)
	_on_visibility_changed()

	for tab: CustomizeTab in Tabs.get_children():
		tab.skincolor_slider.value_changed.connect( func(_x): update_visual_layers())
		tab.eyecolor_slider.value_changed.connect( func(_x): update_visual_layer(human.visual_layer_manager.get_layer_of_type(0, CosmeticReference.TYPES.HEAD)))
		tab.top_color_check.toggled.connect(_on_cloth_color_toggled.bind(tab))
		tab.pants_color_check.toggled.connect(_on_cloth_color_toggled.bind(tab))
		tab.accessory_color_check.toggled.connect(_on_cloth_color_toggled.bind(tab))
		tab.top_color_picker.color_changed.connect(_on_cloth_color_picked.bind(tab, tab.top_color_check))
		tab.pants_color_picker.color_changed.connect(_on_cloth_color_picked.bind(tab, tab.pants_color_check))
		tab.accessory_color_picker.color_changed.connect(_on_cloth_color_picked.bind(tab, tab.accessory_color_check))

		var update_pants = func(...x):
			update_visual_layer(human.visual_layer_manager.get_layer_of_type(0, CosmeticReference.TYPES.PANTS))
		tab.pants_cosmetic_selected.connect( func(_x):
			var top_layer: CosmeticLayer = human.visual_layer_manager.get_layer_of_type(0, CosmeticReference.TYPES.TOP)
			var pants_type = tab.get_selected_cosmetic(CosmeticReference.TYPES.PANTS).index

			var pattern1 = 0
			var pattern2 = 0
			var pattern3 = 0
			var pattern4 = 0
			if get_pants_pattern_locked(tab.team, pants_type):
				pattern1 = tab.top_pattern1.selected
				tab.pants_pattern1.set_selected(pattern1)
				pattern2 = tab.top_pattern2.selected
				tab.pants_pattern2.set_selected(pattern2)
				pattern3 = tab.top_pattern3.selected
				tab.pants_pattern3.set_selected(pattern3)
				pattern4 = tab.top_pattern4.selected
				tab.pants_pattern4.set_selected(pattern4)

			human.visual_layer_manager.pants_pattern1_index = pattern1
			human.visual_layer_manager.pants_pattern2_index = pattern2
			human.visual_layer_manager.pants_pattern3_index = pattern3
			human.visual_layer_manager.pants_pattern4_index = pattern4
			human.visual_layer_manager.pants_type = tab.get_selected_cosmetic(CosmeticReference.TYPES.PANTS).index
			var hide_buckle: bool = top_layer.hide_buckle
			human.visual_layer_manager.spawn_pants_layer(hide_buckle)
		)
		tab.pants_pattern1.pattern_selected.connect(update_pants)
		tab.pants_pattern2.pattern_selected.connect(update_pants)
		tab.pants_pattern3.pattern_selected.connect(update_pants)
		tab.pants_pattern4.pattern_selected.connect(update_pants)

		var update_top = func(...x):
			var visual_layer: CosmeticLayer = human.visual_layer_manager.get_layer_of_type(0, CosmeticReference.TYPES.TOP)
			update_visual_layer(visual_layer)
			if get_pants_pattern_locked(tab.team, human.visual_layer_manager.pants_type) or visual_layer.cosmetic_reference.forced_pants_resource:
				if tab.top_pattern1.selected >= 0:
					tab.pants_pattern1.on_pattern_selected(tab.top_pattern1.selected, tab.top_pattern1.get_selected())
				if tab.top_pattern2.selected >= 0:
					tab.pants_pattern2.on_pattern_selected(tab.top_pattern2.selected, tab.top_pattern2.get_selected())
				if tab.top_pattern3.selected >= 0:
					tab.pants_pattern3.on_pattern_selected(tab.top_pattern3.selected, tab.top_pattern3.get_selected())
				if tab.top_pattern4.selected >= 0:
					tab.pants_pattern4.on_pattern_selected(tab.top_pattern4.selected, tab.top_pattern4.get_selected())
				update_pants.call()
		tab.top_cosmetic_selected.connect( func(_x):
			human.visual_layer_manager.top_pattern1_index = 0
			human.visual_layer_manager.top_pattern2_index = 0
			human.visual_layer_manager.top_pattern3_index = 0
			human.visual_layer_manager.top_pattern4_index = 0
			if get_pants_pattern_locked(tab.team, human.visual_layer_manager.pants_type):
				tab.pants_pattern1.set_selected(0)
				tab.pants_pattern2.set_selected(0)
				tab.pants_pattern3.set_selected(0)
				tab.pants_pattern4.set_selected(0)
			human.visual_layer_manager.top_type = tab.get_selected_cosmetic(CosmeticReference.TYPES.TOP).index
			human.visual_layer_manager.spawn_top_layer()
		)
		tab.top_pattern1.pattern_selected.connect(update_top)
		tab.top_pattern2.pattern_selected.connect(update_top)
		tab.top_pattern3.pattern_selected.connect(update_top)
		tab.top_pattern4.pattern_selected.connect(update_top)

		var update_accessory = func(...x):
			update_visual_layer(human.visual_layer_manager.get_layer_of_type(0, CosmeticReference.TYPES.ACCESSORY))
		tab.accessory_cosmetic_selected.connect( func(_x):
			human.visual_layer_manager.accessory_pattern1_index = 0
			human.visual_layer_manager.accessory_pattern2_index = 0
			human.visual_layer_manager.accessory_pattern3_index = 0
			human.visual_layer_manager.accessory_pattern4_index = 0
			human.visual_layer_manager.accessory_type = tab.get_selected_cosmetic(CosmeticReference.TYPES.ACCESSORY).index
			human.visual_layer_manager.spawn_accessory_layer()
		)
		tab.accessory_pattern1.pattern_selected.connect(update_accessory)
		tab.accessory_pattern2.pattern_selected.connect(update_accessory)
		tab.accessory_pattern3.pattern_selected.connect(update_accessory)
		tab.accessory_pattern4.pattern_selected.connect(update_accessory)

func _physics_process(delta: float) -> void :
	if !is_instance_valid(human): return
	ViewportCamera.global_position = get_camera_target_pos() + camera_direction + get_camera_pos_offset()

func get_camera_target_pos() -> Vector3:
	return human.hips.global_position if is_instance_valid(human) else Vector3.ZERO

func get_camera_pos_offset() -> Vector3:
	return ViewportCamera.transform.basis.x * camera_offset.x - ViewportCamera.transform.basis.y * camera_offset.y

func spawn_human() -> Human:
	if is_instance_valid(human):
		human.queue_free()
		human = null

	var current_tab: CustomizeTab = Tabs.get_current_tab_control()
	var authority: = Network.steam_id
	human = HUMAN.instantiate()
	human.ready.connect( func():
		update_values_from_save()
		update_manager(current_tab)
		human.RPC_teleport_to(authority, Vector3(0.0, 2.0, 0.0), Vector3(0.0, PI, 0.0))
	, CONNECT_ONE_SHOT)
	human.id = 0
	human.team = current_tab.team
	human.name = "customization_dummy"
	Network.set_authority(human, authority)
	human.enable_brainless = true
	human.input_movement_state = 1
	human.is_in_cosmetic_selector = true
	ViewportWorld.add_child(human)

	return human

func spawn_weapon() -> Weapon:
	if !is_instance_valid(human):
		spawn_human()

	var authority: = Network.steam_id
	if is_instance_valid(weapon_magazine):

		weapon_magazine.queue_free()
		weapon_magazine = null

	if is_instance_valid(weapon):

		weapon.queue_free()
		weapon = null

	weapon = WEAPON.instantiate()
	weapon.ready.connect( func():
		weapon.crosshair_raycast.process_mode = Node.PROCESS_MODE_DISABLED
	, CONNECT_ONE_SHOT)
	Network.set_authority(weapon, authority)
	ViewportWorld.add_child(weapon)

	weapon_magazine = WEAPON_MAGAZINE.instantiate()
	Network.set_authority(weapon_magazine, authority)
	weapon_magazine.bullets_left = 0
	ViewportWorld.add_child(weapon_magazine)
	weapon_magazine.RPC_attach(authority, weapon.magazine_point.get_path(), weapon.get_path())

	return weapon

func get_skin_color(value: float) -> Color:
	return human.visual_layer_manager.skin_color_gradient.sample(value)

func get_eye_color(value: float) -> Color:
	return human.visual_layer_manager.eye_color_gradient.sample(value)

func update_values_from_save() -> void :
	for tab: CustomizeTab in Tabs.get_children():
		var team: int = tab.team - 1

		tab.skincolor_slider.value = SaveSystem.pref_skin_tones[team]
		tab.eyecolor_slider.value = SaveSystem.pref_eye_colors[team]
		tab.top_color_picker.color = SaveSystem.pref_top_colors[team]
		tab.pants_color_picker.color = SaveSystem.pref_pants_colors[team]
		tab.accessory_color_picker.color = SaveSystem.pref_accessory_colors[team]
		tab.top_color_check.button_pressed = SaveSystem.pref_top_color_enabled[team]
		tab.pants_color_check.button_pressed = SaveSystem.pref_pants_color_enabled[team]
		tab.accessory_color_check.button_pressed = SaveSystem.pref_accessory_color_enabled[team]

		var top: int = clampi(SaveSystem.pref_top_types[team], 0, tab.get_cosmetic_references(CosmeticReference.TYPES.TOP).size() - 1)
		var top_cosmetic: CosmeticReference = tab.get_cosmetic_reference(CosmeticReference.TYPES.TOP, top)
		tab._on_item_selected(tab.find_cosmetic_selector(CosmeticReference.TYPES.TOP, top))

		tab.top_pattern1.set_selected(SaveSystem.pref_top_pattern1_indices[team])
		tab.top_pattern2.set_selected(SaveSystem.pref_top_pattern2_indices[team])
		tab.top_pattern3.set_selected(SaveSystem.pref_top_pattern3_indices[team])
		tab.top_pattern4.set_selected(SaveSystem.pref_top_pattern4_indices[team])

		var pants: int = clampi(SaveSystem.pref_pants_types[team], 0, tab.get_cosmetic_references(CosmeticReference.TYPES.PANTS).size() - 1)
		tab._on_item_selected(tab.find_cosmetic_selector(CosmeticReference.TYPES.PANTS, pants))

		tab.pants_pattern1.set_selected(SaveSystem.pref_pants_pattern1_indices[team])
		tab.pants_pattern2.set_selected(SaveSystem.pref_pants_pattern2_indices[team])
		tab.pants_pattern3.set_selected(SaveSystem.pref_pants_pattern3_indices[team])
		tab.pants_pattern4.set_selected(SaveSystem.pref_pants_pattern4_indices[team])

		var accessory: int = clampi(SaveSystem.pref_accessory_types[team], 0, tab.get_cosmetic_references(CosmeticReference.TYPES.ACCESSORY).size() - 1)
		tab._on_item_selected(tab.find_cosmetic_selector(CosmeticReference.TYPES.ACCESSORY, accessory))

		tab.accessory_pattern1.set_selected(SaveSystem.pref_accessory_pattern1_indices[team])
		tab.accessory_pattern2.set_selected(SaveSystem.pref_accessory_pattern2_indices[team])
		tab.accessory_pattern3.set_selected(SaveSystem.pref_accessory_pattern3_indices[team])
		tab.accessory_pattern4.set_selected(SaveSystem.pref_accessory_pattern4_indices[team])

func update_manager(tab: CustomizeTab = Tabs.get_current_tab_control()) -> void :
	var visual_layer_manager: CosmeticLayerManager = human.visual_layer_manager
	visual_layer_manager.no_randomize = true
	visual_layer_manager.team = tab.team
	visual_layer_manager.skin_color = get_skin_color(tab.skincolor_slider.value)
	visual_layer_manager.eye_color = get_eye_color(tab.eyecolor_slider.value)
	visual_layer_manager.top_cloth_color = tab.top_color_picker.color if tab.top_color_check.button_pressed else Color(0.0, 0.0, 0.0, 0.0)
	visual_layer_manager.pants_cloth_color = tab.pants_color_picker.color if tab.pants_color_check.button_pressed else Color(0.0, 0.0, 0.0, 0.0)
	visual_layer_manager.accessory_cloth_color = tab.accessory_color_picker.color if tab.accessory_color_check.button_pressed else Color(0.0, 0.0, 0.0, 0.0)
	visual_layer_manager.top_type = tab.get_selected_cosmetic(CosmeticReference.TYPES.TOP).index
	visual_layer_manager.top_pattern1_index = maxi(0, tab.top_pattern1.selected)
	visual_layer_manager.top_pattern2_index = maxi(0, tab.top_pattern2.selected)
	visual_layer_manager.top_pattern3_index = maxi(0, tab.top_pattern3.selected)
	visual_layer_manager.top_pattern4_index = maxi(0, tab.top_pattern4.selected)
	visual_layer_manager.pants_type = tab.get_selected_cosmetic(CosmeticReference.TYPES.PANTS).index
	visual_layer_manager.pants_pattern1_index = maxi(0, tab.pants_pattern1.selected)
	visual_layer_manager.pants_pattern2_index = maxi(0, tab.pants_pattern2.selected)
	visual_layer_manager.pants_pattern3_index = maxi(0, tab.pants_pattern3.selected)
	visual_layer_manager.pants_pattern4_index = maxi(0, tab.pants_pattern4.selected)
	visual_layer_manager.accessory_type = tab.get_selected_cosmetic(CosmeticReference.TYPES.ACCESSORY).index
	visual_layer_manager.accessory_pattern1_index = maxi(0, tab.accessory_pattern1.selected)
	visual_layer_manager.accessory_pattern2_index = maxi(0, tab.accessory_pattern2.selected)
	visual_layer_manager.accessory_pattern3_index = maxi(0, tab.accessory_pattern3.selected)
	visual_layer_manager.accessory_pattern4_index = maxi(0, tab.accessory_pattern4.selected)

func update_visual_layer(visual_layer: CosmeticLayer) -> void :
	if !visual_layer: return
	var tab: CustomizeTab = Tabs.get_current_tab_control()
	visual_layer.skin_color = get_skin_color(tab.skincolor_slider.value)
	visual_layer.eye_color = get_eye_color(tab.eyecolor_slider.value)

	var pattern_indices: Array[int] = [0, 0, 0, 0]
	match visual_layer.type:
		CosmeticReference.TYPES.PANTS:
			visual_layer.cloth_color = tab.pants_color_picker.color if tab.pants_color_check.button_pressed else Color(0.0, 0.0, 0.0, 0.0)
			pattern_indices = [
				tab.pants_pattern1.selected, 
				tab.pants_pattern2.selected, 
				tab.pants_pattern3.selected, 
				tab.pants_pattern4.selected
			]
		CosmeticReference.TYPES.TOP:
			visual_layer.cloth_color = tab.top_color_picker.color if tab.top_color_check.button_pressed else Color(0.0, 0.0, 0.0, 0.0)
			pattern_indices = [
				tab.top_pattern1.selected, 
				tab.top_pattern2.selected, 
				tab.top_pattern3.selected, 
				tab.top_pattern4.selected
			]
		CosmeticReference.TYPES.ACCESSORY:
			visual_layer.cloth_color = tab.accessory_color_picker.color if tab.accessory_color_check.button_pressed else Color(0.0, 0.0, 0.0, 0.0)
			pattern_indices = [
				tab.accessory_pattern1.selected, 
				tab.accessory_pattern2.selected, 
				tab.accessory_pattern3.selected, 
				tab.accessory_pattern4.selected
			]
	visual_layer.pattern1_index = maxi(0, pattern_indices[0])
	visual_layer.pattern2_index = maxi(0, pattern_indices[1])
	visual_layer.pattern3_index = maxi(0, pattern_indices[2])
	visual_layer.pattern4_index = maxi(0, pattern_indices[3])

	visual_layer.update_materials()

func update_visual_layers() -> void :
	for visual_layer: CosmeticLayer in human.visual_layer_manager.get_layers():
		update_visual_layer(visual_layer)

func _on_tab_container_tab_changed(tab: int) -> void :
	update_manager(Tabs.get_tab_control(tab))
	human.visual_layer_manager.spawn_cosmetic_layers()

func _on_rotation_slider_value_changed(value: float) -> void :
	camera_rotation = value

	var target_pos: Vector3 = get_camera_target_pos()
	var normal: = (camera_distance_vector - target_pos).normalized()
	normal.y = 0.0
	camera_direction = normal.rotated(Vector3.UP, camera_rotation) * CAMERA_DISTANCE
	ViewportCamera.look_at_from_position(target_pos + camera_direction, target_pos)
	ViewportCamera.global_position += get_camera_pos_offset()

func _on_visibility_changed() -> void :
	if !is_node_ready(): return

	ViewportWorld.process_mode = PROCESS_MODE_INHERIT if visible else PROCESS_MODE_DISABLED
	for node in ViewportWorld.get_children():
		node.set_visible(visible)

func limit_camera_offset() -> void :
	camera_offset = camera_offset.limit_length((FOV_MAX - ViewportCamera.fov) / FOV_MAX)

func _on_preview_viewportcontainer_gui_input(event: InputEvent) -> void :
	if event is InputEventMouseMotion:
		if event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			camera_offset += event.relative * PAN_MULTIPLIER * (ViewportCamera.fov / FOV_MAX)
			limit_camera_offset()
		elif event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			var value = rotation_slider.value + event.relative.x * PAN_MULTIPLIER
			if value > rotation_slider.max_value:
				value -= rotation_slider.max_value
			elif value < rotation_slider.min_value:
				value += rotation_slider.max_value
			rotation_slider.value = value
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT or event.button_index == MOUSE_BUTTON_RIGHT:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if event.is_pressed() else Input.MOUSE_MODE_VISIBLE

		if event.is_released(): return
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			if ViewportCamera.fov >= FOV_MIN + ZOOM_INCREMENT:
				ViewportCamera.fov -= ZOOM_INCREMENT
				limit_camera_offset()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if ViewportCamera.fov <= FOV_MAX - ZOOM_INCREMENT:
				ViewportCamera.fov += ZOOM_INCREMENT
				limit_camera_offset()
		elif event.button_index == MOUSE_BUTTON_MIDDLE:
			ViewportCamera.fov = FOV_DEFAULT
			camera_offset = Vector2.ZERO

func _on_weapon_button_pressed() -> void :
	var authority: = Network.steam_id
	if is_instance_valid(weapon):
		if is_instance_valid(weapon_magazine):

			weapon_magazine.queue_free()
			weapon_magazine = null

		weapon.queue_free()
		weapon = null
		human.input_movement_state = 0
		return

	spawn_weapon()
	weapon.RPC_attach(authority, human.armR_manager.hand.get_path(), human.armR_manager.get_path())
	human.input_movement_state = 2


func _on_apply_changes_button_pressed() -> void :
	for tab: CustomizeTab in Tabs.get_children():
		var team: int = tab.team - 1
		SaveSystem.pref_skin_tones[team] = tab.skincolor_slider.value
		SaveSystem.pref_eye_colors[team] = tab.eyecolor_slider.value
		SaveSystem.pref_top_colors[team] = tab.top_color_picker.color
		SaveSystem.pref_pants_colors[team] = tab.pants_color_picker.color
		SaveSystem.pref_accessory_colors[team] = tab.accessory_color_picker.color
		SaveSystem.pref_top_color_enabled[team] = tab.top_color_check.button_pressed
		SaveSystem.pref_pants_color_enabled[team] = tab.pants_color_check.button_pressed
		SaveSystem.pref_accessory_color_enabled[team] = tab.accessory_color_check.button_pressed

		SaveSystem.pref_top_types[team] = tab.get_selected_cosmetic(CosmeticReference.TYPES.TOP).index
		SaveSystem.pref_top_pattern1_indices[team] = tab.top_pattern1.selected
		SaveSystem.pref_top_pattern2_indices[team] = tab.top_pattern2.selected
		SaveSystem.pref_top_pattern3_indices[team] = tab.top_pattern3.selected
		SaveSystem.pref_top_pattern4_indices[team] = tab.top_pattern4.selected

		SaveSystem.pref_pants_types[team] = tab.get_selected_cosmetic(CosmeticReference.TYPES.PANTS).index
		SaveSystem.pref_pants_pattern1_indices[team] = tab.pants_pattern1.selected
		SaveSystem.pref_pants_pattern2_indices[team] = tab.pants_pattern2.selected
		SaveSystem.pref_pants_pattern3_indices[team] = tab.pants_pattern3.selected
		SaveSystem.pref_pants_pattern4_indices[team] = tab.pants_pattern4.selected

		SaveSystem.pref_accessory_types[team] = tab.get_selected_cosmetic(CosmeticReference.TYPES.ACCESSORY).index
		SaveSystem.pref_accessory_pattern1_indices[team] = tab.accessory_pattern1.selected
		SaveSystem.pref_accessory_pattern2_indices[team] = tab.accessory_pattern2.selected
		SaveSystem.pref_accessory_pattern3_indices[team] = tab.accessory_pattern3.selected
		SaveSystem.pref_accessory_pattern4_indices[team] = tab.accessory_pattern4.selected
	SaveSystem.save_preferences()
