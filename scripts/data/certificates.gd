class_name Certificates
extends RefCounted

## Finishing a grand building (see MergeGrand) earns its certificate, once: rubies and a few buildings to merge,
## and for good something that makes merging pay off more. SaveManager keeps which ones the player has. They
## stay when the building goes. CertificateModal shows them.

## What a certificate does from then on. "Merged" buildings are those above the first level of their line.
enum Perk {
	PRICE,  # What merges costs this share less in the shop.
	PAY,  # Customers of merged buildings pay this share more.
	SPEED,  # Merged buildings serve their customers this share faster.
	TOP_RUBY,  # A merge into the top level of a building's line leaves this many rubies more.
	RUBY_CHANCE,  # Rubies turn up at merged buildings this share more often.
}
const PERK_KEYS := {Perk.PRICE: "cert.perk_price", Perk.PAY: "cert.perk_pay", Perk.SPEED: "cert.perk_speed", Perk.TOP_RUBY: "cert.perk_top_ruby", Perk.RUBY_CHANCE: "cert.perk_ruby_chance"}

## In the order of medals.png and of the list. "gift": item ids that go to the stash, ready to be merged.
const ALL: Array[Dictionary] = [
	{"building": MergeBoard.FESTIVAL, "perk": Perk.PRICE, "amount": 0.2, "rubies": 5, "gift": [5, 5]},  # 2 Juice Stands
	{"building": MergeBoard.HARVEST, "perk": Perk.PAY, "amount": 0.25, "rubies": 8, "gift": [31, 31]},  # 2 Fruit Counters
	{"building": MergeBoard.SKI_RESORT, "perk": Perk.SPEED, "amount": 0.25, "rubies": 10, "gift": [16, 16]},  # 2 Dojos
	{"building": MergeBoard.SUMMER_ISLAND, "perk": Perk.TOP_RUBY, "amount": 1.0, "rubies": 12, "gift": [6, 6]},  # 2 Juice Corners
	{"building": MergeBoard.HAUNTED_MANOR, "perk": Perk.RUBY_CHANCE, "amount": 1.0, "rubies": 15, "gift": [31, 31, 31, 31]},  # 4 Fruit Counters
	{"building": MergeBoard.ANCIENT_CASTLE, "perk": Perk.SPEED, "amount": 0.5, "rubies": 18, "gift": [16, 16, 16, 16]},  # 4 Dojos
	{"building": MergeBoard.DESERT_EMPIRE, "perk": Perk.PAY, "amount": 0.5, "rubies": 20, "gift": [7, 7]},  # 2 Juice Bars
	{"building": MergeBoard.SUMMER_TOURNAMENT, "perk": Perk.TOP_RUBY, "amount": 1.0, "rubies": 22, "gift": [6, 6, 6, 6]},  # 4 Juice Corners
]

const MEDALS := preload("res://assets/certificates/medals.png")

static var _medals := {}


static func of(building: int) -> Dictionary:
	for c in ALL:
		if c["building"] == building:
			return c
	return {}


static func buildings() -> Array:
	return ALL.map(func(c: Dictionary) -> int: return c["building"])


static func has(building: int) -> bool:
	return SaveManager.get_certificates().has(building)


static func medal(building: int) -> Texture2D:
	if not _medals.has(building):
		var at := AtlasTexture.new()
		at.atlas = MEDALS
		var width := MEDALS.get_width() / float(ALL.size())
		at.region = Rect2(width * buildings().find(building), 0.0, width, MEDALS.get_height())
		_medals[building] = at
	return _medals[building]


## What a certificate does, in words.
static func describe(building: int) -> String:
	var c := of(building)
	var key: String = PERK_KEYS[c["perk"]]
	return Loc.t(key) if c["perk"] in [Perk.TOP_RUBY, Perk.RUBY_CHANCE] else Loc.t(key, [roundi(float(c["amount"]) * 100.0)])


# --- What they do ------------------------------------------------------------------------------

## Everything the player's certificates give of this kind, together.
static func bonus(perk: Perk) -> float:
	var sum := 0.0
	for c in ALL:
		if c["perk"] == perk and has(c["building"]):
			sum += float(c["amount"])
	return sum


static func is_merged(item_id: int) -> bool:
	return MergeBoard.is_small_shop(item_id) and MergeBoard.tier_of(item_id) > 0


## The same, but only for merged buildings.
static func merged_bonus(perk: Perk, item_id: int) -> float:
	return bonus(perk) if is_merged(item_id) else 0.0


## The shop's price for an item that costs `price` without certificates.
static func price_of(item_id: int, price: int) -> int:
	if MergeBoard.is_max_tier(item_id):
		return price  # It doesn't merge.
	return roundi(float(price) * (1.0 - bonus(Perk.PRICE)))


# --- Earning them ------------------------------------------------------------------------------

## Hands out the next certificate the player has earned, with its rubies and its gift, and returns its entry
## in ALL, or {}. Buildings finished before there were certificates count too, on the island or put away.
static func take_next() -> Dictionary:
	for c in ALL:
		var id: int = c["building"]
		if not has(id) and (MergeGrand.any_open(id) or SaveManager.get_put_away_grand().any(func(st: Dictionary) -> bool: return int(st["id"]) == id and int(st["phase"]) >= MergeGrand.phase_count(id))):
			SaveManager.add_certificate(id, c["rubies"], c["gift"])
			return c
	return {}
