# Battle Sense – see what is really happening in a fight (EEex, looking for beta testers)

Baldur's Gate hides most of what decides a fight. You see a swing and a number in the log. You don't see the roll your fighter needed, how close the enemy mage is to finishing a spell, or why your Sleep did nothing to half the room. For a long time none of it made sense to me, so I built the tools to show it.

**Battle Sense** is a WeiDU mod, built on [EEex](https://github.com/Bubb13/EEex), that puts that information on screen. It doesn't change any rule. Every number it shows is one the game already works out and keeps hidden.

![Battle Sense in a fight](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/general-overview-in-combat.jpg)

## Why it is still in beta

I made Battle Sense for myself, for the way I like to play. I would rather see everything and have the challenge come from somewhere else than have a fight be hard because I can't tell what is going on.

So far I have only tested it in my own game, in the first part of Baldur's Gate 1. That is too little to call it finished. Later on there are spells, items and creatures it hasn't met yet, and BG2:EE, EET and IWD:EE haven't been tried at all.

If you are willing to help test it, you can download it from [GitHub](https://github.com/JasZy/BattleSense/releases). More about that at the end of this post.

## What's in it

Eleven components, and you can install any combination of them:

1. **Creature Info**: who can hit whom, and for how much, when you hover a creature
2. **Timer**: casting, attack round and other bars beside the party portraits
3. **Combat Log**: extra log lines that explain immunities, ineffective weapons, effects ending and thieving outcomes
4. **Item Info**: what an item would change for your character
5. **Casting Info**: what a spell will do to the creature you are about to target
6. **Spell Info**: a spell's casting time and duration, and who in the party can cast it and how often today
7. **Ability Info**: what an ability score gives, at character creation
8. **Proficiency Info**: what proficiency points give, at character creation and level up
9. **Container Info**: containers outlined by whether you can open them
10. **Lock Info**: your chance to pick, force or disarm a lock or trap
11. **Thieving Info**: your chance with each thieving skill, before you use it

Most components show a popup when you hover what they describe. If you'd rather keep the screen clear, the popups can be set to open only while you hold a key (Left Ctrl by default).

Almost everything can be configured, so you can keep what you find useful and hide the rest. The settings are under Options > EEex Options. The "Battle Sense Modules" tab has the popup key, the good and bad colors every component uses (green and red by default), and a switch for each component. Each component also has its own "Battle Sense: ..." tab, where you can switch each of its parts on or off, and for most of them pick the colors. Every section below ends with a link to its settings screen.

![The Battle Sense Modules tab](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/general-settings-modules-tab.jpg)

---

## 1. Creature Info

Hover an enemy and a popup opens with two panels.

![Creature Info on a skeleton](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/creature-info-resistances.jpg)

*The skeleton takes half damage from Haakon's sword, a tenth from the arrows, and nothing from his sword's extra cold damage.*

**The right panel is what your party can do to the creature.** For each selected character it shows:

- the roll they need to hit, with an icon for their weapon's damage type
- their damage per hit and extra on-hit damage, each with the creature's resistance behind it
- the distance to the creature, the weapon's reach, and how far they have to walk
- a bar for their attack round or spell casting

**The left panel is what the creature can do to you:** the roll it needs to hit each of your characters.

**The top** shows the creature's damage, its stoneskins or mirror images, and the spells and resistances on it. Items and innate abilities are listed with where they come from (`Free Action: Ring of Free Action`). While the creature casts, a casting bar appears under its name.

![Creature Info on a werewolf](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/creature-info-weapon-immunity.jpg)

*Montaron's and Edwin's arrows do nothing to a werewolf.*

![Creature Info on a mage](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/creature-info-mirror-images-and-spells.jpg)

*Tarnesh, down to his last mirror image and casting Horror. The sparkle and the bar next to Kagain show who the spell is aimed at.*

**Hovering a friend** opens a compact popup that lists who they are fighting. Outside a fight it shows the character on their own, with the spells on them and the time left. That is handy for seeing which buffs are about to run out.

*Settings: [what you can change](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/creature-info-settings.jpg)*

## 2. Timer

Bars beside the party portraits that show what each character is in the middle of:

- **Casting** (cyan): the time before they can cast or use an item again, with a marker where the spell is released
- **Attack round** (orange): with a marker for every attack roll
- **Modal action** (red) and **contingency** (green)
- **Resistance rings**: one for every element the character resists. The green part is the percentage.

Each bar's color can be changed, or set to Off to hide it. The Creature Info popup uses the same colors.

![Attack round bars](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/timer-attack-round-bars.jpg) ![Casting bars](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/timer-cast-bars.jpg)

*Left: four characters mid attack round, with the bar set to red, and the rings of their resistances. Right: three casters, each at a different point of their spell.*

*Settings: [what you can change](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/timer-settings.jpg)*

## 3. Combat Log

Extra lines in the combat log that explain what the game leaves out:

- **Why a spell did nothing:** `Werewolf- Unaffected by Sleep: level 7 is above the limit of 4`
- **Why a weapon is ineffective:** `Montaron- Arrow is ineffective against Werewolf: it requires a magical weapon`
- **Spells and conditions ending:** `Edwin- Mirror Image wore off` when the time ran out, `Viconia- Haste ended` when it was dispelled or used up
- **Failed saves**, with the roll that was needed
- **Thieving outcomes**, with the chance they had: `Grabbyhands- Stole Lynx Eye Gem from Phlydia (81% chance)`

![Combat log explaining Sleep](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/combat-log-unaffected-by-spell.jpg)

![Combat log explaining an ineffective weapon](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/combat-log-ineffective-weapon.jpg)

![Combat log after a pickpocket](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/combat-log-pickpocket-stole.jpg)

By default, lines are only added when your party is involved. That keeps the log readable, and you learn nothing about creatures you can't see.

*Settings: [what you can change](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/combat-log-settings.jpg)*

## 4. Item Info

Hover an item in a store, an opened container, the quick loot bar or your inventory, and a popup shows its properties. It also shows how the selected character's stats would change if they equipped it, in green for better and red for worse. That covers armor class (including against each damage type), THAC0, saves, ability scores, resistances, and for a weapon its damage, speed and attacks per round.

![Item Info comparing a sword in a store](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/item-info-store-compare.jpg)

*Haakon would lose two points of THAC0 and two points of damage by swapping his Spider's Bane for this sword.*

For a potion, the popup shows what drinking it would do to that character: hit points, ability scores, the effects it gives and how long they last. This also works on the quick item slots of the action bar.

![Item Info for a potion in a quick slot](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/item-info-potion-quick-slot.jpg)

An unidentified item shows the lore needed to identify it, and whether anyone in the party has enough.

![Item Info: enough lore](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/item-info-unidentified-enough-lore.jpg) ![Item Info: not enough lore](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/item-info-unidentified-not-enough-lore.jpg)

*Settings: [what you can change](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/item-info-settings.jpg)*

## 5. Casting Info

Pick a spell, wand, scroll or throwable potion, then hover the creature you want to target. Before you click, a popup shows what it will do:

- **Distance**: how far away the creature is, the spell's range, and how far out of range it is
- **Magic resistance**, or that the spell ignores it
- **Saving throws**: which save, the spell's bonus or penalty, and the roll the creature needs
- **Damage** per element, with the creature's resistance to each
- **Why it would be unaffected**: an immunity, the spell's own exclusions, or a level limit

The area the spell will hit is drawn on the ground, including cones.

![Casting Info: immune to Sleep](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/casting-info-immune.jpg)

![Casting Info: level limit](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/casting-info-level-limit.jpg)

*Sleep on a skeleton, which is immune, and on a werewolf, which is too high level.*

![Casting Info: race exclusion](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/casting-info-race-excluded-and-magic-resistance.jpg)

*Command won't work on Viconia, who is an elf, and she has 50% magic resistance on top of that.*

*Settings: [what you can change](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/casting-info-settings.jpg)*

## 6. Spell Info

Hover a spell in the wizard or priest spellbook, a quick spell slot or [Bubb's Spell Menu](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/spell-info-bubbs-spell-menu.jpg). The popup shows the spell's school, its casting time, its duration at that character's caster level, the save penalty it gets, and every party member who casts that kind of spell:

- **Knows it**, and how many casts they have left today: `1/3 usable today` (a sorcerer: the slots of that level left)
- **Can learn it** from a scroll, with their chance
- **Not yet**: `can learn it from mage level 5 (now 3)`
- **Never**, and why: an opposed school, not a spell of their class, or their alignment

A spell scroll shows the same list below its description.

![Spell Info in the spellbook](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/spell-info-spellbook-specialist-school.jpg)

*Xzar, a Necromancer, has 6 of his 7 memorized Larloch's Minor Drains left. Edwin could learn it from a scroll.*

![Item Info: a scroll and the party](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/item-info-scroll-party.jpg)

*A Mirror Image scroll: Xzar can never learn it, Illusion is his opposed school. Edwin knows it and hasn't cast it yet today.*

## 7. Ability Info

On the abilities screen of character creation, hover an ability to see what the score gives a character of your class: to-hit and damage, armor class, hit points, spells, lore, thieving skills and so on. It also shows what one point less and one point more would change, so you know which rerolls are worth keeping.

![Ability Info for Strength](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/ability-info-strength.jpg)

*Settings: [what you can change](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/ability-info-settings.jpg)*

## 8. Proficiency Info

On the proficiencies screen, at character creation and level up, hover a weapon or fighting style to see what its points give now, and what one point less and the next point would change. The values come from the game's tables, so mods that change proficiencies are followed.

![Proficiency Info for Large Sword](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/proficiency-info-large-sword.jpg)

*Settings: [what you can change](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/proficiency-info-settings.jpg)*

## 9. Container Info

Locked containers are outlined green when someone in the party can pick or force the lock, and red when nobody can. Empty containers are outlined gray.

![Locked containers in green and red](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/container-info-locked-green-red.jpg)

*Settings: [what you can change](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/container-info-settings.jpg)*

## 10. Lock Info

Hover a locked container or door to see the lock difficulty and each selected character's chance to pick or force it. The character's skill is shown next to each chance, so you can see how far off they are.

![Lock Info on a chest](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/lock-info-pick-and-force.jpg)

A trap you have found shows its difficulty and the chance to disarm it. Traps you haven't found are never mentioned.

![Lock Info on a floor trap](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/lock-info-floor-trap.jpg)

*Settings: [what you can change](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/lock-info-settings.jpg)*

## 11. Thieving Info

Your chances with the thieving skills, before you use them:

- **Pick Pockets**: hover a creature with the thieving cursor to see the chance, which slots your skill reaches, and whether a failure turns the creature hostile
- **Set Snare**: the chance to set it, and whether a failure can hurt your thief
- **Hide in Shadows**: hover the Stealth button for the chance in the dark and in daylight
- **Find Traps**: hover the button to see the trap difficulty your skill finds
- **Steal**: hover a store's Steal button for the chance to steal from it

![Thieving Info for Pick Pockets](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/thieving-info-pick-pockets.jpg)

![Thieving Info for Stealth](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/thieving-info-stealth.jpg)

![Thieving Info for stealing from a store](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/thieving-info-steal-from-store.jpg)

The rules come from the community's tests of the 2.6 engine in "A Guide to Thieving Abilities" on the Beamdog forums. Thank you to everyone who worked that out.

*Settings: [what you can change](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/thieving-info-settings.jpg)*

---

## Beta testing

**Download:** the newest release on [GitHub](https://github.com/JasZy/BattleSense/releases). Extract it into your game folder and run `setup-BattleSense.exe`.
**Requires:** EEex v1.3.1, installed before Battle Sense.
**Should work on:** BG:EE, BG2:EE, EET and IWD:EE. So far I have only tested it in the first part of BG:EE, so the rest of the saga and the other games are exactly where testers would help.

Good to know before you install:

- **Creature Info, Timer and Container Info replace EEex's own Attack Info, Timer and Empty Container modules.** Battle Sense switches the EEex ones off so nothing is drawn twice.
- **The Combat Log component adds a hidden effect to every creature,** which is how it sees spells being blocked. That effect is stored in your saves, so keep the component installed for saves made with it.
- **It doesn't change the game.** Battle Sense never changes a roll, a spell or an item. It only adds files with the `ZJ` prefix to the override folder.
- **English only** for now.

If you try it, please let me know here or send me a message. I'd love to hear:

- which game you play, and which other mods you have installed
- anything that looks wrong: a number that doesn't match what happens, a popup that doesn't open, or text that runs off the screen
- any line in the combat log that starts with `[Battle Sense]`: that is an error, and a screenshot of it tells me exactly where to look

## Credits

Battle Sense is built on [EEex](https://github.com/Bubb13/EEex) by Bubb, and the Creature Info and Timer components started from his Attack Info and Timer modules. Thank you, Bubb, for making all of this possible.
