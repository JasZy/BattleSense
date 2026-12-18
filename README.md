# Battle Sense

A WeiDU mod for the Infinity Engine Enhanced Editions that shows the numbers the game works out but keeps hidden. It shows the roll each character needs to hit, the damage after resistances, how far along a spell or attack round is, and why a spell or weapon did nothing. It also shows your chance to pick a lock, a pocket or a store before you try.

Battle Sense doesn't change any rule. It reads the game's own values and puts them on screen. It is built on [EEex](https://github.com/Bubb13/EEex) and requires it.

![A Wand of Fire going off, with Overhead Info and the Combat Log](docs/images/overhead-info-floating-damage.jpg)

## Requirements

- Baldur's Gate: Enhanced Edition, Baldur's Gate II: Enhanced Edition, EET or Icewind Dale: Enhanced Edition
- EEex v1.3.1, installed **before** Battle Sense
- The game started with `InfinityLoader.exe`, as with any EEex mod

## Installation

1. Install EEex.
2. Extract this mod so that the `BattleSense` folder and `setup-BattleSense.exe` are in your game folder.
3. Run `setup-BattleSense.exe` and pick the components you want. Each one can be installed on its own.

## Popups

Most components show their information in a popup. Hover what you want to know about and it opens. Holding the **Popup Key** (Left Ctrl by default) hides it.

If you would rather keep the screen clear, turn off "Show popups automatically". The popups then open only while you hold the key.

## Settings

All settings are in the game under **Options > EEex Options**, in the **Battle Sense** tab:

- **Modules** has the Popup Key (left or right Ctrl, Alt or Shift), "Show popups automatically", and the shared **Good Color** and **Bad Color** (green and red by default) that every component uses for better and worse. It also switches each installed component on or off. A component you switch off isn't loaded the next time the game starts, so switching it back on takes a restart.
- A tab for each installed component holds its own settings.

![The Battle Sense Modules tab](docs/images/general-settings-modules-tab.jpg)

## Components

| Component | What it shows |
|---|---|
| [Creature Info](#creature-info) | To-hit rolls, damage, resistances and spells when you hover a creature |
| [Timer](#timer) | Casting, attack round and other bars, and resistance rings, beside the portraits |
| [Combat Log](#combat-log) | Log lines explaining effects ending, immunities, ineffective weapons and thieving outcomes |
| [Item Info](#item-info) | An item's properties and how equipping or using it changes the character |
| [Casting Info](#casting-info) | What a spell will do to the creature you are about to target, and the area it will hit |
| [Spell Info](#spell-info) | A spell's casting time, duration and saves, and who in the party can cast it and how often today |
| [Ability Info](#ability-info) | What an ability score gives, at character creation |
| [Proficiency Info](#proficiency-info) | What proficiency points give, at character creation and level up |
| [Container Info](#container-info) | Container outlines colored by whether you can open them, or are empty |
| [Lock Info](#lock-info) | Lock and trap difficulty, and each character's chance to pick, force or disarm |
| [Thieving Info](#thieving-info) | The chance of each thieving skill before you use it |
| [Turn Undead Info](#turn-undead-info) | Who in the party turns undead best, and what it does to the undead in reach |
| [Overhead Info](#overhead-info) | The spell or item a creature is casting above its head, and floating damage, miss and status texts |

### Creature Info

Hover an enemy, or a neutral creature with the attack cursor. The popup shows the creature's THAC0 and damage at the top left, its armor class, mirror images, stoneskins and the spells affecting it at the top right. Below that is a row for each selected character:

- The roll they need to hit (or the chance as a percentage, or both: `14+ (35%)`), with their weapon's damage type as an icon
- Their damage per hit and extra on-hit damage, with the creature's resistance to each
- `Immune` when the creature can't be hurt by that weapon
- How far they have to walk before they can attack, when out of reach: `walk 13`
- A bar for their attack round or spell casting

The left column is the other direction: the creature's THAC0 and damage, and the roll it needs to hit each of your characters.

The ground the creature's weapon reaches is shaded. A ranged attack gets a to-hit penalty for distance (−8 up close, none up to 32 squares, −2 up to 64, −5 beyond), so its reach is shaded in bands: the bigger the penalty, the closer to the Good Color on an enemy, and to the Bad Color on your own side.

The top also lists the creature's lasting conditions and resistances from items and innate abilities, with where they come from: `Free Action: Ring of Free Action`. Below the resistances it lists the conditions the creature is immune to, (`Immune: Charm, Fear, Sleep`), and if you turn it on, dimmed, the ones it isn't, (`Susceptible: Blindness, Confusion, ...`).

An enemy or neutral caster also lists the wizard and priest spells it has memorized and not cast yet, most likely first, (a best guess from the order of its AI scripts), with how many of each (`Magic Missile x2`). Spells its scripts never cast come last, dimmed.

Below them, on an enemy or neutral, are the items it carries and can still use: potions, wands, scrolls and the abilities of its equipment, with how many there are or the charges left (`Potion of Healing x2`, `Wand of Fire (9 charges)`). An unidentified item shows its unidentified name.

Hovering a party member or ally opens a compact popup that lists who they are fighting. Outside a fight it shows the character on their own: weapon damage, timers, and the spells on them with the time left.

![Creature Info on a priest casting Flame Strike](docs/images/creature-info-spells-and-items.jpg)

More screenshots: [resistances](docs/images/creature-info-resistances.jpg), [a party member's effects](docs/images/creature-info-party-effects.jpg), [in a fight](docs/images/general-overview-in-combat.jpg), [mirror images and casting](docs/images/creature-info-mirror-images-and-spells.jpg), [immune to a weapon](docs/images/creature-info-weapon-immunity.jpg), [ranged penalty bands](docs/images/creature-info-ranged-penalty-bands.jpg), [a creature under a spell](docs/images/attack-info-mulahey.jpg), [settings](docs/images/creature-info-settings.jpg)

This is an extended version of EEex's own "Attack Info" module and replaces it.

### Timer

Indicators beside the party portraits:

- **Casting** (cyan): the time before the character can cast again, with a marker where the spell is released
- **Attack round** (orange): with a marker for every attack roll
- **Modal action** (red) and **contingency** (green)
- **Resistance rings**: one for every element the character resists and for magic resistance. The filled part is the percentage.

Each color can be changed, or set to Off to hide that bar.

![Attack round bars and resistance rings](docs/images/timer-attack-round-bars.jpg) ![Casting bars](docs/images/timer-cast-bars.jpg)

*Attack round bars (set to red here) and resistance rings, and casting bars.*

More screenshots: [settings](docs/images/timer-settings.jpg)

This is an extended version of EEex's own "Timer" module and replaces it.

### Combat Log

Extra lines in the combat log that explain what the game leaves out:

- Spells and conditions ending: `Edwin- Mirror Image wore off`, `Viconia- Haste ended`
- Failed saving throws, with the roll that was made and the roll that was needed: `Gnoll- Failed save vs. Spell against Sleep (rolled 7, needed 12+)`
- Why a spell did nothing: `Werewolf- Unaffected by Sleep: level 7 is above the limit of 4`
- Why a weapon is ineffective: `Montaron- Arrow is ineffective against Werewolf: it requires a magical weapon`
- How picking a pocket, stealing from a store or setting a snare went, and the chance it had: `Grabbyhands- Stole Lynx Eye Gem from Phlydia (81% chance)`

By default lines are only added when your party is involved.

![Combat log explaining Sleep](docs/images/combat-log-unaffected-by-spell.jpg)

More screenshots: [failed save with its rolls](docs/images/combat-log-save-roll.jpg), [damage by type](docs/images/combat-log-damage-by-type.jpg), [effects ending](docs/images/combat-log-effects-ended.jpg), [immune to Sleep](docs/images/combat-log-immune-to-sleep.jpg), [ineffective weapon](docs/images/combat-log-ineffective-weapon.jpg), [pocket picked](docs/images/combat-log-pickpocket-stole.jpg), [pickpocket failed](docs/images/combat-log-pickpocket-failed.jpg), [settings](docs/images/combat-log-settings.jpg)

### Item Info

Hover an item in a store, an opened container, the quick loot bar or the inventory. The popup shows the item's properties (the "STATISTICS" part of its description). Below them it shows how the selected character's stats would change if they equipped it in place of what they have now: `THAC0: 7 -> 9 (+2)`. On the inventory screen this is the character the screen shows.

- If the character can't use the item, the popup says "Not usable".
- An unidentified item shows the lore needed to identify it and the party member with the most lore: `Lore to identify: 30 (Xzar has 27)`. The line is green when that is enough and red when it isn't.
- A potion, or any item used on its owner, shows what using it would do: `Hit Points: 32/75 -> 41/75 (+9)`, the effects it gives and how long they last. This also works on the quick item slots of the action bar.
- An equipped item with an ability of its own shows what using it does when you hover it in the action bar's Use Item list: the Nymph Cloak's `Inflicts charm (60 turns)`, `Save vs. Breath -1`.
- An item that casts a spell (a scroll, a wand) shows the caster level it casts at and the saving throws the spell allows: `Save vs. Spell +2`. A bonus for the target is red, a penalty green.
- A spell scroll also lists each party member who casts that kind of spell: whether they know it, can learn it (with their chance, including a specialist's +15% / -15%), from which class level they can, or why they never can, with their caster level and the save the spell gets when they cast it. Those who know it also show how many times they can still cast it today: `1/3 usable today` (a sorcerer: the slots of that level left). A specialist of the spell's school has their name in green. A spell that is both a wizard and a priest spell, like Animate Dead or Dispel Magic, is paired by its name: a party member who knows it from the other list gets a line of its own, `Aerie (caster level 9): knows it as a priest spell, 2/2 usable today`.

![Item Info comparing a sword in a store](docs/images/item-info-store-compare.jpg)

More screenshots: [spell scroll and the party](docs/images/item-info-scroll-party.jpg), [potion in a quick slot](docs/images/item-info-potion-quick-slot.jpg), [enough lore to identify](docs/images/item-info-unidentified-enough-lore.jpg), [not enough lore](docs/images/item-info-unidentified-not-enough-lore.jpg), [an item with a charge ability](docs/images/item-info-equipped-abilities.jpg), [how full a bag is](docs/images/item-info-bag-fullness.jpg), [settings](docs/images/item-info-settings.jpg)

### Casting Info

Pick a spell, wand, scroll or throwable potion, then hover the creature you want to target. Before you click, the popup shows:

- The distance to the creature, the spell's range, its reach (the range plus the size of caster and creature: `Distance: 6 (range 5, reach 7)`), and how far out of reach it is
- The creature's magic resistance, or that the spell ignores it
- The saving throw it gets, and the roll it needs to save
- The damage per element, with the creature's resistance to each
- How it changes the creature's stats: `Armor Class: 10 -> 6 (-4)`, `Save vs. Spell: 12 -> 11 (-1)`
- The hit points it heals, capped at the creature's maximum: `Hit points: 12/40 -> 40/40 (+28)`
- For a dispel, like Dispel Magic, the spells on the creature it can remove, each with its chance: `Haste: 74% (level 4)`
- For a cure, like Neutralize Poison or Remove Paralysis, what it would remove and what put it there: `Cures: poison (Wyvern)`, or that there is nothing to cure
- The protections it gives: `Mirror images: 0 -> 5`, `Stoneskins: 0 -> 6`, `Immune to spells of level 1-3`, `Immune to hold, slow, web, entangle`, the spell levels it reflects or absorbs, the weapons and creatures it protects from, and what ends invisibility or sanctuary. A creature already under the spell says so
- Haste and Slow, with the attacks per round they give, regeneration with the hit points it adds over its duration, and whether Raise Dead can raise the creature
- Why it would be unaffected: an immunity, the spell's own exclusions (Command doesn't affect elves), or a level limit

The area the spell will hit is drawn on the ground, including cones. For a spell with an area, like Sleep or Fireball, the popup also lists every creature in it with one short line each, nearest first: `Gnoll: Unaffected by sleep: level 5 is above the limit of 4`. A spell whose area only affects enemies, or only allies, lists only those.

Hovering a spell on the action bar shows the same instead of Spell Info, with its casting time and duration: Chant lists the creatures around the priest, and a spell cast on yourself says what it does to you, `Armor Class: 10 -> 6 (-4)` for Armor. A spell aimed at a creature or the ground shows its range, its damage and statuses at your caster level, and your saves. The same goes for a spell in [Bubb's Spell Menu](https://github.com/Bubb13/Bubbs-Spell-Menu-Extended), and for a memorized spell in the wizard or priest spellbook, cast by the character whose spellbook is open.

![Casting Info: a Wand of Fire and every creature in its area](docs/images/casting-info-area-creatures.jpg)

More screenshots: [a wand on one creature](docs/images/casting-info-wand-on-creature.jpg), [damage by caster level in Bubb's Spell Menu](docs/images/casting-info-bubbs-spell-menu-damage.jpg), [immune to Sleep](docs/images/casting-info-immune.jpg), [level limit](docs/images/casting-info-level-limit.jpg), [race exclusion and magic resistance](docs/images/casting-info-race-excluded-and-magic-resistance.jpg), [out of range](docs/images/casting-info-out-of-range.jpg), [settings](docs/images/casting-info-settings.jpg)

### Spell Info

Hover a spell in the wizard or priest spellbook, in a quick spell slot of the action bar or the spell list it shows after Cast Spell, or in [Bubb's Spell Menu](https://github.com/Bubb13/Bubbs-Spell-Menu-Extended). The popup shows:

- Its school, green when it is the character's specialist school
- Its casting time, and its duration at the character's caster level: `Duration 8 rounds`
- The character's caster level for it, and the saving throws it allows with their total bonus or penalty, including a specialist's -2 for their own school: `Save vs. Death -3`
- The same party list as a spell scroll: who knows the spell and how many times they can still cast it today (`6/7 usable today`), who can learn it, from which level, or why they never can

The casting time and duration and the party list can each be switched off, and so can each place the popup opens. The save bonus can be shown as the roll, as a percentage (`-15%`), or both.

![Spell Info in the spellbook](docs/images/spell-info-spellbook-specialist-school.jpg)

More screenshots: [quick spell slot, save penalty](docs/images/spell-info-spellbook-save-penalty.jpg), [Bubb's Spell Menu](docs/images/spell-info-bubbs-spell-menu.jpg), [settings](docs/images/spell-info-settings.jpg)

### Ability Info

On the abilities screen of character creation, hover an ability to see what the current score gives a character of that class and race:

- **Strength**: to-hit and damage bonus, weight allowance, bend bars / lift gates
- **Dexterity**: armor class, missile to-hit bonus, thieving skills
- **Constitution**: hit points per level, hours before fatigue, saving throw bonus (dwarves, halflings and gnomes)
- **Intelligence**: chance to learn spells, spells per level (wizards and bards), lore
- **Wisdom**: bonus priest spells (priests, paladins and rangers), lore
- **Charisma**: store prices

The popup follows the score as you reroll or change it. Below that it shows what one point less and one point more would change, in green when it is better and red when it is worse.

![Ability Info for Strength](docs/images/ability-info-strength.jpg)

More screenshots: [settings](docs/images/ability-info-settings.jpg)

### Proficiency Info

On the proficiencies screen, at character creation and level up, hover a weapon proficiency or fighting style to see what its points give now:

- **A weapon**: to-hit and damage bonus, speed factor, and extra attacks per round. With no points it shows the class's penalty for using it.
- **A fighting style**: main hand and off-hand to-hit and damage, armor class, speed factor and critical hit range

Like Ability Info, it shows what one point less and the next point would change. The values come from the game's tables, so mods that change proficiencies are followed.

![Proficiency Info for Large Sword](docs/images/proficiency-info-large-sword.jpg)

More screenshots: [settings](docs/images/proficiency-info-settings.jpg)

### Container Info

Colors container outlines so you can see at a glance which ones are worth a visit:

- **Locked**: green when a selected character has any chance to pick or force the lock, red when nobody has
- **Empty**: gray, as EEex's Empty Container module does. This replaces that module.

Each part can be switched off, and the empty color can be changed.

![Locked containers in green and red](docs/images/container-info-locked-green-red.jpg)

More screenshots: [settings](docs/images/container-info-settings.jpg)

### Lock Info

Hover a locked container or door to see its lock difficulty and each selected character's chance to pick it (with Open Locks) or force it (with their Strength). Each chance is followed by the character's skill, so you can see how far off they are: `Montaron: pick 40% (25 + d10)`.

A trap you have found, on a container, a door or the floor, shows its difficulty, what it does when sprung and the chance to disarm it: `Damage: 10D6 fire, half on save vs. Spell`, or for a spell without damage `Effect: Web`. Traps you haven't found are never mentioned.

The pick chance, the force chance, the traps, the trap effects and the skills can each be switched off. Without a thief in the party, switch off the pick chance. With "Best Character Only", only the selected character with the best chance is listed, for picking, forcing and disarming each.

![Lock Info on a chest](docs/images/lock-info-pick-and-force.jpg)

More screenshots: [no chance](docs/images/lock-info-no-chance.jpg), [floor trap](docs/images/lock-info-floor-trap.jpg), [settings](docs/images/lock-info-settings.jpg)

### Thieving Info

The chances of the thieving skills, before you use them:

- **Pick Pockets**: hover a creature with the thieving cursor to see each selected character's chance, which slots their skill reaches, and the items they can take from those slots. It also says whether a failure turns the creature hostile.
- **Set Snare**: while the snare waits for its spot, the chance to set it, and whether a failure can hurt the thief
- **Hide in Shadows**: hover the Stealth button to see the chance in the dark and in daylight
- **Find Traps**: hover the Find Traps button to see the trap difficulty the skill finds. The ground it searches is drawn around the character.
- **Steal**: hover a store's Steal button to see the chance to steal from that store

The game doesn't let you hide or set a snare while an enemy can see you, and the popup says when that is the case.

A failed pickpocket or theft turns the victim hostile, and a failed snare can hurt the thief, so one failure counts. Their chances are in the "Bad Color" up to 50%, and from there blend into the "Good Color" at 100%. Hiding can be tried again, so any chance above 0% is in the "Good Color".

Each skill can be switched off, and so can the reachable slots of Pick Pockets, the Find Traps area and the coloring of the chances.

The rules come from the community's tests of the 2.6 engine in "A Guide to Thieving Abilities" on the Beamdog forums.

![Thieving Info for Pick Pockets](docs/images/thieving-info-pick-pockets.jpg)

More screenshots: [Set Snare](docs/images/thieving-info-set-snare.jpg), [Stealth](docs/images/thieving-info-stealth.jpg), [Find Traps](docs/images/thieving-info-find-traps.jpg), [Find Traps area](docs/images/casting-info-find-traps-area.jpg), [Steal in a store](docs/images/thieving-info-steal-from-store.jpg), [settings](docs/images/thieving-info-settings.jpg)

### Turn Undead Info

Hover the Turn Undead button of a cleric or paladin. The popup lists who in the party turns undead, highest turning level first, with their class level and what items and spells add: `Branwen: level 7 (cleric 6, +1)`. Below that, each undead the character can reach, with the chance that one try turns it, destroys it (an evil character takes control of it instead) or fails: `Skeleton (level 3): turned 75%, destroyed 25%`.

The ground turn undead covers, half the character's sight, is drawn around the character. The popup and the area can each be switched off.

![Turn Undead Info near skeletons](docs/images/turn-undead-info.jpg)

More screenshots: [settings](docs/images/turn-undead-info-settings.jpg)

### Overhead Info

Shows what is happening in a fight above the creatures' heads, without a popup:

- **Cast icons**: a creature that starts casting a spell or using an item shows its icon above its head until the spell is released, with the spell's or item's name beside it. A creature still walking into range doesn't show it yet.
- **Hit points**: the hit points a creature loses rise from above its head and fade out, in the Bad Color. A critical hit shows "Critical" above them. Hit points it gains, from healing or regeneration, rise as `+N` in the Good Color.
- **Death**: a killing blow, in the Bad Color
- **Miss**: an attack roll that doesn't hit, in a mix of the two colors
- **Ineffective**: a weapon hit the creature is immune to, in a mix of the two colors
- **Statuses**: the name of a status a creature gets, above the hit points: a harmful one such as Held or Slowed in the Bad Color, a helpful one such as Hasted in the Good Color. Several at once stack upwards.

Damage that lands at the same moment, such as a weapon and its fire damage, shows as one number. A killing blow shows "Death" instead of a number, because the game stops counting hit points at 0.

Each part can be switched off, and so can the texts over the party and its allies, or over enemies and neutrals. The icon size and the font sizes of the names and the floating texts can be changed. Creatures the party can't see show nothing, and neither do invisible enemies, unless a party member sees invisible creatures, such as through Detect Invisibility or True Seeing.

![Cast icons above the party](docs/images/overhead-info-cast-icons.jpg)

More screenshots: [floating damage](docs/images/overhead-info-floating-damage.jpg), [healing](docs/images/overhead-info-healing.jpg), [a status](docs/images/overhead-info-status.jpg), [settings](docs/images/overhead-info-settings.jpg)

## Good to know

- **EEex's own modules are switched off.** Creature Info, Timer and Container Info replace EEex's Attack Info, Timer and Empty Container modules. Battle Sense turns those off so nothing is drawn twice. If you uninstall Battle Sense, turn them back on under Options > EEex Options > Modules.
- **Battle Sense has its own settings.** Settings you changed for EEex's Attack Info or Timer module are not carried over.
- **The Combat Log component changes save games.** To see why a spell did nothing, it adds a hidden effect to every creature, and that effect is saved with the creature. Keep the component installed for saves made with it.
- **Overhead Info and other overlays.** If another mod or tool also draws cast icons or floating damage over creatures, switch off one of them, or everything shows twice.
- **Errors show in the combat log.** A line that starts with `[Battle Sense]` is an error. Please report it, with a screenshot if you can.

## Compatibility

Battle Sense only adds files with the `ZJ` prefix to the override folder. It doesn't change any file that belongs to the game, EEex or another mod.

## Credits

- [Bubb](https://github.com/Bubb13), for EEex, and for the Attack Info and Timer modules that the Creature Info and Timer components started from
- BG2 Radar Overlay, for the idea of the cast icons and floating combat texts that Overhead Info shows
- JasZy, for Battle Sense

## For developers

```
BattleSense/
  BattleSense.tp2          The installer
  language/                Installer strings
  copy/core/               Installed with every component: startup file, strings, the shared popup and engine helpers
  copy/<component>/        One folder per component, (creatureinfo, timer, combatlog, iteminfo, ...)
tools/                     Scripts that build the BAM files and the installer's readme
docs/                      Screenshots and the forum announcement
```

- `M_ZJBSen.lua` is run by the engine during startup and starts the installed modules.
- `ZJ-en_US.lua` holds the English strings. A translation goes in a file named after the game's language code, for example `ZJ-de_DE.lua`, and only needs the strings it translates.
- `ZJPopup.lua` holds the one popup the modules share, and its key. Each module adds a panel with `ZJPopup_AddPanel()`. The panels are asked in order of priority whether they have something to say about what is under the cursor, and the first one that does fills the popup. A text panel is shown in the popup's box of text (`ZJPopup.menu`). A panel that draws itself, like Creature Info, opens its own menu.
- `ZJArea.lua` reads the area of a spell or item ability, and draws the areas on the ground (`ZJArea.menu`). Each module that marks an area adds a provider with `ZJArea_AddAreaProvider()`, and every frame the first one with an area is drawn.
- `ZJSprite.lua` holds the functions that read the engine's casting and attack round state, and the thieving and lock chances that several modules share. They are also available as methods on `CGameSprite`, prefixed with `zj`.
