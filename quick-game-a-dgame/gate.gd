extends Area2D

@export var move_speed: float = 50.0
@export var min_value: int = -3
@export var max_value: int = 5

var value: int = 1
var is_active: bool = true

@onready var sprite = $Sprite2D
@onready var label = $Label

func _ready():
	randomize_gate()
	update_appearance()
	# KẾT NỐI VỚI CALL_DEFERRED
	call_deferred("connect_signals")

func connect_signals():
	body_entered.connect(_on_body_entered)

func _process(delta):
	if is_active:
		position.x -= move_speed * delta
		
		if position.x < -100:
			call_deferred("respawn")

func randomize_gate():
	value = randi_range(min_value, max_value)
	
	if value > 0:
		value = min(value, 3)

func update_appearance():
	if value > 0:
		label.text = "+" + str(value)
		sprite.modulate = Color.GREEN
	else:
		label.text = str(value)
		sprite.modulate = Color.RED

func _on_body_entered(body):
	if not is_active:
		return
	
	if body and body.is_in_group("player"):
		# KIỂM TRA MAX PLAYERS
		if value > 0:
			if body.has_method("can_add_players"):
				if not body.can_add_players():
					print("Max players reached! Gate rejected.")
					call_deferred("show_max_message")
					return
		
		print("Gate activated: " + str(value))
		
		# GỌI VỚI CALL_DEFERRED
		body.call_deferred("update_player_count", value)
		
		# TẮT GATE VỚI CALL_DEFERRED
		call_deferred("deactivate_gate")

func deactivate_gate():
	is_active = false
	sprite.visible = false
	label.visible = false
	$CollisionShape2D.set_deferred("disabled", true)  # SỬ DỤNG SET_DEFERRED CHO COLLISION
	
	# Respawn sau 1 giây
	await get_tree().create_timer(1.0).timeout
	call_deferred("respawn")

func show_max_message():
	label.text = "MAX!"
	sprite.modulate = Color.GRAY
	
	await get_tree().create_timer(0.5).timeout
	update_appearance()

func respawn():
	randomize_gate()
	update_appearance()
	
	var screen_size = get_viewport().get_visible_rect().size
	position = Vector2(
		screen_size.x + 100,
		randf_range(100, screen_size.y - 100)
	)
	
	is_active = true
	sprite.visible = true
	label.visible = true
	$CollisionShape2D.set_deferred("disabled", false)
