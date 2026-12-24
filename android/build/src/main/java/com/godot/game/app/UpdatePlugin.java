package com.godot.game.app;

import android.app.Activity;
import android.util.Log;
import android.view.View;

import com.google.android.play.core.appupdate.AppUpdateInfo;
import com.google.android.play.core.appupdate.AppUpdateManager;
import com.google.android.play.core.appupdate.AppUpdateManagerFactory;
import com.google.android.play.core.appupdate.AppUpdateOptions;
import com.google.android.play.core.install.model.AppUpdateType;
import com.google.android.play.core.install.model.UpdateAvailability;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;

/**
 * Asks Google Play for a newer version of the game each time it is started, and shows Google's own
 * update screen if there is one. The player can close that screen and play on: it isn't shown again
 * until the next start. Without a connection, or if the game didn't come from Google Play, nothing
 * happens.
 */
public class UpdatePlugin extends GodotPlugin {

    private static final String TAG = "UpdatePlugin";

    public UpdatePlugin(Godot godot) {
        super(godot);
    }

    @Override
    public String getPluginName() {
        return "UpdatePlugin";
    }

    @Override
    public View onMainCreate(Activity activity) {
        try {
            AppUpdateManager manager = AppUpdateManagerFactory.create(activity.getApplicationContext());
            manager.getAppUpdateInfo()
                    .addOnSuccessListener(info -> offer(manager, info, activity))
                    .addOnFailureListener(e -> Log.i(TAG, "No update check: " + e.getMessage()));
        } catch (Exception e) {
            Log.w(TAG, "Update check failed", e);
        }
        return null;
    }

    private void offer(AppUpdateManager manager, AppUpdateInfo info, Activity activity) {
        int state = info.updateAvailability();
        // In progress: an update that was started before and hasn't been finished.
        boolean wanted = state == UpdateAvailability.UPDATE_AVAILABLE
                || state == UpdateAvailability.DEVELOPER_TRIGGERED_UPDATE_IN_PROGRESS;
        if (!wanted || !info.isUpdateTypeAllowed(AppUpdateType.IMMEDIATE)
                || activity.isFinishing() || activity.isDestroyed()) {
            return;
        }
        try {
            manager.startUpdateFlow(info, activity, AppUpdateOptions.newBuilder(AppUpdateType.IMMEDIATE).build())
                    .addOnFailureListener(e -> Log.w(TAG, "Update screen failed", e));
        } catch (Exception e) {
            Log.w(TAG, "Update screen failed", e);
        }
    }
}
