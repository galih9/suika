import {
	arpeggio,
	bassLine,
	buildSketch,
	cat,
	comp,
	lightPercussion,
	melody,
	softDrums,
	subBass,
} from "SKETCH";

/**
 * The songs of the Cat Music Festival's three mini-games, in the notation of the music tool
 * (mobile-beepers, src/features/chiptune/constants/minigames/sketch.ts). DJ Cats and Cat Band are
 * played along to the cat's melody: scripts/festival/festival_songs.gd holds its notes, so the
 * song and that file must change together.
 */

// ─── Dance Floor: sunny disco with an octave bass ────────────────────────────

const discoHook = [
	"0B4/3 3D5/1- 4B4/2 6A4/2- 8F#4/3 12A4/3",
	"0C#5/3 3B4/1- 4A4/2 6E4/2- 8A4/6~",
	"0A4/3 3C#5/1- 4A4/2 6F#4/2- 8E4/3 12F#4/3",
];
const discoBass = bassLine([
	[0, "root", 2],
	[2, "octave", 1],
	[4, "root", 2],
	[6, "octave", 1],
	[8, "fifth", 2],
	[10, "octave", 1],
	[12, "root", 2],
	[14, "approach", 1],
]);
export const dance = buildSketch({
	key: "dance",
	title: "Disco Whiskers",
	bpm: 118,
	rootKey: "D",
	scale: "major",
	chords:
		"Gmaj7 | A | F#m7 | Bm7 | Em7 | A7 | Dmaj7 | D6 | Gmaj7 | A | F#m7 | B7 | Em7 | G | A7sus | A7",
	parts: [
		cat([
			...discoHook,
			"0B4/2. 4D5/2. 8B4/6v",
			"0G4/2 2A4/2 4B4/3 8E5/3~ 12D5/3-",
			"0C#5/3 4B4/2- 6A4/2 8G4/2 10E4/5",
			"0F#4/2. 3F#4/1- 4A4/2 6D5/2 8C#5/4 12A4/3-",
			"0B4/8v",
			...discoHook,
			"0D#5/3 4B4/2 6A4/2- 8F#4/6^",
			"0G4/3 4B4/2 6D5/2 8E5/4> 12B4/3",
			"0D5/3 4B4/2 6G4/2- 8B4/6",
			"0A4/2. 4B4/2. 8D5/2 10E5/5",
			"0C#5/2. 4A4/2. 8E4/4",
		]),
		{
			key: "piano",
			name: "Disco Piano",
			presetId: "modern-grand-piano",
			volume: 0.62,
			write: comp({
				steps: [2, 6, 11, 14],
				oddSteps: [2, 6, 10, 13],
				from: 62,
				duration: 1,
			}),
		},
		{
			key: "strings",
			name: "Disco Strings",
			presetId: "modern-staccato-strings",
			volume: 1,
			pan: 0.15,
			modern: { sidechain: 0 },
			write: arpeggio({
				steps: [],
				oddSteps: [8, 10, 12, 13, 14],
				shape: [0, 1, 2, 3, 2],
				from: 69,
				duration: 1,
				velocity: 0.8,
			}),
		},
		{
			key: "piano-bass",
			name: "Piano Bass",
			presetId: "modern-grand-piano",
			volume: 0.62,
			write: discoBass,
		},
		subBass(discoBass),
		lightPercussion(
			softDrums({
				lowTap: { steps: [0, 4, 8, 12], level: 0.32 },
				hat: { steps: [2, 6, 10, 14], level: 0.38 },
				clap: { steps: [4, 12], level: 0.24 },
			})
		),
	],
});

// ─── DJ Cats: bright piano house ─────────────────────────────────────────────

const dropHook = "0A4/2. 2A4/2. 4C5/2 6A4/2- 8E4/4 12G4/3";
export const dj = buildSketch({
	key: "dj",
	title: "Purrfect Drop",
	bpm: 126,
	rootKey: "A",
	scale: "minor",
	chords:
		"Am7 | Fmaj7 | C | G | Am7 | Fmaj7 | Dm7 | E7 | Fmaj7 | G | Em7 | Am7 | Fmaj7 | G | Am7 | E7",
	parts: [
		cat(
			[
				dropHook,
				"0A4/2. 2A4/2. 4C5/2 6D5/2 8C5/6v",
				"0G4/2. 2G4/2. 4C5/2 6G4/2- 8E4/4 12D4/3",
				"0D4/2 2E4/2 4G4/3 8B4/6^",
				dropHook,
				"0A4/2. 2A4/2. 4C5/2 6D5/2 8E5/6~",
				"0D5/3 4C5/2 6A4/2- 8F4/4 12A4/3",
				"0G#4/3 4B4/3 8E4/6v",
				"0C5/6 6A4/2- 8F4/4 12A4/3",
				"0D5/6~ 6B4/2- 8G4/4 12B4/3",
				"0B4/3 4G4/2 6B4/2- 8E5/6~",
				"0C5/3 4B4/2- 6A4/2- 8E4/6",
				"0F4/2 2A4/2 4C5/3 8A4/4 12C5/3",
				"0G4/2 2B4/2 4D5/3 8B4/4 12D5/3",
				"0E5/3> 4D5/2 6C5/2 8A4/6",
				"0G#4/2. 4B4/2. 8E4/2 10G#4/2 12B4/3^",
			],
			{ envelope: { attack: 0.012, release: 0.08 } }
		),
		{
			key: "piano",
			name: "House Piano",
			presetId: "modern-grand-piano",
			volume: 0.62,
			write: comp({
				steps: [0, 3, 6, 10, 13],
				oddSteps: [0, 3, 6, 11, 14],
				from: 60,
				duration: 1,
			}),
		},
		{
			key: "pluck",
			name: "Party Pluck",
			presetId: "modern-future-pluck",
			volume: 0.42,
			pan: 0.15,
			modern: { sidechain: 0 },
			write: arpeggio({
				steps: [2, 6, 10, 14],
				shape: [0, 2, 1, 3],
				from: 69,
				duration: 1,
			}),
		},
		subBass(
			bassLine([
				[2, "root", 2],
				[6, "root", 2],
				[10, "root", 2],
				[14, "approach", 2],
			])
		),
		{
			key: "piano-bass",
			name: "Piano Bass",
			presetId: "modern-grand-piano",
			volume: 0.6,
			write: bassLine([
				[0, "root", 2],
				[6, "octave", 1],
				[8, "root", 2],
				[14, "approach", 1],
			]),
		},
		lightPercussion(
			softDrums({
				lowTap: { steps: [0, 4, 8, 12], level: 0.36 },
				openHat: { steps: [2, 6, 10, 14], level: 0.2 },
				clap: { steps: [4, 12], level: 0.26 },
			})
		),
	],
});

// ─── Cat Band: cheerful pop-rock ─────────────────────────────────────────────

const rockHook = "0G4/2. 2G4/2. 4B4/2 6D5/4> 12B4/3";
const rockBass = bassLine([
	[0, "root", 2],
	[4, "root", 2],
	[6, "root", 1],
	[8, "root", 2],
	[12, "fifth", 2],
	[14, "approach", 2],
]);
export const band = buildSketch({
	key: "band",
	title: "Nine Lives Rock",
	bpm: 144,
	rootKey: "G",
	scale: "major",
	chords: "G | D | Em | C | G | D | C | D | Em | C | G | D | Em | C | D7sus | D7",
	parts: [
		cat(
			[
				rockHook,
				"0A4/2. 2A4/2. 4F#4/2 6A4/6v",
				"0B4/2. 2B4/2. 4G4/2 6E4/4 12G4/3",
				"0E4/2 2G4/2 4C5/3 8B4/2 10G4/5",
				rockHook,
				"0A4/2. 2A4/2. 4D5/2 6A4/6~",
				"0C5/3 4B4/2 6A4/2- 8G4/4 12E4/3",
				"0F#4/2. 4A4/2. 8D5/6^",
				"0E5/4> 4D5/2 6B4/2- 8G4/4 12B4/3",
				"0C5/4 4B4/2 6G4/2- 8E4/4 12G4/3",
				"0B4/4 4D5/2 6B4/2- 8G4/6",
				"0A4/3 4F#4/2 6A4/2 8D5/6~",
				"0E5/4> 4D5/2 6B4/2- 8E5/4 12D5/3",
				"0C5/2 2D5/2 4E5/3 8C5/2 10G4/5",
				"0C5/2. 4A4/2. 8G4/2 10A4/2 12C5/3",
				"0D5/2. 4D5/2. 8F#4/2 10A4/2 12D5/3",
			],
			{ envelope: { attack: 0.012, release: 0.09 } }
		),
		{
			key: "piano",
			name: "Rock Piano",
			presetId: "modern-grand-piano",
			volume: 0.66,
			write: comp({
				steps: [0, 4, 6, 10, 12],
				oddSteps: [0, 4, 8, 10, 14],
				from: 59,
				duration: 2,
			}),
		},
		{
			key: "strings",
			name: "Chugging Strings",
			presetId: "modern-staccato-strings",
			volume: 0.8,
			pan: 0.15,
			modern: { sidechain: 0 },
			write: comp({
				steps: [0, 2, 4, 6, 8, 10, 12, 14],
				from: 48,
				duration: 1,
				velocity: 0.75,
				rest: [0, 1, 2, 3],
			}),
		},
		{
			key: "harp-solo",
			name: "Harp Fill",
			presetId: "modern-harp",
			volume: 0.5,
			write: melody([
				...Array<string>(7).fill(""),
				"8D5/1 9F#5/1 10A5/1 11F#5/1 12D6/3",
				...Array<string>(8).fill(""),
			]),
		},
		{
			key: "piano-bass",
			name: "Piano Bass",
			presetId: "modern-grand-piano",
			volume: 0.72,
			write: rockBass,
		},
		subBass(rockBass),
		lightPercussion(
			softDrums({
				lowTap: { steps: [0, 6, 8], level: 0.38 },
				clap: { steps: [4, 12], level: 0.3 },
				hat: { steps: [0, 2, 4, 6, 8, 10, 12, 14], level: 0.28 },
			})
		),
	],
});
