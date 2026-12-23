# Game modifiers

Optional rules that make the game harder. Open them with the **Modifiers** button in the main menu, after starting or loading a game.

## The modifiers

| Modifier | Options | What it does | Reward |
|---|---|---|---|
| **Permadeath** | on / off | Lose one duel and you lose everything: all of your records and your inventory. | 5 cards |
| **Limit duel wins** | 10, 30, 50 | You can only beat each duelist that many times. After that, their Duel button is greyed out. | 10: 3 cards<br>30: 2 cards<br>50: 1 card |
| **ATK clause** | 2500, 3500, 4000 | Monsters above that ATK can't be added to your deck. A monster with exactly that ATK is allowed. | 2500: 3 cards<br>3500: 2 cards<br>4000: 1 card |
| **No fusion** | on / off | All of your fusions fail. | 5 cards |
| **Insanity** | on / off | Absolute doom. You won't survive. | 3 copies of every card |

You can combine any of them, except Insanity, which only works alone.

### Permadeath
- Turning it on starts a new game: a new starter deck, no other cards and no Starchips. The game asks first.
- Forfeiting counts as a loss, and so does closing the game in the middle of a duel (a crash too).
- After a loss you see the death screen and go back to the main menu. The game doesn't need to be closed.
- It can't be turned off. Only a death resets it, or beating the challenge.
- The game saves by itself at the start and at the end of every duel.

### ATK clause
- Only the cards you put in your deck are limited. Fusions, equips and other boosts can go above the number.
- Only you are limited, NPCs keep their decks.
- If your deck already has monsters above the limit, they are shown in red and you can't duel until you remove them.

### No fusion
- Only your fusions are blocked, NPCs can still fuse.
- Equips and rituals still work. So do Metalmorph and Level Up!, which the game doesn't count as fusions.

### Insanity
- Every NPC plays at the highest difficulty (30 UR and 10 SR). The ones that are already above it, Proxy and Dexterities, keep their own decks (35 UR and 5 SR).
- You can only beat each duelist 20 times.
- It includes Permadeath, with all of its rules.

## Beating a challenge
- Get at least an **S rank against every duelist** in Free Duel, with the modifiers on. S+ counts too.
- S ranks and wins from before the modifiers were turned on don't count.
- Changing any modifier restarts your S ranks and win counts. The game asks first if you have any.
- When you get the last S rank, a screen tells you the challenge is done, and the modifiers turn off.

### Rewards
- After the victory screen, a menu shows every card in the game, alternates and overframes included, and you pick your reward from it. You can search, sort and filter the cards.
- With several modifiers on, their rewards add up. For example, No fusion with 10 wins gives 5 + 3 = 8 cards.
- You can pick the same card more than once, up to the usual 3 copies per version. The Token monsters can't be picked.
- If you close the game before picking, the menu opens again when you load your save.
- Insanity has no menu, because it gives 3 copies of every card, alternates and overframes included.

### Failing a challenge
- If you use all of your wins against a duelist without an S rank, the challenge fails. This counts for the win limit and for the 20 wins of Insanity.
- There is no reward. The modifiers stay on, and your S ranks and win counts restart from zero. You keep your cards.
- With Permadeath or Insanity on, failing is a death: you lose everything.
- The drop list of a duelist warns you when you are down to the last win.

## What changes in the other screens
- **Main menu:** tags in the top right corner show which modifiers are on (also in Free Duel and Deck Building).
- **Free Duel:** an S on the duelists you already beat with an S rank, how many battles are left against each one, and your total of S ranks.
- **Drop list of a duelist:** if their S rank is missing, how many battles are left, and a button that lists every duelist still missing an S rank.
- **Card Shop:** closed while any modifier is on.
- **Draft Mode:** ignores every modifier, and is closed while Permadeath or Insanity is on.

## Getting an old save back
Before Permadeath or Insanity wipes your game, the save is copied to the save folder (`%appdata%/Godot/app_userdata/Permitted Memories`):
- `savegame_backup_<date>_<time>.save` is your last save.
- `savegame_backup_<date>_<time>_unsaved.save` is only created if you had progress that wasn't saved yet.

To use one, close the game and rename it to `savegame.save`.

## For whoever edits the code
- `_scripts/modifiers.gd` (autoload `Modifiers`): all the rules and the progress. The options, the rewards and the Insanity numbers are the constants at the top.
- `_scripts/modifiers_menu.gd`, `permadeath_screen.gd`, `challenge_failed.gd`, `challenge_complete.gd`, `modifier_reward.gd`: the menu, the three end screens and the reward menu.
- The texts are in `modifiers` in `_scripts/game_language.gd` (English and Portuguese).
- A new NPC in `npc_decks.gd` is automatically one more S rank to get.
