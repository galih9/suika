package com.godot.game.app;

import com.google.android.gms.games.PlayGamesSdk;

/**
 * Starts Google Play Games Services on top of Godot's own application class.
 */
public class FruityzerApplication extends GodotApplication {
    @Override
    public void onCreate() {
        super.onCreate();
        PlayGamesSdk.initialize(this);
    }
}
