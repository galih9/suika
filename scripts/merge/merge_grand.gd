class_name MergeGrand
extends RefCounted

## Grand buildings: big projects that go up in phases and then open for business: the Cat Music
## Festival, the Cat Harvest Market, the Winter Skiing Resort, the Summer Melon Island, the Desert Cat Empire, the Haunted Cat Manor, the Ancient Castle and the Grand Summer Tournament. While one is being built, the player picks how many cats work on it (up to
## Economy.MAX_WORKERS, or its own "crew"). They come out of the bushes, each at a post of its own, and are paid from the
## wallet every Economy.WAGE_TIME seconds. More cats, faster work; without cash they sit down and wait.
## Once every phase is done the cats go home and the building earns: visitors come for the show.
##
## To add a grand building, give it an id in MergeBoard (texture, name, size), a price and its
## phases' work in Economy, and an entry in BUILDINGS below.
##
## How far a building is lives on its sprite, as the meta "grand": {"phase", "work", "hired"} (phase
## counts from 0; equal to the number of phases = open). It's saved with the island, see
## SaveManager.get_grand. While Merge Mode isn't open, MergeAway works out how far
## they get.

const WORKERS := preload("res://assets/merge/cat_workers.png")
const RESTING := 12  # 2 frames in WORKERS: sitting down, waiting to be paid.
const BAND := preload("res://assets/merge/cat_band.png")
const BAND_COLUMNS := 16  # 2 frames for each part.
const BAND_ANCHOR := Vector2(26.0, 36.0)
# Parts of the band, in the order of cat_band.png.
const SINGER := 0
const GUITAR := 1
const BASS := 2
const DRUMS := 3
const KEYS := 4
const SAX := 5
const DOUBLE_BASS := 6
const DJ := 7
const DANCER := -1  # On stage, but dancing (cat_fun.png).

## Places are in the art's iso units (8 a tile) from the footprint centre: u, v and height.
## "phases": what the site looks like in each, and its posts: [first column in cat_workers.png, u, v,
## height, facing left]. "bar": where the board with their progress hangs. "gate": where cats come in, just outside the footprint. "inside": where the
## way from the gate splits up. "spots": where visitors go: [u, v, height, sits down]; a fifth value makes the cat stand
## at a counter there with its back to us, and says if it looks to the left. "shows": who
## is on stage in each: [part, u, v]. The open building's sheet has a column per show and a row per
## blink of its lights ("blinks"); "front" is what stands nearer than the visitors, with the same rows.
## "middle" is what stands in the centre, over the cats behind it. "ring": cats of its own that dance
## round the centre: [how many, how far from it, height, seconds for a round]. "ways": for spots that
## can't be walked to straight from "inside", the turns in between. "ski": see MergeSki. "sea": it stands on open
## water, and cats swim to it and land on a beach: see MergeSummer. "depth": how near each pixel of the picture is, so
## cats can walk behind things (see hide_behind). "by_day", "by_night": spots only used then. A sixth value on a spot:
## the cat toasts a marshmallow there. "crew": how many cats may work on it, if not Economy.MAX_WORKERS. "desert": see
## MergeDesert. "manor": see MergeManor. "castle": see MergeCastle. "tournament": see MergeTournament. "reach": the depth pictures go from -reach to reach (DEPTH_REACH). A post for a carrier (column CARRY of cat_workers.png)
## ends with whether it goes to and fro along u, not v.
const BUILDINGS := {
	MergeBoard.FESTIVAL: {
		"phases": [
			{"texture": preload("res://assets/merge/festival_1.png"), "posts": [
				[4, -14.0, -8.0, 0.0, false], [4, 2.5, 8.5, 0.0, false], [2, -6.0, 7.5, 0.0, false], [0, 4.0, 30.5, 0.0, true],
				[0, 20.0, 25.0, 0.0, true], [4, -14.0, -19.0, 0.0, false], [2, 12.0, -6.0, 0.0, false], [0, -13.0, 14.5, 11.0, false],
			]},
			{"texture": preload("res://assets/merge/festival_2.png"), "posts": [
				[6, -25.0, -17.0, 38.0, false], [0, -14.0, -13.0, 9.0, false], [2, 4.0, -13.0, 9.0, false], [6, -25.0, -17.0, 20.0, false],
				[0, -8.0, 4.0, 2.0, true], [0, -14.0, 15.0, 2.0, true], [4, -0.5, 24.5, 0.0, false], [6, 18.5, 30.0, 0.0, false],
			]},
		],
		"bar": Vector2(0.0, 72.0),
		"blinks": 2,
		"open": preload("res://assets/merge/festival_3.png"),
		"front": preload("res://assets/merge/festival_3_front.png"),
		"gate": Vector2(6.0, 34.0),
		"inside": Vector2(6.0, 23.0),
		"spots": [
			[-5.0, 8.0, 5.0, false], [2.0, 2.0, 5.0, false], [-13.0, 8.0, 5.0, false], [5.0, 7.0, 5.0, false],
			[-9.0, 1.0, 5.0, false], [-1.0, 14.0, 5.0, false], [9.0, 1.0, 5.0, false], [-17.0, 2.0, 5.0, false],
			[8.0, 13.0, 5.0, false], [-17.0, 14.0, 5.0, false], [-27.0, 4.0, 4.0, true], [-26.0, 17.0, 4.0, true],
		],
		"shows": [
			{"key": "grand.show_rock", "band": [[DRUMS, -5.0, -22.0], [GUITAR, -15.0, -14.0], [BASS, 10.0, -13.0], [SINGER, -3.0, -7.0]]},
			{"key": "grand.show_jazz", "band": [[DOUBLE_BASS, -16.0, -15.5], [KEYS, 9.0, -12.8], [DRUMS, -5.0, -22.0], [SAX, -3.0, -7.0]]},
			{"key": "grand.show_dj", "band": [[DJ, -3.0, -16.0], [DANCER, -15.0, -14.0], [DANCER, 9.0, -14.0], [DANCER, -3.0, -7.0]]},
		],
		"stage_height": 12.0,
	},
	MergeBoard.HARVEST: {
		"phases": [
			{"texture": preload("res://assets/merge/harvest_1.png"), "posts": [
				[4, -4.5, 3.0, 0.0, false], [2, 1.0, 14.0, 0.0, false], [4, -15.0, -5.0, 0.0, false], [0, -25.5, -15.0, 0.0, true],
				[0, 9.0, 23.0, 0.0, true], [2, -21.0, 7.0, 0.0, false], [4, 12.0, -7.0, 0.0, false], [0, 8.0, -20.0, 0.0, false],
			]},
			{"texture": preload("res://assets/merge/harvest_2.png"), "posts": [
				[6, -30.0, -14.5, 41.0, false], [6, 0.0, 14.0, 3.0, true], [0, -26.0, 14.0, 9.0, false], [4, -9.0, -20.0, 3.0, false],
				[0, 12.0, 30.0, 8.0, true], [2, 29.0, -12.0, 8.0, false], [0, 12.0, -9.0, 3.0, false], [6, 18.5, -21.0, 3.0, false],
			]},
			{"texture": preload("res://assets/merge/harvest_3.png"), "posts": [
				[6, 7.5, 3.5, 34.0, true], [6, -23.5, -13.5, 3.0, true], [6, -13.5, -23.5, 3.0, false], [0, 14.0, 6.5, 3.0, false],
				[2, -11.0, 8.5, 3.0, false], [6, 14.0, -23.5, 3.0, false], [0, 1.5, 28.0, 3.0, false], [4, 27.0, 0.0, 3.0, true],
			]},
		],
		"bar": Vector2(0.0, 80.0),
		"blinks": 1,
		"open": preload("res://assets/merge/harvest_4.png"),
		"middle": preload("res://assets/merge/harvest_4_pole.png"),
		"front": preload("res://assets/merge/harvest_4_front.png"),
		"gate": Vector2(0.0, 38.0),
		"inside": Vector2(0.0, 21.0),
		"spots": [
			[-24.0, -14.5, 3.0, false, true], [-14.5, -24.0, 3.0, false, false], [-24.0, 13.0, 3.0, false, true], [13.0, -24.0, 3.0, false, false],
			[-18.0, 12.0, 8.0, true], [-18.0, 17.0, 8.0, true], [12.0, -18.0, 8.0, true], [17.0, -18.0, 8.0, true],
			[-11.0, -18.0, 8.0, true], [13.0, 14.0, 9.0, true], [10.0, 3.0, 3.0, false], [3.0, 10.0, 3.0, false],
		],
		"ring": [8, 12.5, 3.0, 16.0],
		"shows": [{"key": "grand.show_harvest", "band": []}],
		"stage_height": 3.0,
	},
	MergeBoard.SKI_RESORT: {
		"phases": [
			{"texture": preload("res://assets/merge/ski_1.png"), "posts": [
				[4, -9.0, -8.0, 0.0, false], [2, 11.0, 12.0, 0.0, false], [4, -26.0, -3.0, 0.0, false], [0, 13.0, 26.0, 0.0, false],
				[0, 14.0, 41.0, 0.0, true], [4, -2.0, 14.0, 0.0, false], [2, -10.0, 44.0, 0.0, true], [0, 20.0, -24.0, 0.0, false],
			]},
			{"texture": preload("res://assets/merge/ski_2.png"), "posts": [
				[4, -10.0, -14.0, 75.0, false], [0, 18.0, 21.0, 11.0, false], [4, -10.0, -1.0, 75.0, true], [2, 8.0, 49.0, 3.0, true],
				[0, -31.0, 48.0, 8.0, false], [4, -2.0, -26.0, 75.0, true], [2, 27.0, -10.0, 3.0, false], [0, 12.0, 39.0, 3.0, true],
			]},
			{"texture": preload("res://assets/merge/ski_3.png"), "posts": [
				[6, 19.0, 32.0, 41.0, false], [4, -6.0, 2.0, 87.0, false], [0, 31.0, 29.0, 23.0, false], [4, -5.5, 12.5, 61.0, true],
				[0, 19.0, 32.0, 23.0, true], [2, 37.0, 8.0, 23.0, true], [4, -9.0, -6.0, 114.0, true], [4, -13.0, 56.0, 3.0, false],
			]},
			{"texture": preload("res://assets/merge/ski_4.png"), "posts": [
				[4, -6.0, 2.0, 87.0, false], [6, 17.5, 34.0, 3.0, false], [0, 5.0, 50.0, 3.0, true], [6, -9.0, 57.5, 3.0, true],
				[4, -5.5, 12.5, 61.0, true], [6, -20.0, 49.5, 3.0, true], [0, 32.0, -12.5, 3.0, false], [4, -9.0, -6.0, 114.0, true],
			]},
		],
		"bar": Vector2(-40.0, 109.0),
		"blinks": 1,
		"open": preload("res://assets/merge/ski_5.png"),
		"front": preload("res://assets/merge/ski_5_front.png"),
		"gate": Vector2(-4.0, 62.0),
		"inside": Vector2(-4.0, 56.0),
		"spots": [
			[-21.5, 49.5, 3.0, false, true], [-21.5, 54.5, 3.0, false, true], [8.0, 51.0, 3.0, true], [2.0, 56.5, 3.0, true],
			[17.0, 36.5, 3.0, false], [12.0, 45.0, 3.0, true], [25.0, 35.5, 3.0, true], [-5.0, 53.0, 3.0, false],
			[-14.0, 56.5, 3.0, false], [14.0, 40.5, 3.0, false], [-19.0, 58.0, 3.0, true], [7.0, 47.0, 3.0, false],
		],
		"ways": {4: [Vector2(5.0, 51.0)], 6: [Vector2(5.0, 51.0), Vector2(17.0, 38.0)], 9: [Vector2(5.0, 51.0)], 5: [Vector2(5.0, 51.0)]},
		"ski": true,
		"shows": [{"key": "grand.show_ski", "band": []}],
		"stage_height": 3.0,
	},
	MergeBoard.SUMMER_ISLAND: {
		"phases": [
			{"texture": preload("res://assets/merge/summer_1.png"), "depth": preload("res://assets/merge/summer_1_depth.png"), "posts": [
				[0, -12.0, -14.0, 6.0, false], [2, 10.0, -2.0, 6.0, true], [4, 28.0, -6.0, 6.0, false], [6, 30.0, 14.0, 6.0, true],
				[0, 44.0, -10.0, 6.0, false], [2, 14.0, 36.0, 6.0, true], [4, -20.0, 34.0, 6.0, false], [0, 46.0, 8.0, 6.0, true],
			]},
			{"texture": preload("res://assets/merge/summer_2.png"), "depth": preload("res://assets/merge/summer_2_depth.png"), "posts": [
				[0, 38.0, -20.0, 5.0, false], [2, 52.0, -24.0, 5.0, true], [4, 32.0, 14.0, 5.0, false], [6, 20.0, 42.0, 5.0, true],
				[0, 2.0, 28.0, 5.0, false], [2, -20.0, 50.0, 6.0, true], [4, 48.0, 30.0, 3.0, false], [0, 40.0, 36.0, 4.0, true],
			]},
		],
		"bar": Vector2(0.0, 152.0),
		"blinks": 1,
		"open": preload("res://assets/merge/summer_3.png"),
		"depth": preload("res://assets/merge/summer_3_depth.png"),
		"gate": Vector2(36.0, 84.0),
		"inside": Vector2(31.0, 60.0),
		"spots": [
			[28.5, 20.0, 5.0, false, true], [27.0, 13.5, 5.0, false, false], [25.5, 52.0, 2.0, false, true],
			[40.0, -29.0, 5.0, false], [51.0, -30.0, 5.0, false], [54.0, -45.0, 5.0, false], [38.0, -47.0, 5.0, false],
			[27.5, 50.5, 6.0, false, false, true], [47.0, 31.5, 6.0, false, true, true], [55.5, 51.0, 2.0, false, true, true], [45.0, 60.0, 2.0, false, false, true],
			[52.0, 27.0, 2.0, true], [38.0, 65.0, 2.0, true], [0.0, 41.0, 5.0, true],
		],
		"by_day": [3, 4, 5, 6],
		"by_night": [7, 8, 9, 10],
		"sea": true,
		"shows": [{"key": "grand.show_summer", "band": []}],
		"stage_height": 5.0,
	},
	MergeBoard.DESERT_EMPIRE: {
		"crew": 20,
		"phases": [
			{"texture": preload("res://assets/merge/empire_1.png"), "depth": preload("res://assets/merge/empire_1_depth.png"), "posts": [
				[4, -30.0, -24.0, 1.0, false], [4, -52.0, -56.0, 1.0, true], [4, -30.0, -64.0, 1.0, false], [4, -70.0, 30.0, 1.0, true],
				[4, -54.0, 46.0, 1.0, false], [4, 24.0, -58.0, 1.0, true], [4, 14.0, -76.0, 1.0, false], [4, 10.0, 12.0, 1.0, true],
				[4, 26.0, 0.0, 1.0, false], [0, 12.0, 33.0, 1.0, true], [2, 24.0, 26.0, 1.0, false], [8, -14.0, 2.0, 1.0, false, false],
				[8, -4.0, -44.0, 1.0, false, false], [0, -4.0, 76.0, 1.0, true], [0, 60.0, 52.0, 0.0, false], [8, 46.0, 72.0, 1.0, false, false],
				[8, -50.0, 92.0, 1.0, false, true], [2, 88.0, 28.0, 1.0, true], [8, 88.0, -8.0, 1.0, false, false], [8, 20.0, 92.0, 1.0, false, true],
			]},
			{"texture": preload("res://assets/merge/empire_2.png"), "depth": preload("res://assets/merge/empire_2_depth.png"), "posts": [
				[0, -20.0, -44.0, 26.5, false], [0, -44.0, -22.0, 26.5, true], [8, -53.0, 6.0, 15.0, false, false], [8, -53.0, -5.0, 21.0, false, false],
				[0, -58.0, 46.0, 18.0, false], [2, -70.0, 68.0, 7.5, true], [0, -84.0, 50.0, 18.0, false], [8, 68.0, -70.0, 7.5, false, true],
				[0, 46.0, -52.0, 18.0, false], [2, 20.0, -54.0, 18.0, true], [0, 10.0, 30.0, 17.0, false], [0, 24.0, 40.0, 8.0, true],
				[2, 34.0, 0.0, 8.0, false], [2, 12.0, -10.0, 26.0, true], [8, -10.0, 44.0, 1.0, false, false], [8, -34.0, 60.0, 1.0, false, false],
				[0, 50.0, 74.0, 1.0, false], [8, 30.0, 92.0, 1.0, false, true], [0, 66.0, 46.0, 5.5, false], [8, 90.0, -2.0, 1.0, false, false],
			]},
			{"texture": preload("res://assets/merge/empire_3.png"), "depth": preload("res://assets/merge/empire_3_depth.png"), "posts": [
				[0, -38.0, -40.0, 90.0, false], [0, -60.0, -34.0, 90.5, true], [8, -53.0, 8.0, 0.0, false, false], [8, -53.0, -6.0, 28.5, false, false],
				[0, -62.0, 40.0, 51.5, false], [8, -70.0, 74.0, 16.5, false, false], [8, -70.0, 58.0, 35.5, false, false], [8, 76.0, -70.0, 13.5, false, true],
				[8, 58.0, -70.0, 34.5, false, true], [0, 40.0, -60.0, 51.5, true], [2, 16.0, 38.0, 88.0, false], [0, 42.6, 36.0, 85.5, true],
				[2, 42.6, 33.0, 22.0, false], [0, 7.0, 52.0, 26.0, true], [2, 27.0, 52.0, 26.0, false], [8, -10.5, 36.0, 0.0, false, false],
				[0, 20.0, 8.0, 52.0, false], [0, 50.0, 74.0, 1.0, true], [8, 20.0, 92.0, 1.0, false, true], [8, 90.0, -6.0, 1.0, false, false],
			]},
			{"texture": preload("res://assets/merge/empire_4.png"), "depth": preload("res://assets/merge/empire_4_depth.png"), "posts": [
				[0, -47.0, -45.0, 135.5, false], [8, -53.0, 6.0, 0.0, false, false], [8, -53.0, -8.0, 30.5, false, false], [0, 43.0, 42.0, 87.5, true],
				[2, 43.0, 42.0, 44.0, false], [2, 42.0, -14.0, 57.0, true], [6, 14.0, 62.0, 24.5, false], [6, 24.0, 64.0, 28.0, true],
				[8, -10.5, 30.0, 1.0, false, false], [0, -78.0, 72.0, 23.0, true], [0, -68.0, 86.0, 1.0, false], [0, 74.0, -70.0, 38.0, true],
				[2, 90.0, -52.0, 1.0, false], [0, 74.0, -40.0, 51.5, true], [0, 76.0, 38.0, 22.0, false], [2, 90.0, 24.0, 1.0, true],
				[0, 48.0, 78.0, 19.5, false], [0, 20.0, 80.0, 10.0, true], [8, -20.0, 92.0, 1.0, false, true], [8, 60.0, 92.0, 1.0, false, true],
			]},
			{"texture": preload("res://assets/merge/empire_5.png"), "depth": preload("res://assets/merge/empire_5_depth.png"), "posts": [
				[6, 42.8, 46.0, 87.5, false], [6, 42.8, 46.0, 44.0, true], [6, 14.0, 72.0, 1.0, false], [6, 24.0, 72.0, 0.0, true],
				[0, -11.0, 20.0, 0.0, false], [8, -20.0, -4.0, 0.0, false, false], [8, -4.0, -60.0, 1.0, false, false], [6, 90.0, -44.0, 67.5, true],
				[6, 90.0, -44.0, 22.6, false], [0, 88.5, 36.0, 31.0, true], [6, -79.0, 89.0, 31.0, false], [6, -66.0, 88.0, 1.0, true],
				[8, -30.0, 92.0, 1.0, false, true], [2, 2.0, 90.0, 1.0, true], [2, 38.0, 90.0, 1.0, false], [8, 74.0, 90.0, 1.0, false, true],
				[0, 74.0, -14.0, 3.0, false], [8, 90.0, 16.0, 0.0, false, false], [0, 56.0, 52.0, 11.5, false], [6, 90.0, -20.0, 1.0, true],
			]},
		],
		"bar": Vector2(0.0, 192.0),
		"blinks": 1,
		"open": preload("res://assets/merge/empire_6.png"),
		"depth": preload("res://assets/merge/empire_6_depth.png"),
		"reach": 205.0,
		"gate": Vector2(18.0, 104.0),
		"inside": Vector2(18.0, 91.0),
		"spots": [
			[-90.5, 86.0, 0.0, false], [-88.5, 87.5, 0.0, false], [-80.5, 86.5, 0.0, false, false], [-37.0, 86.5, 0.0, false, false], [-22.0, 86.5, 0.0, false, false],
			[51.0, 87.0, 0.0, false, false], [61.5, 77.5, 0.0, false], [75.0, 47.5, 0.0, false], [77.0, 48.5, 0.0, false], [86.5, 36.0, 0.0, false, true],
			[86.5, 6.5, 0.0, false], [88.0, 8.5, 0.0, false], [89.0, -44.0, 0.0, false], [90.5, -42.5, 0.0, false], [90.5, -45.5, 0.0, false],
			[-68.4, 73.6, 2.0, true], [-60.4, 75.6, 2.0, true], [-57.6, 77.4, 2.0, true], [-49.0, 79.6, 2.0, true],
			[17.0, 72.4, 0.0, true], [11.0, 74.5, 0.0, true], [24.0, 75.0, 0.0, true],
		],
		"desert": true,
		"shows": [{"key": "grand.show_empire", "band": []}],
		"stage_height": 0.0,
	},
	MergeBoard.HAUNTED_MANOR: {
		"crew": 12,
		"phases": [
			{"texture": preload("res://assets/merge/manor_1.png"), "depth": preload("res://assets/merge/manor_1_depth.png"), "posts": [
				[4, -26.0, -22.0, 2.5, false], [4, -38.0, -14.0, 2.5, true], [4, 12.0, -14.0, 2.5, false], [4, 36.0, -12.0, 2.5, true],
				[4, -52.0, 14.0, 1.0, false], [4, -14.0, 12.0, 1.0, true], [0, -8.0, 29.0, 1.0, false], [2, 2.0, 24.0, 1.0, true],
				[0, -34.0, -44.0, 2.5, false], [0, 26.0, -44.0, 2.5, true], [8, -30.0, 74.0, 1.0, false, true], [8, 40.0, 74.0, 1.0, false, true],
			]},
			{"texture": preload("res://assets/merge/manor_2.png"), "depth": preload("res://assets/merge/manor_2_depth.png"), "posts": [
				[0, -52.0, -30.0, 21.0, false], [0, -42.0, -10.0, 21.0, true], [0, -6.0, -30.0, 21.0, false], [0, 12.0, -24.0, 21.0, true],
				[0, 28.0, -10.0, 21.0, false], [2, 34.0, -46.0, 21.0, true], [2, -49.0, 6.5, 20.0, false], [0, 52.5, -28.0, 20.0, true],
				[0, -8.0, 29.0, 1.0, false], [4, -60.0, 20.0, 1.0, true], [8, -24.0, 74.0, 1.0, false, true], [8, 46.0, 74.0, 1.0, false, true],
			]},
			{"texture": preload("res://assets/merge/manor_3.png"), "depth": preload("res://assets/merge/manor_3_depth.png"), "posts": [
				[0, -50.0, -34.0, 53.0, false], [2, -40.0, -10.0, 53.0, true], [0, -6.0, -40.0, 53.0, false], [0, 14.0, -24.0, 53.0, true],
				[0, 28.0, -12.0, 53.0, false], [2, 34.0, -46.0, 53.0, true], [2, -49.0, 6.5, 42.0, false], [0, -8.0, -2.0, 42.0, true],
				[2, 52.5, -34.0, 42.0, false], [0, -62.0, 36.0, 25.0, true], [8, -24.0, 74.0, 1.0, false, true], [8, 46.0, 74.0, 1.0, false, true],
			]},
			{"texture": preload("res://assets/merge/manor_4.png"), "depth": preload("res://assets/merge/manor_4_depth.png"), "posts": [
				[2, -49.0, 6.5, 56.0, false], [0, -26.0, 12.0, 1.0, true], [0, -8.0, -2.0, 42.0, false], [2, 52.5, -38.0, 56.0, true],
				[2, 52.5, -30.0, 37.0, false], [0, -12.0, -29.0, 96.0, true], [0, -8.0, 33.0, 1.0, false], [4, 40.0, 58.0, 1.0, true],
				[6, -50.0, 38.0, 1.0, false], [6, 26.0, 32.0, 1.0, true], [8, -24.0, 74.0, 1.0, false, true], [8, 46.0, 74.0, 1.0, false, true],
			]},
			{"texture": preload("res://assets/merge/manor_5.png"), "depth": preload("res://assets/merge/manor_5_depth.png"), "posts": [
				[6, 36.0, 5.0, 56.0, false], [6, 38.0, 5.0, 18.0, true], [0, 33.0, 5.0, 37.3, false], [6, -68.0, 51.0, 30.0, true],
				[4, -52.0, 14.0, 1.0, false], [4, 24.0, 28.0, 1.0, true], [0, 48.0, 22.0, 1.0, false], [0, -12.0, 8.0, 0.0, true],
				[6, -30.0, 38.0, 7.0, false], [6, 74.0, -4.0, 1.0, true], [8, -34.0, 74.0, 1.0, false, true], [8, 28.0, 74.0, 1.0, false, true],
			]},
		],
		"bar": Vector2(0.0, 156.0),
		"blinks": 1,
		"open": preload("res://assets/merge/manor_6.png"),
		"depth": preload("res://assets/merge/manor_6_depth.png"),
		"reach": 165.0,
		"gate": Vector2(-8.0, 86.0),
		"inside": Vector2(-8.0, 77.0),
		"spots": [
			[-8.0, 7.0, 0.0, false], [-12.0, 8.5, 0.0, false], [-4.0, 8.5, 0.0, false], [-8.0, 11.0, 0.0, false],
			[-58.0, 50.5, 0.0, false], [-66.0, 50.0, 0.0, false, false], [73.0, -22.5, 0.0, false], [72.0, -14.0, 0.0, false, true],
			[-39.0, 45.0, 0.0, false], [-42.0, 36.0, 0.0, false], [-31.0, 39.0, 0.0, false],
			[-52.0, 61.5, 0.0, true], [-39.0, 61.5, 0.0, true], [-22.0, 38.0, 0.0, true], [26.0, 52.0, 0.0, true],
		],
		"manor": true,
		"shows": [{"key": "grand.show_manor", "band": []}],
		"stage_height": 0.0,
	},
	MergeBoard.ANCIENT_CASTLE: {
		"crew": 12,
		"phases": [
			{"texture": preload("res://assets/merge/castle_1.png"), "depth": preload("res://assets/merge/castle_1_depth.png"), "posts": [
				[4, -2.0, -26.0, 1.0, false], [4, -42.0, -18.0, 1.0, true], [4, 48.0, 66.0, 1.0, false], [4, 65.0, 40.0, 1.0, true],
				[4, 26.0, 65.5, 1.0, false], [0, -9.0, 20.0, 1.0, true], [0, -44.0, -52.0, 3.5, false], [0, 34.0, -26.0, 3.5, true],
				[2, 20.0, -12.0, 3.5, false], [2, 22.0, 17.0, 5.0, true], [8, -30.0, 75.0, 1.0, false, true], [8, 36.0, 75.0, 1.0, false, true],
			]},
			{"texture": preload("res://assets/merge/castle_2.png"), "depth": preload("res://assets/merge/castle_2_depth.png"), "posts": [
				[2, -38.0, -4.5, 58.0, false], [0, 16.0, -4.5, 58.0, true], [0, 10.0, -28.0, 107.0, false], [2, -22.0, -36.0, 131.0, true],
				[0, -9.0, -19.5, 96.0, false], [0, -52.0, -18.0, 63.0, true], [2, 26.0, 63.5, 20.0, false], [0, 54.5, 30.0, 25.0, true],
				[0, -12.0, 30.0, 14.0, false], [2, 12.5, 20.0, 14.0, true], [0, -8.0, 55.0, 37.0, false], [8, -6.0, 77.0, 1.0, false, true],
			]},
		],
		"bar": Vector2(0.0, 156.0),
		"blinks": 1,
		"open": preload("res://assets/merge/castle_3.png"),
		"depth": preload("res://assets/merge/castle_3_depth.png"),
		"reach": 165.0,
		"gate": Vector2(-8.0, 86.0),
		"inside": Vector2(-8.0, 77.0),
		"spots": [
			[-8.0, 67.0, 3.0, false], [-11.0, 69.0, 3.0, false], [-5.0, 69.0, 3.0, false], [-8.0, 71.5, 3.0, false], [-12.0, 72.5, 3.0, false], [-4.0, 72.5, 3.0, false],
			[-36.0, 72.8, 0.0, true], [-54.5, 72.8, 0.0, true], [25.0, 72.8, 0.0, true], [48.0, 72.8, 0.0, true],
			[72.8, 45.0, 0.0, true], [72.8, 15.0, 0.0, true], [72.8, -15.0, 0.0, true], [72.8, -46.0, 0.0, true],
		],
		"castle": true,
		"shows": [{"key": "grand.show_castle", "band": []}],
		"stage_height": 0.0,
	},
	MergeBoard.SUMMER_TOURNAMENT: {
		"crew": 20,
		"phases": [
			{"texture": preload("res://assets/merge/tournament_1.png"), "depth": preload("res://assets/merge/tournament_1_depth.png"), "posts": [
				[4, -31.0, -31.0, 1.0, false], [4, 3.0, -29.0, 1.0, true], [4, -9.0, -53.0, 1.0, false], [0, 42.0, 68.0, 0.0, true],
				[2, 54.0, 68.0, 1.0, false], [0, -69.0, -1.0, 1.0, true], [2, 3.0, 25.0, 1.0, false], [0, 49.0, -35.0, 1.0, true],
				[8, -23.0, -27.0, 1.0, false, false], [8, 13.0, -41.0, 0.0, false, false], [4, -60.0, 70.0, 1.0, false], [4, -80.0, 80.0, 1.0, true],
				[4, 80.0, -60.0, 1.0, false], [8, 30.0, 80.0, 1.0, false, true], [8, 90.0, 64.0, 1.0, false, false], [0, 18.0, 58.0, 1.0, true],
				[4, 82.0, -76.0, 1.0, false], [8, -10.0, 76.0, 1.0, false, true], [2, -17.0, -89.0, 5.0, false], [4, -90.0, 56.0, 1.0, true],
			]},
			{"texture": preload("res://assets/merge/tournament_2.png"), "depth": preload("res://assets/merge/tournament_2_depth.png"), "posts": [
				[6, -81.4, -50.8, 24.0, false], [0, 36.2, -72.8, 11.5, true], [2, -27.2, -88.0, 29.0, false], [0, -37.0, -67.0, 34.0, true],
				[0, -66.0, -37.0, 34.0, false], [2, -7.0, 46.0, 26.0, true], [4, -21.0, -25.0, 1.0, false], [4, -11.0, -43.0, 0.0, true],
				[8, -35.0, -19.0, 1.0, false, false], [8, 3.0, -17.0, 1.0, false, false], [0, 48.0, 80.0, 1.0, false], [2, 60.0, 80.0, 10.0, true],
				[4, -60.0, 62.0, 1.0, false], [4, -76.0, 80.0, 1.0, true], [4, 80.0, -50.0, 4.0, false], [0, 25.0, 67.0, 3.0, true],
				[8, 10.0, 88.0, 1.0, false, true], [8, 90.0, 74.0, 1.0, false, true], [2, 82.0, 70.0, 1.0, false], [2, 84.0, -2.0, 1.0, true],
			]},
		],
		"bar": Vector2(0.0, 192.0),
		"blinks": 1,
		"open": preload("res://assets/merge/tournament_3.png"),
		"depth": preload("res://assets/merge/tournament_3_depth.png"),
		"reach": 205.0,
		"gate": Vector2(-17.0, 104.0),
		"inside": Vector2(-17.0, 91.0),
		"spots": [
			[-17.0, 46.0, 0.0, false], [-21.0, 48.0, 0.0, false], [-13.0, 48.0, 0.0, false], [-17.0, 51.0, 0.0, false], [-22.0, 52.5, 0.0, false], [-12.0, 52.5, 0.0, false],
			[23.0, 85.5, 0.0, false], [29.0, 86.0, 0.0, false],
			[55.0, 70.0, 0.0, false, false], [69.0, 70.5, 0.0, false, false], [84.0, 70.5, 0.0, false, false],
			[-32.0, 62.0, 0.0, true], [-31.0, 74.0, 0.0, true], [-32.0, 86.0, 0.0, true], [-2.0, 60.0, 0.0, true], [-1.0, 74.0, 0.0, true],
		],
		"tournament": true,
		"shows": [{"key": "grand.show_tournament", "band": []}],
		"stage_height": 0.0,
	},
}

const WINTER_REACH := 5  # Tiles round the Skiing Resort where cats may dress up.
const REACH_EVERY := 0.7  # Seconds between two looks at whether cats can get to an island.
const DEPTH_SHADER := preload("res://shaders/grand_depth.gdshader")
const FADE := 0.3  # Seconds to step out of or into sight.
const HIRE_GAP := 0.6  # Between two cats setting off for work.
const CARRY := 8  # 4 frames in WORKERS: walking with a plank.
const CARRY_FAR := 4.2  # How far a carrier walks either way, in iso units,
const CARRY_TIME := 2.4  # and the seconds there and back.
const DEPTH_REACH := 170.0
const WORK_BEAT := 0.32  # Seconds a frame.
const REST_BEAT := 0.9
const SHOW_BEAT := 0.34
const DANCE_BEAT := 0.17
const FRONT_DEPTH := 1000.0  # In front of every cat (see _sort).
## The little board at the front corner of a site: how far the phase is, and a light for each place.
const BAR_SIZE := Vector2(66.0, 15.0)
const BAR_LIGHT := 7.5  # From one light to the next. A bigger crew gets smaller ones on a wider board.
const BAR_SMALL_LIGHT := 5.0

static var _textures := {}
static var _depth_materials := {}  # Depth picture -> ShaderMaterial

var _board: MergeBoard
var _cats: MergeCustomers
var _sites := {}  # Building Sprite2D -> what belongs to it right now (see _site).


const SEEN_EVERY := 0.03  # Seconds between two steps of an open building's own cats.
const UNSEEN_EVERY := 0.25
var _winter_places: Array[Rect2i] = []  # On and round the buildings whose cats dress up for winter.


func _init(board: MergeBoard, cats: MergeCustomers) -> void:
	_board = board
	_cats = cats


static func phase_count(item_id: int) -> int:
	return (BUILDINGS[item_id]["phases"] as Array).size()


static func new_state() -> Dictionary:
	return {"phase": 0, "work": 0.0, "hired": 0}


## How many cats may work on it at once.
static func crew_size(item_id: int) -> int:
	return int(BUILDINGS[item_id].get("crew", Economy.MAX_WORKERS))


## How much work a phase is, in seconds for one cat.
static func work_for(item_id: int, phase: int) -> float:
	return float(Economy.GRAND_WORK[item_id][phase])


## The picture of a building: `stage` 0 is the open one (used for icons), 1 and up its phases.
static func texture(item_id: int, stage: int, frame: int) -> Texture2D:
	var info: Dictionary = BUILDINGS[item_id]
	if stage > 0:
		return info["phases"][stage - 1]["texture"]
	return _cut(info["open"], (info["shows"] as Array).size(), int(info["blinks"]), frame)


static func _cut(sheet: Texture2D, columns: int, rows: int, frame: int) -> Texture2D:
	var key := [sheet, frame]
	if not _textures.has(key):
		var at := AtlasTexture.new()
		at.atlas = sheet
		var size := Vector2(sheet.get_width() / float(columns), sheet.get_height() / float(rows))
		at.region = Rect2(Vector2(frame % columns, frame / columns) * size, size)
		_textures[key] = at
	return _textures[key]


## Whether the saved island has a grand building that's open (it earns like a shop): any, or this one.
static func any_open(item_id: int = -1) -> bool:
	var items := SaveManager.get_merge_items()
	var states := SaveManager.get_grand()
	return states.keys().any(func(cell: Vector2i) -> bool:
		var id := int(items.get(cell, -1))
		return BUILDINGS.has(id) and (item_id < 0 or id == item_id) and int(states[cell]["phase"]) >= phase_count(id)
	)


## Whether the saved island has a grand building that's still being built.
static func any_unfinished() -> bool:
	var items := SaveManager.get_merge_items()
	var states := SaveManager.get_grand()
	return items.keys().any(func(cell: Vector2i) -> bool:
		var id := int(items[cell])
		return BUILDINGS.has(id) and int(states.get(cell, new_state())["phase"]) < phase_count(id)
	)


## Where the board of a building site hangs, from the footprint's centre.
static func bar_at(item_id: int) -> Vector2:
	return BUILDINGS[item_id]["bar"]


static func state_of(item: Sprite2D) -> Dictionary:
	return item.get_meta("grand")


static func is_open(item: Sprite2D) -> bool:
	return int(state_of(item)["phase"]) >= phase_count(_id(item))


static func _id(item: Sprite2D) -> int:
	return int(item.get_meta("level"))


static func _iso(at: Vector2, z: float = 0.0) -> Vector2:
	return MergeCustomers._iso(at.x, at.y, z)


# --- For the popup -----------------------------------------------------------------------------

## Everything about the building worth telling the player.
func info(item: Sprite2D) -> Dictionary:
	var id := _id(item)
	var state := state_of(item)
	var out := {
		"id": id, "phase": int(state["phase"]), "phases": phase_count(id), "open": is_open(item),
		"hired": int(state["hired"]), "crew": crew_size(id), "work": float(state["work"]), "need": 0.0, "working": 0, "resting": 0, "show": "", "rush": 0, "cut_off": not bool(_site(item)["reach"]),
	}
	if out["open"]:
		out["show"] = BUILDINGS[id]["shows"][int(_site(item)["show"])]["key"]
		return out
	out["need"] = work_for(id, int(state["phase"]))
	out["rush"] = _rush_price(item)
	for c in _workers(item):
		if _at_post(c):
			out["working" if float(c["paid"]) > 0.0 else "resting"] += 1
	return out


## Sets how many cats should work here. They come and go by themselves.
func set_workers(item: Sprite2D, count: int) -> void:
	if is_open(item):
		return
	state_of(item)["hired"] = clampi(count, 0, crew_size(_id(item)))
	_save(item)


## Rubies to finish the phase it's in right now. It gets cheaper while the cats work.
static func _rush_price(item: Sprite2D) -> int:
	var state := state_of(item)
	return Economy.rush_price(work_for(_id(item), int(state["phase"])) - float(state["work"]))


## Pays rubies to finish the phase at once; hired cats go on with the next one. Returns false (and changes
## nothing) if there aren't enough.
func rush(item: Sprite2D) -> bool:
	if is_open(item) or not SaveManager.spend_rubies(_rush_price(item)):
		return false
	_finish_phase(item, _site(item))
	return true


func _save(item: Sprite2D, write: bool = true) -> void:
	SaveManager.set_grand_state(_board.anchor_of(item), state_of(item), write)


## Whether a place on the island is at an open building whose cats like to dress up for winter, or close to it.
func is_wintry(at: Vector2) -> bool:
	if _winter_places.is_empty():
		return false
	var cell := _board.local_to_cell(at)
	return _winter_places.any(func(near: Rect2i) -> bool: return near.has_point(cell))


## Whether any of a building's picture is on screen.
func _is_seen(item: Sprite2D) -> bool:
	return _cats.seen_rect().intersects(Rect2(item.position + item.offset, item.texture.get_size()))


## Cats working here or on their way, first come first.
func _workers(item: Sprite2D) -> Array[Dictionary]:
	return _cats._customers.filter(func(c: Dictionary) -> bool:
		return c.get("worker", false) and is_same(c["item"], item) and (["hop_out", "walk_in"].has(c["state"]) or (c["state"] == "grand" and not ["out", "back"].has(c["step"])))
	)


static func _at_post(c: Dictionary) -> bool:
	return c["state"] == "grand" and c["step"] == "post"


# --- Buildings ---------------------------------------------------------------------------------

## With `save_work` an open building isn't gone through every frame (see MergeCustomers.step).
func update_sites(delta: float, save_work: bool = false) -> void:
	for item in _sites.keys():
		if not is_instance_valid(item) or (item as Node).is_queued_for_deletion():
			if is_instance_valid(_sites[item]["bar"]):
				(_sites[item]["bar"] as Node).queue_free()
			_sites.erase(item)
	_winter_places.clear()
	for item: Sprite2D in _board.grand_items():
		if BUILDINGS[_id(item)].has("ski") and is_open(item):
			_winter_places.append(Rect2i(_board.anchor_of(item), MergeBoard.item_dims(_id(item))).grow(WINTER_REACH))
		_check_reach(item, _site(item), delta)
		if is_open(item):
			# Its cats move by whole pixels, slowly: half of the frames are plenty, and fewer if nobody sees it.
			var site := _site(item)
			site["wait"] = float(site.get("wait", 0.0)) + delta
			if save_work and float(site["wait"]) < (SEEN_EVERY if _is_seen(item) else UNSEEN_EVERY):
				continue
			var since := float(site["wait"])
			site["wait"] = 0.0
			_update_open(item, site, since)
		else:
			_update_building(item, _site(item), delta)
		_sort(item)


## What a building has besides its picture. "bar" is there while it's being built, "parts" (its middle and front) and "band"
## once it's open.
func _site(item: Sprite2D) -> Dictionary:
	if not _sites.has(item):
		_sites[item] = {"hire": 0.0, "broke": false, "bar": null, "look": [], "parts": [], "band": [], "life": {}, "show": 0, "t": 0.0, "crowd": 1.0, "beat": -1, "reach": true, "look_again": 0.0}
		if is_open(item):
			_open_up(item, _sites[item])
		else:
			_add_bar(item, _sites[item])
	return _sites[item]


## Whether cats can get to a building: always on land. To one out at sea they need a Lifebuoy Ring Center, or
## piers that lead up to it.
func can_reach(item: Sprite2D) -> bool:
	if not _is_at_sea(item):
		return true
	if _board.get_item_sprites().any(func(other: Sprite2D) -> bool: return _id(other) == MergeBoard.RING_CENTER):
		return true
	var bushes := _cats._bushes()
	if bushes.is_empty():
		return false
	var home := _cats._nearest(bushes, item.position).position + Vector2(0.0, MergeCustomers.HOP_LAND)
	var way := _board.walk_cost(home, item.position + entrance({"item": item, "home": home}))
	return float(way["cost"]) > 0.0 and not way["wet"]


func _check_reach(item: Sprite2D, site: Dictionary, delta: float) -> void:
	site["look_again"] = float(site["look_again"]) - delta
	if float(site["look_again"]) <= 0.0:
		site["look_again"] = REACH_EVERY
		site["reach"] = can_reach(item)


static func _is_at_sea(item: Sprite2D) -> bool:
	return BUILDINGS[_id(item)].has("sea")


func _update_building(item: Sprite2D, site: Dictionary, delta: float) -> void:
	var state := state_of(item)
	var workers := _workers(item)
	var hired := int(state["hired"])
	site["hire"] = maxf(float(site["hire"]) - delta, 0.0)
	if workers.size() < hired and float(site["hire"]) <= 0.0 and item.z_index == 0 and site["reach"]:
		_send_worker(item)
		site["hire"] = HIRE_GAP
	while workers.size() > hired:
		_dismiss(workers.pop_back())

	_pay_wages(item, site, workers)
	for c in workers:
		var paid := float(c["paid"])
		if _at_post(c) and paid > 0.0:
			state["work"] = float(state["work"]) + minf(delta, paid)
			c["paid"] = paid - delta
	if float(state["work"]) >= work_for(_id(item), int(state["phase"])):
		_finish_phase(item, site)
	else:
		_refresh_bar(item, site, workers)


## Pays every cat at its post whose time is up, as many as there's cash for. The rest wait.
func _pay_wages(item: Sprite2D, site: Dictionary, workers: Array[Dictionary]) -> void:
	var due := workers.filter(func(c: Dictionary) -> bool: return _at_post(c) and float(c["paid"]) <= 0.0)
	if due.is_empty():
		return
	var count := mini(due.size(), SaveManager.get_cash() / Economy.WORKER_WAGE)
	if count > 0:
		_save(item, false)  # Written along with the cash.
		SaveManager.spend_cash(count * Economy.WORKER_WAGE, true)
		for i in range(count):
			due[i]["paid"] = Economy.WAGE_TIME
		_board.report_wages(item, count * Economy.WORKER_WAGE)
	var broke := count < due.size()
	if broke and not site["broke"]:
		_board.grand_broke.emit(_id(item))
	site["broke"] = broke


## Opens every building that's still being built, for free (a tester tool). Returns how many.
func finish_all() -> int:
	var count := 0
	for item in _board.get_item_sprites():
		if BUILDINGS.has(_id(item)) and not is_open(item):
			var site := _site(item)
			state_of(item)["phase"] = phase_count(_id(item)) - 1
			_finish_phase(item, site)
			count += 1
	return count


## The cats went on while the island wasn't on screen: shows the site as far as they got (see MergeAway).
func catch_up(item: Sprite2D, to: Dictionary) -> void:
	var state := state_of(item)
	if int(to["phase"]) > int(state["phase"]):
		var site := _site(item)
		state["phase"] = int(to["phase"]) - 1
		_finish_phase(item, site)
	state.merge(to, true)
	_save(item)


func _finish_phase(item: Sprite2D, site: Dictionary) -> void:
	var state := state_of(item)
	state["phase"] = int(state["phase"]) + 1
	state["work"] = 0.0
	var workers := _workers(item)
	if is_open(item):
		state["hired"] = 0
		for c in workers:
			_dismiss(c)
		(site["bar"] as Node).queue_free()
		site["bar"] = null
		_open_up(item, site)
	else:
		# On to the posts of the next phase.
		for c in workers:
			if c["state"] == "grand" and not ["enter", "ashore", "land"].has(c["step"]):
				_take_post(c, c["sprite"])
	_board.refresh_item(item)
	_save(item)
	_board.report_phase(item, int(state["phase"]))


## Draws the building's children from the back to the front.
static func _sort(item: Sprite2D) -> void:
	for i in range(1, item.get_child_count()):
		var child := item.get_child(i)
		var depth := float(child.get_meta("depth", 0.0))
		var to := i
		while to > 0 and float(item.get_child(to - 1).get_meta("depth", 0.0)) > depth:
			to -= 1
		if to < i:
			item.move_child(child, to)


func set_simplified(on: bool) -> void:
	for site in _sites.values():
		for part in site["band"]:
			(part["sprite"] as Sprite2D).visible = not on
		for part: Sprite2D in site["parts"]:
			part.visible = not on
		if not (site["life"] as Dictionary).is_empty():
			if (site["life"] as Dictionary).has("lava"):
				MergeSummer.show_all(site["life"], not on)
			elif (site["life"] as Dictionary).has("manor"):
				MergeManor.show_all(site["life"], not on)
			elif (site["life"] as Dictionary).has("castle"):
				MergeCastle.show_all(site["life"], not on)
			elif (site["life"] as Dictionary).has("tournament"):
				MergeTournament.show_all(site["life"], not on)
			elif (site["life"] as Dictionary).has("shoppers"):
				MergeDesert.show_all(site["life"], not on)
			else:
				MergeSki.show_all(site["life"], not on)


# --- The board in front of a site --------------------------------------------------------------

static func _bar_size(crew: int) -> Vector2:
	return BAR_SIZE if crew <= Economy.MAX_WORKERS else Vector2(6.0 + float(crew) * BAR_SMALL_LIGHT, BAR_SIZE.y)


func _add_bar(item: Sprite2D, site: Dictionary) -> void:
	var bar := Node2D.new()
	bar.position = item.position + bar_at(_id(item))
	bar.draw.connect(_draw_bar.bind(bar, site, crew_size(_id(item))))
	_board.add_child(bar)  # Over every item, but under the menus.
	site["bar"] = bar


func _refresh_bar(item: Sprite2D, site: Dictionary, workers: Array[Dictionary]) -> void:
	(site["bar"] as Node2D).position = item.position + bar_at(_id(item))
	var state := state_of(item)
	var done := float(state["work"]) / work_for(_id(item), int(state["phase"]))
	var working := workers.filter(func(c: Dictionary) -> bool: return _at_post(c) and float(c["paid"]) > 0.0).size()
	var resting := workers.filter(_at_post).size() - working
	var look := [roundi(done * (_bar_size(crew_size(_id(item))).x - 6.0)), working, resting, int(state["hired"])]
	if look != site["look"]:
		site["look"] = look
		(site["bar"] as Node2D).queue_redraw()


func _draw_bar(bar: Node2D, site: Dictionary, crew: int) -> void:
	if (site["look"] as Array).is_empty():
		return
	var size := _bar_size(crew)
	var step := BAR_LIGHT if crew <= Economy.MAX_WORKERS else BAR_SMALL_LIGHT
	var at := -size * 0.5
	bar.draw_rect(Rect2(at + Vector2(1.0, 0.0), size - Vector2(2.0, 0.0)), Color("#3A2A3E"))
	bar.draw_rect(Rect2(at + Vector2(0.0, 1.0), size - Vector2(0.0, 2.0)), Color("#3A2A3E"))
	bar.draw_rect(Rect2(at + Vector2(3.0, 3.0), Vector2(size.x - 6.0, 4.0)), Color("#6B5670"))
	bar.draw_rect(Rect2(at + Vector2(3.0, 3.0), Vector2(float(site["look"][0]), 4.0)), Color("#FFC93C"))
	# Green: working. Red: waiting for cash. Pale: on its way.
	for i in range(crew):
		var col := Color("#6B5670")
		if i < int(site["look"][1]):
			col = Color("#6FD65A")
		elif i < int(site["look"][1]) + int(site["look"][2]):
			col = Color("#FF6B5E")
		elif i < int(site["look"][3]):
			col = Color("#E8DCC8")
		bar.draw_rect(Rect2(at + Vector2(4.0 + float(i) * step, 9.0), Vector2(step - 2.5 if crew <= Economy.MAX_WORKERS else step - 1.0, 3.0)), col)


# --- Open for business -------------------------------------------------------------------------

func _open_up(item: Sprite2D, site: Dictionary) -> void:
	var info: Dictionary = BUILDINGS[_id(item)]
	for part in ["middle", "front"]:
		if not info.has(part):
			continue
		var s := Sprite2D.new()
		s.texture = _cut(info[part], 1, int(info["blinks"]), 0)
		s.centered = false
		s.offset = -MergeBoard.item_anchor(s.texture)
		s.set_meta("depth", FRONT_DEPTH if part == "front" else 0.0)
		s.set_meta("part", part)
		s.visible = not _board.is_simplify_mode()
		item.add_child(s)
		(site["parts"] as Array).append(s)
	if info.has("ski"):
		site["life"] = MergeSki.open_up(item, not _board.is_simplify_mode())
	if info.has("sea"):
		site["life"] = MergeSummer.open_up(item, not _board.is_simplify_mode())
	if info.has("desert"):
		site["life"] = MergeDesert.open_up(item, not _board.is_simplify_mode())
	if info.has("manor"):
		site["life"] = MergeManor.open_up(item, not _board.is_simplify_mode(), _board.night > 0.5)
	if info.has("castle"):
		site["life"] = MergeCastle.open_up(item, not _board.is_simplify_mode())
	if info.has("tournament"):
		site["life"] = MergeTournament.open_up(item, not _board.is_simplify_mode(), _board.night > 0.5)
	_start_show(item, site, randi() % (info["shows"] as Array).size())


func _start_show(item: Sprite2D, site: Dictionary, show: int) -> void:
	var info: Dictionary = BUILDINGS[_id(item)]
	for part in site["band"]:
		(part["sprite"] as Node).queue_free()
	site["band"] = []
	site["show"] = show
	site["t"] = 0.0
	site["beat"] = -1
	var cats := range(MergeCustomers.VARIANTS)
	cats.shuffle()  # Another line-up every time.
	var line_up: Array = info["shows"][show]["band"].duplicate()
	if info.has("ring"):
		for i in range(int(info["ring"][0])):
			line_up.append([DANCER, 0.0, 0.0])  # _turn_ring puts them in their places.
			if cats.size() < line_up.size():
				cats.append(i % MergeCustomers.VARIANTS)
	for member in line_up:
		var dances := int(member[0]) == DANCER
		var s := Sprite2D.new()
		s.texture = MergeCustomers.FUN if dances else BAND
		s.hframes = MergeCustomers.COLUMNS if dances else BAND_COLUMNS
		s.vframes = MergeCustomers.VARIANTS
		s.centered = false
		s.offset = -(MergeCustomers.FRAME_ANCHOR if dances else BAND_ANCHOR)
		s.flip_h = true  # Towards the audience.
		s.position = _iso(Vector2(member[1], member[2]), float(info["stage_height"]))
		s.set_meta("depth", float(member[1]) + float(member[2]))
		s.visible = not _board.is_simplify_mode()
		s.modulate.a = 0.0
		item.add_child(s)
		s.create_tween().tween_property(s, "modulate:a", 1.0, 0.4)
		(site["band"] as Array).append({"sprite": s, "part": int(member[0]), "cat": cats.pop_back()})
	if info.has("ring"):
		_turn_ring(site, info["ring"])


## The cats that dance round the centre go on a little, hand in paw.
static func _turn_ring(site: Dictionary, ring: Array) -> void:
	for i in range((site["band"] as Array).size()):
		var s: Sprite2D = site["band"][i]["sprite"]
		var at := Vector2.from_angle(TAU * (float(i) / float(ring[0]) + float(site["t"]) / float(ring[3]))) * float(ring[1])
		s.position = _iso(at, float(ring[2])).round()
		s.flip_h = at.x > at.y
		s.set_meta("depth", at.x + at.y)


func _update_open(item: Sprite2D, site: Dictionary, delta: float) -> void:
	var info: Dictionary = BUILDINGS[_id(item)]
	var shows := (info["shows"] as Array).size()
	site["t"] = float(site["t"]) + delta
	if shows > 1 and float(site["t"]) >= Economy.SHOW_TIME:
		_start_show(item, site, (int(site["show"]) + 1 + randi() % (shows - 1)) % shows)
	if info.has("ring"):
		_turn_ring(site, info["ring"])
	if info.has("ski") and not _board.is_simplify_mode():
		MergeSki.update(site["life"], delta)
	if info.has("sea") and not _board.is_simplify_mode():
		MergeSummer.update(site["life"], delta, _board.night > 0.5)
		for node: Sprite2D in site["life"]["nodes"]:
			if node.visible and float(node.get_meta("depth")) > -FRONT_DEPTH:
				hide_behind(item, node)
	if info.has("desert") and not _board.is_simplify_mode():
		MergeDesert.update(site["life"], delta)
		for node: Sprite2D in site["life"]["nodes"]:
			hide_behind(item, node)
	if info.has("manor") and not _board.is_simplify_mode():
		MergeManor.update(site["life"], delta, _board.night > 0.5)
		for node: Sprite2D in site["life"]["nodes"]:
			if node.visible:
				hide_behind(item, node)
	if info.has("castle") and not _board.is_simplify_mode():
		MergeCastle.update(site["life"], delta)
		for node: Sprite2D in site["life"]["solid"]:
			hide_behind(item, node)
	if info.has("tournament") and not _board.is_simplify_mode():
		MergeTournament.update(site["life"], delta, _board.night > 0.5)
		for node: Sprite2D in site["life"]["moving"]:
			if node.visible:
				hide_behind(item, node)
	var beat := int(float(site["t"]) / SHOW_BEAT)
	var blinks := int(info["blinks"])
	if beat != int(site["beat"]):
		site["beat"] = beat
		_board.set_item_frame(item, int(site["show"]) + shows * (beat % blinks))
		for part: Sprite2D in site["parts"]:
			part.texture = _cut(info[part.get_meta("part")], 1, blinks, beat % blinks)
		for part in site["band"]:
			var s: Sprite2D = part["sprite"]
			if int(part["part"]) == DANCER:
				s.frame = int(part["cat"]) * MergeCustomers.COLUMNS + MergeCustomers.DANCE + (beat + int(part["cat"])) % 4
			else:
				s.frame = int(part["cat"]) * BAND_COLUMNS + int(part["part"]) * 2 + (beat + int(part["part"])) % 2
	# It draws a crowd of its own, on top of the shops' customers.
	site["crowd"] = float(site["crowd"]) - delta * (1.0 + _board.cat_tree_bonus(_board.anchor_of(item)))
	if float(site["crowd"]) <= 0.0:
		site["crowd"] = Economy.FESTIVAL_VISITOR_EVERY * randf_range(0.8, 1.2)
		if item.z_index == 0 and site["reach"]:
			_send_visitor(item)


# --- Cats --------------------------------------------------------------------------------------

func _send_worker(item: Sprite2D) -> void:
	for post in range(crew_size(_id(item))):
		if not _cats._is_taken(item, post):
			var c := _cats.send_cat(item, post)
			c["worker"] = true
			c["paid"] = 0.0
			return


## Sends a cat from a bush to see the show. Returns false if there's no bush or no room.
func _send_visitor(item: Sprite2D) -> bool:
	if _cats._bushes().is_empty():
		return false
	var full: Dictionary = _cats._taken_seats().get(item, {})
	var free := spots_now(_id(item)).filter(func(i: int) -> bool: return not full.has(i))
	if free.is_empty():
		return false
	_cats.send_cat(item, free.pick_random())
	return true


## The visitors' spots that are in use at this time of day.
func spots_now(item_id: int) -> Array:
	var info: Dictionary = BUILDINGS[item_id]
	var shut: Array = info.get("by_day" if _board.night > 0.5 else "by_night", [])
	return range((info["spots"] as Array).size()).filter(func(i: int) -> bool: return not shut.has(i))


func _dismiss(c: Dictionary) -> void:
	if c["state"] == "grand" and ["ashore", "land"].has(c["step"]):
		_swim_off(c, -1)
	elif c["state"] == "grand" and c["step"] != "enter":
		_step_to(c, "out")
	elif c["state"] == "hop_out":
		c["worker_gone"] = true  # Lands first, then turns round.
		c["worker"] = false
	else:
		_cats._leave(c, (c["sprite"] as Sprite2D).position)


static func _step_to(c: Dictionary, step: String) -> void:
	c["step"] = step
	c["t"] = 0.0


## Where a cat goes in and out, seen from the building's centre: the gate, or if there's no land in
## front of it, the spot along the edges nearest to the cat's home.
func entrance(c: Dictionary) -> Vector2:
	var item: Sprite2D = c["item"]
	if c.has("entry") and (c["entry_for"] as Vector2).is_equal_approx(item.position):
		return c["entry"]
	var gate := _iso(BUILDINGS[_id(item)]["gate"])
	c["entry"] = gate
	c["entry_for"] = item.position
	c["by_gate"] = true
	if _is_at_sea(item):
		return _nearest_beach(c, item)
	if _can_stand(_board.local_to_cell(item.position + gate)):
		return gate
	var anchor := _board.anchor_of(item)
	var d := MergeBoard.item_dims(_id(item))
	var home: Vector2 = c["home"]
	var best := INF
	for i in range(d.x + d.y):
		var along := Vector2i(i, 0) if i < d.x else Vector2i(0, i - d.x)
		var across := Vector2i(0, d.y) if i < d.x else Vector2i(d.x, 0)
		var back := Vector2i(0, -1) if i < d.x else Vector2i(-1, 0)
		for cell in [anchor + along + across, anchor + along + back]:
			var at := _board.cell_to_local(cell)
			if _can_stand(cell) and at.distance_to(home) < best:
				best = at.distance_to(home)
				c["entry"] = at - item.position
				c["by_gate"] = false
	return c["entry"]


## The same for a building at sea: the nearest place a cat can swim ashore from, if the island goes on that far.
func _nearest_beach(c: Dictionary, item: Sprite2D) -> Vector2:
	var least := INF
	for i in range(MergeSummer.GATES.size()):
		var gate := _iso(MergeSummer.GATES[i][0])
		var far := (item.position + gate).distance_to(c["home"])
		if far < least and _board.has_cell(_board.local_to_cell(item.position + gate)):
			least = far
			c["entry"] = gate
			c["beach"] = i
	if least < INF:
		return c["entry"]
	# No water of its own on that side: from the edge of the footprint.
	c["beach"] = 0
	return c["entry"]


func _can_stand(cell: Vector2i) -> bool:
	return _board.has_cell(cell) and not _board.is_water(cell)


## A cat has walked up to the entrance: from here on this script moves it.
func arrive(c: Dictionary, s: Sprite2D) -> void:
	c["state"] = "grand"
	c["idle"] = randi()
	c["speed"] = 1.0
	_step_to(c, "enter")
	if _is_at_sea(c["item"]):
		_go_ashore(c, s)
		return
	if c.get("worker", false) or not c["by_gate"]:
		return
	_go_in(c, s)  # Straight through the gate.
	s.modulate.a = 1.0


## The cat becomes part of the building, so it moves (and disappears) along with it.
func _go_in(c: Dictionary, s: Sprite2D) -> void:
	var item: Sprite2D = c["item"]
	s.get_parent().remove_child(s)
	item.add_child(s)
	if c.get("worker", false):
		_take_post(c, s)
		return
	var info: Dictionary = BUILDINGS[_id(item)]
	var spot: Array = info["spots"][int(c["seat"])]
	s.position = _iso(info["gate"])
	c["speed"] = _board.serve_speed(_board.anchor_of(item))
	c["way"] = [_iso(info["inside"])] + _turns(c) + [_iso(Vector2(spot[0], spot[1]), spot[2])]
	_step_to(c, "walk")


## Swims to the beach, and on to its spot. (Workers only as far as the beach.)
func _go_ashore(c: Dictionary, s: Sprite2D) -> void:
	var item: Sprite2D = c["item"]
	entrance(c)
	s.get_parent().remove_child(s)
	item.add_child(s)
	s.position = c["entry"]
	if not MergeRings.has_ring(c):  # Came over a pier: the island lends it one for the last bit.
		c["ring"] = randi() % MergeRings.KINDS
		c["lent"] = true
	c["way"] = MergeSummer.way_in(int(c["beach"]), -1 if c.get("worker", false) else int(c["seat"]), _spot_place(c))
	if not c.get("worker", false):
		c["speed"] = _board.serve_speed(_board.anchor_of(item))
	_step_to(c, "ashore" if c.get("worker", false) else "walk")


## Back to the water from the end of its way in, then off for home. `seat` -1: from the beach.
func _swim_off(c: Dictionary, seat: int) -> void:
	c["way"] = MergeSummer.way_out(int(c["beach"]), seat, _spot_place(c))
	_step_to(c, "back")


static func _spot_place(c: Dictionary) -> Vector3:
	if c.get("worker", false):
		return Vector3.ZERO
	var spot: Array = BUILDINGS[_id(c["item"])]["spots"][int(c["seat"])]
	return Vector3(spot[0], spot[1], spot[2])


## Lets what stands nearer to the viewer in the building's picture hide a sprite that is part of the building.
static func hide_behind(item: Sprite2D, s: Sprite2D) -> void:
	var info: Dictionary = BUILDINGS[_id(item)]
	var reach := float(info.get("reach", DEPTH_REACH))
	if not is_open(item):
		info = info["phases"][int(state_of(item)["phase"])]
	if not info.has("depth"):
		return
	var map: Texture2D = item.get_meta("depth_map", info["depth"]) if is_open(item) else info["depth"]  # What is played in a stadium changes it.
	if not _depth_materials.has(map):
		var m := ShaderMaterial.new()
		m.shader = DEPTH_SHADER
		m.set_shader_parameter("depth_map", map)
		m.set_shader_parameter("anchor", MergeBoard.item_anchor(map))
		m.set_shader_parameter("reach", reach)
		_depth_materials[map] = m
	if s.material != _depth_materials[map]:
		s.material = _depth_materials[map]
	s.set_instance_shader_parameter("place", Vector3(s.position.x, s.position.y, float(s.get_meta("depth", 0.0))))


## The turns on the way from the gate to a visitor's spot.
static func _turns(c: Dictionary) -> Array:
	if BUILDINGS[_id(c["item"])].has("desert"):
		return MergeDesert.turns(int(c["seat"]))
	if BUILDINGS[_id(c["item"])].has("manor"):
		return MergeManor.turns(int(c["seat"]))
	if BUILDINGS[_id(c["item"])].has("castle"):
		return MergeCastle.turns(int(c["seat"]))
	if BUILDINGS[_id(c["item"])].has("tournament"):
		return MergeTournament.turns(int(c["seat"]))
	var ways: Dictionary = BUILDINGS[_id(c["item"])].get("ways", {})
	return (ways.get(int(c["seat"]), []) as Array).map(func(at: Vector2) -> Vector2: return _iso(at, MergeSki.FLOOR))


func _take_post(c: Dictionary, s: Sprite2D) -> void:
	var item: Sprite2D = c["item"]
	var post := _post(c)
	s.position = _iso(Vector2(post[1], post[2]), post[3])
	s.set_meta("depth", float(post[1]) + float(post[2]) + float(post[3]) * 0.01)
	s.offset = -MergeCustomers.FRAME_ANCHOR
	s.texture = WORKERS
	s.flip_h = post[4]
	s.modulate.a = 0.0
	_step_to(c, "in")
	_show_work(c, s)


func _post(c: Dictionary) -> Array:
	var item: Sprite2D = c["item"]
	return BUILDINGS[_id(item)]["phases"][int(state_of(item)["phase"])]["posts"][int(c["seat"])]


func _show_work(c: Dictionary, s: Sprite2D) -> void:
	var t := float(c["t"])
	var row := int(c["variant"]) * MergeCustomers.COLUMNS
	var post := _post(c)
	if float(c["paid"]) > 0.0 and int(post[0]) == CARRY:
		_carry(c, s, post, t)
	elif float(c["paid"]) > 0.0:
		s.frame = row + int(_post(c)[0]) + (int(t / WORK_BEAT) + int(c["idle"])) % 2
	else:
		s.frame = row + RESTING + (int(t / REST_BEAT) + int(c["idle"])) % 2


## A carrier goes to and fro with its plank.
static func _carry(c: Dictionary, s: Sprite2D, post: Array, t: float) -> void:
	var k := fposmod(t / CARRY_TIME + float(int(c["seat"])) * 0.37, 1.0)
	var way := Vector2.RIGHT if post[5] else Vector2.DOWN
	var at := Vector2(post[1], post[2]) + way * CARRY_FAR * (4.0 * minf(k, 1.0 - k) - 1.0)
	s.position = _iso(at, post[3]).round()
	s.set_meta("depth", at.x + at.y + float(post[3]) * 0.01)
	s.flip_h = (k < 0.5) != bool(post[5])
	s.frame = int(c["variant"]) * MergeCustomers.COLUMNS + CARRY + int(t * MergeCustomers.WALK_FPS * 0.8) % 4


func update_cat(c: Dictionary, s: Sprite2D, delta: float) -> void:
	if not _cats._item_ok(c):
		_cats._leave(c, s.position)
		s.modulate.a = 1.0
		return
	var item: Sprite2D = c["item"]
	_move_cat(c, s, item, delta)
	if c["state"] == "grand" and s.get_parent() == item:
		hide_behind(item, s)


func _move_cat(c: Dictionary, s: Sprite2D, item: Sprite2D, delta: float) -> void:
	var t := float(c["t"])
	if _is_at_sea(item) and ["walk", "back", "ashore", "land"].has(c["step"]):
		_move_at_sea(c, s, item, delta)
		return
	match String(c["step"]):
		"enter":
			s.modulate.a = 1.0 - minf(t / FADE, 1.0)
			if t >= FADE:
				_go_in(c, s)
		"in":
			s.modulate.a = minf(t / FADE, 1.0)
			_show_work(c, s)
			if t >= FADE:
				_step_to(c, "post")
		"post":
			_show_work(c, s)
		"walk", "back":
			s.modulate.a = minf(s.modulate.a + delta / FADE, 1.0)
			var way: Array = c["way"]
			var there := _cats._walk(s, way[0], delta, t)
			s.set_meta("depth", s.position.y + 5.0)
			if there:
				way.pop_front()
				if way.is_empty():
					_step_to(c, "dance" if c["step"] == "walk" else "out")
		"dance":
			_show_dance(c, s, t)
			if t * float(c["speed"]) >= Economy.FESTIVAL_VISIT_TIME:
				_cats._pay(item, int(MergeCustomers.pay_for(_id(item))), item.position + s.position - Vector2(0.0, 18.0))
				if _is_at_sea(item):
					for prop in s.get_children():
						prop.queue_free()
					_swim_off(c, int(c["seat"]))
					return
				var info: Dictionary = BUILDINGS[_id(item)]
				c["way"] = _turns(c)
				c["way"].reverse()
				c["way"].append_array([_iso(info["inside"]), _iso(info["gate"])])
				s.texture = MergeCustomers.SHEET
				_step_to(c, "back")
		"out":
			entrance(c)
			if _is_at_sea(item):  # A worker: it turns up on the beach again.
				s.modulate.a = 1.0 - minf(t / FADE, 1.0)
				if t >= FADE:
					var beach := MergeSummer.way_in(int(c["beach"]), -1)
					s.texture = MergeCustomers.SHEET
					s.frame = int(c["variant"]) * MergeCustomers.COLUMNS + MergeCustomers.STAND
					s.position = beach[-1][0]
					_swim_off(c, -1)
				return
			var fades: bool = c.get("worker", false) or not c["by_gate"]
			s.modulate.a = 1.0 - minf(t / FADE, 1.0) if fades else 1.0
			if t >= FADE or not fades:
				_cats._leave(c, item.position + entrance(c))
				s.create_tween().tween_property(s, "modulate:a", 1.0, FADE)
				if not c.get("worker", false):
					_cats._maybe_rest(c)


## On the way to or from a spot on an island: swimming, then walking.
func _move_at_sea(c: Dictionary, s: Sprite2D, item: Sprite2D, delta: float) -> void:
	var t := float(c["t"])
	if c["step"] == "land":
		s.modulate.a = 1.0 - minf(t / FADE, 1.0)
		if t >= FADE:
			_take_post(c, s)
		return
	s.modulate.a = minf(s.modulate.a + delta / FADE, 1.0)
	var way: Array = c["way"]
	c["afloat"] = way[0][1]
	var there := _cats._walk(s, way[0][0], delta * (MergeRings.SWIM_SPEED if c["afloat"] else 1.0), t)
	s.set_meta("depth", s.position.y + 5.0)
	if not there:
		return
	way.pop_front()
	if not way.is_empty():
		return
	c["afloat"] = false
	if c["step"] == "ashore":
		_step_to(c, "land")
	elif c["step"] == "walk":
		_step_to(c, "dance")
		s.set_meta("depth", MergeSummer.seat_depth(_spot_place(c)))
		if _seat_toasts(c):
			MergeSummer.add_marshmallow(s)
	else:
		if c.has("lent"):
			c.erase("lent")
			c.erase("ring")
		_cats._leave(c, item.position + s.position)
		if not c.get("worker", false):
			_cats._maybe_rest(c)


static func _seat_toasts(c: Dictionary) -> bool:
	return (BUILDINGS[_id(c["item"])]["spots"][int(c["seat"])] as Array).size() > 5


func _show_dance(c: Dictionary, s: Sprite2D, t: float) -> void:
	var spot: Array = BUILDINGS[_id(c["item"])]["spots"][int(c["seat"])]
	var idle := int(c["idle"]) % 100
	var row := int(c["variant"]) * MergeCustomers.COLUMNS
	s.offset = -MergeCustomers.FRAME_ANCHOR
	if BUILDINGS[_id(c["item"])].has("desert") and MergeDesert.shop(c, s, Vector2(spot[0], spot[1]), t * float(c["speed"]) / Economy.FESTIVAL_VISIT_TIME, t):
		return
	if BUILDINGS[_id(c["item"])].has("manor") and MergeManor.visit(c, s, Vector2(spot[0], spot[1]), t * float(c["speed"]) / Economy.FESTIVAL_VISIT_TIME, t):
		return
	if BUILDINGS[_id(c["item"])].has("tournament") and MergeTournament.visit(c, s, Vector2(spot[0], spot[1]), t * float(c["speed"]) / Economy.FESTIVAL_VISIT_TIME, t):
		return
	if BUILDINGS[_id(c["item"])].has("castle"):
		MergeCastle.visit(c, s, spot, t * float(c["speed"]) / Economy.FESTIVAL_VISIT_TIME, t)
		return
	if spot[3]:
		# On a blanket: watching, wagging along, smiling now and then.
		s.flip_h = false
		s.texture = MergeCustomers.ACTIONS
		var poses: Array = MergeCustomers.IDLE_POSES[(idle + int(t / 2.0)) % MergeCustomers.IDLE_POSES.size()]
		var step := int(fmod(t, 2.0) / MergeCustomers.IDLE_STEP)
		s.frame = row + (int(poses[step]) if step < poses.size() else MergeCustomers.SMILE)
		return
	if spot.size() > 5:
		s.flip_h = spot[4]
		MergeSummer.toast(s, int(c["variant"]), t, idle)
		return
	if spot.size() > 4:
		# At a counter: looking over the goods, shifting its paws now and then.
		s.flip_h = spot[4]
		s.texture = MergeCustomers.SHEET
		s.frame = row + MergeCustomers.WALK_BACK + (1 if fmod(t + float(idle), 3.0) < 0.3 else 0)
		return
	s.texture = MergeCustomers.FUN
	s.flip_h = (int(t / 2.4) + idle) % 2 == 1
	s.frame = row + MergeCustomers.DANCE + (int(t / DANCE_BEAT) + idle) % 4
