# Changelog

## NPC decks and drop lists without a new exe
- The game downloads the latest NPC decks and drop lists from GitHub when it opens. Offline, it uses the last ones it downloaded, or the ones inside the exe.
- The file is encrypted and signed: if a player edits it, the game ignores it.
- New tool, tools/deck_publisher.html: checks npc_decks.gd, shows what changed and makes the file to push.

## Fusion and card fixes
- Level Up! + Red-Eyes Black Dragon makes Red-Eyes Darkness Dragon again, instead of Armed Dragon LV7.
- Warrior + Warrior starts at Dark Flare Knight, then Buster Blader. Two weak Warriors no longer make Darklord Zerato.
- Wyrm + Wyrm ends with The Abyss Dragon Swordsoul and Mementoal Tecuhtlica, instead of two Darklords.
- Mokomoko is a Water monster (its attribute was set to a type).

## Game modifiers
- New Modifiers button in the main menu: Permadeath, win limit (10, 30 or 50), ATK clause (2500, 3500 or 4000), No fusion and Insanity. The menu warns that Permadeath and Insanity can't be turned off once they're on.
- Beat a challenge by getting an S rank against every duelist. Each modifier rewards cards of your choice from the whole game (they add up), and Insanity gives 3 copies of every card.
- Running out of wins against a duelist without an S rank fails the challenge: your S ranks and win counts restart. With Permadeath or Insanity, you lose everything.
- Free Duel shows the S ranks you still need and the battles left against each duelist.
- The Card Shop is closed while any modifier is on, and Draft Mode while Permadeath or Insanity is on.
- Every rule is explained in game-modifiers.md.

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

## Kite Tenjo and new cards in NPC decks
- Kite's deck now has his bosses (both Neo Galaxy-Eyes Photon Dragons), Galaxy-Eyes Photon Change Dragon, the two Starlieges, Numbers 10, 20 and 30, and seven traps.
- Every overframe now drops as an MR from at least one NPC, and every new card drops from at least one NPC.
- Abominable Unchained Soul (Jack) and Evigishki Soul Ogre (Mako) drop again. They had fallen out of every deck.
- Fixed a script error when a card's on summon effect brings out a monster that has no effect (Kaibaman, Proto-Cyber Dragon, Photon Howling).

## MR drop rates
**UR chance x MR chance (10%) = total chance per duel won.** An MR takes over the slot of a UR 10% of the time. Only the 3rd reward card can be a UR or an MR, and only on rank S or S+ (S+ is a Horakhty win).

- Rank S+: 100% UR chance x 10% = 10% for any MR, on every NPC below.
- Rank S: the UR chance depends on the NPC. It is 80% x the share of UR cards in that NPC's SR + UR list.
- Rank A or lower: 0%.
- Each MR: the total split equally between the NPC's MRs.
- Draft Mode: 0.5% per card offered, about 1.5% per round of 3 cards.

| NPC | MRs | UR chance, rank S | Any MR, rank S (UR chance x 10%) | Each MR, rank S | Each MR, rank S+ |
|---|---|---|---|---|---|
| Yugi | Magician of Black Chaos; Dragon Master Magia | 35.8% | 3.58% | 1.79% | 5.00% |
| Joey | Red-Eyes Black Dragon Exceed | 33.1% | 3.31% | 3.31% | 10.00% |
| Kaiba | Deep-Eyes White Dragon, the Blue Abyss; Obelisk the Tormentor; Dragon Master Magia; Blue-Eyes Chaos MAXIMUM Dragon | 36.4% | 3.64% | 0.91% | 2.50% |
| Nitemare | Magician of Black Chaos | 39.3% | 3.93% | 3.93% | 10.00% |
| Zane | Cyber End Dragon | 44.8% | 4.48% | 4.48% | 10.00% |
| Atticus | Red-Eyes Black Dragon Exceed | 34.8% | 3.48% | 3.48% | 10.00% |
| Nightshroud | Cyber End Dragon | 38.8% | 3.88% | 3.88% | 10.00% |
| Don Thousand | CXyz Hope Chaos Barian Dragon | 37.3% | 3.73% | 3.73% | 10.00% |
| Yuma | CXyz Hope Chaos Barian Dragon | 40.0% | 4.00% | 4.00% | 10.00% |
| Jack | Red Hypernova Dragon; Chaos Angel; Unchained Abomination | 46.7% | 4.67% | 1.56% | 3.33% |
| Proxy | Underworld Goddess of the Closed World; Kurikara Divincarnate; Jupiter the Power Patron of Destruction; Junora the Power Patron of Tuning; A Bao A Qu, the Lightless Shadow; Witchcrafter Vice-Madame; Dominusteer Rosepamela | 36.9% | 3.69% | 0.53% | 1.43% |
| Dexterities | Darklord Eveningstar; The Chaotic Phantasmal Sacred Beasts; Diabellze The Original Sinkeeper; Diabellstar, the Seeker of Sinful Spoils; Elzette of the White Forest; Astellar of the White Forest | 35.3% | 3.53% | 0.59% | 1.67% |
| Atem | The Winged Dragon of Ra; Slifer the Sky Dragon; Obelisk the Tormentor | 40.0% | 4.00% | 1.33% | 3.33% |
| Mizar | Jupiter the Power Patron of Destruction | 40.0% | 4.00% | 4.00% | 10.00% |
| Yami Marik | The Winged Dragon of Ra; Slifer the Sky Dragon | 46.3% | 4.63% | 2.32% | 5.00% |
| Astral | Jupiter the Power Patron of Destruction | 43.6% | 4.36% | 4.36% | 10.00% |
| Kite Tenjo | Number 62: Galaxy-Eyes Prime Photon Dragon; Neo Galaxy-Eyes Photon Dragon; Galaxy-Eyes Photon Change Dragon; Neo Galaxy-Eyes Photon Dragon - Photon Howling | 35.2% | 3.52% | 0.88% | 2.50% |

## Alternate card drop rates
12 cards have an alternate: Meteor Black Dragon, St. Joan, Blue-Eyes White Dragon, Blue-Eyes Ultimate Dragon, Arcana Knight Joker, Cyberdark End Dragon, Five-Headed Dragon, Gate Guardian, Dragon Master Knight, Jupiter the Power Patron of Destruction, Dragon Master Magia, Master of Oz.

Once one of these cards is picked as a reward, it has a 5% chance to be the alternate. The table is the total chance per duel won, all 3 reward cards together.

| Alternate | NPC | S+ | S | A | B | C and D |
|---|---|---|---|---|---|---|
| Meteor Black Dragon | Joey | 0.38% | 0.12% | - | - | - |
| Meteor Black Dragon | Nitemare | 0.06% | 0.17% | 0.14% | - | - |
| Meteor Black Dragon | Atticus | 0.45% | 0.16% | - | - | - |
| Meteor Black Dragon | Thief Bakura | 0.20% | 0.09% | - | - | - |
| Meteor Black Dragon | Yami Marik | 0.20% | 0.09% | - | - | - |
| St. Joan | Tea | 0.62% | 0.17% | - | - | - |
| St. Joan | Nitemare | 0.09% | 0.10% | 0.11% | 0.16% | 0.09% |
| St. Joan | Blair | 0.11% | 0.38% | 0.36% | - | - |
| St. Joan | Alexis | 0.11% | 0.35% | 0.31% | - | - |
| Blue-Eyes White Dragon | Grandpa | 0.62% | 0.21% | - | - | - |
| Blue-Eyes White Dragon | Kaiba | 0.06% | 0.16% | 0.13% | - | - |
| Blue-Eyes White Dragon | Nitemare | 0.09% | 0.10% | 0.11% | 0.16% | 0.09% |
| Blue-Eyes Ultimate Dragon | Kaiba | 0.18% | 0.07% | - | - | - |
| Blue-Eyes Ultimate Dragon | Nitemare | 0.17% | 0.07% | - | - | - |
| Blue-Eyes Ultimate Dragon | Proxy | 0.08% | 0.03% | - | - | - |
| Blue-Eyes Ultimate Dragon | Yami Marik | 0.20% | 0.09% | - | - | - |
| Arcana Knight Joker | Yugi | 0.26% | 0.09% | - | - | - |
| Arcana Knight Joker | Nitemare | 0.17% | 0.07% | - | - | - |
| Arcana Knight Joker | Atem | 0.20% | 0.08% | - | - | - |
| Arcana Knight Joker | Thief Bakura | 0.20% | 0.09% | - | - | - |
| Arcana Knight Joker | Yami Marik | 0.20% | 0.09% | - | - | - |
| Cyberdark End Dragon | Zane | 0.32% | 0.14% | - | - | - |
| Cyberdark End Dragon | Proxy | 0.08% | 0.03% | - | - | - |
| Cyberdark End Dragon | Dexterities | 0.10% | 0.04% | - | - | - |
| Five-Headed Dragon | Nitemare | 0.17% | 0.07% | - | - | - |
| Five-Headed Dragon | Nightshroud | 0.14% | 0.05% | - | - | - |
| Five-Headed Dragon | Proxy | 0.08% | 0.03% | - | - | - |
| Five-Headed Dragon | Dexterities | 0.10% | 0.04% | - | - | - |
| Five-Headed Dragon | Thief Bakura | 0.20% | 0.09% | - | - | - |
| Five-Headed Dragon | Yami Marik | 0.20% | 0.09% | - | - | - |
| Gate Guardian | Nitemare | 0.06% | 0.17% | 0.14% | - | - |
| Gate Guardian | Thief Bakura | 0.20% | 0.09% | - | - | - |
| Dragon Master Knight | Nitemare | 0.17% | 0.07% | - | - | - |
| Dragon Master Knight | Proxy | 0.08% | 0.03% | - | - | - |
| Dragon Master Knight | Dexterities | 0.10% | 0.04% | - | - | - |
| Dragon Master Knight | Atem | 0.20% | 0.08% | - | - | - |
| Jupiter the Power Patron of Destruction | Mizar | 0.25% | 0.10% | - | - | - |
| Jupiter the Power Patron of Destruction | Astral | 0.25% | 0.11% | - | - | - |
| Dragon Master Magia | Proxy | 0.08% | 0.03% | - | - | - |
| Master of Oz | Thief Bakura | 0.20% | 0.09% | - | - | - |

These tables come from the current NPC lists. Adding or removing cards in an NPC's lists changes them.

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
