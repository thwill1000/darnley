// main.js
//
// The async game loop - see step 19 of
// web/docs/2026-09-23-web-port-plan-steps.md. A faithful transliteration
// of the blocking loop in mmbasic/src/darnley.bas:53-101, replacing
// get_input$()'s blocking wait with ui.readLine() (see "main.js - the
// blocking loop becomes async" in
// web/docs/2026-09-23-javascript-web-port-plan.md).

import {
  HELP_TEXT_ID,
  INTRO_TEXT_ID,
  parseLocations,
  parseAdditionalExits,
  parseObjects,
  parseReplacements,
  parseClues,
  parseQuestions,
  parseMessages,
  parseMsgFile,
} from './data.js';
import { createState, hasFlag, setVisited, isVisited, serializeState, deserializeState } from './state.js';
import {
  VERB_HANDLERS,
  linkCommand,
  linkOptions,
  locationById,
  messageHtml,
  talkInput
} from './verbs.js';
import { handleNewAccusation } from './accuse.js';
import { handleNewClue } from './clues.js';
import { parseCommand } from './words.js';
import { printBody } from './engine.js';
import {
  recordCommand, clearTranscript, loadCommands, transcriptText, parseReplayScript,
} from './transcript.js';
import { createUI } from './ui.js';
import { APP_VERSION } from './version.js';

const DATA_DIR = 'data/';

const START_ROOM = 'LOC017_DRIVE';
const TITLE = 'The Sealed Room Murder';
const COPYRIGHT = '© 1987-2026 Tom & Jim Williams'
const AUTOSAVE_KEY = 'darnley_autosave'; // separate from the darnley_save_N slots

/**
 * Fetches and parses advent.dat, messages.dat, and every person-object's
 * per-suspect .msg file (if one exists - mirrors the
 * "Mm.Info(Exists File ...msg)" check in verb_say()) into the structures
 * the engine functions expect.
 *
 * @returns {Promise<{locations: object[], additionalExits: object[], objects: object[],
 *   replacements: object[], clues: string[], questions: object[], messages: Map, msgFiles: Map}>}
 */
export async function loadGameData() {
  const adventText = await fetchText(DATA_DIR + 'advent.dat');
  const messagesText = await fetchText(DATA_DIR + 'messages.dat');

  const locations = parseLocations(adventText);
  const additionalExits = parseAdditionalExits(adventText);
  const objects = parseObjects(adventText);
  const replacements = parseReplacements(adventText);
  const clues = parseClues(adventText);
  const questions = parseQuestions(adventText);
  const messages = parseMessages(messagesText);

  const msgFiles = new Map();
  for (const obj of objects) {
    if (!obj.isPerson) continue;
    const filename = `${obj.id.toLowerCase()}.msg`;
    try {
      const text = await fetchText(DATA_DIR + filename);
      msgFiles.set(obj.id, parseMsgFile(text));
    } catch {
      // No dedicated .msg file for this person - verbSay() falls back to
      // "<ID>_SAY_RESPONSE" in messages.dat, same as the MMBasic original.
    }
  }

  return {
    locations,
    additionalExits,
    objects,
    replacements,
    clues,
    questions,
    messages,
    msgFiles,
  };
}

async function fetchText(path) {
  const response = await fetch(path);
  if (!response.ok) throw new Error(`Failed to fetch ${path}: ${response.status}`);
  return response.text();
}

/**
 * Describes the current location to the UI: prints its name, and then its
 * messages.dat body. The image (and the blank line following it) is shown
 * only on the room's first visit.
 *
 * @param {import('./ui.js').UI} ui
 * @param {object} state
 * @param {object} gameData
 */
function showLocation(ui, state, gameData) {
  const location = locationById(gameData.locations, state.room);
  const locationName = `${location.name[0].toUpperCase()}${location.name.slice(1)}`;
  ui.printHtml(`<span class="colour-green title">${locationName}</span>`, { scrollAnchor: true });
  ui.printLine();
  if (!isVisited(state, state.room)) {
    ui.setImage(location.id, location.name);
    ui.printLine();
  }
  const entries = gameData.messages.get(location.id);
  const entry = entries ? entries.find((e) => e.requires.every((t) => state.flags.has(t))) : null;
  ui.printHtml(entry ? printBody(entry.body, linkOptions(gameData, state)) : '');   // was { links: true }
  setVisited(state, state.room, true);
}

/**
 * Sets up a fresh state object for a new session: sets the starting room,
 * attempts an autosave restore if requested, and clears the starting
 * room's visited flag - its first describe is always "unvisited", whether
 * this is a brand new game, a RESTART, or a restored autosave.
 *
 * @param {object} state
 * @param {boolean} restore  True to attempt restoring the autosave.
 * @returns {boolean} true if an autosave was successfully restored.
 */
export function prepareSession(state, restore) {
  state.room = START_ROOM;
  const restored = restore ? tryRestoreAutosave(state) : false;
  setVisited(state, state.room, false);
  return restored;
}

/**
 * Runs the game loop against an already-created UI - mirrors the
 * `Do ... Loop` in darnley.bas. Never returns under normal play.
 *
 * @param {import('./ui.js').UI} ui
 * @param {() => void} [onFinished]
 * @param {{isRestartRequested?: () => boolean, onAccusationChange?: (active: boolean) => void}} [controls]
 */
export async function startGame(ui, onFinished, controls = {}) {
  const gameData = await loadGameData();
  let restore = true;
  ui.onSubmit = (line) => { recordCommand(line); };

  // Outer loop: each iteration is one "session"
  for (;;) {
    const state = createState(gameData.locations.length);
    const restored = prepareSession(state, restore);
    if (!restored) clearTranscript(); // fresh game or RESTART: start a new transcript
    await showSplashIntro(ui, gameData, state, restored);
    restore = false;

    const outcome = await runCommandLoop(ui, gameData, state, {
      scrollFirstPrompt: restored,
      ...controls,
    });
    if (outcome === 'quit') {
      ui.cancelReplay?.();
      onFinished?.();
      return;
    }

    // outcome === 'restart'
  }
}

/**
 * Clears the transcript and shows the title banner, then either a
 * "Welcome back" message (resuming an autosaved game) or the full splash
 * screen/intro/help text (a brand new or just-restarted game).
 *
 * @param {import('./ui.js').UI} ui
 * @param {object} gameData
 * @param {object} state
 * @param {boolean} welcomeBack  True to show the "Welcome back" message
 *                               instead of the splash/intro/help.
 */
async function showSplashIntro(ui, gameData, state, welcomeBack) {
  ui.clear();
  ui.printHtml(`<br/><br/><span class="colour-green title">${TITLE}</span>`);
  ui.printHtml(`<span class="colour-green">${COPYRIGHT}</span>`);
  ui.printHtml(`<span class="colour-green">Version ${APP_VERSION}</span>`);
  ui.printLine();

  if (welcomeBack) {
    ui.printHtml(messageHtml(gameData.messages, 'WELCOME_BACK_WEB', state));
    ui.printLine();
    return;
  }

  ui.setImage('SPLASH_SCREEN', TITLE);
  ui.printLine();
  ui.printHtml(messageHtml(gameData.messages, INTRO_TEXT_ID, state));
  ui.printLine();
  ui.printHtml(messageHtml(gameData.messages, HELP_TEXT_ID, state));
  ui.printLine();
}

/**
 * Runs the inner prompt/response loop - mirrors the `Do ... Loop` in
 * darnley.bas, up to (but not including) the `If state.restart% Then Goto
 * game_start` check, which the caller implements by re-entering this
 * function after showSplashIntro().
 *
 * @param {import('./ui.js').UI} ui
 * @param {object} gameData
 * @param {object} state
 * @param {{scrollFirstPrompt?: boolean}} [options]
 * @returns {Promise<'quit'|'restart'>}
 */
async function runCommandLoop(ui, gameData, state, {
  scrollFirstPrompt = true,
  isRestartRequested = () => false,
  onAccusationChange = () => {},
} = {}) {
  let redescribe = true;
  let firstPrompt = true;
  ui.resolveLink = (text) => linkCommand(gameData, state, text);
  ui.resolveTalk = talkInput;

  for (;;) {
    if (redescribe) {
      showLocation(ui, state, gameData);
      redescribe = false;
    }

    autosave(state);   // <-- state is consistent here, before every prompt

    ui.printLine();
    const scroll = !firstPrompt || scrollFirstPrompt;
    firstPrompt = false;
    const cmd = await ui.readLine('What would you like to do? ', { links: true, scroll });
    if (isRestartRequested()) return 'restart';
    ui.printLine();
    const parsed = parseCommand(cmd);

    if (parsed.failed) {
      ui.printLine(parsed.message);
      continue;
    }
    if (parsed.words.length === 0) continue;

    const handler = VERB_HANDLERS[parsed.verb];
    if (!handler) {
      const text = "I don't know the command `" + parsed.words[0].toUpperCase() + "`, try `HELP`.";
      ui.printFail(text);
      continue;
    }

    const oldRoom = state.room;
    const result = await handler(gameData, state, parsed.words, ui);
    if (result.html) ui.printHtml(result.html);
    if (result.errorMessage) ui.printFail(result.errorMessage);

    if (hasFlag(state, 'new_clue')) {
      const announcement = handleNewClue(state, gameData.clues, gameData.messages);
      if (announcement) ui.printHtml(announcement);
    }

    if (hasFlag(state, 'new_accuse')) {
      onAccusationChange(true);
      let accuseOutcome;
      try {
        accuseOutcome = await handleNewAccusation(gameData, state, ui);
      } finally {
        onAccusationChange(false);
      }
      if (isRestartRequested()) return 'restart';
      if (accuseOutcome.quit) {
        clearAutosave();
        return 'quit';
      } // won: input stays disabled
      if (accuseOutcome.redescribe) redescribe = true;
    }

    if (result.restart) return 'restart';
    if (result.redescribe) redescribe = true;
  }
}

if (typeof window !== 'undefined' && typeof document !== 'undefined') {
  window.addEventListener('DOMContentLoaded', () => {
    const ui = createUI();

    // LOOK button wiring
    const look = document.getElementById('look-button');
    const setLookDisabled = setupLookButton(look, ui);
    pinToVisualViewport(look);

    const scrollButton = document.getElementById('scroll-bottom-button');
    pinToVisualViewport(scrollButton, 'bottom');

    // MENU button wiring
    const menuButton = document.getElementById('menu-button');
    let setFinishedMenu = () => {};
    let accusationActive = false;
    let restartAfterAccusation = false;
    const reportGameError = (err) => {
      console.error(err);
      ui.printLine('A fatal error occurred - see the browser console for details.');
    };
    const runGame = () => {
      restartAfterAccusation = false;
      startGame(ui, () => setFinishedMenu(true), {
        isRestartRequested: () => {
          const requested = restartAfterAccusation;
          restartAfterAccusation = false;
          return requested;
        },
        onAccusationChange: (active) => {
          accusationActive = active;
          setLookDisabled(active);
        },
      }).catch(reportGameError);
    };
    const scriptUpload = document.getElementById('script-upload');
    setupScriptUpload(scriptUpload, ui);
    setFinishedMenu = setupMenu(
      menuButton,
      document.getElementById('menu-dialog'),
      ui,
      (command) => {
        if (command === 'restart') {
          ui.confirmRestart().then((confirmed) => {
            if (!confirmed) return;
            setFinishedMenu(false);
            runGame();
          }).catch(reportGameError);
        } else if (command === 'download') {
          ui.downloadText('darnley-transcript.txt', transcriptText(loadCommands()));
        }
      },
      () => scriptUpload?.click(),
      {
        isAccusing: () => accusationActive,
        onAccusationRestart: () => {
          ui.confirmRestart().then((confirmed) => {
            if (!confirmed) {
              ui.focusInput();
              return;
            }
            ui.cancelReplay();
            restartAfterAccusation = true;
            ui.cancelPendingReadLine();
          }).catch(reportGameError);
        },
      },
    );
    pinToVisualViewport(menuButton);

    fitToVisualViewport(document.getElementById('app'));

    runGame();
  });
}

export function setupLookButton(button, ui) {
  if (!button) return () => {};

  button.addEventListener('click', () => ui.submitQuick('look'));
  return (disabled) => { button.disabled = disabled; };
}

  /** Sizes #app to the visual viewport so the soft keyboard doesn't cover the transcript. */
  function fitToVisualViewport(app) {
    const vv = window.visualViewport;
    if (!vv || !app) return;

    const update = () => {
      app.style.height = `${vv.height}px`;
      app.style.position = 'relative'; // not a transform: that would re-base the position:fixed buttons
      app.style.top = `${vv.offsetTop}px`;
      window.scrollTo(0, 0);
    };

    vv.addEventListener('resize', update);
    vv.addEventListener('scroll', update);
    update();
  }

/**
 * Wires the menu button to its dialog. At the end screen and during an
 * accusation, only Restart, Download, and Cancel remain available.
 */
export function setupMenu(button, dialog, ui, onFinishedCommand, onReplayScript, options = {}) {
  if (!button || !dialog) return () => {};

  const { isAccusing = () => false, onAccusationRestart } = options;
  let finished = false;
  const promptOnlyOptions = [...dialog.querySelectorAll('button')]
    .filter((option) => ['help', 'recap', 'save', 'restore', 'replay'].includes(option.value));
  const updatePromptOptions = () => {
    promptOnlyOptions.forEach((option) => { option.hidden = finished || isAccusing(); });
  };
  const setFinished = (value) => {
    finished = value;
    updatePromptOptions();
  };

  button.addEventListener('click', () => {
    const accusing = isAccusing();
    if (!finished && !accusing && !ui.canSubmitQuick()) return;
    updatePromptOptions();
    dialog.returnValue = ''; // Escape leaves the previous choice in place
    dialog.showModal();
  });

  dialog.addEventListener('close', () => {
    const command = dialog.returnValue;
    dialog.returnValue = '';
    const accusing = isAccusing();
    updatePromptOptions();
    if (!command) {
      ui.focusInput?.();
      return;
    }
    if (finished) {
      if (command === 'restart' || command === 'download') onFinishedCommand?.(command);
      return;
    }
    if (accusing) {
      if (command === 'restart') onAccusationRestart?.();
      else if (command === 'download') {
        onFinishedCommand?.('download');
        ui.focusInput?.();
      }
      return;
    }
    if (command === 'replay') {
      ui.focusInput?.();
      onReplayScript?.();
      return;
    }
    ui.submitQuick(command);
  });

  return setFinished;
}

export function setupScriptUpload(input, ui) {
  if (!input) return;

  input.addEventListener('change', async () => {
    const file = input.files?.[0];
    input.value = '';
    if (!file) return;
    if (!file.name.toLowerCase().endsWith('.scr')) {
      ui.printFail('Please select a .scr script file.');
      return;
    }

    let text;
    try {
      text = await file.text();
    } catch (error) {
      console.error(error);
      ui.printFail('Unable to read the selected script file.');
      return;
    }

    const commands = parseReplayScript(text);
    if (commands.length === 0) {
      ui.printFail('The selected script contains no commands.');
      return;
    }
    if (!ui.canSubmitQuick()) {
      ui.printFail('A script can only be replayed at the main command prompt.');
      return;
    }

    ui.queueReplay(commands);
  });
}

/** Keeps a position:fixed element pinned to the visual viewport. */
function pinToVisualViewport(el, vertical = 'top') {
  const vv = window.visualViewport;
  if (!vv || !el) return;

  const update = () => {
    const layoutWidth = document.documentElement.clientWidth;
    const dx = vv.offsetLeft + vv.width - layoutWidth; // right-edge correction
    const dy = vertical === 'bottom'
      ? vv.offsetTop + vv.height - document.documentElement.clientHeight
      : vv.offsetTop;
    el.style.transform = `translate(${dx}px, ${dy}px)`;
  };

  vv.addEventListener('resize', update);
  vv.addEventListener('scroll', update);
  update();
}

function autosave(state) {
  try { localStorage.setItem(AUTOSAVE_KEY, serializeState(state, 'autosave')); } catch { /* storage full/disabled */ }
}

function clearAutosave() {
  try { localStorage.removeItem(AUTOSAVE_KEY); } catch { /* ignore */ }
}

function tryRestoreAutosave(state) {
  try {
    const json = localStorage.getItem(AUTOSAVE_KEY);
    return json !== null && deserializeState(state, json).ok;
  } catch { return false; }
}
