class_name MergeNight
extends Node2D

## Night on the Merge island: moonlight, pools of light round the lamps and shops, and shadows.
##
## Everything that lights the ground is drawn into one small light map, one map pixel for each pixel
## of the art: moonlight, the shadows it throws (each item's own outline, laid on the ground), then a
## pool for every light, cut off behind whatever stands in its way. That happens only when something on
## the island changes. Each frame just multiplies the ground by the finished map, in one draw, so it
## costs the same with two lamps or two hundred (Godot's own 2D lights stop at about 15 for each thing drawn).
## The items look up the same map, so the side of a building near a lamp is the bright one, and light
## up their own windows and bulbs from the pictures in assets/merge/night/.
##
## To add a light: an entry in LIGHTS, and a picture of what shines (tools/generate_night_assets.gd).

const GROUND_SHADER := preload("res://shaders/night_ground.gdshader")
const ITEM_SHADER := preload("res://shaders/night_item.gdshader")
const POOL_SHADER := preload("res://shaders/night_pool.gdshader")
const SHADOW_SHADER := preload("res://shaders/night_shadow.gdshader")
const HALO_SHADER := preload("res://shaders/night_halo.gdshader")

## What the ground's colours are multiplied by; a light is added to MOONLIGHT. The map holds HALF of it,
## so that lights that overlap don't run out of room.
const HALF := 0.5
const MOONLIGHT := Color(0.32, 0.39, 0.72)
const MOON_SHADOW := Color(0.18, 0.23, 0.5)
## Where the shadow of a pixel one higher up lands: away from the moon, which is up on the left.
const SHADOW_FALL := Vector2(0.62, 0.31)
const WARM := Color(0.72, 0.36, 0.0)
const FIRE := Color(0.72, 0.34, 0.0)
const RED := Color(0.62, 0.2, 0.05)
const COLD := Color(0.04, 0.4, 0.34)
const GREEN := Color(0.16, 0.44, 0.0)
const PALE := Color(0.46, 0.44, 0.24)
const PINK := Color(0.6, 0.26, 0.24)
const LEAK := 0.22  # The share of a light that still gets behind things.

## Each light: "reach" in tiles, "color", "own" (how lit the item is by itself), and "halos": the glows
## in the air, [x, y, radius] in the item's picture. Lamps shine from the middle of their footprint.
## "lift" makes the pools of light in its night picture brighter (0 to 1).
## With "front" the light comes out of the front corner, so it's darker behind the building.
const LIGHTS := {
	3: {"reach": 2.2, "own": 0.45, "halos": [[22, 23, 11]]},
	4: {"reach": 2.2, "own": 0.45, "halos": [[22, 23, 11]]},
	5: {"reach": 2.4, "own": 0.45, "halos": [[16, 23, 12]]},
	6: {"front": true, "reach": 3.0, "own": 0.4, "halos": [[32, 28, 13], [32, 53, 13]]},
	7: {"front": true, "reach": 3.2, "own": 0.42, "halos": [[28, 47, 13], [41, 53, 13], [29, 76, 12]]},
	8: {"front": true, "reach": 3.6, "own": 0.38, "halos": [[10, 88, 13], [48, 92, 17], [32, 64, 12]]},
	16: {"front": true, "reach": 3.0, "own": 0.2, "halos": [[46, 66, 15], [21, 67, 10]]},
	17: {"front": true, "reach": 3.4, "own": 0.2, "halos": [[46, 86, 15], [21, 86, 10], [32, 58, 12]]},
	19: {"front": true, "reach": 1.9, "color": PALE, "own": 0.35, "halos": [[13, 21, 13]]},
	20: {"front": true, "reach": 1.9, "color": PALE, "own": 0.35, "halos": [[13, 21, 13]]},
	21: {"front": true, "reach": 1.9, "color": PALE, "own": 0.35, "halos": [[13, 21, 13]]},
	27: {"reach": 3.0, "own": 0.5, "halos": [[16, 25, 15]]},
	29: {"front": true, "reach": 3.0, "color": FIRE, "own": 0.35, "halos": [[33, 49, 16], [22, 36, 9], [48, 46, 11]]},
	30: {"reach": 1.9, "own": 0.4, "halos": [[23, 19, 10]]},
	31: {"reach": 2.2, "color": PALE, "own": 0.45, "halos": [[23, 25, 16]]},
	32: {"front": true, "reach": 3.0, "own": 0.42, "halos": [[26, 47, 13], [40, 52, 13], [55, 50, 10]]},
	35: {"reach": 2.4, "own": 0.25, "halos": [[20, 24, 14], [34, 30, 15], [48, 24, 14]]},
	36: {"front": true, "reach": 3.4, "own": 0.35, "halos": [[22, 63, 16], [38, 67, 10], [48, 60, 11]]},
	37: {"front": true, "reach": 3.6, "own": 0.4, "halos": [[50, 14, 16], [48, 48, 14], [26, 36, 11], [70, 36, 11]]},
	43: {"reach": 4.2, "color": FIRE, "own": 0.6, "halos": [[32, 36, 16], [32, 34, 9]]},
	50: {"reach": 1.5, "own": 0.3, "halos": [[16, 3, 8]]},
	64: {"front": true, "reach": 2.0, "own": 0.05, "halos": [[20, 42, 12]]},
	75: {"reach": 2.8, "color": RED, "own": 0.2, "halos": [[7, 16, 11], [24, 25, 11]]},
	79: {"front": true, "reach": 2.4, "color": GREEN, "own": 0.0, "halos": [[32, 4, 10], [42, 44, 12], [24, 52, 9]]},
	82: {"front": true, "reach": 3.2, "color": COLD, "own": 0.1, "halos": [[21, 34, 16], [21, 34, 10]]},
	83: {"reach": 2.4, "color": COLD, "own": 0.1, "halos": [[16, 22, 10], [16, 38, 12]]},
	86: {"front": true, "reach": 3.0, "own": 0.3, "halos": [[31, 48, 14]]},
	87: {"front": true, "reach": 6.5, "color": PINK, "own": 0.62, "halos": [[88, 88, 14], [160, 60, 16], [170, 92, 16], [104, 160, 16], [124, 90, 14], [186, 100, 14]]},
	110: {"front": true, "reach": 2.0, "own": 0.35, "halos": [[11, 34, 11]]},
	111: {"front": true, "reach": 3.0, "own": 0.35, "halos": [[21, 65, 12], [44, 64, 12]]},
	112: {"front": true, "reach": 3.4, "own": 0.35, "halos": [[17, 83, 11], [47, 83, 14], [21, 63, 10], [45, 64, 10]]},
	122: {"front": true, "reach": 2.0, "own": 0.35, "halos": [[14, 43, 11], [25, 46, 9]]},
	123: {"front": true, "reach": 2.8, "own": 0.34, "halos": [[46, 62, 11], [54, 62, 11]]},
	124: {"front": true, "reach": 3.8, "own": 0.35, "halos": [[73, 66, 12], [82, 66, 12], [73, 80, 12], [82, 80, 12], [58, 89, 13]]},
	134: {"front": true, "reach": 2.0, "own": 0.35, "halos": [[19, 45, 11]]},
	135: {"front": true, "reach": 2.8, "own": 0.35, "halos": [[27, 65, 12], [48, 69, 10]]},
	136: {"front": true, "reach": 3.8, "own": 0.35, "halos": [[37, 96, 13], [55, 105, 12], [69, 110, 11]]},
	137: {"reach": 2.0, "own": 0.38, "halos": [[26, 44, 10]]},
	138: {"front": true, "reach": 2.8, "own": 0.35, "halos": [[33, 69, 11], [48, 69, 11]]},
	139: {"front": true, "reach": 4.0, "own": 0.36, "color": FIRE, "halos": [[19, 96, 15], [58, 113, 15], [30, 102, 10], [40, 72, 10], [64, 75, 10]]},
	113: {"reach": 2.2, "own": 0.4, "halos": [[10, 10, 11]]},
	114: {"front": true, "reach": 3.0, "own": 0.35, "halos": [[28, 24, 12], [16, 62, 10], [42, 65, 12]]},
	115: {"front": true, "reach": 4.0, "own": 0.38, "halos": [[44, 38, 16], [18, 63, 11], [40, 74, 11], [64, 66, 13], [76, 62, 11], [54, 94, 12], [72, 90, 12], [20, 90, 10]]},
	119: {"reach": 2.2, "own": 0.4, "halos": [[15, 32, 13], [22, 47, 9]]},
	120: {"front": true, "reach": 3.0, "own": 0.35, "halos": [[34, 45, 16], [20, 88, 11], [46, 91, 12]]},
	121: {"front": true, "reach": 4.0, "own": 0.38, "halos": [[48, 60, 20], [24, 97, 10], [45, 108, 10], [76, 98, 10], [57, 108, 10], [26, 125, 11], [72, 127, 12], [59, 134, 11]]},
	116: {"reach": 2.2, "color": PINK, "own": 0.4, "halos": [[16, 8, 11], [16, 38, 14]]},
	117: {"front": true, "reach": 3.2, "color": PINK, "own": 0.38, "halos": [[33, 27, 15], [29, 61, 13], [22, 74, 16]]},
	118: {"front": true, "reach": 4.2, "color": PINK, "own": 0.4, "halos": [[51, 49, 20], [36, 90, 14], [67, 89, 13], [38, 111, 16], [29, 126, 18]]},
	131: {"front": true, "reach": 2.0, "own": 0.38, "halos": [[13, 27, 11]]},
	132: {"front": true, "reach": 3.0, "own": 0.36, "halos": [[20, 67, 12], [28, 70, 9], [48, 68, 11]]},
	133: {"front": true, "reach": 4.0, "own": 0.36, "halos": [[29, 105, 14], [40, 108, 11], [52, 118, 12], [78, 107, 13], [28, 87, 9], [46, 96, 9], [62, 95, 10], [77, 88, 10]]},
	125: {"reach": 2.0, "own": 0.38, "halos": [[16, 31, 12]]},
	126: {"front": true, "reach": 3.0, "own": 0.35, "halos": [[37, 40, 16], [33, 73, 12], [49, 77, 11]]},
	127: {"front": true, "reach": 4.0, "own": 0.36, "halos": [[52, 54, 23], [38, 113, 12], [50, 119, 12], [76, 116, 11], [64, 122, 11]]},
	128: {"front": true, "reach": 2.0, "own": 0.35, "halos": [[16, 24, 13]]},
	129: {"front": true, "reach": 3.0, "own": 0.35, "halos": [[36, 45, 17], [32, 76, 10], [47, 78, 11]]},
	130: {"front": true, "reach": 3.8, "own": 0.35, "halos": [[46, 69, 15], [47, 102, 14], [63, 111, 9]]},
	140: {"front": true, "reach": 2.0, "own": 0.36, "halos": [[11, 39, 11]]},
	141: {"front": true, "reach": 3.0, "own": 0.35, "halos": [[22, 73, 14], [33, 65, 12], [50, 78, 8]]},
	142: {"front": true, "reach": 4.0, "own": 0.36, "halos": [[30, 96, 16], [36, 116, 14], [51, 59, 13], [51, 101, 12], [68, 124, 12], [78, 117, 8]]},
	143: {"reach": 2.0, "own": 0.38, "halos": [[17, 23, 15]]},
	144: {"front": true, "reach": 2.8, "own": 0.36, "halos": [[23, 67, 11], [36, 36, 20]]},
	145: {"front": true, "reach": 3.8, "own": 0.36, "halos": [[37, 78, 11], [47, 83, 11], [57, 88, 11], [72, 87, 11], [54, 48, 20], [80, 130, 9]]},
	146: {"reach": 2.0, "own": 0.42, "halos": [[17, 20, 11]]},
	147: {"front": true, "reach": 2.8, "own": 0.4, "halos": [[20, 59, 10], [34, 66, 10], [35, 27, 12]]},
	148: {"front": true, "reach": 3.8, "own": 0.4, "halos": [[43, 86, 13], [45, 39, 12], [62, 47, 12]]},
	149: {"reach": 2.0, "own": 0.38, "halos": [[19, 26, 14]]},
	150: {"front": true, "reach": 2.8, "own": 0.38, "halos": [[48, 72, 11], [36, 30, 18]]},
	151: {"front": true, "reach": 3.8, "own": 0.38, "halos": [[75, 104, 11], [68, 108, 11], [68, 76, 10], [54, 45, 20]]},
	152: {"reach": 2.4, "own": 0.4, "halos": [[18, 21, 17], [10, 48, 12], [17, 52, 12]]},
	153: {"front": true, "reach": 3.6, "own": 0.38, "halos": [[34, 31, 21], [39, 73, 13], [56, 78, 13], [10, 77, 13]]},
	154: {"front": true, "reach": 4.6, "own": 0.4, "halos": [[50, 55, 29], [21, 117, 13], [53, 133, 13], [65, 127, 13], [80, 120, 13], [13, 127, 13], [79, 137, 13]]},
	155: {"reach": 1.8, "own": 0.3, "halos": [[5, 42, 11]]},
	156: {"front": true, "reach": 2.6, "own": 0.3, "halos": [[10, 70, 13]]},
	157: {"front": true, "reach": 3.4, "own": 0.3, "halos": [[11, 123, 14]]},
	158: {"reach": 2.2, "own": 0.38, "halos": [[12, 45, 13], [16, 24, 11]]},
	159: {"front": true, "reach": 3.2, "own": 0.38, "halos": [[24, 73, 13], [43, 73, 13], [32, 28, 16]]},
	160: {"front": true, "reach": 4.4, "own": 0.4, "halos": [[34, 126, 13], [56, 134, 13], [46, 40, 24], [72, 122, 12]]},
	161: {"front": true, "reach": 2.8, "own": 0.3, "halos": [[35, 65, 12]]},
	162: {"front": true, "reach": 3.4, "own": 0.3, "halos": [[34, 90, 13], [15, 82, 13], [44, 39, 11]]},
	163: {"front": true, "reach": 4.6, "own": 0.36, "halos": [[19, 97, 13], [59, 124, 13], [41, 130, 14], [54, 54, 12], [80, 116, 13]]},
	101: {"cats": 0.85, "reach": 8.0, "own": 0.52, "halos": [[92, 134, 15], [196, 134, 15], [121, 123, 12], [167, 123, 12], [67, 150, 12], [221, 150, 12], [144, 51, 16], [122, 69, 13], [166, 91, 13], [77, 108, 12], [211, 108, 12], [77, 175, 13], [211, 175, 13], [101, 210, 12], [187, 210, 12], [144, 165, 28]]},
	102: {"cats": 0.8, "reach": 10.0, "own": 0.5, "halos": [[22, 270, 16], [47, 271, 15], [84, 221, 13], [84, 263, 30], [186, 272, 15], [206, 282, 15], [228, 281, 15], [252, 269, 15], [196, 259, 11], [339, 230, 14], [308, 253, 16], [240, 103, 16], [162, 142, 14], [200, 189, 14], [128, 223, 14], [164, 266, 14], [157, 330, 22]]},
	104: {"cats": 0.7, "reach": 12.0, "color": FIRE, "own": 0.12, "lift": 0.5, "halos": [[312, 376, 40], [478, 257, 16], [538, 283, 16], [426, 285, 16], [485, 310, 16], [66, 310, 14], [148, 351, 14], [128, 319, 14], [146, 203, 20], [320, 136, 34]]},
	105: {"cats": 0.75, "reach": 15.0, "own": 0.34, "halos": [[201, 365, 15], [281, 405, 15], [113, 321, 15], [471, 429, 15], [551, 389, 15], [659, 335, 15], [739, 295, 15], [21, 275, 15], [365, 447, 15], [67, 287, 13], [184, 346, 13], [154, 331, 13], [328, 420, 13], [500, 404, 13], [664, 324, 18], [227, 345, 16], [297, 380, 16], [302, 223, 16], [400, 24, 24], [198, 157, 16], [602, 157, 16], [310, 360, 34]]},
	106: {"cats": 0.6, "reach": 13.0, "own": 0.2, "halos": [[92, 187, 12], [128, 210, 12], [164, 219, 12], [199, 208, 12], [228, 180, 12], [192, 170, 12], [160, 153, 12], [124, 175, 12], [88, 184, 12], [356, 82, 15], [386, 82, 13], [281, 200, 12], [322, 222, 12], [234, 159, 16], [388, 234, 16], [132, 247, 15], [180, 271, 15], [52, 207, 15], [260, 311, 15], [376, 313, 15], [440, 281, 15], [398, 302, 15], [536, 233, 15], [608, 197, 15]]},
	164: {"cats": 0.5, "reach": 13.0, "color": COLD, "own": 0.16, "halos": [[412, 255, 22], [282, 276, 13], [316, 293, 13], [375, 303, 13], [269, 275, 17], [322, 302, 17], [320, 368, 24], [162, 300, 19], [218, 328, 19], [42, 321, 16], [80, 340, 16], [116, 355, 19], [196, 395, 19], [244, 422, 16], [290, 445, 16], [349, 445, 16], [409, 415, 16], [469, 385, 16], [529, 355, 16], [593, 323, 16], [346, 347, 24]]},
	165: {"cats": 0.75, "reach": 15.0, "own": 0.2, "halos": [[136, 92, 26], [712, 116, 26], [400, 10, 30], [16, 302, 13], [82, 335, 13], [146, 367, 13], [211, 400, 13], [258, 423, 13], [298, 443, 13], [346, 467, 13], [407, 491, 13], [451, 469, 13], [495, 447, 13], [543, 423, 13], [591, 399, 13], [649, 370, 13], [781, 304, 13], [384, 404, 15], [414, 419, 15], [444, 434, 15], [292, 408, 20], [284, 316, 18]]},
	107: {"reach": 1.9, "own": 0.35, "halos": [[19, 19, 11]]},
	108: {"front": true, "reach": 2.8, "own": 0.32, "halos": [[23, 60, 11], [33, 64, 12]]},
	109: {"front": true, "reach": 3.6, "own": 0.32, "halos": [[21, 86, 15], [33, 99, 12], [44, 104, 12]]},
}
## Pictures of what shines, for the ids above.
const GLOW_FILES := {
	3: "juice_1", 4: "juice_2", 5: "juice_3", 6: "juice_4", 7: "juice_5", 8: "juice_6", 16: "dojo_1", 17: "dojo_2",
	19: "vending_1", 20: "vending_2", 21: "vending_3", 27: "lantern", 29: "grill", 30: "fruit_1", 31: "fruit_2", 32: "fruit_3",
	35: "orchard", 36: "bakery", 37: "cafe", 43: "campfire", 50: "fairy_lights", 64: "decor_igloo", 75: "decor_lanterns",
	79: "decor_crypt", 82: "decor_portal", 83: "decor_obelisk", 86: "boat_shop", 87: "festival_3", 110: "cheese_1", 111: "cheese_2", 112: "cheese_3", 122: "farm_1", 123: "farm_2", 124: "farm_3", 134: "ice_cabin_1", 135: "ice_cabin_2", 136: "ice_cabin_3", 137: "coconut_1", 138: "coconut_2", 139: "coconut_3", 113: "record_1", 114: "record_2", 115: "record_3", 119: "guitar_1", 120: "guitar_2", 121: "guitar_3", 116: "studio_1", 117: "studio_2", 118: "studio_3", 131: "ski_shop_1", 132: "ski_shop_2", 133: "ski_shop_3", 125: "bar_1", 126: "bar_2", 127: "bar_3", 128: "ice_shop_1", 129: "ice_shop_2", 130: "ice_shop_3", 140: "booth_1", 141: "booth_2", 142: "booth_3", 143: "tiles_1", 144: "tiles_2", 145: "tiles_3", 146: "camel_1", 147: "camel_2", 148: "camel_3", 149: "museum_1", 150: "museum_2", 151: "museum_3", 152: "lantern_shop_1", 153: "lantern_shop_2", 154: "lantern_shop_3", 155: "maze_1", 156: "maze_2", 157: "maze_3", 158: "pub_1", 159: "pub_2", 160: "pub_3", 161: "mine_1", 162: "mine_2", 163: "mine_3", 101: "harvest_4", 102: "ski_5", 104: "summer_3", 105: "empire_6", 106: "manor_6", 164: "castle_3", 165: "tournament_3",
	107: "dock_1", 108: "dock_2", 109: "dock_3",
}
## Too low or too thin to stand in the way of a light.
const LETS_LIGHT_BY: Array[int] = [14, 18, 23, 24, 43, 45, 46, 47, 48, 50, 85, 95, 96, 97]
const NO_MOON_SHADOW: Array[int] = [14, 18, 47, 85, 87, 101, 102, 104, 105, 106, 164, 165]
## Grand buildings with a picture of what shines on their "middle" and "front" too (see MergeGrand).
const GLOWING_PARTS := {101: {"middle": "harvest_4_pole", "front": "harvest_4_front"}, 102: {"front": "ski_5_front"}}
## Ghost cats that the lanterns of a Lantern Shop draw at night: item id -> how many.
const SHOP_GHOSTS := {MergeBoard.LANTERN_SHOP + 1: 1, MergeBoard.LANTERN_SHOP + 2: 2}
const GHOST_ROUND := 14.0  # Seconds for a round.
const CORNER_OUT := 0.35  # How far in front of the front corner a "front" light sits, in tiles.
const MARGIN := 48.0  # Map pixels round the land.
const MAX_MAP := 2048.0
const CHECK_EVERY := 0.1  # While something is dragged.
const CHECK_SLOWLY := 0.5
const CAT_FLOOR := 0.45  # How much of the night is taken off cats anywhere, so they're easy to see.

var amount := 0.0:
	set(value):
		amount = value
		_apply_amount()
## Extra light on each tile, for the cats: cell -> Color.
var cell_light := {}

var _board: MergeBoard
var _view: SubViewport
var _paper: Node2D  # Moonlight and shadows, then the pools on top.
var _pools: Node2D
var _ground: Sprite2D
var _halos: Node2D
var _materials := {}  # Item id (or -1 for any without a light, or the name of a part's picture) -> ShaderMaterial
var _seen := []
var _cells_seen := -1
var _next_check := 0.0
var _was_dragging := false
var _walls := {}  # Tile -> the outline of what stands there and stops light, in tile coordinates.
var _placed: Array = []  # What stands on the island: [item, id, cell].
var _rect := Rect2()
var _ghost_time := 0.0
var _known := {}  # Pools worked out before: what they depend on -> [outline, lit cells].
static var _white: Texture2D


func setup(board: MergeBoard) -> void:
	_board = board
	_view = SubViewport.new()
	_view.disable_3d = true
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(_view)
	_paper = Node2D.new()
	_paper.material = _new_material(SHADOW_SHADER)
	_paper.draw.connect(_draw_moonlight)
	_view.add_child(_paper)
	_pools = Node2D.new()
	_pools.material = _new_material(POOL_SHADER)
	_pools.draw.connect(_draw_pools)
	_view.add_child(_pools)
	_ground = Sprite2D.new()
	_ground.centered = false
	_ground.material = _new_material(GROUND_SHADER)
	tint_changed()
	(_ground.material as ShaderMaterial).set_shader_parameter("ambient", Vector3(MOONLIGHT.r, MOONLIGHT.g, MOONLIGHT.b))
	add_child(_ground)
	_halos = Node2D.new()
	_halos.material = _new_material(HALO_SHADER)
	_halos.draw.connect(_draw_halos)
	visible = false


## The glows go over the items, so they're a layer of their own.
func get_halo_layer() -> Node2D:
	return _halos


static func _new_material(shader: Shader) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	return m


static func is_light(item: Sprite2D) -> bool:
	var id := int(item.get_meta("level"))
	return LIGHTS.has(id) and (not MergeBoard.is_grand(id) or MergeGrand.is_open(item))


## The light map multiplies ground that has the board's colours already, so it takes all of them off itself.
func tint_changed() -> void:
	if _ground != null:
		var all := _board.modulate
		_ground.modulate = Color(1.0 / all.r, 1.0 / all.g, 1.0 / all.b)


func _apply_amount() -> void:
	visible = amount > 0.0
	_halos.visible = visible
	(_ground.material as ShaderMaterial).set_shader_parameter("night", amount)
	tint_changed()
	for m in _materials.values():
		_tune(m)
	if amount > 0.0:
		if _seen.is_empty():
			refresh()
		_halos.modulate = Color(amount, amount, amount)
	else:
		_seen = []
		for item in _board.get_item_sprites():
			item.material = null
	_light_cats()


func update(delta: float) -> void:
	var dragged := _board.dragged_item()
	if dragged != null:  # The light on it follows along.
		_place(dragged, dragged.position)
	elif _was_dragging:  # Let go: everything gets its place again.
		_seen = []
		_next_check = 0.0
	_was_dragging = dragged != null
	_next_check -= delta
	if _next_check <= 0.0:
		_next_check = CHECK_EVERY if dragged != null else CHECK_SLOWLY
		refresh()
	_float_ghosts(delta)
	_light_cats()


## Something was put down, moved or taken away.
func look_again() -> void:
	_next_check = 0.0


## Looks at what's on the island, and draws the light map again if any of it changed.
func refresh() -> void:
	var placed := _board.placed_items()
	var seen := []
	for entry in placed:
		var item: Sprite2D = entry[0]
		seen.append(item.get_instance_id())
		seen.append(entry[1])
		seen.append(is_light(item))
		if not item.has_meta("frame"):  # Its outline: a phase or the side it faces.
			seen.append(item.texture)
	if seen == _seen and _board.land_version() == _cells_seen:
		return
	_seen = seen
	_placed = []
	for entry in placed:
		_placed.append([entry[0], int(entry[0].get_meta("level")), entry[1]])
	if _board.land_version() != _cells_seen:
		_cells_seen = _board.land_version()
		_measure_land()
	for entry in _placed:
		_dress(entry[0], entry[1], entry[2])
	_find_walls()
	_find_cell_light()
	_paper.queue_redraw()
	_pools.queue_redraw()
	_halos.queue_redraw()
	_view.render_target_update_mode = SubViewport.UPDATE_ONCE


## Gives an item its night material, and tells it where it stands.
func _dress(item: Sprite2D, id: int, cell: Vector2i) -> void:
	var lit := is_light(item)
	var key := id if lit else -1
	if not _materials.has(key):
		var m := _new_material(ITEM_SHADER)
		if lit:
			m.set_shader_parameter("glow_map", load("res://assets/merge/night/%s.png" % GLOW_FILES[id]))
			m.set_shader_parameter("lift", float(LIGHTS[id].get("lift", 0.0)))
		_materials[key] = m
		_tune(m)
	if item.material != _materials[key]:
		item.material = _materials[key]
	_place(item, _board.footprint_center(cell, id))


## Lights a part of an open grand building like the building itself, if there's a picture of what shines
## on it. Returns whether there is.
func dress_part(item: Sprite2D, part: CanvasItem) -> bool:
	var id := int(item.get_meta("level"))
	if not part.has_meta("part") or not GLOWING_PARTS.has(id):
		return false
	var file: String = GLOWING_PARTS[id][part.get_meta("part")]
	if not _materials.has(file):
		var m := _new_material(ITEM_SHADER)
		m.set_shader_parameter("glow_map", load("res://assets/merge/night/%s.png" % file))
		_materials[file] = m
		_tune(m)
	part.self_modulate = Color.WHITE
	part.material = _materials[file] if amount > 0.0 else null
	part.set_instance_shader_parameter("foot", item.get_instance_shader_parameter("foot"))
	return true


## The colour of a building's own band. It stands in the same light as the building or, if the building
## lights up everyone inside, as its visitors.
func band_light(item: Sprite2D) -> Color:
	if not is_light(item):
		return Color.WHITE
	var info: Dictionary = LIGHTS[int(item.get_meta("level"))]
	if info.has("cats") and amount > 0.0:
		return _in_light(Color.BLACK.lerp(WARM, float(info["cats"])))
	return _board.untinted(float(info["own"]))


func _place(item: Sprite2D, at: Vector2) -> void:
	var id := int(item.get_meta("level"))
	var d := MergeBoard.item_dims(id)
	var own := float(LIGHTS[id]["own"]) if is_light(item) else 0.0
	item.set_instance_shader_parameter("foot", Vector4(at.x, at.y, float(d.x + d.y) * 4.0, own))


func _tune(m: ShaderMaterial) -> void:
	m.set_shader_parameter("light_map", _view.get_texture())
	m.set_shader_parameter("map_origin", _rect.position)
	m.set_shader_parameter("map_size", _rect.size.max(Vector2.ONE))
	m.set_shader_parameter("ambient", Vector3(MOONLIGHT.r, MOONLIGHT.g, MOONLIGHT.b))
	var tint := _board.moon_tint()
	m.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
	m.set_shader_parameter("night", amount)


## The land's exact outline, so the night darkens it and not the sky behind it.
func _measure_land() -> void:
	var cells := _board.get_cells()
	var box := Rect2(_board.cell_to_local(cells[0]), Vector2.ZERO)
	for c in cells:
		box = box.expand(_board.cell_to_local(c))
	_rect = Rect2((box.position - Vector2(MARGIN, MARGIN)).floor(), (box.size + Vector2(MARGIN, MARGIN) * 2.0).ceil())
	var tile := MergeBoard.TILE_TEXTURES[0].get_image()
	if tile.is_compressed():
		tile.decompress()
	tile.convert(Image.FORMAT_RGBA8)
	var shape := Image.create(int(_rect.size.x), int(_rect.size.y), false, Image.FORMAT_RGBA8)
	for c in cells:
		shape.blend_rect(tile, Rect2i(Vector2i.ZERO, tile.get_size()), Vector2i(_board.cell_to_local(c) - MergeBoard.TILE_ANCHOR - _rect.position))
	_ground.texture = ImageTexture.create_from_image(shape)
	_ground.position = _rect.position
	# A very big island gets a map with bigger pixels.
	var scale_down := minf(1.0, MAX_MAP / maxf(_rect.size.x, _rect.size.y))
	_view.size = Vector2i((_rect.size * scale_down).ceil())
	var place := Transform2D(0.0, Vector2(_view.size) / _rect.size, 0.0, -_rect.position * Vector2(_view.size) / _rect.size)
	_paper.transform = place
	_pools.transform = place
	(_ground.material as ShaderMaterial).set_shader_parameter("light_map", _view.get_texture())
	for m in _materials.values():
		_tune(m)


## The ghost cats of the Lantern Shops go slowly round them, and are only there at night.
func _float_ghosts(delta: float) -> void:
	_ghost_time += delta
	var shops: Array = []
	for id in SHOP_GHOSTS:
		shops.append_array(_board.items_of(id))
	for item: Sprite2D in shops:
		var many := int(SHOP_GHOSTS[int(item.get_meta("level"))])
		if not item.has_meta("ghosts"):
			if amount <= 0.0:
				continue
			var made: Array[Sprite2D] = []
			for i in range(many):
				var s := Sprite2D.new()
				s.texture = MergeManor.GHOST_CATS
				s.hframes = 4
				s.vframes = 4
				s.centered = false
				s.offset = -MergeManor.GHOST_ANCHOR
				s.set_meta("depth", 0.0)
				item.add_child(s)
				made.append(s)
			item.set_meta("ghosts", made)
		var ghosts: Array[Sprite2D] = item.get_meta("ghosts")
		var out := float(MergeBoard.item_dims(int(item.get_meta("level"))).x) * 4.0 + 7.0
		for i in range(ghosts.size()):
			var s := ghosts[i]
			s.visible = amount > 0.0
			var a := (_ghost_time / GHOST_ROUND + float(i) / ghosts.size()) * TAU
			var at := Vector2(cos(a), sin(a)) * out
			s.position = MergeCustomers._iso(at.x, at.y, 7.0 + 2.5 * sin(a * 3.0 + float(i))).round()
			s.set_meta("depth", at.x + at.y)
			s.show_behind_parent = at.x + at.y < 0.0
			s.flip_h = -sin(a) - cos(a) < 0.0
			s.frame = i * 8 + int(_ghost_time * 4.0 + float(i)) % 4
			s.modulate.a = MergeManor.GHOST_SHOW * amount
			s.self_modulate = _board.untinted(0.7)


# --- The light map -----------------------------------------------------------------------------

func _draw_moonlight() -> void:
	_paper.draw_texture_rect(_white_texture(), _rect, false, MOONLIGHT * HALF)
	for entry in _placed:
		var id: int = entry[1]
		if NO_MOON_SHADOW.has(id):
			continue
		var item: Sprite2D = entry[0]
		_paper.draw_set_transform_matrix(Transform2D(Vector2(1.0, 0.0), -SHADOW_FALL, _board.footprint_center(entry[2], id)))
		_paper.draw_texture(item.texture, item.offset, MOON_SHADOW * HALF)
	_paper.draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_pools() -> void:
	for entry in _placed:
		if not is_light(entry[0]):
			continue
		var id: int = entry[1]
		var light: Dictionary = LIGHTS[id]
		var color: Color = light.get("color", WARM)
		var from := _light_spot(id, entry[2])
		var reach := float(light["reach"])
		_draw_pool(from, reach, _circle(from, reach), color * LEAK)
		_draw_pool(from, reach, _pool_of(id, entry[2])[0], color * (1.0 - LEAK))


func _draw_pool(from: Vector2, reach: float, outline: PackedVector2Array, color: Color) -> void:
	color *= HALF
	color.a = 1.0
	# A fan of triangles round the light.
	var points := PackedVector2Array([_to_board(from)])
	var uvs := PackedVector2Array([Vector2.ZERO])
	var colors := PackedColorArray([color])
	var order := PackedInt32Array()
	for i in range(outline.size()):
		points.append(_to_board(outline[i]))
		uvs.append((outline[i] - from) / reach)
		colors.append(color)
		order.append_array([0, i + 1, (i + 1) % outline.size() + 1])
	RenderingServer.canvas_item_add_triangle_array(_pools.get_canvas_item(), order, points, colors, uvs)


## Tile coordinates (whole numbers are tile centres) to board pixels.
static func _to_board(p: Vector2) -> Vector2:
	return Vector2((p.x - p.y) * MergeBoard.TILE_HALF.x, (p.x + p.y) * MergeBoard.TILE_HALF.y)


## Where the light of an item shines from, in tile coordinates.
static func _light_spot(id: int, cell: Vector2i) -> Vector2:
	var d := Vector2(MergeBoard.item_dims(id))
	if LIGHTS[id].get("front", false):
		return Vector2(cell) + d - Vector2(0.5, 0.5) + Vector2(CORNER_OUT, CORNER_OUT)
	return Vector2(cell) + (d - Vector2.ONE) * 0.5


static func _circle(from: Vector2, reach: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(32):
		out.append(from + Vector2.from_angle(TAU * float(i) / 32.0) * reach)
	return out


func _find_walls() -> void:
	_walls = {}
	for entry in _placed:
		var id: int = entry[1]
		if LETS_LIGHT_BY.has(id):
			continue
		var d := Vector2(MergeBoard.item_dims(id))
		var wall := Rect2(Vector2(entry[2]) - Vector2(0.5, 0.5), d).grow(-0.22 if d == Vector2.ONE else -0.08)
		for c in MergeBoard.footprint(entry[2], id):
			_walls[c] = wall


## The part of a light's circle nothing stands in the way of, and the tiles it lights.
func _pool_of(id: int, cell: Vector2i) -> Array:
	var from := _light_spot(id, cell)
	var reach := float(LIGHTS[id]["reach"])
	var walls: Array[Rect2] = []
	var r := ceili(reach) + 1
	var middle := Vector2i(from.round())
	for y in range(middle.y - r, middle.y + r + 1):
		for x in range(middle.x - r, middle.x + r + 1):
			var wall: Rect2 = _walls.get(Vector2i(x, y), Rect2())
			if wall.has_area() and not wall.has_point(from) and not walls.has(wall):
				walls.append(wall)
	var key := [id, cell, walls]
	if _known.has(key):
		return _known[key]
	if _known.size() > 400:
		_known.clear()
	var angles := PackedFloat32Array()
	for i in range(32):
		angles.append(TAU * float(i) / 32.0 - PI)
	for wall in walls:
		for corner in [wall.position, wall.end, Vector2(wall.position.x, wall.end.y), Vector2(wall.end.x, wall.position.y)]:
			var a := ((corner as Vector2) - from).angle()
			for nudge in [-0.001, 0.001]:
				angles.append(wrapf(a + nudge, -PI, PI))
	angles.sort()
	var outline := PackedVector2Array()
	for a in angles:
		var way := Vector2.from_angle(a)
		outline.append(from + way * _free_way(from, way, reach, walls))
	var cells := {}
	for y in range(middle.y - r, middle.y + r + 1):
		for x in range(middle.x - r, middle.x + r + 1):
			var to := Vector2(x, y) - from
			var far := to.length()
			if far < reach:
				var open := far < 0.01 or _free_way(from, to / far, reach, walls) >= far - 0.6
				var fade := 1.0 - far / reach
				cells[Vector2i(x, y)] = fade * (1.5 - 0.5 * fade) * (1.0 if open else LEAK)
	_known[key] = [outline, cells]
	return _known[key]


## How far light gets in one direction before it meets a wall.
static func _free_way(from: Vector2, way: Vector2, reach: float, walls: Array[Rect2]) -> float:
	var out := reach
	for wall in walls:
		var a := (wall.position - from) / way
		var b := (wall.end - from) / way
		var enters := maxf(minf(a.x, b.x), minf(a.y, b.y))
		if enters >= 0.0 and enters < minf(maxf(a.x, b.x), maxf(a.y, b.y)):
			out = minf(out, enters)
	return out


func _find_cell_light() -> void:
	cell_light = {}
	for entry in _placed:
		if not is_light(entry[0]):
			continue
		var color: Color = LIGHTS[entry[1]].get("color", WARM)
		var cells: Dictionary = _pool_of(entry[1], entry[2])[1]
		for c in cells.keys():
			cell_light[c] = (cell_light.get(c, Color.BLACK) as Color) + color * float(cells[c])


# --- Glows and cats ----------------------------------------------------------------------------

func _draw_halos() -> void:
	for entry in _placed:
		if not is_light(entry[0]):
			continue
		var item: Sprite2D = entry[0]
		var light: Dictionary = LIGHTS[entry[1]]
		var color: Color = light.get("color", WARM)
		var corner := _board.footprint_center(entry[2], entry[1]) + item.offset
		var flip: bool = entry[1] == MergeBoard.BOAT_SHOP and int(item.get_meta("mask", 0)) == 1
		for h in light["halos"]:
			var x := float(h[0]) if not flip else item.texture.get_width() - float(h[0])
			var r := float(h[2])
			color.a = r / 32.0  # The shader needs its size.
			_halos.draw_texture_rect(_white_texture(), Rect2(corner + Vector2(x - r, float(h[1]) - r), Vector2(r, r) * 2.0), false, color)


func _light_cats() -> void:
	for s in _board.get_cat_sprites():
		s.self_modulate = _cat_light(s)
		for prop in s.get_children():
			(prop as CanvasItem).self_modulate = s.self_modulate


func _cat_light(s: Sprite2D) -> Color:
	if amount <= 0.0:
		return Color.WHITE
	var at := s.position
	var parent := s.get_parent() as Node2D
	if parent is Sprite2D:  # Part of a building it's sitting at.
		at = parent.position + s.position
	var light: Color = cell_light.get(_board.local_to_cell(at), Color.BLACK)
	if parent is Sprite2D and parent.has_meta("level") and is_light(parent):  # (Not a boat.) Some buildings light up everyone inside.
		light = light.lerp(WARM, float(LIGHTS[int(parent.get_meta("level"))].get("cats", 0.0)))
	return _in_light(light)


func _in_light(light: Color) -> Color:
	var full := MOONLIGHT.lerp(Color.WHITE, CAT_FLOOR) + light * 0.8
	var tint := _board.moon_tint()
	var out := Color(minf(full.r, 1.0) / tint.r, minf(full.g, 1.0) / tint.g, minf(full.b, 1.0) / tint.b)
	return Color.WHITE.lerp(out, amount)


static func _white_texture() -> Texture2D:
	if _white == null:
		var img := Image.create(2, 2, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		_white = ImageTexture.create_from_image(img)
	return _white
