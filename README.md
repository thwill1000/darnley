# The Sealed Room Murder

A murder mystery adventure game for MMBasic and the web.

(c) 1987-2026 Tom & Jim Williams, All Rights Reserved

- **IFID:** DFE61186-F020-4FC9-A432-262518D8A8E2
- **IFDB entry:** https://ifdb.org/viewgame?id=w6974fqpqpjj0x3f

Development is active on two versions of the game engine that share data and
graphics resources:

- `mmbasic/` is an MMBasic version for Colour Maximite 2 and PicoMite (VGA & HDMI).
- `web/` is a JavaScript SPA version.

## Project history

The original design dates back to a family holiday on Mull in 1987
(when I would have been 13.) My dad and I devised the game over a
series of country/mountain walks and wrote up the design in the evenings
(the original papers are now lost, or misfiled.) I also recall
trying to interest my mum in giving a perspective on what girls might
want in a video game. The intended target was the ZX Spectrum but if
an implementation was ever started it has been lost (alongside
everything else I wrote for the ZX Spectrum, BBC Micro and Amiga 500.)

Presumably shortly afterwards I recall starting an implementation in
BBC BASIC but abandoned it due to memory constraints (and lack of
talent.)

In the late 1990's whilst at University I revived the idea and created
an almost complete implementation in OPL on the Psion 3a.

In August 2013 I wrote a C# utility to convert the Psion database file
(.dbf) to XML and after a brief flirtation with the possibilities of a
.ASPX web-app I started an implementation (over another holiday with my
parents) in the TADS 3 Interactive Fiction development system.
This attempt didn't continue beyond the holiday, one of the reasons
was a realisation that the game as designed was too primitive for
modern expectations, and it was no Hobbit by 1980's standards either.

In 2019 I archived all extant files on GitHub (now moved to `archive/`).

At the end of March 2026 I started development of an MMBasic version which in
September 2026 was joined by a (largely AI implemented) JavaScript SPA version.

## Project structure

### .github/
  GitHub Actions workflows. `deploy.yml` builds the web edition and deploys
  it to GitHub Pages.

### archive/
  Historical implementations and resources.

#### archive/dbf-converter/
  C# code for converting `archive/psion3a/database/source.dbf` to
  `archive/darnley.xml`.

#### archive/psion3a/
  Incomplete implementation for the Psion 3a.
  The file `archive/psion3a/darnley.doc` is not an MS Word document,
  presumably it is the format used by the Psion 3a's native
  word-processor.

#### archive/tads3/
  Incomplete TADS 3 implementation.

### docs/
  Design notes and implementation plans for the MMBasic and web editions,
  including the JavaScript web-port design and feature plans.

### mmbasic/
  The MMBasic implementation.

  - `src/` contains the game entry point and implementation modules.
  - `images/` contains the generated location and screen images.
  - `saves/` and `scripts/` contain saved games and walkthrough scripts.
  - `build.sh` creates the distributable package in `dist/`.

### shared/
  Resources shared by both editions.

  - `data/` contains the canonical adventure and dialogue data.
  - `graphics/images/` contains source images used to generate edition-specific formats.
  - `graphics/prompts/` contains prompts used to generate the source images.
  - `graphics/convert-images.sh` generates JPEGs for MMBasic and WebP images for the web edition.
  - `testdata/` contains fixtures used by both implementation test suites.

### web/
  The JavaScript SPA implementation.

  - `src/` contains the JavaScript application source.
  - `data/` is generated from `../shared/data/` by the web lifecycle scripts and deploy workflow.
  - `images/` contains the web-optimised location and screen images.
  - `tests/` contains the Vitest test suite.
  - `scripts/` contains web build and generation utilities.
  - `package.json` contains the web edition dependencies and scripts.
