# CTO Melee Counterattack

Melee counterattack mod for Cyberpunk 2077 (v1.6.0). Timed block vs an enemy's fist / Gorilla Arms attack -> parry + cross; hold Block -> counter takedown. Third person.

This module comes with a mod menu that offers users to calibrate their counter defense
experience ranging from perfect block distance to preference on enemy health
percentages to trigger stun or incapacitation. This module also overhauls the melee
combat perfect block functionality (where the user times the block right before the
enemy’s melee attack hits V).

## Event Triggers
This module has 2 event triggers to activate.

1.	Counterattack: When the player taps the assigned melee block button to perfect block the enemy.\
  	Note: Users can configure the stun effect in the menu.

2.	Counter Takedown: When the player holds the assigned holds the melee in the perfect block timing.\
	Note: Users can configure the preferred enemy health percentage to trigger the effect.


Trigger Loop and Stances

During the Event Trigger, V pulls the enemy into a counterattack or counter takedown animations. The animations are also selected based on the stances that the player selects to be active in the mod settings (see Figure 1). Once an animation plays, V and the enemy goes through an animated loop and the enemy is either staggered, stunned, or incapacitated based on player action.




## Download

**Requires:** Complete Third Person Overhaul (CTO) and Codeware.

[**Download the mod (ZIP)**](https://github.com/TheBigWillie/CTO-Counterattacks/archive/refs/heads/main.zip)

## Install

Copy the `archive`, `bin`, `r6` and `red4ext` folders from the ZIP into your Cyberpunk 2077 game folder, or install the ZIP as a mod in Mod Organizer 2.

## Changelog

Every new version of the mod is logged here. Entries are grouped as **Added**, **Changed**, **Fixed** and **Removed**.

### 1.6.0 (current)
- **Added:** Timed block against an enemy's fist / Gorilla Arms attack triggers a parry followed by a cross counter.
- **Added:** Hold Block to perform a counter takedown.
- **Added:** `melee_counter` and `melee_counter_boxing` CTO profiles (male and female), third person.
- **Added:** CET settings (`init.lua`) and CTOCounterattacks redscripts.

Earlier versions were not logged.
