package com.godot.game.app;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.drawable.Drawable;
import android.util.Log;

import com.google.android.gms.games.AchievementsClient;
import com.google.android.gms.games.PlayGames;
import com.google.android.gms.games.SnapshotsClient;
import com.google.android.gms.games.achievement.Achievement;
import com.google.android.gms.games.achievement.AchievementBuffer;
import com.google.android.gms.games.snapshot.Snapshot;
import com.google.android.gms.games.snapshot.SnapshotContents;
import com.google.android.gms.games.snapshot.SnapshotMetadataChange;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.HashSet;
import java.util.Set;

/**
 * Godot Android plugin bridging Google Play Games Services (PGS v2) sign-in
 * leaderboards and achievements to GDScript via PlayGamesManager, and Saved Games via CloudSave.
 */
public class PlayGamesPlugin extends GodotPlugin {

    private static final String TAG = "PlayGamesPlugin";
    private static final int RC_LEADERBOARD_UI = 9004;
    /** Never change this: it is where every player's progress is kept. */
    private static final String SAVE_NAME = "fruityzer-progress";
    private static final int MAX_SAVE_BYTES = 3 * 1000 * 1000;
    private static final int COVER_SIZE = 512;

    private static final SignalInfo SIGN_IN_RESULT_SIGNAL =
            new SignalInfo("sign_in_result", Boolean.class, String.class);
    private static final SignalInfo SCORE_SUBMITTED_SIGNAL =
            new SignalInfo("score_submitted", String.class, Long.class, Boolean.class, String.class);
    private static final SignalInfo LEADERBOARD_ERROR_SIGNAL =
            new SignalInfo("leaderboard_error", String.class);
    /** The save in the account, the other version of it if there are two, and whether there are two. */
    private static final SignalInfo CLOUD_LOADED_SIGNAL =
            new SignalInfo("cloud_loaded", String.class, String.class, Boolean.class);
    private static final SignalInfo CLOUD_SAVED_SIGNAL = new SignalInfo("cloud_saved");
    private static final SignalInfo CLOUD_FAILED_SIGNAL =
            new SignalInfo("cloud_failed", String.class);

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
        signals.add(CLOUD_LOADED_SIGNAL);
        signals.add(CLOUD_SAVED_SIGNAL);
        signals.add(CLOUD_FAILED_SIGNAL);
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

    /**
     * The player has done {@code count} of the {@code needed} things for an achievement. Works for
     * both kinds in Play Console: one that counts steps moves along, one that doesn't is unlocked
     * once it is done. Play Games shows its own popup, and sends it later if the phone is offline.
     */
    @UsedByGodot
    public void reportAchievement(final String achievementId, final long count, final long needed) {
        final String safeId = achievementId == null ? "" : achievementId.trim();
        runOnUiThread(() -> {
            Activity activity = getActivity();
            if (activity == null || !isConfigured() || safeId.isEmpty() || count <= 0) {
                return;
            }
            final boolean done = count >= needed;
            AchievementsClient client = PlayGames.getAchievementsClient(activity);
            client.load(false)
                    .addOnSuccessListener(data -> {
                        AchievementBuffer all = data.get();
                        if (all == null) {
                            unlockIfDone(client, safeId, done);
                            return;
                        }
                        try {
                            for (Achievement one : all) {
                                if (!safeId.equals(one.getAchievementId())) {
                                    continue;
                                }
                                if (one.getState() == Achievement.STATE_UNLOCKED) {
                                    return;
                                }
                                if (one.getType() == Achievement.TYPE_INCREMENTAL) {
                                    int total = one.getTotalSteps();
                                    client.setSteps(safeId, done ? total : (int) Math.min(count, total));
                                } else {
                                    unlockIfDone(client, safeId, done);
                                }
                                return;
                            }
                            Log.w(TAG, "Play Games doesn't know the achievement " + safeId);
                        } finally {
                            all.release();
                        }
                    })
                    .addOnFailureListener(e -> {
                        Log.w(TAG, "Failed to load achievements", e);
                        unlockIfDone(client, safeId, done);
                    });
        });
    }

    private static void unlockIfDone(AchievementsClient client, String achievementId, boolean done) {
        if (done) {
            client.unlock(achievementId);
        }
    }

    /** Reads the save in the player's account. Changes nothing. */
    @UsedByGodot
    public void cloudLoad() {
        openSave((client, opened) -> reportSave(client, opened));
    }

    /**
     * Writes the save, but only if the account still holds exactly what the game last saw there:
     * {@code expected} has the SHA-256 of each version found then, separated by commas, with
     * nothing for an empty one. Otherwise what is there now is reported, as in cloudLoad.
     */
    @UsedByGodot
    public void cloudSave(final String data, final String expected, final String description, final long playedMillis) {
        final byte[] bytes = data.getBytes(StandardCharsets.UTF_8);
        if (bytes.length == 0 || bytes.length > MAX_SAVE_BYTES) {
            emitSignal(CLOUD_FAILED_SIGNAL, "bad_size");
            return;
        }
        openSave((client, opened) -> {
            if (!expected.equals(fingerprint(opened))) {
                reportSave(client, opened);
                return;
            }
            SnapshotMetadataChange.Builder change = new SnapshotMetadataChange.Builder()
                    .setDescription(description)
                    .setPlayedTimeMillis(playedMillis);
            Bitmap cover = makeCover();
            if (cover != null) {
                change.setCoverImage(cover);
            }
            if (opened.isConflict()) {
                SnapshotsClient.SnapshotConflict conflict = opened.getConflict();
                SnapshotContents contents = conflict.getResolutionSnapshotContents();
                if (!contents.writeBytes(bytes)) {
                    emitSignal(CLOUD_FAILED_SIGNAL, "write");
                    return;
                }
                client.resolveConflict(conflict.getConflictId(),
                                conflict.getSnapshot().getMetadata().getSnapshotId(), change.build(), contents)
                        .addOnSuccessListener(result -> {
                            try {
                                if (result.isConflict()) {
                                    // Yet another version turned up.
                                    reportSave(client, result);
                                    return;
                                }
                                client.discardAndClose(result.getData());
                                emitSignal(CLOUD_SAVED_SIGNAL);
                            } catch (Exception e) {
                                failSave("resolve", e);
                            }
                        })
                        .addOnFailureListener(e -> failSave("resolve", e));
                return;
            }
            Snapshot snapshot = opened.getData();
            if (!snapshot.getSnapshotContents().writeBytes(bytes)) {
                client.discardAndClose(snapshot);
                emitSignal(CLOUD_FAILED_SIGNAL, "write");
                return;
            }
            client.commitAndClose(snapshot, change.build())
                    .addOnSuccessListener(metadata -> emitSignal(CLOUD_SAVED_SIGNAL))
                    .addOnFailureListener(e -> failSave("commit", e));
        });
    }

    private interface OnSaveOpened {
        void run(SnapshotsClient client, SnapshotsClient.DataOrConflict<Snapshot> opened) throws IOException;
    }

    /**
     * Two versions of the save are never settled by Play Games itself, so the game can ask. The
     * listeners aren't tied to the activity: a save sent while the game is being left still has
     * to go through.
     */
    private void openSave(final OnSaveOpened then) {
        runOnUiThread(() -> {
            Activity activity = getActivity();
            if (activity == null || !isConfigured()) {
                emitSignal(CLOUD_FAILED_SIGNAL, "not_ready");
                return;
            }
            SnapshotsClient client = PlayGames.getSnapshotsClient(activity);
            client.open(SAVE_NAME, true, SnapshotsClient.RESOLUTION_POLICY_MANUAL)
                    .addOnSuccessListener(opened -> {
                        try {
                            then.run(client, opened);
                        } catch (Exception e) {
                            failSave("read", e);
                        }
                    })
                    .addOnFailureListener(e -> failSave("open", e));
        });
    }

    private void reportSave(SnapshotsClient client, SnapshotsClient.DataOrConflict<Snapshot> opened) throws IOException {
        if (opened.isConflict()) {
            String first = readText(opened.getConflict().getSnapshot());
            String second = readText(opened.getConflict().getConflictingSnapshot());
            emitSignal(CLOUD_LOADED_SIGNAL, first, second, Boolean.TRUE);
            return;
        }
        String text = readText(opened.getData());
        client.discardAndClose(opened.getData());
        emitSignal(CLOUD_LOADED_SIGNAL, text, "", Boolean.FALSE);
    }

    private static String readText(Snapshot snapshot) throws IOException {
        return new String(snapshot.getSnapshotContents().readFully(), StandardCharsets.UTF_8);
    }

    private static String fingerprint(SnapshotsClient.DataOrConflict<Snapshot> opened) throws IOException {
        if (opened.isConflict()) {
            return sha256(opened.getConflict().getSnapshot()) + ","
                    + sha256(opened.getConflict().getConflictingSnapshot());
        }
        return sha256(opened.getData());
    }

    private static String sha256(Snapshot snapshot) throws IOException {
        byte[] bytes = snapshot.getSnapshotContents().readFully();
        if (bytes.length == 0) {
            return "";
        }
        try {
            StringBuilder hex = new StringBuilder();
            for (byte b : MessageDigest.getInstance("SHA-256").digest(bytes)) {
                hex.append(String.format("%02x", b & 0xff));
            }
            return hex.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new IOException(e);
        }
    }

    private void failSave(String step, Exception e) {
        Log.w(TAG, "Saved Games failed at " + step, e);
        emitSignal(CLOUD_FAILED_SIGNAL, step + ": " + e.getMessage());
    }

    /** The game's icon, which Google asks for as a picture next to the save. */
    private Bitmap makeCover() {
        try {
            Drawable icon = getActivity().getDrawable(R.mipmap.icon);
            Bitmap cover = Bitmap.createBitmap(COVER_SIZE, COVER_SIZE, Bitmap.Config.ARGB_8888);
            icon.setBounds(0, 0, COVER_SIZE, COVER_SIZE);
            icon.draw(new Canvas(cover));
            return cover;
        } catch (Exception e) {
            Log.w(TAG, "No cover for the save", e);
            return null;
        }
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
