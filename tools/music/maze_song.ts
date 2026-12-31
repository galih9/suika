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
 * The song of Haunted Labyrinth, the Haunted Cat Manor's maze, in the notation of the music tool
 * (see harvest_songs.ts). Exported as a seamless loop to assets/audio/music/manor_maze_loop.wav.
 */

// ─── Haunted Labyrinth: a cheeky chase, round the corner and off again ───

const run = bassLine([
	[0, "root", 1],
	[2, "octave", 1],
	[4, "fifth", 1],
	[6, "octave", 1],
	[8, "root", 1],
	[10, "octave", 1],
	[12, "third", 1],
	[14, "approach", 1],
]);
// Four quick steps, a look back over the shoulder, and on.
const dash = "0D5/2. 2F5/2. 4A5/3 8G#5/2 10A5/2. 12F5/3";
const back = "0E5/2. 2G5/2. 4A#5/3 8A5/2- 10G5/2. 12E5/3";
export const maze = buildSketch({
	key: "maze",
	title: "Round the Hedge",
	bpm: 132,
	rootKey: "D",
	scale: "minor",
	chords:
		"Dm | Gm | A7 | Dm | Dm | Gm | A7 | Dm | F | C | Gm | Dm | A#6 | F | Gm A7 | Dm A7",
	parts: [
		cat(
			[
				dash,
				back,
				"0C#5/2. 2E5/2. 4G5/3 8F5/2 10E5/2. 12C#5/3^",
				"0D5/3 4A4/2. 6D5/2. 8D5/5v",
				dash,
				"0A#5/3> 4A5/2. 6G5/2. 8D5/3 12G5/3",
				"0E5/2. 2C#5/2. 4A4/3 8C#5/2 10E5/2- 12G5/3^",
				"0F5/2. 2E5/2. 4D5/5v",
				"0C5/4 6A4/2. 8F5/4> 14E5/2-",
				"0G5/3 4E5/2. 6C5/2. 8E5/5~",
				"0D5/4 6A#4/2. 8G5/4 14F5/2-",
				"0F5/3 4D5/2. 6A4/2. 8D5/5",
				"0D5/2. 2F5/2. 4G5/3 8F5/2- 10D5/2. 12A#4/3",
				"0C5/2. 2F5/2. 4A5/4> 10G5/2- 12F5/3",
				"0G5/3 4A#5/2. 6G5/2. 8E5/3 12C#5/3^",
				"0D5/3 4F5/2. 6E5/2. 8D5/2. 12A4/3^",
			],
			{ modern: { cutoff: 540, filterEnv: 1.6 } }
		),
		{
			key: "piano",
			name: "Offbeat Piano",
			presetId: "modern-grand-piano",
			volume: 0.54,
			write: comp({
				steps: [2, 6, 10, 14],
				oddSteps: [2, 6, 10, 13],
				from: 60,
				duration: 1,
			}),
		},
		{
			key: "strings",
			name: "Tiptoe Plucks",
			presetId: "modern-staccato-strings",
			volume: 0.62,
			pan: 0.2,
			modern: { sidechain: 0 },
			write: arpeggio({
				steps: [0, 3, 6, 8, 11, 14],
				shape: [0, 2, 1, 3, 2, 4],
				from: 67,
				duration: 1,
				velocity: 0.42,
				rest: [0, 1, 4, 5],
			}),
		},
		{
			key: "piano-bass",
			name: "Running Bass",
			presetId: "modern-grand-piano",
			volume: 0.7,
			write: run,
		},
		subBass(run),
		lightPercussion(
			softDrums({
				lowTap: { steps: [0, 6, 8], level: 0.32 },
				highTap: { steps: [3, 11, 14], level: 0.17 },
				hat: { steps: [0, 2, 4, 6, 8, 10, 12, 14], level: 0.22 },
				clap: { steps: [4, 12], level: 0.16 },
			})
		),
	],
});
