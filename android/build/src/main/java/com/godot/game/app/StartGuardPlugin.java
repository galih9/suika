package com.godot.game.app;

import android.app.ActivityManager;
import android.app.ApplicationExitInfo;
import android.content.Context;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.os.Build;
import android.util.Log;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.UsedByGodot;

import java.util.Arrays;
import java.util.Collections;
import java.util.List;

/**
 * Gets the game going on phones whose graphics driver crashes. The game draws with OpenGL (see
 * rendering_method.mobile in project.godot). If it crashed while starting, before SceneManager
 * reported that the island is up, the next start uses Vulkan instead, and the phone stays with
 * whichever of the two works. Every version of the game starts over with OpenGL.
 */
public class StartGuardPlugin extends GodotPlugin {

    private static final String TAG = "StartGuardPlugin";
    private static final String PREFS = "start_guard";
    private static final String KEY_VERSION = "version";
    private static final String KEY_VULKAN = "vulkan";
    /** When the start that hasn't been reported as good yet began, or 0. */
    private static final String KEY_STARTING = "starting";
    private static final String KEY_UNFINISHED = "unfinished";
    /** Before Android 11 nothing tells a crash from a player who left, so it has to happen twice. */
    private static final int UNFINISHED_LIMIT = 2;
    private static final int VULKAN_1_1 = 0x401000;

    public StartGuardPlugin(Godot godot) {
        super(godot);
    }

    @Override
    public String getPluginName() {
        return "StartGuardPlugin";
    }

    /** Godot asks for these before it sets up its renderer. */
    @Override
    public List<String> getCommandLineParams(List<String> original) {
        boolean vulkan = false;
        try {
            vulkan = chooseVulkan(getContext());
        } catch (RuntimeException e) {
            Log.w(TAG, "Starting without the guard", e);
        }
        Log.i(TAG, "Drawing with " + (vulkan ? "Vulkan" : "OpenGL"));
        return vulkan
                ? Arrays.asList("--rendering-method", "mobile", "--rendering-driver", "vulkan")
                : Collections.emptyList();
    }

    /** The island is up and has been drawn for a while. */
    @UsedByGodot
    public void startedWell() {
        getContext().getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
                .putLong(KEY_STARTING, 0).putInt(KEY_UNFINISHED, 0).apply();
    }

    private static boolean chooseVulkan(Context context) {
        SharedPreferences prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        boolean vulkan = prefs.getBoolean(KEY_VULKAN, false);
        int unfinished = prefs.getInt(KEY_UNFINISHED, 0);
        long started = prefs.getLong(KEY_STARTING, 0);
        if (prefs.getInt(KEY_VERSION, 0) != BuildConfig.VERSION_CODE) {
            vulkan = false;
            unfinished = 0;
        } else if (started > 0) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                unfinished = crashedSince(context, started) ? UNFINISHED_LIMIT : 0;
            } else {
                unfinished++;
            }
            if (unfinished >= UNFINISHED_LIMIT) {
                vulkan = !vulkan && hasVulkan(context);
                unfinished = 0;
            }
        }
        // commit, not apply: it has to be on the disk before anything can crash.
        prefs.edit()
                .putInt(KEY_VERSION, BuildConfig.VERSION_CODE)
                .putBoolean(KEY_VULKAN, vulkan)
                .putInt(KEY_UNFINISHED, unfinished)
                .putLong(KEY_STARTING, System.currentTimeMillis())
                .commit();
        return vulkan;
    }

    private static boolean crashedSince(Context context, long started) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
            return false;
        }
        ActivityManager manager = (ActivityManager) context.getSystemService(Context.ACTIVITY_SERVICE);
        for (ApplicationExitInfo exit : manager.getHistoricalProcessExitReasons(null, 0, 5)) {
            // Services such as ads can have processes of their own.
            if (exit.getTimestamp() < started || !context.getPackageName().equals(exit.getProcessName())) {
                continue;
            }
            int reason = exit.getReason();
            if (reason == ApplicationExitInfo.REASON_CRASH_NATIVE || reason == ApplicationExitInfo.REASON_CRASH) {
                return true;
            }
        }
        return false;
    }

    private static boolean hasVulkan(Context context) {
        return context.getPackageManager()
                .hasSystemFeature(PackageManager.FEATURE_VULKAN_HARDWARE_VERSION, VULKAN_1_1);
    }
}
