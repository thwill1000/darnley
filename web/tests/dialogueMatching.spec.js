import { describe, it, expect, beforeAll, beforeEach } from 'vitest';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import { parseMessages, parseMsgFile, parseReplacements, renderBody } from '../src/data.js';
import { parseCommand } from '../src/words.js';
import { verbSay } from '../src/engine.js';

const __dirname = dirname(fileURLToPath(import.meta.url));
const DATA_DIR = join(__dirname, '..', 'data');
const ROOM = 'LOC001_BATHROOM';

// Real ids and (from advent.dat) real object patterns, so that comma-addressed
// commands ("Mildred, where were you...") resolve the target as in the game.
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

let replacements;
let messages;
let msgFiles;

let objects;
let flags;

beforeAll(() => {
  replacements = parseReplacements(readFileSync(join(DATA_DIR, 'advent.dat'), 'utf8'));
  messages = parseMessages(readFileSync(join(DATA_DIR, 'messages.dat'), 'utf8'));
  msgFiles = new Map();
  for (const s of Object.values(SUSPECTS)) {
    const text = readFileSync(join(DATA_DIR, `${s.id.toLowerCase()}.msg`), 'utf8');
    msgFiles.set(s.id, parseMsgFile(text));
  }
});

beforeEach(() => {
  flags = new Set();
  target('template');
});

/** Puts the named suspect alone in the current room (mirrors replacing objects$(9)). */
function target(key) {
  const s = SUSPECTS[key];
  objects = [{ ...s, location: ROOM, isPerson: true }];
}

/** Replaces the flag set (mirrors reset_flags()). */
function resetFlags(...tokens) {
  flags = new Set(tokens);
}

/** Runs "say <cmd>" and returns the raw rendered body of the response. */
function respond(cmd) {
  const parsed = parseCommand('say ' + cmd);
  expect(parsed.failed).toBe(false);
  const result = verbSay(objects, msgFiles, messages, parsed.words, replacements, ROOM, flags);
  expect(result.success).toBe(true);
  return renderBody(result.entry.body);
}

/**
 * Asserts the response body is exactly "<expected>" (quoted), or with
 * partial, merely starts with it (unquoted-start when the actual body
 * opens with narration rather than a quote mark).
 */
function assertResponse(cmd, expected, partial = false) {
  const text = respond(cmd);
  if (partial) {
    const wanted = text.startsWith('"') ? '"' + expected : expected;
    expect(text.slice(0, wanted.length)).toBe(wanted);
  } else {
    expect(text).toBe('"' + expected + '"');
  }
}

/** Asserts the response body exactly matches expected (no quoting assumptions). */
function assertResponseExactEquals(cmd, expected) {
  expect(respond(cmd)).toBe(expected);
}

/** Asserts every command in cmds gives the same (full) response. */
function all(expected, cmds) {
  for (const cmd of cmds) assertResponse(cmd, expected);
}

describe('verbSay() against the real template/suspect .msg files', () => {
  it('Good morning.', () => {
    all('greeting response', [
      'hello',
      'hi there',
      'good morning',
      'afternoon',
      'evening',
      'warm greetings'
    ]);

    // Use of time words that shouldn't trigger the greeting
    // - they are questions about events, not greetings.
    all('unhandled question response', [
      'Did you see anything this morning?',
      'Did you see anything this afternoon?',
      'Did you see anything this evening?'
    ]);
  });

  it('Who are you? / What\'s your name?', () => {
    all('who are you response', [
      'who are you', 'Who are you?', "what's your name", 'what is your name',
      'what are you called', 'what do they call you',
    ]);

    target('arthur');
    assertResponse('who are you', 'Arthur Coniston, old boy', true);
    assertResponse("what's your name", 'Arthur Coniston, old boy', true);
  });

  it('Who am I? / What\'s my name?', () => {
    all('who am i response', [
      'who am I', 'Who am I?', 'do you know who I am', "what's my name",
      'what is my name', 'do you know my name',
    ]);

    target('arthur');
    assertResponse('who am I', 'The chap they sent to sort this out', true);
    assertResponse("what's my name", 'The chap they sent to sort this out', true);
  });

  it("Bit cold isn't it?", () => {
    all('weather response', [
      'When did it snow?',
      'When did the snow start?',
      'When did the snow end?',
      'When did the snow begin?',
      'When did the snow finish?',
      'When did it start snowing?',
      'When did it stop snowing?',
      'What time did it snow?',
      'What time did the snow start?',
      'Did it snow yesterday?',
      'Did it snow last night?',
      'Did it snow yesterday evening?',
      'Did it snow yesterday afternoon?',
      'Did you see anything suspicious in the snow last night?',
      "it's cold today",
      "bit cold isn't it",
      'what dreadful weather',
      'all this snow',
      'freezing cold out there',
      "some weather we're having",
    ]);

    target('arthur');
    assertResponse('When did it snow?', "Beastly cold, isn't it. It started coming down", true);
    target('sarah');
    assertResponse('When did it snow?', 'Dreadfully cold. It snowed heavily from about the middle of the afternoon', true);
    target('millicent');
    assertResponse('When did it snow?', "Isn't it awful? It began snowing soon after Arthur and I came in", true);
    target('redvers');
    assertResponse('When did it snow?', 'Damnable. It was coming down when I arrived', true);
    target('billingsgate');
    assertResponse('When did it snow?', 'Bitter, sir, quite bitter. It began to snow a little after 3:00 pm', true);
    target('goodbody');
    assertResponse('W;hen did it snow?', 'Cold enough to freeze the milk, dear. It came down thick', true);
    target('bagsby')
    assertResponse('When did it snow?', 'Ever so cold, sir. It snowed ever so hard', true);
    target('mellors');
    assertResponse('When did it snow?', 'Cold. Came on about three yesterday', true);
    target('constable');
    assertResponse('When did it snow?', 'Bitter, sir. It was lying thick', true);
  });

  it('What happened last night?', () => {
    all('events response', [
      'tell me about last night',
      'what happened last night',
      'describe what happened yesterday',
      'walk me through the events of that night',
      'run me through the events of the murder',
      'Did you see anything last night?',
      'Redvers what happened',
    ]);
  });

  it('Why are you here?', () => {
    all('why here response', ['why are you here', 'why are you visiting', 'what brings you here']);

    target('arthur');
    assertResponse('why are you here', 'I was down for the weekend to ask the old boy', true);

    target('redvers');
    assertResponse('why are you here', 'Business. Damned inconvenient business', true);
    resetFlags('x_newspaper');
    assertResponse('why are you here', 'Business. Damned inconvenient business', true);
  });

  it('What were you doing at the time of the murder?', () => {
    all('alibi response', [
      'alibi',
      "What's your alibi?",
      'Give me your alibi',
      'Do you have an alibi?',
      'What alibi can you give me?',
      'What were you doing at the time of the murder?',
      'Where were you at the time of the murder?',
      'What did you do yesterday evening?',
      'Where were you at 10:30?',
      'Did you sleep well?',
      "Where were you last night?",
      "Where were you yesterday evening?",
      "When did you go to bed?",
    ]);

    target('billingsgate');
    assertResponse('Where were you at 10:30?', 'I was with Mrs. Goodbody and young Norah, in the kitchen', true);

    target('goodbody');
    assertResponse('Where were you at the time of the murder?', 'We was all three together', true);
  });

  it('Can anyone confirm your alibi?', () => {
    all('alibi confirm response', [
      'Can anyone confirm your alibi?', 'Did anyone see you at 11:30?', 'Can anyone corroborate that?',
      'Is there a witness to confirm it?', 'Were you alone the whole time?',
    ]);
  });

  it('Where did Redvers sleep?', () => {
    all('redvers sleeping response', [
      'Where did Redvers sleep?', 'Where is Slingsby staying?', 'Did Redvers sleep well?',
    ]);
    const cases = [
      ['redvers', "The servants' quarters, damn it."],
      ['billingsgate', "In the servants' quarters, sir"],
      ['goodbody', 'In our room, dear'],
      ['bagsby', 'In our room, sir.'],
      ['sarah', "In the servants' quarters, I'm afraid."],
      ['millicent', "The servants' quarters, I think"],
      ['arthur', "The servants' quarters, poor chap."],
    ];
    for (const [key, expected] of cases) {
      target(key);
      assertResponse('Where did Redvers sleep?', expected, true);
    }
  });

  it('Where did Arthur sleep?', () => {
    all('arthur sleeping response', ['Where did Arthur sleep?', 'Where is Coniston staying?']);
    const cases = [
      ['arthur', 'The east guest room, old boy.'],
      ['redvers', 'The young pup has the east guest room.'],
      ['billingsgate', 'Mr. Coniston has the east guest room, sir.'],
      ['goodbody', 'In the east guest room, dear'],
      ['bagsby', 'In the east guest room, sir.'],
      ['sarah', 'In the east guest room, I believe.'],
      ['millicent', 'In the east guest room - the blue one.'],
    ];
    for (const [key, expected] of cases) {
      target(key);
      assertResponse('Where did Arthur sleep?', expected, true);
    }

    target('template');
    assertResponse('Where did you sleep?', 'alibi response');
    assertResponse('Was Arthur in the music room?', 'arthur response');
  });

  it('Tell me about these slippers.', () => {
    all('slippers response', [
      'ask about slippers', 'whose slippers are these', 'tell me about the slippers',
      'what do you know about the slippers',
    ]);
  });

  it('Whose boots are these?', () => {
    all('boots response', [
      'ask about the boots',
      'who do these boots belong to',
      'tell me about the muddy boots',
      'whose boots are these',
      'Who owns the muddy boots?',
    ]);
  });

  it('Whose boots are these?', () => {
    all('boots size response', [
      'What size are the muddy boots?',
    ]);
  });

  it('Whose knife is this?', () => {
    all('knife response', [
      'ask about the knife', 'what about the kitchen knife', 'tell me about the bloody knife', 'whose knife is this',
    ]);
  });

  it('Who smokes cigarettes?', () => {
    all('smoking response', [
      'cheroot',
      'cigar',
      'cigarette',
      'smoking',
      'smokes',
      'Do you smoke cigarettes?',
      'Did you see anyone smoking by the pond?',
      'Who smokes a cigar?',
      'Who smokes cheroots?',
      'Who in the family smoked?',
      'Do you smoke?',
      'Does he smoke?',
    ]);
  });

  it('What guns are there in the house?', () => {
    all('guns in the house response', [
      'revolver',
      'pistol',
      'Tell me about the revolver',
      'Whose revolver is this?',
      'Do you recognise this revolver?',
      'What guns are there in the house?',
      'Does anyone own a shotgun?',
      'Are there any rifles here?',
      'Do you shoot?',
    ]);
  });

  it('What do you know about this revolver I found in the pond?', () => {
    resetFlags('x_revolver');
    assertResponse('revolver', 'revolver response given pond revolver');
    assertResponse('What do you know about this revolver I found in the pond?', 'revolver response given pond revolver');
    assertResponse('What guns are there in the house?', 'guns in the house response');
  });

  it('What do you know about the missing revolver?', () => {
    resetFlags('x_gunrack');
    assertResponse('revolver', 'revolver response given gun rack');
    assertResponse('What do you know about the missing revolver?', 'revolver response given gun rack');
    assertResponse('What guns are there in the house?', 'guns in the house response');
  });

  it('What do you know about the revolver? (after revolver and gun rack examined)', () => {
    resetFlags('x_revolver', 'x_gunrack');
    const both = 'revolver response given pond revolver and gun rack';
    assertResponse('revolver', both);
    assertResponse('What do you know about this revolver I found in the pond?', both);
    assertResponse('What do you know about the missing revolver?', both);
    assertResponse('What guns are there in the house?', 'guns in the house response');
  });

  it('Who was the tramp?', () => {
    all('tramp response', [
      'Who was the tramp?',
      'Tell me about the beggar',
      'Was there a vagrant here?',
      'What did the tramp do to the statue?',
    ]);

    resetFlags('x_gunrack');
    all('tramp response', [
      'What did the tramp do to the statue?',
    ]);
  });

  it('Could the tramp have murdered him?', () => {
    all('tramp suspect response', [
      'Could the tramp have murdered him?',
      'Was the tramp the killer',
      'Is the tramp a suspect?',
    ]);

    resetFlags('x_gunrack');
    all('tramp suspect response given gun rack', [
      'Could the tramp have murdered him?',
      'Was the tramp the killer',
      'Is the tramp a suspect?',
    ]);

    target('billingsgate');
    resetFlags('x_gunrack');
    assertResponse('could the tramp have murdered him', "A revolver is missing from the Colonel's own gun rack, sir.", true);

    // Without the gun rack clue the ungated answer is used.
    resetFlags('')
    assertResponse('could the tramp have murdered him', 'I should be very surprised, sir.', true);
  });

  it('Were there poachers about?', () => {
    all('poachers response', [
      'poachers',
      'poaching',
      'Was it a poacher?',
      'Were there poachers about?',
    ]);

    target('mellors');
    assertResponse('Were there poachers about?', "Not this weather", true);

    target('millicent');
    assertResponse('Were there poachers about?', "I assumed the first bang was a poacher", true);
  });

  it('What happened to the missing statue?', () => {
    all('missing statue response', [
      'ask about the missing statue', 'what happened to the missing statue',
      "tell me about the statue that's gone", "where's the fourth statue",
    ]);
  });

  it('Tell me about the marble statues', () => {
    all('statues response', [
      'statues',
      'statue',
      'Tell me about the marble statues',
      'Who made the statues round the pond?',
    ]);

    target('billingsgate');
    assertResponse('tell me about the statues', 'The Four Seasons, sir - Italian marble', true);

    target('sarah');
    assertResponse('tell me about the statues', 'Italian marble - the Four Seasons', true);

    target('mellors');
    assertResponse('tell me about the statues', "Four of 'em round the pond", true);

    target('bagsby');
    assertResponse('tell me about the statues', "I don't go near them, sir", true);
  });

  it('Was anyone playing the gramophone?', () => {
    all('gramophone response', [
      'ask about the gramophone', 'what about the gramophone', 'tell me about the gramophone',
      'was anyone playing the gramophone', 'Tell me about the gramophone in the morning room',
      // Misspelling of "gramophone" as "gramaphone" (via replacements)
      'tell me about the gramaphone', 'gramaphone', 'that gramaphone record',
    ]);
  });

  it('Was the piano being played last night?', () => {
    all('piano response', [
      'ask about the piano', 'who was playing the piano', 'tell me about the piano',
      'was the piano being played last night',
    ]);
  });

  it("Who owns these lady's shoes?", () => {
    all('ladys shoes response', [
      'ask about the ladys shoes', 'whose womens shoes are these', "tell me about the woman's shoes",
      "who owns these lady's shoes",
    ]);
  });

  it('Did you read the newspaper? (before the newspaper is found)', () => {
    all('newspaper response', [
      'ask about the newspaper', 'what about the newspaper', 'tell me about the newspaper',
      'did you read the newspaper',
    ]);

    // Without x_newspaper all three holders of gated knowledge stay evasive.
    target('redvers');
    assertResponse('did you read the newspaper', "Can't say I've had much leisure for reading", true);
    target('arthur');
    assertResponse('did you read the newspaper', "Can't say I get much further than the sporting pages", true);
    target('sarah');
    assertResponse('did you read the newspaper', "I really couldn't say - Sebastian read the paper over breakfast, not I.", true);
  });

  it('Did you read the newspaper? (after the newspaper is found)', () => {
    resetFlags('x_newspaper');
    all('newspaper response given newspaper found', [
      'ask about the newspaper', 'what about the newspaper', 'tell me about the newspaper',
      'did you read the newspaper',
    ]);

    target('redvers');
    assertResponse('did you read the newspaper', 'He stiffens slightly', true);
    target('arthur');
    assertResponse('did you read the newspaper', 'I heard that old Slingsby had plunged into mining shares', true);
    target('sarah');
    assertResponse('did you read the newspaper', 'She hesitates, choosing her words', true);
  });

  it("What do you know about the letter on the Colonel's desk?", () => {
    all('letter response', [
      'ask about the letter', 'what about the unfinished letter', 'tell me about the letter on the desk',
      'who was the letter addressed to',
    ]);
  });

  it('Who had the keys to the study?', () => {
    all('key response', [
      'keys', 'who had the keys to the study', 'did billingsgate have keys', 'whose key was in the lock',
    ]);
    assertResponse('how was the study locked', 'locked study response');

    target('billingsgate');
    assertResponse('tell me about the keys', 'The Colonel kept the study keys on his person, sir', true);
    target('arthur');
    assertResponse('tell me about the keys', 'Billingsgate has a set of his own', true);
  });

  it('Who dropped this handkerchief?', () => {
    all('handkerchief response', [
      'ask about the handkerchief', 'whose handkerchief is this', 'tell me about the handkerchief',
      'who dropped this handkerchief', 'who dropped this hankerchief', 'who dropped this hanky',
      'who dropped these handkerchiefs', 'who dropped these hankerchiefs', 'who dropped these hankys',
    ]);

    // Both objects examined: the template cross-references, but one flag alone is not enough.
    resetFlags('x_handkerchief');
    assertResponse('whose handkerchief is this', 'handkerchief response');
    resetFlags('x_perfume');
    assertResponse('whose handkerchief is this', 'handkerchief response');
    resetFlags('x_handkerchief', 'x_perfume');
    assertResponse('whose handkerchief is this', 'handkerchief response given handkerchief and perfume');

    // Sarah is certain until both objects have been found, then she hedges.
    const sure = 'You found it in the summer house?';
    target('sarah');
    resetFlags();
    assertResponse('whose handkerchief is this', sure, true);
    resetFlags('x_handkerchief');
    assertResponse('whose handkerchief is this', sure, true);
    resetFlags('x_perfume');
    assertResponse('whose handkerchief is this', sure, true);
    resetFlags('x_handkerchief', 'x_perfume');
    assertResponse('whose handkerchief is this', 'She does not answer at once', true);
  });

  it('Tell me about the perfume.', () => {
    all('perfume response', [
      'perfume', 'scent', 'Tell me about the perfume', 'Whose scent is this?',
      'What about the perfume bottle on the dressing table?',
    ]);

    // Either flag on its own is not enough to unlock the gated entry.
    resetFlags('x_handkerchief');
    assertResponse('Tell me about the perfume', 'perfume response');
    resetFlags('x_perfume');
    assertResponse('Tell me about the perfume', 'perfume response');

    resetFlags();
    const plain = [
      ['sarah', 'That is mine, Inspector.'],
      ['millicent', "I don't go into that room"],
      ['bagsby', 'I dust that table, sir'],
      ['goodbody', 'Upstairs business, dear.'],
      ['billingsgate', "The ladies' toilet articles"],
      ['arthur', 'Scent, old boy?'],
      ['redvers', "Scent? I've no use for it"],
      ['mellors', "Do I look like I'd know anything about scent?"],
      ['chester', 'The cat sniffs the air'],
      ['constable', 'Not much I can say to that'],
    ];
    for (const [key, expected] of plain) {
      target(key);
      assertResponse('tell me about the perfume', expected, true);
    }
  });

  it('Tell me about the perfume. (once the perfume and handkerchief are found)', () => {
    resetFlags('x_handkerchief', 'x_perfume');
    all('perfume response given handkerchief and perfume', [
      'perfume', 'scent', 'Whose scent is this?',
    ]);

    const gated = [
      ['sarah', 'It is my scent, yes.'],
      ['millicent', "I couldn't swear that a handkerchief smelt"],
      ['bagsby', "It's Mrs. Sarah's, sir"],
      ['goodbody', 'Scent, dear?'],
      ['billingsgate', "It is not my place to comment on the ladies' toilet articles"],
      ['arthur', 'Same scent, you say?'],
      ['redvers', 'Same scent? Damned if I could tell you.'],
      ['mellors', "Don't know anything about scent"],
    ];
    for (const [key, expected] of gated) {
      target(key);
      assertResponse('tell me about the perfume', expected, true);
    }
  });

  it('What did you think of Colonel Darnley?', () => {
    all('colonel darnley opinion response', [
      'colonel',
      'sebastian',
      'Mr. Darnley',
      'darnley',
      'What did you think of Colonel Darnley?',
      'What was the Colonel like',
      'Tell me about Colonel Darnley',
      'What did you make of Sebastian Darnley',
      'What was the victim like?',
    ]);

    target('millicent');
    assertResponse('What did you think of your father?', 'Daddy was a tyrant', true);

    target('sarah');
    assertResponse('What did you think of your husband?', 'He was somewhat strict', true);
  });

  it('What do you think of Sarah Darnley?', () => {
    all('sarah response', [
      'sarah',
      'sarah darnley',
      'Mrs. Darnley',
      'what do you think of sarah',
      'what do you make of sarah',
      'tell me about sarah',
      "what's sarah like",
      'your impression of sarah',
      'how do you get on with sarah',
      'What do you think of Sarah Darnley?',
    ]);

    target("millicent")
    assertResponse("What do you think of your mother?", "We got on well enough", true);
  });

  it('What do you think of Millicent Darnley?', () => {
    all('millicent response', [
      'millicent',
      'millicent darnley',
      'Miss Darnley',
      'what do you think of millicent',
      'what do you make of millicent',
      'tell me about millicent',
      "what's millicent like",
      'your impression of millicent',
      'how do you get on with millicent',
      'What do you think of Millicent Darnley?',
    ]);

    target("sarah");
    assertResponse("What do you think of your daughter?", "Her father spoiled her", true);
  });

  const opinionCases = [
    ['What do you think of Arthur Coniston?', 'arthur response', 'arthur coniston'],
    ['What do you think of Sir Redvers Slingsby?', 'redvers response', 'redvers slingsby'],
    ['What do you think of Arnold Billingsgate?', 'arnold response', 'arnold billingsgate'],
    ['What do you think of Mildred Goodbody?', 'mildred response', 'mildred goodbody'],
    ['What do you think of Norah Bagsby?', 'norah response', 'norah bagsby'],
    ['What do you think of Ronald Mellors?', 'mellors response', 'ronald mellors'],
  ];
  for (const [description, expected, name] of opinionCases) {
    it(description, () => {
      all(expected, [
        `what do you think of ${name}`, `what do you make of ${name}`, `tell me about ${name}`,
        `what's ${name} like`, `your impression of ${name}`, `how do you get on with ${name}`,
      ]);

      if (name === 'redvers slingsby') {
        // Ask Millicent about Redvers.
        target('millicent');
        assertResponse('Millicent, what do you think about sir redvers?', "I didn't know him before last night.");
      }
    });
  }

  it('What did the Colonel think of Arthur?', () => {
    all('colonel opinion of arthur response', [
      'What did the Colonel think of Arthur?',
      'Did Mr Darnley like Arthur?',
      "What was the Colonel's opinion of Arthur Coniston?",
      'Did Sebastian approve of Arthur?',
      "What was Darnley's impression of Arthur?",
      'Did the deceased trust Arthur?',
      'Did the Colonel approve of Arthur marrying Millicent?',
      'Did the Colonel and Arthur get along?',
      'Were the Colonel and Arthur friends?',
      'Were the Colonel and Arthur friendly?',
    ]);

    const cases = [
      ['sarah', "I couldn't tell you what Sebastian thought of him"],
      ['millicent', 'He must have thought well enough of him'],
      ['redvers', 'No idea. Darnley never mentioned the fellow'],
      ['billingsgate', 'It is not my place to say what the master thought'],
      ['goodbody', "He can't have thought badly of him, dear"],
      ['bagsby', "He must've liked him, sir"],
      ['mellors', 'Never saw the two of them together.'],
      ['constable', 'Never met the Colonel, sir'],
      ['chester', "The cat's ears flick at the question"],
    ];
    for (const [key, expected] of cases) {
      target(key);
      assertResponse('What did the Colonel think of Arthur?', expected, true);
    }

    // Arthur answers about himself, including the "you" form.
    target('arthur');
    assertResponse('What did the Colonel think of Arthur?', 'Decent old buffer.', true);
    assertResponse('What did the Colonel think of you?', 'Decent old buffer.', true);
  });

  it('Tell me about the ginger cat.', () => {
    all('chester cat response', ['cat', 'Tell me about the ginger cat']);
  });

  it('What do you think of the Police Constable?', () => {
    all('police constable response', [
      'What do you think of the police constable?',
      'What do you make of the officer at the gate?',
      'What do you think of Pegg?',
      'Tell me about the constable.',
      "What's the policeman like?",
      'Your impression of the officer.',
      'How do you get on with the constable?',
    ]);

    // Ask the Police Constable about himself directly.
    target('constable');
    for (const cmd of [
      'What do you make of yourself, constable?', 'How long have you been on duty here?',
      'Were you posted here at the gate?', 'What are your orders at the drive?',
    ]) {
      assertResponse(cmd, 'Me, sir? Not much to tell', true);
    }
  });

  it('What do you know about the horse?', () => {
    all('horse response', [
      'horse', 'bay hunter', 'Tell me about the horse', 'What do you know about the horse?',
      "Ask about the Colonel's bay hunter",
    ]);
  });

  it('Tell me about the Daimler.', () => {
    all('daimler response', [
      'daimler', 'motor car', 'Tell me about the daimler', 'What do you know about the family car?',
      'What about the saloon in the garage?',
    ]);
  });

  it('Tell me about the police car.', () => {
    all('police car response', [
      'police car', 'Tell me about the police car', 'What is that police saloon doing on the drive?',
      'Whose police car is that?',
    ]);

    target('constable');
    assertResponse('Is this your police car?', "That's yours, sir", true);
  });

  it('What do you know about the flat-footed bootprints?', () => {
    all('flatfooted bootprints response', [
      'ask about flatfooted bootprints', 'tell me about the flat-footed marks',
      'tell me about the flat footed prints', 'what about those odd bootprints',
    ]);
  });

  it('What do you know about the hobnailed bootprints?', () => {
    all('hobnailed bootprints response', [
      'Ask about hobnailed bootprints',
      'What about the hobnailed marks?',
      'Tell me about the hobnailed boot tracks',
      'Tell me about the hob-nailed boot-prints',
    ]);
  });

  it('What do you know about the slipper prints?', () => {
    all('slipper prints response', [
      'ask about slipper prints', 'what about the slipper tracks', 'tell me about those slipper marks',
    ]);
  });

  it("What do you know about the men's shoe prints?", () => {
    all('mens shoeprints response', [
      'ask about mens shoe prints', "what about the men's shoe tracks", "whose men's shoe prints are these",
    ]);
  });

  it("What do you know about the women's shoe prints?", () => {
    all('womens shoeprints response', [
      'ask about womens shoe prints', "what about the women's shoe tracks", "whose women's footprints are these",
    ]);
  });

  it('Tell me about the footprints.', () => {
    all('footprints response', [
      'Tell me about the footprints',
      'Tell me about the foot prints',
      'Tell me about the foot-prints',
      'Tell me about the footprints in the snow',
      'Tell me about the foot prints in the snow',
      'Tell me about the prints',
      'Tell me about the prints in the snow',
      'Tell me about the bootprints',
      'What about the bootprints?',
      'What about the boot-prints?',
      'What about the boot tracks?',
      'Tell me about the shoeprints',
      'Tell me about the shoe prints',
      'What about the shoeprints?',
      'What about the shoe-prints?',
      'What about the shoe tracks?',
      'footprint',
      'bootprint',
      'shoeprint',
      'foot print',
      'boot print',
      'shoe print',
      'foot-print',
      'boot-print',
      'shoe-print',
    ]);
  });

  it('What do you know about the pond?', () => {
    all('pond response', ['pond', 'Tell me about the ornamental pond', 'What about the pond?']);
  });

  it('Tell me about the pipe in the servants\' quarters.', () => {
    all('pipe response', [
      'pipe', 'ask about the pipe', 'whose pipe is this', "tell me about the pipe in the servants' quarters",
    ]);
  });

  it('Whose books are these?', () => {
    all('bookshelf response', ['bookshelf', 'books', 'Tell me about the bookshelf', 'Whose books are these?']);
  });

  it('Tell me about the correspondence and photographs.', () => {
    all('correspondence response', [
      'correspondence', 'photographs', 'Tell me about the correspondence and photographs',
      "Whose letters are these that I found in the servants' quarters?",
    ]);
  });

  it('What do you know about about the cheroot butt found in the pond?', () => {
    all('cheroot in the pond response', [
      'ask about the cheroot in the pond', 'what about the cigar end found in the pond',
      'tell me about the cheroot found in the pond',
    ]);
  });

  it("Tell me about the suit found in the servants' quarters.", () => {
    all('suit response', [
      'suit',
      'country-suit',
      'countrysuit',
      "Ask about the suit in the servants' quarters",
      "What about the suit I found in the servants' quarters",
      "Tell me about the suit found in the servants' quarters",
    ]);
  });

  it('Why is their furniture stacked in the hall?', () => {
    all('stacked furniture response', [
      'stacked furniture', 'Tell me about the stacked furtniture in the hall',
      'Why is their furniture stacked in the hall?',
    ]);
  });

  it('Why is the kitchen passage blocked?', () => {
    all('kitchen passage response', ['kitchen passage', 'blocked door', 'Why is the kitchen passage blocked?']);
  });

  it('Why is Sir Redvers not staying in the west guest room?', () => {
    all('west guest room response', [
      'west guest room', 'spare room', 'Why is Sir Redvers not staying in the west guest room?',
    ]);
  });

  it('What about the Schubert sheet music on the upstairs piano?', () => {
    all('schubert response', [
      'schubert',
      'What about the Schubert sheet music on the upstairs piano?',
      'What is the schubert on the piano?',
    ]);

    target('sarah');
    assertResponse('What about the Schubert sheet music on the upstairs piano?', 'Schubert? I played Chopin, Inspector', true);
  });

  it('Who played duets on the piano?', () => {
    assertResponse('duets', 'wildcard response');
    assertResponse('Who played duets on the piano?', 'piano response');

    target('sarah');
    assertResponse('duets', "I'm not sure what you'd have me say to that", true);

    target('millicent');
    assertResponse('duets', 'Which piano?', true);

    target('arthur');
    assertResponse('duets', 'After dinner Millicent and I played duets on the piano', true);
  });

  it('Who played Chopin on the piano?', () => {
    assertResponse('Chopin', 'chopin response');
    assertResponse('nocturne', 'chopin response');
    assertResponse('Who likes Chopin?', 'chopin response');
    assertResponse('Who played Chopin on the piano?', 'piano response');

    target('sarah');
    assertResponse('Chopin', 'If you mean the morning room piano', true);
    assertResponse('nocturne', 'If you mean the morning room piano', true);
    target('millicent');
    assertResponse('Chopin', 'Which piano?', true);
    target('arthur');
    assertResponse('Chopin', 'When I went to bed', true);

    const cases = [
      ['redvers', "Chopin? I'm no judge of music"],
      ['billingsgate', 'I heard no music last night, sir'],
      ['goodbody', 'Music, dear?'],
      ['bagsby', 'I never heard any music, sir'],
      ['mellors', 'Never heard it'],
      ['chester', "The cat's ears twitch at the word"],
    ];
    for (const [key, expected] of cases) {
      target(key);
      assertResponse('Chopin', expected, true);
    }
  });

  it('Who played records in the morning room?', () => {
    all('gramophone response', ['record', 'records', 'Who played records in the morning room?']);

    target('sarah');
    assertResponse('records', 'The gramophone?', true);
    target('millicent');
    assertResponse('records', 'We have a gramophone in the morning room.', true);
    target('arthur');
    assertResponse('records', 'When I went to bed at 11:00', true);
    target('redvers');
    assertResponse('records', 'The Darnleys have a gramophone', true);
  });

  it('Who had drinks in the study?', () => {
    all('study drinks response', [
      'Did the Colonel drink?',
      'tantalus',
      'Tell me about the decanter',
      'Tell me about the tantalus',
      'What about the decanters?',
      'Whose is this port glass?',
      'Who drank the brandy?',
      'Who had drinks in the study?',
      'Had the Colonel been drinking?',
      'Was he drunk?',
      'Did he drink much last night?',
    ]);

    target('billingsgate');
    assertResponse('Did the Colonel drink?', "The Colonel took a glass of port of an evening", true);

    target('sarah');
    assertResponse('Did the Colonel drink?', 'Sebastian liked a glass of port', true);

    target('arthur');
    assertResponse('Did the Colonel drink?', 'Port in the billiard room, same as everyone.', true);
  });

  it('Who played billiards after dinner?', () => {
    all('billiard room response', [
      'billiards',
      'Who played billiards after dinner?',
      'What was the conversation in the billiard room?',
      'Who left the port glasses on the bookcase?',
    ]);

    target('billingsgate');
    assertResponse('Who played billiards after dinner?', 'I served port to the gentlemen in the billiard room', true);

    target('millicent');
    assertResponse('Who played billiards after dinner?', 'The gentlemen went off to billiards after dinner', true);

    target('sarah');
    assertResponse('Who played billiards after dinner?', 'The gentlemen went off to billiards over their port', true);

    target('arthur');
    assertResponse('Who played billiards after dinner?', 'We had a frame or two after dinner', true);

    target('redvers');
    assertResponse('Who played billiards after dinner?', 'A game of billiards and some port.', true);

    target('goodbody');
    assertResponse('Who played billiards after dinner?', 'Mr. B. took the port through to the billiard room', true);

    target('bagsby');
    assertResponse('Who played billiards after dinner?', 'The master, Sir Redvers and Mr. Coniston had their port', true);
  });

  it('Whose is the stub in the ashtray?', () => {
    all('ashtray response', [
      'ashtray',
      'brass ashtray',
      'Tell me about the ashtray',
      'Tell me about the cigar stub in the ashtray',
      'Tell me about the cheroot stub in the ashtray',
      'Whose is the stub in the ashtray?',
    ]);

    target('arthur');
    assertResponse('Whose is the stub in the ashtray?', 'The brass one in the music room?', true);

    target('redvers');
    assertResponse('Whose is the stub in the ashtray?', 'I smoke my pipe and the occasional Havana.', true);
  });

  it("Can you corroborate Arthur's alibi?", () => {
    all('vouch for arthur response', [
      'confirm arthur',
      "Can you corroborate Arthur's alibi?",
      'Was Arthur with you?',
      'Can you vouch for Coniston?',
      'Where was Arthur yesterday evening?',
      'Where was Arthur last night?',
    ]);
  });

  it("Can you corroborate Millicent's alibi?", () => {
    all('vouch for millicent response', [
      'confirm millicent',
      "Can you corroborate Millicent's alibi?",
      'Was Millicent with you?',
      'Can you vouch for Millicent?',
      'Where was Millicent yesterday evening?',
      'Where was Millicent last night?',
    ]);

    target("sarah");
    assertResponse("Can you vouch for your daughter?", "I saw Millicent only briefly", true);
  });

  it("Can you corroborate Sarah's alibi?", () => {
    all('vouch for sarah response', [
      'confirm sarah',
      "Can you corroborate Sarah's alibi?",
      'Was Sarah with you?',
      'Can you vouch for Sarah?',
      'Who was Sarah with in the Morning Room?',
      'Where was Sarah yesterday evening?',
      'Where was Sarah last night?',
    ]);

    target("millicent");
    assertResponse("Can you vouch for your mother?", "I fell asleep listening to her playing", true);

    // With no flags set, Mellors' corroboration of Sarah falls to the unconditional entry.
    target('mellors');
    assertResponse('confirm sarah', "Don't know anything about Mrs. Darnley's evening.", true);

    // Once both gating flags are set, the more specific (still evasive) entry wins.
    resetFlags('x_handkerchief', 'x_cigarette_ends_gc');
    assertResponse('confirm sarah', 'Something flickers behind his flat stare.', true);
  });

  it("Can you corroborate Redvers' alibi?", () => {
    all('vouch for redvers response', [
      'confirm redvers',
      "Can you corroborate Redvers' alibi?",
      'Was Redvers with you?',
      'Can you vouch for Slingsby?',
      'Where was Sir Redvers yesterday evening?',
      'Where was Slingsby last night?',
    ]);
  });

  it("Can you corroborate the Servants' alibi?", () => {
    all('vouch for servants response', [
      'confirm servants',
      "Can you corroborate the Servants' alibi?",
      'Was Billingsgate with you?',
      'Can you vouch for Norah?',
      'Where was the cook yesterday evening?',
      'Where was the butler last night?',
      'Where was the maid last night?',
    ]);
  });

  it("Can you corroborate Mellors' alibi?", () => {
    all('vouch for mellors response', [
      'confirm mellors',
      "Can you corroborate Mellors' alibi?",
      'Was Ronald with you?',
      'Can you vouch for the Gamekeeper?',
      'Can you vouch for the Game keeper?',
      'Can you vouch for the Game-keeper?',
      'Where was Mellors yesterday evening?',
      'Where was Mellors last night?',
    ]);
  });

  it('Who had a motive?', () => {
    all('motive response', [
      'motive', 'Who had a motive?', 'why would someone murder him', 'why would anyone want him dead',
      'what reason would someone have', 'what would be the motive',
    ]);
  });

  it('Who stands to inherit?', () => {
    all('inheritance response', [
      'inheritance',
      'Who stands to inherit?',
      'What happens to the inheritance?',
      'Who inherits the estate?',
      'What did he leave in his will?',
      'Tell me about the will?',
      'Who gets his money?',
    ]);

    target('billingsgate');
    assertResponse("who stands to inherit", "There is a will, sir, drawn up through the family's solicitors.", true);
  });

  it('Was Mellors about to be dismissed?', () => {
    all("mellors' dismissal response", [
      'Was Mellors about to be dismissed?',
      'Tell me about Mellors warning letter',
      'Was Mellors given notice',
      'Was Mellors going to be fired',
      'Was Mellors going to be sacked',
      'Was Mellors job in danger',
      'Was Mellors position at risk',
      'Did the colonel give Mellors notice?',
    ]);

    target('mellors');
    assertResponse('Mellors, did the Colonel threaten your position?', 'Who told you that? ...', true);

    target("sarah");
    assertResponse("Did your husband give Mellors notice?", "I heard nothing of any letter.", true);

    target("millicent");
    assertResponse("Did your father give Mellors notice?", "I only know I told Daddy to get rid of him", true);
  });

  it('Who do you think is the murderer?', () => {
    all('who did it response', [
      'Who do you think did it?',
      'Who is the murderer?',
      'Who is the killer?',
      'Who would you accuse?',
      'Who do you think murdered colonel darnley?',
      'Who killed him',
      'Who do you suspect',
      'Any idea who did this',
      'Who would want to kill him',
      'Who do you think shot Mr Darnley?',
    ]);
  });

  it('Were the Colonel and Sarah happy?', () => {
    all("colonel's marriage response", [
      'Were the colonel and Sarah happy?',
      'Were they a happy couple?',
      'How was the marriage?',
      'Did Sarah and the colonel get on?',
      "Who was the Colonel's friend?",
      'Was Mr Darnley a jealous man',
    ]);

    target("sarah");
    assertResponse("Was your husband a jealous man?", "We married two years ago", true);

    target("millicent")
    assertResponse("Was your father a jealous man?", "Daddy was thirty years older than Sarah", true);
    assertResponse("Dod your mother and father get on?", "Daddy was thirty years older than Sarah", true);
  });

  it('Have you considered remarrying?', () => {
    all("sarah's remarriage response", [
      'remarriage', 'remarry', 'remarrying', 'marry again', 'Have you considered remarrying?',
    ]);
  });

  it('When did Arthur and Millicent get engaged?', () => {
    all("millicent's engagement response", [
      'tell me about the engagement',
      "tell me about millicent's engagement",
      'when did they get engaged',
      'how did arthur propose to millicent',
    ]);

    target('arthur');
    assertResponse("What time did you ask Colonel Darnley for Millicent's hand in marriage?" , 'Happiest news of my life, old boy!', true);

    target("sarah");
    assertResponse("Tell me about your daughter's engagement", 'Sebastian only agreed to it yesterday afternoon', true);

    target('millicent');
    assertResponse("What time did Arthur tell you your father said yes?", "Late yesterday afternoon, before dinner", true);
  });

  it('When did Arthur and Millicent get engaged? (after the letter is found)', () => {
    resetFlags('x_letter');
    all("millicent's engagement given letter response", [
      'tell me about the engagement',
      'when did they get engaged',
    ]);

    target('arthur');
    assertResponse('tell me about the engagement', "I don't know what you're getting at, old boy", true);

    target('sarah');
    assertResponse('tell me about the engagement', 'Sebastian only agreed to it yesterday afternoon', true);

    target('millicent');
    assertResponse("What time did Arthur tell you your father said yes?", "Late yesterday afternoon, before dinner", true);
  });

  it('How was the study locked?', () => {
    all('locked study response', [
      'how was the study locked', 'how was the study sealed', 'how could someone have gotten into the study',
      'explain the locked door on the study',
    ]);
  });

  it('What do you know about the broken french window?', () => {
    all('broken window response', [
      'what do you know about the broken window',
      'tell me about the smashed glass',
      'how was the french window broken',
      'what about the shattered pane',
      'tell me about the broken glass',
      'Who broke the glass in the door?',
    ]);

    // Billingsgate and Arthur were present at the break-in.
    target('billingsgate');
    assertResponse('tell me about the broken window', 'I broke it myself, sir', true);
    target('arthur');
    assertResponse('tell me about the broken window', 'That was me, old boy', true);
  });

  it('Who threw the stone through the study window?', () => {
    all('stone response', [
      'stone',
      'rock',
      'Who threw the stone through the study window?',
      'What can you tell me about this stone I found in the study?',
    ]);
  });

  it('What clues have you found?', () => {
    all('evidence response', [
      'what clues have you found', 'what have you found so far', 'any clues yet', "what's the evidence",
    ]);
  });

  it('Where is the body?', () => {
    all('body location response', [
      'Where is the body?',
      "Where's the body?",
      'Where did you find the body?',
      'Where was the colonel found?',
      'Where is the deceased?',
    ]);

    target("sarah");
    assertResponse("Where is your husband?", "In his study, I'm told", true);

    target("millicent");
    assertResponse("Where is your father?", "In the study, on that dreadful rug.", true);
  });

  it('Was there something going on between Sarah and Mellors?', () => {
    all('affair response', [
      'ask about the affair',
      'was there something going on between sarah and mellors',
      'was sarah having a secret affair with the gamekeeper',
      'Is he your lover?',
      'Does Sarah have a lover?',
      'Are you having an affair with Mrs Darnley?',
    ]);

    target("millicent");
    assertResponse("Does your mother have a lover?", "Goodness, what a thing to ask.", true);
  });

  it('Was there something going on between Sarah and Mellors? (once handkerchief and cigarettes are found)', () => {
    resetFlags('x_handkerchief', 'x_cigarette_ends_gc');

    all('affair response given handkerchief and cigarettes', [
      'ask about the affair',
      'was there something going on between sarah and mellors',
      'was sarah having a secret affair with the gamekeeper',
      'Is he your lover?',
      'Does Sarah have a lover?',
    ]);

    target("millicent");
    assertResponse("Does your mother have a lover?", "She goes quite still", true);
  });

  it("Tell me about the Colonel's finances", () => {
    all('finance response', [
      "Tell me about the colonel's finances",
      "Tell me about redvers' debts",
      "Tell me about redvers' money troubles",
      "Tell me about redvers's money troubles",
      "What about slingsby's debts",
      "Did redvers lose money",
      'Did Mr Darnley agree to the loan?',
      'How much did you lose?',
      'How much money did you ask for?',
    ]);

    target("sarah");
    assertResponse("Tell me about your husbands finances", "I really couldn't say.", true);

    target("millicent");
    assertResponse("Tell me about your fathers finances", "I really don't know anything about finance.", true);
  });

  it("Tell me about the Colonel's finances (after the newspaper is found)", () => {
    resetFlags('x_newspaper');

    all('finance response', [
      "tell me about the colonel's finances",
    ]);

    all('finance response given newspaper and redvers', [
      "tell me about redvers' debts",
      "tell me about redvers' money troubles",
      "tell me about redvers's money troubles",
      "what about slingsby's debts",
      'did redvers lose money',
    ]);

    // Ask Redvers directly without referencing him by name in the subject.
    target('redvers');
    assertResponse('Redvers, did you have money troubles?', 'He goes rather grey about the gills.', true);
    assertResponse('How much did you lose?', 'He goes rather grey about the gills.', true);

    // 'Redvers' finance reveal is not triggered by 'lost' alone"
    target('redvers');
    resetFlags('x_newspaper');
    assertResponse('Have you lost a handkerchief?', 'Not mine, obviously.', true);
    assertResponse('Have you lost a cat?', 'The cat?', true);
  });

  it('What do you know about the bangs last night?', () => {
    all('bang/shot timeline response', [
      'bang',
      'shot',
      'What about the bang?',
      'What about the shot?',
      'What time was the bang?',
      'What time was the shot?',
      'What time did you hear the bang?',
      'What time did you hear the shot?',
      'When did you hear the bang?',
      'When did you hear the shot?',
      'Tell me about the bang?',
      'Tell me about the shot?',
      'Did you hear a bang?',
      'What time exactly did you hear the shot?',
      'Who heard the gunshot?',
      'Did you hear the gunshot?',
      'Where were you when you heard the gunshot?',
    ]);
  });

  it('Did you argue with the colonel? (before the newspaper is found)', () => {
    all('argument with colonel response', [
      'did you argue with the colonel',
      'did you have an argument with the colonel',
      'was there a row with the colonel',
      'did you quarrel with the colonel',
    ]);

    target("sarah");
    assertResponse("did you argue with your husband", "I heard raised voices from the study", true);

    target("millicent");
    assertResponse("did you argue with your father", "Not that I heard", true);

    target('redvers');
    assertResponse('did you argue with the colonel', "Argue? Good God, no.", true);
    assertResponse('did you have an argument with the colonel', "Argue? Good God, no.", true);
  });

  it('Did you argue with the colonel? (after the newspaper is found)', () => {
    resetFlags('x_newspaper');
    all('argument with colonel given newspaper response', [
      'did you argue with the colonel', 'did you have an argument with the colonel',
      'was there a row with the colonel', 'did you quarrel with the colonel',
    ]);

    target('redvers');
    const opening = 'He exhales slowly, some of the bluster gone out of him.';
    assertResponse('did you argue with the colonel', opening, true);
    assertResponse('did you have an argument with the colonel', opening, true);
  });

  it('What do you think of the police investigation?', () => {
    all('investigation response', [
      'what do you think of the police investigation', 'what do you think of the police being here',
      'how do you feel about the police investigation',
    ]);
  });

  it('How did the Colonel die?', () => {
    all('cause of death response', [
      'How did he die?',
      'How did the colonel die?',
      'What was the cause of death?',
      'Tell me about the bullet wound',
      'bullet',
      'wound',
      'How was he killed?',
    ]);

    target('billingsgate');
    assertResponse('How did the colonel die?', 'He was shot, sir', true);
    target('arthur');
    assertResponse('How did the colonel die?', 'Shot, old boy.', true);
  });

  it('When did he die?', () => {
    all('time of death response', [
      'When did he die?',
      'What time did he die?',
      'What was the time of death?',
      'When was he killed?',
      'When was the murder?',
      'When was he found dead?',
      'What time did he die last night?'
    ]);

    target('billingsgate');
    assertResponse('When did the colonel die?', "I couldn't say, sir. Mr. Coniston woke me", true);
    target('arthur');
    assertResponse('When did the colonel die?', "Couldn't say exactly, old boy", true);
    target('goodbody');
    assertResponse('When did the colonel die?', "I couldn't tell you, dear. A bang woke me at 11:20", true);
  });

  it('Tell me about the master bedroom', () => {
    all('master bedroom response', [
      'Tell me about the master bedroom',
      'Tell me about the dressing table',
      'What about the master bedroom?',
      "What about the Colonel's bedroom?",
    ]);

    all('wildcard response', ['bed', 'Tell me about the bed', 'wardrobe']);

    target('sarah');
    assertResponse('Tell me about the master bedroom', "I don't see what my bedroom has to do with anything", true);
    assertResponse("What about your husband's bedroom?", "I don't see what my bedroom has to do with anything", true);

    target('millicent');
    assertResponse('Tell me about the master bedroom', "I don't often go into Daddy's room,", true);
    assertResponse("Tell me about your father's bedroom", "I don't often go into Daddy's room,", true);

    target('bagsby');
    assertResponse('Tell me about the master bedroom', 'Only one side of the bed had been slept in', true);
  });

  it('Tell me about the summer house', () => {
    all('summer house response', [
      'summer house',
      'summerhouse',
      'Tell me about the summer house',
      'When did you visit the summer house?',
    ]);

    // Topic questions that merely mention the place keep their own answers.
    assertResponse('Who dropped the handkerchief in the summer house?', 'handkerchief response');
    assertResponse('Tell me about the cigarette in the summer house', 'smoking response');

    // The affair remains distinct when explicitly asked about.
    assertResponse('was sarah having a secret affair with the gamekeeper', 'affair response');

    resetFlags('x_handkerchief', 'x_cigarette_ends_gc');
    assertResponse('Tell me about the summer house', 'summer house response');
    assertResponse('ask about the affair', 'affair response given handkerchief and cigarettes');

    target('billingsgate');
    assertResponse('tell me about the summer house', 'The summer house, sir? I could not say.', true);

    target('sarah');
    assertResponse('tell me about the summer house', "I haven't been down there since the summer", true);

    target('millicent');
    assertResponse('tell me about the summer house', 'We use it for croquet, in summer.', true);

    target('bagsby');
    assertResponse('tell me about the summer house', "Oh, the summer house, sir?", true);

    target('arthur');
    assertResponse('tell me about the summer house', "Haven't set foot in it, old boy.", true);

    target('redvers');
    assertResponse('tell me about the summer house', "Never been near it.", true);

    target('goodbody');
    assertResponse('tell me about the summer house', "That's out on the lawn, dear", true);

    target('mellors');
    assertResponse('tell me about the summer house', 'No reason for me to go in there.', true);
  });

  it("Tell me about the gamekeeper's cottage", () => {
    all('gamekeepers cottage response', [
      'cottage', 'Tell me about your cottage', "Tell me about the gamekeeper's cottage",
    ]);

    target('mellors');
    assertResponse('tell me about the cottage', "This is my cottage. Door's open to anyone", true);
    assertResponse('tell me about your cottage', "This is my cottage. Door's open to anyone", true);
    assertResponse('what about the maze', "Do I look like I'd know anything about that?", true);
  });

  it('What happened at dinner?', () => {
    all('dinner response', [
      'dinner',
      'What happened at dinner?',
      'Tell me about supper',
      'Who had coffee in the lounge?',
      'What was for dinner last night?',
    ]);

    target('billingsgate');
    assertResponse('What happened at dinner?', 'I waited on the family, Sir Redvers', true);

    target('sarah');
    assertResponse('What happened at dinner', 'We all dined together. Afterwards the men took port', true);

    target('millicent');
    assertResponse('What happened at dinner', 'We all dined together. Sarah and I took coffee', true);

    target('bagsby');
    assertResponse('What happened at dinner', 'I helped Mrs. Goodbody with dinner, sir', true);

    target('arthur');
    assertResponse('What happened at dinner?', 'Dinner with the family, and Slingsby.', true);

    target('redvers');
    assertResponse('What happened at dinner?', 'Dinner with the family and young Coniston.', true);

    target('goodbody');
    assertResponse('What happened at dinner?', 'I cooked, dear, and Norah and I washed up.', true);

    target('mellors');
    assertResponse('What happened at dinner?', "Wasn't at the house for dinner.", true);
  });

  it('When did you last see/speak with the Colonel?', () => {
    all('last saw colonel response', [
      'When was the last time you spoke to the deceased?',
      'When did you last see the Colonel?',
    ]);

    target('sarah');
    assertResponse('When did you last see your husband?', 'I last saw Sebastian when he went into the study', true);

    target('redvers');
    assertResponse('When did you last see Darnley?', '10:30, when I left the study.', true);
  });

  it("'shoes' with wear or size selects the footwear entry", () => {
    all('shoes wear response', [
      'Do you always wear those shoes?',
      'What size shoes do you wear?',
      'What sized shoes do you wear?',
      'Tell me about your shoes',
      'What boots do you wear?',
    ]);

    target('arthur');
    assertResponse(
      'Do you always wear those shoes?',
      'Eights, old boy - black patent. A fellow dresses for dinner.',
      true,
    );

    target('billingsgate');
    assertResponse(
      'What size shoes do you wear?',
      'Nines, sir, in plain black shoes kept polished as the position requires.',
      true
    );
  });

  it('Did you slam the door?', () => {
    all('door slam response', [
      'Did you slam the door?',
      'Did you slam the door at 10:30?',
      'Did you hear a door slam?'
    ]);

    target('redvers');
    assertResponse('Did you slam the door at 10:30?', 'The one at 10:30?', true);
  });

  it("Who is Millicent's mother?", () => {
    all("millicent's mother response", [
      "Who is Millicent's mother?",
      "Who was Millicent's natural mother?",
      "When did Millicent's mother die?",
      "Who was the Colonel's first wife?",
    ]);

    target('millicent');
    assertResponse('Who is your mother?', 'My own mother died when I was very small', true);
  });

  it("What do you mean?", () => {
    all('clarification response', [
      'Explain what you mean',
      'What do you mean?',
      'Can you repeat that?',
    ]);

    target('sarah');
    assertResponse('Explain what you mean', "I'm afraid I can't be any clearer", true);
  });

  it('Were you in the music room last night?', () => {
    all('were you in room response', [
      'Were you in the music room last night?',
      'Were you in the study?',
      'Were you in the kitchen at 11:30?',
      'Were you on the terrace?',
      'Were you at the pond?',
      'Were you in the garden?',
      'Were you in the grounds last night?',
      'Were you on the lawn?',
      'Were you at the cottage?',
      'Were you out on the terrace at 11:30?',
      'Were you outside at 11:30?',
    ]);

    // Neighbouring topics keep their own answers.
    assertResponse('Where were you at 10:30?', 'alibi response');
    assertResponse('Were you with Millicent in the music room?', 'vouch for millicent response');
    assertResponse('Did you hear a bang in the music room?', 'bang/shot timeline response');
    assertResponse('Was Arthur in the music room?', 'arthur response');
    assertResponse('Were you outside?', 'unhandled question response');

    // "-with" zeroes the were-you entry, so the vouching entry wins.
    assertResponse('Were you on the terrace with Millicent?', 'vouch for millicent response');
    assertResponse('Were you with Arthur at the pond?', 'vouch for arthur response');

    // "Where were you at <time>" has no place word, so alibi is unchanged.
    assertResponse('Where were you at 10:30?', 'alibi response');
    assertResponse('Where were you last night?', 'alibi response');

    // A place word, a preposition and "were you" score 4, beating alibi's 3.
    assertResponse('Where were you at the pond?', 'were you in room response');

    // Other topics that mention outdoor places keep their own answers.
    assertResponse('Tell me about the pond', 'pond response');
    assertResponse('Tell me about the terrace gate', 'orchard gate response');
    assertResponse('Did you hear a bang on the terrace?', 'bang/shot timeline response');

    target('arthur');
    assertResponse('Were you in the music room last night?', 'Which room, old boy?', true);
    assertResponse('Were you on the terrace?', 'Which room, old boy?', true);

    target('millicent');
    assertResponse('Were you in the music room last night?', 'Which room do you mean?', true);
    assertResponse('Were you at the pond?', 'Which room do you mean?', true);

    target('sarah');
    assertResponse('Were you in the music room last night?', 'After dinner I was in the lounge', true);
    assertResponse('Were you on the terrace?', 'After dinner I was in the lounge', true);

    target('redvers');
    assertResponse('Were you in the music room last night?', 'Rooms? The billiard room', true);
    assertResponse('Were you in the garden?', 'Rooms? The billiard room', true);

    target('billingsgate');
    assertResponse('Were you in the music room last night?', 'The dining room and the billiard room, sir', true);
    assertResponse('Were you on the terrace?', 'The dining room and the billiard room, sir', true);

    target('goodbody');
    assertResponse('Were you in the music room last night?', 'The kitchen, dear, all evening', true);
    assertResponse('Were you in the grounds?', 'The kitchen, dear, all evening', true);

    target('bagsby');
    assertResponse('Were you in the music room last night?', 'Only the kitchen, sir', true);
    assertResponse('Were you at the pond?', 'Only the kitchen, sir', true);

    target('mellors');
    assertResponse('Were you in the music room last night?', 'Not the house.', true);
    assertResponse('Were you on the lawn?', 'Not the house.', true);
  });

  it('Did you see anything suspicious?', () => {
    all('suspicious response', [
      'did you see anything suspicious',
      'did you notice anything unusual',
      'did you hear anything strange',
      'did you see anything out of the ordinary',
      'has anyone been acting suspiciously',
      'did you see anything suspicious last night',
    ]);

    // Neighbouring topics keep their own answers.
    assertResponse('did you see anything last night', 'events response');
    assertResponse('is there anything odd about the boots', 'boots response');

    const cases = [
      ['sarah', 'Nothing, Inspector. The only things out of the ordinary'],
      ['millicent', "Nothing I'd call suspicious."],
      ['arthur', 'Nothing at the time, old boy.'],
      ['redvers', 'Nothing. I left Darnley at 10:30'],
      ['billingsgate', 'Nothing, sir, until Mr. Coniston woke me.'],
      ['goodbody', 'Nothing, dear. I was asleep till a shot'],
      ['bagsby', 'Nothing, sir, honest.'],
      ['mellors', "Saw nothing, and I'd have seen it."],
      ['chester', 'The cat blinks slowly.'],
      ['constable', 'Nothing I could tell you, sir.'],
    ];
    for (const [key, expected] of cases) {
      target(key);
      assertResponse('did you see anything suspicious', expected, true);
    }
  });

  it('Where is Sarah? (and the other suspects)', () => {
    all('where is sarah response', ['where is sarah', "where's Sarah?", 'where can I find Sarah']);
    assertResponse('where is millicent', 'where is millicent response');
    assertResponse('where is arthur', 'where is arthur response');
    assertResponse('where is redvers', 'where is redvers response');
    assertResponse('where is the butler', 'where is butler response');
    assertResponse('where is the cook', 'where is cook response');
    assertResponse('where is the maid', 'where is maid response');
    assertResponse('where is the gamekeeper', 'where is mellors response');
    assertResponse('where is the cat', 'where is cat response');
    assertResponse('where is the constable', 'where is constable response');

    // Topical entries that tie at 2 keep priority.
    assertResponse('Where is Slingsby staying?', 'redvers sleeping response');
    assertResponse('Where is Coniston staying?', 'arthur sleeping response');
  });

  it('Where is a suspect this suspect knows nothing about?', () => {
    target('redvers');
    assertResponse('where is sarah', 'No idea. Do I look like a hall porter?');
    assertResponse('where is the cook', 'No idea. Do I look like a hall porter?');
  });

  it("Where is something that isn't a suspect?", () => {
    all('unhandled question response', ['where', 'where is the library']);
    assertResponse('where is the handkerchief', 'handkerchief response');
    assertResponse("Where's your handkerchief?", 'handkerchief response');
  });

  it("Where is the butler's pantry? (place names are excluded)", () => {
    assertResponse("where is the butler's pantry", 'arnold response');
    assertResponse('where is mellors cottage', 'gamekeepers cottage response');
  });

  it('Where was Arthur? (still the vouch response)', () => {
    assertResponse('where was arthur last night', 'vouch for arthur response');
    assertResponse('where did redvers sleep', 'redvers sleeping response');
    assertResponse('where were you at 10:30', 'alibi response');
  });

  it('Where is the suspect themselves? (self answer)', () => {
    target('arthur');
    assertResponse('where is arthur', 'Right here, old boy.', true);
    target('mellors');
    assertResponse('where is mellors', "Where d'you think? My cottage.", true);
    target('millicent');
    assertResponse('where is your stepmother', 'Upstairs in the morning room, I believe.', true);
  });

  it('Billingsgate knows where everyone is', () => {
    target('billingsgate');
    assertResponse('where is sarah', 'Mrs. Darnley is in the morning room, sir.');
    assertResponse('where is millicent', 'Miss Millicent is in the lounge, sir.');
    assertResponse('where is arthur', 'Mr. Coniston is in the music room, sir.');
    assertResponse('where is redvers', 'Sir Redvers is in the billiard room, sir.');
    assertResponse('where is the cook', 'Mrs. Goodbody is in the kitchen, sir.');
    assertResponse('where is the maid', "Norah is upstairs in the servants' quarters, sir, seeing to the beds.");
    assertResponse('where is mellors', 'Mr. Mellors keeps to the grounds, sir.', true);
    assertResponse('where is the constable', 'The constable is at the gate on the drive, sir.');
  });

  it('Did Arthur ask you to open the study door?', () => {
    assertResponse('Did Arthur ask you to open the study door?', 'arthur study response');
    assertResponse('What time did Arthur go to the study?', 'arthur study response');

    target('billingsgate');
    assertResponse('Did Arthur ask you to open the study door?', 'Mr. Coniston woke me at about 11:40, sir.', true);

    target('arthur');
    assertResponse('What time did you go to the study?', 'About 11:35, old boy', true);
  });

  it('Tell me about the orchard gate', () => {
    all('orchard gate response', [
      'tell me about the orchard door',
      'what about the terrace door',
      'is the door in the wall stuck',
      'why is the door rusted',
      'tell me about the orchard gate',
      'what about the wall door',
      'Tell me about the rusty door in the orchard wall',
    ]);

    // The "door/gate" word alone, or with the wrong companion words, must not trigger it.
    assertResponse('did arthur ask you to open the study door', 'arthur study response');
    assertResponse('who broke the glass in the door', 'broken window response');
    assertResponse('kitchen passage door', 'kitchen passage response');
    assertResponse('who came through the gate', 'unhandled question response');

    target('mellors');
    assertResponse('tell me about the orchard gate', 'That gate? Stuck solid since the first frost.', true);

    target('billingsgate');
    assertResponse('tell me about the orchard gate', 'The gate in the orchard wall, sir?', true);

    target('goodbody');
    assertResponse('tell me about the orchard gate', 'That old gate, dear?', true);

    target('sarah');
    assertResponse('tell me about the orchard gate', 'I believe it has been stuck since the autumn', true);

    target('millicent');
    assertResponse('tell me about the orchard gate', 'That old gate? It has been stuck for months', true);

    target('arthur');
    assertResponse('tell me about the orchard gate', "The gate in the orchard wall?", true);

    target('bagsby');
    assertResponse('tell me about the orchard gate', 'Nobody goes through it, sir.', true);

    target('redvers');
    assertResponse('tell me about the orchard gate', 'A gate in a wall? Never noticed it.', true);

    target('constable');
    assertResponse('tell me about the orchard gate', 'Not been round that side, sir.', true);
  });

  it('Was the kitchen door open or locked?', () => {
    all('kitchen door response', [
      'Was the kitchen door open or locked?',
      'Is the back door locked?',
      'Were the kitchen doors left open?',
    ]);

    // Neighbouring topics keep their own answers.
    assertResponse('Was the kitchen passage door blocked?', 'kitchen passage response');
    assertResponse('Was the study door locked?', 'locked study response');
    assertResponse('Was the study door locked from the outside?', 'locked study response');

    const cases = [
      ['goodbody', 'Open, dear - the outside doors are left open all hours'],
      ['billingsgate', 'Unlocked, sir, by long custom.'],
      ['bagsby', "It's never locked, sir"],
      ['arthur', 'Open, old boy - the bootprints led right up to it'],
      ['mellors', "Never locked, far as I've seen."],
      ['sarah', "I couldn't say, Inspector. I don't go into the kitchen."],
      ['millicent', "I've no idea - I never go through the kitchen."],
      ['redvers', "No idea. I haven't set foot in the kitchen"],
      ['constable', "Couldn't say, sir - I've kept to the drive."],
    ];
    for (const [key, expected] of cases) {
      target(key);
      assertResponse('Was the kitchen door open or locked?', expected, true);
    }
  });

  it('What time did you go to bed?', () => {
    all('alibi response', [
      'What time did you go to bed?',
      'When did you go to bed?',
      'Did you go to bed early?',
      'What time did you retire?',
    ]);
    assertResponse('Tell me about the bed', 'wildcard response');

    target('arthur');
    assertResponse('What time did you go to bed?',
      'Millicent and I were together in the music room at 10:30, and I turned in', true);
    target('sarah');
    assertResponse('What time did you go to bed?', 'At 10:30 I was reading', true);
    target('mellors');
    assertResponse('What time did you go to bed?',
      'I was in my cottage alone all evening, and in bed by 10:00', true);
  });

  it('Did anyone come through the pantry?', () => {
    all('pantry passage response', [
      'Did anyone come through the pantry?',
      'Did anyone pass through the pantry?',
      'Did anybody walk through the pantry?',
      'Could someone have crossed the pantry?',
    ]);

    // Place-name questions keep their existing answers.
    assertResponse("where is the butler's pantry", "arnold response");
    assertResponse("Tell me about the pantry", "wildcard response");

    target('goodbody');
    assertResponse('Did anyone come through the pantry?', 'Nobody, dear. The shot woke me at 11:20', true);

    target('bagsby');
    assertResponse('Did anyone come through the pantry?', "I was asleep, sir, so I couldn't say.", true);

    target('billingsgate');
    assertResponse('Did anyone come through the pantry?', 'I was asleep until Mr. Coniston woke me, sir.', true);

    target('arthur');
    assertResponse('Did anyone come through the pantry?', 'I went in to wake Billingsgate', true);

    // Suspects with no vantage point on the pantry fall back to their closest
    // entry, or wildcard.
    target('sarah');
    assertResponse('Did anyone come through the pantry', 'No - I was quite alone in the morning room the entire time.', true);
  });

  it('Who found the body?', () => {
    all('who found the body response', [
      'Who found the body?',
      'Who discovered the body?',
      'Who found the Colonel?',
      'Who found him?',
      'Who found the victim?',
      'Who was it that first found the body?',
    ]);

    // Neighbouring topics keep their own answers.
    assertResponse('Where did you find the body?', 'body location response');
    assertResponse('Where was the colonel found?', 'body location response');
    assertResponse('When was he found dead?', 'time of death response');
    assertResponse('What have you found so far?', 'evidence response');
    assertResponse('Who discovered', 'evidence response');

    target('arthur');
    assertResponse('Who found the body?', 'Billingsgate and I, old boy.', true);

    target('billingsgate');
    assertResponse('Who found the body?', 'Mr. Coniston and myself, sir.', true);

    target('millicent');
    assertResponse('Who found your father?', "Arthur and Billingsgate, I'm told.", true);

    target('sarah');
    assertResponse('Who found your husband?', 'Arthur and Billingsgate, I understand.', true);

    target('redvers');
    assertResponse('Who found the body?', "The young pup and the butler, so I'm told.", true);

    target('goodbody');
    assertResponse('Who found the body?', 'Mr. Coniston and Mr. B., dear.', true);

    target('bagsby');
    assertResponse('Who found the body?', 'Mr. Coniston and Mr. B., sir.', true);

    target('mellors');
    assertResponse('Who found the body?', 'The young gentleman and the butler, so I was told.', true);

    target('constable');
    assertResponse('Who found the body?', 'The young gentleman and the butler, sir', true);

    // Chester has no dedicated entry and uses the question wildcard.
    target('chester');
    assertResponse('Who found the body?', 'The cat regards the question with total indifference.', 1, 1)
  });

  const accusations = [
    'accuse',
    'guilty',
    'I accuse you!',
    'You did it',
    'You are the murderer',
    'You are the killer',
    'You killed the colonel',
    'You murdered the colonel',
    "J'accuse!",
    'I accuse you of murder',
    'I accuse you, confess!',
    'You are guilty!',
    'Did you shoot him?',
  ];

  it("I accuse you! (but don't have all the clues)", () => {
    all('premature accusation response', accusations);

    target("sarah");
    assertResponse('Did you shoot your husband?', "You mustn't say such things without evidence", true);

    target("millicent");
    assertResponse("Did you shoot your father?", 'That is a wicked thing to say without proof', true);
  });

  it('I accuse you! (the first time)', () => {
    for (const cmd of accusations) {
      resetFlags('all_clues');
      assertResponse(cmd, 'first accusation response');
    }

    target("sarah");
    assertResponse(
      'Did you shoot your husband?',
      "Sarah's hand goes to her throat",
      true,
    );

    target("millicent");
    assertResponse(
      "Did you shoot your father?",
      "Millicent's composure cracks for the first time",
      true,
    );
  });

  it('I accuse you! (subsequent times)', () => {
    for (const cmd of accusations) {
      resetFlags('all_clues', 'accuse_b4_tag');
      assertResponse(cmd, 'subsequent accusation response');
    }

    target("sarah");
    resetFlags('all_clues', 'accuse_b4_sarah');
    assertResponse(
      'Did you shoot your husband?',
      'She looks at you steadily now, some of the shock worn off',
      true,
    );

    target("millicent");
    resetFlags('all_clues', 'accuse_b4_millicent');
    assertResponse(
      "Did you shoot your father?",
      'Her jaw sets and she regards you with cold, level eyes.',
      true,
    );
  });

  it('Goodbye', () => {
    all('goodbye response', ['goodbye', 'bye', 'well, goodbye then', 'thanks for your time', 'thank you very much']);
  });

  it('INTERNAL: Test successful accusation response', () => {
    // With the flag unset falls back to the wildcard response...
    assertResponse('accuse_succeed', 'wildcard response');
    // ...but with it set the real response is used.
    flags.add('accuse_succeed');
    assertResponse('accuse_succeed', 'successful accusation response');
  });

  it('INTERNAL: Test failed accusation response', () => {
    assertResponse('accuse_fail', 'wildcard response');
    flags.add('accuse_fail');
    assertResponse('accuse_fail', 'failed accusation response');
  });

  it('Unhandled question falls back to the question wildcard', () => {
    all('unhandled question response', [
      '?',
      'who',
      'whose',
      'whom',
      'why',
      'what',
      'where',
      'when',
      'how',
      'which',
      'Whose shoes are these?',
    ]);

    target('sarah');
    assertResponseExactEquals(
      'What colour is the moon?',
      `"I'm afraid I really couldn't say. This has all been such a terrible shock."\n\n` +
      `[[red:That wasn't recognised. Try rephrasing it, or ask about a person, place, object or clue.]]`,
    );

    target('redvers');
    resetFlags('x_newspaper');
    assertResponse('Do you like soup?', "No idea whatsoever. Can we stick to the point?", true);
  });

  it('Something nonsensical falls back to the non-question wildcard', () => {
    all('wildcard response', [
      'xyzzy plugh',
      'doormat',
      'door-mat',
      'Tell me about the sleeping draught',
    ]);

    target('sarah');
    assertResponseExactEquals(
      'Arsenic and old lace',
      `"I'm not sure what you'd have me say to that, Inspector."\n\n` +
      `[[red:That wasn't recognised. Try rephrasing it, or ask about a person, place, object or clue.]]`,
    );
  });

});
