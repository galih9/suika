class_name AdsConfig

## Master switch for all ads. The top banner (see AdManager) is the only ad in the game.
##
## false: the AdMob SDK is never started, and no ad is loaded or shown. The SDK is still packed into the
##        Android build as long as the AdMob plugin is on.
## true:  the banner comes back. Before a release, fill in PROD_BANNER_ANDROID in ad_manager.gd and the AdMob
##        app ID in the project settings, or players get Google's test ads.
const ENABLED := false
