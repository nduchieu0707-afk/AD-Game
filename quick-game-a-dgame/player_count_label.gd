# PlayerCountLabel.gd
extends Label

func _ready():
	update_display()

func update_display():
	# Tìm player trong scene
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		var player = players[0]
		if player.has_method("get_current_players"):
			var current = player.get_current_players()
			text = "Players: " + str(current) + "/5"  # Hardcode 5 vì đã set max
	else:
		text = "Players: 1/5"

# Có thể gọi hàm này từ player khi thay đổi
func _on_player_count_changed(new_count: int):
	text = "Players: " + str(new_count) + "/5"
