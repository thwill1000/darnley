import { beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import { parseMessages, parseMsgFile, parseReplacements, renderBody } from '../src/data.js';
import { parseCommand } from '../src/words.js';
import { verbSay } from '../src/engine.js';

const __dirname = dirname(fileURLToPath(import.meta.url));
const DATA_DIR = join(__dirname, '..', 'data');
const FIXTURE_PATH = join(__dirname, '..', '..', 'shared', 'testdata', 'dialogue-matching.tsv');
const ROOM = 'LOC001_BATHROOM';

const SUSPECTS = {
  template: { id: 'P_TEMPLATE_SUSPECT', name: 'Template Suspect', pattern: 'template suspect' },
  arthur: { id: 'P_ARTHUR_CONISTON', name: 'Arthur Coniston', pattern: 'arthur' },
  bagsby: { id: 'P_NORAH_BAGSBY', name: 'Norah Bagsby', pattern: 'bagsby maid' },
  billingsgate: { id: 'P_ARNOLD_BILLINGSGATE', name: 'Arnold Billingsgate', pattern: 'billingsgate butler' },
  chester: { id: 'P_CHESTER_CAT', name: 'Chester', pattern: 'cat ginger chester' },
  constable: { id: 'P_POLICE_CONSTABLE', name: 'Police constable', pattern: 'officer police policeman' },
  goodbody: { id: 'P_MILDRED_GOODBODY', name: 'Mildred Goodbody', pattern: 'goodbody cook' },
  mellors: { id: 'P_RONALD_MELLORS', name: 'Ronald Mellors', pattern: 'mellors gamekeeper' },
  millicent: { id: 'P_MILLICENT_DARNLEY', name: 'Millicent Darnley', pattern: 'millicent' },
  redvers: { id: 'P_REDVERS_SLINGSBY', name: 'Sir Redvers Slingsby', pattern: 'redvers' },
  sarah: { id: 'P_SARAH_DARNLEY', name: 'Sarah Darnley', pattern: 'sarah' },
};

function parseDialogueFixture(text) {
  const cases = [];
  const ids = new Set();
  let group = '';

  for (const [index, line] of text.split(/\r?\n/).entries()) {
    const lineNumber = index + 1;
    if (!line.trim() || line.trimStart().startsWith('#')) continue;

    if (!line.includes('\t')) {
      group = line;
      continue;
    }

    const fields = line.split('\t');
    if (fields.length !== 6) {
      throw new Error(`Dialogue fixture line ${lineNumber}: expected 6 tab-separated fields`);
    }

    const [id, speaker, flagsText, command, mode, expected] = fields;
    if (!group) throw new Error(`Dialogue fixture line ${lineNumber}: case appears before a group`);
    if (!id || !speaker || !command || !mode || !expected) {
      throw new Error(`Dialogue fixture line ${lineNumber}: required field is empty`);
    }
    if (!flagsText) {
      throw new Error(`Dialogue fixture line ${lineNumber}: use "<no flags>" when no flags are required`);
    }
    if (ids.has(id)) throw new Error(`Dialogue fixture line ${lineNumber}: duplicate case id "${id}"`);
    if (!Object.hasOwn(SUSPECTS, speaker)) {
      throw new Error(`Dialogue fixture line ${lineNumber}: unknown speaker "${speaker}"`);
    }
    if (!['exact', 'prefix', 'contains'].includes(mode)) {
      throw new Error(`Dialogue fixture line ${lineNumber}: unknown match mode "${mode}"`);
    }

    const flags = flagsText === '<no flags>' ? [] : flagsText.split(',').map((flag) => flag.trim());
    if (flags.some((flag) => !flag)) {
      throw new Error(`Dialogue fixture line ${lineNumber}: flags must be "<no flags>" or comma-separated non-empty names`);
    }

    ids.add(id);
    cases.push({ group, id, speaker, flags, command, mode, expected });
  }

  return cases;
}

const dialogueCases = parseDialogueFixture(readFileSync(FIXTURE_PATH, 'utf8'));

let replacements;
let messages;
let msgFiles;
let objects;
let flags;

beforeAll(() => {
  replacements = parseReplacements(readFileSync(join(DATA_DIR, 'advent.dat'), 'utf8'));
  messages = parseMessages(readFileSync(join(DATA_DIR, 'messages.dat'), 'utf8'));
  msgFiles = new Map();
  for (const suspect of Object.values(SUSPECTS)) {
    const text = readFileSync(join(DATA_DIR, `${suspect.id.toLowerCase()}.msg`), 'utf8');
    msgFiles.set(suspect.id, parseMsgFile(text));
  }
});

beforeEach(() => {
  flags = new Set();
});

function target(key) {
  const suspect = SUSPECTS[key];
  objects = [{ ...suspect, location: ROOM, isPerson: true }];
}

function respond(command) {
  const parsed = parseCommand(`say ${command}`);
  expect(parsed.failed).toBe(false);
  const result = verbSay(objects, msgFiles, messages, parsed.words, replacements, ROOM, flags);
  expect(result.success).toBe(true);
  let body = renderBody(result.entry.body).trimEnd();
  if (body.startsWith('"')) body = body.slice(1);
  if (body.endsWith('"')) body = body.slice(0, -1);
  return body;
}

function runDialogueCase(testCase) {
  target(testCase.speaker);
  flags = new Set(testCase.flags);
  const actual = respond(testCase.command);

  switch (testCase.mode) {
    case 'exact':
      expect(actual).toBe(testCase.expected);
      break;
    case 'prefix':
      expect(actual.slice(0, testCase.expected.length)).toBe(testCase.expected);
      break;
    case 'contains':
      expect(actual).toContain(testCase.expected);
      break;
    default:
      throw new Error(`Unsupported dialogue match mode "${testCase.mode}"`);
  }
}

const groups = new Map();
for (const testCase of dialogueCases) {
  if (!groups.has(testCase.group)) groups.set(testCase.group, []);
  groups.get(testCase.group).push(testCase);
}

for (const [group, cases] of groups) {
  describe(group, () => {
    for (const testCase of cases) {
      it(testCase.id, () => runDialogueCase(testCase));
    }
  });
}
