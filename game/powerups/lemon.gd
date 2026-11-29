class_name Lemon
extends PowerUp


func can_apply(run: RunScript, index: int) -> bool:
	return super(run, index) and run.deck.size() > 1


func _execute(run: RunScript, index: int) -> void:
	run.remove_ball(index)
