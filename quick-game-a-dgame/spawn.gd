extends Node2D

@export var zombie_scene: PackedScene
@export var boss_scene: PackedScene  # Scene boss
@export var spawn_rate: float = 2.0
@export var max_zombies: int = 40
@export var boss_spawn_chance: float = 0.1  # 10% spawn boss thay vì zombie

var spawn_timer: float = 0
var zombie_count: int = 0
var screen_size: Vector2

func _ready():
	screen_size = get_viewport().get_visible_rect().size
	spawn_timer = spawn_rate
	
	# Spawn zombie ban đầu
	for i in range(3):
		await get_tree().create_timer(0.5).timeout
		spawn_zombie()

func _process(delta):
	spawn_timer -= delta
	
	if spawn_timer <= 0 and zombie_count < max_zombies:
		# Quyết định spawn zombie hay boss
		if boss_scene and randf() < boss_spawn_chance:
			spawn_boss()
		else:
			spawn_zombie()
		
		spawn_timer = spawn_rate

func spawn_zombie():
	if not zombie_scene:
		return
	
	var zombie = zombie_scene.instantiate()
	get_parent().add_child(zombie)
	
	# Spawn từ bên phải màn hình
	var spawn_pos = Vector2(
		screen_size.x + 50,
		randf_range(50, screen_size.y - 50)
	)
	
	zombie.global_position = spawn_pos
	zombie_count += 1
	
	# Kết nối signal khi zombie chết
	zombie.tree_exiting.connect(func(): 
		on_zombie_died()
	)

func spawn_boss():
	if not boss_scene:
		return
	
	var boss = boss_scene.instantiate()
	get_parent().add_child(boss)
	
	# Spawn từ bên phải màn hình - VỊ TRÍ GIỐNG ZOMBIE
	var spawn_pos = Vector2(
		screen_size.x + 50,
		randf_range(50, screen_size.y - 50)
	)
	
	boss.global_position = spawn_pos
	zombie_count += 1  # Vẫn tính vào tổng số zombie
	
	print("BOSS spawned! (Rare enemy)")
	
	# Kết nối signal khi boss chết
	boss.tree_exiting.connect(func(): 
		on_zombie_died()  # Boss chết cũng gọi on_zombie_died
	)

func on_zombie_died():
	zombie_count -= 1
	
	# Tăng độ khó
	spawn_rate = max(0.5, spawn_rate * 0.95)
