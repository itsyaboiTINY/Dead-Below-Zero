extends RefCounted

var capacity := 24
var rounds := 24
var damage := 35
var interval := 0.115
var reload_time := 1.45
var remaining := 0.0
var cooldown := 0.0

func reload_mag():
	if remaining <= 0 and rounds < capacity:
		remaining = reload_time

func tick(dt):
	cooldown = maxf(0, cooldown - dt)
	if remaining > 0:
		remaining = maxf(0, remaining - dt)
		if remaining == 0:
			rounds = capacity

func fire():
	if remaining > 0 or cooldown > 0 or rounds == 0:
		return false
	rounds -= 1
	cooldown = interval
	if rounds == 0:
		reload_mag()
	return true
