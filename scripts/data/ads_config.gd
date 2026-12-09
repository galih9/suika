class_name AdsConfig

## Master switch for all ads (banner + rewarded skin unlocks).
##
## false: no ads are loaded or shown, and every skin is free to use.
##        Also disable the AdMob plugin (Project > Project Settings > Plugins) so the
##        AdMob SDK is left out of the Android build entirely.
## true:  banner + rewarded ads come back, skins unlock by watching a rewarded ad.
##        Re-enable the AdMob plugin and fill in the PROD_* IDs in ad_manager.gd first.
const ENABLED := false
