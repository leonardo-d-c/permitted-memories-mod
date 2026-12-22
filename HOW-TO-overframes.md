# How to add an overframe card

1. Make a **render**: a TRANSPARENT PNG of the monster (no background). Open `tools/overframe_render_placer.html` in your browser, pick the card type and the card's normal art, then import your PNG. Drag it to move it, and drag a corner or edge to resize it. Hold **Shift** to keep its proportions. The mouse wheel and arrow keys also work. Let the monster spill out of the art window and over the borders where you want. Click "Save overframe PNG". It always saves a transparent 658×960 PNG named after the card ID, so your source image can be any size.
   The card is drawn in layers, from the bottom: the normal card (frame, borders, name bar, normal art dimmed in its window), your render, the text box and ATK/DEF box (half see-through), then the gold name, attribute, stars and ATK/DEF on top. The tool previews this.
2. Save it as `_resources/_card_artwork/overframe/<card id>.png`, for example `00240.png` for Blue-Eyes White Dragon. Only monsters can have overframes.
3. Open the project in Godot once so the image gets imported. Revert the `project.godot` input line if the editor rewrites it. Set the image's import to Lossy 0.9, the same as the other card art.

That's all. From then on, the card:
- can be a **Mega Rare (MR)** drop: add its ID to an NPC's `"MR"` list in `_scripts/npc_decks.gd`. It can only be the 3rd reward: when that reward lands on a UR, it has a 1/10 chance to be an MR instead (S+ = 90% UR / 10% MR).
- is played by the NPCs that have it in their `"MR"` list. They match the number of MRs in the player's deck, up to 5 (`add_mega_rares()` in `npc_decks.gd`).
- shows up in that NPC's Free Duel card list in an MR row.
- can be offered in Draft Mode as an MR pick (0.5% per card, next to UR's 3%, set in `draft_config.gd`), for the player and for the NPCs.
- is added 3 times by the debug "add all cards" button.
- gets the rainbow fractal foil automatically.

## Card frames
The 8 overlays (normal, effect, ritual, fusion, synchro, xyz, link, token) hold only the text box and the ATK/DEF box, half see-through. They are in `_resources/card_design/overframe/`. They are built from the normal frame and the type textures by `tools/make_overframe_frames.py`, which needs Pillow. Re-run it if you change a frame or texture. The golden name is a shader in `_scripts/overframes.gd` (`GOLD_SHADER_CODE`). It is used on every card type. `overframe_art_template.png` in `tools/` is a 658×960 guide to where the boxes sit.

## Settings (`_scripts/overframes.gd`)
- `MR_PER_UR`: chance of a UR 3rd reward becoming an MR (1/10).
- `TEST_DUELIST` / `TEST_CARD`: beating that duelist always gives that card's overframe as the 1st reward (off by default).
- `WINDOW_ART_TINT`: how much the normal art in the window is dimmed behind the render.
- Foil: `strength`, `period` and `sweep_time` at the top of the foil shader set how strong it is and how often it shines (every 4 s).