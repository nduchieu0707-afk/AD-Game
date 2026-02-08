extends CharacterBody2D

var speed: float = 80
var health: int = 500  # Boss có nhiều máu
var damage: int = 50   # Boss gây damage lớn
var is_dead: bool = false
var attack_cooldown: float = 1.0
var attack_timer: float = 0

@onready var sprite = $Sprite2D
@onready var collision = $CollisionShape2D

func _ready():
	add_to_group("zombies")
	
	# Boss có màu đỏ và lớn hơn
	speed = 40  # Boss chậm hơn zombie thường
	sprite.scale = Vector2(1.5, 1.5)  # Lớn hơn
	sprite.modulate = Color.RED  # Màu đỏ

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
			if attack_timer >= attack_cooldown:
				attack_player(collider)
				attack_timer = 0
				break

func attack_player(player):
	print("BOSS attacked player!")
	
	# Gọi hàm take_damage của player
	if player.has_method("take_damage"):
		player.take_damage(damage)
	
	# Hiệu ứng tấn công - FIX: không dùng await
	sprite.modulate = Color.DARK_RED
	
	# Sử dụng Timer node thay vì create_timer
	var hit_timer = Timer.new()
	hit_timer.wait_time = 0.1
	hit_timer.one_shot = true
	add_child(hit_timer)
	
	hit_timer.timeout.connect(func():
		if is_instance_valid(self):
			sprite.modulate = Color.RED
		hit_timer.queue_free()
	)
	
	hit_timer.start()

func take_damage(damage_amount: int):
	if is_dead:
		return
	
	health -= damage_amount
	print("BOSS took " + str(damage_amount) + " damage! Health: " + str(health))
	
	# Hiệu ứng bị đánh - FIX: không dùng await
	sprite.modulate = Color.WHITE
	
	var hit_timer = Timer.new()
	hit_timer.wait_time = 0.1
	hit_timer.one_shot = true
	add_child(hit_timer)
	
	hit_timer.timeout.connect(func():
		if is_instance_valid(self):
			sprite.modulate = Color.RED
		hit_timer.queue_free()
	)
	
	hit_timer.start()
	
	if health <= 0:
		die()

func die():
	if is_dead:
		return
	
	is_dead = true
	collision.disabled = true
	velocity = Vector2.ZERO
	
	print("BOSS DEFEATED!")
	
	# Hiệu ứng chết
	sprite.modulate = Color.DARK_RED
	sprite.rotation_degrees = 90
	
	# Thông báo cho spawner
	var spawner = get_node_or_null("/root/Main/ZombieSpawner")
	if spawner and spawner.has_method("on_zombie_died"):
		spawner.on_zombie_died()
	
	# Tự hủy sau 0.5s - FIX: dùng Timer node
	var death_timer = Timer.new()
	death_timer.wait_time = 0.5
	death_timer.one_shot = true
	add_child(death_timer)
	
	death_timer.timeout.connect(func():
		if is_instance_valid(self):
			queue_free()
		death_timer.queue_free()
	)
	
	death_timer.start()
