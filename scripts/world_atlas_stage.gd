extends Node3D
## Runtime 3D diorama behind the desktop World UI.
## Geometry and motion are presentation-only; all game state stays in desktop.gd.

const VIEW_WIDTH_PX := 1920.0
const VIEW_HEIGHT_PX := 832.0
const PAGE_OVERLAP_PX := 120.0
const CAMERA_ORTHO_HEIGHT := 20.0
const CAMERA_ELEVATION := 0.78539816339
const CAMERA_RISE := 27.5
const CAMERA_REACH := 27.5
const MAP_X_MIN := -23.4
const MAP_X_MAX := 69.4
const MAP_Z_MIN := -8.6
const MAP_Z_MAX := 8.6
const MAP_BOTTOM_Y := -1.12

var reduced_motion := false
var active := true
var _world_scroll := 0.0
var _clock := 0.0
var _camera: Camera3D
var _fires: Array[Dictionary] = []
var _embers: Array[Dictionary] = []
var _water_glints: Array[Dictionary] = []
var _fog_banks: Array[Dictionary] = []
var _beacon_lights: Array[Dictionary] = []
var _rift_rings: Array[Dictionary] = []
var _tree_canopy_transforms: Array[Transform3D] = []
var _tree_trunk_transforms: Array[Transform3D] = []
var _house_stone_transforms: Array[Transform3D] = []
var _house_wood_transforms: Array[Transform3D] = []
var _house_roof_transforms: Array[Transform3D] = []
var _house_stone_roof_transforms: Array[Transform3D] = []
var _house_window_transforms: Array[Transform3D] = []
var _mat: Dictionary = {}


func _ready() -> void:
	_build_materials()
	_build_lighting()
	_build_table_and_relief()
	_build_roads_and_water()
	_build_volcanic_wilds()
	_build_swamp_and_forest()
	_build_desert_and_mountains()
	_build_ruins_and_landmarks()
	_build_settlement()
	_build_ambient_lights_and_motion()
	_build_camera()
	set_world_scroll(_world_scroll)
	set_reduced_motion(reduced_motion)
	set_process(active and not reduced_motion)


func set_active(value: bool) -> void:
	active = value
	set_process(active and not reduced_motion)


func set_reduced_motion(value: bool) -> void:
	reduced_motion = value
	if reduced_motion:
		_freeze_motion()
	set_process(active and not reduced_motion)
	_update_camera()


func set_world_scroll(value: float) -> void:
	_world_scroll = clampf(value, 0.0, 1.0)
	_update_camera()


func _process(delta: float) -> void:
	if not active or reduced_motion:
		return
	_clock += delta
	for fire_value in _fires:
		var fire: Dictionary = fire_value
		var phase := _clock * float(fire["speed"]) + float(fire["phase"])
		var outer: MeshInstance3D = fire["outer"]
		var inner: MeshInstance3D = fire["inner"]
		var lamp: OmniLight3D = fire["lamp"]
		outer.scale = Vector3(0.89 + 0.10 * sin(phase * 1.6),
				0.86 + 0.24 * sin(phase * 2.3), 0.89 + 0.08 * cos(phase * 1.8))
		outer.rotation.z = 0.12 * sin(phase * 1.3)
		inner.scale = Vector3(0.92 + 0.08 * cos(phase * 2.1),
				0.86 + 0.20 * cos(phase * 2.8), 0.92 + 0.07 * sin(phase * 1.9))
		lamp.light_energy = float(fire["energy"]) * (0.83 + 0.12 * sin(phase * 3.1) + 0.05 * sin(phase * 7.3))
	for ember_value in _embers:
		var ember: Dictionary = ember_value
		var phase := fposmod(_clock * float(ember["speed"]) + float(ember["phase"]), 1.0)
		var node: MeshInstance3D = ember["node"]
		var base: Vector3 = ember["base"]
		node.position = base + Vector3(
				0.10 * sin(_clock * 1.7 + float(ember["phase"])),
					phase * float(ember["rise"]),
					0.09 * cos(_clock * 1.4 + float(ember["phase"])))
		node.visible = phase > 0.05 and phase < 0.94
	for glint_value in _water_glints:
		var glint_data: Dictionary = glint_value
		var glint: MeshInstance3D = glint_data["node"]
		var center: Vector3 = glint_data["center"]
		var phase := _clock * float(glint_data["speed"]) + float(glint_data["phase"])
		glint.position = center + Vector3(0.17 * sin(phase), 0.025 * sin(phase * 1.8),
				0.13 * cos(phase * 0.8))
		glint.visible = sin(phase * 0.73) > -0.65
	for fog_value in _fog_banks:
		var fog: Dictionary = fog_value
		var node: Node3D = fog["node"]
		var base: Vector3 = fog["base"]
		var phase := _clock * float(fog["speed"]) + float(fog["phase"])
		node.position = base + Vector3(0.42 * sin(phase), 0.04 * sin(phase * 0.9),
				0.16 * cos(phase * 0.6))
	for beacon_value in _beacon_lights:
		var beacon: Dictionary = beacon_value
		var phase := _clock * float(beacon["speed"]) + float(beacon["phase"])
		var glow: MeshInstance3D = beacon["glow"]
		var lamp: OmniLight3D = beacon["lamp"]
		glow.scale = Vector3.ONE * (0.86 + 0.14 * (0.5 + 0.5 * sin(phase)))
		lamp.light_energy = float(beacon["energy"]) * (0.78 + 0.18 * (0.5 + 0.5 * sin(phase)))
	for ring_value in _rift_rings:
		var ring_data: Dictionary = ring_value
		var ring: Node3D = ring_data["node"]
		ring.rotation.y = _clock * float(ring_data["speed"]) + float(ring_data["phase"])


func _freeze_motion() -> void:
	for fire_value in _fires:
		var fire: Dictionary = fire_value
		var outer: MeshInstance3D = fire["outer"]
		var inner: MeshInstance3D = fire["inner"]
		var lamp: OmniLight3D = fire["lamp"]
		outer.scale = Vector3(0.92, 1.0, 0.92)
		outer.rotation.z = 0.0
		inner.scale = Vector3(0.94, 0.94, 0.94)
		lamp.light_energy = float(fire["energy"])
		lamp.light_color = Color("ffb56d")
	for ember_value in _embers:
		var ember: Dictionary = ember_value
		var node: MeshInstance3D = ember["node"]
		node.visible = false
	for glint_value in _water_glints:
		var glint_data: Dictionary = glint_value
		var glint: MeshInstance3D = glint_data["node"]
		glint.position = glint_data["center"]
		glint.visible = true
	for fog_value in _fog_banks:
		var fog: Dictionary = fog_value
		var node: Node3D = fog["node"]
		node.position = fog["base"]
	for beacon_value in _beacon_lights:
		var beacon: Dictionary = beacon_value
		var glow: MeshInstance3D = beacon["glow"]
		var lamp: OmniLight3D = beacon["lamp"]
		glow.scale = Vector3.ONE
		lamp.light_energy = float(beacon["energy"]) * 0.86
	for ring_value in _rift_rings:
		var ring_data: Dictionary = ring_value
		var ring: Node3D = ring_data["node"]
		ring.rotation.y = 0.0


func _page_width_world() -> float:
	return CAMERA_ORTHO_HEIGHT * VIEW_WIDTH_PX / VIEW_HEIGHT_PX


func _page_anchor_x(page: int, local_x: float) -> float:
	var page_width := _page_width_world()
	var first_page_start := -page_width * 0.5
	if page == 0:
		return first_page_start + local_x / 1138.0 * page_width
	var overlap_world := page_width * PAGE_OVERLAP_PX / VIEW_WIDTH_PX
	var second_page_start := first_page_start + page_width - overlap_world
	var second_page_width := page_width + overlap_world
	return second_page_start + local_x / 1138.0 * second_page_width


func _page_anchor_z(local_y: float) -> float:
	var screen_up := (VIEW_HEIGHT_PX * 0.5 - local_y) / VIEW_HEIGHT_PX * CAMERA_ORTHO_HEIGHT
	return -screen_up / sin(CAMERA_ELEVATION)


func _update_camera() -> void:
	if _camera == null:
		return
	var target_x := _world_scroll * _page_width_world()
	var target := Vector3(target_x, 0.40, 0.0)
	_camera.position = target + Vector3(0.0, CAMERA_RISE, CAMERA_REACH)
	_camera.look_at(target, Vector3.UP)


func _material(
		color: Color,
		roughness: float = 0.84,
		metallic: float = 0.0,
		emission_color: Color = Color(0.0, 0.0, 0.0, 0.0),
		emission_power: float = 0.0,
		transparent: bool = false
) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = roughness
	result.metallic = metallic
	result.cull_mode = BaseMaterial3D.CULL_DISABLED
	if transparent:
		result.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emission_power > 0.0:
		result.emission_enabled = true
		result.emission = emission_color
		result.emission_energy_multiplier = emission_power
	return result


func _add_mesh(
		mesh_name: String,
		mesh: Mesh,
		position_value: Vector3,
		material: Material,
		parent: Node3D = null,
		scale_value: Vector3 = Vector3.ONE
) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = mesh_name
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position_value
	instance.scale = scale_value
	var owner: Node3D = self if parent == null else parent
	owner.add_child(instance)
	return instance


func _add_box(
		mesh_name: String,
		size: Vector3,
		position_value: Vector3,
		material: Material,
		parent: Node3D = null
) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _add_mesh(mesh_name, mesh, position_value, material, parent)


func _add_multimesh(
		mesh_name: String,
		mesh: Mesh,
		transforms: Array[Transform3D],
		material: Material
) -> MultiMeshInstance3D:
	if transforms.is_empty():
		return null
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = mesh
	multimesh.instance_count = transforms.size()
	multimesh.visible_instance_count = transforms.size()
	multimesh.custom_aabb = AABB(
			Vector3(MAP_X_MIN - 1.0, MAP_BOTTOM_Y, MAP_Z_MIN - 1.0),
			Vector3(MAP_X_MAX - MAP_X_MIN + 2.0, 7.0, MAP_Z_MAX - MAP_Z_MIN + 2.0))
	for index in range(transforms.size()):
		multimesh.set_instance_transform(index, transforms[index])
	var instance := MultiMeshInstance3D.new()
	instance.name = mesh_name
	instance.multimesh = multimesh
	instance.material_override = material
	add_child(instance)
	return instance


func _unit_box_mesh() -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE
	return mesh


func _cylinder_mesh(
		height: float,
		bottom_radius: float,
		top_radius: float,
		sides: int = 8
) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.height = height
	mesh.bottom_radius = bottom_radius
	mesh.top_radius = top_radius
	mesh.radial_segments = sides
	return mesh


func _sphere_mesh(radius: float) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 8
	mesh.rings = 5
	return mesh


func _push_triangle(
		surface: SurfaceTool,
		a: Vector3,
		b: Vector3,
		c: Vector3,
		color_a: Color = Color.WHITE,
		color_b: Color = Color.WHITE,
		color_c: Color = Color.WHITE,
		normal: Vector3 = Vector3.UP
) -> void:
	surface.set_normal(normal)
	surface.set_color(color_a)
	surface.add_vertex(a)
	surface.set_normal(normal)
	surface.set_color(color_b)
	surface.add_vertex(b)
	surface.set_normal(normal)
	surface.set_color(color_c)
	surface.add_vertex(c)


func _build_materials() -> void:
	_mat = {
		"table": _material(Color("1a1e22"), 0.55, 0.62),
		"rail": _material(Color("373b3d"), 0.48, 0.74),
		"brass": _material(Color("92704a"), 0.43, 0.76),
		"cliff": _material(Color("343438"), 0.92, 0.12),
		"stone": _material(Color("55544f"), 0.91, 0.05),
		"stone_light": _material(Color("77736b"), 0.89, 0.02),
		"snow": _material(Color("c0c4c2"), 0.96, 0.0),
		"forest": _material(Color("233b33"), 0.93, 0.0),
		"forest_light": _material(Color("31483a"), 0.92, 0.0),
		"trunk": _material(Color("49352a"), 0.94, 0.0),
		"water": _material(Color("173c42"), 0.25, 0.28, Color("16747a"), 0.30),
		"water_light": _material(Color("83c8c5"), 0.20, 0.16, Color("55d5d1"), 2.0),
		"road_edge": _material(Color("473b31"), 0.94, 0.0),
		"road": _material(Color("887255"), 0.91, 0.0),
		"road_glint": _material(Color("c2a16b"), 0.74, 0.08, Color("8c6538"), 0.20),
		"ash": _material(Color("343231"), 0.95, 0.0),
		"lava": _material(Color("c74625"), 0.34, 0.0, Color("ff471c"), 2.1),
		"dune": _material(Color("867354"), 0.97, 0.0),
		"dune_light": _material(Color("a38c64"), 0.94, 0.0),
		"city_stone": _material(Color("3e4242"), 0.88, 0.08),
		"city_roof": _material(Color("292f32"), 0.84, 0.12),
		"wood": _material(Color("4c382b"), 0.88, 0.0),
		"window": _material(Color("ffb35f"), 0.34, 0.0, Color("ff8b37"), 3.4),
		"teal": _material(Color("50beba"), 0.28, 0.25, Color("38d5cc"), 2.8),
		"purple": _material(Color("51245f"), 0.30, 0.15, Color("bd56ff"), 2.0),
		"flame_outer": _material(Color("d64a23"), 0.38, 0.0, Color("ff5c25"), 2.2),
		"flame_inner": _material(Color("ffc66d"), 0.30, 0.0, Color("ffd075"), 4.0),
		"ember": _material(Color("ffa24c"), 0.22, 0.0, Color("ff6828"), 3.2),
		"fog": _material(Color(0.32, 0.43, 0.47, 0.095), 1.0, 0.0, Color("25373b"), 0.24, true),
	}


func _build_lighting() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("080c10")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("7b8b94")
	environment.ambient_light_energy = 0.55
	var world_environment := WorldEnvironment.new()
	world_environment.name = "WorldAtlasEnvironment"
	world_environment.environment = environment
	add_child(world_environment)
	var moon := DirectionalLight3D.new()
	moon.name = "Cool moonlit key"
	moon.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	moon.light_color = Color("aab7cb")
	moon.light_energy = 0.82
	moon.shadow_enabled = false
	add_child(moon)
	var warm_fill := DirectionalLight3D.new()
	warm_fill.name = "Low ember fill"
	warm_fill.rotation_degrees = Vector3(-24.0, 148.0, 0.0)
	warm_fill.light_color = Color("cc9b71")
	warm_fill.light_energy = 0.24
	warm_fill.shadow_enabled = false
	add_child(warm_fill)


func _build_table_and_relief() -> void:
	var map_width := MAP_X_MAX - MAP_X_MIN
	var center_x := (MAP_X_MAX + MAP_X_MIN) * 0.5
	var slab := _add_box("Blackened iron atlas slab",
			Vector3(map_width + 1.2, 1.12, 19.8),
			Vector3(center_x, -0.66, 0.0), _mat["table"])
	slab.name = "Blackened iron atlas slab"
	# The map's raised, cut-away edges read as a physical relief on the slab.
	var north_rail := _add_box("North rail", Vector3(map_width + 0.35, 0.24, 0.40),
			Vector3(center_x, 0.06, -9.42), _mat["rail"])
	var south_rail := _add_box("South rail", Vector3(map_width + 0.35, 0.24, 0.40),
			Vector3(center_x, 0.06, 9.42), _mat["rail"])
	_add_box("North brass inlay", Vector3(map_width - 0.35, 0.035, 0.055),
			Vector3(center_x, 0.194, -9.39), _mat["brass"])
	_add_box("South brass inlay", Vector3(map_width - 0.35, 0.035, 0.055),
			Vector3(center_x, 0.194, 9.39), _mat["brass"])
	north_rail.rotation.y = 0.0
	south_rail.rotation.y = 0.0
	var rivet_transforms: Array[Transform3D] = []
	for index in range(36):
		var rivet_x := MAP_X_MIN + 1.1 + float(index) * (map_width - 2.2) / 35.0
		rivet_transforms.append(Transform3D(Basis(), Vector3(rivet_x, 0.205, -9.42)))
		rivet_transforms.append(Transform3D(Basis(), Vector3(rivet_x, 0.205, 9.42)))
	for side in [-1.0, 1.0]:
		for index in range(5):
			var z := -7.2 + float(index) * 3.6
			var x := MAP_X_MIN if side < 0.0 else MAP_X_MAX
			rivet_transforms.append(Transform3D(Basis(), Vector3(x, 0.20, z)))
	_add_multimesh("Brass atlas rivets", _sphere_mesh(0.075), rivet_transforms, _mat["brass"])
	_build_heightfield()


func _height_at(x: float, z: float) -> float:
	var rolling := 0.075 * sin(x * 0.47 + z * 0.31) * cos(z * 0.62 - x * 0.18)
	rolling += 0.040 * sin(x * 0.91 - z * 0.53)
	var forest_rise := 0.22 * exp(-pow((x + 7.5) / 5.2, 2.0) - pow((z - 1.5) / 4.0, 2.0))
	var desert_rise := 0.16 * exp(-pow((x + 1.0) / 4.4, 2.0) - pow((z + 5.8) / 2.8, 2.0))
	var ridge_rise := 0.30 * exp(-pow((x - 10.5) / 7.0, 2.0) - pow((z + 4.6) / 3.8, 2.0))
	var east_hills := 0.15 * exp(-pow((x - 45.0) / 14.0, 2.0) - pow(z / 6.0, 2.0))
	return 0.08 + rolling + forest_rise + desert_rise + ridge_rise + east_hills


func _terrain_color(x: float, z: float) -> Color:
	var base := Color("54514b")
	if x < -13.0:
		base = Color("47403b")
	elif x < -5.0 and z > 0.5:
		base = Color("34463e")
	elif x < -4.0:
		base = Color("3a4a3e")
	elif x < 3.0 and z < -2.2:
		base = Color("71634d")
	elif x < 19.0 and z < 1.0:
		base = Color("596065")
	elif x < 19.0:
		base = Color("4c4b46")
	elif z > 3.0:
		base = Color("38453b")
	elif z < -3.0:
		base = Color("4a4c4b")
	else:
		base = Color("4b4b45")
	var variation := 0.5 * sin(x * 0.67 + z * 0.43) + 0.5 * cos(z * 1.13 - x * 0.21)
	var lift := 0.035 * variation
	return Color(
			clampf(base.r + lift, 0.0, 1.0),
			clampf(base.g + lift, 0.0, 1.0),
			clampf(base.b + lift, 0.0, 1.0),
			1.0)


func _grid_point(ix: int, iz: int, x_segments: int, z_segments: int) -> Vector3:
	var x := lerpf(MAP_X_MIN, MAP_X_MAX, float(ix) / float(x_segments))
	var z := lerpf(MAP_Z_MIN, MAP_Z_MAX, float(iz) / float(z_segments))
	if ix == 0:
		x -= 0.52 * sin(z * 0.63 + 0.7)
	elif ix == x_segments:
		x += 0.48 * sin(z * 0.49 - 0.3)
	if iz == 0:
		z -= 0.40 * sin(x * 0.38 + 1.1)
	elif iz == z_segments:
		z += 0.42 * cos(x * 0.34 - 0.6)
	return Vector3(x, _height_at(x, z), z)


func _build_heightfield() -> void:
	var x_segments := 144
	var z_segments := 32
	var grid: Array = []
	for iz in range(z_segments + 1):
		var row: Array[Vector3] = []
		for ix in range(x_segments + 1):
			row.append(_grid_point(ix, iz, x_segments, z_segments))
		grid.append(row)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for iz in range(z_segments):
		var row_a: Array = grid[iz]
		var row_b: Array = grid[iz + 1]
		for ix in range(x_segments):
			var a: Vector3 = row_a[ix]
			var b: Vector3 = row_a[ix + 1]
			var c: Vector3 = row_b[ix]
			var d: Vector3 = row_b[ix + 1]
			var color_a := _terrain_color(a.x, a.z)
			var color_b := _terrain_color(b.x, b.z)
			var color_c := _terrain_color(c.x, c.z)
			var color_d := _terrain_color(d.x, d.z)
			_push_triangle(surface, a, c, b, color_a, color_c, color_b)
			_push_triangle(surface, b, c, d, color_b, color_c, color_d)
	var top_material := _material(Color.WHITE, 0.96, 0.02)
	top_material.vertex_color_use_as_albedo = true
	_add_mesh("Hand-cut biomes and rolling relief", surface.commit(), Vector3.ZERO, top_material)
	_build_cliff_sides(grid, x_segments, z_segments)


func _build_cliff_sides(grid: Array, x_segments: int, z_segments: int) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lower_color := Color("27292b")
	var lower_point_y := MAP_BOTTOM_Y
	var north: Array = grid[0]
	var south: Array = grid[z_segments]
	for ix in range(x_segments):
		var north_a: Vector3 = north[ix]
		var north_b: Vector3 = north[ix + 1]
		var north_lower_a := Vector3(north_a.x, lower_point_y, north_a.z)
		var north_lower_b := Vector3(north_b.x, lower_point_y, north_b.z)
		_push_triangle(surface, north_a, north_lower_a, north_b, Color("4b4b49"), lower_color, Color("4b4b49"), Vector3(0, 0, -1))
		_push_triangle(surface, north_b, north_lower_a, north_lower_b, Color("4b4b49"), lower_color, lower_color, Vector3(0, 0, -1))
		var south_a: Vector3 = south[ix]
		var south_b: Vector3 = south[ix + 1]
		var south_lower_a := Vector3(south_a.x, lower_point_y, south_a.z)
		var south_lower_b := Vector3(south_b.x, lower_point_y, south_b.z)
		_push_triangle(surface, south_a, south_b, south_lower_a, Color("4b4b49"), Color("4b4b49"), lower_color, Vector3(0, 0, 1))
		_push_triangle(surface, south_b, south_lower_b, south_lower_a, Color("4b4b49"), lower_color, lower_color, Vector3(0, 0, 1))
	var west: Array = []
	var east: Array = []
	for iz in range(z_segments + 1):
		var row: Array = grid[iz]
		west.append(row[0])
		east.append(row[x_segments])
	for iz in range(z_segments):
		var west_a: Vector3 = west[iz]
		var west_b: Vector3 = west[iz + 1]
		var west_lower_a := Vector3(west_a.x, lower_point_y, west_a.z)
		var west_lower_b := Vector3(west_b.x, lower_point_y, west_b.z)
		_push_triangle(surface, west_a, west_b, west_lower_a, Color("4b4b49"), Color("4b4b49"), lower_color, Vector3(-1, 0, 0))
		_push_triangle(surface, west_b, west_lower_b, west_lower_a, Color("4b4b49"), lower_color, lower_color, Vector3(-1, 0, 0))
		var east_a: Vector3 = east[iz]
		var east_b: Vector3 = east[iz + 1]
		var east_lower_a := Vector3(east_a.x, lower_point_y, east_a.z)
		var east_lower_b := Vector3(east_b.x, lower_point_y, east_b.z)
		_push_triangle(surface, east_a, east_lower_a, east_b, Color("4b4b49"), lower_color, Color("4b4b49"), Vector3(1, 0, 0))
		_push_triangle(surface, east_b, east_lower_a, east_lower_b, Color("4b4b49"), lower_color, lower_color, Vector3(1, 0, 0))
	var side_material := _material(Color.WHITE, 0.88, 0.14)
	side_material.vertex_color_use_as_albedo = true
	_add_mesh("Sheared stone sides of the atlas", surface.commit(), Vector3.ZERO, side_material)


func _add_ribbon(mesh_name: String, points: Array[Vector3], width: float, material: Material, height_offset: float = 0.035) -> void:
	if points.size() < 2:
		return
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in range(points.size() - 1):
		var start: Vector3 = points[index]
		var finish: Vector3 = points[index + 1]
		var direction := Vector2(finish.x - start.x, finish.z - start.z).normalized()
		if direction.length_squared() < 0.001:
			continue
		var side := Vector3(-direction.y, 0.0, direction.x) * width * 0.5
		var left_a := Vector3(start.x + side.x, start.y + height_offset, start.z + side.z)
		var right_a := Vector3(start.x - side.x, start.y + height_offset, start.z - side.z)
		var left_b := Vector3(finish.x + side.x, finish.y + height_offset, finish.z + side.z)
		var right_b := Vector3(finish.x - side.x, finish.y + height_offset, finish.z - side.z)
		_push_triangle(surface, left_a, right_a, left_b)
		_push_triangle(surface, right_a, right_b, left_b)
	_add_mesh(mesh_name, surface.commit(), Vector3.ZERO, material)


func _road_points(coords: Array, offset: float = 0.0) -> Array[Vector3]:
	var points: Array[Vector3] = []
	for coord_value in coords:
		var coord: Vector2 = coord_value
		points.append(Vector3(coord.x, _height_at(coord.x, coord.y) + offset, coord.y))
	return points


func _build_roads_and_water() -> void:
	var roads: Array = [
		[Vector2(-20.4, -5.2), Vector2(-17.1, -4.0), Vector2(-13.6, -3.1), Vector2(-10.2, -1.4),
			Vector2(-6.1, -0.9), Vector2(-2.2, -1.7), Vector2(1.8, -1.5), Vector2(5.7, -3.1),
			Vector2(9.4, -5.6), Vector2(13.6, -5.7), Vector2(18.8, -4.8)],
		[Vector2(-10.2, -1.4), Vector2(-12.4, 1.3), Vector2(-11.2, 4.1), Vector2(-8.2, 5.8),
			Vector2(-4.8, 6.4), Vector2(-1.4, 5.2), Vector2(1.6, 2.2), Vector2(4.9, 0.7)],
		[Vector2(18.6, -4.6), Vector2(22.8, -5.8), Vector2(27.7, -4.8), Vector2(31.2, -2.6),
			Vector2(35.9, -1.7), Vector2(40.6, -2.6), Vector2(44.7, -4.8), Vector2(49.8, -5.4),
			Vector2(55.0, -4.1), Vector2(61.4, -2.3)],
		[Vector2(28.0, -4.7), Vector2(27.4, -1.8), Vector2(30.1, 1.3), Vector2(34.2, 3.8),
			Vector2(39.2, 5.3), Vector2(44.2, 5.6), Vector2(49.2, 4.2), Vector2(53.0, 2.0)],
	]
	for index in range(roads.size()):
		var points: Array[Vector3] = _road_points(roads[index])
		_add_ribbon("Old road dark shoulder %02d" % index, points, 0.78, _mat["road_edge"], 0.055)
		_add_ribbon("Worn ochre causeway %02d" % index, points, 0.50, _mat["road"], 0.073)
		if index % 2 == 0:
			_add_ribbon("Causeway worn center %02d" % index, points, 0.055, _mat["road_glint"], 0.087)
	var rivers: Array = [
		[Vector2(-20.8, 1.1), Vector2(-17.5, 2.7), Vector2(-14.6, 4.5), Vector2(-11.7, 5.5),
			Vector2(-8.6, 5.8), Vector2(-6.0, 4.8), Vector2(-3.0, 4.1), Vector2(0.2, 4.7),
			Vector2(3.6, 6.1), Vector2(7.0, 6.7), Vector2(10.6, 6.1), Vector2(14.2, 5.1)],
		[Vector2(19.5, 1.7), Vector2(23.4, 2.6), Vector2(26.5, 3.9), Vector2(30.2, 4.4),
			Vector2(34.1, 3.6), Vector2(37.2, 2.1), Vector2(41.4, 1.2), Vector2(45.2, 1.8),
			Vector2(49.0, 3.7), Vector2(53.5, 5.0), Vector2(58.4, 4.6), Vector2(63.7, 3.1)],
	]
	for index in range(rivers.size()):
		var points: Array[Vector3] = _road_points(rivers[index], 0.02)
		_add_ribbon("Deep teal river %02d" % index, points, 0.92, _mat["water"], 0.025)
		var banks: Array[Vector3] = _road_points(rivers[index], 0.02)
		_add_ribbon("Silver water edge %02d" % index, banks, 0.10, _mat["water_light"], 0.045)
	for index in range(14):
		var path_index := index % rivers.size()
		var river: Array = rivers[path_index]
		var segment_index := int((float(index) / 14.0) * float(river.size() - 1))
		var a: Vector2 = river[segment_index]
		var b: Vector2 = river[mini(segment_index + 1, river.size() - 1)]
		var blend := fposmod(float(index) * 0.71, 1.0)
		var x := lerpf(a.x, b.x, blend)
		var z := lerpf(a.y, b.y, blend)
		var center := Vector3(x, _height_at(x, z) + 0.095, z)
		var glint := _add_mesh("River shimmer %02d" % index, _sphere_mesh(0.045),
				center, _mat["water_light"])
		_water_glints.append({"node": glint, "center": center,
				"phase": float(index) * 1.27, "speed": 0.42 + float(index % 4) * 0.10})


func _cone_or_cylinder(name: String, height: float, bottom: float, top: float,
		position_value: Vector3, material: Material, sides: int = 7) -> MeshInstance3D:
	return _add_mesh(name, _cylinder_mesh(height, bottom, top, sides), position_value, material)


func _build_volcanic_wilds() -> void:
	# The western edge is broken black stone with fissures and low ember glow.
	for index in range(11):
		var x := -20.0 + float(index) * 0.84
		var z := -4.8 + 0.8 * sin(float(index) * 0.9)
		var h := 0.52 + float(index % 4) * 0.18
		_cone_or_cylinder("Volcanic tooth %02d" % index, h, 0.58, 0.06,
				Vector3(x, _height_at(x, z) + h * 0.47, z), _mat["ash"], 6)
	var cracks: Array = [
		[Vector2(-20.0, -2.5), Vector2(-18.0, -2.0), Vector2(-17.0, -0.8), Vector2(-14.6, -0.3), Vector2(-13.4, 1.0)],
		[Vector2(-19.5, 0.2), Vector2(-17.3, 0.7), Vector2(-16.5, 1.7), Vector2(-14.0, 2.1)],
		[Vector2(-18.8, -5.8), Vector2(-17.0, -5.1), Vector2(-16.3, -4.2), Vector2(-14.4, -4.0)],
	]
	for index in range(cracks.size()):
		var points: Array[Vector3] = _road_points(cracks[index], 0.07)
		_add_ribbon("Molten fissure %02d" % index, points, 0.14, _mat["lava"], 0.02)
	# Small ember vents keep the edge warm without turning the whole map bright.
	for index in range(4):
		var x := -18.5 + float(index) * 1.1
		var z := -1.5 + 2.2 * sin(float(index) * 1.6)
		var vent := _add_mesh("Basalt vent %02d" % index, _sphere_mesh(0.24),
				Vector3(x, _height_at(x, z) + 0.10, z), _mat["lava"])
		vent.scale = Vector3(1.35, 0.22, 0.72)


func _is_landmark_clear(x: float, z: float) -> bool:
	var keepouts: Array[Vector2] = [
		Vector2(_page_anchor_x(0, 267.0), _page_anchor_z(175.0)),
		Vector2(_page_anchor_x(0, 850.0), _page_anchor_z(175.0)),
		Vector2(_page_anchor_x(0, 569.0), _page_anchor_z(375.0)),
		Vector2(_page_anchor_x(0, 298.0), _page_anchor_z(628.0)),
		Vector2(_page_anchor_x(0, 850.0), _page_anchor_z(628.0)),
		Vector2(_page_anchor_x(1, 200.0), _page_anchor_z(165.0)),
		Vector2(_page_anchor_x(1, 915.0), _page_anchor_z(165.0)),
		Vector2(_page_anchor_x(1, 335.0), _page_anchor_z(380.0)),
		Vector2(_page_anchor_x(1, 800.0), _page_anchor_z(380.0)),
		Vector2(_page_anchor_x(1, 235.0), _page_anchor_z(618.0)),
		Vector2(_page_anchor_x(1, 900.0), _page_anchor_z(618.0)),
	]
	for point in keepouts:
		if point.distance_to(Vector2(x, z)) < 1.65:
			return true
	return false


func _queue_tree(x: float, z: float, scale_value: float, variant: int) -> void:
	if _is_landmark_clear(x, z):
		return
	var base_y := _height_at(x, z)
	var rotation := float(variant % 7) * 0.43
	var basis := Basis().rotated(Vector3.UP, rotation).scaled(Vector3.ONE * scale_value)
	_tree_trunk_transforms.append(Transform3D(basis, Vector3(x, base_y + 0.22 * scale_value, z)))
	_tree_canopy_transforms.append(Transform3D(basis, Vector3(x, base_y + 0.56 * scale_value, z)))


func _build_tree_multimeshes() -> void:
	if _tree_trunk_transforms.is_empty():
		return
	var trunk_mesh := _cylinder_mesh(0.50, 0.085, 0.055, 6)
	_add_multimesh("Forest trunk cluster", trunk_mesh, _tree_trunk_transforms, _mat["trunk"])
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for layer in range(3):
		var bottom_y := -0.28 + float(layer) * 0.29
		var top_y := bottom_y + 0.76
		var radius := 0.38 - float(layer) * 0.075
		for segment in range(7):
			var angle_a := TAU * float(segment) / 7.0
			var angle_b := TAU * float(segment + 1) / 7.0
			var lower_a := Vector3(cos(angle_a) * radius, bottom_y, sin(angle_a) * radius)
			var lower_b := Vector3(cos(angle_b) * radius, bottom_y, sin(angle_b) * radius)
			var upper_a := Vector3(cos(angle_a) * 0.018, top_y, sin(angle_a) * 0.018)
			var upper_b := Vector3(cos(angle_b) * 0.018, top_y, sin(angle_b) * 0.018)
			_push_triangle(surface, lower_a, upper_a, lower_b)
			_push_triangle(surface, lower_b, upper_a, upper_b)
	var canopy := surface.commit()
	_add_multimesh("Layered evergreen canopy", canopy, _tree_canopy_transforms, _mat["forest"])


func _build_swamp_and_forest() -> void:
	var tree_clusters: Array[Vector3] = [
		Vector3(-9.0, 2.0, 3.0), Vector3(-4.5, 2.4, 2.8), Vector3(-14.0, 4.8, 2.1),
		Vector3(2.0, 7.0, 2.4), Vector3(24.8, -1.5, 3.0), Vector3(33.5, 6.5, 2.0),
		Vector3(60.5, -0.5, 2.6),
	]
	var tree_index := 0
	for cluster_value in tree_clusters:
		var cluster: Vector3 = cluster_value
		for local_index in range(12):
			var angle := float(local_index) * 2.399963 + float(tree_index) * 0.13
			var radius := 0.65 + float((local_index * 7 + tree_index) % 8) * 0.27
			var x := cluster.x + cos(angle) * radius * cluster.y / 3.0
			var z := cluster.z + sin(angle) * radius
			var size := 0.72 + float((local_index + tree_index) % 4) * 0.12
			_queue_tree(x, z, size, tree_index + local_index)
		tree_index += 1
	_build_tree_multimeshes()
	# Dark tidal pools and a few deadwood stakes mark the wet southern woodland.
	for index in range(8):
		var x := -13.0 + float(index) * 1.25
		var z := 4.4 + 0.45 * sin(float(index) * 1.45)
		var pool := _add_mesh("Swamp blackwater pool %02d" % index,
				_cylinder_mesh(0.045, 0.88, 0.88, 20),
				Vector3(x, _height_at(x, z) + 0.045, z), _mat["water"])
		pool.scale = Vector3(1.18, 1.0, 0.46)
	for index in range(13):
		var x := -13.5 + float(index) * 0.82
		var z := 2.5 + 2.6 * fposmod(float(index) * 0.37, 1.0)
		if _is_landmark_clear(x, z):
			continue
		var height := 0.48 + float(index % 4) * 0.13
		var stalk := _add_mesh("Swamp reed", _cylinder_mesh(height, 0.035, 0.012, 5),
				Vector3(x, _height_at(x, z) + height * 0.50, z), _mat["trunk"])
		stalk.rotation.z = -0.12 + float(index % 3) * 0.09
	# A few mossy standing stones add scale between the trees.
	for index in range(7):
		var x := -9.0 + float(index) * 1.35
		var z := 0.8 + 0.6 * sin(float(index) * 1.6)
		var height := 0.52 + float(index % 3) * 0.19
		_add_box("Mossy standing stone", Vector3(0.30, height, 0.25),
				Vector3(x, _height_at(x, z) + height * 0.5, z), _mat["stone"])


func _add_peak(x: float, z: float, radius: float, height: float, snow_cap: bool, index: int) -> void:
	var ground := _height_at(x, z)
	var peak_material: Material = _mat["stone"] if index % 3 == 0 else _mat["stone_light"]
	_cone_or_cylinder("Ragged mountain peak %02d" % index, height, radius, 0.025,
			Vector3(x, ground + height * 0.5, z), peak_material, 6)
	if snow_cap:
		var cap_height := height * 0.24
		_cone_or_cylinder("Pale snow crown %02d" % index, cap_height,
				radius * 0.34, 0.012,
				Vector3(x - radius * 0.10, ground + height * 0.80, z - radius * 0.06),
				_mat["snow"], 6)


func _build_desert_and_mountains() -> void:
	# Low, overlapping dunes break the middle distance before the high ridge.
	for index in range(8):
		var x := -5.0 + float(index) * 1.12
		var z := -6.6 + 0.75 * sin(float(index) * 0.84)
		var dune := _add_mesh("Ashen dune roll %02d" % index, _sphere_mesh(1.0),
				Vector3(x, _height_at(x, z) + 0.10, z),
				_mat["dune"] if index % 2 == 0 else _mat["dune_light"])
		dune.scale = Vector3(1.35 + float(index % 3) * 0.22, 0.20, 0.52)
	for index in range(18):
		var x := 3.8 + float(index % 6) * 2.15 + 0.25 * sin(float(index) * 1.7)
		var z := -7.3 + float(index / 6) * 1.9 + 0.35 * cos(float(index) * 1.24)
		var height := 1.25 + float((index * 7) % 9) * 0.22
		var radius := 0.48 + float((index * 5) % 5) * 0.11
		_add_peak(x, z, radius, height, index % 2 == 0, index)
	# A darker second ridge frames the eastern edge of the snow peaks.
	for index in range(7):
		var x := 14.0 + float(index) * 1.15
		var z := -3.3 + 0.7 * sin(float(index) * 1.1)
		_add_peak(x, z, 0.65 + float(index % 3) * 0.08,
				0.95 + float(index % 4) * 0.21, index % 3 == 1, 20 + index)
	# Small shards make the blue mountain seam legible without using a flat decal.
	var crystal_points: Array[Vector2] = [Vector2(4.5, -4.2), Vector2(8.1, -2.1),
			Vector2(13.8, -5.2), Vector2(16.0, -0.8)]
	for index in range(crystal_points.size()):
		var point := crystal_points[index]
		var h := 0.72 + float(index % 2) * 0.20
		_add_mesh("Cold rune shard %02d" % index,
				_cylinder_mesh(h, 0.19, 0.0, 5),
				Vector3(point.x, _height_at(point.x, point.y) + h * 0.48, point.y), _mat["teal"])


func _add_ring_mesh(inner_radius: float, outer_radius: float, segments: int = 40) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in range(segments):
		var angle_a := TAU * float(index) / float(segments)
		var angle_b := TAU * float(index + 1) / float(segments)
		var outer_a := Vector3(cos(angle_a) * outer_radius, 0.0, sin(angle_a) * outer_radius)
		var outer_b := Vector3(cos(angle_b) * outer_radius, 0.0, sin(angle_b) * outer_radius)
		var inner_a := Vector3(cos(angle_a) * inner_radius, 0.0, sin(angle_a) * inner_radius)
		var inner_b := Vector3(cos(angle_b) * inner_radius, 0.0, sin(angle_b) * inner_radius)
		_push_triangle(surface, outer_a, inner_a, outer_b)
		_push_triangle(surface, outer_b, inner_a, inner_b)
	return surface.commit() as ArrayMesh


func _build_circle_landmark(name_prefix: String, x: float, z: float, radius: float,
		material: Material, y_offset: float = 0.04) -> Node3D:
	var root := Node3D.new()
	root.name = name_prefix
	root.position = Vector3(x, _height_at(x, z) + y_offset, z)
	add_child(root)
	var outer := _add_mesh("Raised stone ring", _add_ring_mesh(radius * 0.80, radius),
			Vector3.ZERO, material, root)
	var inner := _add_mesh("Inner ring", _add_ring_mesh(radius * 0.46, radius * 0.56),
			Vector3(0.0, 0.025, 0.0), _mat["brass"], root)
	outer.name = "Raised stone ring"
	inner.name = "Inner ring"
	return root


func _add_gate(x: float, z: float, height: float, glow: Material) -> void:
	var ground := _height_at(x, z)
	var stone: Material = _mat["city_stone"]
	_add_box("Gate left pier", Vector3(0.34, height, 0.34),
			Vector3(x - 0.62, ground + height * 0.5, z), stone)
	_add_box("Gate right pier", Vector3(0.34, height, 0.34),
			Vector3(x + 0.62, ground + height * 0.5, z), stone)
	_add_box("Gate lintel", Vector3(1.62, 0.26, 0.48),
			Vector3(x, ground + height + 0.02, z), stone)
	_add_box("Gate glowing threshold", Vector3(0.72, 0.035, 0.055),
			Vector3(x, ground + 0.06, z + 0.33), glow)


func _build_ruins_and_landmarks() -> void:
	# Treasure tower on the scorched western ridge.
	var tower_x := _page_anchor_x(0, 267.0)
	var tower_z := _page_anchor_z(175.0)
	var tower_y := _height_at(tower_x, tower_z)
	_add_box("Treasure tower buried foundation", Vector3(1.35, 0.42, 1.18),
			Vector3(tower_x, tower_y + 0.21, tower_z), _mat["city_stone"])
	_add_box("Treasure tower broken shaft", Vector3(0.88, 1.35, 0.82),
			Vector3(tower_x, tower_y + 1.02, tower_z), _mat["stone"])
	_add_box("Treasure tower crown", Vector3(1.18, 0.22, 1.1),
			Vector3(tower_x, tower_y + 1.77, tower_z), _mat["city_roof"])
	for index in range(3):
		var merlon_x := tower_x - 0.34 + float(index) * 0.34
		_add_box("Broken treasure merlon", Vector3(0.17, 0.30, 0.17),
				Vector3(merlon_x, tower_y + 2.02, tower_z - 0.37), _mat["stone"])
	# Dungeon arch tucked into the snowy eastern ridge.
	var dungeon_x := _page_anchor_x(0, 850.0)
	var dungeon_z := _page_anchor_z(175.0)
	_add_gate(dungeon_x, dungeon_z, 1.35, _mat["teal"])
	var dungeon_lamp := OmniLight3D.new()
	dungeon_lamp.name = "Cold dungeon threshold"
	dungeon_lamp.position = Vector3(dungeon_x, _height_at(dungeon_x, dungeon_z) + 0.95, dungeon_z)
	dungeon_lamp.light_color = Color("54d2cf")
	dungeon_lamp.light_energy = 0.55
	dungeon_lamp.omni_range = 3.0
	dungeon_lamp.shadow_enabled = false
	add_child(dungeon_lamp)
	# Central campaign dais, physically built into the land instead of a flat icon.
	var campaign_x := _page_anchor_x(0, 569.0)
	var campaign_z := _page_anchor_z(375.0)
	var campaign_y := _height_at(campaign_x, campaign_z)
	_add_mesh("Campaign shrine foundation", _cylinder_mesh(0.18, 1.36, 1.24, 12),
			Vector3(campaign_x, campaign_y + 0.10, campaign_z), _mat["city_stone"])
	_add_mesh("Campaign bronze inset", _cylinder_mesh(0.055, 0.92, 0.92, 16),
			Vector3(campaign_x, campaign_y + 0.21, campaign_z), _mat["brass"])
	_build_circle_landmark("Campaign rune halo", campaign_x, campaign_z, 1.48, _mat["teal"], 0.23)
	var obelisk := _add_mesh("Campaign waystone", _cylinder_mesh(1.02, 0.26, 0.04, 5),
			Vector3(campaign_x, campaign_y + 0.75, campaign_z), _mat["teal"])
	obelisk.rotation.y = 0.35
	# Arena ring at the southern ashland; the live UI medallion stays separate.
	var arena_x := _page_anchor_x(0, 298.0)
	var arena_z := _page_anchor_z(628.0)
	var arena_y := _height_at(arena_x, arena_z)
	_add_mesh("Ash arena floor", _cylinder_mesh(0.08, 1.30, 1.30, 18),
			Vector3(arena_x, arena_y + 0.08, arena_z), _mat["road_edge"])
	_build_circle_landmark("Ash arena broken wall", arena_x, arena_z, 1.58, _mat["stone_light"], 0.14)
	for index in range(8):
		var angle := TAU * float(index) / 8.0
		var post_x := arena_x + cos(angle) * 1.32
		var post_z := arena_z + sin(angle) * 1.32
		_add_box("Arena broken parapet", Vector3(0.27, 0.50, 0.30),
				Vector3(post_x, _height_at(post_x, post_z) + 0.29, post_z), _mat["city_stone"])
	# Quest shrine near the eastern coast, beside an old violet tear in the land.
	var quest_x := _page_anchor_x(0, 850.0)
	var quest_z := _page_anchor_z(628.0)
	_add_gate(quest_x, quest_z, 1.25, _mat["purple"])
	var rift_x := quest_x + 3.8
	var rift_z := quest_z + 0.45
	_build_abyss_rift(rift_x, rift_z, 1.32)
	# Broken wall segments and scattered blocks give the map a carved, weathered edge.
	for index in range(12):
		var x := -19.7 + float(index) * 1.72
		var z := -7.75 + 0.35 * sin(float(index) * 0.86)
		if _is_landmark_clear(x, z):
			continue
		var block := _add_box("Collapsed northern battlement", Vector3(0.68, 0.38, 0.42),
				Vector3(x, _height_at(x, z) + 0.18, z), _mat["stone"])
		block.rotation.y = float(index) * 0.29


func _build_abyss_rift(x: float, z: float, radius: float) -> void:
	var ground := _height_at(x, z)
	var base := _add_mesh("Abyss split stone", _cylinder_mesh(0.06, radius * 1.30,
			radius * 1.30, 36), Vector3(x, ground + 0.04, z), _mat["ash"])
	base.scale = Vector3(1.12, 1.0, 0.85)
	var core := _add_mesh("Violet rift heart", _cylinder_mesh(0.035, radius * 0.72,
			radius * 0.72, 32), Vector3(x, ground + 0.085, z), _mat["purple"])
	core.scale = Vector3(1.08, 1.0, 0.86)
	for index in range(3):
		var ring_root := Node3D.new()
		ring_root.name = "Turning violet rift ring %02d" % index
		ring_root.position = Vector3(x, ground + 0.11 + float(index) * 0.009, z)
		add_child(ring_root)
		var ring_mesh := _add_ring_mesh(radius * (0.40 + float(index) * 0.16),
				radius * (0.45 + float(index) * 0.16), 48)
		_add_mesh("Rift orbit", ring_mesh, Vector3.ZERO,
				_mat["purple"] if index != 1 else _mat["teal"], ring_root)
		ring_root.scale = Vector3(1.12, 1.0, 0.84)
		_rift_rings.append({"node": ring_root, "speed": 0.10 + float(index) * 0.045,
				"phase": float(index) * 1.31})
	var rift_light := OmniLight3D.new()
	rift_light.name = "Abyss rift glow"
	rift_light.position = Vector3(x, ground + 0.46, z)
	rift_light.light_color = Color("b45cff")
	rift_light.light_energy = 0.90
	rift_light.omni_range = 5.6
	rift_light.shadow_enabled = false
	add_child(rift_light)


func _add_house(x: float, z: float, scale_value: float, variant: int,
		lit: bool = true) -> void:
	var ground := _height_at(x, z)
	var width := (0.66 + float(variant % 3) * 0.10) * scale_value
	var depth := (0.58 + float((variant + 1) % 3) * 0.08) * scale_value
	var body_height := (0.58 + float(variant % 4) * 0.10) * scale_value
	var rotation := float(variant % 4) * 0.14
	var body_basis := Basis().rotated(Vector3.UP, rotation).scaled(Vector3(width, body_height, depth))
	var body_transform := Transform3D(body_basis, Vector3(x, ground + body_height * 0.5, z))
	if variant % 3 == 1:
		_house_wood_transforms.append(body_transform)
	else:
		_house_stone_transforms.append(body_transform)
	var roof_height := 0.42 * scale_value
	var roof_basis := Basis().rotated(Vector3.UP, rotation).scaled(
			Vector3(width * 0.72, roof_height, width * 0.72))
	var roof_transform := Transform3D(roof_basis,
			Vector3(x, ground + body_height + roof_height * 0.48, z))
	if variant % 2 == 0:
		_house_roof_transforms.append(roof_transform)
	else:
		_house_stone_roof_transforms.append(roof_transform)
	# Tiny emissive slits are instanced as one batch across the settlement.
	if lit:
		var window_y := ground + body_height * 0.52
		for index in range(2):
			var local_window := Vector3(
					-width * 0.20 + float(index) * width * 0.40,
					0.0,
					depth * 0.5 + 0.015)
			var window_offset := Basis().rotated(Vector3.UP, rotation) * local_window
			var window_basis := Basis().rotated(Vector3.UP, rotation).scaled(
					Vector3(0.075 * scale_value, 0.14 * scale_value, 0.025))
			_house_window_transforms.append(Transform3D(window_basis,
					Vector3(x + window_offset.x, window_y, z + window_offset.z)))


func _add_watchfort(x: float, z: float, scale_value: float) -> void:
	var ground := _height_at(x, z)
	_add_box("Watchfort foundation", Vector3(1.65, 0.32, 1.55) * scale_value,
			Vector3(x, ground + 0.16 * scale_value, z), _mat["city_stone"])
	var wall_height := 0.85 * scale_value
	_add_box("Watchfort keep", Vector3(1.08, wall_height, 1.0) * scale_value,
			Vector3(x, ground + 0.32 * scale_value + wall_height * 0.5, z), _mat["stone"])
	var roof_height := 0.54 * scale_value
	_cone_or_cylinder("Watchfort crown", roof_height, 0.82 * scale_value, 0.06,
			Vector3(x, ground + wall_height + 0.55 * scale_value, z), _mat["city_roof"], 5)
	for side in [-1.0, 1.0]:
		_add_box("Watchfort side tower", Vector3(0.35, 1.15, 0.36) * scale_value,
				Vector3(x + side * 0.68 * scale_value, ground + 0.58 * scale_value,
					z - 0.08 * scale_value), _mat["city_stone"])


func _build_settlement() -> void:
	var town_x := _page_anchor_x(1, 200.0)
	var town_z := _page_anchor_z(165.0)
	_add_watchfort(town_x, town_z, 1.18)
	var town_houses: Array[Vector2] = [
		Vector2(-2.5, 0.6), Vector2(-1.6, 1.5), Vector2(0.1, 1.8), Vector2(1.8, 0.8),
		Vector2(2.4, -0.7), Vector2(1.0, -1.7), Vector2(-1.2, -1.6), Vector2(-2.8, -0.8),
	]
	for index in range(town_houses.size()):
		var offset: Vector2 = town_houses[index]
		_add_house(town_x + offset.x, town_z + offset.y, 0.90 + float(index % 3) * 0.08, index)
	# Guild keep: a more severe stone mass on the far settlement ridge.
	var guild_x := _page_anchor_x(1, 915.0)
	var guild_z := _page_anchor_z(165.0)
	_add_watchfort(guild_x, guild_z, 1.24)
	for index in range(7):
		var angle := TAU * float(index) / 7.0
		var x := guild_x + cos(angle) * (2.0 + float(index % 2) * 0.45)
		var z := guild_z + sin(angle) * 1.75
		_add_house(x, z, 0.75 + float(index % 3) * 0.08, index + 4)
	# Forge ward with a squat chimney and a hot furnace mouth.
	var forge_x := _page_anchor_x(1, 335.0)
	var forge_z := _page_anchor_z(380.0)
	_add_house(forge_x - 0.8, forge_z - 0.5, 1.10, 3)
	_add_house(forge_x + 1.2, forge_z + 0.8, 0.83, 5)
	_add_box("Blacksmith chimney", Vector3(0.38, 1.10, 0.36),
			Vector3(forge_x - 1.2, _height_at(forge_x - 1.2, forge_z - 1.1) + 0.72,
				forge_z - 1.1), _mat["city_stone"])
	_add_fire(Vector3(forge_x + 0.55, _height_at(forge_x + 0.55, forge_z + 0.25), forge_z + 0.25), 0.8, 7.0)
	# Alchemist's narrow tower is marked by a cold turquoise window and crystal.
	var alchemist_x := _page_anchor_x(1, 800.0)
	var alchemist_z := _page_anchor_z(380.0)
	_add_box("Alchemist stone tower", Vector3(0.92, 1.75, 0.88),
			Vector3(alchemist_x, _height_at(alchemist_x, alchemist_z) + 0.88, alchemist_z), _mat["city_stone"])
	_add_mesh("Alchemist roof", _cylinder_mesh(0.64, 0.76, 0.0, 5),
			Vector3(alchemist_x, _height_at(alchemist_x, alchemist_z) + 2.03, alchemist_z), _mat["city_roof"])
	_add_box("Alchemist teal window", Vector3(0.15, 0.42, 0.035),
			Vector3(alchemist_x, _height_at(alchemist_x, alchemist_z) + 1.0,
				alchemist_z + 0.46), _mat["teal"])
	# Sparring yard: a stone ring and a ring of standards around a patch of ash.
	var sparring_x := _page_anchor_x(1, 235.0)
	var sparring_z := _page_anchor_z(618.0)
	_add_mesh("Sparring yard ash circle", _cylinder_mesh(0.055, 1.55, 1.55, 20),
			Vector3(sparring_x, _height_at(sparring_x, sparring_z) + 0.07, sparring_z), _mat["road_edge"])
	_build_circle_landmark("Sparring stone boundary", sparring_x, sparring_z, 1.88, _mat["brass"], 0.11)
	for index in range(6):
		var angle := TAU * float(index) / 6.0
		var x := sparring_x + cos(angle) * 2.1
		var z := sparring_z + sin(angle) * 2.1
		_add_box("Sparring pennant post", Vector3(0.10, 0.95, 0.10),
				Vector3(x, _height_at(x, z) + 0.48, z), _mat["wood"])
	# Market on the opposite end, with a strip of awnings, carts and warm lamps.
	var shop_x := _page_anchor_x(1, 900.0)
	var shop_z := _page_anchor_z(618.0)
	for index in range(6):
		var x := shop_x - 2.0 + float(index % 3) * 1.8
		var z := shop_z - 1.2 + float(index / 3) * 1.8
		_add_house(x, z, 0.78, index + 2)
		var awning := _add_box("Market awning", Vector3(0.98, 0.08, 0.64),
				Vector3(x, _height_at(x, z) + 0.95, z + 0.08),
				_mat["dune"] if index % 2 == 0 else _mat["city_roof"])
		awning.rotation.z = -0.04
	# Ruined east road marker and a handful of merchant lanterns.
	for index in range(7):
		var x := 36.0 + float(index) * 3.7
		var z := 0.9 + 1.3 * sin(float(index) * 1.05)
		if index % 2 == 0:
			_add_house(x, z, 0.82, index + 1, false)
	_flush_settlement_multimeshes()


func _flush_settlement_multimeshes() -> void:
	var box_mesh := _unit_box_mesh()
	var roof_mesh := _cylinder_mesh(1.0, 1.0, 0.025, 4)
	_add_multimesh("Settlement stone facades", box_mesh, _house_stone_transforms, _mat["city_stone"])
	_add_multimesh("Settlement timber facades", box_mesh, _house_wood_transforms, _mat["wood"])
	_add_multimesh("Settlement dark roofs", roof_mesh, _house_roof_transforms, _mat["city_roof"])
	_add_multimesh("Settlement stone roofs", roof_mesh, _house_stone_roof_transforms, _mat["stone"])
	_add_multimesh("Settlement amber windows", box_mesh, _house_window_transforms, _mat["window"])


func _add_fire(base: Vector3, energy: float = 1.0, reach: float = 4.5) -> void:
	var root := Node3D.new()
	root.name = "Animated atlas fire"
	root.position = base
	add_child(root)
	_add_mesh("Iron fire cup", _cylinder_mesh(0.12, 0.24, 0.19, 9),
			Vector3(0.0, 0.06, 0.0), _mat["rail"], root)
	var outer := _add_mesh("Flickering ember tongue", _cylinder_mesh(0.52, 0.14, 0.006, 7),
			Vector3(0.0, 0.34, 0.0), _mat["flame_outer"], root)
	var inner := _add_mesh("Golden flame core", _cylinder_mesh(0.34, 0.078, 0.004, 7),
			Vector3(0.0, 0.28, 0.0), _mat["flame_inner"], root)
	outer.rotation.z = 0.06
	inner.rotation.z = -0.05
	var lamp := OmniLight3D.new()
	lamp.name = "Flickering warm pool"
	lamp.position = Vector3(0.0, 0.42, 0.0)
	lamp.light_color = Color("ff9d51")
	lamp.light_energy = energy
	lamp.omni_range = reach
	lamp.shadow_enabled = false
	root.add_child(lamp)
	_fires.append({"outer": outer, "inner": inner, "lamp": lamp, "energy": energy,
			"phase": float(_fires.size()) * 1.51, "speed": 1.55 + float(_fires.size() % 3) * 0.24})


func _build_ambient_lights_and_motion() -> void:
	# Warm fire is placed at the ruined frontier, the shrine, and both settlements.
	var fire_anchors: Array[Vector3] = [
		Vector3(-19.6, _height_at(-19.6, -6.8), -6.8),
		Vector3(-16.2, _height_at(-16.2, 6.8), 6.8),
		Vector3(-2.8, _height_at(-2.8, -7.7), -7.7),
		Vector3(15.2, _height_at(15.2, 6.8), 6.8),
		Vector3(25.0, _height_at(25.0, -7.4), -7.4),
		Vector3(32.0, _height_at(32.0, 1.4), 1.4),
		Vector3(47.6, _height_at(47.6, -7.4), -7.4),
		Vector3(60.2, _height_at(60.2, 7.0), 7.0),
	]
	for index in range(fire_anchors.size()):
		_add_fire(fire_anchors[index], 0.74 + float(index % 3) * 0.16, 3.6 + float(index % 2) * 0.7)
	# Five teal waypoint lights provide a restrained counterpoint to the fire.
	var beacon_anchors: Array[Vector2] = [
		Vector2(-7.1, -2.8), Vector2(5.5, 1.8), Vector2(15.1, -4.1),
		Vector2(35.6, -5.9), Vector2(56.1, 2.0),
	]
	for index in range(beacon_anchors.size()):
		var point := beacon_anchors[index]
		var ground := _height_at(point.x, point.y)
		var shard := _add_mesh("Floating teal atlas shard %02d" % index,
				_cylinder_mesh(0.60, 0.12, 0.0, 5),
				Vector3(point.x, ground + 0.48, point.y), _mat["teal"])
		var glow := _add_mesh("Teal shard halo %02d" % index, _sphere_mesh(0.16),
				Vector3(point.x, ground + 0.48, point.y), _mat["teal"])
		glow.scale = Vector3(0.55, 1.3, 0.55)
		shard.rotation.z = 0.08 * sin(float(index) * 1.8)
		var lamp := OmniLight3D.new()
		lamp.name = "Faint teal waypoint %02d" % index
		lamp.position = Vector3(point.x, ground + 0.72, point.y)
		lamp.light_color = Color("55d9d2")
		lamp.light_energy = 0.38
		lamp.omni_range = 2.8
		lamp.shadow_enabled = false
		add_child(lamp)
		_beacon_lights.append({"node": shard, "glow": glow, "lamp": lamp,
				"phase": float(index) * 1.39, "speed": 0.42 + float(index % 3) * 0.11,
				"energy": 0.38})
	# Slow rising embers are geometry in the 3D space, not a screen-space overlay.
	for index in range(20):
		var x := -19.2 + fposmod(float(index) * 4.37, 82.0)
		var z := -6.4 + fposmod(float(index) * 1.71, 12.8)
		var base := Vector3(x, _height_at(x, z) + 0.12, z)
		var spark := _add_mesh("Rising map ember %02d" % index, _sphere_mesh(0.035),
				base, _mat["ember"])
		_embers.append({"node": spark, "base": base,
				"phase": float(index) * 0.271, "speed": 0.10 + float(index % 4) * 0.018,
				"rise": 1.0 + float(index % 3) * 0.34})
	# Low, slow moving mist skims the pools and the old stone road.
	for index in range(5):
		var x := -12.0 + float(index) * 13.0
		var z := 3.7 - 0.9 * sin(float(index) * 0.7)
		var root := Node3D.new()
		root.name = "Drifting ground fog bank %02d" % index
		root.position = Vector3(x, _height_at(x, z) + 0.22, z)
		add_child(root)
		var fog := _add_mesh("Soft low mist", _sphere_mesh(1.0), Vector3.ZERO, _mat["fog"], root)
		fog.scale = Vector3(3.4, 0.10, 0.62)
		_fog_banks.append({"node": root, "base": root.position,
				"phase": float(index) * 1.12, "speed": 0.10 + float(index % 3) * 0.025})


func _build_camera() -> void:
	_camera = Camera3D.new()
	_camera.name = "World atlas orthographic camera"
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.size = CAMERA_ORTHO_HEIGHT
	_camera.current = true
	add_child(_camera)
	_update_camera()
