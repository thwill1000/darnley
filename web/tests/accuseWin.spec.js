import { describe, it, expect, beforeAll, beforeEach } from 'vitest';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import {
  parseClues, parseMessages, parseMsgFile, parseObjects, parseQuestions, parseReplacements,
} from '../src/data.js';
import { handleNewAccusation, SUSPECT_TAGS } from '../src/accuse.js';
import { createState, setFlag } from '../src/state.js';

// Regression test: the win check in handleNewAccusation() must work with the
// REAL '!questions' data. accuse.spec.js uses a synthetic Q_11 pattern of plain
// 'arthur', whereas the real line is "Q_11|arthur|fiance", whose pattern is
// "arthur|fiance". MMBasic compares against Field$(questions$(11), 2, "|"),
// i.e. just the first alternative, "arthur".

const DATA_DIR = join(dirname(fileURLToPath(import.meta.url)), '..', 'data');

let gameData;

beforeAll(() => {
  const advent = readFileSync(join(DATA_DIR, 'advent.dat'), 'utf8');
  const msgFile = (name) => parseMsgFile(readFileSync(join(DATA_DIR, name), 'utf8'));
  gameData = {
    clues: parseClues(advent),
    questions: parseQuestions(advent),
    replacements: parseReplacements(advent),
    objects: parseObjects(advent),
    messages: parseMessages(readFileSync(join(DATA_DIR, 'messages.dat'), 'utf8')),
    msgFiles: new Map([
      ['P_ARTHUR_CONISTON', msgFile('p_arthur_coniston.msg')],
      ['P_SARAH_DARNLEY', msgFile('p_sarah_darnley.msg')],
    ]),
  };
});

function fakeUI(answers) {
  const queue = [...answers];
  const out = [];
  const images = [];
  return {
    out, images,
    printLine: (t = '') => out.push(t),
    printHtml: (h) => out.push(h.replace(/<[^>]*>/g, '')),
    printFail: (t) => out.push(t),
    setImage: (...args) => images.push(args),
    scrollToElement: () => {},
    readLine: async () => queue.shift() ?? '',
  };
}

let state;

beforeEach(() => {
  state = createState(gameData.locations?.length ?? 30);
  state.cheat = true; // lets SAY reach the accused wherever they are
  setFlag(state, 'new_accuse');
  setFlag(state, 'all_clues');
});

describe('Q_11 in the real data', () => {
  it('has a first alternative that is a suspect tag (the culprit)', () => {
    const q11 = gameData.questions.find((q) => q.id === 'Q_11');
    const culprit = q11.pattern.split('|')[0];
    expect(SUSPECT_TAGS).toContain(culprit);
    expect(culprit).toBe('arthur');
  });
});

describe('handleNewAccusation() win check against the real data', () => {
  it('accusing Arthur with every answer correct wins', async () => {
    setFlag(state, 'accuse_arthur');
    const ui = fakeUI(['succeed']);

    const result = await handleNewAccusation(gameData, state, ui, () => 0);

    expect(result).toEqual({ quit: true });
    expect(ui.images).toEqual([['END_SCREEN', 'THE END']]);
  });

  it('accusing anyone else with every answer correct does not win', async () => {
    for (const tag of SUSPECT_TAGS.filter((t) => t !== 'arthur')) {
      const s = createState(30);
      s.cheat = true;
      setFlag(s, 'new_accuse');
      setFlag(s, 'all_clues');
      setFlag(s, `accuse_${tag}`);
      const ui = fakeUI(['succeed']);

      // Only Arthur and Sarah have .msg files loaded here, so others fall back to
      // the generic SAY failure text - that's fine, we only care about the result.
      const result = await handleNewAccusation(gameData, s, ui, () => 0);

      expect(result, `accused ${tag}`).toEqual({ redescribe: true });
      expect(ui.images, `accused ${tag}`).toEqual([]);
    }
  });
});
