# CTPO Melee Counterattacks (v1.11.0)

Melee counterattack mod for Cyberpunk 2077 (v1.11.0). Timed block vs an enemy's fist / Gorilla Arms attack -> a cross, hook, overhand or Karate high kick counter; hold Block -> counter takedown. Third person.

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




Trigger Loop

During the Event Trigger, V pulls the enemy into a counterattack or counter takedown animations. The animations are also selected based on the stances that the player selects to be active in the mod settings (see Figure 1). Once an animation plays, V and the enemy goes through an animated loop and the enemy is either staggered, stunned, or incapacitated based on player action.





## Download

**Latest (1.11.0):** [CTPO-Melee-Counterattacks-1.11.0.zip](https://github.com/TheBigWillie/CTO-Counterattacks/releases/download/v1.11.0/CTPO-Melee-Counterattacks-1.11.0.zip)

**All releases:** [Releases page](https://github.com/TheBigWillie/CTO-Counterattacks/releases)

| Version | Download |
|---|---|
| 1.11.0 | [CTPO-Melee-Counterattacks-1.11.0.zip](https://github.com/TheBigWillie/CTO-Counterattacks/releases/download/v1.11.0/CTPO-Melee-Counterattacks-1.11.0.zip) |
| 1.10.1 | [Melee-Counterattack-1.10.1.zip](https://github.com/TheBigWillie/CTO-Counterattacks/releases/download/v1.10.1/Melee-Counterattack-1.10.1.zip) |
| 1.10.0 | [Melee-Counterattack-1.10.0.zip](https://github.com/TheBigWillie/CTO-Counterattacks/releases/download/v1.10.0/Melee-Counterattack-1.10.0.zip) |
| 1.9.0 | [Melee-Counterattack-1.9.0.zip](https://github.com/TheBigWillie/CTO-Counterattacks/releases/download/v1.9.0/Melee-Counterattack-1.9.0.zip) |
| 1.8.0 | [Melee-Counterattack-1.8.0.zip](https://github.com/TheBigWillie/CTO-Counterattacks/releases/download/v1.8.0/Melee-Counterattack-1.8.0.zip) |
| 1.7.0 | [Melee-Counterattack-1.7.0.zip](https://github.com/TheBigWillie/CTO-Counterattacks/releases/download/v1.7.0/Melee-Counterattack-1.7.0.zip) |

**Requires:** Complete Third Person Overhaul (CTO) and Codeware.

**Note:** this mod's `melee_counter` packs may show up under Community animations in CTO's menu. Leave them unpicked; the mod uses them by itself.



## Install

Copy the `archive`, `bin`, `r6` and `red4ext` folders from the ZIP into your Cyberpunk 2077 game folder, or install the ZIP as a mod in Mod Organizer 2.

## Changelog

Every new version of the mod is logged here. Entries are grouped as **Added**, **Changed**, **Fixed** and **Removed**.

### 1.11.0 (current)
- **Added:** Judo counter takedown (hold Block with the Judo style): V throws the enemy over the hip and breaks his arm with an armbar. For female and male V. Off by default; switch it on in Mod Settings.
- **Added:** The Judo takedown works against both of the enemy's punches and all five NPC body sizes, on flat ground and slopes, with a pain face, voices and landing sounds.
- **Changed:** The mod is now called CTPO Melee Counterattacks. Its Mod Settings page and CET window are called CTPO Counter Melee. Updating keeps the same files and folders.

### 1.10.1
- **Fixed:** With CTPO Redux 1.4, boxing and Default counters no longer look stiff: Redux's own weight, footwork and arm limits are held off while a counter plays, then put back.
- **Fixed:** Boxing and Default counters now play even when CTO's "Mix styles per move" is set to its own fists. Your menu choice is kept.
- **Fixed:** CTPO Redux could cut a counter short, or treat it as a thrown knife.

### 1.10.0
- **Added:** Karate style, a counter for a timed block: V shoves the enemy back with both palms and lands a jumping high kick to the head. For female and male V.
- **Added:** The kick works against both of the enemy's punches and all five NPC body sizes, on flat ground and slopes, with sound and blood.
- **Added:** The enemy stays in the fight after the kick: staggered, or stunned at or below the health set in Mod Settings.

### 1.9.0
- **Added:** Boxing counter takedown (hold Block with the Boxing style): V works the enemy over with a jab, cross, body shot, uppercut and hook, then puts them down, with sound and blood. For female and male V.
- **Added:** The boxing takedown works against all five NPC body sizes (average man, big, fat, massive and woman).
- **Changed:** Any body without a boxing takedown clip falls back to the double leg takedown, which is unchanged.

### 1.8.0
- **Added:** Overhand counter for male V.
- **Added:** Mirrored overhand against an enemy's left punch, for female and male V.

### 1.7.0
- **Added:** Overhand counter against an enemy's right punch (female V only): V leans back out of it, steps in and throws a right overhand that cuts down and across.
- **Added:** `melee_counter_overhand` CTO profile.
- **Changed:** Boxing counters are now picked at random between the cross, the hook and the overhand, never the same twice in a row.

### 1.6.0
- **Added:** Timed block against an enemy's fist / Gorilla Arms attack triggers a parry followed by a cross counter.
- **Added:** Hold Block to perform a counter takedown.
- **Added:** `melee_counter` and `melee_counter_boxing` CTO profiles (male and female), third person.
- **Added:** CET settings (`init.lua`) and CTOCounterattacks redscripts.

Earlier versions were not logged.
