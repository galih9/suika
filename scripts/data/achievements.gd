class_name Achievements
extends RefCounted

## "Lumberjack": the player's first forests are gone, however they went (paid, won, burnt or purged).
const LUMBERJACK := "CgkIsO-U8bYREAIQEQ"
const LUMBERJACK_FORESTS := 3

## Local keys stay stable when Play Console IDs are assigned.
const LANDLORD := "landlord"
const ARCHITECT := "architect"
const RICH := "rich"
const WEATHER_REPORT := "weather_report"
const CHAMPION_CANDIDATES := "champion_candidates"
const RUNNER := "runner"
const PROFESSIONAL := "professional"
const PERFECTIONIST := "perfectionist"
const PASSIVE_INCOME := "passive_income"
const BIG_LEAGUES := "big_leagues"
const FRUIT_DROP_TARGET := 10000
const PUBLICATION_TARGET := 5

## Paste the IDs from Google Play Games Services here. Empty IDs are local only.
const PLAY_IDS := {
	LUMBERJACK: LUMBERJACK,
	LANDLORD: "CgkIsO-U8bYREAIQJw",
	ARCHITECT: "CgkIsO-U8bYREAIQHw",
	RICH: "CgkIsO-U8bYREAIQJg",
	WEATHER_REPORT: "CgkIsO-U8bYREAIQIw",
	CHAMPION_CANDIDATES: "CgkIsO-U8bYREAIQKA",
	RUNNER: "CgkIsO-U8bYREAIQIA",
	PROFESSIONAL: "CgkIsO-U8bYREAIQIQ",
	PERFECTIONIST: "CgkIsO-U8bYREAIQJQ",
	PASSIVE_INCOME: "CgkIsO-U8bYREAIQJA",
	BIG_LEAGUES: "CgkIsO-U8bYREAIQIg",
}

## In the order of the book. "name" and "text" are translation keys; the text gets "needed" filled in.
const ALL: Array[Dictionary] = [
	{"id": LUMBERJACK, "needed": LUMBERJACK_FORESTS, "name": "ach.lumberjack", "text": "ach.lumberjack_text", "picture": preload("res://assets/book/lumberjack.png")},
	{"id": LANDLORD, "needed": 10, "name": "ach.landlord", "text": "ach.landlord_text", "picture": preload("res://assets/book/landlord.png")},
	{"id": ARCHITECT, "needed": 25, "name": "ach.architect", "text": "ach.architect_text", "picture": preload("res://assets/book/architect.png")},
	{"id": RICH, "needed": 100000, "name": "ach.rich", "text": "ach.rich_text", "picture": preload("res://assets/book/rich.png")},
	{"id": WEATHER_REPORT, "needed": 5, "name": "ach.weather_report", "text": "ach.weather_report_text", "picture": preload("res://assets/book/weather_report.png")},
	{"id": CHAMPION_CANDIDATES, "needed": PUBLICATION_TARGET, "name": "ach.champion_candidates", "text": "ach.champion_candidates_text", "picture": preload("res://assets/book/champion_candidates.png")},
	{"id": RUNNER, "needed": 10, "name": "ach.runner", "text": "ach.runner_text", "picture": preload("res://assets/book/runner.png")},
	{"id": PROFESSIONAL, "needed": 3, "name": "ach.professional", "text": "ach.professional_text", "picture": preload("res://assets/book/professional.png")},
	{"id": PERFECTIONIST, "needed": 50, "name": "ach.perfectionist", "text": "ach.perfectionist_text", "picture": preload("res://assets/book/perfectionist.png")},
	{"id": PASSIVE_INCOME, "needed": 50000, "name": "ach.passive_income", "text": "ach.passive_income_text", "picture": preload("res://assets/book/passive_income.png")},
	{"id": BIG_LEAGUES, "needed": FRUIT_DROP_TARGET, "name": "ach.big_leagues", "text": "ach.big_leagues_text", "picture": preload("res://assets/book/big_leagues.png")},
]


## How far the player is, without a limit.
static func count_of(id: String) -> int:
	match id:
		LUMBERJACK:
			return SaveManager.get_forests_gone()
		LANDLORD:
			return maxi(0, SaveManager.get_merge_plots().size() - 1)
		RUNNER:
			return Levels.current()
		PROFESSIONAL:
			return SaveManager.get_certificates().size()
		BIG_LEAGUES:
			return maxi(SaveManager.get_high_score(GameMode.Mode.NORMAL), SaveManager.achievement_total(id))
		CHAMPION_CANDIDATES:
			return SaveManager.published_scores().size()
	return SaveManager.achievement_total(id)


static func is_done(achievement: Dictionary) -> bool:
	return count_of(achievement["id"]) >= int(achievement["needed"])


static func done_count() -> int:
	return ALL.filter(is_done).size()
