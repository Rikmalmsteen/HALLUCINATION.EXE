# Codex Cloud handoff

You are working on HALLUCINATION.EXE, a surreal satirical horror game.

## Immediate goal

Build the first Godot vertical slice, not the entire game.

The slice must contain:

1. a fixed-camera low-poly 3D office;
2. a grotesque beige CRT workstation;
3. a 2D interactive terminal rendered inside the CRT;
4. a boot sequence lasting roughly one minute;
5. one portrait evidence file;
6. four visual states: ORIGINAL, APPROVED, CORRECTED, UNRESOLVED;
7. three decisions: APPROVE, REJECT, LEAVE UNRESOLVED;
8. one visible room change after the decision;
9. procedural CRT, scanline and glitch effects;
10. placeholder audio hooks for boot, printer, terminal and corrupted voice.

## Technical direction

Use Godot 4. Keep the camera fixed or nearly fixed. Use Blender-ready modular props, but begin with a graybox so the slice is playable quickly. The CRT screen should use a SubViewport or equivalent UI-to-texture approach. Keep the terminal, AI logic, photo corruption and room state in separate scripts.

Do not add walking, combat, inventory bloat or a large map yet. The vertical slice succeeds if, after ten minutes, the player asks whether they are correcting the AI or teaching it to become human.

## Tone

Grotesque, intimate, bureaucratic, funny and disturbing. The world should look assembled by an AI that has seen many offices but never understood what an office is.

## First implementation order

1. Create the Godot project and scene folders.
2. Graybox the office and CRT.
3. Implement the boot terminal.
4. Implement the portrait state machine.
5. Add the three decision buttons.
6. Make the room react.
7. Add shader and audio placeholders.
8. Test the one-minute flow before expanding content.
