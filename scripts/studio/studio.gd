extends Node3D
## TV stüdyosu: sahne, basamaklar, LED ekranlar, tribünler, ışıklar ve kamera.
## Şimdilik hepsi kodla üretilen basit şekillerdir.

const PRIZES := preload("res://scripts/core/game_state.gd").PRIZES
const PrizeColors := preload("res://scripts/core/prize_colors.gd")
const BLUE := Color(0.15, 0.45, 1.0)
const PURPLE := Color(0.6, 0.2, 0.9)
const FLOOR_Y := -0.6

var _camera: Camera3D
var _prize_labels := {}
var _screens: Array[SubViewport] = []
var _crowd_parts: Array[MultiMeshInstance3D] = []


func _ready() -> void:
	_build_environment()
	_build_stage()
	_build_screens()
	_build_audience()
	_build_lights()
	get_viewport().size_changed.connect(_fit_camera)
	_fit_camera()


func update_prizes(remaining: Array[int], format: Callable) -> void:
	for amount: int in _prize_labels:
		var label: Label = _prize_labels[amount]
		label.text = format.call(amount)
		var alive := remaining.has(amount)
		var color := PrizeColors.color(amount)
		var text := Color(0.08, 0.05, 0.0) if PrizeColors.group(amount) == 1 else Color.WHITE
		label.add_theme_color_override("font_color", text if alive else Color(0.3, 0.33, 0.45))
		(label.get_parent() as ColorRect).color = color if alive else Color(0.06, 0.07, 0.14)
	for screen in _screens:
		screen.render_target_update_mode = SubViewport.UPDATE_ONCE


## Seyirci tepkisi: iyi haberde zıplar, kötü haberde çöker.
func react(good: bool) -> void:
	for part in _crowd_parts:
		var tween := create_tween()
		for i in (3 if good else 1):
			tween.tween_property(part, "position:y", 0.22 if good else -0.18, 0.18 if good else 0.4)
			tween.tween_property(part, "position:y", 0.0, 0.18 if good else 0.8)


## Dar ekranlarda (tablet, 4:3) yanlar kesilmesin diye genişliği korur.
func _fit_camera() -> void:
	var size := get_viewport().get_visible_rect().size
	var wide := size.x / size.y >= 16.0 / 9.0
	_camera.keep_aspect = Camera3D.KEEP_HEIGHT if wide else Camera3D.KEEP_WIDTH
	_camera.fov = 45.0 if wide else 72.7  # 16:9'da ikisi aynı görüntü


func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.012, 0.015, 0.05)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.45, 0.5, 0.75)
	env.ambient_light_energy = 0.7
	env.glow_enabled = true
	env.glow_intensity = 0.6
	env.glow_bloom = 0.05
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)

	_camera = Camera3D.new()
	add_child(_camera)
	_camera.look_at_from_position(Vector3(0, 3.4, 11.5), Vector3(0, 1.35, 0))


func _build_stage() -> void:
	var floor_material := _material(Color(0.04, 0.05, 0.11), 0.6, 0.18)
	_box(Vector3(40, 0.1, 30), Vector3(0, FLOOR_Y - 0.05, -3), floor_material)
	# Parlak halkalar ve yarışmacı platformu
	_disc(4.9, 0.02, Vector3(0, FLOOR_Y + 0.01, 1.2), _glowing(BLUE))
	_disc(4.75, 0.04, Vector3(0, FLOOR_Y + 0.02, 1.2), floor_material)
	_disc(0.95, 0.1, Vector3(0, FLOOR_Y + 0.05, 3.6), _glowing(PURPLE))
	_disc(0.85, 0.16, Vector3(0, FLOOR_Y + 0.08, 3.6), floor_material)
	# Kutu sıralarının basamakları (main.gd'deki kutu konumlarıyla aynı)
	var step_material := _material(Color(0.07, 0.08, 0.2), 0.4, 0.3)
	for row in 4:
		var top := (3 - row) * 0.85 - 0.25
		var height := top - FLOOR_Y
		var z := row * 0.75
		_box(Vector3(7.7, height, 0.75), Vector3(0, FLOOR_Y + height / 2.0, z - 0.1), step_material)
		_box(Vector3(7.7, 0.035, 0.02), Vector3(0, top - 0.04, z + 0.28), _glowing(BLUE))


func _build_screens() -> void:
	var half := PRIZES.size() / 2
	_build_prize_screen(PRIZES.slice(0, half), -5.6)
	_build_prize_screen(PRIZES.slice(half), 5.6)

	# Arkadaki büyük ekran
	var frame := _glowing(PURPLE)
	_box(Vector3(8.3, 2.0, 0.1), Vector3(0, 4.25, -3.62), frame)
	_box(Vector3(8.1, 1.8, 0.1), Vector3(0, 4.25, -3.56), _material(Color(0.02, 0.03, 0.1), 0.0, 1.0))
	var title := Label3D.new()
	title.text = "KADER KUTUSU"
	title.font_size = 160
	title.outline_size = 24
	title.outline_modulate = Color(0.35, 0.1, 0.55)
	title.modulate = Color(1.0, 0.82, 0.35)
	title.position = Vector3(0, 4.25, -3.49)
	add_child(title)
	for x: float in [-4.7, 4.7]:
		for i in 5:
			_box(Vector3(0.08, 6.0, 0.08), Vector3(x + i * 0.28 * signf(x), 2.4, -3.9), _glowing(BLUE if i % 2 == 0 else PURPLE))


func _build_prize_screen(amounts: Array[int], x: float) -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(300, 13 * 48 + 8)
	viewport.disable_3d = true
	add_child(viewport)
	_screens.append(viewport)
	for i in amounts.size():
		var background := ColorRect.new()
		background.position = Vector2(8, 8 + i * 48)
		background.size = Vector2(284, 42)
		viewport.add_child(background)
		var label := Label.new()
		label.add_theme_font_size_override("font_size", 32)
		label.size = background.size
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		background.add_child(label)
		_prize_labels[amounts[i]] = label

	var screen := Node3D.new()
	screen.position = Vector3(x, 1.85, 0.6)
	screen.rotation_degrees.y = -16.0 * signf(x)
	add_child(screen)
	_box(Vector3(2.42, 4.94, 0.08), Vector3(0, 0, -0.06), _glowing(BLUE), screen)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_texture = viewport.get_texture()
	var quad := QuadMesh.new()
	quad.size = Vector2(2.3, 4.84)
	quad.material = material
	var instance := MeshInstance3D.new()
	instance.mesh = quad
	screen.add_child(instance)


## Seyirciler MultiMesh ile çizilir: yüzlerce kopya, tek çizim.
func _build_audience() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var places: Array[Vector3] = []
	var riser := _material(Color(0.03, 0.035, 0.09), 0.2, 0.7)
	for row in 6:
		var y := FLOOR_Y + 0.35 + row * 0.55
		var z := -4.8 - row * 0.85
		_box(Vector3(30, y - FLOOR_Y, 0.85), Vector3(0, (y + FLOOR_Y) / 2.0, z), riser)
		for i in 44:
			places.append(Vector3(-13.5 + i * 0.63 + rng.randf_range(-0.1, 0.1), y, z))

	var body := CapsuleMesh.new()
	body.radius = 0.2
	body.height = 0.65
	var head := SphereMesh.new()
	head.radius = 0.13
	head.height = 0.26
	var shirts: Array[Color] = [Color(0.25, 0.15, 0.4), Color(0.12, 0.2, 0.45), Color(0.4, 0.12, 0.15), Color(0.3, 0.3, 0.35), Color(0.1, 0.3, 0.3)]
	var skins: Array[Color] = [Color(0.75, 0.55, 0.42), Color(0.55, 0.38, 0.28), Color(0.85, 0.66, 0.52)]
	_crowd(body, places, 0.32, shirts, rng)
	_crowd(head, places, 0.76, skins, rng)


func _crowd(mesh: PrimitiveMesh, places: Array[Vector3], height: float, colors: Array[Color], rng: RandomNumberGenerator) -> void:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	mesh.material = material
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = mesh
	multi.instance_count = places.size()
	for i in places.size():
		multi.set_instance_transform(i, Transform3D(Basis(), places[i] + Vector3(0, height, 0)))
		multi.set_instance_color(i, colors[rng.randi_range(0, colors.size() - 1)])
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = multi
	add_child(instance)
	_crowd_parts.append(instance)


func _build_lights() -> void:
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-40, 20, 0)
	key.light_energy = 0.6
	add_child(key)
	_spot(Vector3(0, 6.5, 5), Vector3(0, 0.8, 0.5), Color(1.0, 0.9, 0.7), 3.0)
	_spot(Vector3(-7, 6, 1), Vector3(-1, 0, 0), BLUE, 5.0)
	_spot(Vector3(7, 6, 1), Vector3(1, 0, 0), PURPLE, 5.0)

	# Tavandaki ışık direği ve görünen ışık huzmeleri (gerçek sis yerine taklit)
	_box(Vector3(20, 0.15, 0.15), Vector3(0, 6.3, -3), _material(Color(0.2, 0.2, 0.25), 0.8, 0.4))
	for i in 6:
		var x := -7.5 + i * 3.0
		var color := BLUE if i % 2 == 0 else PURPLE
		_disc(0.14, 0.12, Vector3(x, 6.18, -3), _glowing(Color(0.85, 0.9, 1.0)))
		_beam(Vector3(x, 6.15, -3), Vector3(x * 0.55, FLOOR_Y, -1.5), color)


func _spot(from: Vector3, to: Vector3, color: Color, energy: float) -> void:
	var light := SpotLight3D.new()
	light.light_color = color
	light.light_energy = energy
	light.spot_range = 16.0
	light.spot_angle = 30.0
	add_child(light)
	light.look_at_from_position(from, to)


func _beam(from: Vector3, to: Vector3, color: Color) -> void:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform vec3 tint : source_color;
void fragment() {
	ALBEDO = tint;
	ALPHA = 0.16 * clamp(1.0 - UV.y * 2.0, 0.0, 1.0);
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("tint", color)
	var cone := CylinderMesh.new()
	cone.top_radius = 0.1
	cone.bottom_radius = 0.9
	cone.height = from.distance_to(to)
	cone.cap_top = false
	cone.cap_bottom = false
	cone.material = material
	var instance := MeshInstance3D.new()
	instance.mesh = cone
	add_child(instance)
	instance.position = (from + to) / 2.0
	instance.quaternion = Quaternion(Vector3.UP, (from - to).normalized())


func _material(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material


func _glowing(color: Color) -> StandardMaterial3D:
	var material := _material(color, 0.0, 1.0)
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 1.4
	return material


func _box(size: Vector3, pos: Vector3, material: Material, parent: Node3D = self) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	_add(mesh, pos, material, parent)


func _disc(radius: float, height: float, pos: Vector3, material: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	_add(mesh, pos, material, self)


func _add(mesh: PrimitiveMesh, pos: Vector3, material: Material, parent: Node3D) -> void:
	mesh.material = material
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = pos
	parent.add_child(instance)
