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
 * The song of Ghost Light, the Haunted Cat Manor's mini-game, in the notation of the music tool
 * (see harvest_songs.ts). Exported as a seamless loop to assets/audio/music/manor_ghost_loop.wav.
 */

// ─── Ghost Light: creeping through the manor, with a waltz for the ghosts in the middle ───

const creep = bassLine([
	[0, "root", 2],
	[4, "octave", 1],
	[6, "fifth", 1],
	[8, "root", 2],
	[12, "octave", 1],
	[14, "approach", 1],
]);
// Up on tiptoe, a stop to listen, and a slide back down.
const who = "0A4/2. 2C5/2. 4E5/2. 6D#5/4~ 12E5/2-";
const there = "0F5/3> 4E5/2. 6C5/2. 8A4/5v";
export const ghost = buildSketch({
	key: "ghost",
	title: "Candle Paws",
	bpm: 124,
	rootKey: "A",
	scale: "minor",
	chords:
		"Am | F | Bdim7 | E7 | Am | F | E7 | Am | Dm | Am | F | C | Dm | Am | Bdim7 E7 | Am E7",
	parts: [
		cat(
			[
				who,
				there,
				"0B4/2. 2D5/2. 4F5/2. 6E5/4~ 12D5/2-",
				"0E5/3 4D5/2. 6B4/2. 8G#4/5^",
				who,
				"0F5/3> 4G5/2. 6F5/2. 8C5/5v",
				"0B4/2. 2C5/2- 4D5/3 8B4/2 10G#4/2- 12E4/3",
				"0A4/4 6E4/2. 8A4/5v",
				"0D5/5 6F5/2- 8A5/3> 12F5/3",
				"0E5/5 6C5/2- 8A4/6~",
				"0C5/4 6A4/2- 8F4/3 12A4/3",
				"0G4/4 6C5/2. 8E5/5^",
				"0F5/2. 2E5/2. 4D5/3 8A4/2- 10D5/2 12F5/3",
				"0E5/3 4C5/2. 6B4/2- 8A4/6",
				"0B4/2. 2D5/2. 4F5/3 8E5/2> 10D5/2- 12G#4/3",
				"0A4/5 8B4/2. 10G#4/2. 12E4/3^",
			],
			{ modern: { cutoff: 520, filterEnv: 1.6 } }
		),
		{
			key: "piano",
			name: "Parlour Piano",
			presetId: "modern-grand-piano",
			volume: 0.56,
			write: comp({
				steps: [2, 6, 10],
				oddSteps: [2, 6, 10, 13],
				from: 60,
				duration: 1,
			}),
		},
		{
			key: "strings",
			name: "Creaky Plucks",
			presetId: "modern-staccato-strings",
			volume: 0.7,
			pan: 0.18,
			modern: { sidechain: 0 },
			write: arpeggio({
				steps: [0, 2, 4, 6, 8, 10, 12, 14],
				shape: [0, 1, 2, 3, 4, 3, 2, 1],
				from: 69,
				duration: 1,
				velocity: 0.44,
				rest: [0, 1, 2, 3, 6, 7],
			}),
		},
		{
			key: "piano-bass",
			name: "Piano Bass",
			presetId: "modern-grand-piano",
			volume: 0.74,
			write: creep,
		},
		subBass(creep),
		lightPercussion(
			softDrums({
				lowTap: { steps: [0, 8, 11], level: 0.32 },
				highTap: { steps: [3, 6, 14], level: 0.18 },
				hat: { steps: [2, 4, 6, 10, 12, 14], level: 0.22 },
				clap: { steps: [4, 12], level: 0.14 },
			})
		),
	],
});
