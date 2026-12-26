class_name Leaderboards
extends RefCounted

## The Google Play Games leaderboard of every mini-game.
##
## To open a board: create it in Play Console (Play Games Services > Setup and management >
## Leaderboards) and paste its ID here. A mini-game whose ID is still "" is listed as "Coming soon"
## and its scores are not sent anywhere; the player's best score is sent once the board is there.
## A new mini-game needs a line here (a test fails otherwise). The leaderboards screen itself follows
## QuickPlayModal.GAMES.
const IDS := {
	GameMode.Mode.NORMAL: "CgkIsO-U8bYREAIQAQ",
	GameMode.Mode.FRENZY: "CgkIsO-U8bYREAIQAg",
	GameMode.Mode.SLASH: "",
	GameMode.Mode.SKEWER: "",
	GameMode.Mode.JUMBLE: "",
	GameMode.Mode.BASKET: "",
	GameMode.Mode.CAKE: "",
	GameMode.Mode.CAFE: "",
	GameMode.Mode.BOAT: "",
	GameMode.Mode.DANCE: "",
	GameMode.Mode.DJ: "",
	GameMode.Mode.BAND: "",
	GameMode.Mode.GUARD: "",
	GameMode.Mode.WHACK: "",
	GameMode.Mode.SIP: "",
}
