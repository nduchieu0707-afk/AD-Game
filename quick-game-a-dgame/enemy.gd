extends CharacterBody2D

var speed: float = 80
var health: int = 3
var damage: int = 1  # Zombie gây 1 damage
var is_dead: bool = false
var attack_cooldown: float = 1.0  # 1 giây tấn công 1 lần
var attack_timer: float = 0

@onready var sprite = $Sprite2D
@onready var collision = $CollisionShape2D

func _ready():
	add_to_group("zombies")
	
	# Random tốc độ và màu sắc
	speed = randf_range(60, 100)
	var hue = randf_range(0.0, 0.3)
	sprite.modulate = Color.from_hsv(hue, 0.8, 0.8)

func _physics_process(delta):
	if is_dead:
		return
	
	# LUÔN đi về bên trái
	velocity = Vector2.LEFT * speed
	move_and_slide()
	
	# Tự hủy khi ra khỏi màn hình
	if global_position.x < -100:
		queue_free()
	
	# Update attack timer
	attack_timer += delta
	
	# Kiểm tra va chạm với player và tấn công
	check_player_collision()

func check_player_collision():
	for i in get_slide_collision_count():
		var collision_info = get_slide_collision(i)
		var collider = collision_info.get_collider()
		
		if collider and collider.is_in_group("player"):
			# Tấn công player nếu hết cooldown
			if attack_timer >= attack_cooldown:
				attack_player(collider)
				attack_timer = 0
				break  # Chỉ tấn công 1 player mỗi lần

func attack_player(player):
	print("Zombie attacked player!")
	
	# Gọi hàm take_damage của player
	if player.has_method("take_damage"):
		player.take_damage(damage)
	
	# Hiệu ứng tấn công
	sprite.modulate = Color.DARK_RED
	await get_tree().create_timer(0.1).timeout
	sprite.modulate = Color.WHITE

func take_damage(damage_amount: int):
	if is_dead:
		return
	
	health -= damage_amount
	
	# Hiệu ứng bị đánh
	sprite.modulate = Color.RED
	await get_tree().create_timer(0.1).timeout
	sprite.modulate = Color.WHITE
	
	if health <= 0:
		die()

func die():
	if is_dead:
		return
	
	is_dead = true
	collision.disabled = true
	velocity = Vector2.ZERO
	
	# Hiệu ứng chết
	sprite.modulate = Color.DARK_RED
	sprite.rotation_degrees = 90  # Ngã xuống
	
	# Thông báo cho spawner
	var spawner = get_node_or_null("/root/Main/ZombieSpawner")
	if spawner and spawner.has_method("on_zombie_died"):
		spawner.on_zombie_died()
	
	# Tự hủy sau 0.5s
	await get_tree().create_timer(0.5).timeout
	queue_free()
