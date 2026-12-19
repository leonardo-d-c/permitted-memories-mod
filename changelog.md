# Changelog

## Deck building and inventory
- Faster inventory filters and sorting, and a faster loading deck screen.
- Right-click any card to open a full-size card viewer (also in the Free Duel drop list).
- Bottom info bar: long card names scroll sideways right away when hovered.
- Bottom info bar: name, ATK/DEF, guardian stars, level, type and attribute no longer overlap.

## Guardian stars
- Monsters get two guardian stars and you choose one on summon (by name and icon).
- The star with the advantage gives +500 ATK/DEF for that battle only.
- Field cards show their star icon, tinted for advantage or disadvantage against the selected target.
- Star icons stay upright when a card is in defense mode.
- NPCs pick a star that beats your face-up monsters, and now count star advantage when deciding to attack or defend.

## Alternate (rainbow) cards
- Monsters with alternate art can drop as rainbow alternates (5% chance after a normal drop).
- Alternates have their own trunk count, with a maximum of 3 copies per deck across all versions.
- Alternates never pass their rainbow on to fusion results.

## Overframe cards and Mega Rare
- New overframe (full-art) card versions with a new Mega Rare (MR) rarity.
- Overframe design: full-card render over the normal frame, half see-through text boxes, golden name and a rainbow fractal foil.
- Optional per-NPC MR drop lists, plus MR picks in Draft Mode.
- NPCs never play MR cards even if they are in their drop list.
- Render placer tool for making overframe art.
- Overframe and alternate cards keep their look after failed fusions, being played on top of another card, equips, and being returned to the hand.
- A fusion made with an overframe comes out as an overframe if the result has overframe art.

## Card effects
- Monsters can have multiple effects. 
- Overframe cards can have exclusive effects, through `overframe_effect`.
- New keyword power-up effect: on summon, +ATK/DEF for each card with a chosen keyword in its name in your remaining deck and hand.
- New spell and trap card mechanics

## Draft Mode
- New Draft Mode tournament: draft a deck from picks and fight through a bracket.
- Speed forfeit option, silver-styled buttons, and the option to retire from a tournament.
