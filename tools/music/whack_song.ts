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
 * The song of Whack-a-Rat, the Cat Harvest Market's second mini-game, in the notation of the music
 * tool (see harvest_songs.ts). Exported as a seamless loop to
 * assets/audio/music/harvest_whack_loop.wav.
 */

// ─── Whack-a-Rat: a cheeky hide-and-seek rag, two peeps and an answer ────────

const ragBass = bassLine([
	[0, "root", 1],
	[4, "fifth", 1],
	[8, "root", 1],
	[12, "fifth", 1],
	[14, "approach", 1],
]);
const peep = "2C5/1. 4C5/1. 6A4/2. 10F4/2 12A4/3";
export const whack = buildSketch({
	key: "whack",
	title: "Peekaboo Rag",
	bpm: 138,
	rootKey: "F",
	scale: "major",
	chords:
		"F | F | Bb | C7 | F | D7 | Gm7 | C7 | Bb | F | Bb | A7 | Dm | G7 | Gm7 C7 | F",
	parts: [
		cat(
			[
				peep,
				"2C5/1. 4C5/1. 6D5/2 8C5/4~ 12A4/3-",
				"2D5/1. 4D5/1. 6Bb4/2. 10F4/2 12Bb4/3",
				"0C5/2 2Bb4/2 4G4/2. 8E4/5^",
				peep,
				"2C5/1. 4C5/1. 6D5/2 8F#4/4 12A4/3",
				"0Bb4/2. 2D5/2. 4F5/3> 8D5/2- 10Bb4/2 12G4/3",
				"0E4/2 2G4/2 4Bb4/2. 8C5/6^",
				"0D5/4> 4Bb4/2 6F4/2- 8D5/5~",
				"0C5/4 4A4/2 6F4/2- 8C5/5",
				"0Bb4/2. 2Bb4/2. 4D5/3 8F5/4> 12D5/3",
				"0C#5/3 4E5/2 6C#5/2- 8A4/6v",
				"0A4/2. 4D5/2. 8F5/3 12E5/3",
				"0D5/3 4B4/2. 8G4/4 12B4/3",
				"0Bb4/2. 2D5/2. 4G4/3 8C5/2 10Bb4/2 12E4/3^",
				"0F4/2. 4A4/2. 8F4/5v",
			],
			{ modern: { cutoff: 520, filterEnv: 1.5 } }
		),
		{
			key: "piano",
			name: "Rag Piano",
			presetId: "modern-grand-piano",
			volume: 0.6,
			write: comp({
				steps: [4, 12],
				oddSteps: [4, 7, 12],
				from: 60,
				duration: 1,
			}),
		},
		{
			key: "strings",
			name: "Plucks",
			presetId: "modern-staccato-strings",
			volume: 0.8,
			pan: 0.15,
			modern: { sidechain: 0 },
			write: arpeggio({
				steps: [0, 2, 4, 6, 8, 10, 12, 14],
				shape: [0, 2, 1, 2, 3, 2, 1, 2],
				from: 67,
				duration: 1,
				velocity: 0.6,
				rest: [0, 1, 2, 3, 4, 5, 6, 7],
			}),
		},
		{
			key: "piano-bass",
			name: "Piano Bass",
			presetId: "modern-grand-piano",
			volume: 0.72,
			write: ragBass,
		},
		subBass(ragBass),
		lightPercussion(
			softDrums({
				lowTap: { steps: [0, 8], level: 0.32 },
				highTap: { steps: [4, 7, 12], level: 0.2 },
				hat: { steps: [2, 6, 10, 14], level: 0.3 },
				clap: { steps: [12], level: 0.18 },
			})
		),
	],
});
