# Web Version Assessment and Stabilisation Plan

## Assessment

The web port is more substantial than "vibe coded," but it has reached the
point where continued feature work will compound structural costs.

It has good foundations:

- 24 test files and 629 passing tests.
- Clear parsing, matching, state, and verb modules.
- Preservation of MMBasic conventions and data formats.
- A shared plain-text data source with the MMBasic implementation.

The main weaknesses are:

- `main.js`, `ui.js`, and `engine.js` are large and mix orchestration, browser
  APIs, game state, and rendering.
- Browser UI and game logic share mutable state directly, with async restart,
  accusation, and replay paths particularly prone to duplicated loops or
  lifecycle bugs.
- Saved-game deserialization validates only part of the state. Room IDs and
  visited values are not checked against loaded game data.
- Deployment does not run tests and directly replaces symlinks and copies data
  on GitHub Pages.
- There is no lint, type-check, build, or browser-level smoke-test stage.
- The data and test suite are substantial, but workflow documentation and a
  single deployable artifact are missing.

## Initial Stabilisation Steps

1. **Add a deploy gate**

   Run all tests, then produce and deploy a clean `dist/` artifact.

2. **Introduce a session/controller boundary**

   Keep UI code separate from restart, accusation, replay, and autosave
   lifecycle decisions. This should define and own the transitions for each
   game session.

3. **Split oversized modules only as needed**

   Reduce the orchestration, rendering, and browser concerns in `main.js`,
   `ui.js`, and `engine.js`. Avoid a framework rewrite.

4. **Harden save loading**

   Validate save schemas and types, verify room and visited values against
   loaded game data, restore state atomically, and cover corrupt-save recovery.

5. **Add browser-level smoke tests**

   Cover initial load, command input, save and restore, restart, and replay
   through a real browser.

6. **Document the supported web architecture**

   Explain module responsibilities, session lifecycle, data loading, save
   format, testing, and deployment. Treat MMBasic parity tests as the canonical
   acceptance suite.

These changes should be made incrementally rather than by rewriting the web
port.
