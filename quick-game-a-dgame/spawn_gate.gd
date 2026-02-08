extends Node2D

@export var gate_scene: PackedScene
@export var gate_count: int = 3

var screen_size: Vector2

func _ready():
	screen_size = get_viewport().get_visible_rect().size
	
	# Chờ một frame rồi spawn
	await get_tree().process_frame
	spawn_gates()

func spawn_gates():
	for i in range(gate_count):
		var gate = gate_scene.instantiate()
		add_child(gate)
		
		# Đặt vị trí ngẫu nhiên
		gate.position = Vector2(
			randf_range(100, screen_size.x - 100),
			randf_range(100, screen_size.y - 100)
		)
		
		# Random tốc độ
		gate.move_speed = randf_range(30, 70)
