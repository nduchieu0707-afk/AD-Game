extends Area2D

var speed: float = 400
var damage: int = 1

@onready var timer = $Timer

func _ready():
	timer.start(2)
	
	# Kết nối signal
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	position.x += speed * delta  # LUÔN đi sang phải

func setup(bullet_speed: float, bullet_damage: int):
	speed = bullet_speed
	damage = bullet_damage

func _on_body_entered(body):
	# Kiểm tra nếu là zombie
	if body and body.is_in_group("zombies"):
		print("Bullet hit zombie!")
		if body.has_method("take_damage"):
			body.take_damage(damage)
		queue_free()

func _on_timer_timeout():
	queue_free()
