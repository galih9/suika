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
 * The song of Pyramid Tiles, a mini-game of the Desert Cat Empire, in the notation of the music tool
 * (see harvest_songs.ts). Exported as a seamless loop to assets/audio/music/desert_pyramid_loop.wav.
 */

// ─── Pyramid Tiles: a cat struts through the bazaar, tail up ─────────────────

const strut = bassLine([
	[0, "root", 2],
	[3, "root", 1],
	[6, "fifth", 2],
	[10, "third", 1],
	[12, "fifth", 1],
	[14, "approach", 1],
]);
const hook = "0A4/2 3Bb4/1. 4A4/2 6G4/1. 8F4/2 11E4/1. 12D4/3v";
export const pyramid = buildSketch({
	key: "pyramid",
	title: "Sandstone Strut",
	bpm: 126,
	rootKey: "D",
	scale: "harmonicMinor",
	chords:
		"Dm | Dm | Gm | A7 | Dm | Bb | Gm A7 | Dm | Gm | Dm | Bb | A7 | Gm | Dm | Bb A7 | Dm A7",
	parts: [
		cat(
			[
				hook,
				"0D4/1. 2F4/1. 4A4/3 8D5/2. 11C#5/2. 14A4/2-",
				"0Bb4/2 3A4/1. 4G4/2 8Bb4/2. 11D5/2 14Bb4/1.",
				"0C#5/3 4Bb4/1. 6A4/2 10E4/2. 12A4/4^",
				hook,
				"0D5/2. 3F5/2. 6D5/2 10Bb4/2. 12F4/3",
				"0G4/2. 2Bb4/2. 4D5/3 8C#5/2 11E5/2. 14C#5/1.",
				"0D5/4> 6A4/1. 8D4/5v",
				"0D5/3 4Bb4/1. 6G4/3 10Bb4/1. 12D5/3",
				"0A4/3 4F4/1. 6D4/3 10F4/1. 12A4/3",
				"2D5/1. 4D5/1. 6F5/3> 10D5/2 12Bb4/3",
				"0A4/2. 3C#5/2. 6E5/3 10C#5/1. 12A4/3",
				"0G4/2 3Bb4/1. 4A4/2 6G4/1. 8D5/3 12Bb4/3-",
				"0F4/2 3A4/1. 4G4/2 6F4/1. 8A4/3 12D4/3",
				"0Bb4/2. 3D5/2. 6F5/2 8E5/2. 11C#5/2. 14A4/2",
				"0D5/3 4A4/1. 6F4/2 8E4/2 12C#4/3",
			],
			{ modern: { cutoff: 500, filterEnv: 1.6 } }
		),
		{
			key: "piano",
			name: "Bazaar Piano",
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
			name: "Oud Plucks",
			presetId: "modern-staccato-strings",
			volume: 0.68,
			pan: 0.18,
			modern: { sidechain: 0 },
			write: arpeggio({
				steps: [0, 3, 4, 6, 8, 11, 12, 14],
				shape: [0, 1, 2, 1, 3, 2, 1, 2],
				from: 62,
				duration: 1,
				velocity: 0.52,
				rest: [0, 1, 2, 3, 4, 5, 6, 7],
			}),
		},
		{
			key: "piano-bass",
			name: "Piano Bass",
			presetId: "modern-grand-piano",
			volume: 0.72,
			write: strut,
		},
		subBass(strut),
		lightPercussion(
			softDrums({
				lowTap: { steps: [0, 6, 8], level: 0.3 },
				highTap: { steps: [2, 3, 10, 12, 14], level: 0.18 },
				hat: { steps: [4, 7, 12, 15], level: 0.22 },
				clap: { steps: [4, 12], level: 0.1 },
			})
		),
	],
});
