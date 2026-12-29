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
 * The song of Fruit Shooter, the Summer Melon Island's mini-game, in the notation of the music
 * tool (see harvest_songs.ts). Exported as a seamless loop to
 * assets/audio/music/summer_shoot_loop.wav.
 */

// ─── Fruit Shooter: a breezy calypso with a bouncing bass ────────────────────

const beachBass = bassLine([
	[0, "root", 2],
	[3, "fifth", 1],
	[6, "octave", 2],
	[10, "fifth", 2],
	[14, "approach", 1],
]);
const wave = "0C5/2. 3A4/2. 6F4/2- 8A4/2 10C5/2 12D5/3>";
export const shoot = buildSketch({
	key: "shoot",
	title: "Coconut Toss",
	bpm: 128,
	rootKey: "F",
	scale: "major",
	chords:
		"F | Dm | Bb | C7 | F | Dm | Gm7 C7 | F | Bb | C7 | Am7 | Dm | Gm7 | C7 | F Dm | Gm7 C7",
	parts: [
		cat(
			[
				wave,
				"0A4/4 6F4/2. 8A4/2- 12F4/3",
				"0D5/2. 3Bb4/2. 6F4/2- 8Bb4/2 10D5/2 12F5/3>",
				"0E5/4 6C5/2. 8G4/5v",
				wave,
				"0F5/3 4D5/2. 6A4/2- 8D5/4~ 12C5/3",
				"0Bb4/2. 2D5/2. 4G4/3 8E5/2 10D5/2- 12C5/3",
				"0A4/3 4C5/2. 6F4/6v",
				"0D5/4> 4F5/2 6D5/2- 8Bb4/5~",
				"0E5/4 4C5/2 6Bb4/2- 8G4/5",
				"0C5/2. 2E5/2. 4A4/3 8G5/4> 12E5/3",
				"0F5/3 4D5/2 6A4/2- 8F4/6v",
				"0G4/2. 3Bb4/2. 6D5/3 10F5/2- 12D5/3",
				"0E5/2. 3D5/2. 6C5/3 10Bb4/2- 12G4/3",
				"0A4/2. 2C5/2. 4F5/3 8D5/2 10A4/2- 12F4/3",
				"0G4/3 4Bb4/2. 6D5/2 8E5/2 10C5/4^",
			],
			{ modern: { cutoff: 500, filterEnv: 1.5 } }
		),
		{
			key: "piano",
			name: "Beach Piano",
			presetId: "modern-grand-piano",
			volume: 0.6,
			write: comp({
				steps: [3, 6, 11, 14],
				oddSteps: [3, 6, 10],
				from: 60,
				duration: 1,
			}),
		},
		{
			key: "strings",
			name: "Steel Plucks",
			presetId: "modern-staccato-strings",
			volume: 0.75,
			pan: 0.15,
			modern: { sidechain: 0 },
			write: arpeggio({
				steps: [0, 3, 6, 8, 11, 14],
				shape: [0, 2, 1, 3, 2, 1],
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
			write: beachBass,
		},
		subBass(beachBass),
		lightPercussion(
			softDrums({
				lowTap: { steps: [0, 8], level: 0.32 },
				highTap: { steps: [3, 6, 12, 14], level: 0.2 },
				hat: { steps: [2, 4, 6, 10, 12, 14], level: 0.24 },
				clap: { steps: [4, 12], level: 0.14 },
			})
		),
	],
});
