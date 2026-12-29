extends RefCounted

const BREAK = 5.0
var spawn_delay=1.
var wave := 0
var pending := 0
var delay := 2.0
var banner := 0.0

func tick(dt, active):
	delay -= dt
	banner = maxf(0,banner-dt)
	if pending == 0 and active == 0:
		if delay > 0:
			return false
		wave += 1
		banner = 1.65
		pending = 3 + 2*wave
	if pending > 0 and delay <= 0 and active < preload("res://actors/roster.gd").ACTIVE_CAP:
		pending -= 1
		delay = maxf(.24,.87-wave*.05)*spawn_delay
		return true
	return false


