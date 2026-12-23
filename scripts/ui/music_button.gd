class_name MusicButton
extends Button

## Switches the music (island theme and mini-game loops) on or off. The sound effects have their
## own Sound button. Every one of these follows the setting, wherever it was changed.

const LABEL_SIZE := 24

## True: only a square note icon, for the top row of a mini-game. False: icon and text.
var icon_only := false


static func make_icon() -> MusicButton:
	var btn := MusicButton.new()
	btn.icon_only = true
	btn.custom_minimum_size = Vector2(76.0, 76.0)
	return btn


func _ready() -> void:
	focus_mode = Control.FOCUS_NONE
	if icon_only:
		UITheme.style_chunky_button(self, UITheme.CARD_WHITE, UITheme.CARD_SHADOW, UITheme.TEXT_DARK, 20, 29, false)
	else:
		UITheme.style_secondary_button(self, 26, LABEL_SIZE)
	pressed.connect(_on_pressed)
	SaveManager.music_enabled_changed.connect(_on_music_enabled_changed)
	Loc.language_changed.connect(_on_language_changed)
	refresh()


func _exit_tree() -> void:
	if SaveManager.music_enabled_changed.is_connected(_on_music_enabled_changed):
		SaveManager.music_enabled_changed.disconnect(_on_music_enabled_changed)
	if Loc.language_changed.is_connected(_on_language_changed):
		Loc.language_changed.disconnect(_on_language_changed)


func refresh() -> void:
	var on := SaveManager.is_music_enabled()
	var icon_name := "music" if on else "music_off"
	var tint := UITheme.TEXT_DARK if on else UITheme.TEXT_MUTED
	if icon_only:
		UITheme.set_button_icon(self, icon_name, 36.0, tint)
	else:
		UITheme.set_button_content(self, icon_name, Loc.t("game.music_on") if on else Loc.t("game.music_off"), LABEL_SIZE, tint, Color(0, 0, 0, 0), 28.0)


func _on_pressed() -> void:
	SaveManager.set_music_enabled(not SaveManager.is_music_enabled())
	AudioManager.play_click()


func _on_music_enabled_changed(_enabled: bool) -> void:
	refresh()


func _on_language_changed(_code: String) -> void:
	refresh()
