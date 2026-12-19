extends Node




var pref_skin_tones: Array[float] = [0.5, 0.5]
var pref_eye_colors: Array[float] = [0.5, 0.5]
var pref_top_colors: Array[Color] = [Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, 1.0)]
var pref_pants_colors: Array[Color] = [Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, 1.0)]
var pref_accessory_colors: Array[Color] = [Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, 1.0)]
var pref_top_color_enabled: Array[bool] = [false, false]
var pref_pants_color_enabled: Array[bool] = [false, false]
var pref_accessory_color_enabled: Array[bool] = [false, false]

var pref_pants_types: Array[int] = [0, 0]
var pref_pants_pattern1_indices: Array[int] = [0, 0]
var pref_pants_pattern2_indices: Array[int] = [0, 0]
var pref_pants_pattern3_indices: Array[int] = [0, 0]
var pref_pants_pattern4_indices: Array[int] = [0, 0]

var pref_top_types: Array[int] = [0, 0]
var pref_top_pattern1_indices: Array[int] = [0, 0]
var pref_top_pattern2_indices: Array[int] = [0, 0]
var pref_top_pattern3_indices: Array[int] = [0, 0]
var pref_top_pattern4_indices: Array[int] = [0, 0]

var pref_accessory_types: Array[int] = [0, 0]
var pref_accessory_pattern1_indices: Array[int] = [0, 0]
var pref_accessory_pattern2_indices: Array[int] = [0, 0]
var pref_accessory_pattern3_indices: Array[int] = [0, 0]
var pref_accessory_pattern4_indices: Array[int] = [0, 0]



var settings_onscreencontrols: bool = true
var settings_gamemechanictips: bool = true
var settings_advancedinventory: bool = false
var settings_stablecamera: bool = true
var settings_sensitivity: float = 1.0

var settings_fullscreen: bool = false
var settings_screeneffects: bool = true
var settings_autoexposure: bool = true
var settings_smoothermotion: bool = false
var settings_graphics: int = 0
var settings_colordepth: int = 2
var settings_vsync: int = 0

var settings_masteraudio: float = 1.0
var settings_musicaudio: float = 1.0

var settings_voiceactivation: bool = false

var settings_user_volumes: Dictionary[int, float]
var settings_banned_users: Dictionary[int, String]

var settings_saw_new_player_popup: bool = false



var keybind_null: int = Key.KEY_0
var keybind_forward: int = Key.KEY_W
var keybind_left: int = Key.KEY_A
var keybind_back: int = Key.KEY_S
var keybind_right: int = Key.KEY_D
var keybind_jump: int = Key.KEY_SPACE
var keybind_crouch: int = Key.KEY_CTRL
var keybind_increment_movement_mode: int = MouseButton.MOUSE_BUTTON_WHEEL_UP
var keybind_decrement_movement_mode: int = MouseButton.MOUSE_BUTTON_WHEEL_DOWN

var keybind_grab: int = Key.KEY_E
var keybind_drop_item: int = Key.KEY_Q
var keybind_primary_item_action: int = MouseButton.MOUSE_BUTTON_LEFT
var keybind_alt_primary_item_action: int = MouseButton.MOUSE_BUTTON_RIGHT
var keybind_secondary_item_action: int = Key.KEY_F
var keybind_mount_item: int = Key.KEY_R
var keybind_swap_items: int = Key.KEY_X
var keybind_swap_arm_priority: int = Key.KEY_SHIFT
var keybind_blindfire: int = Key.KEY_ALT
var keybind_show_inventory: int = Key.KEY_TAB
var keybind_access_inv_slot1: int = Key.KEY_1
var keybind_access_inv_slot2: int = Key.KEY_2
var keybind_access_inv_slot3: int = Key.KEY_3
var keybind_access_inv_slot4: int = Key.KEY_4
var keybind_convenience_slot: int = Key.KEY_Z

var keybind_change_communication_mode: int = Key.KEY_C
var keybind_begin_chat_message: int = Key.KEY_T
var keybind_push_to_talk: int = Key.KEY_V
var keybind_hand_signal_menu: int = MouseButton.MOUSE_BUTTON_MIDDLE

var keybind_toggle_flashlight: int = Key.KEY_G
var keybind_force_ragdoll: int = Key.KEY_H
var keybind_show_buy_menu: int = Key.KEY_B
var keybind_show_admin_menu: int = Key.KEY_QUOTELEFT

signal keybinds_updated
signal keybinds_loaded
signal keybinds_failed_to_load

const preferences_save_path = "user://preferences.save"
func save_preferences() -> bool:
	var file = FileAccess.open(preferences_save_path, FileAccess.WRITE)
	if file != null:
		var preferences: Dictionary = {}
		for method in get_property_list():
			if method.name.begins_with("pref_"):
				preferences[method.name] = get(method.name)

		file.store_var(preferences)
		print("Saved preferences!")
		return true
	print("Failed to save preferences.")
	return false

func load_preferences() -> bool:
	if FileAccess.file_exists(preferences_save_path):
		var file = FileAccess.open(preferences_save_path, FileAccess.READ)
		if file == null:
			push_warning(preferences_save_path, " is null.")
			return false

		var preferences: Dictionary = file.get_var()
		for method_name in preferences.keys():
			set(method_name, preferences[method_name])

		print("Loaded preferences!")
		return true
	print("Failed to load preferences.")
	return false

func get_preferences(team_index: int):
	var preferences: Dictionary = {}
	for method in get_property_list():
		if method.name.begins_with("pref_"):
			preferences[method.name] = get(method.name)[team_index]

	return preferences

var settings_save_path = "user://settings.save"
func save_settings() -> bool:
	var file = FileAccess.open(settings_save_path, FileAccess.WRITE)
	if file != null:

		var settings: Dictionary = {}
		for method in get_property_list():
			if method.name.begins_with("settings_"):
				settings[method.name] = get(method.name)

		file.store_var(settings)
		print("Saved settings!")
		return true
	print("Failed to save settings.")
	return false

func load_settings() -> bool:
	if FileAccess.file_exists(settings_save_path):
		var file = FileAccess.open(settings_save_path, FileAccess.READ)
		if file == null:
			push_warning(settings_save_path, " is null.")
			return false

		var settings: Dictionary = file.get_var()
		for method_name in settings.keys():
			set(method_name, settings[method_name])

		print("Loaded settings!")
		return true
	print("Failed to load settings.")
	return false

var keybinds_save_path = "user://keybinds.save"
func save_keybinds() -> bool:
	var file = FileAccess.open(keybinds_save_path, FileAccess.WRITE)
	if file != null:

		var keybinds: Dictionary = {}
		for method in get_property_list():
			if method.name.begins_with("keybind_"):
				keybinds[method.name] = get(method.name)

		file.store_var(keybinds)

		return true
	print("Failed to save keybinds.")
	return false

func load_keybinds() -> bool:
	if FileAccess.file_exists(keybinds_save_path):
		var file = FileAccess.open(keybinds_save_path, FileAccess.READ)
		if file == null:
			push_warning(keybinds_save_path, " is null.")
			return false

		var keybinds: Dictionary = file.get_var()
		for method_name in keybinds.keys():

			set(method_name, keybinds[method_name])

		print("Loaded keybinds!")
		update_inputmap()
		return true
	print("Failed to load keybinds.")
	keybinds_failed_to_load.emit()
	return false

func update_inputmap():
	for method in get_property_list():
		if method.name.begins_with("keybind_"):
			var keybind: StringName = method.name.right(-8)
			var keycode: int = get(method.name)
			if !InputMap.has_action(keybind):
				InputMap.add_action(keybind)
			else:
				InputMap.action_erase_events(keybind)

			var event: InputEvent = null
			if keycode <= 9:
				event = InputEventMouseButton.new()
				event.button_index = keycode
			else:
				event = InputEventKey.new()
				event.keycode = keycode
			if event:

				InputMap.action_add_event(keybind, event)
	keybinds_updated.emit()

func get_keybind_name(keycode: int) -> String:
	var event: InputEvent = null
	var text: String = ""
	if keycode <= 9:
		event = InputEventMouseButton.new()
		event.button_index = keycode
	else:
		event = InputEventKey.new()
		event.keycode = keycode
	text = event.as_text()
	text = text.replace(" - Physical", "")

	if text == "Mouse Wheel Up":
		text = "Scroll Up"
	if text == "Mouse Wheel Down":
		text = "Scroll Down"
	if text == "Left Mouse Button":
		text = "LMB"
	if text == "Right Mouse Button":
		text = "RMB"
	if text == "Middle Mouse Button":
		text = "MMB"
	if text == "Mouse Thumb Button 1":
		text = "MB4"
	if text == "Mouse Thumb Button 2":
		text = "MB5"
	return text
