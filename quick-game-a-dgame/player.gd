extends CharacterBody2D

@export var speed: float = 200
@export var bullet_scene: PackedScene
@export var fire_rate: float = 0.5
@export var bullet_speed: float = 400
@export var max_health: int = 100
@export var invulnerability_time: float = 1.0
@export var max_players: int = 5

var fire_timer: float = 0
var player_count: int = 1
var active_players: Array = []
var can_shoot: bool = true
var current_health: int = max_health
var is_invulnerable: bool = false
var invulnerability_timer: float = 0

@onready var sprite = $Sprite2D

func _ready():
	add_to_group("player")
	active_players.append(self)
	current_health = max_health
	update_ui()

func _physics_process(delta: float) -> void:
	move_4direction()
	move_and_slide()
	
	if is_invulnerable:
		invulnerability_timer -= delta
		if invulnerability_timer <= 0:
			is_invulnerable = false
			sprite.modulate = Color.WHITE
	
	if can_shoot:
		fire_timer += delta
		if fire_timer >= fire_rate:
			shoot_bullets()
			fire_timer = 0

func move_4direction():
	var direction = Vector2.ZERO
	direction.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	direction.y = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	
	if direction.length() > 0:
		direction = direction.normalized()
	
	velocity = direction * speed

func shoot_bullets():
	for player in active_players:
		if player and is_instance_valid(player):
			var bullet = bullet_scene.instantiate()
			get_parent().add_child(bullet)
			bullet.global_position = player.global_position
			
			if bullet.has_method("setup"):
				bullet.call_deferred("setup", bullet_speed, 1)

func take_damage(damage_amount: int):
	if is_invulnerable:
		return
	
	current_health -= damage_amount
	print("Player took " + str(damage_amount) + " damage! Health: " + str(current_health))
	
	sprite.modulate = Color.RED
	is_invulnerable = true
	invulnerability_timer = invulnerability_time
	
	update_health_ui()
	
	if current_health <= 0:
		game_over()

func update_health_ui():
	var health_label = get_node_or_null("../HealthLabel")
	if health_label:
		health_label.text = "HP: " + str(current_health) + "/" + str(max_health)

func game_over():
	print("GAME OVER!")
	get_tree().reload_current_scene()

func update_player_count(change: int):
	# KIỂM TRA GIỚI HẠN TRƯỚC KHI CỘNG
	if change > 0:
		if player_count >= max_players:
			print("Max players reached! (" + str(max_players) + ")")
			return
	
	player_count += change
	
	# Đảm bảo không dưới 1 và không vượt max
	player_count = clamp(player_count, 1, max_players)
	
	# Cập nhật UI
	update_ui()
	
	# Thêm/bớt player VỚI CALL_DEFERRED
	if change > 0:
		call_deferred("add_players", change)
	elif change < 0:
		call_deferred("remove_players", -change)

func add_players(count: int):
	# TÍNH SỐ PLAYER CÓ THỂ THÊM
	var can_add = min(count, max_players - active_players.size())
	
	for i in range(can_add):
		if active_players.size() < max_players:
			spawn_new_player()
		else:
			print("Cannot add more players - max reached")
			break

func remove_players(count: int):
	var remove_count = min(count, active_players.size() - 1)
	for i in range(remove_count):
		if active_players.size() > 1:
			var last_player = active_players[-1]
			if last_player != self:
				active_players.erase(last_player)
				last_player.queue_free()

# SỬA HÀM NÀY - SỬ DỤNG CALL_DEFERRED
func spawn_new_player():
	if active_players.size() >= max_players:
		return
	
	# Tạo player mới
	var new_player = duplicate()
	
	# THÊM VÀO SCENE VỚI CALL_DEFERRED
	get_parent().call_deferred("add_child", new_player)
	
	# SETUP SAU KHI ĐƯỢC THÊM VÀO SCENE
	new_player.call_deferred("setup_new_player_deferred", global_position, active_players)

# HÀM MỚI - ĐƯỢC GỌI SAU KHI NODE ĐÃ TRONG SCENE
func setup_new_player_deferred(spawn_position: Vector2, player_list: Array):
	# KIỂM TRA LẠI TRƯỚC KHI SETUP
	if active_players.size() >= max_players:
		print("Max players reached, removing extra")
		queue_free()
		return
	
	# Đặt vị trí
	global_position = spawn_position + Vector2(randf_range(-30, 30), randf_range(-30, 30))
	
	# Copy các giá trị từ player chính
	player_count = 1
	active_players = player_list
	
	# Thêm vào danh sách (nếu chưa có)
	if not self in active_players:
		active_players.append(self)
	
	# Update UI
	update_ui()

func update_ui():
	var label = get_node_or_null("../PlayerCountLabel")
	if label:
		label.text = "Players: " + str(player_count) + "/" + str(max_players)

func can_add_players() -> bool:
	return player_count < max_players

func get_current_players() -> int:
	return player_count
