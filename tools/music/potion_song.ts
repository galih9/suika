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
 * The song of Potion Sort, the Ancient Castle's mini-game, in the notation of the music tool
 * (see harvest_songs.ts). Exported as a seamless loop to assets/audio/music/castle_potion_loop.wav.
 */

// ─── Potion Sort: a cat tiptoes round its cauldron, in a minor key with a wink ───

const tiptoe = bassLine([
	[0, "root", 2],
	[6, "fifth", 1],
	[8, "root", 2],
	[12, "third", 1],
	[14, "approach", 1],
]);
// A pinch of this, a pinch of that.
const pinch = "0D5/2. 2E5/2. 4F5/3 8D5/2. 10F5/2. 12E5/3";
export const potion = buildSketch({
	key: "potion",
	title: "Nine Drops of Moonlight",
	bpm: 118,
	swing: 0.18,
	rootKey: "D",
	scale: "minor",
	chords:
		"Dm | Gm | A7 | Dm | Dm | Gm | Gm A7 | Dm | F | C7 | Gm | Dm | A# | F | Gm | A7",
	parts: [
		cat(
			[
				pinch,
				"0D5/3 4A#4/2. 6D5/2. 8G4/5~",
				"0E5/2. 2F5/2. 4E5/3 8C#5/2. 10E5/2. 12G4/3",
				"0A4/3 4D5/2. 6C#5/2. 8D5/5v",
				pinch,
				"0D5/3 4G5/2. 6F5/2. 8D5/5~",
				"0A#4/2. 2D5/2. 4G5/3 8E5/2. 10C#5/2. 12A4/3",
				"0D5/6~",
				"0C5/4> 6F5/2. 8A5/4 14G5/2-",
				"0G5/3 4E5/2. 6C5/2. 8E5/5v",
				"0A#4/4> 6D5/2. 8G5/4 14F5/2-",
				"0F5/3 4D5/2. 6A4/2. 8D5/5~",
				"0D5/4> 6F5/2. 8A#5/3 12A5/3^",
				"0A5/3 4F5/2. 6C5/2. 8F5/5v",
				"0G5/2. 2F5/2. 4D5/3 8A#4/2. 10D5/2. 12G5/3",
				"0E5/3 4C#5/2. 6E5/2. 8A4/6v",
			],
			{ modern: { cutoff: 540, filterEnv: 1.6 } }
		),
		{
			key: "piano",
			name: "Tower Piano",
			presetId: "modern-grand-piano",
			volume: 0.52,
			write: comp({
				steps: [4, 12],
				oddSteps: [4, 10, 12],
				from: 57,
				duration: 2,
			}),
		},
		{
			key: "harp",
			name: "Falling Drops",
			presetId: "modern-harp",
			volume: 0.5,
			pan: 0.22,
			write: arpeggio({
				steps: [0, 2, 4, 6, 8, 10, 12, 14],
				shape: [3, 2, 1, 0, 2, 1, 0, 1],
				from: 69,
				duration: 2,
				velocity: 0.34,
				rest: [0, 1, 2, 3],
			}),
		},
		subBass(tiptoe),
		{
			key: "piano-bass",
			name: "Tiptoe Bass",
			presetId: "modern-grand-piano",
			volume: 0.62,
			write: tiptoe,
		},
		lightPercussion(
			softDrums({
				lowTap: { steps: [0, 8], level: 0.32 },
				highTap: { steps: [14], level: 0.14 },
				hat: { steps: [2, 6, 10, 14], level: 0.2 },
				clap: { steps: [4, 12], level: 0.13 },
			})
		),
	],
});
