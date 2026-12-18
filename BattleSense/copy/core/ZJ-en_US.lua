
-- Battle Sense - English strings. Translations go in ZJ-<language>.lua, (for example ZJ-de_DE.lua).

-------------
-- Modules --
-------------

-- The one tab Battle Sense adds to EEex's options, which holds all of its tabs, (ZJOption.lua)
uiStrings["ZJBattleSense_Options_TRANSLATION_TabTitle"] = "Battle Sense"

-- The tab with every module's on / off switch, (M_ZJBSen.lua). Each switch's strings are the "_Enable" ones below.
uiStrings["ZJBattleSense_Options_TRANSLATION_Modules_TabTitle"] = "Modules"

------------
-- Popups --
------------

-- How the popup of every module opens, at the top of the "Battle Sense Modules" tab, (ZJPopup.lua)
uiStrings["ZJBattleSense_Options_TRANSLATION_PopupKey"] = "Popup Key"

uiStrings["ZJBattleSense_Options_TRANSLATION_PopupKey_Description"] = [[
The key of the Battle Sense popup: left / right Ctrl, Alt or Shift. Click to pick the next one.

With "Show popups automatically" off, the popup only opens while the key is held down, and letting go of it closes it. With it on, the popup opens by itself, and holding the key hides it.

The popup describes what is under the cursor: a creature, (Creature Info, or Casting Info while a spell waits for a target), a spell in the spellbook, (Spell Info), a locked container or door, (Lock Info), an item, (Item Info), a thieving skill, (Thieving Info), the Turn Undead button, (Turn Undead Info), or an ability or proficiency at character creation, (Ability Info, Proficiency Info). Each of these modules is switched on or off below.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_PopupAutomatic"] = "Show popups automatically"

uiStrings["ZJBattleSense_Options_TRANSLATION_PopupAutomatic_Description"] = [[
Off: the popup opens while the "Popup Key" is held.

On, (the default): the popup opens whenever the cursor is over something it describes, and holding the "Popup Key" hides it.
]]

------------
-- Colors --
------------

-- The colors of what is better / worse, shared by every module, in the "Battle Sense Modules" tab, (ZJBarCol.lua)
uiStrings["ZJBattleSense_Options_TRANSLATION_BetterColor"] = "Good Color"

uiStrings["ZJBattleSense_Options_TRANSLATION_BetterColor_Description"] = [[
The color of what is better, in every Battle Sense module. Click to pick the next color.

Item Info: a value that is better than that of the item it replaces, or than before drinking a potion, and enough lore to identify an item.
Ability Info and Proficiency Info: a value that gets better with one point more or less.
Creature Info: the icons of what the creature does to the party.
Timer: the resisted part of a resistance ring.
Creature Info and Casting Info: a resistance that adds damage, and a saving throw that can't be made.
Spell Info: the character's specialist school, a save penalty for the target, and who can learn the spell.
Container Info: a locked container that a selected character has a chance to pick or force open.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_WorseColor"] = "Bad Color"

uiStrings["ZJBattleSense_Options_TRANSLATION_WorseColor_Description"] = [[
The color of what is worse, in every Battle Sense module. Click to pick the next color.

Item Info: a value that is worse than that of the item it replaces, or than before drinking a potion, "can't be used", and too little lore to identify an item.
Ability Info and Proficiency Info: a value that gets worse with one point more or less.
Creature Info: the icons of the party's attacks on the creature.
Timer: the rest of a resistance ring.
Creature Info and Casting Info: a resistance that takes damage away, magic resistance, a saving throw that is always made, why a spell won't work, and how far to walk.
Spell Info: a save bonus for the target, who can never learn the spell, and no casts left today.
Container Info: a locked container, (with "Show Pickable / Forceable" on: one that no selected character can pick or force open).
]]

uiStrings["ZJBattleSense_TRANSLATION_OpenOn_LeftCtrl"]      = "Left Ctrl"
uiStrings["ZJBattleSense_TRANSLATION_OpenOn_LeftAlt"]       = "Left Alt"
uiStrings["ZJBattleSense_TRANSLATION_OpenOn_LeftShift"]     = "Left Shift"
uiStrings["ZJBattleSense_TRANSLATION_OpenOn_RightCtrl"]     = "Right Ctrl"
uiStrings["ZJBattleSense_TRANSLATION_OpenOn_RightAlt"]      = "Right Alt"
uiStrings["ZJBattleSense_TRANSLATION_OpenOn_RightShift"]    = "Right Shift"

-----------------
-- Creature Info --
-----------------

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_TabTitle"] = "Creature Info"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_Enable"] = "Enable Creature Info Module"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_Enable_Description"] = [[
The popup opens when hovering any creature, (see "Popup Key" in the "Battle Sense Modules" tab): a hostile creature, a neutral creature with the attack cursor, or a party member or ally, (see "Enabled For Friendly").

It has two panels, with a row for each selected party member:

- Left: what the creature can do to them. The roll it needs to hit each of them, its damage below its name, and timer bars for its attack round, spell casting, contingencies and modal action.

- Right: what they can do to the creature. The roll each of them needs to hit it, the damage of a hit with the creature's resistance to it, any extra on-hit damage, and whether the creature is immune to their weapon.

The right panel's header also lists the creature's stoneskins and mirror images, and the spells affecting it.

-----------

This replaces Bubb's "Attack Info" module that comes with EEex. That module has to be turned off, (Modules tab), or both popups are drawn on top of each other. Battle Sense turns it off by itself when the game starts, which takes effect from the next time the game is started.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowAllies"] = "Show Allies"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowAllies_Description"] = [[
Includes the party's summons and other allies, not just the party members, (companions).

On: the popup over a creature lists the party's summons / allies that are fighting it, and hovering a summon / ally opens the compact popup, (see "Enabled For Friendly").

Off: the popup only lists party members, and the compact popup only opens over party members.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_MaxRows"] = "Max Creatures"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_MaxRows_Description"] = [[
The most creatures listed in the popup. Click to step through 6, (a full party), 10, 15 and 20. "Off" lists them all.

When more creatures are eligible, the ones closest to the creature under the cursor are listed.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_FontPoint"] = "Font Point"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_FontPoint_Description"] = [[
The point (size) of the font used in the popup.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_HitDisplayType"] = "Hit Display Type"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_HitDisplayType_Description"] = [[
How the popup displays an attacker's odds of hitting.

'Roll' - The minimum d20 roll needed to land the attack, e.g. "14+". A dash means no roll can hit.

'Percentage' - The chance to hit as a percentage, e.g. "35%".

'Both' - The roll followed by the chance, e.g. "14+ (35%)".
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_HitDisplayType_Roll"] = "Roll"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_HitDisplayType_Percentage"] = "Percentage"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_HitDisplayType_Both"] = "Both"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ResistanceColor"] = "Show Resistances"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ResistanceColor_Description"] = [[
Shows the creature's resistance behind the damage: "-50%" where it takes damage away, "+25%" where it adds damage, (a negative resistance). The colors are seen from you: what helps your side is in the "Good Color", what helps the other side in the "Bad Color". So an enemy's resistance is in the "Bad Color", a party member's in the "Good Color". Both colors are in the "Battle Sense Modules" tab.

Off: the damage is shown as if the creature had no resistances.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ImmunityColor"] = "Immunity Color"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ImmunityColor_Description"] = [[
The color of the hit roll and damage of the rows where the creature is immune to the attacker's weapon, with "Immune" behind the damage. Click to pick the next color, "Off" shows the rows as if the creature wasn't immune: the normal roll and damage, with its resistance and the extra damage of a hit.
]]


-----------
-- Timer --
-----------

-- The colors a timer bar can have, (ZJBarCol.lua)
uiStrings["ZJBattleSense_TRANSLATION_BarColor_Off"]    = "Off"
uiStrings["ZJBattleSense_TRANSLATION_BarColor_Red"]    = "Red"
uiStrings["ZJBattleSense_TRANSLATION_BarColor_Orange"] = "Orange"
uiStrings["ZJBattleSense_TRANSLATION_BarColor_Yellow"] = "Yellow"
uiStrings["ZJBattleSense_TRANSLATION_BarColor_Green"]  = "Green"
uiStrings["ZJBattleSense_TRANSLATION_BarColor_Cyan"]   = "Cyan"
uiStrings["ZJBattleSense_TRANSLATION_BarColor_Blue"]   = "Blue"
uiStrings["ZJBattleSense_TRANSLATION_BarColor_Purple"] = "Purple"
uiStrings["ZJBattleSense_TRANSLATION_BarColor_Pink"]   = "Pink"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowRange"] = "Show Range"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowRange_Off"] = "Off"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowRange_Enemies"] = "Enemies"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowRange_Neutrals"] = "Enemies And Neutrals"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowRange_All"] = "All Creatures"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowRange_Description"] = [[
Shades the ground around the creature under the cursor that its weapon reaches: it attacks anyone standing in it without walking first. Click to pick the creatures it is shown for: "Enemies", "Enemies And Neutrals", "All Creatures", (your own side too), or "Off". It isn't shown while you hover a portrait.

The game measures attack distance in squares, (16 wide and 12 high), and takes the larger of the two, so the reach is a rectangle. It includes the size of the creature and of a man-sized target, as the "walk" of "Show Distance" does, and is cut down to the creature's sight.

A ranged attack gets a to-hit penalty for the distance to its target, which the shading shows in bands: -8 up close, (within about 4 squares), none up to 32 squares, -2 up to 64 and -5 beyond. These distances are measured in a straight line, so the bands are ovals. The bigger the penalty, the closer the band is to the "Good Color" on an enemy, (its attacks are worse there), and to the "Bad Color" on your own side. A melee weapon has no penalty: its reach is in the "Bad Color" on an enemy, the "Good Color" on your side.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowDistance"] = "Show Distance"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowDistance_Description"] = [[
Adds a column to the right panel, (with the attack cursor): for every listed creature that is out of reach of the creature under the cursor, how far it has to walk before it can attack, e.g. "walk 11", (usually a bit further, it walks along the area's walking grid). A creature that can attack from where it stands shows nothing. A creature that is casting a spell or using an item shows how far it has to walk before it can cast, measured with the spell's range to what the spell is aimed at.

The reach includes the size of both creatures, so it is a bit longer than the weapon's own range. A bow uses its own range or that of the arrows, whichever is longer.

The attacker also has to see the creature, so a reach longer than its sight range is cut down to it. Sight is 28 for most creatures.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowRowTimers"] = "Show Row Timers"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowRowTimers_Description"] = [[
Adds timer bars below the names in the right panel, for every listed creature that is attacking the creature under the cursor.

The attack bar is displayed while the creature is attacking, and shows how far it is through its attack round. The white ticks mark its attack rolls.

The cast bar is displayed while the creature is casting a spell or is waiting to be able to use spells / items again. While a spell is being cast, a white tick marks the point where it is released.

The bars have the colors set by "Attack Timer" and "Cast Timer" in the Timer tab, (Battle Sense: Timer), and a bar whose color is "Off" isn't shown here either.
]]

-----------------
-- Creature Info --
-----------------

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_CompactForAllies"] = "Enabled For Friendly"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_CompactForAllies_Description"] = [[
Enables a compact creature info popup over party members and the party's summons / allies, (only while the Creature Info module is enabled, see "Battle Sense Modules").

The compact popup lists the creatures that the creature under the cursor is attacking or is being attacked by, with the roll the creature needs to hit them and the damage it does in the left panel, and their rolls and damage against the creature in the right panel.

A creature is on the same row in both panels. If it is only attacking, or only being attacked, its row in the other panel is left empty.

Over a party member or ally that isn't fighting anyone, the compact popup only has its headers: the creature's weapon damage, its timers, its stoneskins / mirror images, and the spells affecting it with the time they have left.

Turn this off to not open a popup over them at all.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowSpellEffects"] = "Show Spell Effects"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowSpellEffects_Description"] = [[
Lists the spells affecting the creature under the cursor in the right panel's header, one per line. A spell with a set duration shows the time it has left in turns and rounds, e.g. "Haste (1,5)".

A condition from something else, (a creature's or weapon's attack, a hidden spell), is listed by the name of its portrait icon, as the character record shows it, e.g. "Confused".

These are the spells EEex's Effect Menu module shows: spells from items, permanent spells and spells without an icon are left out. A sub-spell without a name of its own, like the one Chant casts on every creature around, is listed under its parent spell's name.

After the spells come the lasting conditions, the portrait icons of equipped items and permanent effects, (innate abilities), each with the items and abilities that give it, e.g. "Free Action: Ring of Free Action". A condition is only listed while the creature's portrait shows its icon. A spell and a lasting condition with the same name share a line, with the spell as one of its sources: "Protection From Fire: spell (0,9), Batalista's Passport".

Last comes a line for every resistance the creature has: the total, with its element's icon, and what each spell and item gives, e.g. "Fire 90%: Resist Fire and Cold 50%, Batalista's Passport 40%". What they don't account for, (the creature's own resistance, how they stack), is "other". A resistance can't go above 127%, it then shows "(max)".

With the resistances come the conditions the creature is immune to, see "Show Immunities".
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowImmunities"] = "Show Immunities"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowImmunities_Description"] = [[
Lists the conditions the creature is immune to below its resistances, e.g. "Immune: Charm, Fear, Sleep". With "Immune and Susceptible", the conditions it isn't immune to follow, dimmed: "Susceptible: Blindness, Confusion, ...".

The conditions are blindness, charm, confusion, deafness, death, disease, entangle, fear, feeblemind, hold, level drain, paralysis, petrification, poison, polymorph, silence, sleep, slow, stun and web. An immunity is what the game itself checks: its own, or one given by a spell or an item, e.g. Chaotic Commands or a Ring of Free Action. With "Show Effect Details", each immunity says what gives it: "Charm, Fear (Chaotic Commands)".

Being susceptible only means nothing blocks the condition: the creature may still get a saving throw or its magic resistance, and some spells only affect creatures up to a level, (Sleep), or of a kind.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowImmunities_Off"]    = "Off"
uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowImmunities_Immune"] = "Immune"
uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowImmunities_Both"]   = "Immune and Susceptible"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowSpellsLeft"] = "Show Spells Left"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowSpellsLeft_Description"] = [[
Lists the wizard and priest spells an enemy or neutral creature under the cursor has memorized and not cast yet, near the end of the right panel's header, most likely first, e.g. "Magic Missile x2". These are the spells it may cast: it doesn't have to cast all of them, nor in this order.

The order is a best guess from the creature's scripts. Each moment the game runs them from the top, (override, area, specifics, class, race, general, default script), and the first block whose conditions hold is what the creature does. A spell an earlier block casts comes first: the creature goes for it whenever that block's conditions hold, (a target in sight, a spell not yet on itself, a random roll), and otherwise moves on to the next one. Those conditions aren't checked here, so a spell that comes first can still be skipped, e.g. one its script only casts at a cleric when the party has none.

Spells no script casts come last, dimmed, below "Not cast by its scripts", from the highest level down: the creature has them, but nothing makes it cast them.

Once a caster has cast everything it memorized, the list says "Spells left: none". A creature without memorized spells has no list. The popup over party members and the party's summons / allies doesn't list spells: the spellbook shows those.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowUsableItems"] = "Show Usable Items"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowUsableItems_Description"] = [[
Lists the items an enemy or neutral creature under the cursor carries that it can use, at the end of the right panel's header: potions, wands, scrolls, and the abilities of rings, weapons and other equipment, e.g. "Potion of Healing x2" or "Wand of Fire (9 charges)".

An item is only listed while it can be used: an ability with a charge left, or one without charges. An item whose charges are spent, (one that recharges after resting), isn't listed. The same item in several slots shares a line, with how many there are and their charges added up.

The items its scripts use come first, in the order the scripts use them, most likely first. The items its scripts never use follow, dimmed: the creature carries them, but won't use them on its own.

Items are shown by the name the party knows them by: an unidentified item by its unidentified name. The creature's built-in abilities, (hidden items it can't drop), aren't listed.

The popup over party members and the party's summons / allies doesn't list items.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowEffectDetails"] = "Show Effect Details"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_ShowEffectDetails_Description"] = [[
Adds to every spell in the popup's list of spell effects the caster level it was cast at, its school, and whether Dispel Magic removes it, e.g. "Haste (0,4): caster level 10, Alteration, dispellable". "partly dispellable" means some of its effects stay.

A condition known by its portrait icon also names what gave it, when that has a name. A lasting condition says "permanent" for a permanent spell or ability, and "cursed, Remove Curse" for a cursed item.

The party's own effects always show these details, see "Party Effects".
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_PartyEffects"] = "Party Effects"

uiStrings["ZJBattleSense_Options_TRANSLATION_CreatureInfo_PartyEffects_Description"] = [[
Opens the popup over a party member's portrait, (on the world screen, the inventory and the character record), with the spells and conditions affecting that character and its resistances, as "Show Spell Effects" lists them, with their details: the time left, what gave it, the caster level, the school, and what removes it.

On the character record, hovering a condition in the status list, (e.g. "Hasted"), shows the same for that condition.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_TabTitle"] = "Casting Info"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_Enable"] = "Enable Casting Info Module"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_Enable_Description"] = [[
While a spell, wand, scroll or other item ability is waiting for a target, the popup of a hovered creature shows what it will do to that creature: its magic resistance, the saving throws it gets and the roll it needs, the damage with its resistance to each element, and why it would be unaffected, (immunities, the spell's own exclusions and level limits).
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_FontPoint"] = "Font Point"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_FontPoint_Description"] = [[
The size of the popup's text.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_SaveDisplayType"] = "Save Display Type"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_SaveDisplayType_Description"] = [[
How the popup displays the creature's odds of making its saving throw.

'Roll' - The minimum d20 roll the creature needs to save, e.g. "saves on 14+".

'Percentage' - The chance the creature saves, e.g. "35% to save".

'Both' - The roll followed by the chance, e.g. "saves on 14+ (35%)".
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_SaveDisplayType_Roll"] = "Roll"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_SaveDisplayType_Percentage"] = "Percentage"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_SaveDisplayType_Both"] = "Both"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowMagicResistance"] = "Show Magic Resistance"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowMagicResistance_Description"] = [[
Displays the creature's magic resistance, and whether the spell ignores it.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowSavingThrows"] = "Show Saving Throws"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowSavingThrows_Description"] = [[
Displays the saving throws the creature gets against the spell, with the spell's bonus or penalty to them, and the creature's odds of saving, (see "Save Display Type").
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowDamage"] = "Show Damage"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowDamage_Description"] = [[
Displays the damage the spell does, per element, with the creature's resistance to that element.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowStatChanges"] = "Show Stat Changes"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowStatChanges_Description"] = [[
Displays how the spell changes the creature's stats, e.g. "Armor Class: 10 -> 6 (-4)": armor class, THAC0, saves, ability scores, luck, resistances, damage bonus, maximum hit points, thieving skills, and attacks per round. Haste and Slow say what they do, "Hasted: double movement speed", or that the creature is hasted / slowed already. In the list of an area the five saves are shown together when they change alike, "Saves -1".

Worked out against the creature's current stats, the way Item Info does for a potion: a base armor class, like Armor's, only counts when it is better than the one the creature has. What a changed ability score does to other stats, and bonuses that don't stack with ones the creature already has, aren't taken into account.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowHealing"] = "Show Healing"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowHealing_Description"] = [[
Displays the creature's hit points before and after the spell heals it, e.g. "Hit points: 12/40 -> 40/40 (+28)", capped at its maximum. A heal with dice shows the range, "12/40 -> 15-22/40 (+3 to +10)". A spell that lowers hit points, like Harm, shows the loss the same way. Raise Dead says whether the creature can be raised, and regeneration shows its rate and the hit points it adds over its duration, "Regeneration: 1 HP every 6 seconds for 60 seconds (12/40 -> 22/40)".

It is read from the spell's own effects, so it follows a spell that a mod changes.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowDispels"] = "Show Dispels"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowDispels_Description"] = [[
For a spell that dispels magic, like Dispel Magic, lists the spells on the creature it can remove, each with the chance it is removed, likeliest first, e.g. "Haste: 74% (level 4)".

The chance depends on the dispel's level against the level each spell was cast at: 49% at the same level, +5% for each level above, -10% for each level below, at most 99%, and never at 5 levels below. A dispel that always works shows "always".

Effects from equipped items, and effects that can't be dispelled, aren't listed. It is read from the spell's own effects, so it follows a spell that a mod changes.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowProtections"] = "Show Protections"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowProtections_Description"] = [[
Displays the protections the spell gives the creature: mirror images and stoneskins, "Mirror images: 0 -> 5", (casting them again sets the number, it doesn't add to what is left), immunities to effects, "Immune to hold, slow, web, entangle", to spell levels, "Immune to spells of level 1-3", to schools, types and single spells, the spell levels it reflects or absorbs, the weapons and creatures it protects from, and invisibility and sanctuary with what ends them.

A creature already under the spell says so, "Already under Mirror Image". It is read from the spell's own effects, so it follows a spell that a mod changes.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowCures"] = "Show Cures"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowCures_Description"] = [[
For a spell that cures, like Neutralize Poison or Remove Paralysis, lists what it would remove from the creature and what put it there, e.g. "Cures: poison (Wyvern)". A creature with nothing to cure shows "Cures poison: nothing to cure".

Effects from equipped items aren't listed.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowAreaCreatures"] = "Show Creatures In Area"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowAreaCreatures_Description"] = [[
For a spell with an area, like Sleep or Fireball, lists every creature in the area below the popup, nearest first, with one short line each: its save, damage, healing, dispels, or why it is unaffected, e.g. "Gnoll: Unaffected by sleep: level 5 is above the limit of 4".

A spell whose area only affects the caster's enemies, or only its allies, lists only those. Invisible enemies aren't listed. A cone lists the creatures inside the cone.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowOnActionbar"] = "Show On The Action Bar"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowOnActionbar_Description"] = [[
Hovering a spell on the action bar shows what it will do instead of Spell Info. A spell cast on the caster shows its effect on the caster, e.g. "Armor Class: 10 -> 6 (-4)" for Armor, or for a spell with an area around the caster, like Chant, a line per creature in the area, with its casting time and duration below. A spell aimed at a creature or the ground has no target yet: it shows its range, its damage and statuses at the caster's level, and its casting time, duration, caster level and saves.

Works for quick spell slots, and for the spell and special ability lists the action bar shows after Cast Spell / Special Abilities.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowInSpellbook"] = "Show In Spellbook"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowInSpellbook_Description"] = [[
Hovering a memorized spell in the wizard or priest spellbook shows what it will do instead of Spell Info, the same as on the action bar, for the character whose spellbook is open. The spells of the book itself keep Spell Info.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowInBubbMenu"] = "Show In Bubb's Spell Menu"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowInBubbMenu_Description"] = [[
Hovering a spell in Bubb's Spell Menu, (if it is installed), shows what it will do instead of Spell Info, the same as on the action bar.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowImmunities"] = "Show Immunities"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowImmunities_Description"] = [[
Displays why the creature would be unaffected by the spell: its immunities to the effect, the spell, the spell's level or school, the spell's own exclusions, (e.g. Sleep doesn't affect elves), and level limits.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowDistance"] = "Show Distance"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowDistance_Description"] = [[
Shows how far the creature is from the caster, next to the range of the spell / item and how far the caster reaches with it, e.g. "Distance: 6 (range 5, reach 7)". The reach includes the size of both creatures, so it is a bit longer than the range: a man-sized caster reaches a man-sized creature 2 further. When the creature is out of reach, also shows by how much: the caster walks at least that far before casting, (usually a bit further, the caster walks along the area's walking grid).

The game measures this distance in squares, (16 wide and 12 high), and takes the larger of the two, the way it does for attacks.

The caster also has to see the creature, so a reach longer than the caster's sight range is cut down to it, e.g. "Distance: 26 (range 35, sight 28)". Sight is 28 for most creatures.

With the cursor over the ground instead of a creature, the popup shows only this line, measured to the cursor.

Distances are measured from the caster's center to the creature's center, in the same units as the range.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowOnParty"] = "Show On Party Members"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowOnParty_Description"] = [[
Also opens the popup when the creature under the cursor is a party member, or one of the party's summons / allies.

Turn this off to keep the popup out of the way while healing or buffing the party.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowAreas"] = "Show Areas"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_ShowAreas_Description"] = [[
Marks the ground a spell / item will affect, while the popup may show, (the "Popup Key" in the "Battle Sense Modules" tab).

While a spell / item with an area waits for a target, its area is marked around the creature under the cursor, or around the cursor. A spell that affects the area around the caster, like Chant, is marked around the caster.

Over the button of a spell that is cast on the caster, like Chant, it marks the spell's area around the character.

A cone, like Burning Hands or Cone of Cold, is marked from the caster towards the creature under the cursor, or towards the cursor.

An area affects whoever stands in it when the spell is released, it doesn't stay on the ground.

The color is set by "Spell Area Color". The areas of find traps and turn undead are marked by Thieving Info and Turn Undead Info.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_SpellAreaColor"] = "Spell Area Color"

uiStrings["ZJBattleSense_Options_TRANSLATION_CastingInfo_SpellAreaColor_Description"] = [[
The color of the area of a spell / item, and of a cone, (see "Show Areas"). Click to pick the next color.

Pick the color of the "Cast Timer", (Timer), to match it.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_TabTitle"] = "Spell Info"

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_Enable"] = "Enable Spell Info Module"

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_Enable_Description"] = [[
Opens the popup when hovering a spell in the wizard or priest spellbook, (known or memorized), in a quick spell slot of the action bar, or in Bubb's Spell Menu: its school, casting time and duration, the caster level that character casts it at, and the saving throws it allows with their total bonus or penalty, (the spell's own, and a specialist's -2 for its school).

Below that, each party member who casts that kind of spell: whether they know it, can learn it, (or from which class level), with their caster level and saves, and for those who know it how many times they can still cast it today, ("1/3 usable today", for a sorcerer the slots of that level left).

A spell scroll shows the same list, (Item Info). What a spell will do to a creature, while it waits for a target, is shown by Casting Info.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_FontPoint"] = "Font Point"

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_FontPoint_Description"] = [[
The size of the popup's text.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_SaveDisplayType"] = "Save Display Type"

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_SaveDisplayType_Description"] = [[
How the popup displays the bonus or penalty to the saving throws the spell allows. A penalty helps the caster, a bonus helps the target.

'Roll' - The bonus to the target's d20 roll, e.g. "Save vs. Death -3".

'Percentage' - What it does to the target's chance to save, 5% a point, e.g. "Save vs. Death -15%".

'Both' - The bonus followed by the chance, e.g. "Save vs. Death -3 (-15%)".
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_ShowCasting"] = "Show Casting Time and Duration"

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_ShowCasting_Description"] = [[
Displays the spell's casting time, and how long it lasts at the character's caster level.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_ShowDescription"] = "Show Description"

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_ShowDescription_Description"] = [[
Adds the spell's whole description at the bottom of the popup, as the spellbook's own spell screen shows it.

Off by default, as it makes the popup much bigger.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_ShowDamage"] = "Show Damage"

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_ShowDamage_Description"] = [[
Displays what the spell does to its target at the character's caster level: its damage, (Magic Missile's number of missiles), and what it inflicts. Then, dimmed, what it does at the higher caster levels where that changes.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_ShowParty"] = "Show Party List"

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_ShowParty_Description"] = [[
Displays each party member who casts that kind of spell: whether they know it, how many times they can still cast it today, or whether they can learn it, (and from which level).
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_ShowInSpellbook"] = "Show In Spellbook"

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_ShowInSpellbook_Description"] = [[
Opens the popup when hovering a spell in the wizard or priest spellbook.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_ShowInQuickSpell"] = "Show On The Action Bar"

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_ShowInQuickSpell_Description"] = [[
Opens the popup when hovering a quick spell slot of the action bar, or a spell in the list the action bar shows after clicking Cast Spell.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_ShowInBubbMenu"] = "Show In Bubb's Spell Menu"

uiStrings["ZJBattleSense_Options_TRANSLATION_SpellInfo_ShowInBubbMenu_Description"] = [[
Opens the popup when hovering a spell in Bubb's Spell Menu, (if it is installed).
]]

uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_Title"]              = "%s on %s"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_Distance"]           = "Distance: %d (range %d, reach %d)"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_Range"]              = "Range: %d"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_DistanceSight"]      = "Distance: %d (range %d, sight %d)"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_OutOfRange"]         = "%d out of range"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_MagicResistance"]    = "Magic resistance"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_Bypassed"]           = "this spell ignores it"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_SaveVs"]             = "Save vs."
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_SaveSpell"]          = "Spell"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_SaveBreath"]         = "Breath"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_SaveDeath"]          = "Death"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_SaveWand"]           = "Wand"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_SavePolymorph"]      = "Polymorph"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_SavesOn"]            = "saves on %d+ (%d%%)"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_SavesOnRoll"]        = "saves on %d+"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_SavesChance"]        = "%d%% to save"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_AlwaysSaves"]        = "always saves"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_CannotSave"]         = "cannot save"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_Damage"]             = "%s damage"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_Missiles"]           = "%d missiles, %s each"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_HalfOnSave"]         = "half on a save"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_Immune"]             = "Immune"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_HitPoints"]          = "Hit points"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_AlreadyFull"]        = "already full"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_NoChange"]           = "no change"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_DeadNoHeal"]         = "dead, can't be healed"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_To"]                 = "to"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_DispelsAtLevel"]     = "Dispels at level %d:"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_DispelsAlways"]      = "Dispels:"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_DispelsUnknownLevel"] = "Dispels:"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_NothingToDispel"]    = "nothing to dispel"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_DispelCertain"]      = "always"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_DispelNever"]        = "never"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_CastAtLevel"]        = "level %d"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_MagicResistanceShort"] = "MR"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_NoSave"]             = "affected, no save"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_InArea"]             = "In the area:"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_AlsoInArea"]         = "Also in the area:"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_MoreInArea"]         = "and %d more"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_AroundTitle"]        = "%s around %s"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_NoOneInArea"]        = "no one in the area"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_Saves"]              = "Saves"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_AboveLevel"]         = "Unaffected by %s: level %d is above the limit of %d"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_BelowLevel"]         = "Unaffected by %s: level %d is below the minimum of %d"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_ImmuneTo"]           = "Immune to %s"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_ImmuneToLevel"]      = "Immune to level %d spells"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_ImmuneToSchool"]     = "Immune to %s spells"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_ImmuneToType"]       = "Immune to this type of spell"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_ProtectedFromSpell"] = "Protected from this spell"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_Excludes"]           = "Unaffected: the spell %s"
-- What a spell / item that leaves out some creatures does, (SPLPROT.2DA), put after "the spell" / "the item"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_SplprotOnly"]        = "only affects %s"     -- "only affects humanoids"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_SplprotNot"]         = "does not affect %s"  -- "does not affect undead"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_SplprotOr"]          = "%s or %s"            -- "only affects undead or golems"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_SplprotExcludes"]    = "excludes %s"         -- "excludes currenthp>=20"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_NotDead"]            = "not dead, nothing to raise"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_CantRaise"]          = "frozen or petrified, can't be raised"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_Raised"]             = "Raised from the dead"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_Regeneration"]       = "Regeneration"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_RegenPerSecond"]     = "%d HP per second"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_RegenEvery"]         = "%d HP every %d seconds"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_ForSeconds"]         = "for %d seconds"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_AttacksPerRound"]    = "Attacks per round"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_Hasted"]             = "Hasted"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_HasteMovement"]      = "double movement speed"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_AlreadyHasted"]      = "already hasted"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_EndsSlow"]           = "ends Slow"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_Slowed"]             = "Slowed"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_SlowEffects"]        = "double casting time"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_AlreadySlowed"]      = "already slowed"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_EndsHaste"]          = "ends Haste"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_MirrorImages"]       = "Mirror images"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_Stoneskins"]         = "Stoneskins"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_GivesImmunity"]      = "Immune to %s"                      -- "Immune to hold, slow, web"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_GivesLevelImmunity"] = "Immune to level %s spells"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_GivesLevelsImmunity"] = "Immune to spells of level %s"     -- "level 1-3"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_GivesSchoolImmunity"] = "Immune to %s spells"              -- "Immune to Necromancy spells"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_GivesTypeImmunity"]  = "Immune to %s spells"               -- "Immune to magic attack spells"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_GivesSpellImmunity"] = "Protected from %s"                 -- "Protected from Magic Missile"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_GivesWeaponImmunity"] = "Immune to %s"                     -- "Immune to non-magical weapons"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_ProtectedFrom"]      = "Protected from %s"                 -- "Protected from evil creatures"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_Creatures"]          = "%s creatures"                      -- "evil creatures"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_Anyone"]             = "all creatures"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_ReflectsLevel"]      = "Reflects level %d spells"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_TurnsLevels"]        = "Reflects %d spell levels, of spells up to level %d"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_AbsorbsLevels"]      = "Absorbs %d spell levels, of spells up to level %d"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_TrapsLevels"]        = "Traps %d spell levels, of spells up to level %d"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_ReflectsSchool"]     = "Reflects %s spells"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_ReflectsSchoolLevels"] = "Reflects %d spell levels of %s spells"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_AbsorbsSchoolLevels"] = "Absorbs %d spell levels of %s spells"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_ReflectsType"]       = "Reflects %s spells"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_AbsorbsTypeLevels"]  = "Absorbs %d spell levels of %s spells"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_ReflectsTypeLevels"] = "Reflects %d spell levels of %s spells"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_Invisible"]          = "Invisible: ends when attacking or casting"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_ImprovedInvisible"]  = "Improved invisibility: stays invisible when attacking or casting"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_Sanctuary"]          = "Sanctuary: ends when attacking or casting"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_AlreadyUnder"]       = "Already under %s"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_Cures"]              = "Cures"
uiStrings["ZJBattleSense_TRANSLATION_CastingInfo_NothingToCure"]      = "Cures %s: nothing to cure"

uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Immune"] = "Immune"

-- The resistance lines of the effect list, "[fire icon] Fire -90%: Resist Fire and Cold -50%, Batalista's Passport -40%".
-- The physical damage types have their weapon icon in front, "[sword icon] Slashing -50%".
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Resistance_Fire"]        = "Fire"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Resistance_Cold"]        = "Cold"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Resistance_Electricity"] = "Electricity"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Resistance_Acid"]        = "Acid"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Resistance_Poison"]      = "Poison"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Resistance_Slashing"]    = "Slashing"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Resistance_Crushing"]    = "Crushing"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Resistance_Piercing"]    = "Piercing"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Resistance_Missile"]     = "Missile"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Resistance_Magic"]       = "Magic resistance"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_ResistanceOther"]        = "other"
-- Below the resistances: the conditions the creature is immune to, "Immune: Charm, Fear (Chaotic Commands)", and those
-- it isn't, dimmed, "Susceptible: Blindness, Confusion"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_ImmuneTo"]               = "Immune:"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_SusceptibleTo"]          = "Susceptible:"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_Blindness"]     = "Blindness"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_Charm"]         = "Charm"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_Confusion"]     = "Confusion"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_Deafness"]      = "Deafness"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_Death"]         = "Death"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_Disease"]       = "Disease"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_Entangle"]      = "Entangle"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_Fear"]          = "Fear"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_Feeblemind"]    = "Feeblemind"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_Hold"]          = "Hold"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_LevelDrain"]    = "Level drain"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_Paralysis"]     = "Paralysis"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_Petrification"] = "Petrification"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_Poison"]        = "Poison"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_Polymorph"]     = "Polymorph"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_Silence"]       = "Silence"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_Sleep"]         = "Sleep"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_Slow"]          = "Slow"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_Stun"]          = "Stun"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Condition_Web"]           = "Web"
-- The first line of the effect list: the armor class against each physical damage type, "AC: [sword icon]:5 [mace icon][fist icon]:3 ... [sling icon]:4"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_ArmorClass"]             = "AC:"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_ArmorClassValue"]        = ":%d"
-- Below the creature's name in the left panel: the THAC0, ("THAC0: 3", or "THAC0: 3 / 5" with an off-hand weapon), and the
-- damage, (its icons and extra damage behind it)
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_THAC0"]                  = "THAC0: %s"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Damage"]                 = "Damage:"

-- A spell listed with the items that give a condition of the same name, "Protection From Fire: spell (0,9), Batalista's Passport"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_EffectSpell"] = "spell"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_ResistanceMax"]          = "(max)" -- The game can't go above 127%

uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Walk"]          = "walk %d"

uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Stoneskins"] = "Stoneskins"

uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_MirrorImages"] = "Mirror images"

-- Near the end of the effect list: the spells the creature has left, one per line below this heading, most likely first,
-- (the order of its scripts), "Magic Missile x2". The ones its scripts never cast follow below the second heading, dimmed.
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_SpellsLeft"]        = "Spells left, most likely first:"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_SpellsUnscripted"]  = "Not cast by its scripts:"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_NoSpellsLeft"]      = "Spells left: none"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_SpellCount"]        = " x%d"

-- At the end of the effect list: the items the creature can use, one per line below this heading, most likely first,
-- (the order of its scripts), "Potion of Healing x2", "Wand of Fire (9 charges)". The ones its scripts never use follow
-- below the second heading, dimmed. A scroll's name is only that of its spell, "Armor", so it is shown as
-- "Scroll of Armor", unless its name already has ScrollWord in it, (case ignored).
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_UsableItems"]     = "Usable items, most likely first:"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_ItemsUnscripted"] = "Items not used by its scripts:"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_ItemCount"]   = " x%d"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_ItemCharge"]  = "(%d charge)"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_ItemCharges"] = "(%d charges)"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_ScrollName"]  = "Scroll of %s"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_ScrollWord"]  = "scroll"

uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_Poison"] = "poison"

-- An effect's details, "Haste (0,4): caster level 10, Alteration, dispellable", (the school names are SpellParty_School<n>)
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_EffectCasterLevel"]       = "caster level %d"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_EffectPermanent"]         = "permanent"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_EffectDispellable"]       = "dispellable"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_EffectPartlyDispellable"] = "partly dispellable"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_EffectNotDispellable"]    = "not dispellable"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_EffectRemoveCurse"]       = "cursed, Remove Curse"

-- Behind a thief's damage with the game option "3E Thief Sneak Attack" on, e.g. "+3D6 sneak attack"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_SneakAttack"]           = "sneak attack"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_SneakAttackFromBehind"] = "sneak attack from behind"
uiStrings["ZJBattleSense_TRANSLATION_CreatureInfo_SneakAttackNextRound"]  = "sneak attack next round"

-----------
-- Timer --
-----------

uiStrings["ZJBattleSense_Options_TRANSLATION_Timer_TabTitle"] = "Timer"

uiStrings["ZJBattleSense_Options_TRANSLATION_Timer_Enable"] = "Enable Timer Module"

uiStrings["ZJBattleSense_Options_TRANSLATION_Timer_Enable_Description"] = [[
Shows the timers beside the party portraits: the casting timer, the attack round bar, the modal action and contingency timers, and the rings for active elemental resistances. Each can also be turned off on its own below.

-----------

This replaces Bubb's "Timer" module that comes with EEex. That module has to be turned off, (Modules tab), or both sets of timers are drawn on top of each other. Battle Sense turns it off by itself when the game starts, which takes effect from the next time the game is started.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_Timer_HugPortraits"] = "Hug Portraits"

uiStrings["ZJBattleSense_Options_TRANSLATION_Timer_HugPortraits_Description"] = [[
Removes the gap between timer bars and their respective portrait.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_Timer_CastBar"] = "Cast Timer"

uiStrings["ZJBattleSense_Options_TRANSLATION_Timer_CastBar_Description"] = [[
The color of the cast bar next to party member portraits. Click to pick the next color, "Off" hides the bar.

This indicator displays the cooldown for using spells / items.

The creature info popup's cast timer uses this color too, (Battle Sense: Creature Info).
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_Timer_ShowCastMarker"] = "Show Cast Marker"

uiStrings["ZJBattleSense_Options_TRANSLATION_Timer_ShowCastMarker_Description"] = [[
Adds a white tick to the cast timer at the point where the spell being cast is released.

The tick is only shown while a party member is casting a spell.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_Timer_ContingencyBar"] = "Contingency Timer"

uiStrings["ZJBattleSense_Options_TRANSLATION_Timer_ContingencyBar_Description"] = [[
The color of the contingency bar next to party member portraits. Click to pick the next color, "Off" hides the bar.

This indicator displays the interval at which contingency conditions are checked.

Note that some mods add contingency effects behind-the-scenes to implement certain behaviors - this may cause the contingency indicator to appear unexpectedly.

The creature info popup's contingency timer uses this color too, (Battle Sense: Creature Info).
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_Timer_ModalBar"] = "Modal Timer"

uiStrings["ZJBattleSense_Options_TRANSLATION_Timer_ModalBar_Description"] = [[
The color of the modal bar next to party member portraits. Click to pick the next color, "Off" hides the bar.

This indicator displays the interval of modal actions: find traps, turn undead, etc.

The creature info popup's modal timer uses this color too, (Battle Sense: Creature Info).
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_Timer_AttackBar"] = "Attack Timer"

uiStrings["ZJBattleSense_Options_TRANSLATION_Timer_AttackBar_Description"] = [[
The color of the attack bar next to party member portraits. Click to pick the next color, "Off" hides the bar.

This indicator displays how far a party member is through their attack round.

The creature info popup's attack timer uses this color too, (Battle Sense: Creature Info).
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_Timer_ShowAttackMarkers"] = "Show Attack Markers"

uiStrings["ZJBattleSense_Options_TRANSLATION_Timer_ShowAttackMarkers_Description"] = [[
Adds white ticks to the attack timer at the points in the round where attack rolls are made.

The ticks move with the character's weapon speed, which the engine decides at the start of every round. With a half attack, (3/2, 5/2, etc.), the last tick is only shown in the rounds where that attack is made.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_Timer_ShowResistRings"] = "Show Resistance Rings"

uiStrings["ZJBattleSense_Options_TRANSLATION_Timer_ShowResistRings_Description"] = [[
Adds a ring beside the portrait for every element the character has resistance to, for poison resistance, and for magic resistance. From top to bottom: fire, cold, electricity, acid, poison, and magic, each displayed as its protection icon.

The part of the ring in the "Good Color", starting at the top and going clockwise, displays the resistance percentage, the rest is in the "Bad Color", (both in the "Battle Sense Modules" tab). The ring is completely in the "Good Color" at 100% or more, and isn't shown at 0%.
]]

----------------
-- Combat Log --
----------------

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_TabTitle"] = "Combat Log"

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_Enable"] = "Enable Combat Log Module"

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_Enable_Description"] = [[
Adds lines to the combat log that explain what happened: effects ending, saving throws, damage and resistances, why a spell did nothing, and why a weapon is ineffective. Each can also be turned off on its own below.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_ReportEffectEnds"] = "Report Effects Ending"

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_ReportEffectEnds_Description"] = [[
Reports spells and conditions ending on a creature.

"Imoen- Haste wore off" when its duration ran out, "Imoen- Stoneskin ended" when it ended early: dispelled, cured, used up, etc.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_ReportFailedSaves"] = "Report Failed Saves"

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_ReportFailedSaves_Description"] = [[
Reports a creature failing its saving throw against a spell, with the d20 roll it made and the roll it needed to save, e.g. "Gnoll- Failed save vs. Spell against Sleep (rolled 7, needed 12+)". Spells that only do damage are reported too, e.g. "Skeleton- Failed save vs. Spell against Skull Trap (rolled 9, needed 17+)".

Like Report Immunities, this adds an invisible effect to every creature, which is saved with the game. Turning off every report that uses it removes it again as creatures are seen.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_ReportSaveRolls"] = "Report Save Rolls"

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_ReportSaveRolls_Description"] = [[
Reports every saving throw against a spell or item, made or failed, with the d20 roll, the bonuses added to it and the save it had to reach, e.g. "Gnoll- Saved vs. Spell against Sleep: rolled 15 -2 spell = 13, needed 13".

The bonuses: the spell's or item's own, a specialist wizard's +2 against its school, school bonuses, protections like Protection from Evil, and +4 for Improved Invisibility. A failed save reported here isn't reported again by "Report Failed Saves".

Uses the same invisible effect as "Report Immunities".
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_ReportDamage"] = "Report Damage"

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_ReportDamage_Description"] = [[
Reports the damage a spell, item or weapon did, by type, and how much the creature's resistance took off, e.g. "Minsc- Hit by Fireball: ~24 fire, 50% resisted -> 12" or "Minsc- Hit by Fireball: 9 fire (halved by save)".

The number after the arrow is the hit points lost; the one before it is worked back from it, (the engine doesn't keep its damage roll). A plain weapon hit is only reported when a resistance changed it.

Uses the same invisible effect as "Report Immunities".
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_ReportImmunities"] = "Report Immunities"

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_ReportImmunities_Description"] = [[
Reports why a spell did nothing to a creature, and what protects it, e.g. "Skeleton- Unaffected by Sleep: immune to sleep".

To see the effects the engine throws away, this adds an invisible effect to every creature, which is saved with the game. Turning this off, (and the other reports that use it), removes it again as creatures are seen.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_ReportIneffectiveWeapons"] = "Report Ineffective Weapons"

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_ReportIneffectiveWeapons_Description"] = [[
Reports why a weapon can't hurt a creature, e.g. "Minsc- Long Sword is ineffective against Werewolf: it requires a +1 weapon or better".
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_ReportThieving"] = "Report Thieving"

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_ReportThieving_Description"] = [[
Reports how picking a pocket, stealing from a store, setting a snare, picking or forcing a lock and disarming a trap went, with the chance it had, e.g. "Imoen- Stole Ring of Protection +1 from Guard (54% chance)", "Imoen- Failed to steal from the store (30% chance)", "Imoen- Set Snare failed (75% chance)" or "Imoen- Picked the lock (60% chance: 45 + d10 vs 50)".

An attempt the game refuses, (a hostile target, too heavy armor, an enemy in view, too many snares in the area), isn't reported: the game says why itself.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_PartyOnly"] = "Party Only"

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_PartyOnly_Description"] = [[
Only reports what happens when the party, (or its summons / allies), is on one end of it.

Turned off, the log also reports what creatures do to each other, including creatures the party can't see.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_RepeatDelay"] = "Repeat Delay"

uiStrings["ZJBattleSense_Options_TRANSLATION_CombatLog_RepeatDelay_Description"] = [[
The number of seconds, (game time), before an identical immunity or ineffective weapon line may be printed again. Keeps area spells that hit every round, and attacks that keep failing, from flooding the log.

The lowest value is 1.
]]

---------------
-- Item Info --
---------------

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_TabTitle"] = "Item Info"

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_Enable"] = "Enable Item Info Module"

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_Enable_Description"] = [[
The item popup opens, (see "Popup Key"), when hovering the cursor over an item in a store, a container, the quick loot bar, or the inventory screen, and displays the properties of that item.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_FontPoint"] = "Font Point"

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_FontPoint_Description"] = [[
The size of the text in the item popup.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_ShowFullDescription"] = "Show Full Description"

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_ShowFullDescription_Description"] = [[
Displays the whole description of the item, instead of only the part that lists its properties, (below "STATISTICS:").

Also adds the description to the popup of a quick item on the action bar, (a potion, a wand), which otherwise only lists what using it does.

A long description, (e.g. a scroll's spell), is cut off after about 700 characters, so the popup doesn't cover the item.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_ShowComparison"] = "Show Stat Changes"

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_ShowComparison_Description"] = [[
Displays how the stats of the selected character would change if they equipped the item, in place of what they have equipped now.

In a store this is the character whose portrait is selected, otherwise it is the first selected character.

The changes are what the items say they do while equipped. Not taken into account: bonuses that don't stack, and what a changed ability score does to other stats.

If the character can't use the item, the popup says so instead.

An item that isn't identified has no stat changes listed.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_ShowWeaponStats"] = "Include Weapon Stats"

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_ShowWeaponStats_Description"] = [[
For a weapon, also lists how its damage and speed factor compare with the weapon in hand. These, and the THAC0, include the character's strength bonus, (melee weapons, and ranged weapons that add it, like slings and thrown weapons), what the character's proficiency in the weapon adds, (or the penalty for not being proficient), and what its weapon style adds, (two-handed, sword and shield, single weapon or two weapons). The damage also includes the character's damage bonus. When the style changes, the armor class includes the style's armor class bonus.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_ShowLoreNeeded"] = "Show Lore Needed"

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_ShowLoreNeeded_Description"] = [[
For an item that isn't identified, displays the lore needed to identify it, and the party member with the most lore. The line is in the "Good Color" when that party member has enough lore, otherwise in the "Bad Color".
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_ShowInStores"] = "Show In Stores"

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_ShowInStores_Description"] = [[
Opens the popup when hovering an item in a store's lists.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_ShowInQuickLoot"] = "Show In Quick Loot Bar"

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_ShowInQuickLoot_Description"] = [[
Opens the popup when hovering an item in the quick loot bar.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_ShowInContainers"] = "Show In Containers"

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_ShowInContainers_Description"] = [[
Opens the popup when hovering an item in an opened container, or in the character's inventory beside it.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_ShowInInventory"] = "Show In Inventory"

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_ShowInInventory_Description"] = [[
Opens the popup when hovering an item on the inventory screen: in the backpack, on the ground, or worn.

An item the character is wearing, (or the weapon in hand), has no stat changes listed.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_ShowOnQuickItems"] = "Show On Quick Items"

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_ShowOnQuickItems_Description"] = [[
Opens a popup when hovering a quick item on the action bar, or an item in its Use Item list, (an equipped item with an ability of its own, a Nymph Cloak's Charm).

An item used on its owner, (a potion): what drinking it does to the selected character, its hit points, stats, and the effects it gains.

An item aimed at a creature, (a wand, a staff): the damage it does, (with the number of missiles), what it inflicts, and the saving throws. For a spell it casts: the caster level, what the spell does at that level, and for a spell cast at the user's own level, what it does at the higher caster levels.

What it does to the creature under the cursor, (its resistances and immunities), is Casting Info's, once a target is picked.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_ShowSpells"] = "Show Spells"

uiStrings["ZJBattleSense_Options_TRANSLATION_ItemInfo_ShowSpells_Description"] = [[
For an item with charges aimed at a creature, (a wand, a staff), adds what each ability does: its damage, (with the number of missiles), what it inflicts, and the saving throws. For a spell it casts: the caster level, what the spell does at that level, and for a spell cast at the user's own level, what it does at the higher caster levels.

For any other item that casts a spell, (a scroll, a weapon that casts on a hit), adds the caster level it casts the spell at and the saving throws the spell allows, with their bonus or penalty.

For a spell scroll, also lists each party member who casts that kind of spell: whether they know it, can learn it, (with their chance), from which class level they can, or why they never can.
]]

uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Unidentified"]        = "Not identified"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_LoreNeeded"]          = "Lore to identify: %d"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_LoreNeededPartyBest"] = "Lore to identify: %d (%s has %d)"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_IfEquipped"]          = "If %s equips this:"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_IfEquippedReplacing"] = "If %s equips this instead of %s:"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_NotUsable"]           = "Not usable by %s"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Container"]           = "Holds %d of %d items"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_ContainerNoLimit"]    = "Holds %d items, no limit"

uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_ArmorClass"]         = "Armor Class"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_ArmorClassCrushing"] = "Armor Class vs. crushing"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_ArmorClassMissile"]  = "Armor Class vs. missile"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_ArmorClassPiercing"] = "Armor Class vs. piercing"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_ArmorClassSlashing"] = "Armor Class vs. slashing"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_THAC0"]              = "THAC0"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_AttacksPerRound"]    = "Attacks per round"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_DamageBonus"]        = "Damage bonus"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_MaxHitPoints"]       = "Maximum Hit Points"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_STR"]                = "Strength"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_DEX"]                = "Dexterity"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_CON"]                = "Constitution"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_INT"]                = "Intelligence"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_WIS"]                = "Wisdom"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_CHR"]                = "Charisma"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_SaveDeath"]          = "Save vs. Death"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_SaveWands"]          = "Save vs. Wands"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_SavePoly"]           = "Save vs. Polymorph"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_SaveBreath"]         = "Save vs. Breath"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_SaveSpell"]          = "Save vs. Spell"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_ResistMagic"]        = "Magic resistance"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_ResistFire"]         = "Fire resistance"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_ResistCold"]         = "Cold resistance"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_ResistElectricity"]  = "Electricity resistance"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_ResistAcid"]         = "Acid resistance"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_ResistPoison"]       = "Poison resistance"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_ResistMagicDamage"]  = "Magic damage resistance"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_ResistMagicFire"]    = "Magical fire resistance"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_ResistMagicCold"]    = "Magical cold resistance"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_ResistSlashing"]     = "Slashing resistance"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_ResistCrushing"]     = "Crushing resistance"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_ResistPiercing"]     = "Piercing resistance"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_ResistMissile"]      = "Missile resistance"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_Luck"]               = "Luck"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_OpenLocks"]          = "Open Locks"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_FindTraps"]          = "Find Traps"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_PickPockets"]        = "Pick Pockets"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_MoveSilently"]       = "Move Silently"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_HideInShadows"]      = "Hide in Shadows"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Stat_HitPoints"]          = "Hit Points"

uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_IfUsed"]             = "If %s uses this:"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Lasts"]              = "Lasts %s"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Permanent"]          = "Permanent"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Turn"]               = "%d turn"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Turns"]              = "%d turns"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Round"]              = "%d round"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Rounds"]             = "%d rounds"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Seconds"]            = "%d seconds"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_AlreadyFull"]    = "already full"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_Damage"]         = "Takes %s damage"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_Excluded"]       = "No effect: the item %s"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_ImmuneTo"]       = "Immune to %s"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_ImmuneToLevels"] = "Immune to level %s spells"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_CurePoison"]     = "Cures poison"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_CureDisease"]    = "Cures disease"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_CureStun"]       = "Removes stun"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_CureHold"]       = "Removes hold"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_Death"]          = "Death"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_DispelMagic"]    = "Dispels magic on the user"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_Haste"]          = "Haste"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_Invisibility"]   = "Invisibility"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_Poison"]         = "Poisoned"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_Slow"]           = "Slowed"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_Infravision"]    = "Infravision"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_Blindness"]      = "Blinded"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_Feeblemind"]     = "Feebleminded"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_Intoxication"]   = "Intoxicated"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_Regeneration"]   = "Regeneration"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Use_FreeAction"]     = "Free action"

uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Weapon_Damage"]      = "Weapon damage"
uiStrings["ZJBattleSense_TRANSLATION_ItemInfo_Weapon_SpeedFactor"] = "Speed factor"

-----------------------------------------------
-- The party and a spell, (ZJSplPty.lua)     --
-- Shown by Spell Info and Item Info         --
-----------------------------------------------

uiStrings["ZJBattleSense_TRANSLATION_SpellParty_WizardSpell"]      = "Wizard spell, level %d"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_PriestSpell"]      = "Priest spell, level %d"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_CasterLevel"]      = "caster level %d"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_CasterLevelLine"]  = "Caster level %d"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_CastingTime"]      = "Casting time %d"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_Duration"]         = "Duration %s"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_Turn"]             = "%d turn"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_Turns"]            = "%d turns"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_Round"]            = "%d round"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_Rounds"]           = "%d rounds"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_Seconds"]          = "%d seconds"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_CasterSave"]       = "save vs. %s%s"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_School1"]          = "Abjuration"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_School2"]          = "Conjuration"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_School3"]          = "Divination"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_School4"]          = "Enchantment"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_School5"]          = "Illusion"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_School6"]          = "Evocation"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_School7"]          = "Necromancy"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_School8"]          = "Alteration"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_Knows"]            = "knows it"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_KnowsAsWizard"]    = "knows it as a wizard spell"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_KnowsAsPriest"]    = "knows it as a priest spell"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_UsableToday"]      = "%d/%d usable today"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_SlotsLeft"]        = "%d/%d level %d slots left"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_NotPrepared"]      = "not prepared"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_CanLearn"]         = "can learn it"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_CanLearnChance"]   = "can learn it, %d%%"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_LearnFromLevel"]   = "can learn it from %s level %d (now %d)"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_GetsFromLevel"]    = "gets it at %s level %d (now %d)"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_NoScrolls"]        = "picks spells when leveling up"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_OpposedSchool"]    = "never, opposed school"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_NotForClass"]      = "never, not a %s spell"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_NotForAlignment"]  = "never, not for their alignment"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_ClassMage"]        = "mage"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_ClassBard"]        = "bard"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_ClassSorcerer"]    = "sorcerer"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_ClassCleric"]      = "cleric"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_ClassPaladin"]     = "paladin"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_ClassDruid"]       = "druid"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_ClassRanger"]      = "ranger"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_ClassShaman"]      = "shaman"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_CastsAtLevel"]     = "Casts %s at caster level %d"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_CastsAtUserLevel"] = "Casts %s at the user's caster level"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_CastsAtLevelOf"]   = "Casts %s at %s's caster level, %d"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_AtCasterLevel"]    = "Caster level %d: %s"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_DamageAmount"]     = "%s %s damage"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_DamageAmountUntyped"] = "%s damage"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_Missiles"]         = "%d missiles, %s each"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_Inflicts"]         = "Inflicts %s"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_Save"]             = "Save vs. %s%s"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_SaveForHalf"]      = "Save vs. %s%s for half damage"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_HalfOnSave"]       = "%s, half on a save"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_AbilityNumber"]    = "Ability %d:"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_SaveSpell"]        = "Spell"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_SaveBreath"]       = "Breath"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_SaveDeath"]        = "Death"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_SaveWand"]         = "Wand"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_SavePolymorph"]    = "Polymorph"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_Party"]            = "Party"
uiStrings["ZJBattleSense_TRANSLATION_SpellParty_NoneInParty"]      = "No one in the party casts this kind of spell"

------------------
-- Ability Info --
------------------

uiStrings["ZJBattleSense_Options_TRANSLATION_AbilityInfo_TabTitle"] = "Ability Info"

uiStrings["ZJBattleSense_Options_TRANSLATION_AbilityInfo_Enable"] = "Enable Ability Info Module"

uiStrings["ZJBattleSense_Options_TRANSLATION_AbilityInfo_Enable_Description"] = [[
The popup opens, (see "Popup Key"), when hovering an ability on the abilities screen of character creation. It lists what the character's current score in that ability gives: to-hit and damage bonus, armor class, hit points per level, chance to learn spells, bonus priest spells, lore, store prices, ...

Values that only matter to some classes or races, (spells, thieving skills, the saving throw bonus dwarves, halflings and gnomes get from Constitution), are only listed for those. The popup follows the score as it is rerolled or changed.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_AbilityInfo_FontPoint"] = "Font Point"

uiStrings["ZJBattleSense_Options_TRANSLATION_AbilityInfo_FontPoint_Description"] = [[
The size of the text in the ability popup.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_AbilityInfo_BackgroundOpacity"] = "Background Opacity"

uiStrings["ZJBattleSense_Options_TRANSLATION_AbilityInfo_BackgroundOpacity_Description"] = [[
How solid the background of the ability popup is, in percent: 0 is see-through, 100 is fully solid.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_AbilityInfo_ShowNextScore"] = "Show Next Score"

uiStrings["ZJBattleSense_Options_TRANSLATION_AbilityInfo_ShowNextScore_Description"] = [[
Below what the current score gives, lists what one more point would change, e.g. "At 17: Damage bonus +0 -> +1", or "No change" if it changes nothing.

Exceptional strength, (18/xx), goes to 19.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_AbilityInfo_ShowPreviousScore"] = "Show Previous Score"

uiStrings["ZJBattleSense_Options_TRANSLATION_AbilityInfo_ShowPreviousScore_Description"] = [[
Below what the current score gives, lists what one point less would change, e.g. "At 15: Damage bonus +0 -> -1", or "No change" if it changes nothing.

Exceptional strength, (18/xx), goes to 17.
]]

uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_None"]      = "none"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_NextScore"] = "At %s:"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_NoChange"]  = "No change"

uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_ToHit"]             = "To-hit bonus"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_Damage"]            = "Damage bonus"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_WeightAllowance"]   = "Weight allowance"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_BendBars"]          = "Bend bars / lift gates"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_ArmorClass"]        = "Armor Class modifier"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_Missile"]           = "Missile to-hit bonus"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_PICK_POCKETS"]      = "Pick Pockets"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_OPEN_LOCKS"]        = "Open Locks"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_FIND_TRAPS"]        = "Find Traps"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_MOVE_SILENTLY"]     = "Move Silently"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_HIDE_IN_SHADOWS"]   = "Hide in Shadows"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_DETECT_ILLUSION"]   = "Detect Illusion"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_SET_TRAPS"]         = "Set Traps"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_HitPointsPerLevel"] = "Hit points per level"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_MinimumRoll"]       = "Lowest hit point roll"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_FatigueBonus"]      = "Hours before fatigue"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_Save_DEATH"]        = "Save vs. Death"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_Save_WANDS"]        = "Save vs. Wand"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_Save_POLY"]         = "Save vs. Polymorph"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_Save_BREATH"]       = "Save vs. Breath"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_Save_SPELL"]        = "Save vs. Spell"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_LearnSpell"]        = "Chance to learn spells"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_MaxSpellsPerLevel"] = "Spells known per level"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_Lore"]              = "Lore"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_BonusPriestSpells"] = "Bonus priest spells per level"
uiStrings["ZJBattleSense_TRANSLATION_AbilityInfo_Stat_StorePrices"]       = "Store prices"

----------------------
-- Proficiency Info --
----------------------

uiStrings["ZJBattleSense_Options_TRANSLATION_ProficiencyInfo_TabTitle"] = "Proficiency Info"

uiStrings["ZJBattleSense_Options_TRANSLATION_ProficiencyInfo_Enable"] = "Enable Proficiency Info Module"

uiStrings["ZJBattleSense_Options_TRANSLATION_ProficiencyInfo_Enable_Description"] = [[
The popup opens, (see "Popup Key"), when hovering a weapon proficiency or fighting style on the proficiencies screen, at character creation and level up. It shows what its points give now, (values of 0 are left out), and follows the points as they are changed.

For a weapon: the to-hit and damage bonus, the speed factor, and the extra attacks per round the points add at the character's level, (with no points: the class's penalty for using it). For a fighting style: its damage, to-hit, armor class, speed factor and critical hit bonuses.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ProficiencyInfo_FontPoint"] = "Font Point"

uiStrings["ZJBattleSense_Options_TRANSLATION_ProficiencyInfo_FontPoint_Description"] = [[
The size of the text in the proficiency popup.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ProficiencyInfo_BackgroundOpacity"] = "Background Opacity"

uiStrings["ZJBattleSense_Options_TRANSLATION_ProficiencyInfo_BackgroundOpacity_Description"] = [[
How solid the background of the proficiency popup is, in percent: 0 is see-through, 100 is fully solid.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ProficiencyInfo_ShowNextPoint"] = "Show Next Point"

uiStrings["ZJBattleSense_Options_TRANSLATION_ProficiencyInfo_ShowNextPoint_Description"] = [[
Below what the current points give, lists what one more point would change, e.g. "Next point: Damage bonus +2 -> +3", or "No change" if it changes nothing.

It is shown up to 5 points for weapons and 3 for fighting styles, (what the game's tables go up to). Your class may allow fewer.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ProficiencyInfo_ShowPreviousPoint"] = "Show Previous Point"

uiStrings["ZJBattleSense_Options_TRANSLATION_ProficiencyInfo_ShowPreviousPoint_Description"] = [[
Below what the current points give, lists what one point less would change, e.g. "One point less: Damage bonus +2 -> +1", or "No change" if it changes nothing.

It is only shown while the proficiency's minus button can be clicked, (points added on this screen).
]]

uiStrings["ZJBattleSense_TRANSLATION_ProficiencyInfo_Title"]   = "%s: %d points"
uiStrings["ZJBattleSense_TRANSLATION_ProficiencyInfo_NoBonus"] = "No bonuses or penalties"
uiStrings["ZJBattleSense_TRANSLATION_ProficiencyInfo_NextPoint"] = "Next point:"
uiStrings["ZJBattleSense_TRANSLATION_ProficiencyInfo_PreviousPoint"] = "One point less:"
uiStrings["ZJBattleSense_TRANSLATION_ProficiencyInfo_NoChange"]  = "No change"

uiStrings["ZJBattleSense_TRANSLATION_ProficiencyInfo_Stat_ToHit"]             = "To-hit bonus"
uiStrings["ZJBattleSense_TRANSLATION_ProficiencyInfo_Stat_Damage"]            = "Damage bonus"
uiStrings["ZJBattleSense_TRANSLATION_ProficiencyInfo_Stat_SpeedFactor"]       = "Speed factor"
uiStrings["ZJBattleSense_TRANSLATION_ProficiencyInfo_Stat_ExtraAttacks"]      = "Extra attacks per round"
uiStrings["ZJBattleSense_TRANSLATION_ProficiencyInfo_Stat_MainHandToHit"]     = "Main hand to-hit bonus"
uiStrings["ZJBattleSense_TRANSLATION_ProficiencyInfo_Stat_OffHandToHit"]      = "Off-hand to-hit bonus"
uiStrings["ZJBattleSense_TRANSLATION_ProficiencyInfo_Stat_MainHandDamage"]    = "Main hand damage bonus"
uiStrings["ZJBattleSense_TRANSLATION_ProficiencyInfo_Stat_OffHandDamage"]     = "Off-hand damage bonus"
uiStrings["ZJBattleSense_TRANSLATION_ProficiencyInfo_Stat_ArmorClass"]        = "Armor Class modifier"
uiStrings["ZJBattleSense_TRANSLATION_ProficiencyInfo_AgainstMissiles"]        = "(%s against missiles)"
uiStrings["ZJBattleSense_TRANSLATION_ProficiencyInfo_Stat_CriticalRange"]     = "Critical hit range"

--------------------
-- Container Info --
--------------------

uiStrings["ZJBattleSense_Options_TRANSLATION_ContainerColors_TabTitle"] = "Container Info"

uiStrings["ZJBattleSense_Options_TRANSLATION_ContainerColors_Enable"] = "Enable Container Info Module"

uiStrings["ZJBattleSense_Options_TRANSLATION_ContainerColors_Enable_Description"] = [[
Changes the color of a container's outline, (normally cyan): locked containers are outlined green when a selected character can pick or force the lock, red when not, and empty containers gray. A container that is both is colored as locked. The locked colors are the "Good Color" and "Bad Color" of the "Battle Sense Modules" tab, the empty color is in the "Battle Sense: Container Info" tab.

The green outline the game shows when a thieving, spell or item cursor can target the container is left alone.

-----------

This replaces the "Empty Container" module that comes with EEex. Battle Sense turns that module off by itself when the game starts, which takes effect from the next time the game is started.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ContainerColors_LockedColor"] = "Locked Containers"

uiStrings["ZJBattleSense_Options_TRANSLATION_ContainerColors_LockedColor_Description"] = [[
Outlines locked containers in the "Bad Color", (in the "Battle Sense Modules" tab). With "Show Pickable / Forceable" on, a locked container that a selected character can open gets the "Good Color" instead.

Off: locked containers keep the game's own cyan. A locked container that is also empty is colored as locked, unless this is off.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ContainerColors_ShowOpenable"] = "Show Pickable / Forceable"

uiStrings["ZJBattleSense_Options_TRANSLATION_ContainerColors_ShowOpenable_Description"] = [[
A locked container that a selected character has any chance to pick or force open, (as Lock Info works it out), is outlined in the "Good Color" instead of the "Bad Color".

Off: every locked container is in the "Bad Color".
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ContainerColors_EmptyColor"] = "Empty Containers"

uiStrings["ZJBattleSense_Options_TRANSLATION_ContainerColors_EmptyColor_Description"] = [[
The outline color of containers with nothing in them. Click to pick the next color, "None" leaves them the game's own cyan.
]]

uiStrings["ZJBattleSense_TRANSLATION_ContainerColors_None"] = "None"
uiStrings["ZJBattleSense_TRANSLATION_ContainerColors_Gray"] = "Gray"

---------------
-- Lock Info --
---------------

uiStrings["ZJBattleSense_Options_TRANSLATION_LockInfo_TabTitle"] = "Lock Info"

uiStrings["ZJBattleSense_Options_TRANSLATION_LockInfo_Enable"] = "Enable Lock Info Module"

uiStrings["ZJBattleSense_Options_TRANSLATION_LockInfo_Enable_Description"] = [[
The popup of a hovered locked container or door shows its lock difficulty, and each selected character's chance to pick the lock, (characters with Open Locks), and to force it, (from their strength's Bend Bars / Lift Gates). A trap that has been found, on a container, door or the floor, adds its difficulty and the chance to disarm it, (characters with Remove Traps). Traps that haven't been found are never mentioned.

Each try succeeds if the skill plus a d10 roll, (0 to 9, raised by Luck), is above the difficulty. A difficulty of 100 can never be picked, forced or disarmed.

A chance of 0% is in the "Bad Color", any other chance in the "Good Color", (both in the "Battle Sense Modules" tab).
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_LockInfo_FontPoint"] = "Font Point"

uiStrings["ZJBattleSense_Options_TRANSLATION_LockInfo_FontPoint_Description"] = [[
The size of the text in the lock popup.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_LockInfo_ShowPick"] = "Show Pick Chance"

uiStrings["ZJBattleSense_Options_TRANSLATION_LockInfo_ShowPick_Description"] = [[
Displays the chance to pick the lock, for each selected character with Open Locks.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_LockInfo_ShowForce"] = "Show Force Chance"

uiStrings["ZJBattleSense_Options_TRANSLATION_LockInfo_ShowForce_Description"] = [[
Displays the chance to force the lock open, (with Strength), for each selected character.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_LockInfo_ShowTraps"] = "Show Traps"

uiStrings["ZJBattleSense_Options_TRANSLATION_LockInfo_ShowTraps_Description"] = [[
Displays the difficulty of a trap you have found, on a container, a door or the floor, and the chance to disarm it for each selected character with Remove Traps.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_LockInfo_ShowTrapDamage"] = "Show Trap Effects"

uiStrings["ZJBattleSense_Options_TRANSLATION_LockInfo_ShowTrapDamage_Description"] = [[
With "Show Traps", displays what a trap you have found does when it is sprung: the damage, e.g. "Damage: 10D6 fire, half on save vs. Spell", and the spells that do no damage, e.g. "Effect: Web".

Both come from the spells the trap's script casts. A save that halves the damage says "half on save", one that prevents it says "none on save". A trap that casts no spell, (monsters that appear), shows neither.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_LockInfo_ShowSkill"] = "Show Skill"

uiStrings["ZJBattleSense_Options_TRANSLATION_LockInfo_ShowSkill_Description"] = [[
Displays the character's skill after each chance, so you can see how far off they are, e.g. "pick 40% (25 + d10)".
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_LockInfo_BestOnly"] = "Best Character Only"

uiStrings["ZJBattleSense_Options_TRANSLATION_LockInfo_BestOnly_Description"] = [[
Of the selected characters, displays only the one with the best chance to pick, the one with the best chance to force, and the one with the best chance to disarm, instead of every character.
]]

uiStrings["ZJBattleSense_TRANSLATION_LockInfo_Lock"]           = "Lock difficulty %d"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_LockImpossible"] = "Lock difficulty 100: can't be picked or forced"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_Trap"]           = "Trap difficulty %d"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_TrapImpossible"] = "Trap difficulty 100: can't be disarmed"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_Pick"]           = "pick %d%%"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_Force"]          = "force %d%%"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_Disarm"]         = "disarm %d%%"
-- The roll after a chance: the character's skill, plus a d10, (0 to 9), and Luck if it isn't 0
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_Roll"]           = "(%d + d10)"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_RollLuck"]       = "(%d + d10 %+d Luck)"

-- Below the trap difficulty: what springing the trap does, its damage effects separated by "; ", "Damage: 10D6 fire, half
-- on save vs. Spell; 1D6 piercing x2"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_TrapDamage"]  = "Damage: %s"
-- Below the damage: the names of the trap's spells that do no damage, separated by ", ", "Effect: Web"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_TrapEffect"]  = "Effect: %s"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_SaveHalf"]    = "half on save vs. %s"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_SaveNegates"] = "none on save vs. %s"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_SaveSpell"]     = "Spell"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_SaveBreath"]    = "Breath"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_SaveDeath"]     = "Death"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_SaveWand"]      = "Wand"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_SavePolymorph"] = "Polymorph"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_DamageCrushing"]    = "crushing"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_DamageAcid"]        = "acid"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_DamageCold"]        = "cold"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_DamageElectricity"] = "electricity"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_DamageFire"]        = "fire"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_DamagePiercing"]    = "piercing"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_DamagePoison"]      = "poison"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_DamageMagic"]       = "magic"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_DamageMissile"]     = "missile"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_DamageSlashing"]    = "slashing"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_DamageMagicFire"]   = "magic fire"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_DamageMagicCold"]   = "magic cold"
uiStrings["ZJBattleSense_TRANSLATION_LockInfo_DamageStunning"]    = "stunning"

-------------------
-- Thieving Info --
-------------------

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_TabTitle"] = "Thieving Info"

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_Enable"] = "Enable Thieving Info Module"

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_Enable_Description"] = [[
Shows the chances of the thieving skills before they are used:

Pick Pockets: hovering a creature with the thieving cursor shows each selected character's chance to steal from it, (a d100 below the thief's Pick Pockets minus the creature's), the slots their skill reaches, and the items they can take from those slots.

Set Snare: while a snare waits for its spot, the chance to set it, (a d100 below Set Traps, lowered by Luck).

Hide in Shadows: hovering the Stealth button shows the chance to hide in the dark and in bright daylight, (a d100 below the average of Move Silently and Hide in Shadows, halved in daylight).

Find Traps: hovering the Find Traps button shows the traps the skill finds, (no roll: a trap is found when the skill is at least its difficulty), and marks the ground it searches.

Steal: hovering a store's Steal button shows the chance to steal from it, (a d100 at or below Pick Pockets minus the store's difficulty).

Hiding and setting snares always fail while an enemy is in view.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_FontPoint"] = "Font Point"

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_FontPoint_Description"] = [[
The size of the text in the thieving popup.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_ShowPickPockets"] = "Show Pick Pockets"

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_ShowPickPockets_Description"] = [[
Opens the popup when hovering a creature with the thieving cursor, with each selected character's chance to pick its pockets.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_ShowSlots"] = "Show Reachable Slots"

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_ShowSlots_Description"] = [[
With Pick Pockets, displays the slots each thief's skill can steal from, e.g. "backpack, quick items, rings".
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_ShowItems"] = "Show Stealable Items"

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_ShowItems_Description"] = [[
With Pick Pockets, lists below each thief the items in the slots their skill reaches that can be stolen, e.g. "Potion of Healing x2".

Every theft rolls the thief's full chance, whichever item it takes, so the items have no chance of their own. Items the creature can't lose, (unstealable, not droppable, or the weapon in its hand), aren't listed. With none in reach, the theft fails with nothing to steal.

At most 8 items are listed per thief. Items are shown by the name the party knows them by.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_ShowSnare"] = "Show Set Snare"

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_ShowSnare_Description"] = [[
Opens the popup while a snare waits for its spot, with the chance to set it.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_ShowHide"] = "Show Hide in Shadows"

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_ShowHide_Description"] = [[
Opens the popup when hovering the Stealth button, with the chance to hide in the dark and in daylight.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_ShowFindTraps"] = "Show Find Traps"

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_ShowFindTraps_Description"] = [[
Opens the popup when hovering the Find Traps button, with the trap difficulty the skill finds.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_ShowFindTrapsArea"] = "Show Find Traps Area"

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_ShowFindTrapsArea_Description"] = [[
Hovering the Find Traps button marks the ground the search covers around the selected character, while the popup may show, (the "Popup Key" in the "Battle Sense Modules" tab).

Find traps searches within half the character's sight, every time it checks.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_FindTrapsAreaColor"] = "Find Traps Area Color"

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_FindTrapsAreaColor_Description"] = [[
The color of the find traps area, (see "Show Find Traps Area"). Click to pick the next color.

Pick the color of the "Modal Timer", (Timer), to match it.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_ShowSteal"] = "Show Steal"

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_ShowSteal_Description"] = [[
Opens the popup when hovering a store's Steal button, with the chance to steal from that store.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_ColorChances"] = "Color Chances"

uiStrings["ZJBattleSense_Options_TRANSLATION_ThievingInfo_ColorChances_Description"] = [[
Colors the chances: a chance where one failure costs something, (pick pockets, steal, set snare), is in the "Bad Color" up to 50%, and from there blends into the "Good Color" at 100%. Hiding can be tried again, so any chance above 0% is in the "Good Color". Off, the chances are in the popup's normal text color.
]]

uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_PickPocketsOn"]         = "Pick Pockets on %s"
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_PickPocketsImpossible"] = "%s can't be robbed"
-- The skills after the chance: the thief's Pick Pockets, and the creature's if it has any
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_PickPocketsRoll"]       = "(%d)"
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_PickPocketsRollTarget"] = "(%d - %d)"
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_PickPocketsSlots"]      = "reaches %s"
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_PickPocketsHostile"]    = "A failure turns %s hostile"
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_PickPocketsNoItems"]    = "Nothing in reach to steal"
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_PickPocketsMoreItems"]  = "and %d more"
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_SlotsBackpack"]         = "backpack"
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_SlotsQuickItems"]       = "quick items"
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_SlotsRings"]            = "rings"
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_SlotsWorn"]             = "amulet, belt, cloak, gloves"
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_SlotsWeapons"]          = "weapons"

uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_SetTrapsRoll"]          = "(Set Traps %d)"
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_SetTrapsRollLuck"]      = "(Set Traps %d, %+d Luck)"
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_SnareHurts"]            = "A failure can hurt %s"
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_SnareEnemyInView"]      = "An enemy is in view: it will fail"

-- Name, the chance in the dark, the chance in bright daylight
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_Hide"]                  = "%s hides: %s in the dark, %s in daylight"
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_HideRoll"]              = "(Move Silently %d + Hide in Shadows %d) / 2"
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_HideRollLuck"]          = "(Move Silently %d + Hide in Shadows %d) / 2, %+d Luck"
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_HideEnemyInView"]       = "An enemy is in view: hiding fails"

uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_Steal"]                 = "Steal: store difficulty %d"
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_StealImpossible"]       = "Store difficulty 100: can't be robbed"
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_StealHostile"]          = "A failure turns the owner hostile"

-- Name, the skill, the highest difficulty it finds
uiStrings["ZJBattleSense_TRANSLATION_ThievingInfo_FindTraps"]             = "%s: Find Traps %d, finds traps of difficulty %d or less"

----------------------
-- Turn Undead Info --
----------------------

uiStrings["ZJBattleSense_Options_TRANSLATION_TurnUndeadInfo_TabTitle"] = "Turn Undead Info"

uiStrings["ZJBattleSense_Options_TRANSLATION_TurnUndeadInfo_Enable"] = "Enable Turn Undead Info Module"

uiStrings["ZJBattleSense_Options_TRANSLATION_TurnUndeadInfo_Enable_Description"] = [[
Hovering the Turn Undead button of the action bar opens the popup with the party members who can turn undead, highest turning level first, and what the character whose button it is would do to each undead it can reach. It also marks the ground turn undead covers around that character.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_TurnUndeadInfo_FontPoint"] = "Font Point"

uiStrings["ZJBattleSense_Options_TRANSLATION_TurnUndeadInfo_FontPoint_Description"] = [[
The size of the popup's text.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_TurnUndeadInfo_ShowPopup"] = "Show Popup"

uiStrings["ZJBattleSense_Options_TRANSLATION_TurnUndeadInfo_ShowPopup_Description"] = [[
Hovering the Turn Undead button of the action bar shows the party members who can turn undead, highest turning level first, and what the character whose button it is would do to the undead it can reach.

The turning level is the one the game uses: a cleric's level, or a paladin's level - 2, plus what items and spells add or take off, (shown after the class level, e.g. "cleric 6, +1"). Below level 1 the button can't be used yet.

Turn undead tries every undead within half the character's sight that the character can see. Each try rolls 0 - 3 on top of the undead's level: a turning level at least that high turns it, 5 more destroys it, (an evil character takes control of it instead). The chances are for each try.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_TurnUndeadInfo_ShowArea"] = "Show Turn Undead Area"

uiStrings["ZJBattleSense_Options_TRANSLATION_TurnUndeadInfo_ShowArea_Description"] = [[
Hovering the Turn Undead button marks the ground turn undead covers around the selected character, while the popup may show, (the "Popup Key" in the "Battle Sense Modules" tab).

That is half the character's sight; only the undead the character can see are tried.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_TurnUndeadInfo_AreaColor"] = "Turn Undead Area Color"

uiStrings["ZJBattleSense_Options_TRANSLATION_TurnUndeadInfo_AreaColor_Description"] = [[
The color of the turn undead area, (see "Show Turn Undead Area"). Click to pick the next color.

Pick the color of the "Modal Timer", (Timer), to match it.
]]

uiStrings["ZJBattleSense_TRANSLATION_TurnUndeadInfo_Title"]       = "Turn Undead"
uiStrings["ZJBattleSense_TRANSLATION_TurnUndeadInfo_Member"]      = "%s: level %d (%s)"   -- "Branwen: level 7 (cleric 6, +1)"
uiStrings["ZJBattleSense_TRANSLATION_TurnUndeadInfo_Owner"]       = "> %s"                -- The character whose button it is
uiStrings["ZJBattleSense_TRANSLATION_TurnUndeadInfo_Cleric"]      = "cleric %d"
uiStrings["ZJBattleSense_TRANSLATION_TurnUndeadInfo_Paladin"]     = "paladin %d"
uiStrings["ZJBattleSense_TRANSLATION_TurnUndeadInfo_NotYet"]      = "can't turn yet"
uiStrings["ZJBattleSense_TRANSLATION_TurnUndeadInfo_UndeadTitle"] = "Undead in reach of %s:"
uiStrings["ZJBattleSense_TRANSLATION_TurnUndeadInfo_NoUndead"]    = "No undead in reach of %s"
uiStrings["ZJBattleSense_TRANSLATION_TurnUndeadInfo_Undead"]      = "%s (level %d): %s"   -- "Skeleton (level 3): turned 75%, destroyed 25%"
uiStrings["ZJBattleSense_TRANSLATION_TurnUndeadInfo_Turned"]      = "turned %d%%"
uiStrings["ZJBattleSense_TRANSLATION_TurnUndeadInfo_Destroyed"]   = "destroyed %d%%"
uiStrings["ZJBattleSense_TRANSLATION_TurnUndeadInfo_Controlled"]  = "controlled %d%%"
uiStrings["ZJBattleSense_TRANSLATION_TurnUndeadInfo_Fails"]       = "fails %d%%"
uiStrings["ZJBattleSense_TRANSLATION_TurnUndeadInfo_TooStrong"]   = "too strong to turn"
uiStrings["ZJBattleSense_TRANSLATION_TurnUndeadInfo_Immune"]      = "cannot be turned"
uiStrings["ZJBattleSense_TRANSLATION_TurnUndeadInfo_More"]        = "... and %d more"
uiStrings["ZJBattleSense_TRANSLATION_TurnUndeadInfo_EachTry"]     = "Chances for each try"

-------------------
-- Overhead Info --
-------------------

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_TabTitle"] = "Overhead Info"

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_Enable"] = "Enable Overhead Info Module"

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_Enable_Description"] = [[
Shows what creatures are doing above their heads: the icon and name of the spell a creature is casting, or of the item it is using, and the damage it takes, its attackers' misses and weapons that can't hurt it, rising from above its head.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_ShowCastIcons"] = "Show Cast Icons"

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_ShowCastIcons_Description"] = [[
A creature that has begun casting a spell, or using an item such as a wand or a scroll, shows the icon of that spell or item above its head until it is released.

A spell a creature queued doesn't show until the round it is cast in begins, and a caster walking into range of its target doesn't show until it stops.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_ShowAllies"] = "Show For Party and Allies"

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_ShowAllies_Description"] = [[
Show the icons and floating texts of the party, its allies and its summons.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_ShowEnemies"] = "Show For Enemies and Neutrals"

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_ShowEnemies_Description"] = [[
Show the icons and floating texts of every other creature the party can see.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_IconSize"] = "Icon Size"

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_IconSize_Description"] = [[
The size of the icons, in pixels of the user interface, (8 - 99).
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_ShowNames"] = "Show Spell Names"

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_ShowNames_Description"] = [[
Show the name of the spell or item beside its icon, on a dark band. The icon and its name are centered over the creature together.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_FontPoint"] = "Font Point"

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_FontPoint_Description"] = [[
The size of the spell names' text.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_ShowDamage"] = "Show Hit Points"

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_ShowDamage_Description"] = [[
The hit points a creature loses rise from above its head in the "Bad Color", and the hit points it gains, (healing, regeneration), as "+N" in the "Good Color". Both colors are set in the Modules tab. A critical hit shows "Critical" above the hit points it takes, also in the "Bad Color".

Damage that lands at the same moment, (two hits in the same instant, a weapon and its fire damage), shows as one number. A killing blow shows "Death": hit points stop at 0, so the damage past them isn't known.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_ShowMisses"] = "Show Misses"

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_ShowMisses_Description"] = [[
"Miss" rises from above a creature when an attack on it misses, in the mix of the "Bad Color" and the "Good Color".

The game doesn't report a miss, so it is worked out: an attacker's round makes its attack rolls at known moments, and an attack roll that isn't followed by a hit is a miss. A creature that stops attacking or walks off right as its roll comes up can show a miss that wasn't made.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_ShowIneffective"] = "Show Ineffective"

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_ShowIneffective_Description"] = [[
"Ineffective" rises from above a creature when a weapon hits it that can't hurt it, (it needs a better enchantment, or the creature is immune to that kind of weapon), in the mix of the "Bad Color" and the "Good Color".
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_ShowStatuses"] = "Show Statuses"

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_ShowStatuses_Description"] = [[
A status a creature gets floats its name above its head, above the hit points: a harmful one, (held, slowed, poisoned, ...), in the "Bad Color", a helpful one, (hasted, blessed, protection from evil, ...), in the "Good Color". Several at once stack upwards.

These are the statuses that show a portrait icon.
]]

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_DamagePoint"] = "Damage Font Point"

uiStrings["ZJBattleSense_Options_TRANSLATION_OverheadInfo_DamagePoint_Description"] = [[
The size of the floating texts: hit points, misses, ineffective hits and statuses.
]]

uiStrings["ZJBattleSense_TRANSLATION_OverheadInfo_Miss"]        = "Miss"
uiStrings["ZJBattleSense_TRANSLATION_OverheadInfo_Death"]       = "Death"
uiStrings["ZJBattleSense_TRANSLATION_OverheadInfo_Critical"]    = "Critical"
uiStrings["ZJBattleSense_TRANSLATION_OverheadInfo_Ineffective"] = "Ineffective"
