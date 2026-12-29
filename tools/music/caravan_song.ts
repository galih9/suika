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
 * The song of Cat Caravan, a mini-game of the Desert Cat Empire, in the notation of the music tool
 * (see harvest_songs.ts). Exported as a seamless loop to assets/audio/music/desert_caravan_loop.wav.
 */

// ─── Cat Caravan: a swaying camel trot with a tune that winds round A and Bb ─

const trotBass = bassLine([
	[0, "root", 2],
	[3, "root", 1],
	[6, "fifth", 2],
	[8, "root", 2],
	[11, "fifth", 1],
	[14, "approach", 1],
]);
const sway = "0D4/2. 3F4/1. 4A4/3 8Bb4/2- 10A4/2 12F4/3";
export const caravan = buildSketch({
	key: "caravan",
	title: "Camel Trot",
	bpm: 126,
	rootKey: "D",
	scale: "minor",
	chords:
		"Dm | Dm | Gm | A7 | Dm | Bb | Gm A7 | Dm | F | C | Gm | A7 | Bb | Gm | A7 | Dm A7",
	parts: [
		cat(
			[
				sway,
				"0A4/2. 3Bb4/1. 4A4/2 6G4/2- 8F4/2 10E4/2- 12D4/3v",
				"0G4/2. 3Bb4/1. 4D5/3 8C5/2 10Bb4/2- 12G4/3",
				"0A4/3 4C#5/2. 6Bb4/2- 8A4/5^",
				sway,
				"0D5/3> 4C5/2 6Bb4/2- 8F4/2 10Bb4/2 12D5/3",
				"0Bb4/2. 3A4/1. 4G4/3 8C#5/2 10Bb4/2- 12A4/2 14G4/1.",
				"0F4/2. 3E4/1. 4D4/6v",
				"0C5/4> 4A4/2. 6F4/2 8A4/2. 10C5/2 12F5/3",
				"0E5/2 2D5/2- 4C5/3 8G4/5~",
				"0D5/4 4Bb4/2. 6G4/2 8Bb4/2. 10D5/2 12G5/3>",
				"0E5/2 2F5/1. 3E5/1 4C#5/3 8A4/5v",
				"0D5/2. 3D5/1. 4F5/2 6D5/2- 8Bb4/2 10C5/2 12D5/3",
				"0Bb4/2. 3Bb4/1. 4D5/2 6Bb4/2- 8G4/2 10A4/2 12Bb4/3",
				"0A4/2 2Bb4/1. 3A4/1 4G4/2. 6E4/2 8C#5/2. 10E5/2 12C#5/2 14A4/1.",
				"0D5/3> 4A4/2. 6F4/2 8E4/2. 10G4/2 12A4/3^",
			],
			{ modern: { cutoff: 500, filterEnv: 1.5 } }
		),
		{
			key: "piano",
			name: "Caravan Piano",
			presetId: "modern-grand-piano",
			volume: 0.6,
			write: comp({
				steps: [4, 12],
				oddSteps: [4, 7, 12],
				from: 58,
				duration: 1,
			}),
		},
		{
			key: "strings",
			name: "Oud Plucks",
			presetId: "modern-staccato-strings",
			volume: 0.75,
			pan: 0.15,
			modern: { sidechain: 0 },
			write: arpeggio({
				steps: [0, 3, 4, 6, 8, 11, 12, 14],
				shape: [0, 1, 2, 1, 3, 2, 1, 2],
				from: 62,
				duration: 1,
				velocity: 0.55,
				rest: [0, 1, 2, 3, 4, 5, 6, 7],
			}),
		},
		{
			key: "piano-bass",
			name: "Piano Bass",
			presetId: "modern-grand-piano",
			volume: 0.72,
			write: trotBass,
		},
		subBass(trotBass),
		lightPercussion(
			softDrums({
				lowTap: { steps: [0, 6, 8], level: 0.32 },
				highTap: { steps: [3, 4, 11, 12], level: 0.22 },
				hat: { steps: [2, 4, 6, 10, 12, 14], level: 0.22 },
				clap: { steps: [12], level: 0.14 },
			})
		),
	],
});
