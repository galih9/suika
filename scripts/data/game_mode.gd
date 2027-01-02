class_name GameMode
extends RefCounted

## Defines available game modes and display labels.

enum Mode {
	NORMAL,
	FRENZY,
	SLASH,
	MERGE,
	SKEWER,
	JUMBLE,
	BASKET,
	CAKE,
	CAFE,
	BOAT,
	DANCE,
	DJ,
	BAND,
	GUARD,
	WHACK,
	SIP,
	# These numbers are in saves and missions: never change one.
	IGLOO = 16,
	SKI = 17,
	ICE_HOLES = 18,
	HOOK = 19,
	COCO = 21,
	SHOOTER = 20,
	PYRAMID = 22,
	CARAVAN = 23,
	DIG = 24,
	GHOST = 25,
	MAZE = 26,
	POUR = 27,
	POTIONS = 28,
}

## What the menus of the grand buildings offer. Games with a building of their own are in GameShops instead.
## The mini-games of the Cat Music Festival.
const FESTIVAL: Array[int] = []
## The mini-games of the Cat Harvest Market.
const HARVEST: Array[int] = []
## The mini-games of the Winter Skiing Resort.
const RESORT: Array[int] = []
## The mini-games of the Summer Melon Island.
const SUMMER: Array[int] = []
## The mini-games of the Desert Cat Empire.
const DESERT: Array[int] = []
## The mini-games of the Haunted Cat Manor.
const MANOR: Array[int] = []
## The mini-games of the Ancient Castle.
const CASTLE: Array[int] = [Mode.POTIONS]
## The mini-games of the Grand Summer Tournament. Frenzy is also played at the Juice Stands.
const TOURNAMENT: Array[int] = [Mode.FRENZY]


static func get_display_name(mode: Mode) -> String:
	match mode:
		Mode.FRENZY:
			return Loc.t("mode.frenzy")
		Mode.SLASH:
			return Loc.t("mode.slash")
		Mode.MERGE:
			return Loc.t("mode.merge")
		Mode.SKEWER:
			return Loc.t("mode.skewer")
		Mode.JUMBLE:
			return Loc.t("mode.jumble")
		Mode.BASKET:
			return Loc.t("mode.basket")
		Mode.CAKE:
			return Loc.t("mode.cake")
		Mode.CAFE:
			return Loc.t("mode.cafe")
		Mode.BOAT:
			return Loc.t("mode.boat")
		Mode.DANCE:
			return Loc.t("mode.dance")
		Mode.DJ:
			return Loc.t("mode.dj")
		Mode.BAND:
			return Loc.t("mode.band")
		Mode.GUARD:
			return Loc.t("mode.guard")
		Mode.WHACK:
			return Loc.t("mode.whack")
		Mode.SIP:
			return Loc.t("mode.sip")
		Mode.IGLOO:
			return Loc.t("mode.igloo")
		Mode.SKI:
			return Loc.t("mode.ski")
		Mode.ICE_HOLES:
			return Loc.t("mode.holes")
		Mode.HOOK:
			return Loc.t("mode.hook")
		Mode.COCO:
			return Loc.t("mode.coco")
		Mode.SHOOTER:
			return Loc.t("mode.shooter")
		Mode.PYRAMID:
			return Loc.t("mode.pyramid")
		Mode.CARAVAN:
			return Loc.t("mode.caravan")
		Mode.DIG:
			return Loc.t("mode.dig")
		Mode.GHOST:
			return Loc.t("mode.ghost")
		Mode.MAZE:
			return Loc.t("mode.maze")
		Mode.POUR:
			return Loc.t("mode.pour")
		Mode.POTIONS:
			return Loc.t("mode.sort")
		_:
			return Loc.t("mode.normal")


## Name of a mini-game in missions and forest challenges ("Fruit Drop", "Frenzy", "Slash",
## "Skewer Sizzle", "Juice Jumble", "Fruit Basket", "Cake Stack", "Café Rush",
## "Banana Boat Dash", "Dance Floor", "DJ Cats", "Cat Band", "Protect the Fruit", "Whack-a-Rat", "Juice Slide", "Build the Igloo", "Ski Race", "Patch the Ice", "Hook a Fish", "Lucky Coco", "Fruit Shooter", "Pyramid Tiles", "Cat Caravan", "Treasure Dig", "Ghost Light", "Haunted Labyrinth", "Purrfect Pour", "Potion Sort").
static func get_minigame_name(mode: int) -> String:
	if mode > Mode.MERGE:
		return Loc.t("minigame.%d" % mode)
	return Loc.t("minigame.%d" % clampi(mode, 0, 2))


static func get_badge_text(mode: Mode) -> String:
	match mode:
		Mode.FRENZY:
			return "FRENZY"
		Mode.SLASH:
			return "SLASH"
		Mode.MERGE:
			return "MERGE"
		Mode.SKEWER:
			return "SKEWER"
		Mode.JUMBLE:
			return "JUMBLE"
		Mode.BASKET:
			return "BASKET"
		Mode.CAKE:
			return "CAKE"
		Mode.CAFE:
			return "CAFE"
		Mode.BOAT:
			return "BOAT"
		Mode.DANCE:
			return "DANCE"
		Mode.DJ:
			return "DJ"
		Mode.BAND:
			return "BAND"
		Mode.GUARD:
			return "GUARD"
		Mode.WHACK:
			return "WHACK"
		Mode.SIP:
			return "SIP"
		Mode.IGLOO:
			return "IGLOO"
		Mode.SKI:
			return "SKI"
		Mode.ICE_HOLES:
			return "HOLES"
		Mode.HOOK:
			return "HOOK"
		Mode.COCO:
			return "COCO"
		Mode.SHOOTER:
			return "SHOOTER"
		Mode.PYRAMID:
			return "PYRAMID"
		Mode.CARAVAN:
			return "CARAVAN"
		Mode.DIG:
			return "DIG"
		Mode.GHOST:
			return "GHOST"
		Mode.MAZE:
			return "MAZE"
		Mode.POUR:
			return "POUR"
		Mode.POTIONS:
			return "POTIONS"
		_:
			return "NORMAL"
