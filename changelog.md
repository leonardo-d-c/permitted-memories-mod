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
- NPCs match the MRs in your deck: for each one (up to 5) they play one from their own MR list, or an extra UR if they have none left. Proxy and Dexterities always play all of theirs.
- MRs you own count towards the NPC difficulty.
- Draft Mode enemies play the MRs they draft as real MRs.
- MR odds: 1/10 of a UR 3rd reward, and 0.5% per card in Draft Mode.
- Render placer tool for making overframe art.
- Overframe and alternate cards keep their look after failed fusions, being played on top of another card, equips, and being returned to the hand.
- A fusion made with an overframe comes out as an overframe if the result has overframe art.

## Card effects
- Monsters can have multiple effects. 
- Overframe cards can have exclusive effects, through `overframe_effect`.
- New keyword power-up effect: on summon, +ATK/DEF for each card with a chosen keyword in its name in your remaining deck and hand.
- New spell and trap card mechanics

## New: halve_atk on summon and on attack
["on_summon", "halve_atk"]: cuts the ATK of a random face-up enemy monster in half.
["on_attack", "halve_atk"]: cuts the ATK of the attacked monster in half, before damage.

## New: on_death effects
They trigger only when the monster is destroyed in battle, never by card effects.

["on_death", "burn", 500]: the opponent loses X LP.
["on_death", "change_to_defense"]: the monster that destroyed it switches to defense.
["on_death", "set_atk_0"]: the monster that destroyed it drops to 0 ATK.
["on_death", "halve_atk"]: the monster that destroyed it loses half its ATK.
["on_death", "summon_friend", 00240]: summons the card with that ID.
["on_death", "destroy_card", "random_spelltrap"]: destroys one random enemy spell or trap.
["on_death", "destroy_card", "all_enemy_spelltraps"]: destroys all enemy spells and traps.

Options

Add "random" at the end of set_atk_0 or halve_atk to hit a random face-up enemy instead.
All of them also work inside overframe_effect lists.

Rules

Effects happen after battle damage, and not at all if that damage ended the duel.
If both monsters die, both effects trigger, the attacker's first. Effects that target the destroyer do nothing then.
Monsters with ignore_effects are immune to the defense, 0 ATK and half ATK effects.

AI

COM weighs the risk before attacking a face-up monster with one of these, and ignores it if the attack wins the duel.

## Draft Mode
- New Draft Mode tournament: draft a deck from picks and fight through a bracket.
- Speed forfeit option, silver-styled buttons, and the option to retire from a tournament.
