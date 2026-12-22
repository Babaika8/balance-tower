# Reference garden

Editable source: `art_review/claude-reference/zen_reference.blend`.
Builder and flattened vector source: `art_review/claude-reference/tools/`.
The provided SVG reference is attributed to Freepik. Preserve the credit.

`zen_reference_world.gd` loads this GLB in the complete game's Zen skin only.
Its water strips and coral banks are omitted following user feedback. The
foreground is a continuous green clearing. There is no visible pedestal.
The original game still owns collisions, input, rewards and scene switching.

Run Blender with `--background --factory-startup --python-exit-code 1 --python
art_review/claude-reference/tools/build_reference.py` from the repository root.
It writes both the editable .blend and this runtime GLB. The web preview in
art_review is historical, not the Telegram build.
