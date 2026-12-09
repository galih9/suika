class_name GameMode
extends RefCounted

## Defines available game modes and display labels.

enum Mode {
	NORMAL,
	FRENZY,
	SLASH,
	MERGE,
}


static func get_display_name(mode: Mode) -> String:
	match mode:
		Mode.FRENZY:
			return Loc.t("mode.frenzy")
		Mode.SLASH:
			return Loc.t("mode.slash")
		Mode.MERGE:
			return Loc.t("mode.merge")
		_:
			return Loc.t("mode.normal")


static func get_badge_text(mode: Mode) -> String:
	match mode:
		Mode.FRENZY:
			return "FRENZY"
		Mode.SLASH:
			return "SLASH"
		Mode.MERGE:
			return "MERGE"
		_:
			return "NORMAL"
