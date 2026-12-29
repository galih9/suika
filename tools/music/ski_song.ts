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
 * The song of the Winter Skiing Resort's ski race, in the notation of the music tool (see
 * harvest_songs.ts). Exported as a seamless loop to assets/audio/music/ski_loop.wav.
 */

// ─── Ski race: a galloping winter tune that keeps rolling downhill ───────────

const gallop = bassLine([
	[0, "root", 1],
	[3, "root", 1],
	[4, "fifth", 1],
	[8, "root", 1],
	[11, "root", 1],
	[12, "octave", 1],
	[14, "approach", 1],
]);
const push = "0D5/2. 2D5/1. 4F#5/2 6A5/3> 10F#5/2- 12E5/3";
export const ski = buildSketch({
	key: "ski",
	title: "Downhill Whiskers",
	bpm: 142,
	rootKey: "D",
	scale: "major",
	chords:
		"D | G | D | A7 | D | Bm | Em7 | A7 | G | A7 | F#m7 | Bm | Em7 | A7 | G A7 | D",
	parts: [
		cat(
			[
				push,
				"0D5/2. 2B4/1. 4D5/2 6G5/3 10E5/2- 12D5/3",
				"0D5/2. 2D5/1. 4F#5/2 6A5/3> 10B5/2 12A5/3",
				"0G5/2. 2E5/2. 4C#5/2 6A4/5v",
				push,
				"0F#5/2. 2D5/1. 4B4/2 6D5/3 10C#5/2- 12B4/3",
				"0B4/2. 2E5/2. 4G5/3 8F#5/2 10E5/2 12B4/3",
				"0C#5/2. 2E5/2. 4G5/2 6E5/2- 8A4/6^",
				"0B4/4> 4D5/2 6G5/2- 8F#5/5~",
				"0E5/4 4C#5/2 6A4/2- 8E5/5",
				"0C#5/2. 2C#5/2. 4E5/3 8A5/4> 12F#5/3",
				"0D5/3 4C#5/2 6B4/2- 8F#4/6v",
				"0G4/2. 2B4/2. 4E5/3 8D5/2- 10B4/2 12G4/3",
				"0A4/2. 2C#5/2. 4G5/3 8E5/2- 10C#5/2 12A4/3",
				"0B4/2 2D5/2 4G5/3 8A5/2 10G5/2 12E5/3^",
				"0D5/2. 4F#5/2. 8D5/5v",
			],
			{ modern: { cutoff: 520, filterEnv: 1.5 } }
		),
		{
			key: "piano",
			name: "Lodge Piano",
			presetId: "modern-grand-piano",
			volume: 0.6,
			write: comp({
				steps: [2, 6, 10, 14],
				oddSteps: [2, 6, 11, 14],
				from: 60,
				duration: 1,
			}),
		},
		{
			key: "strings",
			name: "Snow Plucks",
			presetId: "modern-staccato-strings",
			volume: 0.75,
			pan: 0.15,
			modern: { sidechain: 0 },
			write: arpeggio({
				steps: [0, 2, 3, 6, 8, 10, 11, 14],
				shape: [0, 1, 2, 3, 2, 1, 2, 3],
				from: 69,
				duration: 1,
				velocity: 0.55,
				rest: [0, 1, 2, 3],
			}),
		},
		{
			key: "piano-bass",
			name: "Piano Bass",
			presetId: "modern-grand-piano",
			volume: 0.72,
			write: gallop,
		},
		subBass(gallop),
		lightPercussion(
			softDrums({
				lowTap: { steps: [0, 8], level: 0.32 },
				highTap: { steps: [3, 7, 11], level: 0.2 },
				hat: { steps: [2, 6, 10, 14], level: 0.32 },
				clap: { steps: [4, 12], level: 0.18 },
			})
		),
	],
});
