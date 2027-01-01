extends Node

## Central AdMob manager handling Families-compliant top banner ads.
## AdsConfig.ENABLED switches all of it on or off.
## Set USE_TEST_ADS to false and populate PROD_* ad unit IDs before releasing to production.

signal sdk_initialized
signal banner_height_changed(height_pixels: int)

## Release builds use the PROD_* IDs below; debug builds (and any empty PROD_* ID) still fall
## back to Google's test units automatically. Fill in the PROD_* IDs before publishing.
const USE_TEST_ADS := false

const TEST_BANNER_ANDROID := "ca-app-pub-3940256099942544/9214589741"
const TEST_BANNER_IOS := "ca-app-pub-3940256099942544/2934735716"

const PROD_BANNER_ANDROID := ""
const PROD_BANNER_IOS := ""

## Google Play Families policy: the app's target audience includes children, so every ad
## request must be tagged child-directed and limited to G-rated content.
const TAG_CHILD_DIRECTED := true
const MAX_AD_RATING := RequestConfiguration.MAX_AD_CONTENT_RATING_G

const BANNER_RETRY_DELAY := 15.0

var _init_listener: OnInitializationCompleteListener
var _is_initialized: bool = false

var _banner_view: AdView
var _banner_listener: AdListener
var _banner_wanted: bool = false
var _banner_loaded: bool = false
var _banner_visible: bool = false
var _banner_loading: bool = false
var _banner_retry_scheduled: bool = false
var _banner_height_pixels: int = 0
var _banner_is_wide := false
var _simulated_banner_height_px: int = -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not is_ads_runtime_supported():
		return
	_configure_editor_mocks_for_pause()
	_initialize_sdk()
	get_viewport().size_changed.connect(_on_screen_turned)


func _exit_tree() -> void:
	_destroy_banner()


func is_ads_runtime_supported() -> bool:
	if not AdsConfig.ENABLED:
		return false
	if DisplayServer.get_name() == "headless":
		return false
	var os_name := OS.get_name()
	if os_name == "Android" or os_name == "iOS":
		return true
	return OS.has_feature("editor")


func get_banner_ad_unit_id() -> String:
	var is_ios := OS.get_name() == "iOS"
	var prod := PROD_BANNER_IOS if is_ios else PROD_BANNER_ANDROID
	var test := TEST_BANNER_IOS if is_ios else TEST_BANNER_ANDROID
	if USE_TEST_ADS or OS.is_debug_build() or prod.is_empty():
		return test
	return prod


func _configure_editor_mocks_for_pause() -> void:
	if not OS.has_feature("editor") or DisplayServer.get_name() == "headless":
		return
	var mock_factory = load("res://addons/admob/internal/mock/mock_admob_factory.gd")
	if mock_factory == null:
		return
	for plugin_name in ["PoingGodotAdMob", "PoingGodotAdMobAdView"]:
		var mock_node = mock_factory.get_mock_plugin(plugin_name)
		if mock_node is Node:
			(mock_node as Node).process_mode = Node.PROCESS_MODE_ALWAYS


func _initialize_sdk() -> void:
	_init_listener = OnInitializationCompleteListener.new()
	_init_listener.on_initialization_complete = _on_initialization_complete
	MobileAds.set_request_configuration(_build_request_configuration())
	MobileAds.initialize(_init_listener)


func _build_request_configuration() -> RequestConfiguration:
	var config := RequestConfiguration.new()
	if TAG_CHILD_DIRECTED:
		config.tag_for_child_directed_treatment = RequestConfiguration.TagForChildDirectedTreatment.TRUE
		config.tag_for_under_age_of_consent = RequestConfiguration.TagForUnderAgeOfConsent.TRUE
	config.max_ad_content_rating = MAX_AD_RATING
	return config


func _on_initialization_complete(_status: InitializationStatus) -> void:
	_is_initialized = true
	sdk_initialized.emit()
	if _banner_wanted:
		_ensure_banner_loaded()


# --- Banner Ads ------------------------------------------------------------------------------

func show_banner() -> void:
	_banner_wanted = true
	if not is_ads_runtime_supported() or not _is_initialized:
		return
	if _banner_view == null:
		_ensure_banner_loaded()
	elif _banner_loaded:
		_banner_view.show()
		_banner_visible = true
		_refresh_banner_height()


func hide_banner() -> void:
	_banner_wanted = false
	_banner_visible = false
	if _banner_view != null:
		_banner_view.hide()
	_refresh_banner_height()


func _ensure_banner_loaded() -> void:
	if not is_ads_runtime_supported() or not _is_initialized:
		return
	if _banner_loading:
		return
	if _banner_view == null:
		_create_and_load_banner()
	elif not _banner_loaded:
		_banner_loading = true
		_banner_view.load_ad(AdRequest.new())


## The banner is made for the screen's width: turning a tablet needs a new one.
func _on_screen_turned() -> void:
	var wide := WideLayout.is_wide(get_viewport())
	if wide == _banner_is_wide:
		return
	_banner_is_wide = wide
	if _banner_view == null:
		return
	_destroy_banner()
	if _banner_wanted:
		_ensure_banner_loaded()


func _create_and_load_banner() -> void:
	_destroy_banner()
	_banner_is_wide = WideLayout.is_wide(get_viewport())
	var ad_size := AdSize.get_current_orientation_anchored_adaptive_banner_ad_size(AdSize.FULL_WIDTH)
	if ad_size == null or ad_size.height <= 0:
		ad_size = AdSize.BANNER

	_banner_view = AdView.new(get_banner_ad_unit_id(), ad_size, AdPosition.TOP)
	_banner_listener = AdListener.new()
	_banner_listener.on_ad_loaded = _on_banner_loaded
	_banner_listener.on_ad_failed_to_load = _on_banner_failed_to_load
	_banner_listener.on_ad_closed = _on_banner_closed
	_banner_view.ad_listener = _banner_listener

	_banner_loaded = false
	_banner_visible = false
	_banner_loading = true
	_banner_view.hide()
	_banner_view.load_ad(AdRequest.new())


func _on_banner_loaded() -> void:
	_banner_loading = false
	_banner_loaded = true
	if _banner_view == null:
		return
	if _banner_wanted:
		_banner_view.show()
		_banner_visible = true
	else:
		_banner_view.hide()
		_banner_visible = false
	_refresh_banner_height()


func _on_banner_failed_to_load(_error: LoadAdError) -> void:
	_banner_loading = false
	_banner_loaded = false
	_banner_visible = false
	_refresh_banner_height()
	_schedule_banner_retry()


func _on_banner_closed() -> void:
	if _banner_view != null and _banner_view.get_height_in_pixels() <= 0:
		_banner_visible = false
	_refresh_banner_height()


func _schedule_banner_retry() -> void:
	if _banner_retry_scheduled or not is_inside_tree():
		return
	_banner_retry_scheduled = true
	var timer := get_tree().create_timer(BANNER_RETRY_DELAY, true)
	timer.timeout.connect(func() -> void:
		_banner_retry_scheduled = false
		if not is_inside_tree() or not _banner_wanted or _banner_loaded:
			return
		_ensure_banner_loaded()
	)


func _destroy_banner() -> void:
	if _banner_view != null:
		_banner_view.destroy()
		_banner_view = null
	_banner_listener = null
	_banner_loaded = false
	_banner_visible = false
	_banner_loading = false
	_refresh_banner_height()


func _compute_banner_height_pixels() -> int:
	if _simulated_banner_height_px >= 0:
		return _simulated_banner_height_px
	if not _banner_visible or not _banner_loaded or _banner_view == null:
		return 0
	return maxi(_banner_view.get_height_in_pixels(), 0)


func _refresh_banner_height() -> void:
	var next_px := _compute_banner_height_pixels()
	if next_px != _banner_height_pixels:
		_banner_height_pixels = next_px
		banner_height_changed.emit(_banner_height_pixels)


func get_banner_height_pixels() -> int:
	return _compute_banner_height_pixels()


func get_banner_height_in_viewport(vp: Viewport) -> float:
	var px := get_banner_height_pixels()
	if px <= 0:
		return 0.0
	if vp == null:
		return float(px)
	var win_size := DisplayServer.window_get_size()
	if win_size.y <= 0:
		return float(px)
	var vp_height := vp.get_visible_rect().size.y
	if vp_height <= 0.0:
		return float(px)
	return float(px) * (vp_height / float(win_size.y))


# --- Test Helpers ----------------------------------------------------------------------------

func set_simulated_banner_height_pixels(px: int) -> void:
	_simulated_banner_height_px = px
	_refresh_banner_height()
