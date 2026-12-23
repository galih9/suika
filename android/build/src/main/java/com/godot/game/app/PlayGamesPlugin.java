package com.godot.game.app;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.util.Log;

import com.google.android.gms.games.PlayGames;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;

import java.util.HashSet;
import java.util.Set;

/**
 * Godot Android plugin bridging Google Play Games Services (PGS v2) sign-in
 * and leaderboards to GDScript via PlayGamesManager.
 */
public class PlayGamesPlugin extends GodotPlugin {

    private static final String TAG = "PlayGamesPlugin";
    private static final int RC_LEADERBOARD_UI = 9004;

    private static final SignalInfo SIGN_IN_RESULT_SIGNAL =
            new SignalInfo("sign_in_result", Boolean.class, String.class);
    private static final SignalInfo SCORE_SUBMITTED_SIGNAL =
            new SignalInfo("score_submitted", String.class, Long.class, Boolean.class, String.class);
    private static final SignalInfo LEADERBOARD_ERROR_SIGNAL =
            new SignalInfo("leaderboard_error", String.class);

    public PlayGamesPlugin(Godot godot) {
        super(godot);
    }

    @Override
    public String getPluginName() {
        return "PlayGamesPlugin";
    }

    @Override
    public Set<SignalInfo> getPluginSignals() {
        Set<SignalInfo> signals = new HashSet<>();
        signals.add(SIGN_IN_RESULT_SIGNAL);
        signals.add(SCORE_SUBMITTED_SIGNAL);
        signals.add(LEADERBOARD_ERROR_SIGNAL);
        return signals;
    }

    @UsedByGodot
    public boolean isConfigured() {
        Context ctx = getActivity() != null ? getActivity() : getContext();
        if (ctx == null) {
            return false;
        }
        try {
            String projectId = ctx.getString(R.string.game_services_project_id).trim();
            return !projectId.isEmpty() && projectId.matches("\\d+");
        } catch (Exception e) {
            Log.w(TAG, "Failed to read game_services_project_id", e);
            return false;
        }
    }

    @UsedByGodot
    public void checkSignIn() {
        runOnUiThread(() -> {
            if (!isConfigured()) {
                emitSignal(SIGN_IN_RESULT_SIGNAL, Boolean.FALSE, "not_configured");
                return;
            }
            Activity activity = getActivity();
            if (activity == null) {
                emitSignal(SIGN_IN_RESULT_SIGNAL, Boolean.FALSE, "");
                return;
            }
            PlayGames.getGamesSignInClient(activity)
                    .isAuthenticated()
                    .addOnCompleteListener(activity, task -> {
                        boolean authenticated = task.isSuccessful()
                                && task.getResult() != null
                                && task.getResult().isAuthenticated();
                        if (!task.isSuccessful() && task.getException() != null) {
                            Log.w(TAG, "Silent PGS authentication check failed", task.getException());
                        }
                        emitSignal(SIGN_IN_RESULT_SIGNAL, Boolean.valueOf(authenticated), "");
                    });
        });
    }

    @UsedByGodot
    public void signIn() {
        runOnUiThread(() -> {
            if (!isConfigured()) {
                emitSignal(SIGN_IN_RESULT_SIGNAL, Boolean.FALSE, "not_configured");
                return;
            }
            Activity activity = getActivity();
            if (activity == null) {
                emitSignal(SIGN_IN_RESULT_SIGNAL, Boolean.FALSE, "sign_in_failed");
                return;
            }
            PlayGames.getGamesSignInClient(activity)
                    .signIn()
                    .addOnCompleteListener(activity, task -> {
                        boolean authenticated = task.isSuccessful()
                                && task.getResult() != null
                                && task.getResult().isAuthenticated();
                        if (authenticated) {
                            emitSignal(SIGN_IN_RESULT_SIGNAL, Boolean.TRUE, "");
                        } else {
                            if (task.getException() != null) {
                                Log.w(TAG, "PGS sign-in failed", task.getException());
                            }
                            emitSignal(SIGN_IN_RESULT_SIGNAL, Boolean.FALSE, "sign_in_failed");
                        }
                    });
        });
    }

    @UsedByGodot
    public void submitScore(final String leaderboardId, final long score) {
        final String safeId = leaderboardId == null ? "" : leaderboardId.trim();
        runOnUiThread(() -> {
            if (!isConfigured() || safeId.isEmpty()) {
                emitSignal(SCORE_SUBMITTED_SIGNAL, safeId, Long.valueOf(score), Boolean.FALSE, "not_configured");
                return;
            }
            if (score <= 0) {
                emitSignal(SCORE_SUBMITTED_SIGNAL, safeId, Long.valueOf(score), Boolean.FALSE, "no_score");
                return;
            }
            Activity activity = getActivity();
            if (activity == null) {
                emitSignal(SCORE_SUBMITTED_SIGNAL, safeId, Long.valueOf(score), Boolean.FALSE, "submit_failed");
                return;
            }
            PlayGames.getLeaderboardsClient(activity)
                    .submitScoreImmediate(safeId, score)
                    .addOnSuccessListener(activity, submissionData ->
                            emitSignal(SCORE_SUBMITTED_SIGNAL, safeId, Long.valueOf(score), Boolean.TRUE, ""))
                    .addOnFailureListener(activity, e -> {
                        Log.w(TAG, "Failed to submit score to " + safeId, e);
                        emitSignal(SCORE_SUBMITTED_SIGNAL, safeId, Long.valueOf(score), Boolean.FALSE, "submit_failed");
                    });
        });
    }

    @UsedByGodot
    public void showLeaderboard(final String leaderboardId) {
        final String safeId = leaderboardId == null ? "" : leaderboardId.trim();
        runOnUiThread(() -> {
            if (!isConfigured() || safeId.isEmpty()) {
                emitSignal(LEADERBOARD_ERROR_SIGNAL, "not_configured");
                return;
            }
            Activity activity = getActivity();
            if (activity == null) {
                emitSignal(LEADERBOARD_ERROR_SIGNAL, "open_failed");
                return;
            }
            PlayGames.getLeaderboardsClient(activity)
                    .getLeaderboardIntent(safeId)
                    .addOnSuccessListener(activity, intent -> launchLeaderboardIntent(activity, intent))
                    .addOnFailureListener(activity, e -> {
                        Log.w(TAG, "Failed to get leaderboard intent for " + safeId, e);
                        emitSignal(LEADERBOARD_ERROR_SIGNAL, "open_failed");
                    });
        });
    }

    @UsedByGodot
    public void showAllLeaderboards() {
        runOnUiThread(() -> {
            if (!isConfigured()) {
                emitSignal(LEADERBOARD_ERROR_SIGNAL, "not_configured");
                return;
            }
            Activity activity = getActivity();
            if (activity == null) {
                emitSignal(LEADERBOARD_ERROR_SIGNAL, "open_failed");
                return;
            }
            PlayGames.getLeaderboardsClient(activity)
                    .getAllLeaderboardsIntent()
                    .addOnSuccessListener(activity, intent -> launchLeaderboardIntent(activity, intent))
                    .addOnFailureListener(activity, e -> {
                        Log.w(TAG, "Failed to get all leaderboards intent", e);
                        emitSignal(LEADERBOARD_ERROR_SIGNAL, "open_failed");
                    });
        });
    }

    private void launchLeaderboardIntent(Activity activity, Intent intent) {
        if (activity == null || activity.isFinishing() || activity.isDestroyed() || intent == null) {
            emitSignal(LEADERBOARD_ERROR_SIGNAL, "open_failed");
            return;
        }
        try {
            activity.startActivityForResult(intent, RC_LEADERBOARD_UI);
        } catch (Exception e) {
            Log.w(TAG, "Failed to start leaderboard activity", e);
            emitSignal(LEADERBOARD_ERROR_SIGNAL, "open_failed");
        }
    }
}
