extends Area3D
## Tek bir altın kutu: tıklanabilir, kapağı açılır.

signal clicked(number: int)

const GOLD := Color(1.0, 0.72, 0.2)
const OWN := Color(0.2, 0.75, 1.0)

var number := 0
var _lid: Node3D
var _label: Label3D
var _material := StandardMaterial3D.new()


func _ready() -> void:
	_material.albedo_color = GOLD
	_material.metallic = 0.5
	_material.roughness = 0.35
	_add_mesh(self, Vector3(0.8, 0.5, 0.5), Vector3.ZERO)
	_lid = Node3D.new()
	_lid.position = Vector3(0, 0.25, -0.25)
	add_child(_lid)
	_add_mesh(_lid, Vector3(0.8, 0.12, 0.5), Vector3(0, 0.06, 0.25))
	_label = Label3D.new()
	_label.text = str(number)
	_label.font_size = 64
	_label.outline_size = 16
	_label.position = Vector3(0, 0, 0.27)
	add_child(_label)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.85, 0.65, 0.55)
	shape.shape = box
	shape.position.y = 0.06
	add_child(shape)
	input_event.connect(_on_input_event)


func mark_as_own(own: bool) -> void:
	_material.albedo_color = OWN if own else GOLD


func open(amount_text: String) -> void:
	_material.albedo_color = Color(0.25, 0.22, 0.2)
	_label.text = amount_text.replace(" ", "\n")
	_label.font_size = 34
	create_tween().tween_property(_lid, "rotation:x", deg_to_rad(-125.0), 0.5)


func _add_mesh(parent: Node3D, size: Vector3, pos: Vector3) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = _material
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = pos
	parent.add_child(instance)


func _on_input_event(_camera: Node, event: InputEvent, _pos: Vector3, _normal: Vector3, _shape: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit(number)
