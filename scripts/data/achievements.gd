class_name Achievements
extends RefCounted

## The Google Play Games achievements, which the collection book (see BookModal) shows too. To add one: create it
## in Play Console (Play Games Services > Setup and management > Achievements), paste its ID here, and give it an
## entry in ALL, its count in count_of() and its two texts in every language. Where its count changes, call
## PlayGamesManager.sync_achievements().

## "Lumberjack": the player's first forests are gone, however they went (paid, won, burnt or purged).
const LUMBERJACK := "CgkIsO-U8bYREAIQEQ"
const LUMBERJACK_FORESTS := 3

## In the order of the book. "name" and "text" are translation keys; the text gets "needed" filled in.
const ALL: Array[Dictionary] = [
	{"id": LUMBERJACK, "needed": LUMBERJACK_FORESTS, "name": "ach.lumberjack", "text": "ach.lumberjack_text", "picture": preload("res://assets/book/lumberjack.png")},
]


## How far the player is, without a limit.
static func count_of(id: String) -> int:
	match id:
		LUMBERJACK:
			return SaveManager.get_forests_gone()
	return 0


static func is_done(achievement: Dictionary) -> bool:
	return count_of(achievement["id"]) >= int(achievement["needed"])


static func done_count() -> int:
	return ALL.filter(is_done).size()
