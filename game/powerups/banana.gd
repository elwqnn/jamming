class_name Banana
extends PowerUp

@export var ball_type: BallType

func can_apply(run, index) -> bool:
	return super(run, index) and ball_type != null and run.deck[index] != ball_type

func _execute(run, index) -> void:
	run.replace_ball(index, ball_type)
