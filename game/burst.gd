extends CPUParticles2D


func fire(at: Vector2, tint: Color, toward: Vector2) -> CPUParticles2D:
	var burst: CPUParticles2D = self
	if emitting:
		burst = duplicate(0) as CPUParticles2D
		get_parent().add_child(burst)
		burst.finished.connect(burst.queue_free)
	burst.global_position = at
	burst.color = tint
	burst.direction = toward
	burst.restart()
	return burst
