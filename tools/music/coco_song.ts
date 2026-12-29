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
 * The song of Lucky Coco, a mini-game of the Summer Melon Island, in the notation of the music tool
 * (see harvest_songs.ts). Exported as a seamless loop to assets/audio/music/summer_coco_loop.wav.
 */

// ─── Lucky Coco: a beach calypso that keeps changing places, like the shells ─

// The 3-3-2 of a calypso, light on its feet.
const beachBass = bassLine([
	[0, "root", 2],
	[6, "fifth", 1],
	[10, "third", 1],
	[12, "fifth", 1],
	[14, "approach", 1],
]);
const shuffle = "0A4/2. 3F#4/2. 6D4/2 8E4/1. 10F#4/2. 12A4/3";
export const coco = buildSketch({
	key: "coco",
	title: "Coconut Shuffle",
	bpm: 127,
	rootKey: "D",
	scale: "major",
	chords:
		"D | G | A7 | D | D | Bm | Em7 A7 | D | G | D | Em7 | A7 | G | F#m Bm | Em7 A7 | D A7",
	parts: [
		cat(
			[
				shuffle,
				"0B4/2. 3G4/2. 6D4/2 10B4/2 12D5/3v",
				"0C#5/2. 3A4/2. 6G4/2 8E4/1. 10G4/2. 12A4/3",
				"0F#4/3 6A4/1. 8D5/5^",
				shuffle,
				"0B4/2. 3F#4/2. 6D4/2 10F#4/2 12B4/3",
				"0G4/2. 3B4/2. 6E4/2 8A4/2. 11C#5/2. 14E5/2",
				"0D5/4> 6A4/1. 8D4/5v",
				"0G4/2 3B4/2. 6D5/3 10B4/2- 12G4/3",
				"0F#4/2 3A4/2. 6D5/3 10A4/2- 12F#4/3",
				"0E4/2. 2G4/2. 4B4/3 8D5/3~ 12B4/3-",
				"0C#5/4 6E5/1. 8A4/6^",
				"2B4/1. 4B4/1. 6D5/3> 10B4/2 12G4/3",
				"2A4/1. 4A4/1. 6C#5/2 8D5/3 12B4/3-",
				"0G4/2. 3E4/2. 6G4/2 8C#5/2. 11A4/2. 14E4/2",
				"0D4/3 4F#4/1. 6A4/2 10G4/1. 12E4/3",
			],
			{ modern: { cutoff: 510, filterEnv: 1.6 } }
		),
		{
			key: "piano",
			name: "Beach Piano",
			presetId: "modern-grand-piano",
			volume: 0.6,
			write: comp({
				steps: [3, 6, 11, 14],
				oddSteps: [3, 6, 12],
				from: 60,
				duration: 1,
			}),
		},
		{
			key: "strings",
			name: "Coconut Plucks",
			presetId: "modern-staccato-strings",
			volume: 0.7,
			pan: 0.18,
			modern: { sidechain: 0 },
			write: arpeggio({
				steps: [0, 2, 3, 6, 8, 10, 11, 14],
				shape: [0, 2, 1, 3, 2, 0, 1, 2],
				from: 66,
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
			write: beachBass,
		},
		subBass(beachBass),
		lightPercussion(
			softDrums({
				lowTap: { steps: [0, 6, 12], level: 0.28 },
				highTap: { steps: [3, 8, 11, 14], level: 0.2 },
				hat: { steps: [2, 6, 10, 14], level: 0.26 },
				clap: { steps: [4, 12], level: 0.12 },
			})
		),
	],
});
