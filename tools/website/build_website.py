#!/usr/bin/env python3
"""Builds the mod's website: one index.html with the card list and the fusion list.

    python tools/website/build_website.py            -> tools/website/site/index.html
    python tools/website/build_website.py some/dir   -> some/dir/index.html

Everything is read from the game's own scripts, so there is no second list to keep up to date.
The page itself (layout, texts, colours) is template.html, next to this file.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
SCRIPTS = HERE.parent.parent / "_scripts"

STRING = r'("(?:[^"\\\n]|\\.)*")'


def read_dictionary(file_name, declaration):
    """Reads one GDScript dictionary written with plain values, such as 'const card_list = {...}'."""
    text = (SCRIPTS / file_name).read_text(encoding="utf-8")
    found = re.search(r"^" + re.escape(declaration) + r"\s*=\s*(?=\{)", text, re.M)
    if not found:
        sys.exit(f"{file_name}: could not find '{declaration} = {{'")
    text = text[found.end():]
    text = re.sub(STRING + r"|#[^\n]*", lambda m: m[1] or "", text)  # comments
    text = re.sub(STRING + r"|\b0+(?=\d)", lambda m: m[1] or "", text)  # numbers written as 00240
    text = re.sub(STRING + r"|,(?=\s*[}\]])", lambda m: m[1] or "", text)  # commas after the last item
    try:
        return json.JSONDecoder().raw_decode(text)[0]
    except json.JSONDecodeError as error:
        sys.exit(f"{file_name}: could not read '{declaration}': {error}")


def reachable(results, cards):
    """The game gives the first result with more ATK than both materials, so a result
    listed after a stronger (or equal) one can never come out."""
    kept, highest = [], -1
    for card_id in results:
        if cards[card_id]["atk"] > highest:
            highest = cards[card_id]["atk"]
            kept.append(card_id)
        else:
            print(f"  never comes out, left off the site: {card_id} {cards[card_id]['card_name']} "
                  f"(listed after a result with {highest} ATK)")
    return kept


def main():
    out_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else HERE / "site"

    cards = read_dictionary("card_list.gd", "const card_list")
    type_names = read_dictionary("game_language.gd", "var types")
    specific = read_dictionary("fusions.gd", "var specific_fusion_list")
    attribute = read_dictionary("fusions.gd", "var attribute_fusion_list")
    special = read_dictionary("fusions.gd", "var special_fusion_list")
    generic = read_dictionary("fusions.gd", "var generic_fusion_list")
    version = re.search(r'GAME_VERSION_TEXT\s*=\s*"([^"]*)"',
                        (SCRIPTS / "main_menu.gd").read_text(encoding="utf-8"))

    # Fusions, in the order the game checks them: [kind, material 1, material 2, results]
    # "exact" card + card, "ordered" the same but the order matters,
    # "keyword" name keyword + attribute, "card" card + type, "type" type + type
    fusions = []
    for pair, result in specific.items():
        first, second = pair.split("_")
        kind = "exact"
        if {first, second} == {"01148", "01149"}:  # the only pair fusions.gd doesn't sort
            kind = "ordered"
        elif first > second:
            print(f"  never matches, left off the site: \"{pair}\" (the smaller id has to come first)")
            continue
        fusions.append([kind, first, second, [result]])
    for keyword, by_attribute in attribute.items():
        for name, results in by_attribute.items():
            fusions.append(["keyword", keyword, name, reachable(results, cards)])
    for card_id, by_type in special.items():
        for name, results in by_type.items():
            fusions.append(["card", card_id, name, reachable(results, cards)])
    for pair, results in generic.items():
        first, second = pair.split("_")
        fusions.append(["type", first, second, reachable(results, cards)])

    data = {
        "version": version[1] if version else "",
        "types": {key: value["en"] for key, value in type_names.items()},
        # id, name, attribute, level, atk, def, type, counts as
        "cards": [[card_id, c["card_name"], c["attribute"], c["level"], c["atk"], c["def"], c["type"], c["count_as"]]
                  for card_id, c in cards.items() if c["card_name"] != "Token"],
        "fusions": fusions,
    }
    text = json.dumps(data, ensure_ascii=False, separators=(",", ":")).replace("<", "\\u003c")
    page = (HERE / "template.html").read_text(encoding="utf-8")
    if page.count("/*DATA*/null") != 1:
        sys.exit("template.html: the /*DATA*/null mark is missing")
    out_dir.mkdir(parents=True, exist_ok=True)
    (out_dir / "index.html").write_text(page.replace("/*DATA*/null", text), encoding="utf-8")
    print(f"{len(data['cards'])} cards, {len(fusions)} fusion recipes -> {out_dir / 'index.html'}")


if __name__ == "__main__":
    main()
