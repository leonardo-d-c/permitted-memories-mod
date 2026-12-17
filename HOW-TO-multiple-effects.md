# Giving a monster more than one effect

## Applying the patch

Apply it after the Draft Mode patches (draft-mode.patch, then -2 and -3), from the repo folder:

```
git am multi-effects.patch
```

No card data is changed. Every card that exists today still has one effect and still runs the same code it ran before.

## How to declare it

Single effect (unchanged, keep writing these the way you always have):

```
"effect": [
  "on_summon",
  "friends_power_up",
  300
],
```

Multiple effects: put each effect, written exactly like a single effect, inside one outer list:

```
"effect": [
  ["on_summon", "friends_power_up", 300],
  ["on_attack", "piercing"],
  ["on_defend", "cant_die", "light"]
],
```

Any effect that works on its own works as one entry of the list, with the same values in the same order. The game spots the outer list by itself. You don't need a flag or a different key.

## How they behave

- **Monsters only.** Spells and traps keep one effect each.
- **Same trigger, listed order.** When an activation happens (summon, flip, attack, defend), every entry with that trigger resolves one after another, in the order you listed them. The card's activation animation plays once.
- **Once-only triggers.** on_summon and on_flip fire once, like today. If a card has two on_summon entries, both resolve on that one summon. on_attack and on_defend entries work every battle, like today.
- **Flipped by an attack.** A face-down monster with both on_flip and on_summon entries resolves both, in listed order. If the attacker has anti_flip, neither resolves, as today.
- **Passive abilities.** piercing, can_direct, toon, cant_die, no_damage, return_damage, multiple_attacker, ignore_spelltrap, anti_flip and the rest apply if any entry has them.
- **Battle timing stays the same.** For example, the pre-battle on_attack step skips piercing, toon and change_position, and change_position still resolves after the battle.
- **Card leaves the field.** If an entry takes the card off the field or turns it into another card, the entries after it don't resolve.
- **Fusion results.** A monster summoned face up with an on_flip entry has its flip spent (as today), unless it also has an on_summon entry. Then the on_summon entry resolves normally.
- **AI.** The computer opponent sees all the entries. For example, it knows a card can attack directly even if can_direct is the second entry.

## Card text

Each entry gets its own line, in listed order, with the same wording a single effect gets. The "counts as" line stays last. For example:

```
When this Monster is Summoned: It increases other Zombie-type Monsters ATK and DEF on your side of the Field by 300 points.
When this Monster attacks: It inflicts Piercing Damage on Defense Position Monsters.
This card can count as Plant for some Fusions.
```

Three or more entries can make the description long, so check that it fits the info box.

## What's checked

- The text of all 1969 cards came out character-for-character the same before and after the change.
- In a headless duel with a temporary in-memory edit (nothing saved to the repo), Pumpking with two on_summon entries (+300 and +200) gave its zombie ally +500, and summoning it again added nothing. With an on_summon entry plus an on_attack piercing entry, it did piercing damage. The unmodified card did not.
