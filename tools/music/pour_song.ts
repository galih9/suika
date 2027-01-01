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
 * The song of Purrfect Pour, the Midnight Pub's mini-game, in the notation of the music tool
 * (see harvest_songs.ts). Exported as a seamless loop to assets/audio/music/manor_pour_loop.wav.
 */

// ─── Purrfect Pour: a swinging pub piano, with a cat humming at the bar ───

const walk = bassLine([
	[0, "root", 3],
	[4, "third", 3],
	[8, "fifth", 3],
	[12, "approach", 3],
]);
// A question over the rim of the glass, and its answer.
const ask = "0A4/3 4C5/2. 6D5/2. 8F5/4 14D5/2-";
const tell = "0C5/3 4A4/2. 6G4/2. 8F4/5v";
export const pour = buildSketch({
	key: "pour",
	title: "One More Moon Soda",
	bpm: 122,
	swing: 0.3,
	rootKey: "F",
	scale: "major",
	chords:
		"F6 | D7 | Gm7 | C7 | F6 | D7 | Gm7 C7 | F6 | A#6 | F6 | Gm7 | F6 | A#6 | D7 | Gm7 C7 | F6 C7",
	parts: [
		cat(
			[
				ask,
				"0F#5/3 4D5/2. 6C5/2. 8A4/5~",
				"0A#4/3 4D5/2. 6F5/2. 8G5/4 14F5/2-",
				"0E5/3 4C5/2. 6A#4/2. 8G4/5v",
				ask,
				"0F#5/2. 2A5/2. 4F#5/3 8D5/5~",
				"0D5/2. 2A#4/2. 4G4/3 8E5/2. 10C5/2. 12E5/3^",
				"0F5/3 4C5/2. 6A4/2. 8F4/5v",
				"0D5/4> 6F5/2. 8G5/4 14F5/2-",
				tell,
				"0A#4/4 6D5/2. 8F5/4 14D5/2-",
				"0C5/3 4F5/2. 6A5/2. 8C5/5~",
				"0D5/4> 6F5/2. 8G5/3 12A#5/3^",
				"0A5/3 4F#5/2. 6D5/2. 8C5/5v",
				"0A#4/2. 2D5/2. 4G5/3 8E5/2. 10G5/2. 12C5/3",
				"0F5/5~ 12C5/2- 14G4/2-",
			],
			{ modern: { cutoff: 540, filterEnv: 1.6 } }
		),
		{
			key: "piano",
			name: "Pub Piano",
			presetId: "modern-grand-piano",
			volume: 0.56,
			write: comp({
				steps: [4, 12],
				oddSteps: [4, 10, 12],
				from: 58,
				duration: 2,
			}),
		},
		{
			key: "glasses",
			name: "Clinking Glasses",
			presetId: "modern-staccato-strings",
			volume: 0.5,
			pan: 0.22,
			modern: { sidechain: 0 },
			write: arpeggio({
				steps: [2, 6, 10, 14],
				shape: [0, 2, 1, 3],
				from: 69,
				duration: 1,
				velocity: 0.38,
				rest: [0, 1, 2, 3, 7, 15],
			}),
		},
		{
			key: "piano-bass",
			name: "Walking Bass",
			presetId: "modern-grand-piano",
			volume: 0.68,
			write: walk,
		},
		subBass(walk),
		lightPercussion(
			softDrums({
				lowTap: { steps: [0, 8], level: 0.3 },
				highTap: { steps: [14], level: 0.14 },
				hat: { steps: [0, 4, 6, 8, 12, 14], level: 0.22 },
				clap: { steps: [4, 12], level: 0.15 },
			})
		),
	],
});
