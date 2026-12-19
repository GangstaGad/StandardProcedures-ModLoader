extends Node3D
class_name CosmeticLayerManager

@onready var human: Human = $".."
@onready var visual_layers: Node3D = $visual_layers
@onready var skeleton_manager: SkeletonManager = $RE_demo_man_v2
@onready var skeleton: Skeleton3D = $RE_demo_man_v2 / demo_man_rig_v2 / Skeleton3D


var team: int = 0

var pants_type: int = 0
var pants_pattern1_index = 0
var pants_pattern2_index = 0
var pants_pattern3_index = 0
var pants_pattern4_index = 0
const pants_type_lookup = [
	[
		preload("res://human/cosmetic_layers/hostage/pants/h_formal_pants_REF.tres"), 

	], 
	[
		preload("res://human/cosmetic_layers/bandit/pants/b_track_pants_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/pants/b_track_pants_b_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/pants/b_chino_pants_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/pants/b_chino_pants_b_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/pants/b_jeans_pants_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/pants/b_jeans_pants_b_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/pants/b_dress_pants_REF.tres"), 

	], 
	[
		preload("res://human/cosmetic_layers/police/pants/p_pants_a_c_REF.tres"), 
		preload("res://human/cosmetic_layers/police/pants/obr/p_pants_a_o_REF.tres"), 
		preload("res://human/cosmetic_layers/police/pants/p_pants_demi_c_REF.tres"), 


	]
]

var top_type: int = 0
var top_pattern1_index = 0
var top_pattern2_index = 0
var top_pattern3_index = 0
var top_pattern4_index = 0
const top_type_lookup = [
	[

		preload("res://human/cosmetic_layers/hostage/tops/h_formal_jacket_db_REF.tres"), 


	], 
	[
		preload("res://human/cosmetic_layers/bandit/tops/b_leather_jacket_a_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/tops/b_leather_jacket_b_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/tops/b_leather_jacket_c_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/tops/b_leather_jacket_d_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/tops/b_jacket_a_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/tops/b_jacket_b_REF.tres"), 

		preload("res://human/cosmetic_layers/bandit/tops/b_jacket_d_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/tops/b_denim_jacket_a_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/tops/b_denim_jacket_b_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/tops/b_track_jacket_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/tops/b_track_jacket_ss_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/tops/b_leather_coat_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/tops/b_leather_coat_b_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/tops/b_shirt_rolled_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/tops/b_shirt_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/tops/b_sweatshirt_a_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/tops/b_sweatshirt_b_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/tops/b_coveralls_top_REF.tres"), 



	], 
	[


		preload("res://human/cosmetic_layers/police/tops/p_top_vera_c_REF.tres"), 
		preload("res://human/cosmetic_layers/police/tops/p_top_vera_ss_c_REF.tres"), 


		preload("res://human/cosmetic_layers/police/tops/p_top_kaskad_REF.tres"), 
		preload("res://human/cosmetic_layers/police/tops/p_top_kaskad_ss_REF.tres"), 


		preload("res://human/cosmetic_layers/police/tops/p_top_lv_REF.tres"), 
		preload("res://human/cosmetic_layers/police/tops/p_top_lv_ss_REF.tres"), 


		preload("res://human/cosmetic_layers/police/tops/p_top_bzh_REF.tres"), 
		preload("res://human/cosmetic_layers/police/tops/p_top_bzh_ss_REF.tres"), 
		preload("res://human/cosmetic_layers/police/tops/p_top_kora_REF.tres"), 
		preload("res://human/cosmetic_layers/police/tops/p_top_kora_ss_REF.tres"), 
		preload("res://human/cosmetic_layers/police/tops/p_demi_c_REF.tres"), 
		preload("res://human/cosmetic_layers/police/tops/p_demi_vera_c_REF.tres"), 
		preload("res://human/cosmetic_layers/police/tops/p_demi_bzh_c_REF.tres")
	]
]
var accessory_type: int = 0
var accessory_pattern1_index = 0
var accessory_pattern2_index = 0
var accessory_pattern3_index = 0
var accessory_pattern4_index = 0
const accessory_type_lookup = [
	[
		preload("res://human/cosmetic_layers/hostage/accessories/h_sack_REF.tres")
	], 
	[
		preload("res://human/cosmetic_layers/bandit/accessories/b_empty_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/accessories/b_sigaretka_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/accessories/b_rings_REF.tres"), 
	], 
	[
		preload("res://human/cosmetic_layers/police/accessories/p_vityaz_REF.tres"), 
		preload("res://human/cosmetic_layers/police/accessories/p_vityaz_visorless_REF.tres"), 


		preload("res://human/cosmetic_layers/police/accessories/p_sfera_REF.tres"), 
		preload("res://human/cosmetic_layers/police/accessories/p_stsh_REF.tres"), 
		preload("res://human/cosmetic_layers/police/accessories/p_kolpak_REF.tres"), 
		preload("res://human/cosmetic_layers/police/accessories/p_titan_visor_REF.tres"), 
		preload("res://human/cosmetic_layers/police/accessories/p_titan_REF.tres"), 
	]
]

var hostage_pool_army: Array = [

	[
		null
	], 

	[
		preload("res://human/cosmetic_layers/hostage/tops/h_army_jacket_a_REF.tres"), 
		preload("res://human/cosmetic_layers/hostage/tops/h_top_shirtless_REF.tres"), 
	], 

	[

		preload("res://human/cosmetic_layers/hostage/pants/h_army_pants_a_REF.tres"), 
	]
]
var hostage_pool_worker: Array = [

	[
		null
	], 

	[
		preload("res://human/cosmetic_layers/hostage/tops/h_worker_jacket_a_REF.tres"), 
		preload("res://human/cosmetic_layers/hostage/tops/h_worker_jacket_b_REF.tres"), 
		preload("res://human/cosmetic_layers/hostage/tops/h_top_shirtless_REF.tres"), 
		preload("res://human/cosmetic_layers/hostage/tops/h_coveralls_top_REF.tres"), 
		preload("res://human/cosmetic_layers/hostage/tops/h_coveralls_top_b_REF.tres"), 
	], 

	[
		preload("res://human/cosmetic_layers/hostage/pants/h_jeans_pants_REF.tres"), 
		preload("res://human/cosmetic_layers/hostage/pants/h_track_pants_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/pants/b_sweat_pants_REF.tres"), 
	]
]
var hostage_pool_casual: Array = [

	[
		null
	], 

	[

		preload("res://human/cosmetic_layers/hostage/tops/h_casual_shirt_b_REF.tres"), 
		preload("res://human/cosmetic_layers/hostage/tops/h_casual_jacket_a_REF.tres"), 
		preload("res://human/cosmetic_layers/hostage/tops/h_leather_jacket_a_REF.tres"), 
		preload("res://human/cosmetic_layers/hostage/tops/h_track_jacket_a_REF.tres"), 
	], 

	[
		preload("res://human/cosmetic_layers/bandit/pants/b_jeans_pants_b_REF.tres"), 
		preload("res://human/cosmetic_layers/bandit/pants/b_chino_pants_REF.tres"), 
		preload("res://human/cosmetic_layers/hostage/pants/h_jeans_pants_REF.tres"), 
		preload("res://human/cosmetic_layers/hostage/pants/h_track_pants_REF.tres"), 
	]
]
var hostage_pool_suits: Array = [

	[
		null
	], 

	[

		preload("res://human/cosmetic_layers/hostage/tops/h_formal_jacket_db_REF.tres"), 
		preload("res://human/cosmetic_layers/hostage/tops/h_formal_shirt_REF.tres"), 
	], 

	[
		preload("res://human/cosmetic_layers/hostage/pants/h_formal_pants_REF.tres"), 
	]
]
var vip_pool: Array = [
	[
		preload("res://human/cosmetic_layers/bandit/accessories/b_rings_REF.tres"), 
	], 
	[
		preload("res://human/cosmetic_layers/hostage/tops/vip/h_boss_jacket_a_REF.tres"), 
		preload("res://human/cosmetic_layers/hostage/tops/vip/h_boss_jacket_b_REF.tres"), 
	], 
	[
		preload("res://human/cosmetic_layers/hostage/pants/vip/h_boss_pants_a_REF.tres")
	]
]

const HEAD = preload("res://human/cosmetic_layers/head_balaclava_REF.tres")
const HEAD_VIP = preload("res://human/cosmetic_layers/head_bestuzhev_REF.tres")
const GASMASK = preload("res://human/cosmetic_layers/police/accessories/gasmask_accessory_REF.tres")
const SACK = preload("res://human/cosmetic_layers/hostage/accessories/h_sack_REF.tres")

@export var skin_color_gradient: Gradient
@export var eye_color_gradient: Gradient
var skin_color: Color = Color.WHITE
var eye_color: Color = Color.WHITE
var top_cloth_color: Color = Color(0.0, 0.0, 0.0, 0.0)
var pants_cloth_color: Color = Color(0.0, 0.0, 0.0, 0.0)
var accessory_cloth_color: Color = Color(0.0, 0.0, 0.0, 0.0)

var no_randomize: bool = false
var pants_locked: bool = false

func _ready() -> void :
	await get_tree().process_frame

	team = human.team

	var player: Player = Globals.get_player_by_id(human.id)
	if player and Network.lobby_member_preferences.has(human.id):
		var pref = {}
		if team == GamemodeManager.TEAM.BANDIT:
			pref = Network.lobby_member_preferences[human.id].pref_bandit
		elif team == GamemodeManager.TEAM.POLICE:
			pref = Network.lobby_member_preferences[human.id].pref_police


		skin_color = skin_color_gradient.sample(pref.pref_skin_tones)
		eye_color = eye_color_gradient.sample(pref.pref_eye_colors)
		if pref.get("pref_top_color_enabled", false):
			top_cloth_color = pref.get("pref_top_colors", Color(1.0, 1.0, 1.0, 1.0))
		else:
			top_cloth_color = Color(0.0, 0.0, 0.0, 0.0)
		if pref.get("pref_pants_color_enabled", false):
			pants_cloth_color = pref.get("pref_pants_colors", Color(1.0, 1.0, 1.0, 1.0))
		else:
			pants_cloth_color = Color(0.0, 0.0, 0.0, 0.0)
		if pref.get("pref_accessory_color_enabled", false):
			accessory_cloth_color = pref.get("pref_accessory_colors", Color(1.0, 1.0, 1.0, 1.0))
		else:
			accessory_cloth_color = Color(0.0, 0.0, 0.0, 0.0)


		top_type = pref.pref_top_types
		pants_type = pref.pref_pants_types
		accessory_type = pref.pref_accessory_types


		top_pattern1_index = pref.pref_top_pattern1_indices
		top_pattern2_index = pref.pref_top_pattern2_indices
		top_pattern3_index = pref.pref_top_pattern3_indices
		top_pattern4_index = pref.pref_top_pattern4_indices

		pants_pattern1_index = pref.pref_pants_pattern1_indices
		pants_pattern2_index = pref.pref_pants_pattern2_indices
		pants_pattern3_index = pref.pref_pants_pattern3_indices
		pants_pattern4_index = pref.pref_pants_pattern4_indices

		accessory_pattern1_index = pref.pref_accessory_pattern1_indices
		accessory_pattern2_index = pref.pref_accessory_pattern2_indices
		accessory_pattern3_index = pref.pref_accessory_pattern3_indices
		accessory_pattern4_index = pref.pref_accessory_pattern4_indices

	elif !no_randomize:
		var rand = RandomNumberGenerator.new()
		rand.seed = hash(human.name)
		top_type = rand.randi_range(0, top_type_lookup[team].size() - 1)
		pants_type = rand.randi_range(0, pants_type_lookup[team].size() - 1)
		accessory_type = rand.randi_range(0, accessory_type_lookup[team].size() - 1)

		skin_color = skin_color_gradient.sample(rand.randf_range(0.0, 1.0))
		eye_color = eye_color_gradient.sample(rand.randf_range(0.0, 1.0))

	spawn_cosmetic_layers()

	await get_tree().process_frame

	var radio_holster_point: Node3D = find_holster_point("radio")
	if radio_holster_point:
		human.radio_point_target = radio_holster_point

func get_layer(idx: int) -> CosmeticLayer:
	return visual_layers.get_child(idx)

func get_layers() -> Array[Node]:
	return visual_layers.get_children()

func get_layers_of_type(type: CosmeticReference.TYPES) -> Array[CosmeticLayer]:
	var result: Array[CosmeticLayer] = []
	for visual_layer: CosmeticLayer in get_layers():
		if visual_layer.type == type:
			result.push_back(visual_layer)
	return result

func get_layer_of_type(idx: int, type: CosmeticReference.TYPES) -> CosmeticLayer:
	var layers: Array[CosmeticLayer] = get_layers_of_type(type)
	if layers.is_empty():
		return null
	return layers[idx]

func remove_layer(idx: int) -> void :
	var visual_layer: CosmeticLayer = visual_layers.get_child(idx)
	if is_instance_valid(visual_layer):
		free_layer(visual_layer)

func remove_layers():
	for visual_layer: CosmeticLayer in get_layers():
		free_layer(visual_layer)

func remove_layers_of_type(type: CosmeticReference.TYPES):
	for visual_layer: CosmeticLayer in get_layers():
		if visual_layer.type == type:
			free_layer(visual_layer)

func remove_layer_of_type(idx: int, type: CosmeticReference.TYPES):
	var visual_layer = get_layer_of_type(idx, type)
	if is_instance_valid(visual_layer):
		free_layer(visual_layer)

func free_layer(visual_layer: CosmeticLayer):
	if visual_layer.mesh_instance:
		visual_layer.mesh_instance.queue_free()
	for node in visual_layer.modifiers:
		if node is SkeletonModifier3D or node is BoneAttachment3D:
			node.queue_free()
	visual_layer.queue_free()

func spawn_top_layer(reference: CosmeticReference = null) -> CosmeticLayer:
	remove_layers_of_type(CosmeticReference.TYPES.TOP)

	var top_dict = Dictionary()
	if reference:
		top_dict.ref = reference
	top_dict.id = "top"
	top_dict.team = team
	top_dict.type = top_type
	top_dict.skin_color = skin_color
	top_dict.eye_color = eye_color
	top_dict.cloth_color = top_cloth_color
	top_dict.pattern1_index = top_pattern1_index
	top_dict.pattern2_index = top_pattern2_index
	top_dict.pattern3_index = top_pattern3_index
	top_dict.pattern4_index = top_pattern4_index

	var new_visual_layer: CosmeticLayer = add_visual_layer(top_dict)

	if new_visual_layer.cosmetic_reference.forced_pants_resource:
		pants_locked = true
		spawn_forced_pants_layer(new_visual_layer.hide_buckle, new_visual_layer.cosmetic_reference.forced_pants_resource)
	else:
		if pants_locked:
			pants_locked = false
			spawn_pants_layer(new_visual_layer.hide_buckle)
	return new_visual_layer

func spawn_pants_layer(hide_buckle: bool, reference: CosmeticReference = null) -> CosmeticLayer:
	if pants_locked: return
	remove_layers_of_type(CosmeticReference.TYPES.PANTS)

	var pants_dict = Dictionary()
	if reference:
		pants_dict.ref = reference
	pants_dict.id = "pants"
	pants_dict.team = team
	pants_dict.type = pants_type
	pants_dict.skin_color = skin_color
	pants_dict.eye_color = eye_color
	pants_dict.cloth_color = pants_cloth_color
	pants_dict.pattern1_index = pants_pattern1_index
	pants_dict.pattern2_index = pants_pattern2_index
	pants_dict.pattern3_index = pants_pattern3_index
	pants_dict.pattern4_index = pants_pattern4_index

	var pants_layer = add_visual_layer(pants_dict)
	if hide_buckle:
		var buckle_index = pants_layer.skeleton.find_bone(pants_layer.buckle_bone)
		if buckle_index != -1:
			pants_layer.skeleton.set_bone_pose_position(buckle_index, Vector3.ZERO)

	return pants_layer

func spawn_forced_pants_layer(hide_buckle: bool, reference: CosmeticReference) -> CosmeticLayer:
	remove_layers_of_type(CosmeticReference.TYPES.PANTS)

	var pants_dict = Dictionary()
	pants_dict.ref = reference
	pants_dict.id = "pants"
	pants_dict.team = team
	pants_dict.type = pants_type
	pants_dict.skin_color = skin_color
	pants_dict.eye_color = eye_color
	pants_dict.cloth_color = top_cloth_color
	pants_dict.pattern1_index = top_pattern1_index
	pants_dict.pattern2_index = top_pattern2_index
	pants_dict.pattern3_index = top_pattern3_index
	pants_dict.pattern4_index = top_pattern4_index

	var pants_layer = add_visual_layer(pants_dict)
	if hide_buckle:
		var buckle_index = pants_layer.skeleton.find_bone(pants_layer.buckle_bone)
		if buckle_index != -1:
			pants_layer.skeleton.set_bone_pose_position(buckle_index, Vector3.ZERO)

	return pants_layer

func spawn_accessory_layer(reference: CosmeticReference = null) -> CosmeticLayer:
	remove_layers_of_type(CosmeticReference.TYPES.ACCESSORY)

	var accessory_dict = Dictionary()
	if reference:
		accessory_dict.ref = reference
	accessory_dict.id = "accessory"
	accessory_dict.team = team
	accessory_dict.type = accessory_type
	accessory_dict.skin_color = skin_color
	accessory_dict.eye_color = eye_color
	accessory_dict.cloth_color = accessory_cloth_color
	accessory_dict.pattern1_index = accessory_pattern1_index
	accessory_dict.pattern2_index = accessory_pattern2_index
	accessory_dict.pattern3_index = accessory_pattern3_index
	accessory_dict.pattern4_index = accessory_pattern4_index

	var new_visual_layer = add_visual_layer(accessory_dict)
	skeleton.do_sneer = new_visual_layer.is_in_group("cause_sneer")
	return new_visual_layer

func spawn_head_layer() -> CosmeticLayer:
	remove_layers_of_type(CosmeticReference.TYPES.HEAD)

	var head_dict = Dictionary()
	head_dict.id = "head"
	head_dict.skin_color = skin_color
	head_dict.eye_color = eye_color

	var new_layer = add_visual_layer(head_dict)
	skeleton.head_mesh = new_layer.mesh_instance
	return new_layer

func spawn_gasmask_layer() -> CosmeticLayer:
	var a: Array[CosmeticLayer] = get_layers_of_type(CosmeticReference.TYPES.ACCESSORY)
	for cosmetic_layer: CosmeticLayer in a:
		if cosmetic_layer.cosmetic_reference.remove_with_gasmask:
			free_layer(cosmetic_layer)

	var gasmask_dict = Dictionary()
	gasmask_dict.id = "gasmask"
	gasmask_dict.skin_color = skin_color
	gasmask_dict.eye_color = eye_color

	var new_layer = add_visual_layer(gasmask_dict)
	return new_layer

func spawn_sack_layer() -> CosmeticLayer:
	var sack_dict = Dictionary()
	sack_dict.id = "sack"
	sack_dict.skin_color = skin_color
	sack_dict.eye_color = eye_color

	var new_layer = add_visual_layer(sack_dict)
	return new_layer

func spawn_head_vip_layer() -> CosmeticLayer:
	var head_dict = Dictionary()
	head_dict.id = "head_vip"
	head_dict.skin_color = skin_color
	head_dict.eye_color = eye_color

	var new_layer = add_visual_layer(head_dict)
	skeleton.head_mesh = new_layer.mesh_instance
	return new_layer

func spawn_cosmetic_layers() -> void :
	print("Creating cosmetic layers for ", Globals.get_displayname_by_id(human.id))

	var top_layer: CosmeticLayer = spawn_top_layer()
	if !pants_locked:
		spawn_pants_layer(top_layer.hide_buckle)
	spawn_accessory_layer()
	spawn_head_layer()

func RPC_spawn_hostage_cosmetic_layers(remote_id: int, bracket_idx: int, rand_seed: int, is_military: bool) -> void :
	var accessory_cosmetic_ref: CosmeticReference = null
	var top_cosmetic_ref: CosmeticReference = null
	var pants_cosmetic_ref: CosmeticReference = null

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = rand_seed

	var pool: Array = hostage_pool_casual
	match bracket_idx:
		0:
			if is_military:
				pool = hostage_pool_army
			else:
				pool = hostage_pool_worker
		1:
			pool = hostage_pool_casual
		2:
			pool = hostage_pool_suits

	accessory_cosmetic_ref = pool[0][rng.randi_range(0, pool[0].size() - 1)]
	top_cosmetic_ref = pool[1][rng.randi_range(0, pool[1].size() - 1)]
	pants_cosmetic_ref = pool[2][rng.randi_range(0, pool[2].size() - 1)]

	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame

	var hide_buckle: bool = false
	if top_cosmetic_ref:
		top_pattern1_index = rng.randi_range(0, top_cosmetic_ref.pattern_list_1.size() - 1)
		top_pattern2_index = rng.randi_range(0, top_cosmetic_ref.pattern_list_2.size() - 1)
		top_pattern3_index = rng.randi_range(0, top_cosmetic_ref.pattern_list_3.size() - 1)
		top_pattern4_index = rng.randi_range(0, top_cosmetic_ref.pattern_list_4.size() - 1)
		hide_buckle = spawn_top_layer(top_cosmetic_ref).hide_buckle
	if pants_cosmetic_ref:
		pants_pattern1_index = rng.randi_range(0, pants_cosmetic_ref.pattern_list_1.size() - 1)
		pants_pattern2_index = rng.randi_range(0, pants_cosmetic_ref.pattern_list_2.size() - 1)
		pants_pattern3_index = rng.randi_range(0, pants_cosmetic_ref.pattern_list_3.size() - 1)
		pants_pattern4_index = rng.randi_range(0, pants_cosmetic_ref.pattern_list_4.size() - 1)
		spawn_pants_layer(hide_buckle, pants_cosmetic_ref)
	if accessory_cosmetic_ref:
		spawn_accessory_layer(accessory_cosmetic_ref)
	for layer: CosmeticLayer in get_layers_of_type(CosmeticReference.TYPES.HEAD):
		layer.mesh_instance.visible = false
	spawn_sack_layer()

func spawn_vip_cosmetic_layers(rand_seed: int):
	var accessory_cosmetic_ref: CosmeticReference = null
	var top_cosmetic_ref: CosmeticReference = null
	var pants_cosmetic_ref: CosmeticReference = null

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = rand_seed

	var pool: Array = vip_pool

	accessory_cosmetic_ref = pool[0][rng.randi_range(0, pool[0].size() - 1)]
	top_cosmetic_ref = pool[1][rng.randi_range(0, pool[1].size() - 1)]
	pants_cosmetic_ref = pool[2][rng.randi_range(0, pool[2].size() - 1)]

	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame

	skin_color = skin_color_gradient.sample(0.5)
	eye_color = eye_color_gradient.sample(0.0)

	remove_layers_of_type(CosmeticReference.TYPES.HEAD)
	remove_layers_of_type(CosmeticReference.TYPES.ACCESSORY)

	var hide_buckle: bool = false
	if top_cosmetic_ref:
		top_pattern1_index = rng.randi_range(0, top_cosmetic_ref.pattern_list_1.size() - 1)
		top_pattern2_index = rng.randi_range(0, top_cosmetic_ref.pattern_list_2.size() - 1)
		top_pattern3_index = rng.randi_range(0, top_cosmetic_ref.pattern_list_3.size() - 1)
		top_pattern4_index = rng.randi_range(0, top_cosmetic_ref.pattern_list_4.size() - 1)
		hide_buckle = spawn_top_layer(top_cosmetic_ref).hide_buckle
	if pants_cosmetic_ref:
		pants_pattern1_index = rng.randi_range(0, pants_cosmetic_ref.pattern_list_1.size() - 1)
		pants_pattern2_index = rng.randi_range(0, pants_cosmetic_ref.pattern_list_2.size() - 1)
		pants_pattern3_index = rng.randi_range(0, pants_cosmetic_ref.pattern_list_3.size() - 1)
		pants_pattern4_index = rng.randi_range(0, pants_cosmetic_ref.pattern_list_4.size() - 1)
		spawn_pants_layer(hide_buckle, pants_cosmetic_ref)
	if accessory_cosmetic_ref:
		spawn_accessory_layer(accessory_cosmetic_ref)

	spawn_head_vip_layer()

func add_visual_layer(data: Dictionary) -> CosmeticLayer:

	var cosmetic_reference: CosmeticReference
	if data.id == "head":
		cosmetic_reference = HEAD
	elif data.id == "head_vip":
		cosmetic_reference = HEAD_VIP
	elif data.id == "gasmask":
		cosmetic_reference = GASMASK
	elif data.id == "sack":
		cosmetic_reference = SACK
	else:
		var type_lookup = get(data.id + "_type_lookup")
		var team_type_lookup = type_lookup[clamp(data.team, 0, 2)]
		cosmetic_reference = team_type_lookup[clamp(data.type, 0, team_type_lookup.size() - 1)]

	if data.has("ref") and data.ref != null:
		cosmetic_reference = data.ref

	var asset: Resource = cosmetic_reference.visual_layer
	var visual_layer_instance = asset.instantiate()
	visual_layer_instance.skin_color = data.skin_color
	visual_layer_instance.eye_color = data.eye_color
	visual_layer_instance.cloth_color = data.get("cloth_color", Color(0.0, 0.0, 0.0, 0.0))
	visual_layer_instance.asset = asset
	visual_layer_instance.cosmetic_reference = cosmetic_reference

	if data.id != "head" and data.id != "gasmask" and data.id != "sack" and data.id != "head_vip":
		visual_layer_instance.pattern1_index = data.pattern1_index
		visual_layer_instance.pattern2_index = data.pattern2_index
		visual_layer_instance.pattern3_index = data.pattern3_index
		visual_layer_instance.pattern4_index = data.pattern4_index

	visual_layers.add_child(visual_layer_instance)
	return visual_layer_instance

func find_holster_point(id: String):
	for visual_layer in get_layers():
		if visual_layer.get(id + "_holster_point") != null:
			return visual_layer.get(id + "_holster_point")
	return null
