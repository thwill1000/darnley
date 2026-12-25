# The Sealed Room Murder

A winter's day at Darnley Park. Colonel Sebastian Darnley lies dead in his study, shot the previous evening. The doors and window were locked from the inside, and only two men held keys: the Colonel himself and his faithful butler.

You have been summoned to uncover how a sealed-room murder could have been committed - and by whom.

## Starting the game

From the `darnley/` folder:

* **Colour Maximite 2 / PicoMite (VGA, HDMI, PicoCalc):** `*darnley`
* **Linux (with `mmbasic` on your `PATH`):** `mmbasic darnley.bas`

## Playing

Type a command (case-insensitive) and press `ENTER`. When `[MORE]` appears, press any key to continue.

| Command | Shortcut | Effect |
| --- | --- | --- |
| `GO <location>` | — | Move to a nearby location. |
| `GO` | — | List the places you can reach from here. |
| `LOOK` | — | Describe your current location again. |
| `EXAMINE <object>` | `X <object>` | Look closely at something. |
| `SAY <topic>` | `"<topic>` | Speak to the suspect here. |
| `SAY <name>, <topic>` | `"<name>, <topic>` | Speak to a specific suspect when more than one is present. |

**Examples:**

```
GO hall
EXAMINE window
X footprints
SAY Sarah, where was the key?
"What happened last night?
```

## The suspects

* **Sarah Darnley** — the Colonel's wife
* **Millicent Darnley** — the Colonel's daughter
* **Arthur Coniston** — Millicent's fiance
* **Sir Redvers Slingsby** — a friend of the Colonel
* **Arnold Billingsgate** — the butler
* **Mildred Goodbody** — the cook
* **Norah Bagsby** — the housemaid
* **Ronald Mellors** — the gamekeeper

## Solving the mystery

* **Examine everything.** Clues are discovered by inspecting your surroundings; the game will tell you when you find one.
* **Follow up on evidence.** Suspects often have more to say once you have seen a clue.
* **Compare stories.** Not everyone tells the whole truth.
* **Rephrase when stuck.** If a question isn't understood, try asking about a specific person, place, or object.
* You **DO NOT** need to `TAKE` or otherwise manipulate any objects, only `EXAMINE` them.

When you have gathered the evidence and are ready to make your accusation, go to your suspect and say:

```
SAY <name>, you are guilty
```

You will be asked a series of follow-up questions—keep each answer short. To abandon the accusation, press `ENTER` on a blank line.

## Other commands

| Command | Effect |
| --- | --- |
| `HELP` | Show the command summary. |
| `RECAP` | Show the introduction and suspect list again. |
| `SAVE` / `RESTORE` | Save or reload your progress (10 slots). |
| `RECORD ON` / `RECORD OFF` | Record your commands to a script file. |
| `REPLAY` | Play back a recorded script. |
| `FONT DEFAULT` \| `SERIF` \| `SMALL` | Change the display font. |
| `QUIT` (or `Ctrl-C`) | Restart or leave the game. |