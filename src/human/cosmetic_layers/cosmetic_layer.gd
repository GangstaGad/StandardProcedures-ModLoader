extends Node3D
class_name CosmeticLayer

@export var mesh_instance: MeshInstance3D
@export var skeleton: Skeleton3D
@export var jaw_bone: BoneAttachment3D
@export var gib_mesh: MeshInstance3D
@export var is_head: bool = false
@export var hide_clientside = false
@export var hide_buckle = false
@export var buckle_bone = ""
@export var for_display_only = false


@export_flags("ARMS", "LEGS") var generate_ik_for = 3
var armR_ik: SkeletonIK3D = null
var armL_ik: SkeletonIK3D = null
var legR_ik: SkeletonIK3D = null
var legL_ik: SkeletonIK3D = null

@export_category("Accessory")
@export var is_accessory = false
@export var display_skeleton: Skeleton3D
@export var accessory_bone_name = ""
@export var debris_name = ""

@export_category("Inventory")
@export var primary_weapon_holster_point: Marker3D
@export var shield_holster_point: Marker3D
@export var radio_holster_point: Marker3D
@export var rpg_holster_point: Marker3D

var type: CosmeticReference.TYPES = 0 as CosmeticReference.TYPES
var skin_color: Color = Color.WHITE
var eye_color: Color = Color.WHITE
var cloth_color: Color = Color(0.0, 0.0, 0.0, 0.0)
var _original_overrides: Dictionary = {}
var pattern1_index: int = 0
var pattern2_index: int = 0
var pattern3_index: int = 0
var pattern4_index: int = 0

var asset: Resource = null
var cosmetic_reference: CosmeticReference
var modifiers: Array = []

var visual_layer_manager: CosmeticLayerManager
var human: Human

func _ready() -> void :
	visible = false
	type = cosmetic_reference.type

	if !for_display_only:
		visual_layer_manager = get_parent().get_parent()
		human = visual_layer_manager.human

	if gib_mesh:
		gib_mesh.visible = false

	update_materials()

	await get_tree().process_frame

	if mesh_instance:
		if human.id == Network.steam_id and hide_clientside:
			mesh_instance.set_layer_mask_value(1, false)
			mesh_instance.set_layer_mask_value(4, true)
		mesh_instance.reparent(visual_layer_manager.skeleton_manager.RE_skeleton, false)
		mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh_instance.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
		mesh_instance.extra_cull_margin = 2.0

		if mesh_instance.custom_aabb.size == Vector3.ZERO:
			match type:
				CosmeticReference.TYPES.ACCESSORY:
					mesh_instance.custom_aabb.size = Vector3(0.5, 0.5, 0.5)
					mesh_instance.custom_aabb.position = Vector3(-0.25, -0.2, 1.6)
				CosmeticReference.TYPES.TOP:
					mesh_instance.custom_aabb.size = Vector3(2.0, 2.0, 2.0)
					mesh_instance.custom_aabb.position = Vector3(-1.0, -1.0, 0.5)
				CosmeticReference.TYPES.PANTS:
					mesh_instance.custom_aabb.size = Vector3(2.0, 2.0, 2.0)
					mesh_instance.custom_aabb.position = Vector3(-1.0, -1.0, -0.2)
				CosmeticReference.TYPES.HEAD:
					mesh_instance.custom_aabb.size = Vector3(0.5, 0.5, 0.5)
					mesh_instance.custom_aabb.position = Vector3(-0.25, -0.2, 1.6)
	if skeleton:
		for node in skeleton.get_children():
			if node is SkeletonModifier3D or node is BoneAttachment3D:
				node.reparent(visual_layer_manager.skeleton_manager.RE_skeleton, false)
				modifiers.append(node)

	process_mode = Node.PROCESS_MODE_DISABLED

func update_materials():
	for i in 2:
		await get_tree().process_frame
	if !mesh_instance: return
	if _original_overrides.is_empty():
		for surface_index in mesh_instance.mesh.get_surface_count():
			_original_overrides[surface_index] = mesh_instance.get_surface_override_material(surface_index)
	for surface_material_index in mesh_instance.mesh.get_surface_count():
		var surface_name_path = "surface_" + str(surface_material_index) + "/name"
		var surface_name = mesh_instance.mesh.get(surface_name_path)
		mesh_instance.mesh.resource_local_to_scene = true

		if surface_name == "skin" or surface_name == "sbp_skin":
			var new_skin_material = StandardMaterial3D.new()
			new_skin_material.resource_local_to_scene = true
			new_skin_material.albedo_color = skin_color
			new_skin_material.roughness = 0.6
			mesh_instance.set_surface_override_material(surface_material_index, new_skin_material)

		if surface_name == "eyes" or surface_name == "sbp_eyes":
			var new_eyes_material = StandardMaterial3D.new()
			new_eyes_material.resource_local_to_scene = true
			new_eyes_material.albedo_color = eye_color
			new_eyes_material.roughness = 0.25
			mesh_instance.set_surface_override_material(surface_material_index, new_eyes_material)

		if surface_name == "custom1" and cosmetic_reference.pattern_list_1.size() > 0:
			var custom_material = cosmetic_reference.pattern_list_1[clamp(pattern1_index, 0, cosmetic_reference.pattern_list_1.size() - 1)]
			mesh_instance.set_surface_override_material(surface_material_index, custom_material)

		if surface_name == "custom2" and cosmetic_reference.pattern_list_2.size() > 0:
			var custom_material = cosmetic_reference.pattern_list_2[clamp(pattern2_index, 0, cosmetic_reference.pattern_list_2.size() - 1)]
			mesh_instance.set_surface_override_material(surface_material_index, custom_material)

		if surface_name == "custom3" and cosmetic_reference.pattern_list_3.size() > 0:
			var custom_material = cosmetic_reference.pattern_list_3[clamp(pattern3_index, 0, cosmetic_reference.pattern_list_3.size() - 1)]
			mesh_instance.set_surface_override_material(surface_material_index, custom_material)

		if surface_name == "custom4" and cosmetic_reference.pattern_list_4.size() > 0:
			var custom_material = cosmetic_reference.pattern_list_4[clamp(pattern4_index, 0, cosmetic_reference.pattern_list_4.size() - 1)]
			mesh_instance.set_surface_override_material(surface_material_index, custom_material)

	for surface_material_index in mesh_instance.mesh.get_surface_count():
		var tint_surface_name = mesh_instance.mesh.get("surface_" + str(surface_material_index) + "/name")
		if tint_surface_name == "skin" or tint_surface_name == "sbp_skin" or tint_surface_name == "eyes" or tint_surface_name == "sbp_eyes":
			continue
		var is_custom_surface: bool = false
		if tint_surface_name == "custom1":
			is_custom_surface = cosmetic_reference.pattern_list_1.size() > 0
		elif tint_surface_name == "custom2":
			is_custom_surface = cosmetic_reference.pattern_list_2.size() > 0
		elif tint_surface_name == "custom3":
			is_custom_surface = cosmetic_reference.pattern_list_3.size() > 0
		elif tint_surface_name == "custom4":
			is_custom_surface = cosmetic_reference.pattern_list_4.size() > 0
		if cloth_color.a <= 0.0:
			if !is_custom_surface:
				var original_override: Material = _original_overrides.get(surface_material_index, null)
				mesh_instance.set_surface_override_material(surface_material_index, original_override)
			continue
		var base_material: Material = null
		if is_custom_surface:
			base_material = mesh_instance.get_surface_override_material(surface_material_index)
		else:
			base_material = _original_overrides.get(surface_material_index, null)
		if base_material == null:
			base_material = mesh_instance.mesh.surface_get_material(surface_material_index)
		var tinted_material: BaseMaterial3D = null
		if base_material is BaseMaterial3D:
			tinted_material = base_material.duplicate()
			tinted_material.albedo_color = Color(cloth_color.r, cloth_color.g, cloth_color.b, 1.0)
		elif base_material == null:
			tinted_material = StandardMaterial3D.new()
			tinted_material.albedo_color = Color(cloth_color.r, cloth_color.g, cloth_color.b, 1.0)
		if tinted_material:
			tinted_material.resource_local_to_scene = true
			mesh_instance.set_surface_override_material(surface_material_index, tinted_material)
