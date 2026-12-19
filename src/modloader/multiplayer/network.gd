extends Node


const APPID: int = 3585490


enum CHANNEL{MAIN, DISPLAY, COMMUNICATION, HEAVY}
const MESSAGE_READ_LIMIT: int = 256
var send_buffer: Array = []
var try_again_buffer: Array[Dictionary] = []
var paused: bool = false
var ping_time: float = 0.0
var pinged_member_ids: Array[int] = []
var always_permitted_methods: Array[String] = [
	"RPC_display_waitlisted_status", 
	"RPC_request_entry", 
	"RPC_update_verified_members", 
	"RPC_deny_entry", 
	"RPC_receive_p2p_handshake", 
]


var steam_id: int = 0
var steam_displayname: String = "Unknown"
var entered_password: String = ""


var lobby_key: String = "SP_testingenvironment"
var lobby_data
var is_offline_lobby: bool = false
var is_host: bool = false
var lobby_id: int = 0
var lobby_password: String = ""
var lobby_members: Array = []
var lobby_verified_members: Array = []
var lobby_waitlisted_members: Array = []
var lobby_member_preferences: Dictionary[int, Dictionary]
var lobby_name: String = "Standard Lobby"
var lobby_type: Steam.LobbyType = Steam.LobbyType.LOBBY_TYPE_PUBLIC
var lobby_member_limit: int = 8
var lobby_host_id: int = 0


signal entered_gamespace
signal exited_gamespace
signal lobby_members_updated(lobby_members: Array)

func _init() -> void :
	_load_mod_packs()
	OS.set_environment("SteamAppID", str(APPID))
	OS.set_environment("SteamGameID", str(APPID))

func _load_mod_packs() -> void :
	var mod_dirs: Array[String] = [
		OS.get_executable_path().get_base_dir().path_join("mods"), 
		"user://mods", 
	]
	for mod_dir: String in mod_dirs:
		var dir: DirAccess = DirAccess.open(mod_dir)
		if dir == null:
			continue
		var mod_files: Array[String] = []
		dir.list_dir_begin()
		var file_name: String = dir.get_next()
		while file_name != "":
			if !dir.current_is_dir() and file_name.to_lower().ends_with(".pck"):
				mod_files.append(file_name)
			file_name = dir.get_next()
		dir.list_dir_end()
		mod_files.sort()
		for mod_file: String in mod_files:
			var mod_path: String = mod_dir.path_join(mod_file)
			var loaded: bool = ProjectSettings.load_resource_pack(mod_path, true)
			if loaded:
				print("[ModLoader] Loaded: ", mod_path)
			else:
				push_warning("[ModLoader] Failed to load: " + mod_path)


func _ready() -> void :

	var init_result = Steam.steamInitEx(APPID, true)
	if init_result["status"] != Steam.STEAM_API_INIT_RESULT_OK:
		push_warning("Steam failed to initialize: ", init_result)
		get_tree().quit()

	steam_id = Steam.getSteamID()
	steam_displayname = Steam.getPersonaName()
	lobby_name = get_default_lobby_name()


	if !Steam.isSubscribed():
		push_warning("User does not own game.")
		get_tree().quit()

	Steam.initRelayNetworkAccess()
	Steam.allowP2PPacketRelay(true)


	Steam.join_requested.connect(_on_lobby_join_requested)
	Steam.lobby_chat_update.connect(_on_lobby_chat_update)
	Steam.lobby_created.connect(_on_lobby_created)


	Steam.lobby_joined.connect(_on_lobby_joined)


	Steam.persona_state_change.connect(_on_persona_change)

	Steam.network_messages_session_request.connect(_on_network_messages_session_request)
	Steam.network_messages_session_failed.connect(_on_network_messages_session_failed)



func _process(delta: float) -> void :
	Steam.run_callbacks()

	if lobby_id == 0: return

	read_messages(CHANNEL.MAIN)
	read_direct_display()
	read_messages(CHANNEL.COMMUNICATION)
	read_messages(CHANNEL.HEAVY)

	if paused: return


	var payloads_to_remove: Array = []
	for payload: Dictionary in try_again_buffer:
		var message_sender: int = payload.message_sender

		var node = get_node_or_null(payload.node_path)
		var method = payload.method
		var arguments = payload.arguments

		if node:
			print("After trying again, node '%s' was found while trying to call method '%s' with '%s'." % [payload.node_path, method, arguments])
			node.callv(method, [message_sender] + arguments)
			payloads_to_remove.append(payload)
	for payload in payloads_to_remove:
		try_again_buffer.erase(payload)

	if !Steam.isLobby(lobby_id) and lobby_id != 0 and !is_offline_lobby:
		leave_lobby()
		popup_warning("Lobby no longer exists.")

















func pause_events():
	paused = true

func unpause_events():
	paused = false

func RPC_ping(remote_id: int):

	send(1, self, "RPC_pong")

func RPC_pong(remote_id: int):


	pinged_member_ids.append(remote_id)


func set_authority(node: Node, authority_id: int) -> void :
	if authority_id == 1: authority_id = get_host_member_id()
	node.set_meta("authority", authority_id)
	for child: Node in Util.get_all_children(node):
		child.set_meta("authority", authority_id)

func get_authority(node: Node) -> int:
	return node.get_meta("authority", 0)

func is_authority(node: Node) -> bool:
	return node.get_meta("authority", 0) == steam_id


func get_host_member_id() -> int:
	if is_host:
		return steam_id
	for member_id in lobby_members:
		if is_member_host(member_id):
			return member_id
	return 0

func determine_host():
	if lobby_id == 0:
		return
	lobby_host_id = Steam.getLobbyOwner(lobby_id)
	is_host = lobby_host_id == steam_id
	print("LOBBY OWNER UPDATED! new owner: %s" % lobby_host_id)

func is_member_host(member_id: int):
	if is_offline_lobby: return true
	return member_id == Steam.getLobbyOwner(lobby_id)

func is_member_trusted(member_id: int):
	if is_offline_lobby: return true
	return member_id == Steam.getLobbyOwner(lobby_id) or member_id == steam_id

func has_member(member_id: int):
	if is_offline_lobby: return true
	return lobby_members.has(member_id)

func get_all_members():
	return lobby_members

func popup_warning(reason: String = ""):
	Globals.hide_buffering_screen()
	Globals.main.warning_label.text = reason
	Globals.main.warning_popup.visible = true
	print("WARNING : ", reason)

func popup_password_entry():
	Globals.main.password_popup.visible = true




func send(target_id: int, node: Node, method: String, arguments: Array = [], channel: CHANNEL = CHANNEL.MAIN):
	if !node or !is_instance_valid(node):
		push_error("Tried to call method '%s' with arguments '%s' on a non-existant node." % [method, arguments])
		return

	var data: Dictionary = {
		"node_path": node.get_path(), 
		"method": method, 
		"arguments": arguments
	}

	var packed_data: PackedByteArray
	if channel == CHANNEL.HEAVY:
		packed_data.append_array(var_to_bytes(data).compress(FileAccess.COMPRESSION_FASTLZ))
	else:
		packed_data.append_array(var_to_bytes(data))

	var sample_lobby_members: Array = lobby_verified_members.duplicate()


	if always_permitted_methods.has(method):
		sample_lobby_members = lobby_members.duplicate()

	var target_ids = [target_id]
	if target_id == 0:
		target_ids = sample_lobby_members
	elif target_id == 1:
		target_ids = [get_host_member_id()]
	elif target_id == -1:
		target_ids = sample_lobby_members
		target_ids.erase(steam_id)




	if target_ids.has(steam_id):
		if paused and channel != CHANNEL.DISPLAY:
			print("Node '%s' WAS found trying to call method '%s' with '%s', but network events are paused!" % [data.node_path, method, arguments])
			data.message_sender = steam_id
			try_again_buffer.append(data)
		else:
			node.callv(method, [steam_id] + arguments)

		if channel != CHANNEL.DISPLAY:
			pass


	if !Network.is_offline_lobby:
		for id in target_ids:
			if id != steam_id:
				var send_type = Steam.NETWORKING_SEND_RELIABLE
				match channel:
					CHANNEL.MAIN: send_type = Steam.NETWORKING_SEND_RELIABLE
					CHANNEL.COMMUNICATION: send_type = Steam.NETWORKING_SEND_UNRELIABLE_NO_DELAY
					CHANNEL.HEAVY: send_type = Steam.NETWORKING_SEND_RELIABLE
				send_type |= Steam.NETWORKING_SEND_AUTORESTART_BROKEN_SESSION
				Steam.sendMessageToUser(id, packed_data, send_type, channel)

func send_direct_display(target_id: int, node: MultiVector3Networker, contents: PackedFloat32Array):
	if !is_instance_valid(node):
		push_error("Tried to send direct display data to a non-existant node.")
		return

	var data: Dictionary = {
		"node_path": node.get_path(), 
		"contents": contents
	}

	var packed_data: PackedByteArray
	packed_data.append_array(var_to_bytes(data))


	if target_id == steam_id:
		node.RPC_recieve_data(target_id, contents)
	else:
		Steam.sendMessageToUser(target_id, packed_data, Steam.NETWORKING_SEND_UNRELIABLE_NO_DELAY | Steam.NETWORKING_SEND_AUTORESTART_BROKEN_SESSION, CHANNEL.DISPLAY)

func read_direct_display():
	var messages: Array = Steam.receiveMessagesOnChannel(CHANNEL.DISPLAY, MESSAGE_READ_LIMIT)

	if messages.is_empty(): return
	for message in messages:
		if message.is_empty() or message == null:
			push_warning("Read an empty message with non-zero size!")
		else:
			if paused:
				continue

			var payload: Dictionary = bytes_to_var(message.payload)
			var message_sender: int = message.identity
			var message_number: int = message.message_number

			var node: MultiVector3Networker = get_node_or_null(payload.node_path)
			var contents = payload.contents

			if !is_instance_valid(node):
				continue

			node.RPC_recieve_data(message_sender, contents)

func read_messages(channel: CHANNEL):
	var messages: Array = Steam.receiveMessagesOnChannel(channel, MESSAGE_READ_LIMIT)

	if messages.is_empty(): return
	if channel != CHANNEL.DISPLAY:
		pass

	for message in messages:
		if message.is_empty() or message == null:
			push_warning("Read an empty message with non-zero size!")
		else:
			var payload: Dictionary = {}
			if channel == CHANNEL.HEAVY:
				payload = bytes_to_var(message.payload.decompress_dynamic(-1, FileAccess.COMPRESSION_FASTLZ))
			else:
				payload = bytes_to_var(message.payload)
			var message_sender: int = message.identity
			var message_number: int = message.message_number

			var node = get_node_or_null(payload.node_path)
			var method = payload.method
			var arguments = payload.arguments


			if channel != CHANNEL.DISPLAY:
				pass



			if paused:
				if channel != CHANNEL.DISPLAY and channel != CHANNEL.COMMUNICATION:
					print("Node '%s' WAS found trying to call method '%s' with '%s', but network events are paused!" % [payload.node_path, method, arguments])
					payload.message_sender = message_sender
					try_again_buffer.append(payload)
				continue


			if !lobby_verified_members.has(message_sender) and !always_permitted_methods.has(method):
				continue

			if !node:

				if channel != CHANNEL.DISPLAY:
					push_error("Node '%s' not found while trying to call method '%s' with '%s'." % [payload.node_path, method, arguments])
					payload.message_sender = message_sender
					try_again_buffer.append(payload)
				continue

			if !node.has_method(method):
				push_error("Method '%s' does not exist on node '%s'." % [method, node])
				continue

			if !method.begins_with("RPC_"):
				push_error("Tried calling non-RPC method '%s' on '%s'. Add RPC_ to start of function name." % [method, node])
				continue

			node.callv(method, [message_sender] + arguments)

func buffer_sort(a, b):
	var a_time: int = a.ordering
	var b_time: int = b.ordering
	if a_time < b_time:
		return true
	return false

func make_p2p_handshake() -> void :
	print("Sending P2P handshake!")
	send(0, self, "RPC_receive_p2p_handshake", ["Hello from " + steam_displayname + "!"], CHANNEL.MAIN)

func RPC_receive_p2p_handshake(_remote_id: int, message: String) -> void :
	print("Received P2P handshake: ", message)
	determine_host()
	get_lobby_members()

func _on_network_messages_session_request(remote_id: int) -> void :
	Steam.acceptSessionWithUser(remote_id)
	make_p2p_handshake()

func _on_network_messages_session_failed(remote_id: int, session_error: int, state: int, debug_msg: String) -> void :
	push_warning("Network session failed with %s! %s %s %s" % [remote_id, session_error, state, debug_msg])
	Steam.closeSessionWithUser(remote_id)


	if lobby_id != 0 and has_member(remote_id) and remote_id != steam_id:
		send(remote_id, self, "RPC_recieve_p2p_handshake", ["Reconnecting from " + steam_displayname + "!"])


func get_default_lobby_name() -> String:
	return steam_displayname + "'s Lobby"

func create_lobby(parameters: Dictionary):
	if lobby_id != 0:
		popup_warning("Already in a lobby!")
		return

	lobby_name = parameters.get("name", lobby_name)
	lobby_type = parameters.get("type", lobby_type)
	lobby_key = parameters.get("key", lobby_key)
	lobby_password = parameters.get("password", "")
	lobby_member_limit = parameters.get("limit", lobby_member_limit)
	Steam.createLobby(lobby_type, lobby_member_limit)

func _on_lobby_created(status: int, this_lobby_id: int) -> void :
	if status != 1:
		popup_warning("Wasn't able to create lobby: %s\n\n\t\tYou may be offline on Steam."\
		%status)
		return

	is_host = true
	lobby_id = this_lobby_id
	print("Created a lobby: ", lobby_id)

	Steam.setLobbyJoinable(lobby_id, true)

	Steam.setLobbyData(lobby_id, "name", lobby_name)
	Steam.setLobbyData(lobby_id, "password_protected", str( !lobby_password.is_empty()))
	Steam.setLobbyData(lobby_id, "mode_name", "___")
	Steam.setLobbyData(lobby_id, "level_name", "___")
	Steam.setLobbyData(lobby_id, "status", "NOT STARTED")
	Steam.setLobbyData(lobby_id, "key", lobby_key)
	Steam.setLobbyData(lobby_id, "version", ProjectSettings.get_setting("application/config/version"))

	var set_relay: bool = Steam.allowP2PPacketRelay(true)
	print("Allowing Steam to be relay backup: ", set_relay)


func join_lobby(this_lobby_id: int):
	print("Attempting to join lobby ", this_lobby_id)

	if lobby_id != 0:
		popup_warning("Already in a lobby!")
		return

	if lobby_id == this_lobby_id:
		popup_warning("Already in this lobby!")
		return

	Steam.requestLobbyData(this_lobby_id)
	await Steam.lobby_data_update

	if Steam.getLobbyData(this_lobby_id, "version") != ProjectSettings.get_setting("application/config/version"):
		popup_warning("Game version mismatch.\nLobby version: %s\nYour version: %s" %\
		[Steam.getLobbyData(this_lobby_id, "version"), ProjectSettings.get_setting("application/config/version")])
		return

	lobby_id = this_lobby_id

	if Steam.getLobbyData(this_lobby_id, "password_protected") == "true":
		popup_password_entry()
		return

	Globals.show_buffering_screen()
	lobby_members.clear()

	Steam.joinLobby(this_lobby_id)

func _on_lobby_joined(this_lobby_id: int, _permissions: int, _locked: bool, response: int) -> void :
	if response == Steam.CHAT_ROOM_ENTER_RESPONSE_SUCCESS:


		print("Joined lobby!")
		get_lobby_members()
		make_p2p_handshake()

		send(1, self, "RPC_request_entry", [entered_password])

		return

	var fail_reason: String = "Unknown?"
	match response:
		Steam.CHAT_ROOM_ENTER_RESPONSE_DOESNT_EXIST: fail_reason = "This lobby no longer exists."
		Steam.CHAT_ROOM_ENTER_RESPONSE_NOT_ALLOWED: fail_reason = "You don't have permission to join this lobby."
		Steam.CHAT_ROOM_ENTER_RESPONSE_FULL: fail_reason = "The lobby is now full."
		Steam.CHAT_ROOM_ENTER_RESPONSE_ERROR: fail_reason = "Something unexpected happened!"
		Steam.CHAT_ROOM_ENTER_RESPONSE_BANNED: fail_reason = "You are banned from this lobby."
		Steam.CHAT_ROOM_ENTER_RESPONSE_LIMITED: fail_reason = "You cannot join due to having a limited account."
		Steam.CHAT_ROOM_ENTER_RESPONSE_CLAN_DISABLED: fail_reason = "This lobby is locked or disabled."
		Steam.CHAT_ROOM_ENTER_RESPONSE_COMMUNITY_BAN: fail_reason = "This lobby is community locked."
		Steam.CHAT_ROOM_ENTER_RESPONSE_MEMBER_BLOCKED_YOU: fail_reason = "A user in the lobby has blocked you from joining."
		Steam.CHAT_ROOM_ENTER_RESPONSE_YOU_BLOCKED_MEMBER: fail_reason = "A user you have blocked is in the lobby."

	var full_reason = "Failed to join lobby for reason: %s Please retry." % [fail_reason]
	leave_lobby()
	popup_warning(full_reason)

func RPC_request_entry(remote_id: int, remote_entered_password: String):
	if !is_host: return
	print("%s has requested entry." % [Steam.getFriendPersonaName(remote_id)])
	var member_denied_entry: bool = false





	if remote_id != Network.steam_id:
		if SaveSystem.settings_banned_users.has(remote_id):
			member_denied_entry = true

		if !lobby_password.is_empty() and remote_entered_password != lobby_password:
			member_denied_entry = true

		if !Steam.userHasLicenseForApp(remote_id, APPID):
			member_denied_entry = true

	if member_denied_entry:
		print("%s has been denied entry." % [Steam.getFriendPersonaName(remote_id)])
		Network.send(0, self, "RPC_deny_entry", [remote_id])
	else:

		var level: Level = Globals.get_level()
		if level and level.gamemode.current_phase != GamemodeManager.PHASE.WAITINGROOM:
			var displayname: String = Steam.getFriendPersonaName(remote_id)
			print("%s has been waitlisted for entry." % [displayname])
			lobby_waitlisted_members.append(remote_id)
			Network.send(remote_id, self, "RPC_display_waitlisted_status")
			Globals.send_system_message(0, "%s is trying to join..." % displayname)
		else:
			print("%s has been granted entry." % [Steam.getFriendPersonaName(remote_id)])
			lobby_verified_members.append(remote_id)

			while !lobby_members.has(remote_id):
				get_lobby_members()
			Network.send(0, self, "RPC_update_verified_members", [lobby_verified_members])
			Network.send(remote_id, self, "RPC_entry_granted")

func RPC_display_waitlisted_status(remote_id: int):
	if !is_member_host(remote_id): return

	Globals.main.waitlisted_popup.visible = true
	if Globals.timer:
		Globals.timer.stop()

func grant_entry_to_waitlisted_members():
	if !is_host: return

	print("Granting entry to waitlisted: ", lobby_waitlisted_members)

	for id in lobby_waitlisted_members:
		lobby_verified_members.append(id)

		while !lobby_members.has(id):
			get_lobby_members()
		Network.send(0, self, "RPC_update_verified_members", [lobby_verified_members])
		Network.send(id, self, "RPC_entry_granted")
	lobby_waitlisted_members.clear()

func RPC_entry_granted(remote_id: int):

	if !is_member_host(remote_id): return

	print("I AM BEING GRANTED ENTRY!")
	var preferences: Dictionary = {}
	preferences.pref_bandit = SaveSystem.get_preferences(0)
	preferences.pref_police = SaveSystem.get_preferences(1)
	send(1, self, "RPC_add_member_preferences", [preferences])
	entered_gamespace.emit()

func RPC_update_verified_members(remote_id: int, new_verified_members: Array):
	if !is_member_host(remote_id): return
	lobby_verified_members = new_verified_members
	print("NEW VERIFIED MEMBERS: ", lobby_verified_members)

func RPC_add_member_preferences(remote_id: int, preferences: Dictionary):
	print("adding member preferences!")
	if !is_host: return
	lobby_member_preferences[remote_id] = preferences
	Network.send(0, self, "RPC_update_member_preferences", [lobby_member_preferences])
	spawn_and_catchup_member(remote_id)

func RPC_update_member_preferences(remote_id: int, new_lobby_member_preferences: Dictionary):

	if !Network.is_member_host(remote_id): return
	lobby_member_preferences = new_lobby_member_preferences.duplicate(true)

func spawn_and_catchup_member(member_id: int):
	if is_host:
		var player = Globals.spawn_player(member_id)
		if member_id != steam_id:
			Globals.main.world.catchup_member(member_id)

func are_all_members_confirmed() -> bool:
	for member_id in lobby_members:
		var member_has_player: bool = false
		for player: Player in Globals.get_all_players():
			if member_id == player.id:
				member_has_player = true
				break
		if !member_has_player:
			return false
	return true

func _on_lobby_join_requested(this_lobby_id: int, friend_id: int) -> void :

	var owner_name: String = Steam.getFriendPersonaName(friend_id)

	print("Joining %s's lobby..." % owner_name)


	join_lobby(this_lobby_id)


func leave_lobby() -> void :
	if lobby_id == 0:
		push_warning("Cannot leave lobby- not in a lobby!")
		return

	Steam.leaveLobby(lobby_id)
	for this_member in lobby_members:
		if this_member != steam_id:
			Steam.closeSessionWithUser(this_member)

	lobby_id = 0
	lobby_host_id = 0
	is_host = false
	is_offline_lobby = false
	lobby_members.clear()
	lobby_verified_members.clear()
	lobby_member_preferences.clear()
	lobby_waitlisted_members.clear()
	Globals.additional_client_permissions = false
	exited_gamespace.emit()
	Overlay.clear_tip_cache()

	Globals.hide_buffering_screen()

	print("Left lobby!")


func set_lobby_name(new_lobby_name: String) -> void :
	if lobby_id == 0 or !is_host: return
	lobby_name = new_lobby_name
	Steam.setLobbyData(lobby_id, "name", new_lobby_name)

func get_lobby_name() -> String:
	if lobby_id == 0:
		return ""
	elif is_host:
		return lobby_name
	else:
		return Steam.getLobbyData(lobby_id, "name")

func get_lobby_members() -> void :
	lobby_members.clear()

	if is_offline_lobby:
		lobby_members = [Network.steam_id]
		lobby_members_updated.emit(lobby_members)
		return

	var member_count: int = Steam.getNumLobbyMembers(lobby_id)

	for this_member in range(0, member_count):
		var member_steam_id: int = Steam.getLobbyMemberByIndex(lobby_id, this_member)

		lobby_members.append(member_steam_id)

	for this_member in lobby_member_preferences.keys():
		if !lobby_members.has(this_member):
			lobby_member_preferences.erase(this_member)

	lobby_members_updated.emit(lobby_members)

func _on_persona_change(this_steam_id: int, _flag: int) -> void :
	if lobby_id != 0 and lobby_members.has(this_steam_id):

		get_lobby_members()

func _on_lobby_chat_update(_this_lobby_id: int, change_id: int, _making_change_id: int, chat_state: int) -> void :

	var changer_name: String = Steam.getFriendPersonaName(change_id)
	var final_message: String = ""


	if chat_state == Steam.CHAT_MEMBER_STATE_CHANGE_ENTERED:
		final_message = "%s joined." % changer_name


	elif chat_state == Steam.CHAT_MEMBER_STATE_CHANGE_LEFT or chat_state == Steam.CHAT_MEMBER_STATE_CHANGE_DISCONNECTED:
		print("leaver: %s. host: %s" % [change_id, lobby_host_id])
		if is_host:

			var player: Player = Globals.get_player_by_id(change_id)
			if player and player.avatar:
				if player.avatar is Human:
					var all_items: Array[Item] = player.avatar.inventory.get_all_items()
					for item in all_items:
						Network.send(0, item, "RPC_detach", [0.0, Vector3.ZERO, true])
					Network.send(0, player.avatar, "RPC_kill")
					Globals.remove_human(player.avatar)
				elif player.avatar is SecurityCameraNavigator or player.avatar is LevelCamera:
					Globals.remove_object(player.avatar)

			if lobby_verified_members.has(change_id):
				lobby_verified_members.erase(change_id)
				Network.send(0, self, "RPC_update_verified_members", [lobby_verified_members])

			if lobby_waitlisted_members.has(change_id):
				lobby_waitlisted_members.erase(change_id)

			Globals.remove_player(change_id)
		if change_id == lobby_host_id:
			leave_lobby()
			popup_warning("Lobby host disconnected.")
		final_message = "%s left." % changer_name


	elif chat_state == Steam.CHAT_MEMBER_STATE_CHANGE_KICKED:
		final_message = "%s was kicked." % changer_name


	elif chat_state == Steam.CHAT_MEMBER_STATE_CHANGE_BANNED:
		final_message = "%s was banned." % changer_name


	else:
		final_message = "%s was changed." % changer_name


	print_rich("[color=red][b]%s[/b][/color]" % final_message)


	determine_host()
	get_lobby_members()



func handle_kick(id: int, reason: String = "Kicked from lobby.") -> void :
	if id == steam_id:
		leave_lobby()
		popup_warning(reason)
		return
	Steam.closeSessionWithUser(id)

func RPC_kick(remote_id: int, id: int) -> void :
	if !is_member_host(remote_id): return

	Globals.send_local_system_message("(%s was kicked...)" % Steam.getFriendPersonaName(id))
	print("%s was kicked" % Steam.getFriendPersonaName(id))
	handle_kick(id)

func RPC_ban(remote_id: int, id: int) -> void :
	if !is_member_host(remote_id): return
	if is_host:
		SaveSystem.settings_banned_users[id] = Steam.getFriendPersonaName(id)
		SaveSystem.save_settings()
		Signalbuffer.player_banned.emit(id)
	handle_kick(id, "Banned from lobby.")
	Globals.send_local_system_message("(%s was banned...)" % Steam.getFriendPersonaName(id))
	print("%s was banned" % Steam.getFriendPersonaName(id))

func RPC_deny_entry(remote_id: int, id: int) -> void :
	if !is_member_host(remote_id): return

	handle_kick(id, "Denied entry from lobby.")
	print("%s was denied entry" % Steam.getFriendPersonaName(id))
