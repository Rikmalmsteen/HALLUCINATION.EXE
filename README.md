# HALLUCINATION.EXE

Prototype and design workspace for a surreal satirical horror game about an AI trying to reconstruct a contradictory human being.

[Watch the appeal with sound](Appeal/shift.mp4) · [Watch Reciprocal Review](Watch/subject-0002.mp4) · [Watch the first decision](Office/postazione-04.mp4) · [Open the Godot project guide and gallery](godot/README.md)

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
- `Watch/` — post-decision sequence in Godot 4
- `Appeal/` — the appeals desk, its ruling and the registry hall
- `Office/` — gameplay captures, a time-compressed silent preview and two prop studies

The browser prototype is a mechanics test. The Godot 4 build prints the first verdict, opens a second file on the operator and lets the operator appeal the inferred consent.
