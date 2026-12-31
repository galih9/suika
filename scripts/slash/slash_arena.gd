class_name SlashArena
extends Node2D

## Self-contained Fruit Ninja-style gameplay arena for Slash Mode.
## Throws the catalog's biggest fruits and occasional bombs into a clear sky,
## slices fruits along the swipe angle via `fruit_slice.gdshader` (the pieces can be
## sliced again just for fun, only the first cut scores), spawns juice
## splatters & bursts, tracks multi-slice combos, and manages 3 hearts.

signal score_changed(new_score: int, new_best: int, delta_points: int)
signal hearts_changed(hearts: int, max_hearts: int, reason: String, world_pos: Vector2)
signal fruit_slashed(level: int, pos: Vector2, swipe_dir: Vector2, points: int, streak: int)
signal combo_achieved(count: int, bonus: int, pos: Vector2, palette: PackedColorArray)
signal bomb_slashed(pos: Vector2)
signal fruit_missed(level: int, x_pos: float)
signal game_over(final_score: int, is_new_best: bool, fruits_slashed: int, best_combo: int)

const SLICE_SHADER_PATH := "res://shaders/fruit_slice.gdshader"
const BOMB_TEX_PATH := "res://assets/powerup_bomb.png"

const MAX_HEARTS := 3
const BIG_FRUIT_LEVELS: Array[int] = [10, 11, 12, 13, 14]
const BIG_FRUIT_WEIGHTS: Array[float] = [10.0, 15.0, 20.0, 25.0, 30.0]
const FRUIT_PIXEL_SCALE := 3.0
const BOMB_PIXEL_SCALE := 6.0
const BOMB_RADIUS := 48.0
const GRAVITY := 1280.0
const MAX_FIELD := 1200.0
const COMBO_WINDOW := 0.22
const MIN_WHOOSH_DIST := 16.0

## Must match MAX_CUTS in fruit_slice.gdshader.
const MAX_CUTS := 5
## Extra cuts stop while this many pieces are flying, to stay smooth on phones.
const MAX_PIECES := 48
## Pieces with a smaller area than this (in screen pixels) can't be cut again.
const MIN_RECUT_AREA := 2400.0
## A fresh piece ignores the blade this long, so the swipe that made it doesn't shred it.
const RECUT_DELAY := 0.1
## Swipes this close to a piece's middle always count, so small pieces aren't fiddly to hit.
const RECUT_TOUCH_RADIUS := 18.0

const CLASSIC_FLESH_COLORS := {
	10: Color("#FFD39E"), # Peach
	11: Color("#FFF0F5"), # Dragonfruit
	12: Color("#FFE659"), # Pineapple
	13: Color("#C8F582"), # Melon
	14: Color("#FF4D6D"), # Watermelon
}


class ThrownItem:
	var sprite: Sprite2D
	var is_bomb: bool = false
	var level: int = 14
	var radius: float = 96.0
	var pos: Vector2
	var vel: Vector2
	var rot: float = 0.0
	var ang_vel: float = 0.0
	var entered_playfield: bool = false
	var sliced: bool = false


class SlicedHalf:
	var sprite: Sprite2D
	var mat: ShaderMaterial
	var level: int = 14
	var pos: Vector2
	var vel: Vector2
	var rot: float = 0.0
	var ang_vel: float = 0.0
	var flash_time: float = 0.12
	## Outline in texels from the fruit's centre, already clipped by every cut.
	var outline: PackedVector2Array
	## Middle of the outline in texels. `pos` is where it sits in the arena.
	var centroid: Vector2
	## Screen-pixel area of the outline.
	var area: float = 0.0
	## Each cut keeps the side where dot(texel, (x, y)) >= z.
	var cuts := PackedVector3Array()
	var born: float = 0.0


var score: int = 0
var best_score: int = 0
var hearts: int = MAX_HEARTS
var is_game_over: bool = false
var fruits_slashed: int = 0
var best_combo: int = 0
var wave_number: int = 0

var _play_size: Vector2 = Vector2(720.0, 1280.0)
var _top_safe_y: float = 170.0
var _slice_shader: Shader
var _bomb_texture: Texture2D
var _rng := RandomNumberGenerator.new()

var _splatter: SlashSplatter
var _halves_layer: Node2D
var _items_layer: Node2D
var _bomb_fx_layer: _BombFxLayer
var _effects: MergeEffects
var _blade: SlashBlade

var _items: Array[ThrownItem] = []
var _halves: Array[SlicedHalf] = []
var _pending_spawns: Array[Dictionary] = []
var _wave_cooldown: float = 0.55

var _combo_count: int = 0
var _combo_timer: float = 0.0
var _combo_last_pos: Vector2 = Vector2.ZERO
var _combo_last_palette: PackedColorArray = PackedColorArray()

var _is_slashing: bool = false
var _pointer_id: int = -1
var _last_slash_pos: Vector2 = Vector2.ZERO
var _clock: float = 0.0


func _init() -> void:
	_splatter = SlashSplatter.new()
	add_child(_splatter)

	_halves_layer = Node2D.new()
	add_child(_halves_layer)

	_items_layer = Node2D.new()
	add_child(_items_layer)

	_bomb_fx_layer = _BombFxLayer.new()
	add_child(_bomb_fx_layer)

	_effects = MergeEffects.new()
	add_child(_effects)

	_blade = SlashBlade.new()
	add_child(_blade)


func _ready() -> void:
	FruitRegistry.ensure_textures_ready()
	_rng.randomize()
	_slice_shader = load(SLICE_SHADER_PATH) as Shader
	_bomb_texture = load(BOMB_TEX_PATH) as Texture2D
	_bomb_fx_layer.bind_arena(self)
	reset_game()


func set_play_area(viewport_size: Vector2, top_safe_y: float) -> void:
	_play_size = Vector2(maxf(viewport_size.x, 320.0), maxf(viewport_size.y, 480.0))
	_top_safe_y = clampf(top_safe_y, 60.0, _play_size.y * 0.45)


func reset_game() -> void:
	_clear_active_nodes()
	score = 0
	best_score = SaveManager.get_high_score(GameMode.Mode.SLASH)
	hearts = MAX_HEARTS
	is_game_over = false
	fruits_slashed = 0
	best_combo = 0
	wave_number = 0
	_wave_cooldown = 0.45
	_combo_count = 0
	_combo_timer = 0.0
	_is_slashing = false
	_pointer_id = -1
	_clock = 0.0

	score_changed.emit(score, best_score, 0)
	hearts_changed.emit(hearts, MAX_HEARTS, "reset", Vector2.ZERO)


func cancel_slash() -> void:
	_is_slashing = false
	_pointer_id = -1
	_blade.end_stroke()


func refresh_skin() -> void:
	for item in _items:
		if item.is_bomb or not is_instance_valid(item.sprite):
			continue
		var tex := FruitRegistry.textures.get_texture(item.level)
		item.sprite.texture = tex
	for half in _halves:
		if not is_instance_valid(half.sprite):
			continue
		var tex := FruitRegistry.textures.get_texture(half.level)
		half.sprite.texture = tex
		if half.mat != null:
			half.mat.set_shader_parameter("region_uv", compute_region_uv(tex))
			half.mat.set_shader_parameter("flesh_color", get_flesh_color(half.level))


func _clear_active_nodes() -> void:
	for item in _items:
		if is_instance_valid(item.sprite):
			item.sprite.queue_free()
	_items.clear()
	for half in _halves:
		if is_instance_valid(half.sprite):
			half.sprite.queue_free()
	_halves.clear()
	_pending_spawns.clear()
	_splatter.clear()
	_effects.clear_all()
	_blade.clear()
	_bomb_fx_layer.queue_redraw()


func _physics_process(delta: float) -> void:
	if is_game_over:
		return
	_clock += delta

	if _combo_count > 0:
		_combo_timer -= delta
		if _combo_timer <= 0.0:
			_flush_combo()

	_tick_spawner(delta)
	_tick_items(delta)
	_tick_halves(delta)
	_bomb_fx_layer.queue_redraw()


func _tick_spawner(delta: float) -> void:
	for i in range(_pending_spawns.size() - 1, -1, -1):
		var entry := _pending_spawns[i]
		entry["delay"] = float(entry["delay"]) - delta
		if float(entry["delay"]) <= 0.0:
			var is_bomb := bool(entry["is_bomb"])
			var lvl := int(entry["level"])
			_pending_spawns.remove_at(i)
			if is_bomb:
				spawn_thrown_bomb()
			else:
				spawn_thrown_fruit(lvl)

	if _pending_spawns.is_empty() and _items.is_empty():
		_wave_cooldown -= delta
		if _wave_cooldown <= 0.0:
			_queue_next_wave()


func _queue_next_wave() -> void:
	wave_number += 1
	var item_count := 1 if wave_number == 1 else _rng.randi_range(2, mini(3 + floori(wave_number / 3.0), 5))
	if wave_number == 1 and _rng.randf() < 0.65:
		item_count = 2

	var bomb_chance := 0.0 if wave_number == 1 else clampf(0.18 + float(wave_number - 2) * 0.025, 0.18, 0.36)
	var bombs_in_wave := 0
	var max_bombs := 1 if wave_number < 5 else 2
	var delay := 0.0

	for i in range(item_count):
		var spawn_bomb := i > 0 and bombs_in_wave < max_bombs and _rng.randf() < bomb_chance
		if spawn_bomb:
			bombs_in_wave += 1
		_pending_spawns.append({
			"delay": delay,
			"is_bomb": spawn_bomb,
			"level": _pick_big_fruit_level(),
		})
		delay += _rng.randf_range(0.09, 0.24)

	_wave_cooldown = clampf(0.72 - float(wave_number) * 0.03, 0.34, 0.72)


func _pick_big_fruit_level() -> int:
	var total := 0.0
	for w in BIG_FRUIT_WEIGHTS:
		total += w
	var roll := _rng.randf_range(0.0, total)
	var accum := 0.0
	for i in range(BIG_FRUIT_LEVELS.size()):
		accum += BIG_FRUIT_WEIGHTS[i]
		if roll <= accum:
			return BIG_FRUIT_LEVELS[i]
	return BIG_FRUIT_LEVELS[BIG_FRUIT_LEVELS.size() - 1]


func spawn_thrown_fruit(level: int = -1, custom_pos: Vector2 = Vector2.INF, custom_vel: Vector2 = Vector2.INF) -> Dictionary:
	var chosen := level if level >= 0 else _pick_big_fruit_level()
	var tex := FruitRegistry.textures.get_texture(chosen)
	var radius := _get_fruit_radius(chosen, tex)
	var kin := _compute_launch_kinematics(radius, custom_pos, custom_vel)

	var spr := Sprite2D.new()
	spr.centered = true
	spr.texture = tex
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.scale = Vector2(FRUIT_PIXEL_SCALE, FRUIT_PIXEL_SCALE)
	spr.position = kin["pos"]
	spr.rotation = _rng.randf_range(-0.4, 0.4)
	_items_layer.add_child(spr)

	var item := ThrownItem.new()
	item.sprite = spr
	item.is_bomb = false
	item.level = chosen
	item.radius = radius
	item.pos = kin["pos"]
	item.vel = kin["vel"]
	item.rot = spr.rotation
	item.ang_vel = _rng.randf_range(-2.6, 2.6)
	item.entered_playfield = item.pos.y <= _play_size.y - radius * 0.2
	_items.append(item)
	return {"level": chosen, "radius": radius, "pos": item.pos}


func spawn_thrown_bomb(custom_pos: Vector2 = Vector2.INF, custom_vel: Vector2 = Vector2.INF) -> Dictionary:
	var radius := BOMB_RADIUS
	var kin := _compute_launch_kinematics(radius, custom_pos, custom_vel)

	var spr := Sprite2D.new()
	spr.centered = true
	spr.texture = _bomb_texture
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.scale = Vector2(BOMB_PIXEL_SCALE, BOMB_PIXEL_SCALE)
	spr.position = kin["pos"]
	spr.rotation = _rng.randf_range(-0.25, 0.25)
	_items_layer.add_child(spr)

	var item := ThrownItem.new()
	item.sprite = spr
	item.is_bomb = true
	item.level = -1
	item.radius = radius
	item.pos = kin["pos"]
	item.vel = kin["vel"]
	item.rot = spr.rotation
	item.ang_vel = _rng.randf_range(-3.2, 3.2)
	item.entered_playfield = item.pos.y <= _play_size.y - radius * 0.2
	_items.append(item)
	return {"radius": radius, "pos": item.pos}


func _get_fruit_radius(level: int, tex: Texture2D) -> float:
	if tex is AtlasTexture:
		var region_w := (tex as AtlasTexture).region.size.x
		if region_w > 0.0:
			return maxf((region_w - FruitTextureCache.SPRITE_MARGIN * 2.0) * FRUIT_PIXEL_SCALE * 0.5, 42.0)
	var def := FruitRegistry.catalog.get_fruit(level)
	if def != null:
		return def.radius * 0.75
	return 64.0


func _compute_launch_kinematics(radius: float, custom_pos: Vector2, custom_vel: Vector2) -> Dictionary:
	if custom_pos != Vector2.INF and custom_vel != Vector2.INF:
		return {"pos": custom_pos, "vel": custom_vel}

	# On wide screens fruit is thrown in the middle, close enough together for combos.
	var margin := maxf(clampf(radius + 26.0, 76.0, _play_size.x * 0.28), (_play_size.x - MAX_FIELD) * 0.5)
	var start_x := _rng.randf_range(margin, maxf(_play_size.x - margin, margin + 10.0))
	var start_y := _play_size.y + radius + _rng.randf_range(24.0, 56.0)
	var pos := Vector2(start_x, start_y) if custom_pos == Vector2.INF else custom_pos

	var min_peak_y := _top_safe_y + radius + 34.0
	var max_peak_y := maxf(min_peak_y + 40.0, _play_size.y * 0.44)
	var peak_y := _rng.randf_range(min_peak_y, max_peak_y)
	var rise := maxf(pos.y - peak_y, 260.0)
	var vy := -sqrt(2.0 * GRAVITY * rise)
	var time_to_peak := -vy / GRAVITY
	var flight_time := maxf(time_to_peak * 2.0, 0.7)

	# Bias horizontal target inward so fruits arc gracefully across the sky without clipping edges.
	var target_x := _rng.randf_range(margin, maxf(_play_size.x - margin, margin + 10.0))
	if pos.x < _play_size.x * 0.35:
		target_x = _rng.randf_range(_play_size.x * 0.4, _play_size.x - margin)
	elif pos.x > _play_size.x * 0.65:
		target_x = _rng.randf_range(margin, _play_size.x * 0.6)
	var vx := (target_x - pos.x) / flight_time
	var vel := Vector2(vx, vy) if custom_vel == Vector2.INF else custom_vel
	return {"pos": pos, "vel": vel}


func _tick_items(delta: float) -> void:
	for i in range(_items.size() - 1, -1, -1):
		var item := _items[i]
		if item.sliced:
			_items.remove_at(i)
			continue
		item.vel.y += GRAVITY * delta
		item.pos += item.vel * delta
		item.rot += item.ang_vel * delta
		if is_instance_valid(item.sprite):
			item.sprite.position = item.pos
			item.sprite.rotation = item.rot

		if not item.entered_playfield and item.pos.y <= _play_size.y + item.radius * 0.15:
			item.entered_playfield = true

		if item.entered_playfield and item.pos.y > _play_size.y + item.radius + 32.0:
			var missed_bomb := item.is_bomb
			var missed_lvl := item.level
			var missed_x := clampf(item.pos.x, 48.0, _play_size.x - 48.0)
			if is_instance_valid(item.sprite):
				item.sprite.queue_free()
			_items.remove_at(i)
			if not missed_bomb:
				AudioManager.play_heart_loss()
				fruit_missed.emit(missed_lvl, missed_x)
				_lose_heart("missed", Vector2(missed_x, _play_size.y - 36.0))


func _tick_halves(delta: float) -> void:
	for i in range(_halves.size() - 1, -1, -1):
		var half := _halves[i]
		half.vel.y += GRAVITY * delta
		half.pos += half.vel * delta
		half.rot += half.ang_vel * delta
		if half.flash_time > 0.0:
			half.flash_time = maxf(half.flash_time - delta, 0.0)
			if half.mat != null:
				half.mat.set_shader_parameter("hit_flash", half.flash_time / 0.12)
		if is_instance_valid(half.sprite):
			half.sprite.position = half.pos
			half.sprite.rotation = half.rot
		if half.pos.y > _play_size.y + 260.0:
			if is_instance_valid(half.sprite):
				half.sprite.queue_free()
			_halves.remove_at(i)


func _unhandled_input(event: InputEvent) -> void:
	if is_game_over:
		return

	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			if _pointer_id == -1:
				_pointer_id = st.index
				_start_stroke(st.position)
		elif st.index == _pointer_id:
			_end_stroke()
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if _is_slashing and sd.index == _pointer_id:
			_continue_stroke(sd.position)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and _pointer_id == -1:
				_pointer_id = -2
				_start_stroke(mb.position)
			elif not mb.pressed and _pointer_id == -2:
				_end_stroke()
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _is_slashing and _pointer_id == -2:
			_continue_stroke(mm.position)


func _start_stroke(global_pos: Vector2) -> void:
	var local_pos := to_local(global_pos)
	_is_slashing = true
	_last_slash_pos = local_pos
	_blade.add_point(local_pos)


func _continue_stroke(global_pos: Vector2) -> void:
	var local_pos := to_local(global_pos)
	var dist := local_pos.distance_to(_last_slash_pos)
	if dist < 2.0:
		return
	_blade.add_point(local_pos)
	if dist >= MIN_WHOOSH_DIST:
		AudioManager.play_whoosh()
	apply_slash_segment(_last_slash_pos, local_pos)
	_last_slash_pos = local_pos


func _end_stroke() -> void:
	_is_slashing = false
	_pointer_id = -1
	_blade.end_stroke()


## Tests segment [p0, p1] against all active fruits and bombs, slicing every hit item.
## Pieces of earlier fruits are sliced too, but never touch the score, combo or run stats.
func apply_slash_segment(p0: Vector2, p1: Vector2) -> Dictionary:
	var fruits_hit := 0
	var bombs_hit := 0
	if is_game_over or (p1 - p0).length_squared() < 0.25:
		return {"fruits_hit": 0, "bombs_hit": 0, "pieces_hit": 0}

	var swipe_dir := (p1 - p0).normalized()
	var pieces_hit := _slash_pieces(p0, p1, swipe_dir)
	for i in range(_items.size() - 1, -1, -1):
		if is_game_over:
			break
		var item := _items[i]
		if item.sliced:
			continue
		var closest := Geometry2D.get_closest_point_to_segment(item.pos, p0, p1)
		if closest.distance_to(item.pos) <= item.radius:
			item.sliced = true
			if item.is_bomb:
				bombs_hit += 1
				_handle_bomb_slash(item)
			else:
				fruits_hit += 1
				_handle_fruit_slash(item, closest, swipe_dir)
			_items.remove_at(i)
	if pieces_hit > 0 and fruits_hit == 0 and bombs_hit == 0:
		AudioManager.play_slice()
	return {"fruits_hit": fruits_hit, "bombs_hit": bombs_hit, "pieces_hit": pieces_hit}


func _handle_fruit_slash(item: ThrownItem, hit_point: Vector2, swipe_dir: Vector2) -> void:
	var tex := FruitRegistry.textures.get_texture(item.level)
	var palette := FruitRegistry.textures.get_palette(item.level)
	var primary := FruitRegistry.textures.get_primary_color(item.level)
	var flesh := get_flesh_color(item.level)

	var local_normal := swipe_dir.orthogonal().rotated(-item.rot) * -1.0
	var local_hit := (hit_point - item.pos).rotated(-item.rot) / FRUIT_PIXEL_SCALE
	var texel_radius := item.radius / FRUIT_PIXEL_SCALE
	var max_offset := texel_radius * 0.44
	var cut_offset := clampf(local_hit.dot(local_normal), -max_offset, max_offset)

	var circle := PackedVector2Array()
	for i in range(20):
		circle.append(Vector2.from_angle(TAU * float(i) / 20.0) * texel_radius)
	for side: float in [1.0, -1.0]:
		var cut := Vector3(local_normal.x, local_normal.y, cut_offset) * side
		var vel := item.vel * 0.72 + local_normal.rotated(item.rot) * (side * _rng.randf_range(175.0, 235.0)) + Vector2(0.0, -110.0)
		var spin := item.ang_vel + side * _rng.randf_range(3.2, 5.6)
		_spawn_piece(item.level, item.pos, item.rot, clip_outline(circle, cut), PackedVector3Array([cut]), vel, spin)

	if is_instance_valid(item.sprite):
		item.sprite.queue_free()

	_splatter.spawn_splat(item.pos, swipe_dir, item.radius, palette)
	_effects.spawn_merge_burst(item.pos, item.radius * 0.85, primary, false, item.level, palette)
	_blade.add_cut_flash(item.pos, swipe_dir.angle(), item.radius * 2.5, flesh)

	fruits_slashed += 1
	_combo_count += 1
	_combo_timer = COMBO_WINDOW
	_combo_last_pos = item.pos
	_combo_last_palette = palette
	best_combo = maxi(best_combo, _combo_count)

	AudioManager.play_slice(_combo_count)

	var pts := 10 + (item.level - 10) * 5
	_add_score(pts)
	fruit_slashed.emit(item.level, item.pos, swipe_dir, pts, _combo_count)


## Cuts every piece the blade crosses in two. Returns how many were cut.
func _slash_pieces(p0: Vector2, p1: Vector2, swipe_dir: Vector2) -> int:
	var hit := 0
	for i in range(_halves.size() - 1, -1, -1):
		if _halves.size() >= MAX_PIECES:
			break
		var piece := _halves[i]
		if _clock - piece.born < RECUT_DELAY or piece.area < MIN_RECUT_AREA or piece.cuts.size() >= MAX_CUTS:
			continue
		var a := _to_piece_texels(piece, p0)
		var b := _to_piece_texels(piece, p1)
		var near_middle := Geometry2D.get_closest_point_to_segment(piece.pos, p0, p1).distance_to(piece.pos) <= RECUT_TOUCH_RADIUS
		if not near_middle and Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([a, b]), piece.outline).is_empty():
			continue
		_recut_piece(piece, a, swipe_dir)
		_halves.remove_at(i)
		hit += 1
	return hit


func _recut_piece(piece: SlicedHalf, blade_texel: Vector2, swipe_dir: Vector2) -> void:
	var normal := swipe_dir.orthogonal().rotated(-piece.rot) * -1.0
	var cut := Vector3(normal.x, normal.y, blade_texel.dot(normal))
	# A graze would leave a sliver, so cut through the middle instead.
	var share := outline_area(clip_outline(piece.outline, cut)) / outline_area(piece.outline)
	if share < 0.25 or share > 0.75:
		cut.z = piece.centroid.dot(normal)

	var origin := piece.pos - (piece.centroid * FRUIT_PIXEL_SCALE).rotated(piece.rot)
	for side: float in [1.0, -1.0]:
		var cuts := piece.cuts.duplicate()
		cuts.append(cut * side)
		# A little hop keeps the pieces in the air for another go.
		var vel := Vector2(piece.vel.x * 0.7, piece.vel.y * 0.4 - 190.0)
		vel += normal.rotated(piece.rot) * (side * _rng.randf_range(130.0, 190.0))
		var spin := piece.ang_vel * 0.6 + side * _rng.randf_range(2.4, 4.8)
		_spawn_piece(piece.level, origin, piece.rot, clip_outline(piece.outline, cut * side), cuts, vel, spin)

	var size := sqrt(piece.area)
	_effects.spawn_property_splash(piece.pos, size * 0.5, FruitRegistry.textures.get_primary_color(piece.level))
	_blade.add_cut_flash(piece.pos, swipe_dir.angle(), size * 1.6, get_flesh_color(piece.level))
	if is_instance_valid(piece.sprite):
		piece.sprite.queue_free()


## Adds one flying piece of a fruit whose centre is at `origin`. It spins around its own middle.
func _spawn_piece(level: int, origin: Vector2, rot: float, outline: PackedVector2Array, cuts: PackedVector3Array, vel: Vector2, spin: float) -> void:
	var tex := FruitRegistry.textures.get_texture(level)
	var piece := SlicedHalf.new()
	piece.level = level
	piece.outline = outline
	piece.cuts = cuts
	piece.centroid = outline_centroid(outline)
	piece.area = outline_area(outline) * FRUIT_PIXEL_SCALE * FRUIT_PIXEL_SCALE
	piece.pos = origin + (piece.centroid * FRUIT_PIXEL_SCALE).rotated(rot)
	piece.vel = vel
	piece.rot = rot
	piece.ang_vel = spin
	piece.born = _clock

	var spr := Sprite2D.new()
	spr.centered = true
	spr.offset = -piece.centroid
	spr.texture = tex
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.scale = Vector2(FRUIT_PIXEL_SCALE, FRUIT_PIXEL_SCALE)
	spr.position = piece.pos
	spr.rotation = rot
	piece.sprite = spr

	if _slice_shader != null:
		var mat := ShaderMaterial.new()
		mat.shader = _slice_shader
		mat.set_shader_parameter("region_uv", compute_region_uv(tex))
		mat.set_shader_parameter("cuts", cuts)
		mat.set_shader_parameter("cut_count", cuts.size())
		mat.set_shader_parameter("flesh_color", get_flesh_color(level))
		mat.set_shader_parameter("edge_texels", 2.0)
		mat.set_shader_parameter("hit_flash", 1.0)
		spr.material = mat
		piece.mat = mat
	_halves_layer.add_child(spr)
	_halves.append(piece)


func _to_piece_texels(piece: SlicedHalf, point: Vector2) -> Vector2:
	return (point - piece.pos).rotated(-piece.rot) / FRUIT_PIXEL_SCALE + piece.centroid


## Keeps the part of a convex outline where dot(point, (cut.x, cut.y)) >= cut.z.
static func clip_outline(outline: PackedVector2Array, cut: Vector3) -> PackedVector2Array:
	var out := PackedVector2Array()
	var normal := Vector2(cut.x, cut.y)
	for i in range(outline.size()):
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var da := a.dot(normal) - cut.z
		var db := b.dot(normal) - cut.z
		if da >= 0.0:
			out.append(a)
		if (da >= 0.0) != (db >= 0.0):
			out.append(a.lerp(b, da / (da - db)))
	return out


static func outline_area(outline: PackedVector2Array) -> float:
	var twice := 0.0
	for i in range(outline.size()):
		twice += outline[i].cross(outline[(i + 1) % outline.size()])
	return absf(twice) * 0.5


static func outline_centroid(outline: PackedVector2Array) -> Vector2:
	var twice := 0.0
	var sum := Vector2.ZERO
	for i in range(outline.size()):
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var c := a.cross(b)
		twice += c
		sum += (a + b) * c
	return sum / (3.0 * twice) if absf(twice) > 0.001 else Vector2.ZERO


func _flush_combo() -> void:
	var count := _combo_count
	_combo_count = 0
	_combo_timer = 0.0
	if count >= 3:
		var bonus := count * 10
		_add_score(bonus)
		combo_achieved.emit(count, bonus, _combo_last_pos, _combo_last_palette)


func _handle_bomb_slash(item: ThrownItem) -> void:
	if is_instance_valid(item.sprite):
		item.sprite.queue_free()
	_combo_count = 0
	_combo_timer = 0.0
	_effects.spawn_explosion_burst(item.pos, 155.0, false)
	_blade.add_cut_flash(item.pos, _rng.randf_range(-0.6, 0.6), 190.0, Color("#FF7043"))
	AudioManager.play_bomb_explode()
	bomb_slashed.emit(item.pos)
	_lose_heart("bomb", item.pos)


func _add_score(delta_pts: int) -> void:
	if delta_pts <= 0:
		return
	score += delta_pts
	if score > best_score:
		best_score = score
	score_changed.emit(score, best_score, delta_pts)


func _lose_heart(reason: String, world_pos: Vector2) -> void:
	if is_game_over:
		return
	hearts = maxi(hearts - 1, 0)
	hearts_changed.emit(hearts, MAX_HEARTS, reason, world_pos)
	if hearts <= 0:
		_trigger_game_over()


## Ends the run without a loss: the player goes home after a won forest challenge (see ForestGoalModal).
func finish_run() -> void:
	_trigger_game_over()


func _trigger_game_over() -> void:
	if is_game_over:
		return
	if _combo_count >= 3:
		_flush_combo()
	else:
		_combo_count = 0
	is_game_over = true
	cancel_slash()
	var is_new_best := SaveManager.try_update_high_score(score, GameMode.Mode.SLASH)
	best_score = SaveManager.get_high_score(GameMode.Mode.SLASH)
	AudioManager.play_game_over()
	game_over.emit(score, is_new_best, fruits_slashed, best_combo)


func get_active_item_count() -> int:
	return _items.size()


func get_active_half_count() -> int:
	return _halves.size()


func get_splatter_count() -> int:
	return _splatter.get_active_count()


static func compute_region_uv(tex: Texture2D) -> Vector4:
	if tex is AtlasTexture:
		var at := tex as AtlasTexture
		if at.atlas != null:
			var atlas_size := Vector2(at.atlas.get_size())
			if atlas_size.x > 0.0 and atlas_size.y > 0.0:
				return Vector4(
					at.region.position.x / atlas_size.x,
					at.region.position.y / atlas_size.y,
					at.region.size.x / atlas_size.x,
					at.region.size.y / atlas_size.y
				)
	return Vector4(0.0, 0.0, 1.0, 1.0)


static func get_flesh_color(level: int) -> Color:
	if FruitRegistry.active_skin_id == SkinCatalog.DEFAULT_SKIN_ID and CLASSIC_FLESH_COLORS.has(level):
		return CLASSIC_FLESH_COLORS[level]
	return FruitRegistry.textures.get_primary_color(level).lightened(0.42)


class _BombFxLayer extends Node2D:
	var _arena: SlashArena

	func bind_arena(arena: SlashArena) -> void:
		_arena = arena

	func _draw() -> void:
		if _arena == null or _arena.is_game_over:
			return
		var t := _arena._clock
		for item: ThrownItem in _arena._items:
			if not item.is_bomb or item.sliced:
				continue
			var pulse := 0.5 + 0.5 * sin(t * 10.0 + item.pos.x * 0.05)
			var ring_col := Color(1.0, 0.32, 0.25, 0.22 + 0.24 * pulse)
			draw_arc(item.pos, item.radius + 8.0 + pulse * 6.0, 0.0, TAU, 24, ring_col, 4.0)

			# Sizzling pixel fuse spark near the top-right of the bomb sprite.
			var fuse_offset := Vector2(22.0, -34.0).rotated(item.rot)
			var spark_pos := item.pos + fuse_offset
			var sx := floorf(spark_pos.x / 4.0) * 4.0
			var sy := floorf(spark_pos.y / 4.0) * 4.0
			var spark_col := Color("#FFF176") if int(t * 18.0) % 2 == 0 else Color("#FF7043")
			draw_rect(Rect2(sx - 4.0, sy - 4.0, 8.0, 8.0), spark_col)
			draw_rect(Rect2(sx - 8.0, sy, 4.0, 4.0), Color.WHITE)
			draw_rect(Rect2(sx + 4.0, sy, 4.0, 4.0), Color.WHITE)
