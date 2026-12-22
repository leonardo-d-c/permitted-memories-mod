# Giving an overframe card more than one effect

## Applying the patch

Apply `multi-effects-2-overframe-only.patch` on top of `bottom-bar-all.patch`. The first multi-effects patch is already on main.

```
git am multi-effects-2-overframe-only.patch
```

No card data is changed.

## How to declare it

Every card keeps its normal `"effect"`, written exactly as today. Add `"overframe_effect"` to the card's entry. Only the overframe version of the card uses it:

```
"effect": [
  "on_summon",
  "friends_power_up",
  300
],
"overframe_effect": [
  ["on_summon", "friends_power_up", 300],
  ["on_attack", "piercing"]
],
```

- **`"overframe_effect"` can hold one effect** (like `["on_attack", "piercing"]`) **or a list of effects.** Each entry is written exactly like a normal single effect.
- **`"overframe_effect": []`** gives the overframe no effect at all.
- **No `"overframe_effect"`:** the overframe uses `"effect"`, like the normal and alternate versions (that's how every card works today).
- **Normal and alternate versions always use `"effect"`.** If you put a list of effects in `"effect"` by mistake, the game ignores that card's effect and prints a warning in the Godot output when it starts.

## How the effects behave

- **Monsters only.** Spells and traps keep one effect each.
- **Same trigger, listed order.** When an activation happens (summon, flip, attack, defend), every entry with that trigger resolves one after another, in the order you listed them. The card's activation animation plays once.
- **Once-only triggers.** on_summon and on_flip fire once, like today. If a card has two on_summon entries, both resolve on that one summon. on_attack and on_defend entries work every battle, like today.
- **Flipped by an attack.** A face-down overframe with both on_flip and on_summon entries resolves both, in listed order. If the attacker has anti_flip, neither resolves, as today.
- **Passive abilities.** piercing, can_direct, toon, cant_die, no_damage, return_damage, multiple_attacker, ignore_spelltrap, anti_flip and the rest apply if any entry has them.
- **Battle timing stays the same.** For example, the pre-battle on_attack step skips piercing, toon and change_position, and change_position still resolves after the battle.
- **Card leaves the field.** If an entry takes the card off the field or turns it into another card, the entries after it don't resolve.
- **AI.** NPCs play the overframes in their `"MR"` list, with every effect of the overframe. They also see all of an overframe's effects when attacking or defending against one.

## Text and look

- **Card text follows the version shown** (duel info bar, deck builder, card viewer, rewards). Each entry gets its own line, in order, and the "counts as" line stays last.
- **Frame colour:** if the normal card has no effect but its overframe does, the overframe uses the orange effect frame and info bar colour.
- **Long descriptions:** three or more entries can make the description long, so check that it fits.

## What's checked

- The text of all 1978 cards came out character-for-character the same before and after the change, for both the normal and the overframe versions.
- In a headless duel, I gave Pumpking a temporary in-memory `"overframe_effect"` (nothing saved to the repo) with +300 and +200 summon effects plus piercing:
  - The normal Pumpking gave +300 and did no piercing damage, same as today.
  - The overframe Pumpking gave +500 and did piercing damage.
