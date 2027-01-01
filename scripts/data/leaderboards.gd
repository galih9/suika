class_name Leaderboards
extends RefCounted

## The Google Play Games leaderboard of every mini-game.
##
## To open a board: create it in Play Console (Play Games Services > Setup and management >
## Leaderboards) and paste its ID here. A mini-game whose ID is still "" is listed as "Coming soon"
## and its scores are not sent anywhere; the player's best score is sent once the board is there.
## A new mini-game needs a line here and in ICONS (a test fails otherwise). The leaderboards screen
## itself follows QuickPlayModal.GAMES.
const IDS := {
	GameMode.Mode.NORMAL: "CgkIsO-U8bYREAIQAQ",
	GameMode.Mode.FRENZY: "CgkIsO-U8bYREAIQAg",
	GameMode.Mode.SLASH: "CgkIsO-U8bYREAIQDg",
	GameMode.Mode.SKEWER: "CgkIsO-U8bYREAIQDQ",
	GameMode.Mode.JUMBLE: "CgkIsO-U8bYREAIQCw",
	GameMode.Mode.BASKET: "CgkIsO-U8bYREAIQCg",
	GameMode.Mode.CAKE: "CgkIsO-U8bYREAIQBg",
	GameMode.Mode.CAFE: "CgkIsO-U8bYREAIQBQ",
	GameMode.Mode.BOAT: "CgkIsO-U8bYREAIQBA",
	GameMode.Mode.DANCE: "CgkIsO-U8bYREAIQCA",
	GameMode.Mode.DJ: "CgkIsO-U8bYREAIQCQ",
	GameMode.Mode.BAND: "CgkIsO-U8bYREAIQBw",
	GameMode.Mode.GUARD: "CgkIsO-U8bYREAIQDA",
	GameMode.Mode.WHACK: "CgkIsO-U8bYREAIQEA",
	GameMode.Mode.SIP: "CgkIsO-U8bYREAIQDw",
	GameMode.Mode.IGLOO: "CgkIsO-U8bYREAIQEg",
	GameMode.Mode.SKI: "CgkIsO-U8bYREAIQEw",
	GameMode.Mode.ICE_HOLES: "CgkIsO-U8bYREAIQFA",
	GameMode.Mode.HOOK: "CgkIsO-U8bYREAIQFQ",
	GameMode.Mode.COCO: "CgkIsO-U8bYREAIQFg",
	GameMode.Mode.SHOOTER: "CgkIsO-U8bYREAIQFw",
	GameMode.Mode.PYRAMID: "CgkIsO-U8bYREAIQGA",
	GameMode.Mode.CARAVAN: "CgkIsO-U8bYREAIQGQ",
	GameMode.Mode.DIG: "CgkIsO-U8bYREAIQGg",
	GameMode.Mode.GHOST: "CgkIsO-U8bYREAIQGw",
	GameMode.Mode.MAZE: "CgkIsO-U8bYREAIQHA",
	GameMode.Mode.POUR: "CgkIsO-U8bYREAIQHQ",
	GameMode.Mode.POTIONS: "CgkIsO-U8bYREAIQHg",
}

## The icons of the boards, small. The full-size ones for Play Console come from
## tools/leaderboard_icons/make_icons.py; here they are 160x160 with round corners.
const ICONS := {
	GameMode.Mode.NORMAL: preload("res://assets/leaderboards/fruit_drop.png"),
	GameMode.Mode.FRENZY: preload("res://assets/leaderboards/frenzy.png"),
	GameMode.Mode.SLASH: preload("res://assets/leaderboards/slash.png"),
	GameMode.Mode.SKEWER: preload("res://assets/leaderboards/skewer_sizzle.png"),
	GameMode.Mode.JUMBLE: preload("res://assets/leaderboards/juice_jumble.png"),
	GameMode.Mode.BASKET: preload("res://assets/leaderboards/fruit_basket.png"),
	GameMode.Mode.CAKE: preload("res://assets/leaderboards/cake_stack.png"),
	GameMode.Mode.CAFE: preload("res://assets/leaderboards/cafe_rush.png"),
	GameMode.Mode.BOAT: preload("res://assets/leaderboards/banana_boat_dash.png"),
	GameMode.Mode.DANCE: preload("res://assets/leaderboards/dance_floor.png"),
	GameMode.Mode.DJ: preload("res://assets/leaderboards/dj_cats.png"),
	GameMode.Mode.BAND: preload("res://assets/leaderboards/cat_band.png"),
	GameMode.Mode.GUARD: preload("res://assets/leaderboards/protect_the_fruit.png"),
	GameMode.Mode.WHACK: preload("res://assets/leaderboards/whack_a_rat.png"),
	GameMode.Mode.SIP: preload("res://assets/leaderboards/slide_and_sip.png"),
	GameMode.Mode.IGLOO: preload("res://assets/leaderboards/build_the_igloo.png"),
	GameMode.Mode.SKI: preload("res://assets/leaderboards/ski_race.png"),
	GameMode.Mode.ICE_HOLES: preload("res://assets/leaderboards/patch_the_ice.png"),
	GameMode.Mode.HOOK: preload("res://assets/leaderboards/hook_a_fish.png"),
	GameMode.Mode.COCO: preload("res://assets/leaderboards/lucky_coco.png"),
	GameMode.Mode.SHOOTER: preload("res://assets/leaderboards/fruit_shooter.png"),
	GameMode.Mode.PYRAMID: preload("res://assets/leaderboards/pyramid_tiles.png"),
	GameMode.Mode.CARAVAN: preload("res://assets/leaderboards/cat_caravan.png"),
	GameMode.Mode.DIG: preload("res://assets/leaderboards/treasure_dig.png"),
	GameMode.Mode.GHOST: preload("res://assets/leaderboards/ghost_light.png"),
	GameMode.Mode.MAZE: preload("res://assets/leaderboards/haunted_labyrinth.png"),
	GameMode.Mode.POUR: preload("res://assets/leaderboards/purrfect_pour.png"),
	GameMode.Mode.POTIONS: preload("res://assets/leaderboards/potion_sort.png"),
}
