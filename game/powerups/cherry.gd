class_name Cherry
extends PowerUp


func _execute(run: RunScript, index: int) -> void:
	run.add_ball(run.deck[index])
