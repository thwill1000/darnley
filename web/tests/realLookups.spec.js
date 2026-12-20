import { describe, it, expect, beforeAll } from 'vitest';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import {
  parseAdditionalExits, parseClues, parseLocations, parseMessages, parseObjects, parseReplacements,
} from '../src/data.js';
import { verbExamine, verbGo } from '../src/engine.js';
import { handleNewClue } from '../src/clues.js';
import { createState } from '../src/state.js';
import { parseCommand } from '../src/words.js';

const DATA_DIR = join(dirname(fileURLToPath(import.meta.url)), '..', 'data');

const ORCHARD = 'LOC002_ORCHARD';
const TERRACE = 'LOC006_TERRACE';
const STUDY = 'LOC007_COLONELS_STUDY';
const HALL = 'LOC008_HALL';
const KITCHEN = 'LOC009_KITCHEN';
const PANTRY = 'LOC010_BUTLERS_PANTRY';
const COTTAGE = 'LOC023_GAMEKEEPERS_COTTAGE';
const SERVANTS = 'LOC026_SERVANTS_QUARTERS';
const MASTER_BEDROOM = 'LOC027_MASTER_BEDROOM';
const WEST_GUEST = 'LOC030_WEST_GUEST_ROOM';

let locations, additionalExits, objects, replacements, clues, messages;

beforeAll(() => {
  const advent = readFileSync(join(DATA_DIR, 'advent.dat'), 'utf8');
  messages = parseMessages(readFileSync(join(DATA_DIR, 'messages.dat'), 'utf8'));
  locations = parseLocations(advent);
  additionalExits = parseAdditionalExits(advent);
  objects = parseObjects(advent);
  replacements = parseReplacements(advent);
  clues = parseClues(advent);
});

const location = (id) => locations.find((l) => l.id === id);
const go = (room, input) =>
  verbGo(location(room), locations, additionalExits, parseCommand(input).words, replacements);
const examine = (room, input, flags = new Set()) =>
  verbExamine(objects, messages, parseCommand(input).words, replacements, location(room),
    locations, additionalExits, flags);

describe('the orchard/terrace gates', () => {
  it.each([
    [ORCHARD, 'ORCHARD_TO_TERRACE'],
    [TERRACE, 'TERRACE_TO_ORCHARD'],
  ])('"go gate" from %s is blocked with %s', (room, blocked) => {
    expect(go(room, 'go gate')).toMatchObject({ success: false, room, blocked });
  });

  it.each([
    [ORCHARD, 'examine gate', 'OBJ267_GATE_ORCHARD'],
    [ORCHARD, 'examine wall', 'OBJ267_GATE_ORCHARD'],
    [ORCHARD, 'examine door', 'OBJ267_GATE_ORCHARD'],
    [TERRACE, 'examine gate', 'OBJ268_GATE_TERRACE'],
  ])('in %s, "%s" examines %s', (room, input, id) => {
    const result = examine(room, input);
    expect(result.success).toBe(true);
    expect(result.object.id).toBe(id);
  });

  it('both room descriptions mark the gate as a green link', () => {
    for (const id of [ORCHARD, TERRACE]) {
      expect(messages.get(id)[0].body.join(' ')).toContain('[[green:gate]]');
    }
  });
});

describe('glass in the study', () => {
  it.each([
    ['examine glass', 'OBJ233_SHATTERED_GLASS'],
    ['examine broken glass', 'OBJ233_SHATTERED_GLASS'],
    ['examine shattered glass', 'OBJ233_SHATTERED_GLASS'],
    ['examine shattered pane', 'OBJ232_FRENCH_WINDOW_STUDY'],
    ['examine broken pane', 'OBJ232_FRENCH_WINDOW_STUDY'],
    ['examine port glass', 'OBJ228_PORT_GLASS'],
    ['examine window', 'OBJ232_FRENCH_WINDOW_STUDY'],
    ['examine broken window', 'OBJ232_FRENCH_WINDOW_STUDY'],
    ['examine pane', 'OBJ232_FRENCH_WINDOW_STUDY'],
    ['examine hole', 'OBJ232_FRENCH_WINDOW_STUDY'],
  ])('"%s" examines %s', (input, id) => {
    const result = examine(STUDY, input);
    expect(result.success).toBe(true);
    expect(result.object.id).toBe(id);
  });
});

describe('the pantry curtain and beds', () => {
  it.each([
    [PANTRY, 'examine curtain', 'OBJ269_PANTRY_CURTAIN', 'A curtain on a rail screens off part of the room.'],
    [PANTRY, 'examine bed', 'OBJ269_PANTRY_CURTAIN', 'A curtain on a rail screens off part of the room.'],
    [MASTER_BEDROOM, 'examine bed', 'OBJ213_BED_MASTER', 'The bed is large and ornate'],
  ])('in %s, "%s" examines %s', (room, input, id, expectedPrefix) => {
    const result = examine(room, input);
    expect(result.success).toBe(true);
    expect(result.object.id).toBe(id);
    expect(result.entry.body.join(' ').startsWith(expectedPrefix)).toBe(true);
  });
});

describe('cottage cigarette ends', () => {
  it('is one of the clues', () => {
    expect(clues).toContain('x_cigarette_ends_gc');
    expect(clues).toHaveLength(12);
  });

  it('examining them provides the flag and new_clue, and the count is announced', () => {
    const result = examine(COTTAGE, 'examine cigarette ends');
    expect(result.object.id).toBe('OBJ250_CIGARETTE_ENDS_GC');
    expect(result.entry.provides).toEqual(expect.arrayContaining(['x_cigarette_ends_gc', 'new_clue']));

    const state = createState(locations.length);
    for (const token of result.entry.provides) state.flags.add(token);
    expect(handleNewClue(state, clues)).toContain(`1 of ${clues.length} clues`);
  });
});

describe('doors, keys, dust and letters', () => {
  it.each([
    [STUDY, 'examine doors', 'OBJ271_STUDY_DOORS'],
    [STUDY, 'examine key', 'OBJ271_STUDY_DOORS'],
    [STUDY, 'examine locked door', 'OBJ271_STUDY_DOORS'],
    [KITCHEN, 'examine door', 'OBJ272_KITCHEN_DOOR'],
    [KITCHEN, 'examine back door', 'OBJ272_KITCHEN_DOOR'],
    [WEST_GUEST, 'examine dust', 'OBJ273_DUST'],
    [SERVANTS, 'examine letters', 'OBJ219_CORRESPONDENCE'],
    [HALL, 'examine door', 'OBJ270_FRONT_DOOR'],
  ])('in %s, "%s" examines %s', (room, input, id) => {
    const result = examine(room, input);
    expect(result.success).toBe(true);
    expect(result.object.id).toBe(id);
  });

  it('"examine outside" in the kitchen still suggests GO', () => {
    expect(examine(KITCHEN, 'examine outside').message).toBe('Try `GO OUTSIDE`.');
  });
});
