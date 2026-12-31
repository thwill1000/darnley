import { describe, it, expect, beforeAll } from 'vitest';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import {
  HELP_TEXT_ID,
  parseLocations,
  parseAdditionalExits,
  parseObjects,
  parseReplacements,
  parseQuestions,
  parseClues,
  parseMessages,
  renderBody,
  extractSection,
} from '../src/data.js';

const __dirname = dirname(fileURLToPath(import.meta.url));
const ADVENT_DAT_PATH = join(__dirname, '..', 'data', 'advent.dat');
const MESSAGES_DAT_PATH = join(__dirname, '..', 'data', 'messages.dat');

let adventText;
let messagesText;

beforeAll(() => {
  adventText = readFileSync(ADVENT_DAT_PATH, 'utf8');
  messagesText = readFileSync(MESSAGES_DAT_PATH, 'utf8');
});

describe('extractSection()', () => {
  it('throws if the section header is not present', () => {
    expect(() => extractSection('!locations\nfoo', '!nope')).toThrow(
      'Section not found: !nope',
    );
  });

  it('skips blank lines and "#" comments, stops at the next "!" section', () => {
    const text = ['!a', '# comment', '', 'one', 'two', '!b', 'three'].join('\n');
    expect(extractSection(text, '!a')).toEqual(['one', 'two']);
  });
});

describe('parseLocations()', () => {
  it('parses exactly 30 locations', () => {
    expect(parseLocations(adventText)).toHaveLength(30);
  });

  it('parses the first location, a single-exit room', () => {
    const locations = parseLocations(adventText);
    expect(locations[0]).toEqual({
      id: 'LOC001_BATHROOM',
      name: 'bathroom',
      pattern: 'bathroom',
      exits: ['LOC025_LANDING'],
    });
  });

  it('parses a location with several exits (the Hall)', () => {
    const locations = parseLocations(adventText);
    const hall = locations.find((loc) => loc.id === 'LOC008_HALL');
    expect(hall).toEqual({
      id: 'LOC008_HALL',
      name: 'hall',
      pattern: 'hall',
      exits: [
        'LOC014_DINING_ROOM',
        'LOC015_MUSIC_ROOM',
        'LOC017_DRIVE',
        'LOC007_COLONELS_STUDY',
        'LOC013_LOUNGE',
        'LOC025_LANDING',
      ],
    });
  });

  it('parses the last location', () => {
    const locations = parseLocations(adventText);
    expect(locations.at(-1)).toEqual({
      id: 'LOC030_WEST_GUEST_ROOM',
      name: 'west guest room',
      pattern: 'west guest',
      exits: ['LOC025_LANDING'],
    });
  });
});

describe('parseAdditionalExits()', () => {
  it('parses exactly 15 additional exits', () => {
    expect(parseAdditionalExits(adventText)).toHaveLength(15);
  });

  it('parses the drive-to-hall additional exit', () => {
    const exits = parseAdditionalExits(adventText);
    expect(exits[0]).toEqual({
      from: 'LOC017_DRIVE',
      pattern: 'house manor inside in',
      to: 'LOC008_HALL',
    });
  });

  it('parses the landing-to-hall "down" additional exit', () => {
    const exits = parseAdditionalExits(adventText);
    const downExit = exits.find((e) => e.from === 'LOC025_LANDING');
    expect(downExit).toEqual({
      from: 'LOC025_LANDING',
      pattern: 'down downstairs',
      to: 'LOC008_HALL',
    });
  });

  it('leaves the west guest room unblocked from the landing', () => {
    const landing = parseLocations(adventText).find((loc) => loc.id === 'LOC025_LANDING');
    expect(landing.exits).toContain('LOC030_WEST_GUEST_ROOM');
    const blocking = parseAdditionalExits(adventText).filter((e) => e.to === 'LOC030_WEST_GUEST_ROOM');
    expect(blocking).toEqual([]);
  });
});

describe('parseObjects()', () => {
  it('parses exactly 79 objects (including the 11 people)', () => {
    expect(parseObjects(adventText)).toHaveLength(79);
  });

  it('parses the first object, a person', () => {
    const objects = parseObjects(adventText);
    expect(objects[0]).toEqual({
      id: 'P_SARAH_DARNLEY',
      name: 'Sarah Darnley',
      pattern: 'sarah',
      location: 'LOC028_MORNING_ROOM',
      flag: 2,
      weight: 100,
      isTakeable: false,
      isPerson: true,
    });
  });

  it('parses a takeable object', () => {
    const objects = parseObjects(adventText);
    const revolver = objects.find((o) => o.id === 'OBJ203_REVOLVER');
    expect(revolver).toEqual({
      id: 'OBJ203_REVOLVER',
      name: 'revolver',
      pattern: 'gun revolver',
      location: 'LOC005_ORNAMENTAL_POND',
      flag: 1,
      weight: 1,
      isTakeable: true,
      isPerson: false,
    });
  });

  it('parses a non-takeable, non-person scenery object', () => {
    const objects = parseObjects(adventText);
    const pond = objects.find((o) => o.id === 'OBJ201_POND');
    expect(pond.flag).toBe(0);
    expect(pond.isTakeable).toBe(false);
    expect(pond.isPerson).toBe(false);
  });

  it('counts exactly 13 flag-2 "person" objects (suspects/body/constable plus the rook and horse)', () => {
    const objects = parseObjects(adventText);
    expect(objects.filter((o) => o.isPerson)).toHaveLength(13);
  });
});

describe('parseReplacements()', () => {
  it('parses all 101 replacement lines from the game data', () => {
    expect(parseReplacements(adventText)).toHaveLength(101);
  });

  it('preserves file order and keeps repeated canonicals as separate entries', () => {
    const text = `!replacements
argue|argued|argument
see|saw
argue|row|quarrel
!questions`;
    expect(parseReplacements(text)).toEqual([
      { canonical: 'argue', aliases: ['argued', 'argument'] },
      { canonical: 'see', aliases: ['saw'] },
      { canonical: 'argue', aliases: ['row', 'quarrel'] },
    ]);
  });

  it('parses the 2nd replacement entry, mapping aliases back to "argue"', () => {
    const replacements = parseReplacements(adventText);
    expect(replacements[1]).toEqual({
      canonical: 'announce',
      aliases: ['announces', 'announced', 'announcing', 'announcement'],
    });
  });
});

describe('parseQuestions()', () => {
  it('parses exactly 13 questions', () => {
    expect(parseQuestions(adventText)).toHaveLength(13);
  });

  it('parses a question with a two-alternative pattern', () => {
    const questions = parseQuestions(adventText);
    expect(questions[0]).toEqual({ id: 'Q_1', pattern: 'mellors|gamekeeper' });
  });

  it('parses the final question, whose pattern contains its own "+"/OR-group syntax', () => {
    const questions = parseQuestions(adventText);
    expect(questions.at(-1)).toEqual({
      id: 'Q_13',
      pattern: '+(millicent/her/daughter) +(marriage/engagement/inheritance/money/fortune) | +refuse +(marriage/engagement)',
    });
  });
});

describe('parseClues()', () => {
  it('parses exactly 12 clues', () => {
    expect(parseClues(adventText)).toHaveLength(12);
  });

  it('parses the clue tokens in file order', () => {
    expect(parseClues(adventText)).toEqual([
      'x_cigarette_ends_sh',
      'x_handkerchief',
      'x_gramophone',
      'x_revolver',
      'x_cheroot_butt',
      'x_boots',
      'x_letter',
      'x_newspaper',
      'x_gunrack',
      'x_stone',
      'x_cigarette_ends_gc',
      'x_footprints_kg',
    ]);
  });
});

describe('parseMessages()', () => {
  it('parses 142 unique tags, 145 entries total (a few tags have more than one entry)', () => {
    const messages = parseMessages(messagesText);
    expect(messages.size).toBe(142);
    let totalEntries = 0;
    for (const entries of messages.values()) totalEntries += entries.length;
    expect(totalEntries).toBe(145);
  });

  it('parses INTRO as a single entry with no directives', () => {
    const messages = parseMessages(messagesText);
    const entries = messages.get('INTRO');
    expect(entries).toHaveLength(1);
    expect(entries[0].requires).toEqual([]);
    expect(entries[0].provides).toEqual([]);
    expect(entries[0].body).toHaveLength(22);
  });

  it('advertises RESTART, not QUIT, in HELP text', () => {
    const messages = parseMessages(messagesText);
    const [entry] = messages.get(HELP_TEXT_ID);
    const help = renderBody(entry.body);
    expect(help).toContain('[[green:RESTART]]');
    expect(help).not.toContain('[[green:QUIT]]');
  });

  it('advertises DOWNLOAD in the web HELP text', () => {
    const messages = parseMessages(messagesText);
    const [entry] = messages.get(HELP_TEXT_ID);
    expect(renderBody(entry.body)).toContain('[[green:DOWNLOAD]]');
  });

  it('round-trips INTRO through renderBody() to its expected multi-paragraph text', () => {
    const messages = parseMessages(messagesText);
    const [entry] = messages.get('INTRO');

    const expected = [
      "You have been summoned to Darnley Park one winter's day to investigate the murder of Colonel Sebastian Darnley, shot some time the previous evening.",
      '',
      'The suspects are:',
      '',
      "  [[green:Sarah Darnley]]        - the deceased's wife",
      "  [[green:Millicent Darnley]]    - the deceased's daughter",
      '  [[green:Arthur Coniston]]      - fiance of Millicent',
      '  [[green:Sir Redvers Slingsby]] - friend of the deceased',
      '  [[green:Arnold Billingsgate]]  - the butler',
      '  [[green:Mildred Goodbody]]     - the cook',
      '  [[green:Norah Bagsby]]         - the housemaid',
      '  [[green:Ronald Mellors]]       - the gamekeeper',
      '',
      "You are free to search the house and grounds and to question the suspects. Examination of the scene and skilful interrogation will yield sufficient information to solve the mystery. And mystery it is! The body of Colonel Darnley was found in his study, the doors and window of which were all locked from the inside. The only keys were in the possession of the Colonel and his faithful butler.",
      '',
      '[[green:How could the sealed-room murder be committed?]]',
    ].join('\n');

    expect(renderBody(entry.body)).toBe(expected);
  });

  it('parses a "!provides"-only entry (OBJ201_POND)', () => {
    const messages = parseMessages(messagesText);
    const [entry] = messages.get('OBJ201_POND');
    expect(entry.requires).toEqual([]);
    expect(entry.provides).toEqual(['x_pond']);
  });

  it('parses both "!requires" and "!provides" together (OBJ203_REVOLVER)', () => {
    const messages = parseMessages(messagesText);
    const [entry] = messages.get('OBJ203_REVOLVER');
    expect(entry.requires).toEqual(['x_pond']);
    expect(entry.provides).toEqual(['x_revolver', 'new_clue']);
  });

  it('keeps multiple entries for the same tag, in file order (OBJ259_HORSE_SAY_RESPONSE)', () => {
    const messages = parseMessages(messagesText);
    const entries = messages.get('OBJ259_HORSE_SAY_RESPONSE');
    expect(entries).toHaveLength(2);
    expect(entries[0].requires).toEqual(['horse_talked']);
    expect(entries[0].provides).toEqual([]);
    expect(entries[1].requires).toEqual([]);
    expect(entries[1].provides).toEqual(['horse_talked']);
  });

  it('keeps a gated entry and its unconditional fallback distinct (OBJ259_HORSE_SAY_RESPONSE)', () => {
    const messages = parseMessages(messagesText);
    const entries = messages.get('OBJ259_HORSE_SAY_RESPONSE');
    expect(entries).toHaveLength(2);
    expect(entries[0].requires).toEqual(['horse_talked']);
    expect(entries[1].provides).toEqual(['horse_talked']);
  });
});

describe('renderBody()', () => {
  it('joins a single-line body with no trailing newline', () => {
    expect(renderBody(['Plain text.'])).toBe('Plain text.');
  });

  it('joins consecutive lines with a single space', () => {
    expect(renderBody(['one', 'two', 'three'])).toBe('one two three');
  });

  it('forces a hard break at a line ending in "@", stripping the "@"', () => {
    expect(renderBody(['first@', 'second'])).toBe('first\nsecond');
  });

  it('renders a lone "@" line as a blank line', () => {
    expect(renderBody(['first@', '@', 'second'])).toBe('first\n\nsecond');
  });
});
