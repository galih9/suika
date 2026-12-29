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
 * The song of Patch the Ice, a mini-game of the Winter Skiing Resort, in the notation of the music
 * tool (see harvest_songs.ts). An easy walking pace, since it's a game to think in. Exported as a
 * seamless loop to assets/audio/music/ski_ice_holes_loop.wav.
 */

const strollBass = bassLine([
	[0, "root", 3],
	[6, "fifth", 2],
	[10, "root", 2],
	[14, "approach", 1],
]);
const step = "0C5/3 4A4/2. 6F4/2- 8G4/3 12A4/3";
export const iceHoles = buildSketch({
	key: "iceHoles",
	title: "Closed for Skating",
	bpm: 108,
	rootKey: "F",
	scale: "major",
	chords:
		"F | Dm7 | Bb | C7 | F | Dm7 | Gm7 | C7 | Bb | C7 | Am7 | Dm | Gm7 | C7 | F | F7 | Bb | Bbm6 | F | D7 | Gm7 | C7 | F Dm7 | Gm7 C7",
	parts: [
		cat(
			[
				step,
				"0C5/3 4A4/2. 6F4/2- 8D5/5~",
				"0D5/2. 2C5/2. 4A#4/3 8F4/3 12G4/3",
				"0E4/3 4G4/2 6A#4/2- 8C5/6^",
				step,
				"0A4/2. 2C5/2. 4D5/3 8F5/4> 12D5/3",
				"0A#4/3 4D5/2. 6C5/2- 8A#4/2 10A4/2 12G4/3",
				"0C5/6v",
				"0D5/4> 6A#4/2. 8F4/3 12A#4/3",
				"0C5/4 6G4/2. 8E4/3 12G4/3",
				"0C5/3 4B4/1- 6C5/2. 8E5/4> 12C5/3",
				"0D5/3 4A4/2. 6F4/2- 8A4/6v",
				"0G4/2. 2A4/2. 4A#4/3 8D5/3 12F5/3",
				"0E5/3 4C5/2. 6A#4/2- 8G4/5^",
				"0A4/3 4F4/2. 6A4/2. 8C5/6~",
				"8C5/2. 10D5/2. 12D#5/3^",
				"0F5/4> 6D5/2. 8A#4/3 12D5/3",
				"0C#5/4 6A#4/2. 8G4/3 12F4/3",
				"0A4/3 4C5/2. 6F5/2- 8E5/2 10D5/2 12C5/3",
				"0D5/3 4C5/2. 6A4/2- 8F#4/5^",
				"0G4/2. 2A#4/2. 4D5/3 8C5/2 10A#4/2 12G4/3",
				"0E4/2. 2G4/2. 4C5/3 8A#4/2 10G4/2 12E4/3",
				"0F4/3 4A4/2. 6C5/2- 8D5/4 12A4/3",
				"0A#4/3 4G4/2. 6D4/2- 8E4/2 10G4/2 12A#4/3^",
			],
			{ modern: { cutoff: 480, filterEnv: 1.4 } }
		),
		{
			key: "piano",
			name: "Cabin Piano",
			presetId: "modern-grand-piano",
			volume: 0.6,
			write: comp({
				steps: [2, 8, 12],
				oddSteps: [2, 6, 12],
				from: 57,
				duration: 2,
			}),
		},
		{
			key: "strings",
			name: "Icicle Plucks",
			presetId: "modern-staccato-strings",
			volume: 0.7,
			pan: 0.15,
			modern: { sidechain: 0 },
			write: arpeggio({
				steps: [0, 4, 6, 10, 12, 14],
				shape: [0, 2, 1, 3, 2, 1],
				from: 69,
				duration: 1,
				velocity: 0.5,
				rest: [0, 1, 2, 3, 4, 5, 6, 7],
			}),
		},
		{
			key: "piano-bass",
			name: "Piano Bass",
			presetId: "modern-grand-piano",
			volume: 0.72,
			write: strollBass,
		},
		subBass(strollBass),
		lightPercussion(
			softDrums({
				lowTap: { steps: [0, 10], level: 0.28 },
				highTap: { steps: [6, 14], level: 0.16 },
				hat: { steps: [2, 6, 10, 14], level: 0.24 },
				clap: { steps: [4, 12], level: 0.13 },
			})
		),
	],
});
