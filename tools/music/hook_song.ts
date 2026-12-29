import {
	arpeggio,
	bassLine,
	buildSketch,
	cat,
	comp,
	lightPercussion,
	softDrums,
	subBass,
} from "SKETCH";

/**
 * The song of Hook a Fish, the Summer Melon Island's fishing mini-game, in the notation of the music
 * tool (see harvest_songs.ts). Exported as a seamless loop to
 * assets/audio/music/summer_hook_loop.wav.
 */

// ─── Hook a Fish: a sunny dockside sway, legs dangling over the water ────────

const swayBass = bassLine([
	[0, "root", 3],
	[6, "fifth", 2],
	[8, "root", 2],
	[11, "third", 1],
	[12, "fifth", 2],
	[14, "approach", 1],
]);
const bob = "0D5/3 3B4/2. 6G4/2 8A4/2. 10B4/4";
export const hook = buildSketch({
	key: "hook",
	title: "Dockside Breeze",
	bpm: 112,
	rootKey: "G",
	scale: "major",
	chords:
		"G | Em7 | C | D7 | G | Em7 | Am7 | D7 | C | G | Am7 | Em | C | G | Am7 D7 | G",
	parts: [
		cat(
			[
				bob,
				"0D5/3 3B4/2. 6G4/2 8E4/6~",
				"2E4/2. 4G4/2 6C5/3 9B4/2. 11A4/4",
				"0F#4/3 3A4/2. 6D5/6^",
				bob,
				"0E5/3> 3D5/2. 6B4/2 8G4/6~",
				"2A4/2. 4C5/2 6E5/3 9D5/2. 11C5/4",
				"0B4/2 2A4/4 8D4/2. 10F#4/2. 12A4/3^",
				"0G4/2. 3C5/2. 6E5/4> 11D5/2 13C5/2",
				"0B4/3 3D5/2. 6B4/6~",
				"0A4/2. 3C5/2. 6E5/4 11D5/2 13C5/2-",
				"0B4/3 3G4/2. 6E4/7v",
				"0E5/2. 2D5/2. 4C5/3 8G4/2 10C5/4",
				"0D5/2. 2C5/2. 4B4/3 8G4/2 10B4/4",
				"0C5/3 3A4/2. 6E4/2- 8F#4/2. 10A4/2. 12C5/3",
				"0B4/2. 3G4/2. 6G4/6v",
			],
			{ modern: { cutoff: 520, filterEnv: 1.4 } }
		),
		{
			key: "piano",
			name: "Porch Piano",
			presetId: "modern-grand-piano",
			volume: 0.58,
			write: comp({
				steps: [3, 6, 11, 14],
				oddSteps: [3, 6, 12],
				from: 60,
				duration: 1,
			}),
		},
		{
			key: "strings",
			name: "Plucks",
			presetId: "modern-staccato-strings",
			volume: 0.7,
			pan: 0.15,
			modern: { sidechain: 0 },
			write: arpeggio({
				steps: [0, 3, 6, 8, 11, 14],
				shape: [0, 2, 1, 3, 2, 1],
				from: 67,
				duration: 1,
				velocity: 0.5,
				rest: [0, 1, 2, 3, 4, 5, 6, 7],
			}),
		},
		{
			key: "piano-bass",
			name: "Piano Bass",
			presetId: "modern-grand-piano",
			volume: 0.72,
			write: swayBass,
		},
		subBass(swayBass),
		lightPercussion(
			softDrums({
				lowTap: { steps: [0, 8], level: 0.28 },
				highTap: { steps: [3, 6, 11], level: 0.2 },
				hat: { steps: [2, 4, 7, 10, 12, 15], level: 0.24 },
				clap: { steps: [4, 12], level: 0.12 },
			})
		),
	],
});
