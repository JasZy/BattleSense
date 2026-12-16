# Battle Sense – see what is really happening in a fight (EEex, looking for beta testers)

Baldur's Gate hides most of what decides a fight. You see a swing and a number in the log. You don't see the roll your fighter needed, how close the enemy mage is to finishing a spell, or why your Sleep did nothing to half the room. For a long time none of it made sense to me, so I built the tools to show it.

**Battle Sense** is a WeiDU mod, built on [EEex](https://github.com/Bubb13/EEex), that puts that information on screen. It doesn't change any rule. Every number it shows is one the game already works out and keeps hidden.

![A Wand of Fire going off](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/overhead-info-floating-damage.jpg)

*A Wand of Fire going off: the damage each creature takes rises above its head, and the log says how much was fire, how much was halved by a save and how much was resisted.*

## Why it is still in beta

I made Battle Sense for myself, for the way I like to play. I would rather see everything and have the challenge come from somewhere else than have a fight be hard because I can't tell what is going on.

So far I have only tested it in my own game, in Baldur's Gate 1. That is too little to call it finished. There are spells, items and creatures it hasn't met yet, and BG2:EE, EET and IWD:EE haven't been tried at all.

If you are willing to help test it, you can download it from [GitHub](https://github.com/JasZy/BattleSense/releases). More about that at the end of this post.

## What's in it

Thirteen components, and you can install any combination of them:

1. **Creature Info**: who can hit whom, and for how much, and what an enemy has left to cast and use
2. **Timer**: casting, attack round and other bars beside the party portraits
3. **Combat Log**: extra log lines that explain saves, damage, immunities, ineffective weapons, effects ending and thieving outcomes
4. **Item Info**: what an item would change for your character
5. **Casting Info**: what a spell will do to every creature it is about to hit
6. **Spell Info**: a spell's casting time, duration and damage, and who in the party can cast it and how often today
7. **Ability Info**: what an ability score gives, at character creation
8. **Proficiency Info**: what proficiency points give, at character creation and level up
9. **Container Info**: containers outlined by whether you can open them
10. **Lock Info**: your chance to pick, force or disarm a lock or trap
11. **Thieving Info**: your chance with each thieving skill, before you use it
12. **Turn Undead Info**: who in the party turns undead best, and what it does to the undead in reach
13. **Overhead Info**: spell names, damage, misses and statuses above the creatures' heads

Most components show a popup when you hover what they describe. If you'd rather keep the screen clear, the popups can be set to open only while you hold a key (Left Ctrl by default).

Almost everything can be configured, so you can keep what you find useful and hide the rest. The settings are under Options > EEex Options, in the **Battle Sense** tab. Its "Modules" page has the popup key, the good and bad colors every component uses (green and red by default), and a switch for each component. Each component has a page of its own, where you can switch each of its parts on or off. Every section below ends with a link to its settings page.

![The Battle Sense settings](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/general-settings-modules-tab.jpg)

---

## 1. Creature Info

Hover an enemy and a popup shows the fight from both sides.

![Creature Info on a priest](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/creature-info-spells-and-items.jpg)

*Diyab is casting Flame Strike and has two Hold Persons left after it. Haakon and Kagain hit him on a 2, but have to walk 22 and 25 first. The ground his weapon reaches is shaded red.*

- **The right panel** is what your party can do to it: the roll each character needs to hit, their damage with the creature's resistance to it, how far they have to walk, and a bar for their attack round or spell.
- **The left panel** is what it can do to you: its THAC0, its damage and the roll it needs to hit each of your characters.
- **The top** has its armor class against each weapon type, its mirror images and stoneskins, the spells and resistances on it with where they come from, the spells it has left (most likely first) and the potions, wands and scrolls it can still use.

Hovering a friend lists who they are fighting, or outside a fight the spells on them and the time left.

*Settings: [what you can change](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/creature-info-settings.jpg)*

## 2. Timer

Bars beside the party portraits that show what each character is in the middle of: **casting** (cyan), the **attack round** (orange) with a marker for every attack roll, **modal actions** (red) and **contingencies** (green). A ring for every element the character resists shows how much.

![Attack round bars](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/timer-attack-round-bars.jpg)

*Four characters mid attack round, with the bar set to red, and the rings of their resistances.*

*Settings: [what you can change](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/timer-settings.jpg)*

## 3. Combat Log

Extra lines in the combat log that explain what the game leaves out:

- **Why a spell did nothing:** `Werewolf- Unaffected by Sleep: level 7 is above the limit of 4`
- **Failed saves**, with the roll made and the roll needed: `Parda- Failed save vs. Spell against Hold Person: rolled 8, needed 19`
- **Damage by type**, and how much was resisted: `Haakon- Hit by Wand of Fire: ~25 fire, 60% resisted -> 10`
- **Why a weapon is ineffective:** `Montaron- Arrow is ineffective against Werewolf: it requires a magical weapon`
- **Spells ending:** `Edwin- Mirror Image wore off`
- **Thieving and locks**, with the chance they had: `Grabbyhands- Stole Lynx Eye Gem from Phlydia (81% chance)`

![Combat log explaining Sleep](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/combat-log-unaffected-by-spell.jpg)

By default, lines are only added when your party is involved. That keeps the log readable, and you learn nothing about creatures you can't see.

*Settings: [what you can change](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/combat-log-settings.jpg)*

## 4. Item Info

Hover an item in a store, a container, the quick loot bar or your inventory. The popup shows its properties and how the selected character's stats would change if they equipped it, in green for better and red for worse. A potion shows what drinking it would do, an unidentified item the lore needed to identify it, and a bag how full it is.

![Item Info comparing a sword in a store](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/item-info-store-compare.jpg)

*Haakon would lose two points of THAC0 and two points of damage by swapping his Spider's Bane for this sword.*

*Settings: [what you can change](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/item-info-settings.jpg)*

## 5. Casting Info

Pick a spell, wand or scroll and hover your target. Before you click, the popup shows what it will do: the distance and range, magic resistance, the save and the roll needed, the damage with resistances, stat changes, healing, which spells a dispel would remove, the protections it gives, or why the creature would be unaffected. The spell's area is drawn on the ground, and every creature in it gets a line.

![Casting Info for a Wand of Fire](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/casting-info-area-creatures.jpg)

*A Wand of Fire aimed at six enemies: the roll each one needs to save, and the damage, halved on a save.*

It also works on the action bar, in the spellbook and in Bubb's Spell Menu, for the character who would cast it.

*Settings: [what you can change](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/casting-info-settings.jpg)*

## 6. Spell Info

Hover a spell in the spellbook, a quick spell slot or Bubb's Spell Menu. The popup shows its school, casting time, duration and damage at that character's caster level, its save penalty, and every party member who casts that kind of spell: who knows it and how many casts they have left today, who can learn it and from which level, or why they never can. A spell scroll shows the same list.

![Spell Info in the spellbook](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/spell-info-spellbook-specialist-school.jpg)

*Xzar, a Necromancer, has 6 of his 7 memorized Larloch's Minor Drains left. Edwin could learn it from a scroll.*

*Settings: [what you can change](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/spell-info-settings.jpg)*

## 7. Ability Info

On the abilities screen of character creation, hover an ability to see what the score gives a character of your class: to-hit and damage, armor class, hit points, saves, spells, lore, thieving skills and so on. It also shows what one point less and one point more would change, so you know which rerolls are worth keeping.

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

Hover a locked container or door to see the lock difficulty and each selected character's chance to pick or force it, with their skill next to it. A trap you have found shows its difficulty, the chance to disarm it and what it does when sprung. Traps you haven't found are never mentioned.

![Lock Info on a chest](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/lock-info-pick-and-force.jpg)

*Settings: [what you can change](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/lock-info-settings.jpg)*

## 11. Thieving Info

Your chances with the thieving skills, before you use them: Pick Pockets (with the items you can reach), Set Snare, Hide in Shadows, Find Traps (with the ground it searches) and stealing from a store. It also says when a failure turns the victim hostile or hurts your thief.

![Thieving Info for Pick Pockets](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/thieving-info-pick-pockets.jpg)

*Montaron has a 24% chance against Naaman. His skill reaches the backpack, which holds five scrolls, and a failure turns Naaman hostile.*

The rules come from the community's tests of the 2.6 engine in "A Guide to Thieving Abilities" on the Beamdog forums. Thank you to everyone who worked that out.

*Settings: [what you can change](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/thieving-info-settings.jpg)*

## 12. Turn Undead Info

Hover the Turn Undead button of a cleric or paladin. The popup lists who in the party turns undead, highest level first, and each undead in reach with the chance that one try turns it, destroys it or fails. The ground it covers is drawn around the character.

![Turn Undead Info](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/turn-undead-info.jpg)

*Viconia turns each skeleton 75% of the time. The other 25% she takes control of it, because she is evil.*

*Settings: [what you can change](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/turn-undead-info-settings.jpg)*

## 13. Overhead Info

What happens in a fight, above the creatures' heads, without a popup: the icon and name of a spell or item while it is being cast, the hit points lost or healed, misses, deaths, ineffective hits, and statuses such as Held or Hasted. The top of this post shows the floating damage.

![Cast icons above the party](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/overhead-info-cast-icons.jpg)

*A Flame Arrow and a Wand of Fire on their way: each stays above its caster until it goes off.*

*Settings: [what you can change](https://raw.githubusercontent.com/JasZy/BattleSense/main/docs/images/overhead-info-settings.jpg)*

---

## Beta testing

**Download:** the newest release on [GitHub](https://github.com/JasZy/BattleSense/releases). Extract it into your game folder and run `setup-BattleSense.exe`.
**Requires:** EEex v1.3.1, installed before Battle Sense.
**Should work on:** BG:EE, BG2:EE, EET and IWD:EE. So far I have only tested it in BG:EE, so the rest of the saga and the other games are exactly where testers would help.

Good to know before you install:

- **Creature Info, Timer and Container Info replace EEex's own Attack Info, Timer and Empty Container modules.** Battle Sense switches the EEex ones off so nothing is drawn twice.
- **The Combat Log component adds a hidden effect to every creature,** which is how it sees spells being blocked. That effect is stored in your saves, so keep the component installed for saves made with it.
- **Overhead Info and other overlays:** if another mod also draws cast icons or floating damage, switch one of them off.
- **It doesn't change the game.** Battle Sense never changes a roll, a spell or an item. It only adds files with the `ZJ` prefix to the override folder.
- **English only** for now.

If you try it, please let me know here or send me a message. I'd love to hear:

- which game you play, and which other mods you have installed
- anything that looks wrong: a number that doesn't match what happens, a popup that doesn't open, or text that runs off the screen
- any line in the combat log that starts with `[Battle Sense]`: that is an error, and a screenshot of it tells me exactly where to look

## Credits

Battle Sense is built on [EEex](https://github.com/Bubb13/EEex) by Bubb, and the Creature Info and Timer components started from his Attack Info and Timer modules. Thank you, Bubb, for making all of this possible. The cast icons and floating texts of Overhead Info were inspired by BG2 Radar Overlay.
