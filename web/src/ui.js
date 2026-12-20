// ui.js
//
// The transcript pane (with inline location images) and input line making up
// the browser UI shell - see step 18 (transcript/input), step 20 (image
// panel) and step 22 (input history) of
// web/docs/2026-09-23-web-port-plan-steps.md.
//
// Loosely mirrors what con.in$()/con.readln$() do in
// mmbasic/src/console.inc: print a prompt, then wait for a line of
// input. The MMBasic original blocks synchronously inside
// get_input$() -> con.in$() -> con.readln$(), spinning on Inkey$ one
// keystroke at a time; JS has no equivalent to that blocking wait, so
// readLine() here returns a Promise instead - see "main.js - the
// blocking loop becomes async" in
// web/docs/2026-09-23-javascript-web-port-plan.md. The eventual
// async game loop (main.js, step 19) will simply
// `const line = await ui.readLine("> ")`.
//
// Not ported here:
//  - con.in$()'s `echo` parameter, which controls whether the typed
//    line is written to a script-recording file (con.fd_out) - script
//    record/replay is out of scope for the web port (see "Out of
//    scope" in the plan doc). Once a line is submitted it is always
//    shown in the transcript, mirroring what a real terminal would
//    already display as part of its own scrollback.
//  - con.readln$()'s backspace/insert line editing - the browser's
//    native <input> already provides editing.
//  - word-wrap and [MORE] paging (con.flush()/con.show_more_prompt()) -
//    the browser wraps text on its own and the transcript simply
//    scrolls to the bottom before each prompt.
//
// Input history (step 22): Up/Down arrow keys browse previously
// submitted lines while a readLine() is pending, mirroring the Up/Down
// cases in con.readln$() and con.history_put(). The MMBasic original
// keeps history in a packed byte buffer manipulated with Peek/Memory
// Copy; here it is simply an array. Only non-empty lines are recorded,
// and (unlike con.history_put()) a line identical to the most recent
// entry is not recorded again.
//
// Location images (steps 20/27): setImage() appends the location's
// picture to the transcript, inline with the text, so scrolling back
// shows earlier images. Falls back to a coloured placeholder <div> if
// the image fails to load.

import { escapeHtml } from './console.js';

const DEFAULT_TRANSCRIPT_ID = 'transcript';
const DEFAULT_INPUT_ID = 'command-input';
const DEFAULT_PROMPT_ID = 'prompt';
const DEFAULT_RESTART_DIALOG_ID = 'restart-dialog';

// Maximum number of submitted lines remembered for Up/Down browsing.
const MAX_HISTORY = 100;

/**
 * Creates a UI instance bound to elements already present in the DOM
 * (see index.html's #transcript/#command-input/#prompt).
 *
 * @param {Object} [options]
 * @param {Element} [options.transcript]  Defaults to
 *                                        document.getElementById('transcript').
 * @param {Element} [options.scrollButton]  Button that returns the transcript to
 *                                          the bottom.
 * @param {HTMLInputElement} [options.input]  Defaults to
 *                                            document.getElementById('command-input').
 * @param {Element} [options.prompt]  Defaults to
 *                                    document.getElementById('prompt').
 * @param {HTMLDialogElement} [options.restartDialog]  Defaults to
 *                                                      #restart-dialog.
 * @param {Document} [options.doc]  Defaults to the global `document`.
 *                                  Overridable so this module can be
 *                                  exercised without a real browser DOM
 *                                  (see web/tests/ui.spec.js).
 * @returns {UI}
 */
export function createUI({ transcript, scrollButton, input, prompt, restartDialog, doc } = {}) {
  const document_ = doc ?? (typeof document !== 'undefined' ? document : undefined);
  if (!document_) throw new Error('UI: no document available; pass options.doc explicitly');

  return new UI(
    transcript ?? document_.getElementById(DEFAULT_TRANSCRIPT_ID),
    input ?? document_.getElementById(DEFAULT_INPUT_ID),
    prompt ?? document_.getElementById(DEFAULT_PROMPT_ID),
    document_,
    restartDialog ?? document_.getElementById(DEFAULT_RESTART_DIALOG_ID),
    scrollButton ?? document_.getElementById('scroll-bottom-button'),
  );
}

/**
 * Derives a stable, reasonably distinct HSL background colour from a
 * location id, for the image placeholder shown before real artwork
 * (web/images/, step 27) exists or when a specific image 404s. Pure
 * string hash - no dependency on the id's format.
 *
 * @param {string} id
 * @returns {string}  A CSS `hsl(...)` colour string.
 */
export function colourForId(id) {
  let hash = 0;
  for (let i = 0; i < id.length; i++) {
    hash = (hash * 31 + id.charCodeAt(i)) >>> 0;
  }
  const hue = hash % 360;
  return `hsl(${hue}, 35%, 28%)`;
}

export class UI {
  /**
   * @param {Element} transcriptEl  Output is appended here, one child
   *                                per printLine()/printSegments() call.
   * @param {HTMLInputElement} inputEl  The text input line. Starts
   *                                    disabled; readLine() enables it
   *                                    for the duration of the call.
   * @param {Element} promptEl  Shows the current prompt text while a
   *                            readLine() is pending; cleared once the
   *                            line is submitted.
   * @param {Document} doc  Used for createElement() when building
   *                        transcript lines and image panel content.
   * @param {HTMLDialogElement} [restartDialogEl]  Confirmation dialog for RESTART.
   * @param {Element} [scrollButtonEl]  Control for scrolling the transcript to the bottom.
   */
  constructor(transcriptEl, inputEl, promptEl, doc, restartDialogEl, scrollButtonEl) {
    if (!transcriptEl) throw new Error('UI: transcript element not found');
    if (!inputEl) throw new Error('UI: input element not found');
    if (!promptEl) throw new Error('UI: prompt element not found');

    this.transcriptEl = transcriptEl;
    this.inputEl = inputEl;
    this.promptEl = promptEl;
    this.doc = doc;
    this.restartDialogEl = restartDialogEl ?? null;
    this.scrollButtonEl = scrollButtonEl ?? null;
    this._scrollbarWidth = null;

    this._pendingSubmit = null; // set by readLine() while a line is awaited
    this._busy = false; // true from readLine() being called until its line is submitted
    this._linksActive = false;  // true only for a readLine() that opted in to clickable links
    this._replayCommands = [];
    this.resolveLink = null;    // (text) => command string; set by main.js
    this.resolveTalk = null;
    this.transcriptEl.addEventListener('click', (event) => this._onClick(event));
    this.transcriptEl.addEventListener('scroll', () => this._updateScrollButton());
    this.scrollButtonEl?.addEventListener('click', () => {
      this.transcriptEl.scrollTop = this.transcriptEl.scrollHeight;
      this._updateScrollButton();
    });
    this._updateScrollButton();

    // Command history, oldest first. _historyIndex === history.length means
    // "not browsing" (showing the line currently being typed, kept in _draft).
    this.history = [];
    this._historyIndex = 0;
    this._draft = '';

    this.inputEl.disabled = true;
    this.inputEl.addEventListener('keydown', (event) => this._onKeyDown(event));
    this.onSubmit = null; // optional (line) => void, called for every submitted line

    this._scrollAnchor = null; // element that must not scroll off the top on the next readLine()
    this._promptAnchor = null; // anchor in force for the currently pending prompt
    this._promptScrollEnabled = true;
    this._captureScrollAnchor = false;

    // The soft keyboard resizes the visual viewport after focus(); redo the scroll
    // after viewport-driven layout changes so it is computed against the visible
    // transcript size.
    globalThis.visualViewport?.addEventListener('resize', () => {
      this._updateScrollButton();
      if (this._pendingSubmit) {
        globalThis.requestAnimationFrame(() => {
          if (this._pendingSubmit) this._applyScroll();
        });
      }
    });
    globalThis.addEventListener?.('resize', () => this._updateScrollButton());
  }

  _onKeyDown(event) {
    if (event.key === 'ArrowUp' || event.key === 'ArrowDown') {
      if (!this._pendingSubmit) return;
      event.preventDefault();
      this._browseHistory(event.key === 'ArrowUp' ? -1 : 1);
      return;
    }

    if (event.key !== 'Enter') return;
    event.preventDefault();
    this._submitLine(this.inputEl.value);
  }

  _submitLine(line) {
    if (!this._pendingSubmit) return; // stray Enter/click with no readLine() pending
    this.inputEl.value = '';
    this.inputEl.disabled = true;
    this._recordHistory(line);

    const submit = this._pendingSubmit;
    this._pendingSubmit = null;
    submit(line);
  }

  _onClick(event) {
    if (!this._pendingSubmit) return;

    const target = event.target;
    const talk = target?.closest?.('.talk');
    if (talk) {
      if (!this._linksActive) return;
      if (!this.resolveTalk) return;
      const name = talk.previousElementSibling?.textContent;
      if (!name) return;
      this.inputEl.value = this.resolveTalk(name);
      this._historyIndex = this.history.length; // stop any in-progress history browse
      this._draft = '';
      this.inputEl.focus();
      const end = this.inputEl.value.length;
      this.inputEl.setSelectionRange?.(end, end);
      return;
    }

    const el = target?.closest?.('.link');
    if (el) {
      if (this._linksActive && this.resolveLink) this._submitLine(this.resolveLink(el.textContent));
      return;
    }

    if (target?.closest?.('a, button, [role="button"], .icon, svg')) return;
    if (this._isScrollbarClick(event)) return;
    this.inputEl.focus({ preventScroll: true });
  }

  _isScrollbarClick(event) {
    const rect = this.transcriptEl.getBoundingClientRect?.();
    if (!rect) return false;

    const leftScrollbar = this.transcriptEl.clientLeft;
    const rightScrollbar = this.transcriptEl.offsetWidth
      - this.transcriptEl.clientWidth
      - leftScrollbar;
    if (leftScrollbar > 0 && event.clientX < rect.left + leftScrollbar) return true;
    if (
      rightScrollbar > 0
      && event.clientX >= rect.left + leftScrollbar + this.transcriptEl.clientWidth
    ) return true;

    const topScrollbar = this.transcriptEl.clientTop;
    const bottomScrollbar = this.transcriptEl.offsetHeight
      - this.transcriptEl.clientHeight
      - topScrollbar;
    return bottomScrollbar > 0
      && event.clientY >= rect.top + topScrollbar + this.transcriptEl.clientHeight;
  }

  /**
   * Adds a submitted line to the history, mirroring con.history_put():
   * empty lines are never recorded. Unlike the original, a line identical
   * to the most recent entry is not recorded again. Oldest entries are
   * dropped beyond MAX_HISTORY. Also resets any in-progress browsing.
   *
   * @param {string} line
   */
  _recordHistory(line) {
    if (line !== '' && this.history[this.history.length - 1] !== line) {
      this.history.push(line);
      if (this.history.length > MAX_HISTORY) this.history.shift();
    }
    this._historyIndex = this.history.length;
    this._draft = '';
  }

  /**
   * Moves through the history: direction -1 (Up) goes to an older entry,
   * +1 (Down) to a newer one, ending back at the line that was being
   * typed before browsing began. Mirrors the Up/Down cases in
   * con.readln$().
   *
   * @param {number} direction  -1 for older, +1 for newer.
   */
  _browseHistory(direction) {
    const len = this.history.length;
    if (len === 0) return;

    if (this._historyIndex === len) this._draft = this.inputEl.value;

    const next = this._historyIndex + direction;
    if (next < 0 || next > len) return;

    this._historyIndex = next;
    this.inputEl.value = next === len ? this._draft : this.history[next];

    if (typeof this.inputEl.setSelectionRange === 'function') {
      const end = this.inputEl.value.length;
      this.inputEl.setSelectionRange(end, end);
    }
  }

  /**
   * Appends a single line of plain text to the transcript. Mirrors
   * con.println(s$) minus word-wrap (left to the browser) and colour
   * markup (see printSegments() for that).
   *
   * @param {string} [text]
   */
  printLine(text = '') {
    const div = this.doc.createElement('div');
    div.className = 'transcript-line';
    div.textContent = text;
    this._append(div);
  }

  /**
   * Appends an HTML string (as produced by markupToHtml()/printBody()) to the
   * transcript as a single block. The string must already be escaped.
   *
   * @param {string} html
   * @returns {Element}
   */
  printHtml(html, { scrollAnchor = false } = {}) {
    const div = this.doc.createElement('div');
    div.className = 'transcript-line';
    div.innerHTML = html;
    this._append(div);
    if (scrollAnchor) this._scrollAnchor = div;
    return div;
  }

  printFail(text) {
    this.printHtml(`<span class="colour-red">${escapeHtml(text)}</span>`);
  }

  /** Scrolls the transcript so the given line begins at the top of the view. */
  scrollToElement(element) {
    this.transcriptEl.scrollTop = Math.min(this.transcriptEl.scrollHeight, element.offsetTop);
    this._updateScrollButton();
  }

  /** Resolves true for YES and false for NO or dialog dismissal. */
  confirmRestart() {
    const dialog = this.restartDialogEl;
    if (!dialog) throw new Error('UI: restart dialog element not found');

    dialog.returnValue = '';
    return new Promise((resolve, reject) => {
      const onClose = () => {
        dialog.removeEventListener('close', onClose);
        resolve(dialog.returnValue === 'yes');
      };
      dialog.addEventListener('close', onClose);
      try {
        dialog.showModal();
      } catch (error) {
        dialog.removeEventListener('close', onClose);
        reject(error);
      }
    });
  }

  /** Offers `text` to the browser as a file download. */
  downloadText(filename, text) {
    const url = URL.createObjectURL(new Blob([text], { type: 'text/plain' }));
    const a = this.doc.createElement('a');
    a.href = url;
    a.download = filename;
    a.click();
    setTimeout(() => URL.revokeObjectURL(url), 0);
  }

  /**
   * Appends a location's image to the transcript, inline with the text
   * (so scrolling back reveals earlier images), mirroring the graphics
   * half of describe_loc() in mmbasic/src/adventlib.inc. Tries
   * `images/<locationId>.webp`; if it fails to load, swaps in a
   * deterministically-coloured placeholder <div> labelled with `label`
   * (see colourForId()).
   *
   * @param {string} locationId  e.g. "LOC017_DRIVE".
   * @param {string} label       Display text for the placeholder/alt text.
   */
  setImage(locationId, label) {
    const block = this.doc.createElement('div');
    block.className = 'transcript-image';

    const img = this.doc.createElement('img');
    img.src = `images/${locationId}.webp`;
    img.alt = label;
    img.addEventListener('error', () => {
      img.remove();
      this._showImagePlaceholder(block, locationId, label);
    });
    block.appendChild(img);
    this._append(block);
  }

  _showImagePlaceholder(block, locationId, label) {
    const placeholder = this.doc.createElement('div');
    placeholder.className = 'image-placeholder';
    placeholder.style.backgroundColor = colourForId(locationId);
    placeholder.textContent = label;
    block.appendChild(placeholder);
  }

  /**
   * Prompts for and waits for one line of input, mirroring con.in$():
   * scrolls the transcript to the bottom, shows promptText, enables and
   * focuses the input line, and resolves with whatever the person typed
   * once they press Enter. The submitted line (prompt plus text) is
   * always appended to the transcript, mirroring what would already be
   * visible in a real terminal's scrollback. Up/Down arrow keys browse
   * previously submitted lines while the call is pending (see
   * _browseHistory()).
   *
   * Only one readLine() may be pending at a time, mirroring the
   * original's single blocking get_input$() call in the game loop.
   *
   * @param {string} [promptText]
   * @param {{links?: boolean, scroll?: boolean, appendTo?: Element}} [options]
   * @returns {Promise<string>}
   */
  readLine(promptText = '', { links = false, scroll = true, appendTo } = {}) {
    if (this._busy) {
      throw new Error('UI.readLine() called while a previous call is still pending');
    }
    this._busy = true;
    this._scrollToBottom(scroll);
    const replaying = this._replayCommands.length > 0;
    const promise = this._readLine(promptText, links, !replaying, appendTo);
    if (replaying) this._submitLine(this._replayCommands.shift());
    return promise;
  }

  _readLine(promptText, links = false, focus = true, appendTo) {
    this._linksActive = links;
    this.promptEl.textContent = promptText;
    this.inputEl.disabled = false;
    if (focus) this.inputEl.focus({ preventScroll: true });

    return new Promise((resolve) => {
      this._pendingSubmit = (line) => {
        this._linksActive = false;
        this.promptEl.textContent = '';
        this._busy = false;
        this._promptAnchor = null;
        this.onSubmit?.(line);
        if (appendTo) {
          if (line) {
            const answer = this.doc.createElement('span');
            answer.className = 'colour-yellow';
            answer.textContent = ` ${line}`;
            appendTo.appendChild(answer);
          }
        } else {
          const fullLine = escapeHtml(promptText + line);
          this.printHtml(`<span class="colour-yellow">${fullLine}</span>`);
        }
        this._captureScrollAnchor = true;
        resolve(line);
      };
    });
  }

  queueReplay(commands) {
    this._replayCommands = [...commands];
    if (this._pendingSubmit && this._replayCommands.length > 0) {
      this._submitLine(this._replayCommands.shift());
    }
  }

  cancelReplay() {
    this._replayCommands = [];
  }

  _append(el) {
    this.transcriptEl.appendChild(el);
    if (this._captureScrollAnchor) {
      this._scrollAnchor = el;
      this._captureScrollAnchor = false;
    }
    this._updateScrollButton();
  }

  _updateScrollButton() {
    const scrollbarWidth = Math.max(0, this.transcriptEl.offsetWidth - this.transcriptEl.clientWidth);
    if (scrollbarWidth !== this._scrollbarWidth) {
      this._scrollbarWidth = scrollbarWidth;
      this.doc.documentElement?.style?.setProperty(
        '--transcript-scrollbar-width',
        `${scrollbarWidth}px`,
      );
    }
    if (!this.scrollButtonEl) return;
    this.scrollButtonEl.hidden =
      this.transcriptEl.scrollTop + this.transcriptEl.clientHeight >= this.transcriptEl.scrollHeight - 1;
  }

  /**
   * Empties the transcript entirely - used by RESTART, which (unlike a
   * normal room re-description) should start the player back at a blank
   * screen rather than leave the previous game's scrollback in place.
   * Does not touch command history (Up/Down browsing still recalls
   * earlier-typed lines).
   */
  clear() {
    this.transcriptEl.replaceChildren();
    this._scrollAnchor = null;
    this._promptAnchor = null;
    this._promptScrollEnabled = true;
    this._captureScrollAnchor = false;
    this._updateScrollButton();
  }

  _scrollToBottom(enabled = true) {
    this._promptScrollEnabled = enabled;
    this._promptAnchor = this._scrollAnchor;
    this._scrollAnchor = null; // one-shot: only applies to the next prompt
    this._applyScroll();
  }

  _applyScroll() {
    if (!this._promptScrollEnabled) {
      this._updateScrollButton();
      return;
    }
    const anchor = this._promptAnchor;
    const maxScroll = this.transcriptEl.scrollHeight - this.transcriptEl.clientHeight;
    this.transcriptEl.scrollTop = anchor && maxScroll > anchor.offsetTop
      ? anchor.offsetTop
      : this.transcriptEl.scrollHeight;
    this._updateScrollButton();
  }

  /** True only at the main command prompt, where canned commands are accepted. */
  canSubmitQuick() {
    return !!this._pendingSubmit && this._linksActive;
  }

  /** Submits a canned command, but only at the main command prompt. */
  submitQuick(command) {
    if (!this.canSubmitQuick()) return;
    this._submitLine(command);
  }

  /** Returns focus to the active game's input prompt. */
  focusInput() {
    if (this._pendingSubmit) this.inputEl.focus({ preventScroll: true });
  }

  /** Resolves any pending input prompt with an empty line. */
  cancelPendingReadLine() {
    if (!this._pendingSubmit) return false;
    this._submitLine('');
    return true;
  }
}
