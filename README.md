# HALLUCINATION.EXE

Prototype and design workspace for a surreal satirical horror game about an AI trying to reconstruct a contradictory human being.

[Watch the 14-second office preview](Office/postazione-04.mp4) · [Open the Godot project guide and gallery](godot/README.md)

![Station 04 at the first decision in Godot 4](Office/original.png)

## Current direction

The first playable target is a vertical slice:

- one impossible late-1990s office;
- one interactive CRT validation terminal;
- one human portrait treated as evidence;
- four stages of AI reconstruction;
- three decisions: APPROVE, REJECT, LEAVE UNRESOLVED;
- visible changes in the room after each decision.

## Repository layout

- `codex/START_HERE.md` — implementation brief for Codex Cloud
- `design/GDD_PROVVISORIO.md` — current game design document
- `prototypes/browser/` — playable browser prototype
- `godot/` — first playable minute, tests, Blender sources and export scripts
- `Office/` — gameplay captures, a time-compressed silent preview and two prop studies

The browser prototype is a mechanics test. The Godot 4 build runs through the first decision and prints the resulting portrait.
