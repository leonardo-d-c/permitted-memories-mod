# Card list audit (Dec 19 2026)

Source: `_scripts/card_list.gd` (1,978 cards) and `_scripts/npc_decks.gd` (UR/SR/R/C lists of all 50 NPCs), commit 247c0c5. No code was changed.

## 1. Possible duplicates

No ID is defined twice. These are the entries that share a name or a passcode.

### Same name and same passcode (real duplicates)

| Name | IDs | Difference between them | In an NPC deck |
|---|---|---|---|
| Dark Flare Knight | 00433 / 01747 | 00433 counts as pyro and has on_defend no_damage; 01747 has no effect | 00433 only |
| Solar Flare Dragon | 01225 / 01464 | 01464 counts as dragon | both |
| Ultimate Great Insect | 01247 / 01620 | identical | 01247 only |
| Maiden of the Millennium Moon | 01634 / 01730 | level 4 vs level 0 | neither |
| Mementoal Tecuhtlica - Combined Creation | 01678 / 01806 | identical | 01678 only |

### Same name, different card (looks like a copy-paste mistake)

| IDs | What's wrong |
|---|---|
| 01891 / 01892 "Palladium Oracle Mahad" | 01892 has Poison Mummy's stats and passcode (dark zombie 1000/1600). It is probably a stray Poison Mummy copy; there is also 00617 and 01893 named Poison Mummy |
| 00617 / 01893 "Poison Mummy" | Two Poison Mummies; their passcodes differ (43716289 vs 03072077) |

### Different name, same passcode (one of each pair likely has a wrong passcode)

| Passcode | IDs |
|---|---|
| 95454996 | 01662 Maliss <Q> White Binder / 01663 Starving Venom Predapower Fusion Dragon |
| 15013468 | 01885 Andro Sphinx / 01886 Sphinx Teleia |
| 03072077 | 01892 "Palladium Oracle Mahad" / 01893 Poison Mummy |
| 27134689 | 01934 Master of Oz / 01935 Ultimate Obedient Fiend |

**Shop impact:** the card shop (`card_shop.gd`) looks a passcode up from ID 00000 upward and stops at the first match. So for every shared passcode above, only the lower ID can be bought, and the higher one (01747, 01464, 01620, 01730, 01806, 01733, 01805, 01960, 01961, 01924, 01976, 01663, 01886, 01893, 01935) can never come from the shop.

Also: the 12 entries named "Token" (01084 to 01104 even IDs, plus 01246) share a name on purpose.

Minor: Yugi's R list has 00457 and 00458 twice each, so they're picked twice as often.

## 2. Card IDs in no NPC deck list (362)

"Not in a deck list" means the ID is in none of the UR/SR/R/C lists. The last column says where else the ID shows up, so you can tell fusion results and pool cards apart from cards that are unreachable: "general pool" = `general_card_pool` (starter/shop/rewards), "fusion list" = appears in `fusions.gd`, "MR drop" = Mega Rare drop list only. 109 of them appear nowhere outside `card_list.gd` (98 if you leave out the Tokens). Every card can still be bought in the shop by entering its passcode, so for those cards the shop is the only way to get them.

| ID | Name | Type | Also referenced in |
|---|---|---|---|
| 00000 | Shiny Black "C" Squadder | insect | general pool, fusion list, in card_visual_only.gd,draft_ui.gd,enemy_logic.gd |
| 00002 | Dragoness the Wicked Knight | warrior | general pool, fusion list |
| 00003 | D. Human | warrior | general pool, fusion list |
| 00005 | Charubin the Fire Knight | pyro | general pool, fusion list |
| 00021 | Flame Ghost | zombie | general pool, fusion list |
| 00022 | Firegrass | plant | general pool |
| 00023 | Tatsunootoshigo | beast | general pool, fusion list |
| 00028 | Crimson Sunbird | winged beast | fusion list |
| 00036 | Ice Water | aqua | general pool, fusion list |
| 00040 | Metal Fish | machine | fusion list |
| 00042 | Minomushi Warrior | rock | general pool |
| 00044 | The Immortal of Thunder | thunder | general pool, fusion list |
| 00045 | Kaminari Attack | thunder | fusion list |
| 00046 | Tripwire Beast | thunder | general pool, fusion list |
| 00050 | Garvas | beast | fusion list |
| 00051 | Flower Wolf | beast | general pool, fusion list |
| 00054 | Flame Cerebrus | pyro | fusion list |
| 00056 | Corroding Shark | zombie | general pool, fusion list |
| 00057 | Wow Warrior | fish | general pool, fusion list |
| 00059 | B. Dragon Jungle King | dragon | fusion list |
| 00062 | Snakeyashi | plant | general pool |
| 00063 | Nekogal #2 | beast-warrior | fusion list |
| 00084 | Octoberser | aqua | general pool |
| 00085 | Turtle Tiger | aqua | general pool |
| 00092 | LaMoon | fairy | general pool |
| 00099 | The Stern Mystic | spellcaster | general pool |
| 00111 | Mystic Plasma Zone | field | general pool |
| 00112 | Gaia Power | field | general pool, in player_data.gd |
| 00113 | Molten Destruction | field | general pool, in player_data.gd |
| 00114 | Luminous Spark | field | general pool |
| 00115 | Umiiruka | field | general pool, in player_data.gd |
| 00116 | Rising Air Current | field | general pool, in player_data.gd |
| 00122 | One-Eyed Shield Dragon | dragon | general pool |
| 00127 | Rhaimundos of the Red Sword | warrior | general pool |
| 00128 | Fireyarou | pyro | general pool |
| 00135 | Mystical Sheep #2 | beast | general pool |
| 00136 | Mystical Sheep #1 | beast | general pool |
| 00137 | Water Magician | aqua | general pool |
| 00138 | Behegon | aqua | general pool |
| 00140 | Tyhone #2 | dragon | general pool, fusion list |
| 00141 | Wings of Wicked Flame | pyro | general pool |
| 00142 | Steel Ogre Grotto #1 | machine | general pool, fusion list |
| 00144 | Steel Ogre Grotto #2 | machine | fusion list |
| 00147 | Ocubeam | fairy | general pool |
| 00156 | Super Armored Robot Armed Black Iron "C" | insect | fusion list |
| 00172 | Dark Lucius LV4 | fiend | general pool, fusion list |
| 00173 | Dark Lucius LV6 | fiend | general pool, fusion list |
| 00174 | Dark Lucius LV8 | fiend | fusion list |
| 00200 | Follow Wind | equip | general pool, in player_data.gd |
| 00208 | Vile Germs | equip | general pool, in player_data.gd |
| 00217 | Magician's Rod | spellcaster | fusion list |
| 00218 | Magician's Robe | spellcaster | fusion list |
| 00221 | Warrior Elimination | spell | general pool, in player_data.gd |
| 00222 | Exile of the Wicked | spell | general pool, in player_data.gd |
| 00223 | Acid Rain | spell | general pool, in player_data.gd |
| 00225 | Eradicating Aerosol | spell | general pool, in player_data.gd |
| 00226 | Eternal Drought | spell | general pool, in player_data.gd |
| 00227 | Eternal Rest | spell | general pool, in player_data.gd |
| 00228 | Cold Wave | spell | general pool, in player_data.gd |
| 00229 | Dragon Capture Jar | spell | general pool, in player_data.gd |
| 00230 | Last Day of Witch | spell | general pool, in player_data.gd |
| 00246 | Silent Magician LV6 | spellcaster | fusion list |
| 00255 | Avalanching Aussa | spellcaster | general pool, fusion list, in player_data.gd |
| 00256 | Nefarious Archfiend Eater of Nefariousness | beast | fusion list, in player_data.gd |
| 00257 | Nefariouser Archfiend - Awakening | beast | fusion list |
| 00258 | Aussa - Familiar-Possessed | spellcaster | fusion list |
| 00259 | Cataclysmic Crusted Calcifida | fairy | fusion list |
| 00262 | Blazing Hiita | spellcaster | general pool, fusion list, in player_data.gd |
| 00264 | Greater Inari Fire - Awakening | pyro | fusion list |
| 00265 | Hiita - Familiar-Possessed | spellcaster | fusion list |
| 00266 | Cataclysmic Scorching Sunburner | fairy | fusion list |
| 00269 | Raging Eria | spellcaster | general pool, fusion list, in player_data.gd |
| 00270 | Jigabyte | reptile | fusion list, in player_data.gd |
| 00271 | Gagigobyte - Awakening | reptile | fusion list |
| 00272 | Eria - Familiar-Possessed | spellcaster | fusion list |
| 00273 | Cataclysmic Circumpolar Chilblainia | fairy | fusion list |
| 00276 | Storming Wynn | spellcaster | general pool, fusion list, in player_data.gd |
| 00277 | Ranryu | dragon | fusion list, in player_data.gd |
| 00278 | Rasenryu - Awakening | dragon | fusion list |
| 00279 | Wynn - Familiar-Possessed | spellcaster | fusion list |
| 00280 | Cataclysmic Cryonic Coldo | fairy | fusion list |
| 00284 | Little Chimera | beast | general pool, in player_data.gd |
| 00287 | Dawn Knight | warrior | general pool |
| 00289 | Dust Knight | warrior | general pool, in player_data.gd |
| 00290 | Brushfire Knight | warrior | general pool, in player_data.gd |
| 00291 | Shore Knight | warrior | general pool, in player_data.gd |
| 00292 | Altitude Knight | warrior | general pool, in player_data.gd |
| 00295 | Raging Earth | reptile | in player_data.gd |
| 00296 | Firestorm Prominence | reptile | in player_data.gd |
| 00297 | Silent Abyss | reptile | in player_data.gd |
| 00298 | Destruction Cyclone | reptile | in player_data.gd |
| 00299 | Mithra the Thunder Vassal | thunder | general pool, fusion list |
| 00301 | Zaborg the Mega Monarch | thunder | fusion list |
| 00302 | Lucius the Shadow Vassal | fiend | general pool, fusion list |
| 00304 | Caius the Mega Monarch | fiend | fusion list |
| 00305 | Landrobe the Rock Vassal | rock | general pool, fusion list, in player_data.gd |
| 00307 | Granmarg the Mega Monarch | rock | fusion list |
| 00308 | Berlineth the Firestorm Vassal | pyro | general pool, fusion list, in player_data.gd |
| 00310 | Thestalos the Mega Monarch | pyro | fusion list |
| 00311 | Escher the Frost Vassal | aqua | general pool, fusion list, in player_data.gd |
| 00313 | Mobius the Mega Monarch | aqua | fusion list |
| 00314 | Garum the Storm Vassal | winged beast | general pool, fusion list, in player_data.gd |
| 00316 | Raiza the Mega Monarch | winged beast | fusion list |
| 00342 | Spawn Alligator | reptile | fusion list |
| 00343 | Oshaleon | reptile | general pool, fusion list |
| 00344 | Majioshaleon | reptile | fusion list |
| 00346 | Lion Alligator | reptile | fusion list |
| 00351 | Frontier Wiseman | spellcaster | general pool |
| 00356 | Element Doom | fiend | general pool, fusion list |
| 00358 | Dragon Seeker | fiend |  |
| 00359 | Gil Garth | fiend | fusion list |
| 00362 | Aqua Dragon | sea serpent | fusion list |
| 00364 | The Dragon Dwelling in the Deep | sea serpent | general pool, fusion list |
| 00366 | Denko Sekka | thunder | general pool, fusion list |
| 00367 | Lightning Rod Lord | thunder | fusion list |
| 00368 | Thunder Sea Horse | thunder | fusion list |
| 00374 | Hunter of Black Feathers | beast-warrior | general pool, fusion list |
| 00375 | Manticore of Darkness | beast-warrior | fusion list |
| 00377 | Woodland Archer | beast-warrior | general pool, fusion list |
| 00378 | Cybernetic Cyclopean | beast-warrior | fusion list |
| 00389 | Spirit of the Fall Wind | fairy | fusion list |
| 00390 | Iris the Earth Mother | fairy | fusion list |
| 00394 | Deep Sweeper | fish | general pool, fusion list |
| 00404 | Cybernetic Magician | spellcaster | fusion list |
| 00406 | Garnecia Elefantis | beast-warrior | fusion list |
| 00407 | Takriminos | sea serpent | general pool, fusion list |
| 00410 | Jerry Beans Man | plant | general pool, fusion list |
| 00412 | Heavy Knight of the Flame | zombie | fusion list |
| 00416 | Skelesaurus | zombie | fusion list |
| 00422 | Blazewing Butterfly | insect | general pool, fusion list |
| 00512 | The Judgement Hand | warrior | general pool, fusion list |
| 00514 | Ryu-Kishin Powered | fiend | general pool, fusion list |
| 00518 | Lady of D. | spellcaster | general pool, fusion list |
| 00519 | King Dragun | dragon | fusion list |
| 00528 | Ritual Sealing | spell |  |
| 00575 | Cannon Soldier MK-2 | machine | fusion list |
| 00580 | Hungry Burger | warrior | ritual result |
| 00581 | Hamburger Recipe | ritual | in player_data.gd |
| 00644 | Time Wizard of Tomorrow | spellcaster | fusion list |
| 00680 | Easter Egg Controller | spell |  |
| 00752 | Card Blocker | warrior | general pool |
| 00753 | Spell Striker | warrior | general pool |
| 00754 | Card Trooper | machine | general pool |
| 00766 | Elemental HERO Great Tornado | warrior | fusion list |
| 00767 | Elemental HERO Nova Master | warrior | fusion list |
| 00768 | Elemental HERO Gaia | warrior | fusion list |
| 00769 | Elemental HERO The Shining | warrior | fusion list |
| 00770 | Elemental HERO Absolute Zero | warrior | fusion list |
| 00771 | Elemental HERO Escuridao | warrior | fusion list |
| 00772 | Elemental HERO Storm Neos | warrior | fusion list |
| 00773 | Divine Neos Ritual | ritual |  |
| 00826 | Power Bond | spell |  |
| 00986 | Inferno Hammer | fiend |  |
| 01033 | Jumbo Drill | machine |  |
| 01036 | Geargiauger | machine | general pool |
| 01052 | Gren Maju Da Eiza | fiend |  |
| 01054 | Elemental HERO Shining Neos Wingman | warrior | fusion list |
| 01059 | Vampire Genesis | zombie | fusion list |
| 01060 | Vampire Sorcerer | zombie | fusion list |
| 01061 | Vampire Vamp | zombie | fusion list |
| 01063 | Masked Ninja Ebisu | warrior | general pool |
| 01064 | Kunoichi | warrior | fusion list |
| 01065 | Nin-Ken Dog | beast-warrior | general pool, fusion list |
| 01067 | Red Dragon Ninja | winged beast | fusion list |
| 01068 | White Ninja | warrior | fusion list |
| 01070 | Yellow Ninja | warrior | fusion list |
| 01072 | Senior Silver Ninja | warrior | fusion list |
| 01075 | Athena | fairy |  |
| 01080 | Harpie's Pet Baby Dragon | dragon | fusion list |
| 01084 | Token | beast |  |
| 01086 | Token | fiend |  |
| 01087 | Haunted Zombies | spell | in player_data.gd |
| 01088 | Token | zombie |  |
| 01089 | Jam Breeding Machine | spell | in player_data.gd |
| 01090 | Token | aqua |  |
| 01092 | Token | insect |  |
| 01094 | Token | pyro |  |
| 01095 | Gadget Box | spell |  |
| 01096 | Token | machine |  |
| 01098 | Token | insect |  |
| 01100 | Token | beast |  |
| 01101 | Shield Wall | spell |  |
| 01102 | Token | rock |  |
| 01104 | Token | fiend |  |
| 01106 | Sealing Ceremony of Mokuton | trap |  |
| 01107 | Token Stampede | trap |  |
| 01109 | Token Feastevil | spell |  |
| 01110 | Royal Straight Slasher | warrior | in effects.gd |
| 01111 | Potato & Chips | plant | in effects.gd |
| 01116 | Alghoul Mazera | zombie | fusion list |
| 01119 | Dragon Revival Ritual | ritual |  |
| 01136 | Maiden of the Moonlight | spellcaster |  |
| 01235 | Skull Guardian | warrior | ritual result |
| 01236 | Novox's Prayer | ritual | in player_data.gd |
| 01237 | Chakra | fiend | ritual result, in effects.gd |
| 01238 | Resurrection of Chakra | ritual |  |
| 01244 | Curse of the Masked Beast | ritual |  |
| 01245 | Battleguard King | warrior | fusion list |
| 01246 | Token | fiend | in effects.gd |
| 01380 | Wightbaking | zombie | fusion list |
| 01381 | Wightprincess | zombie | fusion list |
| 01382 | Psi-Beast | psychic | general pool, fusion list |
| 01383 | Pandaborg | psychic | fusion list |
| 01384 | Grapple Blocker | psychic | general pool, fusion list |
| 01385 | Space-Time Police | psychic | fusion list |
| 01386 | Risebell the Star Adjuster | psychic | general pool, fusion list |
| 01387 | Psychic Ace | psychic | fusion list |
| 01388 | Wattsychic Fighter | psychic | general pool, fusion list |
| 01389 | Telekinetic Shocker | psychic | fusion list |
| 01391 | Hypnosister | psychic | general pool, fusion list |
| 01392 | Power Injector | psychic |  |
| 01393 | Overdrive Teleporter | psychic |  |
| 01394 | Psychic Emperor | psychic |  |
| 01418 | Gate Guardian of Thunder and Wind | thunder | fusion list |
| 01419 | Gate Guardian of Water and Thunder | aqua | fusion list |
| 01420 | Gate Guardian of Wind and Water | spellcaster | fusion list |
| 01487 | Counter Gem | trap |  |
| 01557 | Genro Ryu-Ge Hakva | wyrm |  |
| 01561 | Horus the Black Flame Deity | dragon | fusion list |
| 01562 | Vanquish Soul Caesar Valius | dragon | fusion list |
| 01563 | Guardian Chimera | beast |  |
| 01568 | Mementotlan-Horned Dragon | dragon |  |
| 01569 | Mementotlan Angwitch | spellcaster |  |
| 01570 | Saint Azamina | illusion |  |
| 01573 | Galaxy-Eyes Afterglow Dragon | dragon |  |
| 01575 | Tri-Brigade Arms Bucephalus II | winged beast |  |
| 01578 | GranSolfachord Coolia | fairy |  |
| 01583 | Rciela, Sinister Soul of the White Forest | spellcaster |  |
| 01589 | Kairo Ryu-Ge Emva | sea serpent |  |
| 01591 | Mannadium Trisukta | fairy |  |
| 01592 | Guiding Quem, the Virtuous | spellcaster |  |
| 01594 | Ame no Murakumo no Mitsurugi | reptile | fusion list |
| 01595 | Mementomictlan Tecuhtlica - Creation King | illusion |  |
| 01596 | Wandering Titan of Tartarus | zombie |  |
| 01598 | Mighty Dino King Rex | dinosaur |  |
| 01602 | Veidos the Eruption Dragon of Extinction | pyro |  |
| 01608 | Protecting Spirit Loagaeth | fairy |  |
| 01612 | Ragnaraika Chain Coils | reptile |  |
| 01613 | Gandora-G the Dragon of Destruction | dragon |  |
| 01616 | Azamina Mu Rcielago | illusion | fusion list |
| 01617 | Azamina Moa Regina | illusion | fusion list |
| 01618 | Chimera the Illusion Beast | illusion | fusion list |
| 01619 | Mannadium Prime-Heart | fairy |  |
| 01620 | Ultimate Great Insect | insect |  |
| 01622 | Transcendosaurus Exaraptor | dinosaur |  |
| 01623 | Beargram, Shelled Emperor of the Forest Crown | insect |  |
| 01626 | Gizmek Orochi, the Serpentron Sky Slasher | machine |  |
| 01627 | Krishnerd Witch | spellcaster |  |
| 01628 | Unchained Soul of Sharvara | fiend |  |
| 01629 | Vicious Astraloud | fairy | fusion list |
| 01633 | Aiza the Dragoness of Deranged Devotion | dragon |  |
| 01634 | Maiden of the Millennium Moon | illusion |  |
| 01635 | Duamutef, Blessing of Horus | beast |  |
| 01636 | Divine Dragon Titanomakhia | dragon |  |
| 01638 | Embers of the Ashened | pyro |  |
| 01645 | Kyoro Ryu-Ge Kaiva | dinosaur |  |
| 01649 | Ohime the Manifested Mikanko | fairy |  |
| 01650 | Khaos Starsource Dragon | dragon |  |
| 01656 | Carnot the Eternal Machine | machine |  |
| 01657 | Primite Imperial Dragon | dragon |  |
| 01664 | Veidos the Dragon of Endless Darkness | pyro |  |
| 01665 | Unchained Soul Lord of Yama | fiend |  |
| 01676 | Queen Azamina | illusion |  |
| 01677 | Abyss Dweller | sea serpent |  |
| 01680 | Diabell, Queen of the White Forest | illusion |  |
| 01681 | The Abyss Dragon Swordsoul | wyrm |  |
| 01684 | Psychic End Punisher | psychic |  |
| 01686 | Mementotlan Dark Blade | warrior |  |
| 01688 | Diabolantis the Menacing Mantis | insect |  |
| 01689 | Silvera, Wolf Tamer of the White Forest | spellcaster |  |
| 01692 | The Bystial Alba Los | dragon |  |
| 01693 | The Bystial Lubellion | dragon |  |
| 01695 | Minerva, the Athenian Lightsworn | fairy |  |
| 01701 | Ragnaraika Stag Sovereign | insect |  |
| 01705 | Vanquish Soul Jiaolong | wyrm |  |
| 01706 | Vanquish Soul Heavy Borger | machine |  |
| 01713 | Drytron Meteonis Draconids | machine | fusion list |
| 01714 | Dinomorphia Diplos | dinosaur |  |
| 01715 | Dinomorphia Therizia | dinosaur |  |
| 01716 | Dinomorphia Rexterm | dinosaur | fusion list |
| 01717 | Oneiros, the Dream Mirror Erlking | fairy | fusion list |
| 01719 | Neiroy, the Dream Mirror Disciple | fairy |  |
| 01720 | Phantasos, the Dream Mirror Foe | fairy |  |
| 01721 | Neiroy, the Dream Mirror Traitor | fiend |  |
| 01722 | Visas Starfrost | warrior | fusion list |
| 01723 | Azamina | illusion | fusion list |
| 01724 | Azamina Sol Erysichthon | illusion | fusion list |
| 01725 | Mokomoko | illusion |  |
| 01726 | Artmage Power Patron | illusion |  |
| 01727 | Emissary from the House of Wax | illusion |  |
| 01728 | Fiend Reflection of the Millennium | illusion |  |
| 01729 | Silhouhatte Rabbit | illusion |  |
| 01730 | Maiden of the Millennium Moon | illusion |  |
| 01731 | Nightmare Apprentice | illusion |  |
| 01732 | Heretical Phobos Covos | illusion |  |
| 01733 | Diabell, Queen of the White Forest | illusion |  |
| 01740 | Chaos Sorcerer | spellcaster | fusion list |
| 01745 | Odd-Eyes Saber Dragon | dragon | fusion list |
| 01747 | Dark Flare Knight | warrior | fusion list |
| 01748 | Colossal Fighter/Assault Mode | warrior | fusion list |
| 01750 | Infinitrack Tunneller | machine | fusion list |
| 01751 | Heavy Freight Train Derricrane | machine | fusion list |
| 01752 | Myutant Arsenal | machine | fusion list |
| 01753 | Machina Force | machine |  |
| 01754 | Vampire Scarlet Scourge | zombie | fusion list |
| 01755 | Vampire Red Baron | zombie | fusion list |
| 01756 | Eldlich the Mad Golden Lord | zombie | fusion list |
| 01757 | Lunalight Crimson Fox | beast-warrior | fusion list |
| 01758 | Lunalight Cat Dancer | beast-warrior | fusion list |
| 01759 | Lunalight Sabre Dancer | beast-warrior | fusion list |
| 01760 | Lunalight Leo Dancer | beast-warrior | fusion list |
| 01761 | Gladiator Beast Andal | beast | fusion list |
| 01762 | Gladiator Beast Alexander | beast | fusion list |
| 01763 | Alpha, the Master of Beasts | beast | fusion list |
| 01764 | Fenrir the Nordic Wolf | beast | fusion list |
| 01765 | Raidraptor - Revolution Falcon | winged beast | fusion list |
| 01773 | Darklord Amdusc | fairy | fusion list |
| 01774 | Darklord Ixchel | fairy | fusion list |
| 01775 | Darklord Morningstar | fairy | fusion list |
| 01776 | The First Darklord | fairy | fusion list |
| 01777 | Koaki Meiru Beetle | insect | fusion list |
| 01778 | Heavy Cavalry of the Indestructible Insects | insect | fusion list |
| 01780 | Bayerock Dragon | dinosaur | fusion list |
| 01781 | Dinowrestler Giga Spinosavate | dinosaur | fusion list |
| 01782 | Transcendosaurus Gigantozowler | dinosaur | fusion list |
| 01783 | Flogos, the Ogdoadic Boundless | reptile | fusion list |
| 01784 | King of the Feral Imps | reptile | fusion list |
| 01785 | Divine Serpent Apophis | reptile | fusion list |
| 01786 | Liberator Eto | reptile |  |
| 01787 | Volcanic Emperor | pyro | fusion list |
| 01788 | Thunder King Rai-Oh | thunder | fusion list |
| 01789 | Thunder Dragonduo | thunder | fusion list |
| 01790 | Thunder Dragonlord | thunder | fusion list |
| 01792 | Megalith Phuloch | rock | fusion list |
| 01793 | Megalith Phaleg | rock | fusion list |
| 01795 | Megalith Nortra Phulra | rock | fusion list |
| 01796 | World Carrotweight Champion | plant | fusion list |
| 01797 | Aromage Bergamot | plant | fusion list |
| 01798 | Sylvan Hermitree | plant | fusion list |
| 01799 | Predaplant Triphyoverutum | plant | fusion list |
| 01800 | Kozmoll Dark Lady | psychic | fusion list |
| 01801 | Myutant Synthesis | psychic | fusion list |
| 01802 | Myutant Ultimus | psychic | fusion list |
| 01804 | Mudragon of the Swamp | wyrm | fusion list |
| 01805 | The Abyss Dragon Swordsoul | wyrm | fusion list |
| 01806 | Mementoal Tecuhtlica - Combined Creation | wyrm | fusion list |
| 01809 | Dragon Master Magia | dragon | fusion list |
| 01817 | Horakhty, the Creator of Light | divine-beast | fusion list, in debug_menu.gd |
| 01818 | Egyptian God Slime | divine-beast | fusion list |
| 01876 | Avida, Rebuilder of Worlds | cyberse |  |
| 01877 | Dual Assembwurm | cyberse | fusion list |
| 01878 | The Arrival Cyberse @Ignister | cyberse |  |
| 01880 | Nekroz of Sophia | spellcaster | fusion list |
| 01969 | Sword of Revealing Light | spell | in debug_menu.gd |
| 01970 | Pyramid of Light | trap |  |
| 01971 | Soul Drain | trap |  |
| 01972 | Soul Absorption | trap |  |
| 01973 | Nutrient Z | trap |  |
| 01974 | Chthonian Blast | trap |  |
| 01975 | Des Counterblow | trap |  |
| 01976 | Underworld Goddess of the Closed World | spellcaster | MR drop |
| 01977 | Kurikara Divincarnate | fairy | MR drop |
