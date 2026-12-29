extends Node

## Keeps the player's progress in their Google account (Play Games Saved Games), so they can carry on on
## another phone. Nothing happens here without a Play Games sign-in: the game is then saved on the phone only.
##
## Which of two saves is ahead is never guessed from dates. Every phone counts the saves it sends, and each
## save lists the counts it was built on ("versions": phone id -> count). A save that includes everything the
## other one has is ahead of it and can take its place. When each has something the other lacks, the player
## chooses (see CloudChoiceModal), and until then nothing is sent or replaced.
##
## While the player visits the showcase island (see SaveManager.start_visit) nothing is sent, fetched or asked.
##
## Another save only comes in between scenes, never under a running island or mini-game.

signal status_changed
## Two or more saves differ: `choices` holds them (see _choice). Only sent while the island is showing.
signal choice_needed(choices: Array[Dictionary])
## A save from the Google account took the place of the one here.
signal restored

enum Status { OFF, SIGNED_OUT, SYNCING, SAVED, CHOICE, UPDATE_NEEDED, FAILED }

const FORMAT := 1
const SEND_EVERY := 120.0  # Seconds between looks at whether there is something new to send.
const RECHECK_AFTER := 60.0  # Coming back to the game after this long looks for a newer save.
const REPLY_TIMEOUT := 40.0
## The island earns cash by itself. Changes made this soon after a check began don't count as the player's
## own, or a phone would ask which save to keep each time another one had been played on.
const CHECK_GRACE := 10.0

const KEY_PHONE := "phone"
const KEY_VERSIONS := "versions"
const KEY_SENT_HASH := "sent_hash"  # progress_hash() of the save that KEY_VERSIONS describes.

var status := Status.OFF
var _plugin: Object = null
var _waiting := ""  # "load" or "save" while the plugin is working on it.
var _waited := 0.0
var _seen: Array[String] = []  # The save(s) last found in the account; "" for an empty one.
var _seen_conflict := false  # Play Games holds two versions and waits for one to win.
var _have_seen := false
var _looked := false  # At the account, since the game started.
var _sending := ""
var _check_hash := ""
var _check_at := -1000.0
var _since_send := 0.0
var _played := 0.0
var _incoming := {}  # The choice that comes in once no island or mini-game is running.
var _choices: Array[Dictionary] = []
var _put_off := false  # The player closed the question; asked again next time.
var _launch_played_at := 0
var _just_restored := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if FileAccess.file_exists(SaveManager.SAVE_PATH):
		_launch_played_at = int(FileAccess.get_modified_time(SaveManager.SAVE_PATH))
	PlayGamesManager.plugin_changed.connect(_on_plugin_changed)
	PlayGamesManager.sign_in_changed.connect(_on_sign_in_changed)
	_on_plugin_changed()


func _notification(what: int) -> void:
	if _plugin == null:
		return
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_count_played()
		send_if_changed()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		if PlayGamesManager.is_signed_in() and _now() - _check_at > RECHECK_AFTER:
			check()


func _process(delta: float) -> void:
	if SaveManager.is_visiting() and _waiting.is_empty():
		return
	if not _incoming.is_empty() and _can_replace():
		_bring_in()
	if _plugin == null:
		return
	_played += minf(delta, 1.0)
	if not _waiting.is_empty():
		_waited += delta
		if _waited > REPLY_TIMEOUT:
			_on_failed("timeout")
		return
	_since_send += delta
	if _since_send >= SEND_EVERY:
		_since_send = 0.0
		_count_played()
		if _have_seen:
			send_if_changed()
		else:
			check()


func is_supported() -> bool:
	return _plugin != null and PlayGamesManager.is_plugin_configured() and not SaveManager.is_visiting()


## Looks at the save in the Google account, and sends, fetches or asks as needed.
func check() -> void:
	if not is_supported() or not PlayGamesManager.is_signed_in() or not _waiting.is_empty():
		return
	_put_off = false
	# The first look goes by what the save was like at launch, if that wasn't long ago.
	if _looked or _now() - _check_at > CHECK_GRACE:
		_begin_check()
	_looked = true
	_wait_for("load")
	_plugin.cloudLoad()


## Settings: sign in, ask the question again, or sync now.
func on_button_pressed() -> void:
	if not is_supported():
		return
	if not PlayGamesManager.is_signed_in():
		PlayGamesManager.sign_in()
	elif status == Status.CHOICE and not _choices.is_empty():
		_put_off = false
		_ask()
	else:
		check()


## Sends the progress if it changed since the last time, unless something has to be sorted out first.
func send_if_changed() -> void:
	if not is_supported() or not PlayGamesManager.is_signed_in() or not _waiting.is_empty() or not _have_seen or not _incoming.is_empty():
		return
	if status == Status.CHOICE or status == Status.UPDATE_NEEDED:
		return
	_begin_check()
	_act_on_seen()


## The island is showing: the moment to ask, or to say that a save came in.
func on_home_ready() -> void:
	if SaveManager.is_visiting():
		return
	if _just_restored:
		_just_restored = false
		restored.emit()
	if not _incoming.is_empty():
		_fetch(_incoming)
	elif _have_seen and status == Status.CHOICE and not _put_off:
		# The save here may have changed since (a mini-game was finished), so look again.
		_act_on_seen()


# --- Deciding ----------------------------------------------------------------------------------

## What to do about the save(s) found in the account:
## {"do": "nothing" | "send" | "fetch" | "ask" | "update" | "unreadable", "choices": [...]}
func decide(found: Array[String], conflict: bool) -> Dictionary:
	var here := _choice_here()
	var others: Array[Dictionary] = []
	var filled := 0
	for text in found:
		if text.is_empty():
			continue
		filled += 1
		var other := _read(text)
		if other.is_empty():
			return {"do": "unreadable"}
		if other.has("newer_game"):
			return {"do": "update"}
		if not _includes(here["versions"], other["versions"]):
			others.append(other)
	# Of two saves in the account, one may be built on the other.
	if others.size() == 2:
		if _includes(others[0]["versions"], others[1]["versions"]):
			others.remove_at(1)
		elif _includes(others[1]["versions"], others[0]["versions"]):
			others.remove_at(0)

	if others.is_empty():
		if filled == 0 and not here["progress"] and not conflict:
			return {"do": "nothing"}  # A new game: nothing worth keeping yet.
		var up_to_date := filled == 1 and not conflict and not _changed_since_sent() and _includes(_read(found[0] if not found[0].is_empty() else found[-1])["versions"], here["versions"])
		return {"do": "nothing" if up_to_date else "send"}
	if others.size() == 1:
		var other := others[0]
		if not here["progress"]:
			return {"do": "fetch", "choices": others}
		if other["progress"] and _includes(other["versions"], here["versions"]) and _unchanged_when_checked():
			return {"do": "fetch", "choices": others}
	var choices: Array[Dictionary] = [here]
	choices.append_array(others)
	return {"do": "ask", "choices": choices}


## Whether `a` was built on everything that is in `b`.
static func _includes(a: Dictionary, b: Dictionary) -> bool:
	for phone in b:
		if int(a.get(phone, 0)) < int(b[phone]):
			return false
	return true


func _changed_since_sent() -> bool:
	return SaveManager.progress_hash() != String(SaveManager.get_cloud_value(KEY_SENT_HASH, ""))


func _unchanged_when_checked() -> bool:
	var sent := String(SaveManager.get_cloud_value(KEY_SENT_HASH, ""))
	return SaveManager.progress_hash() == sent or (_check_hash == sent and _now() - _check_at <= CHECK_GRACE)


func _choice_here() -> Dictionary:
	var config := SaveManager.current_save()
	var now := int(Time.get_unix_time_from_system())
	return {
		"here": true,
		"config": config,
		"versions": _versions(),
		"progress": SaveManager.has_progress(config),
		"summary": SaveManager.summary_of(config),
		"phone_name": "",
		"played_at": _launch_played_at if _launch_played_at > 0 and _now() < 60.0 else now,
	}


## A save from the account in the same form, {} if it can't be read, or {"newer_game": true}.
func _read(text: String) -> Dictionary:
	var json := JSON.new()
	if json.parse(text) != OK or not (json.data is Dictionary):
		return {}
	var data: Dictionary = json.data
	if not (data.get("versions") is Dictionary) or not (data.get("save") is String) or not data.has("format"):
		return {}
	# This version of the game may not know everything on that island.
	if int(data["format"]) > FORMAT or _is_newer_game(String(data.get("game", ""))):
		return {"newer_game": true}
	var config := SaveManager.parse_save(data["save"])
	if config == null:
		return {}
	return {
		"here": false,
		"config": config,
		"versions": data["versions"],
		"progress": SaveManager.has_progress(config),
		"summary": SaveManager.summary_of(config),
		"phone_name": String(data.get("phone_name", "")),
		"played_at": int(data.get("saved_at", 0)),
	}


static func _is_newer_game(version: String) -> bool:
	var theirs := AppVersion.parse_semver(version)
	var ours := AppVersion.parse_semver(AppVersion.get_version_string())
	for part in ["major", "minor", "patch"]:
		if int(theirs[part]) != int(ours[part]):
			return int(theirs[part]) > int(ours[part])
	return false


func _versions() -> Dictionary:
	var v: Variant = SaveManager.get_cloud_value(KEY_VERSIONS, {})
	return (v as Dictionary).duplicate() if v is Dictionary else {}


# --- Acting ------------------------------------------------------------------------------------

func _act_on_seen() -> void:
	var plan := decide(_seen, _seen_conflict)
	_choices = []
	match String(plan["do"]):
		"nothing":
			_set_status(Status.SAVED)
		"send":
			_send()
		"fetch":
			_fetch(plan["choices"][0])
		"ask":
			_choices = plan["choices"]
			_set_status(Status.CHOICE)
			_ask()
		"update":
			_set_status(Status.UPDATE_NEEDED)
		_:
			# Something is there that can't be read. It may be somebody's island, so it's left alone.
			_have_seen = false
			_set_status(Status.FAILED)


func _ask() -> void:
	if not _put_off and _is_home():
		choice_needed.emit(_choices)


## The player closed the question without choosing.
func put_off_choice() -> void:
	_put_off = true


## The player picked one of the saves they were shown.
func choose(choice: Dictionary) -> void:
	if status != Status.CHOICE:
		return
	# Whichever stays, it now stands for everything the others were built on.
	var versions := _versions()
	for c in _choices:
		for phone in c["versions"]:
			versions[phone] = maxi(int(versions.get(phone, 0)), int(c["versions"][phone]))
	_choices = []
	if choice["here"]:
		SaveManager.set_cloud_values({KEY_VERSIONS: versions, KEY_SENT_HASH: ""})
		_send()
	else:
		var picked := choice.duplicate()
		picked["all_versions"] = versions
		_fetch(picked)


func _send() -> void:
	var phone := String(SaveManager.get_cloud_value(KEY_PHONE, ""))
	if phone.is_empty():
		phone = Crypto.new().generate_random_bytes(8).hex_encode()
	var versions := _versions()
	if _changed_since_sent():
		versions[phone] = int(versions.get(phone, 0)) + 1
	# Noted down before it goes out: if the game is closed before the answer comes, this phone still
	# recognises its own save next time.
	if not SaveManager.set_cloud_values({KEY_PHONE: phone, KEY_VERSIONS: versions, KEY_SENT_HASH: SaveManager.progress_hash()}):
		_set_status(Status.FAILED)
		return
	_sending = JSON.stringify({
		"format": FORMAT,
		"game": AppVersion.get_version_string(),
		"versions": versions,
		"phone_name": OS.get_model_name(),
		"saved_at": int(Time.get_unix_time_from_system()),
		"save": SaveManager.export_save(),
	})
	var expected := PackedStringArray()
	for text in _seen:
		expected.append("" if text.is_empty() else text.sha256_text())
	var s := SaveManager.summary_of(SaveManager.current_save())
	_wait_for("save")
	# The plugin only writes if the account still holds what we saw. If not, it loads again.
	_plugin.cloudSave(_sending, ",".join(expected), Loc.t("cloud.description", [UITheme.format_number(int(s["cash"])), int(s["lands"])]), SaveManager.get_played_seconds() * 1000)


func _fetch(choice: Dictionary) -> void:
	_incoming = choice
	# The way to the loading screen takes a moment, in which the island still earns.
	if _changed_since_sent():
		_check_at = _now()
	else:
		_begin_check()
	_set_status(Status.SYNCING)
	if _can_replace():
		_bring_in()
	elif _is_home():
		# Leaves the island first, so it can't write itself over the save that comes in.
		SceneManager.selected_mode = GameMode.Mode.MERGE
		SceneManager.goto_scene_with_loading(SceneManager.HOME_SCENE, Loc.t("load.opening"))
	# In a mini-game it waits until the player is on the way home.


func _bring_in() -> void:
	var choice := _incoming
	_incoming = {}
	# A mini-game may have been finished while this was waiting. Then it's a question after all.
	if not choice.has("all_versions") and decide(_seen, _seen_conflict)["do"] != "fetch":
		_act_on_seen()
		return
	if not SaveManager.import_save(choice["config"]):
		_have_seen = false
		_set_status(Status.FAILED)
		return
	var versions: Dictionary = choice.get("all_versions", choice["versions"])
	# With versions of its own to add, it has to go back out: an empty hash counts as changed.
	var settled: bool = not _seen_conflict and _includes(choice["versions"], versions)
	SaveManager.set_cloud_values({KEY_VERSIONS: versions, KEY_SENT_HASH: SaveManager.progress_hash() if settled else ""})
	FruitRegistry.set_skin(SaveManager.get_skin_id(), false)
	MergeTutorial.resume_step = -1
	SceneManager.forest_challenge = {}
	SceneManager.forest_result = {}
	_just_restored = true
	_begin_check()
	_act_on_seen()


## Only while nothing is running that holds a part of the save: the boot screen, or loading the island.
func _can_replace() -> bool:
	var path := _scene_path()
	if SaveManager.is_visiting():
		return false
	return path == SceneManager.BOOT_SCENE or (path == SceneManager.LOADING_SCENE and SceneManager.next_scene_path == SceneManager.HOME_SCENE)


func _is_home() -> bool:
	return _scene_path() == SceneManager.HOME_SCENE


func _scene_path() -> String:
	if not _test_scene.is_empty():
		return _test_scene
	var scene := get_tree().current_scene
	return scene.scene_file_path if scene != null else ""


# --- The plugin --------------------------------------------------------------------------------

func _on_plugin_changed() -> void:
	if is_instance_valid(_plugin):
		_plugin.disconnect("cloud_loaded", _on_loaded)
		_plugin.disconnect("cloud_saved", _on_saved)
		_plugin.disconnect("cloud_failed", _on_failed)
	_plugin = null
	_forget_account()
	var plugin := PlayGamesManager.get_plugin()
	if plugin != null and plugin.has_signal("cloud_loaded"):
		_plugin = plugin
		_plugin.connect("cloud_loaded", _on_loaded)
		_plugin.connect("cloud_saved", _on_saved)
		_plugin.connect("cloud_failed", _on_failed)
		_looked = false
		_begin_check()  # What the save was like at launch, before the island opens.
	_set_status(Status.SIGNED_OUT if _plugin != null else Status.OFF)


func _on_sign_in_changed(signed_in: bool, _message: String) -> void:
	if _plugin == null:
		return
	if signed_in:
		check()
	else:
		_forget_account()
		_set_status(Status.SIGNED_OUT)


## Another account may be next.
func _forget_account() -> void:
	_waiting = ""
	_seen = []
	_seen_conflict = false
	_have_seen = false
	_incoming = {}
	_choices = []
	_put_off = false


func _on_loaded(first: String, second: String, conflict: bool) -> void:
	_waiting = ""
	if not PlayGamesManager.is_signed_in():
		return
	if SaveManager.is_visiting():
		_have_seen = false  # Looks again once the player is back on their own island.
		_set_status(Status.SAVED)
		return
	_seen = [first]
	if conflict:
		_seen.append(second)
	_seen_conflict = conflict
	_have_seen = true
	_act_on_seen()


func _on_saved() -> void:
	_waiting = ""
	_seen = [_sending]
	_seen_conflict = false
	_have_seen = true
	_set_status(Status.SAVED)


func _on_failed(reason: String) -> void:
	push_warning("Cloud save: " + reason)
	_waiting = ""
	# It may have got through all the same, so look before sending again.
	_have_seen = false
	_set_status(Status.FAILED)


func _wait_for(what: String) -> void:
	_waiting = what
	_waited = 0.0
	_since_send = 0.0
	_set_status(Status.SYNCING)


func _begin_check() -> void:
	_check_hash = SaveManager.progress_hash()
	_check_at = _now()


func _count_played() -> void:
	SaveManager.add_played_seconds(int(_played))
	_played -= int(_played)


func _set_status(s: Status) -> void:
	if status != s:
		status = s
		status_changed.emit()


func _now() -> float:
	return Time.get_ticks_msec() / 1000.0


# --- Test Helpers -----------------------------------------------------------------------------

var _test_scene := ""


## Tests: act as if this scene were showing ("" for the real one).
func set_test_scene(path: String) -> void:
	_test_scene = path
