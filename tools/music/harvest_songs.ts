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
 * The song of Protect the Fruit, the Cat Harvest Market's mini-game, in the notation of the music
 * tool (mobile-beepers, src/features/chiptune/constants/minigames/sketch.ts). Exported as a seamless
 * loop to assets/audio/music/harvest_guard_loop.wav.
 */

// ─── Protect the Fruit: a bouncy barn dance with a low meow ──────────────────

const reel = [
	"0G4/2. 2B4/2. 4D5/3 8B4/2- 10A4/2 12G4/3",
	"0E4/2. 2G4/2. 4C5/3 8B4/2- 10G4/2 12E4/3",
];
const barnBass = bassLine([
	[0, "root", 2],
	[4, "fifth", 1],
	[8, "root", 2],
	[12, "fifth", 1],
	[14, "approach", 1],
]);
export const guard = buildSketch({
	key: "guard",
	title: "Harvest Hop",
	bpm: 128,
	rootKey: "G",
	scale: "major",
	chords:
		"G | C | G | D7 | G | C | D7 | G | Em | Bm | C | G | Am7 | D7 | G C | D7",
	parts: [
		cat(
			[
				...reel,
				"0D4/2 2G4/2 4B4/5~ 10A4/2- 12G4/3",
				"0A4/3 4F#4/2. 6A4/2. 8D4/6^",
				...reel.slice(0, 1),
				"0E4/2. 2G4/2. 4C5/3 8D5/2- 10C5/2 12A4/3",
				"0F#4/2. 2A4/2. 4C5/2 6B4/2 8A4/2- 10F#4/2 12D4/3",
				"0G4/3 4B4/2. 6G4/2. 8G4/6v",
				"0E5/4> 4B4/2 6G4/2- 8B4/6~",
				"0D5/4 4B4/2 6F#4/2- 8A4/6",
				"0C5/3 3B4/1- 4A4/2 6G4/2- 8E4/4 12G4/3",
				"0B4/3 4G4/2. 6D4/2. 8G4/6v",
				"0A4/2. 2C5/2. 4E5/3 8D5/2- 10C5/2 12A4/3",
				"0F#4/2. 2A4/2. 4D5/3 8C5/2- 10A4/2 12F#4/3",
				"0G4/2. 2B4/2. 4D5/2 6B4/2- 8E5/4> 12C5/3",
				"0A4/2. 4C5/2. 8F#4/2 10A4/2 12D4/3^",
			],
			// Darker than in the other songs.
			{ modern: { cutoff: 470, filterEnv: 1.5 } }
		),
		{
			key: "piano",
			name: "Barn Piano",
			presetId: "modern-grand-piano",
			volume: 0.62,
			write: comp({
				steps: [2, 6, 10, 14],
				oddSteps: [2, 6, 10, 12, 14],
				from: 60,
				duration: 1,
			}),
		},
		{
			key: "strings",
			name: "Fiddles",
			presetId: "modern-staccato-strings",
			volume: 0.85,
			pan: 0.15,
			modern: { sidechain: 0 },
			write: arpeggio({
				steps: [0, 3, 6, 8, 11, 14],
				shape: [0, 1, 2, 3, 2, 1],
				from: 67,
				duration: 1,
				velocity: 0.7,
				rest: [0, 1, 2, 3, 4, 5, 6, 7],
			}),
		},
		{
			key: "piano-bass",
			name: "Piano Bass",
			presetId: "modern-grand-piano",
			volume: 0.7,
			write: barnBass,
		},
		subBass(barnBass),
		lightPercussion(
			softDrums({
				lowTap: { steps: [0, 8], level: 0.34 },
				highTap: { steps: [4, 12, 14], level: 0.2 },
				hat: { steps: [2, 6, 10, 14], level: 0.32 },
				clap: { steps: [4, 12], level: 0.18 },
			})
		),
	],
});
