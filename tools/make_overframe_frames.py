#!/usr/bin/env python3
"""Builds the overframe frame overlays (one per monster card type) and the artist template.

Run from the project root:  python3 tools/make_overframe_frames.py
Needs Pillow (pip install pillow). Re-run it if frame_monster.png or a texture_*.png changes,
then open the project in Godot once so the new PNGs get imported.

An overframe card is drawn as: overframe artwork (fills the whole card) -> overlay -> name/stars/ATK.
The overlay keeps only the card's outer border and the name / text / ATK-DEF boxes of the normal
monster frame, with the type's colour texture behind those boxes, so the rest of the card is art.
"""
import os
from PIL import Image, ImageChops, ImageDraw, ImageFilter

DESIGN = "_resources/card_design/"
OUT = DESIGN + "overframe/"
W, H = 350, 500  # same size as frame_monster.png, so it can replace card_frame's texture as is

# card type -> (background texture, frame it is based on)
TYPES = {
    "normal":  ("texture_yellow.png", "frame_monster.png"),
    "effect":  ("texture_orange.png", "frame_monster.png"),
    "ritual":  ("texture_blue.png",   "frame_monster.png"),
    "fusion":  ("texture_purple.png", "frame_monster.png"),
    "synchro": ("texture_white.png",  "frame_monster.png"),
    "xyz":     ("texture_black.png",  "frame_monster_white.png"),
    "link":    ("texture_link.png",   "frame_monster_white.png"),
    "token":   ("texture_gray.png",   "frame_monster.png"),
}

# Boxes that stay on top of the art, in frame pixels (x0, y0, x1, y1), with how opaque the type colour is.
# The name bar is mostly see-through so it blends with the art (the gold name has its own outline).
BOXES = [
    ((32, 26, 318, 83), 0.40),    # card name
    ((31, 397, 200, 469), 0.90),  # text box
    ((203, 397, 319, 469), 0.90), # ATK / DEF
]
NAME_BAR_BEVEL_OPACITY = 0.55  # the name bar's light bevel, toned down for the same reason
# Inside this rect the frame is dropped (outside it is the card's outer border)
INNER = (22, 24, 328, 480)
# Where the 329x480 background texture lands on the frame (card_design: frame is scaled 1.01)
TEX_POS, TEX_SIZE = (11, 12), (326, 476)


def box_mask(grow=0, radius=6, use_opacity=False, only=None):
    m = Image.new("L", (W, H), 0)
    d = ImageDraw.Draw(m)
    for i, ((x0, y0, x1, y1), opacity) in enumerate(BOXES):
        if only is not None and i not in only:
            continue
        value = int(255 * opacity) if use_opacity else 255
        d.rounded_rectangle((x0 - grow, y0 - grow, x1 + grow, y1 + grow), radius + grow, fill=value)
    return m


def ring_mask():
    m = Image.new("L", (W, H), 255)
    ImageDraw.Draw(m).rectangle((INNER[0], INNER[1], INNER[2] - 1, INNER[3] - 1), fill=0)
    return m


def build(texture, frame_file):
    frame = Image.open(DESIGN + frame_file).convert("RGBA")
    tex = Image.open(DESIGN + texture).convert("RGBA").resize(TEX_SIZE, Image.LANCZOS)
    boxes = box_mask().filter(ImageFilter.GaussianBlur(0.8))  # where the frame is kept
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))

    # soft shadow so the boxes read well on top of any art (lighter one for the name bar)
    shadow = box_mask(grow=3, only=[1, 2]).filter(ImageFilter.GaussianBlur(4)).point(lambda v: int(v * 0.55))
    name_shadow = box_mask(grow=1, only=[0]).filter(ImageFilter.GaussianBlur(6)).point(lambda v: int(v * 0.30))
    shadow = ImageChops.lighter(shadow, name_shadow)
    out.alpha_composite(Image.merge("RGBA", (*[Image.new("L", (W, H), 0)] * 3, shadow)))

    # type colour behind the boxes
    fill = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    fill.paste(tex, TEX_POS)
    fill.putalpha(box_mask(use_opacity=True).filter(ImageFilter.GaussianBlur(0.8)))
    out.alpha_composite(fill)

    # the frame's own bevels / text box art, only inside the boxes, plus the outer border
    keep = Image.composite(Image.new("L", (W, H), 255), boxes, ring_mask())
    fr = frame.copy()
    fr.putalpha(Image.composite(frame.getchannel("A"), Image.new("L", (W, H), 0), keep))
    name_area = box_mask(only=[0])
    fr.putalpha(Image.composite(fr.getchannel("A").point(lambda v: int(v * NAME_BAR_BEVEL_OPACITY)), fr.getchannel("A"), name_area))
    out.alpha_composite(fr)
    return out


def build_template(overlay):
    """658x960 guide for artists: the art PNG covers the whole card; the tinted areas get covered."""
    scale = 2
    cw, ch = 329 * scale, 480 * scale
    t = Image.new("RGBA", (cw, ch), (235, 235, 235, 255))
    d = ImageDraw.Draw(t)
    for y in range(0, ch, 40):
        for x in range(0, cw, 40):
            if (x // 40 + y // 40) % 2:
                d.rectangle((x, y, x + 39, y + 39), fill=(215, 215, 215, 255))
    # overlay in card coordinates: frame px -> card px is (p - 175) * 1.01 + 165 (x) / + 240 (y)
    fw, fh = int(W * 1.01 * scale), int(H * 1.01 * scale)
    ov = overlay.resize((fw, fh), Image.LANCZOS)
    ov.putalpha(ov.getchannel("A").point(lambda v: int(v * 0.85)))
    t.alpha_composite(ov, (int((165 - 175 * 1.01) * scale), int((240 - 250 * 1.01) * scale)))
    # level stars row and attribute (drawn on top of the art)
    zone = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
    zd = ImageDraw.Draw(zone)
    zd.rectangle((25 * scale, 72 * scale, 304 * scale, 96 * scale), fill=(230, 40, 40, 90), outline=(200, 0, 0, 255))
    t.alpha_composite(zone)
    d = ImageDraw.Draw(t)
    d.text((30 * scale, 100 * scale), "level stars (drawn over the art)", fill=(160, 0, 0, 255))
    d.text((60 * scale, 240 * scale), "ARTWORK: fills the whole card, 658x960 PNG (or any 329:480 size)", fill=(30, 30, 30, 255))
    d.text((60 * scale, 250 * scale), "keep faces / key details away from the boxes", fill=(30, 30, 30, 255))
    return t


def main():
    os.makedirs(OUT, exist_ok=True)
    built = {}
    for name, (texture, frame_file) in TYPES.items():
        built[name] = build(texture, frame_file)
        built[name].save(OUT + "overframe_" + name + ".png")
        print("wrote", OUT + "overframe_" + name + ".png")
    build_template(built["effect"]).save("tools/overframe_art_template.png")
    print("wrote tools/overframe_art_template.png")


if __name__ == "__main__":
    main()
