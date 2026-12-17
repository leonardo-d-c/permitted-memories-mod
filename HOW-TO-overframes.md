# How to add an overframe card

1. Make a **render**: a TRANSPARENT PNG of the monster (no background), on a canvas the size of the whole card, 329:480 ratio, ideally 658×960. Place the monster where it should be on the card. The card is drawn in layers, from the bottom: the normal card (frame, borders, name bar, normal art dimmed in its window), your render (so it spills out of the window and over the borders), the text box and ATK/DEF box (half see-through), then the gold name, attribute, stars and ATK/DEF on top. `overframe_art_template.png` (also in `tools/`) marks where those go.
2. Save it as `_resources/_card_artwork/overframe/<card id>.png`, for example `00240.png` for Blue-Eyes White Dragon. Only monsters can have overframes.
3. Open the project in Godot once so the image gets imported. Revert the `project.godot` input line if the editor rewrites it. Set the image's import to Lossy 0.9, the same as the other card art.

That's all. From then on, the card:
- is a **Mega Rare (MR)** drop from every NPC that lists it, at any rarity. It can only be the 3rd reward, with 1/3 of that reward's UR chance (S+ = 75% UR / 25% MR).
- shows up in that NPC's Free Duel card list in an MR row.
- can be offered in Draft Mode as an MR pick (weight 1, next to UR's 3, set in `draft_config.gd`).
- is added 3 times by the debug "add all cards" button.

## Card frames
The 8 overlays (normal, effect, ritual, fusion, synchro, xyz, link, token) hold only the text box and the ATK/DEF box, half see-through. They are in `_resources/card_design/overframe/`. They are built from the normal frame and the type textures by `tools/make_overframe_frames.py`, which needs Pillow. Re-run it if you change a frame or texture. The golden name is a shader in `_scripts/overframes.gd` (`GOLD_SHADER_CODE`). It is used on every card type.

## Settings (`_scripts/overframes.gd`)
- `MR_PER_UR`: MR chance as a fraction of the UR chance (1/3).
- `TEST_DUELIST` / `TEST_CARD`: beating that duelist always gives that card's overframe as the 1st reward (off by default).
- `WINDOW_ART_TINT`: how much the normal art in the window is dimmed behind the render.
