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
 * The song of Slide & Sip, the Cat Harvest Market's third mini-game, in the notation of the music
 * tool (see harvest_songs.ts). Exported as a seamless loop to
 * assets/audio/music/harvest_sip_loop.wav.
 */

// ─── Slide & Sip: a sunny juice-stand tune with a skipping bass ──────────────

const skipBass = bassLine([
	[0, "root", 2],
	[6, "fifth", 1],
	[8, "root", 2],
	[12, "fifth", 1],
	[14, "approach", 1],
]);
const pour = "0E4/2. 3G4/2. 6C5/3 10B4/2- 12G4/3";
export const sip = buildSketch({
	key: "sip",
	title: "Juice Stand Skip",
	bpm: 122,
	rootKey: "C",
	scale: "major",
	chords:
		"C | Am | F | G7 | C | Am | F G7 | C | F | G7 | Em7 | Am | Dm7 | G7 | C Am | Dm7 G7",
	parts: [
		cat(
			[
				pour,
				"0E4/2. 3A4/2. 6C5/3 10A4/2- 12E4/3",
				"0F4/2. 3A4/2. 6C5/2 8D5/4> 12C5/3",
				"0B4/3 4G4/2. 6F4/2- 8D4/6^",
				pour,
				"0E4/2. 3A4/2. 6C5/3 10D5/2 12E5/3",
				"0C5/2. 3A4/2. 6F4/2 8G4/2 10B4/2 12D5/3",
				"0C5/3 4G4/2. 6E4/2. 8C5/6v",
				"0A4/4> 4C5/2 6F5/2- 8E5/5~",
				"0D5/4 4B4/2 6G4/2- 8D5/5",
				"0B4/2. 2B4/2. 4G4/3 8E5/4> 12D5/3",
				"0C5/3 4B4/2 6A4/2- 8E4/6v",
				"0F4/2. 3A4/2. 6D5/3 10C5/2- 12A4/3",
				"0B4/2. 3D5/2. 6F5/3 10D5/2- 12B4/3",
				"0C5/2. 2E5/2. 4G4/3 8A4/2 10C5/2 12E5/3",
				"0D5/3 4A4/2. 6F4/2- 8G4/2 10B4/3^",
			],
			{ modern: { cutoff: 500, filterEnv: 1.5 } }
		),
		{
			key: "piano",
			name: "Stand Piano",
			presetId: "modern-grand-piano",
			volume: 0.6,
			write: comp({
				steps: [3, 6, 12],
				oddSteps: [3, 6, 10],
				from: 60,
				duration: 1,
			}),
		},
		{
			key: "strings",
			name: "Ice Plucks",
			presetId: "modern-staccato-strings",
			volume: 0.75,
			pan: 0.15,
			modern: { sidechain: 0 },
			write: arpeggio({
				steps: [0, 3, 6, 8, 11, 14],
				shape: [0, 1, 2, 3, 2, 1],
				from: 67,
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
			write: skipBass,
		},
		subBass(skipBass),
		lightPercussion(
			softDrums({
				lowTap: { steps: [0, 8], level: 0.3 },
				highTap: { steps: [3, 6, 12], level: 0.2 },
				hat: { steps: [2, 6, 10, 14], level: 0.28 },
				clap: { steps: [4, 12], level: 0.14 },
			})
		),
	],
});
