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
 * The song of Build the Igloo, a mini-game of the Winter Skiing Resort, in the notation of the music
 * tool (see harvest_songs.ts). Exported as a seamless loop to
 * assets/audio/music/ski_igloo_loop.wav.
 */

// ─── Build the Igloo: a brisk sleigh ride, each phrase one block on another ──

const sleighBass = bassLine([
	[0, "root", 2],
	[4, "fifth", 1],
	[8, "third", 2],
	[12, "fifth", 1],
	[14, "approach", 1],
]);
const stack = "0A4/2. 2D5/2. 4F#5/3 8E5/2- 10D5/2 12A4/3";
export const igloo = buildSketch({
	key: "igloo",
	title: "Snow Brick Sleigh",
	bpm: 126,
	rootKey: "D",
	scale: "major",
	chords:
		"D | Bm | G | A7 | D | Bm | Em7 | A7 | G | A7 | F#m7 | Bm | Em7 | A7 | D Bm | G A7",
	parts: [
		cat(
			[
				stack,
				"0B4/2. 2D5/2. 4F#5/3 8D5/6~",
				"0G4/2. 2B4/2. 4D5/3 8C#5/2- 10B4/2 12G4/3",
				"0A4/3 4C#5/2. 6E5/2- 8A4/6^",
				stack,
				"0B4/2. 2D5/2. 4F#5/3 8E5/2 10D5/2- 12B4/3",
				"0G4/2. 2B4/2. 4E5/3 8D5/2 10B4/2- 12G4/3",
				"0E4/2 2G4/2 4A4/2. 8C#5/6v",
				"0D5/4> 4B4/2 6G4/2- 8B4/5~",
				"0C#5/4 4A4/2 6E4/2- 8A4/5",
				"0A4/2. 2C#5/2. 4E5/3 8F#5/4> 12C#5/3",
				"0D5/3 4B4/2 6F#4/2- 8B4/6v",
				"0G4/2. 2B4/2. 4D5/3 8E5/2 10D5/2- 12B4/3",
				"0C#5/2. 2E5/2. 4C#5/2- 8A4/2 10B4/2 12C#5/3",
				"0D5/3 4A4/2. 6F#4/2- 8B4/2 10D5/2 12F#5/3",
				"0E5/3 4D5/2. 6B4/2- 8C#5/2 10A4/3^",
			],
			{ modern: { cutoff: 510, filterEnv: 1.5 } }
		),
		{
			key: "piano",
			name: "Lodge Piano",
			presetId: "modern-grand-piano",
			volume: 0.6,
			write: comp({
				steps: [2, 6, 10],
				oddSteps: [2, 6, 10, 14],
				from: 59,
				duration: 1,
			}),
		},
		{
			key: "strings",
			name: "Icicle Plucks",
			presetId: "modern-staccato-strings",
			volume: 0.75,
			pan: 0.15,
			modern: { sidechain: 0 },
			write: arpeggio({
				steps: [0, 2, 4, 8, 10, 12],
				shape: [3, 2, 1, 2, 1, 0],
				from: 69,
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
			write: sleighBass,
		},
		subBass(sleighBass),
		lightPercussion(
			softDrums({
				lowTap: { steps: [0, 8], level: 0.3 },
				highTap: { steps: [6, 14], level: 0.18 },
				hat: { steps: [0, 2, 4, 6, 8, 10, 12, 14], level: 0.26 },
				clap: { steps: [4, 12], level: 0.14 },
			})
		),
	],
});
