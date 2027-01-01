class_name BuildingBook
extends RefCounted

## Which buildings the collection book (see BookModal) has a picture of, and which of them the player has built.
## Every level of a building has a picture of its own. One counts from the moment it stands on the island,
## bought or merged, and for good, whatever happens to it later (SaveManager keeps them). A grand building
## counts once it's finished, which is when it earns its certificate (see Certificates).
## New buildings come in by themselves, from the shop's groups (see Economy.STORE_TABS).

const SECTIONS: Array[String] = ["store.group_merge", "store.group_shops", "store.group_grand"]

static var _sections: Array = []
static var _all := {}


## The item ids in the book, for each of SECTIONS: a list of lines, each from its first level to its last.
static func sections() -> Array:
	if _sections.is_empty():
		var groups: Array = Economy.STORE_TABS[0]["groups"]
		for i in range(SECTIONS.size()):
			var firsts: Array = (groups[i]["items"] as Array).duplicate()
			if i == 1:
				firsts.append(MergeBoard.BOAT_SHOP)
			var lines: Array = firsts.map(func(id: int) -> Array: return MergeBoard.LINES[MergeBoard.line_of(id)])
			if i == 0:
				lines.append((MergeBoard.LINES[MergeBoard.line_of(MergeBoard.RUBY_MINE)] as Array).filter(MergeBoard.is_mine))
			_sections.append(lines)
			for line: Array in lines:
				for id: int in line:
					_all[id] = true
	return _sections


static func is_building(item_id: int) -> bool:
	if _all.is_empty():
		sections()
	return _all.has(item_id)


static func all() -> Array:
	sections()
	return _all.keys()


static func total() -> int:
	return all().size()


static func has(item_id: int) -> bool:
	return Certificates.has(item_id) if MergeBoard.is_grand(item_id) else SaveManager.was_built(item_id)


static func built_count() -> int:
	return all().filter(has).size()


## For a save from before there was a book: what stands on the island or was put away must have been built, and
## so must the levels below it. `bought` are the first items of the lines the player has bought from.
static func from_owned(owned: Array, bought: Array) -> Array[int]:
	var out: Array[int] = []
	for item_id in owned + bought:
		if not is_building(int(item_id)):
			continue
		for id: int in MergeBoard.LINES[MergeBoard.line_of(int(item_id))]:
			if is_building(id) and not out.has(id):
				out.append(id)
			if id == int(item_id):
				break
	return out


## How to get a building, in words.
static func describe(item_id: int) -> String:
	if has(item_id):
		return Loc.t("book.built")
	if not Levels.is_open(item_id) and not MergeBoard.is_mine(item_id):
		return Loc.t("level.opens_at", [Levels.level_for(item_id)])
	if MergeBoard.is_grand(item_id) and SaveManager.get_merge_items().values().has(item_id):
		return Loc.t("book.finish")
	var tier := MergeBoard.tier_of(item_id)
	if tier > 0:
		var below := int((MergeBoard.LINES[MergeBoard.line_of(item_id)] as Array)[tier - 1])
		return Loc.t("book.merge_two", [Loc.t(MergeBoard.item_name_key(below))])
	return Loc.t("book.buy")
