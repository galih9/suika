class_name RhythmRun
extends RefCounted

## The rules of the Cat Music Festival's two music games. Beats come down `lanes` lanes in time with
## a song and have to be hit when they arrive. The song starts over without end, a little faster each
## time and with more of its notes to play. A run lives on `life`: hitting beats earns some, a missed
## one costs some, and the run is over when it's gone. For DJ Cats that's the number of cats in the
## crowd, for Cat Band the crowd's mood.
## All times are in seconds of the song, which run faster than real ones once it speeds up.

const WAITING := 0
const HIT := 1
const MISSED := 2
## How far off a hit may be, in real seconds.
const PERFECT := 0.065
const GOOD := 0.15
const PERFECT_POINTS := 3
const GOOD_POINTS := 2
const COMBO_STEP := 10  # Every so many beats in a row are worth more...
const MAX_MULTIPLIER := 4  # ...up to this many times the points.
const LEAD_IN := 2.4  # Nothing to hit this early in the song.
const SPEED_STEP := 0.06
const MAX_SPEED := 1.36
## Steps from one beat to the next at least, each time the song comes round.
const GAPS: Array[int] = [4, 3, 2]
## From this round on, some beats come in pairs: at the start of a bar, and later of a half bar.
const PAIRS_FROM := 2

var mode: int
var lanes: int
var rules: Dictionary
var clock := 0.0
var notes: Array[Dictionary] = []  # {"id", "time", "lane", "state", "at"}
var life := 0.0
var combo := 0
var best_combo := 0
var hits := 0
var misses := 0
var score := 0

var _built := 0  # Rounds of the song that are laid out.
var _round := 0
var _next_id := 0


## `life_rules`: "start" and "most" of it, what a "hit" earns and a "miss" costs, and one more for every
## "combo" beats in a row (0: none).
func _init(game_mode: int, lane_count: int, life_rules: Dictionary) -> void:
	mode = game_mode
	lanes = lane_count
	rules = life_rules
	life = float(rules["start"])
	_lay_round()


func length() -> float:
	return FestivalSongs.length(mode)


## How many times faster than written the song is going.
func speed() -> float:
	return speed_in(_round)


static func speed_in(song_round: int) -> float:
	return minf(1.0 + SPEED_STEP * float(song_round), MAX_SPEED)


func is_over() -> bool:
	return life <= 0.0


func multiplier() -> int:
	return mini(1 + combo / COMBO_STEP, MAX_MULTIPLIER)


## Moves the song on. Returns what happened: {"type": "miss", "note"} or {"type": "faster"}.
func tick(song_seconds: float) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if is_over():
		return events
	clock += song_seconds
	if clock > (float(_built) - 0.5) * length():
		_lay_round()
	for n in notes:
		if n["state"] == WAITING and clock - float(n["time"]) > GOOD * speed():
			n["state"] = MISSED
			n["at"] = clock
			misses += 1
			combo = 0
			life = maxf(life - float(rules["miss"]), 0.0)
			events.append({"type": "miss", "note": n})
			if is_over():
				return events
	notes = notes.filter(func(n: Dictionary) -> bool: return n["state"] == WAITING or clock - float(n["at"]) < 1.0)
	var now := maxi(floori(clock / length()), 0)
	if now > _round:
		var before := speed()
		_round = now
		if speed() > before + 0.001:
			events.append({"type": "faster"})
	return events


## The player hits a lane: {"type": "hit", "note", "perfect", "points", "gained"} or, with no beat near,
## {"type": "empty"}, which only ends the combo.
func press(lane: int) -> Dictionary:
	if is_over():
		return {"type": "empty"}
	for n in notes:
		if n["state"] != WAITING or int(n["lane"]) != lane:
			continue
		var off := absf(float(n["time"]) - clock) / speed()
		if off > GOOD:
			break  # They're in order, so the others are further off.
		n["state"] = HIT
		n["at"] = clock
		var points := (PERFECT_POINTS if off <= PERFECT else GOOD_POINTS) * multiplier()
		score += points
		hits += 1
		combo += 1
		best_combo = maxi(best_combo, combo)
		var before := life
		life += float(rules["hit"])
		if int(rules["combo"]) > 0 and combo % int(rules["combo"]) == 0:
			life += 1.0
		life = minf(life, float(rules["most"]))
		return {"type": "hit", "note": n, "perfect": off <= PERFECT, "points": points, "gained": life > before}
	combo = 0
	return {"type": "empty"}


## Lays out the beats for the next time the song comes round.
func _lay_round() -> void:
	var song: Dictionary = FestivalSongs.SONGS[mode]
	var step := FestivalSongs.beat(mode) / 4.0
	var gap := GAPS[mini(_built, GAPS.size() - 1)]
	var from := float(_built) * length()
	var last_step := -100
	var last_pitch := -1
	var lane := lanes / 2
	for entry: Array in song["notes"]:
		var at := int(entry[0])
		if at - last_step < gap or (_built == 0 and float(at) * step < LEAD_IN):
			continue
		if last_pitch >= 0:
			lane = _lane_after(lane, int(entry[1]) - last_pitch)
		last_step = at
		last_pitch = int(entry[1])
		_add(from + float(at) * step, lane)
		var pair_every := FestivalSongs.STEPS if _built == PAIRS_FROM else FestivalSongs.STEPS / 2
		if _built >= PAIRS_FROM and at % pair_every == 0:
			_add(from + float(at) * step, (lane + 2) % lanes)
	_built += 1


func _add(time: float, lane: int) -> void:
	notes.append({"id": _next_id, "time": time, "lane": lane, "state": WAITING, "at": 0.0})
	_next_id += 1


## The lanes follow the tune: up is right, down is left, and the same note stays. At an edge it turns
## back, so a new note is always in a new lane.
func _lane_after(lane: int, rise: int) -> int:
	if rise == 0:
		return lane
	var by := signi(rise) * (1 if absi(rise) <= 4 else 2)
	var next := clampi(lane + by, 0, lanes - 1)
	return next if next != lane else clampi(lane - signi(rise), 0, lanes - 1)
