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
 * The song of Treasure Dig, the Desert Cat Empire's mini-game, in the notation of the music
 * tool (see harvest_songs.ts). Exported as a seamless loop to
 * assets/audio/music/desert_dig_loop.wav.
 */

// ─── Treasure Dig: tiptoeing over the sand, with a wink ──────────────────────

const tiptoe = bassLine([
	[0, "root", 1],
	[4, "fifth", 1],
	[6, "octave", 1],
	[8, "root", 1],
	[12, "fifth", 1],
	[14, "approach", 1],
]);
const sneak = "0D4/2. 2E4/2. 4F4/2 6A4/2- 8G#4/2 10A4/4>";
export const dig = buildSketch({
	key: "dig",
	title: "Sandy Paws",
	bpm: 116,
	rootKey: "D",
	scale: "minor",
	chords:
		"Dm | Gm | A7 | Dm | Dm | Bb | A7 | Dm | Gm | Dm | Bb | F | Gm | Dm | Bb A7 | Dm A7",
	parts: [
		cat(
			[
				sneak,
				"0Bb4/2. 2A4/2. 4G4/2 6D4/2- 8G4/6~",
				"0C#5/3 4Bb4/2. 6A4/2- 8G4/2 10E4/2 12C#4/3",
				"0D4/3 4F4/2. 6D4/6v",
				sneak,
				"0D5/2. 2C5/2. 4Bb4/2 6F4/2- 8Bb4/6~",
				"0A4/2. 2Bb4/2. 4C#5/3 8E5/2> 10C#5/2 12A4/3",
				"0D5/4 6A4/2. 8D4/5v",
				"0G4/3 4Bb4/2 6D5/2- 8C5/2 10Bb4/4",
				"0A4/3 4F4/2 6D4/2- 8A4/6~",
				"0F4/2. 2G4/2. 4Bb4/2 6D5/2- 8C5/2 10Bb4/4",
				"0A4/4 6C5/2. 8F4/5v",
				"0D5/4> 4Bb4/2 6G4/2- 8Bb4/2 10D5/4",
				"0F5/3 4D5/2. 6A4/2- 8F4/6",
				"0Bb4/2. 2D5/2. 4F5/3 8E5/2 10C#5/2- 12A4/3",
				"0D5/3 4A4/2. 6F4/2. 8E4/3 12C#4/3^",
			],
			{ modern: { cutoff: 500, filterEnv: 1.5 } }
		),
		{
			key: "piano",
			name: "Tiptoe Piano",
			presetId: "modern-grand-piano",
			volume: 0.58,
			write: comp({
				steps: [2, 6, 10, 14],
				oddSteps: [2, 6, 11],
				from: 57,
				duration: 1,
			}),
		},
		{
			key: "strings",
			name: "Desert Plucks",
			presetId: "modern-staccato-strings",
			volume: 0.72,
			pan: 0.15,
			modern: { sidechain: 0 },
			write: arpeggio({
				steps: [0, 3, 4, 8, 11, 12],
				shape: [0, 1, 2, 3, 2, 1],
				from: 69,
				duration: 1,
				velocity: 0.52,
				rest: [0, 1, 2, 3],
			}),
		},
		{
			key: "piano-bass",
			name: "Piano Bass",
			presetId: "modern-grand-piano",
			volume: 0.74,
			write: tiptoe,
		},
		subBass(tiptoe),
		lightPercussion(
			softDrums({
				lowTap: { steps: [0, 6, 8], level: 0.32 },
				highTap: { steps: [3, 4, 11, 12, 14], level: 0.2 },
				hat: { steps: [2, 6, 10, 14], level: 0.22 },
				clap: { steps: [4, 12], level: 0.13 },
			})
		),
	],
});
