-- Melee Counterattack (CET module; needs Complete Third-person Overhaul).
--
-- When an enemy throws a fist or Gorilla Arms attack at V, V (fists or Gorilla Arms, third person) makes a timed
-- block and the game starts its counter (MeleeDeflectAttack):
--   1. the hand he attacked with is read at the instant his hit lands (his hand nearest the hit point; near-tie: the
--      hand further forward; still a tie: version A)
--   2. CTO's own reaction to the counter (its attack clip and its pull of V) is held off, CTO is switched to this
--      mod's animation profile for the length of the move, and the counter clip plays:
--        his right hand -> A: V parries with the left arm and throws a right cross   (CTO slot Unarmed/Sprint, 412)
--        his left hand  -> B: V parries with the right arm and throws a left cross   (CTO slot Unarmed/Jump, 417)
--   3. he is pulled in front of V (his reaction to the hit is the game's own, when the fist lands)
--   4. his reaction is the game's own hit reaction on the frame V's fist lands: stagger, or (1.4.0) a stun if his health
--      will be 50% or below after the cross (set at the counter's start); his guard is open for 4 s after it;
--      when V's move is over CTO's profile pick is put back
-- In first person, with another weapon, or against an armed attack the game plays as normal.
-- Log: MeleeCounterattack.log in this mod's folder (MO2: overwrite\bin\x64\plugins\cyber_engine_tweaks\mods\...).

local CFG = {
  profileId   = "melee_counter",   -- the animation profile this mod ships (red4ext\...\profiles\melee_counter)
  -- 1.4.7 (user, video 2026-12-12: show the wind-up, breath and cock back; the fist coming back): the move is no longer
  -- squeezed into the game's 0.72 s. CTO warps a pack strike only up to its hit marker, then plays it at its own speed:
  -- the marker (pack hit=30 / 33) sits at the end of the parry, so the whole wind-up, the cross and the way home play at
  -- real speed, and the GAME's damage is moved to the fist (attackEffectDelay, below). Strike speed (katana_rate) is
  -- set to 1 for the move and put back after it (CTO's own slider changed it under us: the fist and the damage drifted)
  codeA       = 405,               -- CTO unarmed Attack5 slot: version A
  codeB       = 406,               -- CTO unarmed Power1 slot:  version B, mirrored
  -- 1.5.0 (user: the whole counter at the base game's timing). Measured: the game's own counter lands at 0.73 s (25
  -- counters, damage logged 0.74-0.76) and ends at 1.56 s (1.0 s + the 0.556 s its slow motion costs). The clip itself
  -- is cut to that: fist at frame 33, 71 frames at 45 fps; the markers sit where CTO plays them (no squeeze)
  -- 1.5.2 (user: significantly more frames, at the base game's speed): twice the frames at twice the rate: fist at frame 66,
  -- 141 frames at 90 fps, 1.56 s. That runs past CTO's own clip (60 frames) at 0.67 s, BEFORE the fist, and from there CTO
  -- cuts a full-length strike that moves over 1 m/s: the module sets melee_full_cut 0 (never) for the move
  -- (1.5.3: the pack's own line did not take: it read 1 in all 6 tests, and CTO cut the first counter 0.56 s in)
  rate        = 3.0,               -- CTO's katana_rate while the counter plays (its highest)
  -- CTPO Redux 1.4's layers over fist strikes, off during a counter (male_own_legs stays: it sets his standing height)
  ctoLayers   = { "fists_drive", "strike_feet", "strike_arms", "katana_elbows", "strike_elbow", "male_elbow_hinge", "arm_hinge",
                  "arms_off_body", "male_arm_clear" },
  markA       = { 23, 23 },        -- version A: the pack's marker frame, the CTO frame it lands on (the pack's report)
  markB       = { 26, 26 },        -- version B
  clipHit     = 82,                -- the clip frame V's fist lands on
  clipFps     = 30,
  -- 1.4.9, measured (VMotion.log 2026-12-12): the game's counter plays a slow motion (x0.1 for 0.3 s + ease out) that
  -- costs its own clock 0.43 s by 0.30 s in and 0.556 s in all: at a late fist the damage came 0.17 s after it. And it
  -- threw CTO's clip up to 0.10 s ahead (V's logged pose matched to the clip: frame 31.4 where 27.7 was due). So our
  -- counter plays without it: the state, V's clip and this module then run on one clock
  noSlowMo    = true,
  hitLead     = 0.04,              -- s: the game's attack is released this long before the fist (its hit reaches him 0.02-0.04 s later)
  timingRecs  = { "Items.Base_Fists_inline20", "Items.StrongArms_inline38", "FistsAttacks.FistsDeflectAttack", "StrongArmsAttacks.FistsDeflectAttack" },
  afterHit    = 0.49,              -- s after the hit a new attack / block may cut the move: the base game's (1.36 s in)
  -- 1.5.4 (user: frames for his fist colliding with her arm; the weave trimmed, frames back into the stance): 16 frames more
  -- in the parry (the fist 0.91 s in; the damage, stagger and stun go with it), 32 more on the way home: 2.36 s in all. She
  -- can act again at the base game's 1.36 s; an attack, a block or walking ends it earlier
  endAfter    = 1.0,
  goSpeed     = 0.8,               -- m/s of her own: she is being walked
  hitWait     = 0.15,              -- no damage from V this long after the fist should have landed: the finisher anyway
  -- 1.2.1: the counter opens his guard: from the counter's damage, for this long, he cannot block (CanBlock and
  -- IsBlocking held at 0 on him), so V's own punches land. Fist fighters block every light punch otherwise.
  openTime    = 3.0,               -- 1.4.8: 3 s (was 2): her weave home takes 1.2 s of it
  -- 1.3.0 (test video 14:03, 0:13): CTO turned V's body toward the camera mid-counter. While the move plays she is
  -- held facing him: CTO's own hold flag (its state.vmHoldAt, the one CTO Motion uses in cover: no turn toward the
  -- camera or the keys) is stamped each frame, and her yaw is eased onto him (faceTau s) if anything turns her off
  faceTau     = 0.06,
  faceMinDeg  = 1.5,
  -- 1.5.0, measured (12:22 log): placing HIM does nothing in this game (he began a counter 1.59 m away and was never
  -- nearer, with the module "pulling" him to 0.97 m each frame; her own placement works). So SHE is placed, on live
  -- distances: his fist is on her elbow at the contact, and she steps in to hitGap from him for the cross.
  -- His punch lands as the counter starts: his time all but stops there (hangRate) until the clip's impact is over
  contact     = 8,                 -- clip frame his fist meets her elbow (0.09 s in)
  hang        = 28,                -- clip frames it hangs there (0.31 s)
  hangRate    = 0.05,
  press       = 0.03,              -- 1.5.4: m she goes into his fist as it lands, while the clip drives her arm back (he cannot be moved)
  fistLen     = 0.175,             -- his hand's slot (the wrist) to her elbow joint: his knuckles on the skin
  -- 1.0.1 (user: keep the two V's apart): everything that depends on V's body, one set each. female = exactly 1.0.0's values;
  -- only the set of the V being played is ever read. The clips are apart too: melee.* is hers, melee_male.* is his.
  -- male, measured on his own rig (man_base) in the built pack: his elbow is 2 cm further out, 5 cm wider and 2 cm lower at
  -- the contact, and his longer arm puts the fist 2 cm further (his own clip, aimed 6 cm higher): he stands 2 cm further off
  female      = { name = "female", elbow = { 0.42, 0.13, 1.23 }, hitGap = 0.80 },
  male        = { name = "male",   elbow = { 0.44, 0.18, 1.21 }, hitGap = 0.82 },
  backOff     = 2.0,               -- m/s she steps back when he comes into her space
  contactFwd  = { -0.45, 0.60 },   -- m she may be moved back / in for it, and to a side
  contactSide = 0.30,
  stepMax     = 0.90,              -- m more than the clip's own travel she may step in (or 0.35 less)
  -- 1.4.8 (user: the longer wind-up must not give him time for another punch; his next one comes after the stun): from
  -- the parry he cannot start an attack (his own CanUseRightHand / CanUseLeftHand flags held at 0: every melee attack
  -- of the game's AI asks for them). The lock ends when his stagger and stun are over and V is
  -- back in her stance, whichever is last; never later than lockMax s after the hit
  -- 1.4.9: the reel is gone (the Parry effect plays a stun on him: he bent over 0.8 s BEFORE her punch). Instead his own
  -- time runs slow from her glove until her fist: his knocked-off punch hangs there, no next punch of a combo comes
  -- out, and he is upright for the cross
  holdFrom    = 0.48,              -- s: his punch has swung off her elbow (free from the hang's end, 0.40 s): slow from here
  holdRate    = 0.25,              -- his speed until the fist
  reactWait   = 0.07,              -- s after the damage: no stagger of his own by then -> the game's forced stagger
  lockMax     = 6.0,
  lockAfter   = 0.15,              -- s more after his reaction
  minGap      = 0.75,              -- metres: V's centre to his, at least
  slope       = 0.35,              -- ground may rise / fall this much per metre of her travel
  -- 1.3.1: CTO scales a pack strike's travel by the last target gap it measured: stale here (its pull is held off for the
  -- counter), x0.35 / x0.52 in the test, so her feet stepped further than her body moved (skating). Her travel is topped
  -- up to the clip's own (travel: m forward of her hips per clip frame, from counter_cross.glb) along the line to him.
  -- 1.4.8: and m to her LEFT of the line (the pack keeps no sideways hip shift: without this her feet would slide under the
  -- bob and weave); version B is the mirror
  -- 1.3.1: his blocked heavy punch counted as a hit on V, so CTO played its heavy flinch on her over the counter (she
  -- folded at the waist, arms thrown back). Cut short (CTO's own call, the one a dodge uses) for flinchCut s
  flinchCut   = 0.50,
  maxPull     = 2.5,               -- the "Counter distance" setting, for both V's: further than this: no counter (the game's own plays)
  maxPullTop  = 4.5,               -- 1.5.0 (user): the setting's highest value
  -- 1.5.0: stepMax reaches him from 2.5 m at most. A counter that STARTS further off gets a longer step in, so the fist
  -- still meets him; up to nearPull nothing differs from 1.0.1
  nearPull    = 2.5,
  stepMaxFar  = 3.10,
  hitAge      = 0.35,              -- his hit must have landed this recently before the counter starts
  tieMargin   = 0.15,              -- metres: closer than this counts as a tie between his hands
  healthSplit = 50,                -- percent: above -> stagger, at or below -> stunned on his feet (1.4.0; was knockdown)
  -- 1.2.2: his reaction is the game's own hit reaction to the counter's damage, on the frame it lands (no idle frame):
  -- at the counter's start the counter attacks' hitReactionSeverity is set from his health predicted after the cross
  -- (now minus the drop the last counter made), and put back when the move is over. The 1.2.0 NPCForceStagger, put on
  -- him 0.06 s after the damage, cut the game's stagger short and left him standing idle: it is no longer applied.
  sevStagger  = 2,                 -- the counter's own value (stagger)
  sevKnock    = 4,                 -- knockdown (no longer used: see stun)
  -- 1.4.0 (user, 2026-12-11): at or below healthSplit he is STUNNED on his feet, not knocked down: the stun of the
  -- user's test video 16:33 (0:17): Iron Fists' Concussion (BaseStatusEffect.Stun, 1 s) on a hit of stagger strength.
  -- The counter's own hit reaction stays at stagger strength (sevStun) so the game does not knock him down
  sevStun     = 2,
  stun        = { "FistsPerkTree.Concussion", "BaseStatusEffect.Stun" },   -- first one the game has
  dropEst     = 13,                -- percent of his health a counter takes, until one has been measured
  attackRecs  = { "FistsAttacks.FistsDeflectAttack", "StrongArmsAttacks.FistsDeflectAttack" },
  staggerEffect = false,           -- true: also put NPCForceStagger on him at the damage (1.2.0 behaviour)
  stagger     = "BaseStatusEffect.NPCForceStagger",
  knockdown   = "BaseStatusEffect.Knockdown",
  -- 1.6.0: the counter takedown. Times in s; the pair's own clock starts with its first frame
  tdOn        = true,
  tdHold      = 0.40,              -- Block held this long after its press: the takedown, also when it is let go right after; let go before: the cross (test 1: taps 0.15-0.33 s)
  tdPressAge  = 0.60,              -- a press older than this before the counter is not this block's
  tdPressEst  = 0.14,              -- press not seen: it was about this long before the counter (measured 0.07-0.21)
  tdWait      = 0.40,
  tdHealth    = 100,               -- percent: the setting (applySettings)
  tdLen       = 183 / 30,
  tdDown      = 1.1,               -- his back is on the floor: from here he is out even if it is cut short
  tdKo        = 5.77,             -- V is off him
  tdKill      = 4.767,              -- the last punch: the killcam's impact
  tdCamLow    = 0.50,              -- the killcam goes this much lower while they are on the floor
  tdCamUp     = 5.07,               -- and up again with V from here
  tdCamMin    = -12, tdCamMax = 65, -- degrees: how low and how high the player can turn it
  tdCamMix    = 0.85,              -- CTO's "Cinematic mix" during the takedown, if the player's own is lower (zoom, tilt and impact only start above 0.5); put back after it
  tdBeats     = { { 0.40, 1.6, 1.0 }, { 1.033, 2.6, 1.5 }, { 2.133, 1.0, 0.7 }, { 2.567, 1.4, 0.9 }, { 3.033, 1.0, 0.7 }, { 3.467, 1.0, 0.7 }, { 4.067, 1.6, 1.0 }, { 4.767, 2.8, 1.7 } },   -- s, dip and shake in degrees
  tdMarks     = { { 0.10, "V ducks" }, { 0.40, "the collision" }, { 1.033, "his back hits the floor" }, { 1.65, "V is on top" }, { 1.77, "he grabs at V" }, { 2.133, "punch 1 breaks his grip" },
                  { 2.567, "punch 2" }, { 3.033, "punch 3" }, { 3.467, "punch 4" }, { 4.067, "punch 5" }, { 3.822, "her hand posts on his chest" }, { 4.50, "V pulls him up" }, { 4.767, "punch 6" }, { 5.157, "she pushes off his chest" }, { 5.58, "V gets up" } },
  tdBloodStay = 180,               -- s the blood stays on his face
  -- at = s into the pair. fx: the game's own effect on his face (cyber: what a machine gets); stain: our decal, its place in his Head or Chest joint (m)
  tdBlood     = {
    { at = 3.033, fx = "blood_nose_punch_strong", cyber = "hacks_cyberware_malfunction" },
    { at = 3.066, stain = 0, name = "nose", slot = "Head", deep = 1, x = 0.000, y = -0.118, z = 0.014 },
    { at = 3.083, fx = "blood_mouth_punch_strong" },
    { at = 3.273, stain = 1, name = "drip", slot = "Head", deep = 1, x = -0.020, y = -0.114, z = 0.008 },
    { at = 3.467, fx = "blood_mouth_punch_strong" },
    { at = 3.500, stain = 2, name = "mouth", slot = "Head", deep = 1, x = -0.034, y = -0.110, z = -0.018 },
    { at = 3.512, stain = 3, name = "brow", slot = "Head", deep = 1, x = 0.062, y = -0.112, z = -0.030 },
    { at = 3.517, fx = "blood_nose_punch_strong" },
    { at = 4.067, fx = "blood_mouth_punch_strong", cyber = "hacks_cyberware_malfunction" },
    { at = 4.100, stain = 4, name = "cheek", slot = "Head", deep = 1, x = 0.022, y = -0.105, z = 0.036 },
    { at = 4.117, fx = "blood_nose_punch_strong" },
    { at = 4.127, stain = 5, name = "neck", slot = "Chest", deep = 3, x = 0.150, y = -0.145, z = 0.030 },
    { at = 4.767, fx = "blood_nose_punch_strong", cyber = "hacks_cyberware_malfunction" },
    { at = 4.800, stain = 6, name = "full", slot = "Head", deep = 1, x = 0.010, y = -0.118, z = -0.006 },
    { at = 4.817, fx = "blood_mouth_punch_strong" },
    { at = 4.827, stain = 7, name = "chest", slot = "Chest", deep = 2, x = 0.085, y = -0.175, z = 0.020 },
    { at = 4.967, stain = 8, name = "run", slot = "Head", deep = 1, x = -0.012, y = -0.116, z = -0.004 },
    { at = 5.217, stain = 9, name = "pool", slot = "Head", deep = 1, x = -0.045, y = -0.100, z = -0.030 },
  },
  tdDepth     = { ma = { 0.000, 0.000, 0.000 }, mb = { 0.000, 0.061, 0.082 }, mm = { 0.018, 0.107, 0.102 }, mf = { 0.002, 0.085, 0.046 }, wa = { -0.014, -0.024, -0.028 } },          -- m: how much further out his skin is than the average man's (1 face, 2 chest, 3 collar)
  tdCries     = { { 13 / 30 }, { 64 / 30 }, { 77 / 30, true } },          -- s, long
  log         = true,
}

-- 1.9.0: the boxing takedown (hold Block in the Boxing style): jab, cross, body shot, lead uppercut, power hook, he is knocked out.
-- Its own times, camera beats, marks, blood and cries; the clips are mc_bx_* in the archive. Which V and which enemy body have clips:
CFG.tdBoxClips = { f_ma = true, m_ma = true, f_mb = true, m_mb = true, f_wa = true, m_wa = true, f_mf = true, m_mf = true, f_mm = true, m_mm = true }
CFG.tdBox = {
  tdLen   = 118 / 30,
  tdDown  = 2.770,                 -- his back is on the floor
  tdKo    = 3.320,                 -- V is off him
  tdKill  = 2.378,                 -- the power hook: the killcam's impact
  tdCamLow = 0.0,
  tdCamUp = 3.010,
  tdBeats = { { 0.911, 1.0, 0.7 }, { 1.122, 1.6, 1.0 }, { 1.567, 2.0, 1.3 }, { 1.944, 2.8, 1.7 }, { 2.378, 3.6, 2.2 } },
  tdMarks = { { 0.911, "jab" }, { 1.122, "cross" }, { 1.567, "body shot" }, { 1.944, "uppercut" }, { 2.378, "hook, out" } },
  tdBlood = {
    { at = 1.122, fx = "blood_nose_punch_strong", cyber = "hacks_cyberware_malfunction" },
    { at = 1.155, stain = 0, name = "nose", slot = "Head", deep = 1, x = 0.000, y = -0.118, z = 0.014 },
    { at = 1.944, fx = "blood_mouth_punch_strong" },
    { at = 1.977, stain = 2, name = "mouth", slot = "Head", deep = 1, x = -0.034, y = -0.110, z = -0.018 },
    { at = 2.150, stain = 1, name = "drip", slot = "Head", deep = 1, x = -0.020, y = -0.114, z = 0.008 },
    { at = 2.378, fx = "blood_nose_punch_strong", cyber = "hacks_cyberware_malfunction" },
    { at = 2.400, fx = "blood_mouth_punch_strong" },
    { at = 2.411, stain = 6, name = "full", slot = "Head", deep = 1, x = 0.010, y = -0.118, z = -0.006 },
    { at = 2.438, stain = 7, name = "chest", slot = "Chest", deep = 2, x = 0.085, y = -0.175, z = 0.020 },
    { at = 2.560, stain = 8, name = "run", slot = "Head", deep = 1, x = -0.012, y = -0.116, z = -0.004 },
    { at = 2.830, stain = 9, name = "pool", slot = "Head", deep = 1, x = -0.045, y = -0.100, z = -0.030 },
  },
  tdCries = { { 82 / 90 }, { 141 / 90 }, { 214 / 90, true } },          -- s, long (the clips of the man and the woman carry their own: this is for the big bodies)
}

-- the Karate counter: V shoves him back with both palms (that is the parry), jumps, high kick to the side of his head. A pair, started
-- as the takedowns are, but nobody is knocked out: he is let go on his feet. Clips: mc_ka_<V>_<his body>_<b his left punch, a his right><slope 0-12, 6 = flat>
CFG.kaClips = { f_ma_b = true, f_ma_a = true, f_wa_b = true, f_wa_a = true, f_mb_b = true, f_mb_a = true, f_mf_b = true, f_mf_a = true, f_mm_b = true, f_mm_a = true, m_ma_b = true, m_ma_a = true, m_wa_b = true, m_wa_a = true, m_mb_b = true, m_mb_a = true, m_mf_b = true, m_mf_a = true, m_mm_b = true, m_mm_a = true }
CFG.tdKa = {
  kickMax = 15,                    -- percent of his health at most
  tdLen = 177 / 90, tdDown = 1e9, tdKo = 1e9,       -- no floor, no knock-out
  kick = 70 / 90,                  -- s: the foot lands: damage and blood
  still = 1.4, stagRate = 1.8,    -- s he may stand on the spot after the pair; the speed of his stagger
  near = 0.4, far = 1.8,           -- m between them for it to start (the clip: 1.26)
  root = { ma = { 1.254, 0.138 }, wa = { 1.294, 0.138 }, mb = { 1.434, 0.188 }, mf = { 1.394, 0.138 }, mm = { 1.284, 0.158 } },   -- where each body starts, seen from V: m ahead, m to V's left (his left punch)
  tdBeats = { { 0.190, 1.2, 0.8 }, { 0.778, 3.6, 2.2 } },
  tdMarks = { { 0.190, "the push" }, { 0.778, "the kick" }, { 1.500, "V lands" } },
  tdBlood = { { at = 0.778, fx = "blood_nose_punch_strong", cyber = "hacks_cyberware_malfunction" }, { at = 0.778, fx = "blood_mouth_punch_strong" },
    -- blood that stays, as in the boxing takedown; once per enemy while it lasts, however often he is kicked
    { at = 0.778, stain = 0, once = true, name = "nose", slot = "Head", deep = 1, x = 0.000, y = -0.118, z = 0.014 },
    { at = 0.778, stain = 2, once = true, name = "mouth", slot = "Head", deep = 1, x = -0.034, y = -0.110, z = -0.018 } },
  tdCries = { { 0.778 } },
}

-- the Judo takedown (hold Block, Judo on): O Goshi, V falls with him, armbar, his elbow breaks. Both V, all bodies. A pair, started as the other
-- takedowns are; nobody gets out before the break. After it V is free: left alone V gets up by the clip, any input gets V up at once and he
-- plays on alone to his knock-out. Clips: mc_ju_<V>_<his body>_<b his left punch, a his right>, and the slope 0-12 at the end, 6 = flat
CFG.juClips = {}
for _, v in ipairs({ "m", "f" }) do for _, b in ipairs({ "ma", "wa", "mb", "mf", "mm" }) do CFG.juClips[v .. "_" .. b] = true end end
CFG.tdJu = {
  tdLen = 453 / 90, tdDown = 1.13, tdKo = 4.95,
  tdKill = 305 / 90,               -- the elbow: the killcam's impact
  free = 4.35,                     -- V is up on the knees: from here the player has V back
  up = 0.5,                        -- s of the quick get-up; V cannot be hurt until it is over
  root = { 1.238, 0.137 },         -- where he stands at the start, seen from V: m ahead, m to V's left (his left punch)
  tdCamLow = 0.45, tdCamUp = 2.70,
  tdBeats = { { 0.580, 1.0, 0.7 }, { 1.120, 5.0, 3.0 }, { 305 / 90, 2.8, 1.7 } },
  tdMarks = { { 0.580, "the lift" }, { 1.130, "he hits the floor, V drops in" }, { 1.570, "V's leg goes over his head" }, { 1.800, "V sits" }, { 2.110, "he bridges" }, { 2.530, "his arm is straight" }, { 2.650, "he fights for the arm" }, { 3.140, "the hip drive" }, { 305 / 90, "his elbow breaks" }, { 4.360, "V kneels" } },
  tdBlood = {}, tdCries = {},
  -- s into the pair, who, what. face: the game's own faces {category, idle}: 1/1 exertion, 1/2 pain. his voice: effort or pain, short or long,
  -- one of the game's voice sets per enemy. V's voice and the bone: the game's own sound events
  acts = {
    { 0.20, "face", 1, 1 }, { 0.58, "voice", "effort_short" }, { 0.58, "V", "ono_v_effort_short" },
    { 1.13, "face", 1, 2 }, { 1.13, "sound", "ph_bodyfall_g_avg_torso" }, { 1.13, "sound", "w_melee_fist_hit_bass" }, { 1.13, "voice", "pain_short" }, { 1.73, "V", "ph_bodyfall_g_avg_knees" },
    { 1.80, "face", 1, 1 }, { 2.11, "face", 1, 2 }, { 2.11, "voice", "effort_long" }, { 2.53, "face", 1, 1 },
    { 2.95, "face", 1, 2 }, { 2.95, "voice", "effort_long" }, { 3.14, "V", "ono_v_effort_long" },
    { 305 / 90, "face", 1, 2 }, { 305 / 90, "sound", "w_melee_npc_gore_bones_break" }, { 305 / 90 + 0.03, "voice", "pain_long" },
    { 4.10, "voice", "pain_short" }, { 4.40, "V", "ono_v_breath_heavy" },
  },
  outFace = { 1, 4 },              -- knocked out: the unconscious face
}

-- where the clip itself goes (m along the line to him / to her left), a frame each: female V's, then male V's
CFG.female.travel = { 0.000, 0.001, 0.002, 0.006, 0.015, 0.037, 0.079, 0.132, 0.148, 0.147, 0.137, 0.127, 0.121, 0.120, 0.122, 0.125,
                  0.128, 0.131, 0.133, 0.135, 0.137, 0.139, 0.141, 0.143, 0.145, 0.147, 0.149, 0.151, 0.153, 0.155, 0.157, 0.160,
                  0.163, 0.166, 0.170, 0.175, 0.181, 0.187, 0.194, 0.202, 0.210, 0.218, 0.226, 0.233, 0.239, 0.244, 0.248, 0.252,
                  0.254, 0.256, 0.257, 0.258, 0.258, 0.258, 0.258, 0.258, 0.259, 0.259, 0.259, 0.259, 0.260, 0.261, 0.262, 0.263,
                  0.265, 0.267, 0.269, 0.271, 0.273, 0.276, 0.279, 0.282, 0.285, 0.289, 0.295, 0.304, 0.318, 0.338, 0.364, 0.394,
                  0.420, 0.434, 0.438, 0.438, 0.438, 0.438, 0.438, 0.438, 0.438, 0.438, 0.438, 0.438, 0.438, 0.438, 0.438, 0.438,
                  0.438, 0.438, 0.437, 0.437, 0.437, 0.437, 0.437, 0.436, 0.436, 0.436, 0.436, 0.435, 0.435, 0.435, 0.434, 0.434,
                  0.434, 0.433, 0.433, 0.433, 0.432, 0.432, 0.432, 0.431, 0.431, 0.430, 0.430, 0.429, 0.429, 0.428, 0.428, 0.427,
                  0.427, 0.426, 0.425, 0.425, 0.424, 0.424, 0.423, 0.422, 0.422, 0.421, 0.420, 0.420, 0.419, 0.418, 0.418, 0.417,
                  0.416, 0.416, 0.415, 0.414, 0.413, 0.413, 0.412, 0.411, 0.410, 0.410, 0.409, 0.408, 0.407, 0.406, 0.406, 0.405,
                  0.404, 0.403, 0.403, 0.402, 0.401, 0.400, 0.400, 0.399, 0.398, 0.398, 0.397, 0.396, 0.396, 0.395, 0.395, 0.394,
                  0.394, 0.393, 0.393, 0.393, 0.392, 0.392, 0.392, 0.392, 0.392, 0.392, 0.392, 0.392, 0.392, 0.392, 0.392, 0.392,
                  0.392, 0.393, 0.393, 0.393, 0.394, 0.394, 0.394, 0.395, 0.395, 0.395, 0.396, 0.396, 0.396, 0.397, 0.397, 0.397,
                  0.398, 0.398, 0.398, 0.398, 0.398 }
CFG.female.side = { 0.000, 0.002, 0.004, 0.007, 0.009, 0.006, 0.000, -0.004, -0.006, -0.007, -0.007, -0.008, -0.008, -0.008, -0.008, -0.009,
                  -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.008, -0.008, -0.008,
                  -0.008, -0.008, -0.007, -0.007, -0.007, -0.006, -0.006, -0.006, -0.006, -0.007, -0.008, -0.010, -0.013, -0.017, -0.021, -0.025,
                  -0.029, -0.032, -0.035, -0.038, -0.039, -0.039, -0.037, -0.035, -0.032, -0.029, -0.025, -0.022, -0.019, -0.017, -0.016, -0.016,
                  -0.016, -0.017, -0.017, -0.018, -0.018, -0.018, -0.017, -0.016, -0.015, -0.014, -0.012, -0.011, -0.011, -0.011, -0.013, -0.014,
                  -0.014, -0.011, -0.008, -0.007, -0.005, -0.003, -0.000, 0.002, 0.005, 0.007, 0.010, 0.012, 0.015, 0.018, 0.021, 0.024,
                  0.028, 0.031, 0.035, 0.038, 0.042, 0.045, 0.048, 0.050, 0.052, 0.054, 0.054, 0.054, 0.054, 0.053, 0.051, 0.049,
                  0.047, 0.044, 0.041, 0.038, 0.035, 0.031, 0.028, 0.025, 0.022, 0.019, 0.016, 0.013, 0.010, 0.007, 0.005, 0.002,
                  0.000, -0.002, -0.004, -0.006, -0.007, -0.009, -0.010, -0.011, -0.012, -0.013, -0.014, -0.015, -0.015, -0.015, -0.015, -0.015,
                  -0.015, -0.015, -0.015, -0.015, -0.015, -0.014, -0.014, -0.014, -0.013, -0.013, -0.012, -0.012, -0.012, -0.011, -0.011, -0.011,
                  -0.010, -0.010, -0.010, -0.010, -0.010, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009,
                  -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.008, -0.008, -0.008, -0.008, -0.008, -0.008, -0.008,
                  -0.008, -0.007, -0.007, -0.007, -0.007, -0.007, -0.006, -0.006, -0.006, -0.005, -0.005, -0.005, -0.005, -0.004, -0.004, -0.004,
                  -0.004, -0.004, -0.003, -0.003, -0.003 }
CFG.male.travel = { 0.000, 0.001, 0.002, 0.006, 0.015, 0.037, 0.079, 0.132, 0.148, 0.147, 0.137, 0.127, 0.121, 0.120, 0.122, 0.125,
                  0.128, 0.131, 0.133, 0.135, 0.137, 0.139, 0.141, 0.143, 0.145, 0.147, 0.149, 0.151, 0.153, 0.155, 0.157, 0.160,
                  0.163, 0.166, 0.170, 0.175, 0.181, 0.187, 0.194, 0.202, 0.210, 0.218, 0.226, 0.233, 0.239, 0.244, 0.248, 0.252,
                  0.254, 0.256, 0.257, 0.258, 0.258, 0.258, 0.258, 0.258, 0.259, 0.259, 0.259, 0.259, 0.260, 0.261, 0.262, 0.263,
                  0.265, 0.267, 0.269, 0.271, 0.273, 0.276, 0.279, 0.282, 0.285, 0.289, 0.295, 0.304, 0.318, 0.338, 0.364, 0.394,
                  0.420, 0.434, 0.438, 0.438, 0.438, 0.438, 0.438, 0.438, 0.438, 0.438, 0.438, 0.438, 0.438, 0.438, 0.438, 0.438,
                  0.438, 0.438, 0.437, 0.437, 0.437, 0.437, 0.437, 0.436, 0.436, 0.436, 0.436, 0.435, 0.435, 0.435, 0.434, 0.434,
                  0.434, 0.433, 0.433, 0.433, 0.432, 0.432, 0.432, 0.431, 0.431, 0.430, 0.430, 0.429, 0.429, 0.428, 0.428, 0.427,
                  0.427, 0.426, 0.425, 0.425, 0.424, 0.424, 0.423, 0.422, 0.422, 0.421, 0.420, 0.420, 0.419, 0.418, 0.418, 0.417,
                  0.416, 0.416, 0.415, 0.414, 0.413, 0.413, 0.412, 0.411, 0.410, 0.410, 0.409, 0.408, 0.407, 0.406, 0.406, 0.405,
                  0.404, 0.403, 0.403, 0.402, 0.401, 0.400, 0.400, 0.399, 0.398, 0.398, 0.397, 0.396, 0.396, 0.395, 0.395, 0.394,
                  0.394, 0.393, 0.393, 0.393, 0.392, 0.392, 0.392, 0.392, 0.392, 0.392, 0.392, 0.392, 0.392, 0.392, 0.392, 0.392,
                  0.392, 0.393, 0.393, 0.393, 0.394, 0.394, 0.394, 0.395, 0.395, 0.395, 0.396, 0.396, 0.396, 0.397, 0.397, 0.397,
                  0.398, 0.398, 0.398, 0.398, 0.398 }
CFG.male.side = { 0.000, 0.002, 0.004, 0.007, 0.009, 0.006, 0.000, -0.004, -0.006, -0.007, -0.007, -0.008, -0.008, -0.008, -0.008, -0.009,
                  -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.008, -0.008, -0.008,
                  -0.008, -0.008, -0.007, -0.007, -0.007, -0.006, -0.006, -0.006, -0.006, -0.007, -0.008, -0.010, -0.013, -0.017, -0.021, -0.025,
                  -0.029, -0.032, -0.035, -0.038, -0.039, -0.039, -0.037, -0.035, -0.032, -0.029, -0.025, -0.022, -0.019, -0.017, -0.016, -0.016,
                  -0.016, -0.017, -0.017, -0.018, -0.018, -0.018, -0.017, -0.016, -0.015, -0.014, -0.012, -0.011, -0.011, -0.011, -0.013, -0.014,
                  -0.014, -0.011, -0.008, -0.007, -0.005, -0.003, -0.000, 0.002, 0.005, 0.007, 0.010, 0.012, 0.015, 0.018, 0.021, 0.024,
                  0.028, 0.031, 0.035, 0.038, 0.042, 0.045, 0.048, 0.050, 0.052, 0.054, 0.054, 0.054, 0.054, 0.053, 0.051, 0.049,
                  0.047, 0.044, 0.041, 0.038, 0.035, 0.031, 0.028, 0.025, 0.022, 0.019, 0.016, 0.013, 0.010, 0.007, 0.005, 0.002,
                  0.000, -0.002, -0.004, -0.006, -0.007, -0.009, -0.010, -0.011, -0.012, -0.013, -0.014, -0.015, -0.015, -0.015, -0.015, -0.015,
                  -0.015, -0.015, -0.015, -0.015, -0.015, -0.014, -0.014, -0.014, -0.013, -0.013, -0.012, -0.012, -0.012, -0.011, -0.011, -0.011,
                  -0.010, -0.010, -0.010, -0.010, -0.010, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009,
                  -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.009, -0.008, -0.008, -0.008, -0.008, -0.008, -0.008, -0.008,
                  -0.008, -0.007, -0.007, -0.007, -0.007, -0.007, -0.006, -0.006, -0.006, -0.005, -0.005, -0.005, -0.005, -0.004, -0.004, -0.004,
                  -0.004, -0.004, -0.003, -0.003, -0.003 }

local BX = nil
local S = { clock = 0, last = nil, cur = nil, profIdx = nil, warned = {}, open = nil, drop = nil, sevOrig = nil, lock = nil, block = {}, td = nil, after = nil, cam = nil }

local function log(m)
  if CFG.log then pcall(function() spdlog.info(("[%8.3f] %s"):format(S.clock, m)) end) end
end
local function once(k, m) if not S.warned[k] then S.warned[k] = true; log(m) end end
local function cn(s) return CName.new(s) end
local function idName(id)
  local s = nil; pcall(function() s = TDBID.ToStringDEBUG(id) end)
  return (s and s ~= "") and s or tostring(id)
end
local function dist(a, b) return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2) end

-- ---------------------------------------------------------------- checks
local function player() local p = nil; pcall(function() p = Game.GetPlayer() end); return p end

local function itemTypeOf(weapon)
  local t = ""
  pcall(function() t = tostring(TweakDBInterface.GetWeaponItemRecord(weapon:GetItemID():GetTDBID()):ItemType():Type()) end)
  return t
end
local function unarmedType(t) return t:find("Fists") ~= nil or t:find("StrongArms") ~= nil end

local function vUnarmed(p)
  local t = ""
  pcall(function() t = itemTypeOf(ScriptedPuppet.GetWeaponRight(p)) end)
  return unarmedType(t), t
end

local function ctoThirdPerson()
  local ok, v = pcall(function()
    local s = GetMod("CompleteThirdPersonOverhaul").state
    return s.on and not s.montado and not s.xnTd
  end)
  return ok and v == true
end

-- ---------------------------------------------------------------- his hands (proven in the probe fights)
local function xfPos(xf)
  local v = nil
  pcall(function() v = WorldPosition.ToVector4(WorldTransform.GetWorldPosition(xf)) end)
  if not v then pcall(function() v = WorldTransform.GetWorldPosition(xf):ToVector4() end) end
  return v
end
-- ---------------------------------------------------------------- settings (1.5.0): the page "CTPO Counter Melee"
-- Mod Settings keeps the values (r6/scripts/CTOCounterattacks); read at the start of each counter, never during one.
-- Anything unreadable falls back to the default, and the defaults are 1.0.1's values
-- the rows in the page's order (row number = the script's SetRow number); name / tip = the page's own words
local ROWS = {
  { key = "enabled",     get = "Enabled",     kind = "bool",  def = true, name = "Counterattacks",
    tip = "On: a timed block against a fist attack plays this mod's counterattack. Off: the game and CTO handle the block as if this mod were not installed." },
  { key = "stance",      get = "Stance",      kind = "stance", def = 1, name = "Stance",
    tip = "All: V takes turns between every fighting style. Select: only the styles switched on below." },
  { key = "distance",    get = "Distance",    kind = "num", def = 2.5, min = 1.0, max = 4.5, step = 0.1, fmt = "%.1f", name = "Counter distance (m)",
    tip = "How far away the enemy can be, in metres, for your counterattack to start. Farther away, the game's own counter plays." },
  { key = "stunHealth",  get = "StunHealth",  kind = "num", def = 50, min = 0, max = 100, step = 5, fmt = "%.0f", name = "Stun enemy at or below this health (%)",
    tip = "If the enemy's health is at or below this after your counter, he is stunned. Above it, he staggers. 0 = always stagger." },
  { key = "noBlockTime", get = "NoBlockTime", kind = "num", def = 3.0, min = 0.0, max = 6.0, step = 0.5, fmt = "%.1f", name = "Enemy can't block after counter (s)",
    tip = "How many seconds the enemy can't block after you counter him, so your next punches land. He can never block while he is still staggered or stunned." },
  { key = "takedownHealth", get = "TakedownHealth", kind = "num", def = 100, min = 0, max = 100, step = 5, fmt = "%.0f", name = "Takedown enemy at or below this health (%)",
    tip = "Needs the Default style. Hold Block to take the enemy down if his health is at or below this when you block. Above it, the counter punch plays. 100 = at any health, 0 = never." },
  { key = "writeLog",    get = "WriteLog",    kind = "bool",  def = true, name = "Write log",
    tip = "Records each counterattack in the mod's log file, for looking into problems." },
  { key = "defaultStyle", get = "DefaultStyle", kind = "bool", def = true, style = true, name = "Default",
    tip = "Used when Stance is Select. V knocks the punch aside and throws a cross. The double leg takedown belongs to this style." },
  { key = "boxing", get = "Boxing", kind = "bool", def = false, style = true, name = "Boxing",
    tip = "Used when Stance is Select. V ducks, weaves and throws a hook." },
  { key = "muayThai", get = "MuayThai", kind = "bool", def = false, style = true, name = "Muay Thai",
    tip = "Used when Stance is Select. This style has no animations yet." },
  { key = "kickboxing", get = "Kickboxing", kind = "bool", def = false, style = true, name = "Kickboxing",
    tip = "Used when Stance is Select. This style has no animations yet." },
  { key = "mma", get = "Mma", kind = "bool", def = false, style = true, name = "MMA",
    tip = "Used when Stance is Select. This style has no animations yet." },
  { key = "wrestling", get = "Wrestling", kind = "bool", def = false, style = true, name = "Wrestling",
    tip = "Used when Stance is Select. This style has no animations yet." },
  { key = "karate", get = "Karate", kind = "bool", def = false, style = true, name = "Karate",
    tip = "Used when Stance is Select. V shoves the enemy back with both palms and lands a jumping high kick." },
  { key = "judo", get = "Judo", kind = "bool", def = false, style = true, name = "Judo",
    tip = "Used when Stance is Select. Hold Block: V throws the enemy over the hip and breaks his arm with an armbar." },
}

-- the stances: each is a whole group of animations, with whatever of CFG belongs to them (the CTO profile with the
-- clips, female, male, markA, markB, clipHit, contact, hang...). What a stance leaves out is Default's. Default = 1.0.1,
-- untouched. A new one goes at the end, with the next number, here and in CtoCounterStance (the script)
local STANCES = {
  [0] = { name = "All", set = {} },
  [1] = { name = "Select", set = {} },
}
local BASE = {}
for k, v in pairs(CFG) do BASE[k] = v end

local function settingsSystem()
  local ok, sys = pcall(function()
    local x = Game.GetScriptableSystemsContainer():Get("CtoCounterSystem")
    return (x and x:Ready() == true) and x or nil
  end)
  return ok and sys or nil
end

local function readSettings(sys)
  sys = sys or settingsSystem()
  local v = {}
  for _, row in ipairs(ROWS) do
    local x = nil
    if sys then pcall(function() x = sys[row.get](sys) end) end
    if type(x) ~= type(row.def) or x ~= x then x = row.def end
    if row.kind == "num" then x = math.max(row.min, math.min(row.max, x)) end
    if row.kind == "stance" and not STANCES[x] then x = row.def end
    v[row.key] = x
  end
  return v
end

-- the settings into CFG, at the start of a counter
local function applySettings()
  local v = readSettings()
  S.boxing, S.dflt, S.karate, S.judo = v.boxing, v.defaultStyle, v.karate, v.judo
  if v.stance ~= (S.stance or -1) then
    for k, x in pairs(BASE) do CFG[k] = x end
    for k, x in pairs(STANCES[v.stance].set) do CFG[k] = x end
    S.stance, S.profIdx = v.stance, nil      -- its clips are in another CTO profile: looked up again
  end
  CFG.maxPull, CFG.healthSplit, CFG.openTime, CFG.tdHealth, CFG.log = v.distance, v.stunHealth, v.noBlockTime, v.takedownHealth, v.writeLog
  return v
end

-- at or below the stun setting? 0 = never
local function stuns(hp) return CFG.healthSplit > 0 and hp <= CFG.healthSplit end

local function handPos(npc, slot)
  local p = nil
  pcall(function()
    local comp = npc:FindComponentByName(cn("Item_Attachment_Slot"))
    local ok, xf = comp:GetSlotTransform(cn(slot))
    if ok and xf then p = xfPos(xf) end
  end)
  return p
end

-- "LEFT" / "RIGHT" (his hand), and how it was decided
local function attackHand(npc, hitPos)
  local l, r = handPos(npc, "LeftHand"), handPos(npc, "RightHand")
  if not (l and r and hitPos) then return "RIGHT", "hands unknown: version A" end
  local dl, dr = dist(l, hitPos), dist(r, hitPos)
  if math.abs(dl - dr) >= CFG.tieMargin then
    return dl < dr and "LEFT" or "RIGHT", ("nearest the hit (L %.2f R %.2f m)"):format(dl, dr)
  end
  local npos, nf = npc:GetWorldPosition(), npc:GetWorldForward()
  local fl = (l.x - npos.x) * nf.x + (l.y - npos.y) * nf.y
  local fr = (r.x - npos.x) * nf.x + (r.y - npos.y) * nf.y
  if math.abs(fl - fr) >= CFG.tieMargin then
    return fl > fr and "LEFT" or "RIGHT", ("near-tie at the hit, further forward (L %.2f R %.2f m)"):format(fl, fr)
  end
  return "RIGHT", ("tie (hit L %.2f R %.2f, forward L %.2f R %.2f): version A"):format(dl, dr, fl, fr)
end

-- CTPO Redux 1.4: VM.throwAt alone now also reads as "a knife is in the air" for 4 s, whatever V holds. VM.throwRelAt with it
-- ("it is back") keeps CTO's attack hold-off and nothing else
-- ---------------------------------------------------------------- CTO profile
local function findProfile()
  if S.profIdx then return S.profIdx end
  local ok, s = pcall(function() return Game.VMotionProfiles() end)
  if not ok or type(s) ~= "string" then once("noprof", "CTO profiles could not be read (CTO's plugin too old?)"); return nil end
  for line in string.gmatch(s, "[^\n]+") do
    local i, id = string.match(line, "^(%d+)|([^|]*)|")
    if id == CFG.profileId then S.profIdx = tonumber(i); log("animation profile " .. id .. " is CTO profile " .. i); return S.profIdx end
  end
  once("missing", "animation profile " .. CFG.profileId .. " is not installed: counters stay the game's own")
  return nil
end
local function meleeProfile()
  local ok, v = pcall(function() return Game.VMotionProfile(1, -2) end)
  return (ok and type(v) == "number") and v or -1
end
local function setMeleeProfile(idx, ours)
  -- CTO's "Mix styles per move" menu beats the pack pick: with Fists on "CTPO's own" CTO's punch played over ours. While our set is
  -- picked the Fists move follows the pick (-2); after it the player's menu choice is sent back. The saved choice is never written
  local okM, e = pcall(function()
    local X = GetMod("CompleteThirdPersonOverhaul_Motion").MIX
    if not X or not (ours or S.fists) then return end
    for i, r in ipairs(X.MOVES) do
      if r.key == "unarmed" then
        local want = X.moveValue("unarmed")
        if ours and want ~= -2 then
          S.fists = true
          log(("  CTO's style mix had Fists on another set (%d): ours for this move (%s)"):format(want, tostring(Game.VMotionMixMove(i - 1, -2))))
        elseif not ours and S.fists then
          S.fists = nil
          Game.VMotionMixMove(i - 1, want)
        end
        return
      end
    end
  end)
  -- CTPO Redux 1.4 lays its own weight, footwork and arm limits over every fist strike: ours are finished poses and looked robotic.
  -- Off while our set is picked, the player's own values back after it. A CTO without them answers no value: left alone
  local okL, eL = pcall(function()
    if ours and not S.layers then
      S.layers = {}
      for _, k in ipairs(CFG.ctoLayers) do
        local v = Game.VMotionTune(k, 0, 0)
        if type(v) == "number" and v > 0 then S.layers[k] = v; Game.VMotionTune(k, 0, 1) end
      end
    elseif not ours and S.layers then
      local was = S.layers
      S.layers = nil
      for k, v in pairs(was) do Game.VMotionTune(k, v, 1) end
    end
  end)
  if not okL then once("layers", "CTO's strike layers could not be switched: the counter may look stiff: " .. tostring(eL)) end
  if not okM then once("mix", "CTO's style mix could not be set: its own punch may play over ours: " .. tostring(e)) end
  local ok, r = pcall(function() return Game.VMotionProfile(1, idx) end)
  return ok, r
end

-- ---------------------------------------------------------------- the counter's hit reaction strength
local function healthPct(npc)
  local hp = nil
  pcall(function() hp = Game.GetStatPoolsSystem():GetStatPoolValue(npc:GetEntityID(), gamedataStatPoolType.Health, true) end)
  return hp
end
local function setSeverity(v)
  if not S.sevOrig then
    S.sevOrig = {}
    for _, r in ipairs(CFG.attackRecs) do
      local a, b = nil, nil
      pcall(function() a = TweakDB:GetFlat(r .. ".hitReactionSeverityMin"); b = TweakDB:GetFlat(r .. ".hitReactionSeverityMax") end)
      S.sevOrig[r] = { a or CFG.sevStagger, b or CFG.sevStagger }
    end
  end
  local okAll = true
  for _, r in ipairs(CFG.attackRecs) do
    local lo, hi = v, v
    if v == nil then lo, hi = S.sevOrig[r][1], S.sevOrig[r][2] end
    local ok = pcall(function()
      TweakDB:SetFlat(r .. ".hitReactionSeverityMin", lo)
      TweakDB:SetFlat(r .. ".hitReactionSeverityMax", hi)
      TweakDB:Update(r)
    end)
    okAll = okAll and ok
  end
  return okAll
end

-- 1.4.7: the game's damage on the fist. t = seconds from the start to the hit; nil = the records' own values back
local TIMING = { "attackEffectDelay", "attackWindowClosed", "blockTransitionTime", "idleTransitionTime" }
local function setTiming(t)
  if not S.timOrig then
    S.timOrig = {}
    for _, r in ipairs(CFG.timingRecs) do
      local o = {}
      for _, k in ipairs(TIMING) do
        local v = nil
        pcall(function() v = TweakDB:GetFlat(r .. "." .. k) end)
        if type(v) ~= "number" then o = nil; break end
        o[k] = v
      end
      S.timOrig[r] = o
      if not o then log("timing: " .. r .. " not in this game") end
    end
  end
  local n = 0
  for r, o in pairs(S.timOrig) do
    local w = o
    if t then
      local d = math.max(0.05, t - CFG.hitLead)
      w = { attackEffectDelay = d, attackWindowClosed = d + CFG.afterHit, blockTransitionTime = d + CFG.afterHit, idleTransitionTime = d + CFG.afterHit + CFG.endAfter }
    end
    local ok = pcall(function()
      for _, k in ipairs(TIMING) do TweakDB:SetFlat(r .. "." .. k, w[k]) end
      TweakDB:Update(r)
    end)
    if ok then n = n + 1 end
  end
  return n
end

-- 1.4.7: CTO's strike speed. Returns the value in effect
local function strikeRate(v)
  if v then pcall(function() Game.VMotionTune("katana_rate", v, 1) end) end
  local r = nil
  pcall(function() r = Game.VMotionTune("katana_rate", 0, 0) end)
  if type(r) ~= "number" or r ~= r or r < 0.1 or r > 10 then return nil end
  return r
end

-- 1.5.3: the speed (m/s) from which CTO cuts a full-length strike that is past its own clip's length (0 = never)
local function fullCut(v)
  if v then pcall(function() Game.VMotionTune("melee_full_cut", v, 1) end) end
  local r = nil
  pcall(function() r = Game.VMotionTune("melee_full_cut", 0, 0) end)
  if type(r) ~= "number" or r ~= r or r < 0 or r > 10 then return nil end
  return r
end

-- ---------------------------------------------------------------- the counter
local function applyEffect(npc, rec)
  local p = player()
  local ok, err = pcall(function() StatusEffectHelper.ApplyStatusEffect(npc, TweakDBID.new(rec), p:GetEntityID()) end)
  if not ok then
    ok, err = pcall(function() Game.GetStatusEffectSystem():ApplyStatusEffect(npc:GetEntityID(), TweakDBID.new(rec), p:GetEntityID()) end)
  end
  return ok, err
end

-- his guard, opened by the counter: two stat modifiers (x0) on him, taken off again after CFG.openTime
local function closeGuard(why)
  local o = S.open
  if not o then return end
  S.open = nil
  local ss = Game.GetStatsSystem()
  for _, m in ipairs(o.mods) do pcall(function() ss:RemoveModifier(o.id, m) end) end
  log(("guard back (%s) after %.1f s: V's punches landed %d, blocked %d"):format(why, S.clock - o.t0, o.landed, o.blocked))
end

local function openGuard(npc)
  closeGuard("a new counter")
  local id = npc:GetEntityID()
  local ss = Game.GetStatsSystem()
  local mods, got = {}, {}
  for _, st in ipairs({ "CanBlock", "IsBlocking" }) do
    local ok = pcall(function()
      local m = RPGManager.CreateStatModifier(gamedataStatType[st], gameStatModifierType.Multiplier, 0.0)
      ss:AddModifier(id, m)
      mods[#mods + 1] = m
    end)
    got[#got + 1] = st .. (ok and " 0" or " FAILED")
  end
  S.open = { npc = npc, id = id, hash = id.hash, mods = mods, t0 = S.clock, landed = 0, blocked = 0, len = CFG.openTime }
  local cb, ib = "?", "?"
  pcall(function() cb = ("%.0f"):format(ss:GetStatValue(id, gamedataStatType.CanBlock)) end)
  pcall(function() ib = ("%.0f"):format(ss:GetStatValue(id, gamedataStatType.IsBlocking)) end)
  log(("guard opened for %.1f s (%s; now CanBlock %s, IsBlocking %s)"):format(CFG.openTime, table.concat(got, ", "), cb, ib))
end

-- 1.4.8: his attacks, locked from the parry until he is over the stagger / stun
-- a script field under either of its names (with / without m_): the name that holds a value of that type, or nil
local function fieldOf(o, name, typ)
  for _, n in ipairs({ name, "m_" .. name }) do
    local ok, v = pcall(function() return o[n] end)
    if ok and type(v) == typ then return n, v end
  end
  return nil
end

-- 1.4.9: the game gives him one stagger per HitTimerAfterStaggerMelee s (15 s on the test's fighter: the second counter,
-- 4.5 s after the first, got none). Cleared just before our hit
local function clearStaggerTimer(npc)
  local r = "FAILED"
  pcall(function()
    local h = npc:GetHitReactionComponent()
    local n, v = fieldOf(h, "specificHitTimeout", "number")
    if not n then r = "field not found"; return end
    h[n] = 0.0
    local _, v2 = fieldOf(h, "specificHitTimeout", "number")
    r = ("%.1f -> %.1f"):format(v, v2 or -1)
  end)
  return r
end

local HOLD = "MeleeCounterattackHold"
local HANG = "MeleeCounterattackHang"
local function hangHim(npc, len)
  return pcall(function() npc:SetIndividualTimeDilation(cn(HANG), CFG.hangRate, len, cn("None"), cn("None"), false, true) end)
end
local function holdHim(c, on)
  if on then
    if c.hold then return end
    c.hold = true
    local len = math.max(0.05, c.hit - CFG.hitLead - (S.clock - c.t0)) + 0.10   -- ends by itself if the module stops
    local ok = pcall(function() c.npc:SetIndividualTimeDilation(cn(HOLD), CFG.holdRate, len, cn("None"), cn("None"), false, true) end)
    local has = "?"
    pcall(function() has = tostring(c.npc:HasIndividualTimeDilation(cn(HOLD))) end)
    log(("  his time x%.2f from %.2f s in until her fist (%s, on: %s)"):format(CFG.holdRate, S.clock - c.t0, ok and "ok" or "FAILED", has))
  elseif c.hold and not c.holdOff then
    c.holdOff = true
    pcall(function() if c.npc:HasIndividualTimeDilation(cn(HOLD)) then c.npc:UnsetIndividualTimeDilation(cn("None")) end end)
  end
end

local function unlockHim(why)
  local k = S.lock
  if not k then return end
  S.lock = nil
  local ss = Game.GetStatsSystem()
  for _, m in ipairs(k.mods) do pcall(function() ss:RemoveModifier(k.id, m) end) end
  log(("he can attack again (%s): %.2f s after the parry, %s after V's fist; his hits on V while locked: %d"):format(
      why, S.clock - k.t0, k.hitAt and ("%.2f s"):format(S.clock - k.hitAt) or "never", k.hits))
end

-- his last hit reaction: when it began (the AI's clock: only compared with itself) and how long it lasts
local function reaction(npc)
  local at, dur = nil, nil
  pcall(function()
    local d = npc:GetHitReactionComponent():GetLastHitReactionBehaviorData()
    at, dur = d.hitReactionActivationTimeStamp, d.hitReactionDuration
    if type(at) ~= "number" then at, dur = d.m_hitReactionActivationTimeStamp, d.m_hitReactionDuration end
  end)
  if type(at) ~= "number" or type(dur) ~= "number" or dur ~= dur then return nil, nil end
  return at, dur
end
local function stunned(npc)
  local v = false
  pcall(function() v = StatusEffectSystem.ObjectHasStatusEffectOfType(npc, gamedataStatusEffectType.Stunned) end)
  return v == true
end

local function lockHim(npc, untilT)
  unlockHim("a new counter")
  local id = npc:GetEntityID()
  local ss = Game.GetStatsSystem()
  local mods, got = {}, {}
  for _, st in ipairs({ "CanUseRightHand", "CanUseLeftHand", "CanBlock", "IsBlocking" }) do
    local v = "?"
    local ok = pcall(function()
      local m = RPGManager.CreateStatModifier(gamedataStatType[st], gameStatModifierType.Multiplier, 0.0)
      ss:AddModifier(id, m)
      mods[#mods + 1] = m
      v = ("%.0f"):format(ss:GetStatValue(id, gamedataStatType[st]))
    end)
    got[#got + 1] = st .. " " .. (ok and v or "FAILED")
  end
  S.lock = { npc = npc, id = id, hash = id.hash, mods = mods, t0 = S.clock, untilT = untilT, reactAt = reaction(npc), hits = 0 }
  log("  his attacks locked (" .. table.concat(got, ", ") .. ")")
end

-- each frame, also after V's move: the lock lasts as long as his stagger / stun does
local function tickLock()
  local k = S.lock
  if not k then return end
  local gone = true
  pcall(function() gone = k.npc:IsDead() end)
  if gone then unlockHim("he is down"); return end
  if k.hitAt then
    local at, dur = reaction(k.npc)
    if at and at ~= k.reactAt and not k.reacted then   -- 1.4.9: the counter's own; V's later punches do not lengthen it
      k.reacted = true
      k.reactAt = at
      k.untilT = math.max(k.untilT, S.clock + math.max(0, math.min(dur, CFG.lockMax)) + CFG.lockAfter)
      log(("  his reaction began %.2f s after the damage, lasts %.2f s"):format(S.clock - k.hitAt, dur))
    end
    if S.clock - k.hitAt < 2.5 and stunned(k.npc) then k.untilT = math.max(k.untilT, S.clock + CFG.lockAfter) end
    if S.clock - k.hitAt >= CFG.lockMax then unlockHim("longest lock"); return end
  end
  if S.clock >= k.untilT and not (S.cur and S.cur.npc == k.npc) then unlockHim("his stagger / stun is over") end
end

-- the finisher, by his health after the cross: fired when the game's damage from V lands on him (with the fist), so he
-- reacts once and the 50% split uses his health after the cross
local function fireFinisher(c, why)
  if c.fired then return end
  c.fired = true
  c.firedAt = S.clock
  holdHim(c, false)
  if S.lock then S.lock.hitAt = S.clock end
  if BX.impact then pcall(BX.impact, c) end
  local npc = c.npc
  local dead = false
  pcall(function() dead = npc:IsDead() end)
  if dead then log("finisher skipped (he is down)"); return end
  local hp = healthPct(npc)
  if hp then
    if c.hp0 and c.hp0 > hp then S.drop = c.hp0 - hp end
    local knock = stuns(hp)
    local what = ("game's hit reaction, severity %d (stagger, predicted %.0f%%)"):format(c.sev, c.hpPred or -1)
    local rec = nil
    if knock then
      for _, r in ipairs(CFG.stun) do
        local has = false
        pcall(function() has = TweakDB:GetRecord(r) ~= nil end)
        if has then rec = r; break end
      end
      rec = rec or CFG.stun[#CFG.stun]
    elseif CFG.staggerEffect then rec = CFG.stagger end
    if rec then
      local ok, err = applyEffect(npc, rec)
      what = what .. " + " .. rec .. (ok and " applied" or (" FAILED: " .. tostring(err)))
    end
    c.forceStagger = not rec
    log(("finisher at %.2f s (%s): his health %.0f -> %.0f%% -> %s"):format(S.clock - c.t0, why, c.hp0 or -1, hp, what))
    pcall(openGuard, npc)
  else
    log("finisher: his health could not be read: no finisher")
  end
end

-- everything a counter changes in CTO and the game, put back
local function restoreCounter(c, why)
  if not setSeverity(nil) then log("hit reaction severity could not be put back (TweakDB)") end
  setTiming(nil)
  local ok, r = setMeleeProfile(c.prevProfile)
  if c.prevRate then strikeRate(c.prevRate) end
  if c.prevCut then fullCut(c.prevCut) end
  log(("move over (%s): CTO melee profile put back to %d (%s)"):format(why, c.prevProfile, ok and tostring(r) or "FAILED"))
end

local function finish(why)
  local c = S.cur
  if not c then return end
  holdHim(c, false)
  S.cur = nil
  if not c.fired then log("finisher not fired (" .. why .. ")") end
  log(("  the game's attack released at %.2f s | fist due %.2f s"):format(c.sentT or -1, c.hit))
  log(("  V moved %.2f m, %.2f m from him at the fist, nearest %.2f m, height held %d times (highest %+.2f m)"):format(c.moved or 0, c.hitGap or -1, c.near or -1, c.held or 0, c.high or 0))
  restoreCounter(c, why)
end

-- 1.5.0: where she must stand so that his fist is on her lead elbow at the contact: forward (fc) and to her left (sc) of
-- where she is now. His punch is stopped from this frame on, so his hand stays where it is read here
local function isMale(p)
  local g = nil
  pcall(function() g = Game.NameToString(p:GetResolvedGenderName()) end)
  return g == "Male"
end

local function planContact(p, c, handName)
  local hd = handPos(c.npc, handName == "LEFT" and "LeftHand" or "RightHand")
  if not hd then log("  his fist could not be read: no contact step"); return end
  local dx, dy = hd.x - c.v0.x, hd.y - c.v0.y
  local f, s = dx * c.ux + dy * c.uy, -dx * c.uy + dy * c.ux
  local el = c.hand == "LEFT" and -c.elbow[2] or c.elbow[2]
  local fw, sw = f - CFG.fistLen - c.elbow[1], s - el
  local fc = math.max(CFG.contactFwd[1], math.min(CFG.contactFwd[2], fw))
  local sc = math.max(-CFG.contactSide, math.min(CFG.contactSide, sw))
  -- a wall behind / beside her: she stays where she is in that direction
  local wall = false
  pcall(function()
    local a = Vector4.new(c.v0.x, c.v0.y, c.v0.z + 0.9, 1)
    local gx, gy = c.ux * fc - c.uy * sc, c.uy * fc + c.ux * sc
    local l = math.sqrt(gx * gx + gy * gy); if l < 0.02 then return end
    local k = (l + 0.35) / l
    wall = Game.GetSpatialQueriesSystem():SyncRaycastByCollisionGroup(a, Vector4.new(a.x + gx * k, a.y + gy * k, a.z, 1), cn("Static"), false, false) == true
  end)
  if wall then fc, sc = math.max(0, fc), 0 end
  c.fc, c.sc = fc, sc
  log(("  his fist %.2f m ahead, %+.2f m to her left, %.2f m up (her elbow %.2f): she moves %+.2f m, %+.2f m left to meet it, %.2f m short%s"):format(
      f, s, hd.z - c.v0.z, c.elbow[3], fc, sc, math.sqrt((fw - fc) ^ 2 + (sw - sc) ^ 2), wall and " (wall)" or ""))
end

local function startCounter(p)
  local h = S.last
  if not h or S.clock - h.t > CFG.hitAge then log("counter: no fresh enemy fist hit on V: the game's own counter plays"); return end
  local npc = h.npc
  local d = 99
  pcall(function() d = Vector4.Distance(npc:GetWorldPosition(), p:GetWorldPosition()) end)
  if d > math.min(CFG.maxPull, CFG.maxPullTop) then log(("counter: he is %.2f m away: the game's own counter plays"):format(d)); return end
  local idx = findProfile()
  if not idx then return end

  -- CTO: no attack clip, no pull of V for this counter (its knife-throw guard: attack events ignored for 0.3 s)
  local held = pcall(function() local VM = GetMod("CompleteThirdPersonOverhaul_Motion"); VM.throwAt = VM.clock; VM.throwRelAt = VM.clock end)
  if not held then once("nohold", "CTO's attack hold-off could not be set (CTO changed?): CTO may also react to the counter") end

  -- his reaction strength, set now so the game's own hit reaction at the fist is the stagger or the knockdown
  local hp0 = healthPct(npc)
  local hpPred = hp0 and (hp0 - (S.drop or CFG.dropEst)) or nil
  local sev = (hpPred and stuns(hpPred)) and CFG.sevStun or CFG.sevStagger
  local okS = setSeverity(sev)

  local prevCut = fullCut()
  local prevRate = strikeRate()   -- before the pack is picked: its own values go on top of the player's
  local prev = meleeProfile()
  local okP, rP = setMeleeProfile(idx, true)
  local code = h.hand == "LEFT" and CFG.codeB or CFG.codeA
  local rate = strikeRate(CFG.rate) or CFG.rate
  local cut = fullCut(0)
  if cut ~= 0 then log("  WARNING: melee_full_cut is " .. tostring(cut) .. ", not 0: CTO may cut the move before the fist") end
  local okK, fr = pcall(function() return Game.VMotionKatana(code) end)
  local np = npc:GetWorldPosition()
  local vp0 = p:GetWorldPosition()
  local ux, uy = np.x - vp0.x, np.y - vp0.y
  local ul = math.sqrt(ux * ux + uy * uy)
  if ul < 1e-3 then local fw = p:GetWorldForward(); ux, uy = fw.x, fw.y; ul = math.sqrt(ux * ux + uy * uy) end
  ux, uy = ux / ul, uy / ul
  local male = isMale(p)
  local body = male and CFG.male or CFG.female
  local mark = h.hand == "LEFT" and CFG.markB or CFG.markA
  local fps = CFG.clipFps * rate
  local tMark = mark[2] / fps
  local hit = tMark + (CFG.clipHit - mark[1]) / fps
  local len = tMark + (#body.travel - 1 - mark[1]) / fps
  local nT = setTiming(hit)
  local tCon, tHang = CFG.contact / fps, (CFG.contact + CFG.hang) / fps
  local okHang = hangHim(npc, tHang)
  S.cur = { npc = npc, t0 = S.clock, prevProfile = prev, from = { x = np.x, y = np.y, z = np.z }, hand = h.hand, len = len, hit = hit, fired = false,
            hp0 = hp0, hpPred = hpPred, sev = sev,
            v0 = { x = vp0.x, y = vp0.y, z = vp0.z }, ux = ux, uy = uy, mark = mark[1], tMark = tMark, fps = fps, prevRate = prevRate, prevCut = prevCut, moved = 0, held = 0, high = 0,
            stepMax = d > CFG.nearPull and CFG.stepMaxFar or CFG.stepMax,
            body = body, male = male, elbow = body.elbow, gapWant = body.hitGap,
            tCon = tCon, tHang = tHang, fc = body.travel[CFG.contact + 1], sc = 0 }
  log(("COUNTER %s: his %s hand (%s, %s) at %.2f m | profile %d -> %d (%s) | clip %d %s"):format(
      h.hand == "LEFT" and "B (right parry, left cross)" or "A (left parry, right cross)", h.hand, h.rec, h.why, d,
      prev, idx, okP and tostring(rP) or "FAILED", code, okK and ("playing, " .. tostring(fr) .. " frames") or "FAILED"))
  log(("  his health %.0f%%, predicted %.0f%% after the cross -> hit reaction severity %d %s"):format(
      hp0 or -1, hpPred or -1, sev, okS and "set" or "FAILED (TweakDB)"))
  log(("  %s V: elbow %.2f m ahead, %.2f m out, %.2f m up; %.2f m from him at the fist"):format(male and "male" or "female", body.elbow[1], body.elbow[2], body.elbow[3], body.hitGap))
  local okE, errE = pcall(planContact, p, S.cur, h.hand)
  if not okE then log("  contact FAILED: " .. tostring(errE)) end
  log(("  his punch stopped on her elbow from 0 to %.2f s (%s)"):format(tHang, okHang and "ok" or "FAILED"))
  local okL, errL = pcall(lockHim, npc, S.clock + len)
  if not okL then log("his attacks could not be locked: " .. tostring(errL)) end
  log(("  timing: strike speed %s -> %.2f, fist at %.2f s, move %.2f s, damage moved on %d record(s)"):format(
      prevRate and ("%.2f"):format(prevRate) or "?", rate, hit, len, nT))
end

-- 1.3.0: V stays facing him for the whole move (not the camera)
local function holdFacing(p, c, dt)
  local okH = pcall(function()
    local st = GetMod("CompleteThirdPersonOverhaul").state
    st.vmHoldAt = st.clock
  end)
  if not okH then once("nofacehold", "CTO's facing hold could not be set (CTO changed?): CTO may turn V toward the camera") end
  local vp, np = p:GetWorldPosition(), c.npc:GetWorldPosition()
  -- from the line, not from her sideways weave (she would turn back and forth under it)
  local dx, dy = np.x - vp.x + (c.sx or 0), np.y - vp.y + (c.sy or 0)
  local tau = CFG.faceTau
  if S.clock - c.t0 < c.tHang then dx, dy, tau = c.ux, c.uy, 0.03 end   -- 1.5.0: square on until his fist is off her elbow
  if c.tdDir then dx, dy, tau = c.tdDir.x, c.tdDir.y, 0.03 end                      -- the takedown goes where there is room
  if dx * dx + dy * dy < 0.04 then return end
  local want = -math.deg(math.atan2(dx, dy))
  local y0 = p:GetWorldYaw()
  local d = (want - y0 + 180) % 360 - 180
  if math.abs(d) < CFG.faceMinDeg then return end
  local yaw = y0 + d * math.min(1, (dt or 0.016) / tau)
  c.yaw = yaw   -- 1.4.7: placed together with her position, once a frame (placeV)
  pcall(function() GetMod("CompleteThirdPersonOverhaul").MeleeTurned(yaw) end)   -- CTO re-places its camera this frame
  if not c.faceLogged and math.abs(d) > 10 then
    c.faceLogged = true
    log(("  V turned off him by %.0f deg %.2f s in: turned back onto him"):format(d, S.clock - c.t0))
  end
end

-- 1.4.7: V's one placement a frame: the clip's own travel along the line to him (an exact spot, not steps added to
-- where she was read), never nearer to him than minGap, never above / below the slope of the ground she started on
local function placeV(p, c, t)
  local fr = t <= c.tMark and c.mark * t / c.tMark or c.mark + (t - c.tMark) * c.fps
  fr = math.max(0, math.min(#c.body.travel - 1, fr))
  local function at(tab, x) local i = math.floor(x); local a = tab[i + 1]; return a + (tab[math.min(#tab, i + 2)] - a) * (x - i) end
  local function ease(u) u = math.max(0, math.min(1, u)); return u * u * (3 - 2 * u) end
  local vp, np = p:GetWorldPosition(), c.npc:GetWorldPosition()
  local hx, hy = np.x - c.v0.x, np.y - c.v0.y
  local ahead = hx * c.ux + hy * c.uy
  if t <= c.hit or not c.aim then c.aim, c.aimS = ahead, math.max(-0.6, math.min(0.6, -hx * c.uy + hy * c.ux)) end   -- him, live until the fist
  local sway = at(c.body.side, fr) * (c.hand == "LEFT" and -1 or 1)
  local want, sd
  if fr <= CFG.contact then
    local e = ease(fr / CFG.contact)
    want, sd, sway = c.fc * e, c.sc * e, 0
  else
    local T0, TH = c.body.travel[CFG.contact + 1], c.body.travel[CFG.clipHit + 1]
    local w = ease((fr - CFG.contact - CFG.hang) / (CFG.clipHit - CFG.contact - CFG.hang))
    local more = math.max(-0.35, math.min(c.stepMax, c.aim - c.gapWant - c.fc - (TH - T0)))
    want = c.fc + at(c.body.travel, fr) - T0 + more * w + CFG.press * ease((fr - CFG.contact) / 4) * (1 - w)
    sway = sway * ease((fr - CFG.contact) / 4)
    sd = c.sc + (c.aimS - c.sc) * w
  end
  -- never nearer to him than minGap: if he stumbles toward her she gives ground (backOff m/s at most: a step, not a jump)
  want = math.min(want, math.max((c.lastWant or want) - CFG.backOff * (t - (c.lastT or t)), ahead - CFG.minGap))
  c.lastWant, c.lastT = want, t
  c.sx, c.sy = -c.uy * sway, c.ux * sway
  sd = sd + sway
  local x, y = c.v0.x + c.ux * want - c.uy * sd, c.v0.y + c.uy * want + c.ux * sd
  local lim = 0.04 + CFG.slope * math.abs(want)
  local dz = vp.z - c.v0.z
  if dz > c.high then c.high = dz end
  local z = c.v0.z + math.max(-lim, math.min(lim, dz))
  local up = dz - (z - c.v0.z) > 0.02
  local gap = math.sqrt((np.x - x) ^ 2 + (np.y - y) ^ 2)
  if not c.near or gap < c.near then c.near = gap end
  if t <= c.hit then c.hitGap = gap end
  c.moved = math.max(c.moved, want)
  c.p3, c.p2 = c.p2, c.lastX and { c.lastX, c.lastY } or nil
  c.lastX, c.lastY = x, y
  local off = math.sqrt((vp.x - x) ^ 2 + (vp.y - y) ^ 2)
  if off < 0.004 and not up and not c.yaw then return end
  if up then c.held = c.held + 1 end
  Game.GetTeleportationFacility():Teleport(p, Vector4.new(x, y, z, 1), EulerAngles.new(0, 0, c.yaw or p:GetWorldYaw()))
end

-- ---------------------------------------------------------------- the counter takedown (1.6.0)
-- Block still held CFG.tdHold s after its press: instead of the cross, the double leg. Both clips are ours and play as a
-- pair, the way the game plays its own finishers (melee_counter\takedown in this mod's archive)
local function tdSystem()
  local ok, sys = pcall(function() return Game.GetScriptableSystemsContainer():Get("McTakedownSystem") end)
  return ok and sys or nil
end
local function tdLoad(p)                             -- only the clips of the player's own V
  local sys = tdSystem(); sys:Load(isMale(p)); return sys:State()
end
local function TD(bx) if bx == "karate" then return CFG.tdKa end if bx == "judo" then return CFG.tdJu end return bx and CFG.tdBox or CFG end        -- the takedown's own numbers: the boxing one's or the double leg's
local function tdBoxHas(p, c, sys)                       -- does the boxing takedown have clips for this V and this enemy body
  local ok, b = pcall(function() return sys:Body(c.npc) end)
  return ok and CFG.tdBoxClips[(isMale(p) and "m" or "f") .. "_" .. tostring(b)] == true
end
local function ctoCore() local m = nil; pcall(function() m = GetMod("CompleteThirdPersonOverhaul") end); return m end

-- why this counter cannot become a takedown (nil = it can). The floor is looked at when it is due: V moves until then
local function tdGate(p, c, judo)
  if not CFG.tdOn then return "switched off" end
  if CFG.tdHealth <= 0 then return "takedowns are off in the settings (0%)" end
  if c.hp0 and c.hp0 > CFG.tdHealth then return ("his health %.0f%% is above the setting, %.0f%%"):format(c.hp0, CFG.tdHealth) end
  local sys = tdSystem()
  if not sys then return "the script helper is missing" end
  if not judo then c.bx = c.box and tdBoxHas(p, c, sys) or false end          -- a boxing counter takes the boxing takedown where it has clips
  if not judo and not c.bx and not BX.crossOk() then return "the double leg belongs to Default, which is off" end
  local ok, r = pcall(function() return sys:Check(p, c.npc) end)
  if not ok then return "the check failed: " .. tostring(r) end
  if r ~= "" then return r end
  local m = ctoCore()
  if not (m and type(m.TakedownMove) == "function") then return "CTO has no TakedownMove (CTO changed?)" end
  return nil
end

local function blockHeld(c)
  local b = S.block
  if c.live ~= nil then return c.live end          -- the game's own state reads it each frame
  return b.down == true
end

local function tdPress(c)                            -- when Block went down for this counter
  local at = S.block.at
  if at and c.t0 - at <= CFG.tdPressAge then return at, "seen" end
  return c.t0 - CFG.tdPressEst, "estimated"
end

-- CTO's killcam (its "Cinematic takedown camera") asks CTO's takedown module who, where and when. While our pair plays
-- these three answers are ours; everything CTO had is put back after it
local CAM_MOD = "CompleteThirdPersonOverhaul_Takedowns"
local function mixBack(k)                            -- the player's own mix (also as soon as the overlay opens: CTO saves its settings when that closes)
  if k and k.mix then pcall(function() ctoCore().cfg.cineMix = k.mix end); k.mix = nil end
end
local function camOff()
  local k = S.cam
  if not k then return end
  S.cam = nil
  log(("  killcam: the player turned it %.0f deg and tilted it %.0f deg"):format(math.deg(k.turned or 0), math.deg(k.tilted or 0)))
  pcall(function() for n, f in pairs(k.old) do k.mod[n] = f end end)
  mixBack(k)
end
-- the player turns the killcam: CTO's shot stands where it was planned, gives the mouse only the share its mix leaves and
-- holds the up / down. CTO's own gameplay camera already follows mouse and stick during the move; what it turned since
-- the last frame goes into the shot too, so both turn together (and the swing back has nothing to catch up)
local function camTurn(k, st)
  local C = st.cine
  if not C then k.src = nil; return end
  local src, a = nil, nil
  if st.tdL and not st.tdL.m3 and st.tdL.m then src, a = "orbit", st.tdL.m
  elseif st.m3seg and st.m3cam then src, a = "360", math.rad(st.m3cam) end
  if src and src == k.src then
    local da = math.atan2(math.sin(a - k.a), math.cos(a - k.a))
    if da ~= 0 then C.phi0 = C.phi0 + da; k.turned = (k.turned or 0) + math.abs(da) end
  end
  k.src, k.a = src, a
  if C.pitch0 and st.camPitch and C.R and C.H and C.lookH then
    if k.shot ~= C then k.shot, k.L, k.el = C, math.sqrt(C.R ^ 2 + (C.H - C.lookH) ^ 2), math.atan2(C.H - C.lookH, C.R) end
    local dp = st.camPitch - C.pitch0
    if dp ~= 0 then
      C.pitch0 = st.camPitch
      k.el = math.max(math.rad(CFG.tdCamMin), math.min(math.rad(CFG.tdCamMax), k.el - dp)); k.tilted = (k.tilted or 0) + math.abs(dp)
    end
    if k.tilted then                                  -- never under the floor
      C.H, C.R = math.max(C.lookH + k.L * math.sin(k.el), (k.low or 0) + 0.25), k.L * math.cos(k.el)
    end
  end
end

local function camOn(p, d)
  camOff()
  local ok, err = pcall(function()
    local mod = GetMod(CAM_MOD)
    assert(mod and mod.GetMoveState and mod.GetVictim and mod.GetPairCentre, "CTO's takedown module does not answer")
    local k = { mod = mod, p = p, d = d, old = { GetMoveState = mod.GetMoveState, GetVictim = mod.GetVictim, GetPairCentre = mod.GetPairCentre } }
    S.cam = k
    mod.GetMoveState = function()
      local okT, errT = pcall(camTurn, k, ctoCore().state)
      if not okT then once("camturn", "the killcam could not be turned (CTO changed?): " .. tostring(errT)) end
      return { phase = d.t1 and "in_ws" or "start", running = S.td == d, pairStarted = d.t1 ~= nil, tWs = d.t1 and S.clock - d.t1 or nil, tag = d.tag, view = "tpp",
               clipLength = TD(d.bx).tdLen, move = d.bx and "mc_boxing" or "mc_double_leg", tails = 0, killAt = TD(d.bx).tdKill, runin = false }
    end
    mod.GetVictim = function() return d.npc end
    mod.GetPairCentre = function()
      local a, b = p:GetWorldPosition(), d.npc:GetWorldPosition()
      local t = d.t1 and S.clock - d.t1 or 0
      local function e(u) u = math.max(0, math.min(1, u)); return u * u * (3 - 2 * u) end
      local low = TD(d.bx).tdCamLow * (e((t - 0.6) / 0.6) - e((t - TD(d.bx).tdCamUp) / 0.8))          -- the shot goes down to the floor with them, and up with her
      k.low = low
      return Vector4.new((a.x + b.x) / 2, (a.y + b.y) / 2, (a.z + b.z) / 2 - low, 1)
    end
    local cfg = ctoCore().cfg
    if cfg and cfg.cineTd ~= false and not S.uiOpen and (cfg.cineMix or 0.5) < CFG.tdCamMix then k.mix = cfg.cineMix or 0.5; cfg.cineMix = CFG.tdCamMix end
    log(("  killcam: CTO's cinematic takedown camera %s, mix %.2f for this move (yours: %.2f)"):format(cfg and cfg.cineTd == false and "is OFF in CTO" or "on", cfg and cfg.cineMix or -1, k.mix or cfg and cfg.cineMix or -1))
  end)
  if not ok then log("  killcam not available: " .. tostring(err)); camOff() end
end
local function camTick()                             -- CTO's shot swings out after the move: our answers stay until it has
  local k = S.cam
  if not k or S.td == k.d then return end
  k.t0 = k.t0 or S.clock
  local st = ctoCore() and ctoCore().state
  if S.clock - k.t0 > 2 or (S.clock - k.t0 > 0.1 and st and st.cine == nil) then camOff() end
end

-- is there room, on which slope, and does V have to turn a little for it. Asked once, when the hold is clear
local function tdPlan(p, c, own)
  if not own and BX.ju.on(isMale(p)) then                 -- Judo is on: its throw, in turns with the takedown of the counter that is playing
    local other = BX.crossOk() or c.box == true
    local first = other and BX.pick({ "own", "judo" }, BX.ju.last) or "judo"
    for _, n in ipairs(first == "judo" and { "judo", "own" } or { "own", "judo" }) do
      local ok = false
      if n == "judo" then
        local done, why = pcall(BX.ju.plan, p, c, tdGate)
        ok = done and why == nil
        if not done then why = "the check failed: " .. tostring(why) end
        if why then log(("judo takedown not possible (%s)"):format(why)) end
      elseif other then ok = tdPlan(p, c, true) end
      if ok then BX.ju.last = n; return true end
    end
    return false
  end
  local why = tdGate(p, c)
  local sys = tdSystem()
  if not why then
    local ok, r = pcall(function() return sys:Plan(p, c.ux, c.uy) end)
    if not ok then why = "the floor check failed: " .. tostring(r) elseif r ~= "" then why = r end
  end
  if why then log(("TAKEDOWN not possible (%s): the cross plays"):format(why)); return false end
  local turn = sys:Turn()
  local a = math.rad(turn)
  local body = sys:Body(c.npc)
  c.plan = { slope = sys:Slope(), turn = turn, at = S.clock, body = body, bx = c.bx, tag = ("mc_%s_%s_%s_%s%d"):format(c.bx and "bx" or "dl", isMale(p) and "m" or "f", body, c.hand == "LEFT" and "b" or "a", sys:Slope()) }
  if turn ~= 0 then c.tdDir = { x = c.ux * math.cos(a) - c.uy * math.sin(a), y = c.ux * math.sin(a) + c.uy * math.cos(a) } end
  log(("  ground: slope %+.2f m per metre, where he lies at most %+.2f m off it, V turns %.0f deg -> %s"):format((c.plan.slope - 6) * 0.04, sys:Off(), turn, c.plan.tag))
  return true
end

local function tdStart(p, c)
  if BX.ka.solo then BX.ka.soloEnd("a new pair") end
  if BX.ju.solo then BX.ju.soloEnd("a new pair") end
  local sys, m = tdSystem(), ctoCore()
  local t = S.clock - c.t0
  local look = "?"; pcall(function() look = sys:Look(p, c.npc) end)
  log(("TAKEDOWN %.2f s into the counter: %s"):format(t, look))
  holdHim(c, false)
  pcall(function() if c.npc:HasIndividualTimeDilation(cn(HANG)) then c.npc:UnsetIndividualTimeDilation(cn("None")) end end)
  pcall(function() m.TakedownMove(true) end)
  if c.plan.bx == "judo" then BX.ka.finisherKO(false) end          -- the finisher's own knock-out comes about 2.35 s in, before the break
  local ok, r = pcall(function() return sys:Start(p, c.npc, cn(c.plan.tag)) end)
  if not ok or r ~= "" then
    pcall(function() sys:Unprotect(p, c.npc) end)
    pcall(function() m.TakedownMove(false, "not started") end)
    log("  the pair did not start (" .. tostring(r) .. "): the cross plays"); return false
  end
  if S.lock then S.lock.untilT = S.clock + TD(c.plan.bx).tdLen + 3 end
  local vp, np = p:GetWorldPosition(), c.npc:GetWorldPosition()
  S.td = { npc = c.npc, c = c, t0 = S.clock, phase = "wait", tag = c.plan.tag, body = c.plan.body, bx = c.plan.bx, beat = 1, blood = 1, cry = 1, prot = S.clock, v = vp, n = np, mark = 1, n0 = { x = np.x, y = np.y }, worstV = 0, worstN = 0, worstDt = 0 }
  S.cur = nil
  if S.td.bx ~= "karate" then camOn(p, S.td) end      -- a counter keeps the gameplay camera
  return true
end

local function tdRestore(d)                          -- what the counter had changed in CTO and the game
  if d.restored then return end
  d.restored = true
  pcall(function() Game.VMotionKatana(-1) end)
  restoreCounter(d.c, "takedown")
end

local function tdKnockOut(p, d, why)
  if d.ko then return end
  d.ko = S.clock
  local ok, r = pcall(function() return tdSystem():KnockOut(p, d.npc) end)
  d.boss = ok and r == "boss"
  if d.boss then log(("  his health is gone (%s): the game beats him its own way"):format(why)); return end
  if d.bx == "judo" then local f = CFG.tdJu.outFace; pcall(function() tdSystem():Face(d.npc, f[1], f[2]) end) end
  log(("  knocked out (%s): %s"):format(why, ok and (r == "" and "ok" or r) or ("FAILED: " .. tostring(r))))
end

local function tdEnd(p, why)
  local d = S.td
  if not d then return end
  S.td = nil
  tdRestore(d)
  local sys = tdSystem()
  if d.t1 and not d.ko and S.clock - d.t1 >= TD(d.bx).tdDown and p then tdKnockOut(p, d, "cut short on the ground") end
  if d.ko and not d.letGo then d.letGo = true; pcall(function() if sys:InPair(d.npc) then sys:LetGo(d.npc) end end) end
  pcall(function() sys:Unprotect(p, d.npc) end)
  if d.bx == "karate" then pcall(BX.ka.done, d, sys) end
  if d.bx == "judo" and p then pcall(function() sys:JudoGuard(p, 0) end) end
  pcall(function() ctoCore().TakedownMove(false, "Melee Counterattack") end)
  pcall(unlockHim, "the takedown is over")
  if d.t1 then log(d.early and ("  he was limp for %d frames of his clip"):format(d.early) or "  his clip played to the knock-out: never limp") end
  log(("TAKEDOWN over (%s) %.2f s after the pair began | biggest move in one frame: V %.2f m, he %.2f m | longest frame %.0f ms"):format(
      why, d.t1 and S.clock - d.t1 or -1, d.worstV, d.worstN, d.worstDt * 1000))
  if d.boss and not d.beaten then pcall(function() d.beaten = sys:BossDown(d.npc) ~= "" end); if not d.beaten then log("  the game did not let him be beaten yet (story): he fights on") end end
  if d.ko then S.after = { npc = d.npc, t0 = S.clock, n = 0 } end
end

-- 1.6.0: a slow motion that starts during the takedown ran the pair fast (world x0.30, V x3.33): cancelled, and named
local SLOW = { deflect = true, EvasionStreak = true, GhxstEdgeOverdrive = true, BL_CoolLevel100 = true, STForesight = true,
  SncTimewarp = true, sandevistan = true, kereznikov = true, kerenzikov = true, cto_td_hit = true, cto_pack_fx = true, DE_DeadEye = true }
local function tdWatchTime()       -- learn the name of any slow motion a script starts
  pcall(function() Observe("TimeSystem", "SetTimeDilation", function(_, reason) pcall(function()
    local n = Game.NameToString(reason)
    if n and n ~= "" then SLOW[n] = true; if S.td then log("  a slow motion was asked for: " .. n) end end
  end) end) end)
end
local function tdKeepSpeed(p, d)
  local ts = Game.GetTimeSystem()
  local act, dil = ts:IsTimeDilationActive(), p:GetTimeDilationValue()
  if not act and math.abs(dil - 1) < 0.01 then return end
  local world, names = act and ts:GetActiveTimeDilation() or 1, {}
  for r in pairs(SLOW) do
    if ts:IsTimeDilationActive(cn(r)) then names[#names + 1] = r; ts:UnsetTimeDilation(cn(r), cn("None")) end
  end
  pcall(function() ts:UnsetTimeDilationOnLocalPlayerZero(cn("None")) end)
  pcall(function() ts:SetIgnoreTimeDilationOnLocalPlayerZero(false) end)
  if math.abs(dil - 1) >= 0.01 then pcall(function() p:UnsetIndividualTimeDilation(cn("None")) end) end
  if (d.slowN or 0) < 6 then
    d.slowN = (d.slowN or 0) + 1
    log(("  slow motion in the takedown, %.2f s in: world x%.2f, V x%.2f, named: %s | after: world %s, V x%.2f"):format(S.clock - d.t0, world, dil,
      #names > 0 and table.concat(names, ", ") or "unknown", ts:IsTimeDilationActive() and ("x%.2f"):format(ts:GetActiveTimeDilation()) or "normal", p:GetTimeDilationValue()))
  end
end

local function tdTick(p, dt)
  local d = S.td
  if not d then return end
  do local ok, err = pcall(tdKeepSpeed, p, d); if not ok then once("tdslow", "the slow motion check failed: " .. tostring(err)) end end
  local sys = tdSystem()
  local st = ctoCore().state
  st.xnTdChk = st.clock + 1                          -- CTO's check "is a move of my own running": this one is ours
  if S.clock - d.prot > 2.5 and not d.free then d.prot = S.clock; pcall(function() sys:Protect(p, nil) end) end   -- V's only: renewing his let the game switch his ragdoll back on
  local inV, inN = sys:InPair(p), sys:InPair(d.npc)
  local dead = false
  pcall(function() dead = d.npc:IsDead() end)
  if d.phase == "wait" then
    if inV and inN then
      d.phase, d.t1 = "run", S.clock
      st.xnTdLive, st.xnTdPose = true, true          -- V's body goes to the pair now (CTO would wait for its own module)
      pcall(function() ctoCore().plugTpp(p) end)
      tdRestore(d)
      local np = d.npc:GetWorldPosition()
      log(("  the pair began %.3f s after the start, he slid %.2f m into it | %s"):format(S.clock - d.t0,
          math.sqrt((np.x - d.n0.x) ^ 2 + (np.y - d.n0.y) ^ 2), tostring(sys:Look(p, d.npc))))
    elseif S.clock - d.t0 > CFG.tdWait then
      log(("  the pair never began (V in it: %s, he: %s)"):format(tostring(inV), tostring(inN)))
      if inV then pcall(function() sys:LetGoV(p) end) end
      if inN then pcall(function() sys:LetGo(d.npc) end) end
      tdEnd(p, "no pair")
    end
    return
  end
  local t = S.clock - d.t1
  local vp, np = p:GetWorldPosition(), d.npc:GetWorldPosition()
  if t > 0.25 then
    d.worstV = math.max(d.worstV, math.sqrt((vp.x - d.v.x) ^ 2 + (vp.y - d.v.y) ^ 2))
    d.worstN = math.max(d.worstN, math.sqrt((np.x - d.n.x) ^ 2 + (np.y - d.n.y) ^ 2))
    d.worstDt = math.max(d.worstDt, dt)
  end
  d.v, d.n = vp, np
  local bt = TD(d.bx).tdBeats[d.beat]                     -- the camera feels the collision, the floor and every punch (CTO's own camera beat)
  if bt and t >= bt[1] then d.beat = d.beat + 1; pcall(function() st.vmImpact(bt[2], bt[3]) end) end
  local bl = TD(d.bx).tdBlood[d.blood]                    -- from punch 3 on: the spray as the fist lands, the stain as it comes off his face
  while bl and t >= bl.at do
    d.blood = d.blood + 1
    if d.bleeds == nil then d.bleeds = sys:Bleeds(d.npc) == true end
    local okB, r, what
    if bl.fx then
      if d.bleeds then what = bl.fx else what = bl.cyber end
      if what then okB, r = pcall(function() return sys:Spray(d.npc, cn(what)) end) end
    elseif d.bleeds and not (bl.once and BX.ka.stained(d.npc, bl.name)) then
      what = "blood on him: " .. bl.name
      local side = d.c.hand == "LEFT" and -1 or 1      -- his left punch: the mirrored pair
      okB, r = pcall(function() return sys:Stain(d.npc, cn(bl.slot), bl.stain, bl.x, bl.y - ((CFG.tdDepth[d.body] or {})[bl.deep] or 0), bl.z * side, CFG.tdBloodStay) end)
    end
    if what then log(("  %.3f s %s (due %.3f): %s"):format(t, what, bl.at, okB and (r == "" and "ok" or tostring(r)) or ("FAILED: " .. tostring(r)))) end
    bl = TD(d.bx).tdBlood[d.blood]
  end
  local cr = (d.body == "mb" or d.body == "mm") and TD(d.bx).tdCries[d.cry]          -- men and women share these bodies: the cry is picked here
  if cr and t >= cr[1] then
    d.cry = d.cry + 1
    local okC, rC = pcall(function() return sys:Cry(d.npc, cr[2]) end)
    if not okC then once("tdcry", "his cry could not be played: " .. tostring(rC)) end
  end
  local mk = TD(d.bx).tdMarks[d.mark]
  if mk and t >= mk[1] then
    d.mark = d.mark + 1
    log(("  %.3f s %s | %s | in the pair: V %s, he %s"):format(t, mk[2], tostring(sys:Look(p, d.npc)), tostring(inV), tostring(inN)))
  end
  if d.bx == "karate" then BX.ka.tick(p, d, t, sys) end
  if d.bx == "judo" then BX.ju.tick(p, d, t, sys) end
  if not d.ko and not d.down then
    local h = sys:HoldTick(d.npc)
    if h ~= "" and h ~= d.held then log(h == "limp" and ("  HE WENT LIMP BY HIMSELF %.2f s in: put back into the clip"):format(t) or ("  something switched his ragdoll on %.2f s in: off again"):format(t)) end
    if h == "limp" then d.early = (d.early or 0) + 1 elseif d.held == "limp" then log(("  back in the clip %.2f s in"):format(t)) end
    d.held = h
  end
  if dead and not d.down then pcall(function() sys:LetGoV(p) end); tdEnd(p, "he died"); return end
  if t >= TD(d.bx).tdKo and not d.ko then tdKnockOut(p, d, ("%.2f s in"):format(t)) end
  BX.limp(d, sys, inN)
  if d.bx == "karate" and d.free and not d.down and t < TD(d.bx).tdLen - 0.05 and (not inV or d.leftAt and S.clock - d.leftAt > 0.1) and sys:InPair(d.npc) then
    BX.ka.goSolo(p, d, sys); return
  end
  if d.bx == "judo" and d.left and not d.ko and (not inV or S.clock - d.leftAt > 0.1) and sys:InPair(d.npc) then BX.ju.goSolo(p, d); return end
  if not inV then tdEnd(p, t >= math.min(TD(d.bx).tdKo, TD(d.bx).tdLen - 0.25) and "done" or "V left it early"); return end
  if t > TD(d.bx).tdLen + 0.6 then pcall(function() sys:LetGoV(p) end); tdEnd(p, "V's clip did not end by itself") end
end

-- he must stay down: read for 15 s
local function tdAfter()
  local a = S.after
  if not a then return end
  local t = S.clock - a.t0
  if t < a.n * 1.5 then return end
  a.n = a.n + 1
  local ok, r = pcall(function() return tdSystem():After(a.npc) end)
  log(("  %.1f s after: %s"):format(t, ok and r or tostring(r)))
  if t > 15 or not ok or r == "gone" then S.after = nil end
end

-- ---------------------------------------------------------------- the boxing counter (test): duck, weave, hook
-- V's clip starts at the perfect block, and his punch waits until V is under it (0.14 s at most). Every perfect block plays the
-- same hook, gut punches and rising punches too. The early duck on his wind-up (BX.early) is off: in the 2026-12-16 14-20-57
-- recording 8 ducks started that no perfect block followed, V bobbing down and snapping back up
BX = { near = {}, hands = {},
  profileId = "melee_counter_boxing", frames = 129, fps = 90, clipHit = 61, pass = 13 / 90,
  early = false, press = 0.22, armSpeed = 4.5, armLead = 0.8, armD = 1.5, maxD = 1.6, scan = 2.4, noHit = 0.34, noBlock = 0.06, home = 0.06,
  turnMax = 35, backMax = 0.35, gapMin = 0.66,
  -- his head joint at the hit, seen from V (m ahead, to V's left), and where V's body goes (from the approved previews)
  female = { L = { head = { 0.744, -0.070 }, travel = { 0.001, -0.005, -0.013, -0.023, -0.035, -0.048, -0.061, -0.074, -0.086, -0.097, -0.106, -0.114, -0.118, -0.119, -0.118, -0.115, -0.111, -0.106, -0.101, -0.097, -0.093, -0.090, -0.088, -0.086, -0.084, -0.082, -0.080, -0.077, -0.075, -0.072, -0.069, -0.066, -0.063, -0.059, -0.056, -0.052, -0.048, -0.045, -0.041, -0.038, -0.035, -0.032, -0.029, -0.026, -0.023, -0.019, -0.015, -0.010, -0.005, 0.001, 0.008, 0.014, 0.021, 0.028, 0.035, 0.042, 0.050, 0.058, 0.066, 0.074, 0.079, 0.082, 0.082, 0.081, 0.080, 0.077, 0.075, 0.073, 0.071, 0.068, 0.064, 0.060, 0.056, 0.052, 0.048, 0.044, 0.040, 0.037, 0.034, 0.031, 0.028, 0.026, 0.024, 0.022, 0.020, 0.018, 0.016, 0.014, 0.013, 0.011, 0.010, 0.009, 0.007, 0.006, 0.005, 0.004, 0.003, 0.002, 0.001, 0.000, -0.001, -0.001, -0.002, -0.003, -0.003, -0.003, -0.004, -0.004, -0.004, -0.004, -0.004, -0.004, -0.004, -0.003, -0.003, -0.003, -0.003, -0.002, -0.002, -0.002, -0.001, -0.001, -0.001, -0.001, 0.000, 0.000, 0.000, 0.000, 0.000 }, side = { 0.000, -0.002, -0.004, -0.008, -0.012, -0.017, -0.021, -0.025, -0.029, -0.033, -0.035, -0.037, -0.037, -0.036, -0.035, -0.032, -0.029, -0.025, -0.021, -0.016, -0.011, -0.006, 0.001, 0.009, 0.017, 0.025, 0.033, 0.040, 0.046, 0.051, 0.054, 0.057, 0.059, 0.061, 0.061, 0.062, 0.062, 0.062, 0.061, 0.060, 0.059, 0.057, 0.054, 0.052, 0.049, 0.046, 0.043, 0.040, 0.038, 0.035, 0.032, 0.029, 0.027, 0.024, 0.021, 0.018, 0.014, 0.011, 0.008, 0.005, 0.002, 0.000, -0.001, -0.002, -0.003, -0.004, -0.004, -0.005, -0.005, -0.005, -0.004, -0.004, -0.003, -0.003, -0.002, -0.001, -0.001, 0.000, 0.000, 0.001, 0.001, 0.001, 0.001, 0.001, 0.001, 0.001, 0.001, 0.001, 0.001, 0.001, 0.001, 0.001, 0.001, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000 } }, R = { head = { 0.743, 0.131 }, travel = { 0.001, -0.005, -0.012, -0.021, -0.032, -0.043, -0.055, -0.067, -0.078, -0.090, -0.100, -0.109, -0.117, -0.122, -0.127, -0.130, -0.133, -0.135, -0.138, -0.141, -0.145, -0.150, -0.157, -0.164, -0.172, -0.180, -0.187, -0.192, -0.195, -0.196, -0.195, -0.191, -0.186, -0.180, -0.172, -0.164, -0.154, -0.145, -0.134, -0.123, -0.109, -0.094, -0.079, -0.063, -0.047, -0.033, -0.021, -0.010, -0.002, 0.004, 0.008, 0.012, 0.016, 0.019, 0.023, 0.028, 0.034, 0.040, 0.046, 0.051, 0.055, 0.057, 0.057, 0.056, 0.054, 0.052, 0.051, 0.049, 0.047, 0.045, 0.043, 0.040, 0.038, 0.035, 0.033, 0.030, 0.028, 0.025, 0.023, 0.021, 0.020, 0.018, 0.017, 0.015, 0.014, 0.013, 0.011, 0.010, 0.009, 0.008, 0.007, 0.006, 0.005, 0.004, 0.004, 0.003, 0.002, 0.001, 0.001, 0.000, 0.000, -0.001, -0.001, -0.002, -0.002, -0.002, -0.002, -0.003, -0.003, -0.003, -0.003, -0.003, -0.002, -0.002, -0.002, -0.002, -0.002, -0.002, -0.001, -0.001, -0.001, -0.001, -0.001, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000 }, side = { 0.000, 0.000, 0.001, 0.002, 0.003, 0.004, 0.006, 0.006, 0.007, 0.007, 0.006, 0.004, 0.000, -0.004, -0.010, -0.017, -0.024, -0.032, -0.039, -0.046, -0.053, -0.058, -0.064, -0.069, -0.074, -0.079, -0.083, -0.087, -0.091, -0.094, -0.097, -0.099, -0.100, -0.101, -0.102, -0.103, -0.103, -0.104, -0.104, -0.105, -0.106, -0.108, -0.109, -0.110, -0.110, -0.109, -0.108, -0.104, -0.099, -0.093, -0.086, -0.077, -0.069, -0.060, -0.052, -0.044, -0.035, -0.025, -0.016, -0.008, -0.001, 0.003, 0.005, 0.006, 0.006, 0.006, 0.006, 0.007, 0.007, 0.006, 0.006, 0.005, 0.005, 0.004, 0.003, 0.002, 0.002, 0.001, 0.001, 0.000, 0.000, 0.000, 0.000, 0.000, -0.001, -0.001, -0.001, -0.001, -0.001, -0.001, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000 } } },
  male   = { L = { head = { 0.804, -0.070 }, travel = { 0.001, -0.005, -0.012, -0.022, -0.033, -0.045, -0.057, -0.069, -0.081, -0.091, -0.100, -0.107, -0.111, -0.112, -0.111, -0.108, -0.104, -0.100, -0.095, -0.091, -0.087, -0.085, -0.083, -0.081, -0.079, -0.077, -0.075, -0.073, -0.071, -0.068, -0.065, -0.062, -0.059, -0.056, -0.052, -0.049, -0.046, -0.042, -0.039, -0.036, -0.033, -0.030, -0.028, -0.025, -0.022, -0.018, -0.014, -0.010, -0.005, 0.001, 0.007, 0.013, 0.020, 0.026, 0.033, 0.039, 0.047, 0.055, 0.062, 0.069, 0.074, 0.077, 0.077, 0.076, 0.075, 0.072, 0.071, 0.069, 0.066, 0.063, 0.060, 0.056, 0.053, 0.049, 0.045, 0.041, 0.038, 0.034, 0.032, 0.029, 0.027, 0.024, 0.022, 0.020, 0.018, 0.016, 0.015, 0.013, 0.012, 0.010, 0.009, 0.008, 0.007, 0.006, 0.005, 0.004, 0.003, 0.002, 0.001, 0.000, -0.001, -0.001, -0.002, -0.003, -0.003, -0.003, -0.003, -0.004, -0.004, -0.004, -0.004, -0.004, -0.003, -0.003, -0.003, -0.003, -0.003, -0.002, -0.002, -0.002, -0.001, -0.001, -0.001, -0.001, -0.001, 0.000, 0.000, 0.000, 0.000 }, side = { 0.000, -0.001, -0.004, -0.008, -0.011, -0.016, -0.020, -0.024, -0.028, -0.031, -0.033, -0.035, -0.035, -0.034, -0.032, -0.030, -0.027, -0.023, -0.019, -0.015, -0.011, -0.005, 0.001, 0.008, 0.016, 0.023, 0.031, 0.037, 0.043, 0.048, 0.051, 0.054, 0.056, 0.057, 0.058, 0.058, 0.058, 0.058, 0.057, 0.056, 0.055, 0.053, 0.051, 0.048, 0.046, 0.043, 0.040, 0.038, 0.035, 0.033, 0.030, 0.028, 0.025, 0.022, 0.019, 0.017, 0.014, 0.010, 0.007, 0.004, 0.002, 0.000, -0.001, -0.002, -0.003, -0.003, -0.004, -0.004, -0.004, -0.004, -0.004, -0.004, -0.003, -0.002, -0.002, -0.001, -0.001, 0.000, 0.000, 0.000, 0.001, 0.001, 0.001, 0.001, 0.001, 0.001, 0.001, 0.001, 0.001, 0.001, 0.001, 0.001, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000 } }, R = { head = { 0.803, 0.131 }, travel = { 0.001, -0.004, -0.012, -0.020, -0.030, -0.041, -0.052, -0.063, -0.074, -0.084, -0.094, -0.103, -0.110, -0.115, -0.119, -0.122, -0.125, -0.127, -0.129, -0.132, -0.136, -0.141, -0.147, -0.155, -0.162, -0.169, -0.175, -0.180, -0.184, -0.185, -0.183, -0.180, -0.175, -0.169, -0.162, -0.154, -0.145, -0.136, -0.126, -0.115, -0.103, -0.089, -0.074, -0.059, -0.045, -0.031, -0.019, -0.010, -0.002, 0.003, 0.008, 0.011, 0.015, 0.018, 0.022, 0.026, 0.031, 0.037, 0.043, 0.048, 0.051, 0.053, 0.053, 0.052, 0.051, 0.049, 0.047, 0.046, 0.044, 0.042, 0.040, 0.038, 0.035, 0.033, 0.030, 0.028, 0.026, 0.024, 0.022, 0.020, 0.018, 0.017, 0.015, 0.014, 0.013, 0.012, 0.010, 0.009, 0.008, 0.007, 0.006, 0.006, 0.005, 0.004, 0.003, 0.003, 0.002, 0.001, 0.001, 0.000, -0.001, -0.001, -0.001, -0.002, -0.002, -0.002, -0.002, -0.003, -0.003, -0.003, -0.003, -0.003, -0.002, -0.002, -0.002, -0.002, -0.002, -0.002, -0.001, -0.001, -0.001, -0.001, -0.001, -0.001, 0.000, 0.000, 0.000, 0.000, 0.000 }, side = { 0.000, 0.000, 0.001, 0.002, 0.003, 0.004, 0.005, 0.006, 0.006, 0.006, 0.005, 0.003, 0.000, -0.004, -0.009, -0.016, -0.022, -0.030, -0.037, -0.043, -0.049, -0.055, -0.060, -0.065, -0.070, -0.074, -0.078, -0.082, -0.085, -0.088, -0.091, -0.093, -0.094, -0.095, -0.096, -0.096, -0.097, -0.097, -0.098, -0.099, -0.100, -0.101, -0.102, -0.103, -0.103, -0.103, -0.101, -0.098, -0.093, -0.087, -0.080, -0.073, -0.065, -0.056, -0.048, -0.041, -0.033, -0.024, -0.015, -0.008, -0.001, 0.003, 0.005, 0.006, 0.006, 0.006, 0.006, 0.006, 0.006, 0.006, 0.006, 0.005, 0.004, 0.004, 0.003, 0.002, 0.002, 0.001, 0.001, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, -0.001, -0.001, -0.001, -0.001, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000 } } } }

-- ---------------------------------------------------------------- the Karate counter
BX.ka = {}
-- the floor under a point, nil = none near
-- true = this blood is on him already
BX.ka.stains = {}
function BX.ka.stained(npc, name)
  local ok, id = pcall(function() return tostring(npc:GetEntityID().hash) .. name end)
  if not ok then return false end
  local at = BX.ka.stains[id]
  if at and S.clock >= at and S.clock - at < CFG.tdBloodStay then return true end
  BX.ka.stains[id] = S.clock
  return false
end
function BX.ka.ground(w)
  local best
  for _, g in ipairs({ "Static", "Terrain" }) do
    pcall(function()
      local hit, res = Game.GetSpatialQueriesSystem():SyncRaycastByCollisionGroup(Vector4.new(w.x, w.y, w.z + 0.8, 1), Vector4.new(w.x, w.y, w.z - 1.2, 1), g, false, false)
      if hit and res and (not best or res.position.z > best) then best = res.position.z end
    end)
  end
  return best
end
-- the most the floor differs from the slope of the clip on his way (V facing F, he lands 1.7 m ahead, 0.85 m to side s; slope: 6 = flat)
function BX.ka.uneven(o, F, s, slope)
  local dx, dy, m = math.cos(F), math.sin(F), 0
  local ex, ey = dx * 1.7 + dy * 0.85 * s, dy * 1.7 - dx * 0.85 * s
  for _, d in ipairs({ 0.5, 0.75, 1.0 }) do
    local g = BX.ka.ground({ x = o.x + ex * d, y = o.y + ey * d, z = o.z })
    m = math.max(m, g and math.abs(g - o.z - (slope - 6) * 0.04 * 1.7 * d) or 1)
  end
  return m
end
-- nil = it can play against him now, else why not (asked once, at the perfect block)
function BX.ka.no(p, h)
  if not (S.stance == 0 or S.karate) then return "off" end
  local K, sys = CFG.tdKa, tdSystem()
  if S.clock - h.t > CFG.hitAge then return "no fresh punch" end
  if not sys then return "the script helper is missing" end
  local side = h.hand == "LEFT" and "b" or "a"
  local body = sys:Body(h.npc)
  local set = (isMale(p) and "m" or "f") .. "_" .. tostring(body)
  if not CFG.kaClips[set .. "_" .. side] then return "no clip for " .. set .. ", his " .. h.hand .. " hand" end
  local st = sys:KarateState(); if st ~= "loaded" then return "the files are " .. tostring(st) end
  local np, vp = h.npc:GetWorldPosition(), p:GetWorldPosition()
  local dx, dy = np.x - vp.x, np.y - vp.y
  local d = math.sqrt(dx * dx + dy * dy)
  if d < K.near or d > math.min(K.far, CFG.maxPull) then return ("he is %.2f m away"):format(d) end
  local r = sys:Check(p, h.npc); if r ~= "" then return r end
  local m = ctoCore(); if not (m and type(m.TakedownMove) == "function") then return "CTO has no TakedownMove (CTO changed?)" end
  local s = side == "b" and 1 or -1
  local at = K.root[body]
  local F = math.atan2(dy, dx) - math.atan2(at[2] * s, at[1])       -- V's facing: he then stands where the clip has him
  local best, bF, bg, bS, first
  for _, g in ipairs({ 0, 5, -5, 10, -10, 15, -15, 20, -20 }) do
    local f = F + math.rad(g)
    r = sys:KarateRoom(p, math.cos(f), math.sin(f), s); first = first or r
    if r == "" then
      local sl = sys:Slope()
      local score = BX.ka.uneven(vp, f, s, sl) + 0.003 * math.abs(g)
      if not best or score < best then best, bF, bg, bS = score, f, g, sl end
    end
  end
  if not bF then return first end
  if bg ~= 0 then log(("  V turned %d degrees for flatter ground"):format(bg)) end
  F = bF
  h.ka = { tag = "mc_ka_" .. set .. "_" .. side .. bS, slope = bS, body = body, F = F, d = d, ux = dx / d, uy = dy / d }
  return nil
end
-- at the perfect block: V turned to him, his punch held; the pair starts two frames later
function BX.ka.finisherKO(on)
  local ok, err = pcall(function()
    local id = on and "BaseStatusEffect.Unconscious" or "BaseStatusEffect.HitReactionTBHCooldown"
    assert(TweakDB:GetRecord(id), id .. " is missing")
    TweakDB:SetFlat("Effectors.PlayerFistsFinisher.statusEffect", TweakDBID.new(id))
    TweakDB:Update("Effectors.PlayerFistsFinisher")
  end)
  BX.ka.koOff = not on and S.clock or nil
  if not ok then log("  the finisher's knock-out could not be switched " .. (on and "on" or "off") .. ": " .. tostring(err)) end
end
function BX.ka.start(p, h)
  BX.ka.finisherKO(false)
  local k = h.ka
  pcall(function() local VM = GetMod("CompleteThirdPersonOverhaul_Motion"); VM.throwAt = VM.clock; VM.throwRelAt = VM.clock end)
  local vp = p:GetWorldPosition()
  local c = { karate = true, npc = h.npc, hand = h.hand, t0 = S.clock, prevProfile = meleeProfile(), prevRate = strikeRate(), prevCut = fullCut(), ux = k.ux, uy = k.uy, hp0 = healthPct(h.npc),
              plan = { slope = k.slope, turn = 0, at = S.clock, body = k.body, bx = "karate", tag = k.tag } }
  BX.ka.ask = { c = c, n = 0 }
  hangHim(h.npc, 0.25)
  local okL, errL = pcall(lockHim, h.npc, S.clock + CFG.tdKa.tdLen + 3)
  if not okL then log("his attacks could not be locked: " .. tostring(errL)) end
  local yaw = math.deg(k.F) - 90
  pcall(function() ctoCore().MeleeTurned(yaw) end)
  Game.GetTeleportationFacility():Teleport(p, vp, EulerAngles.new(0, 0, yaw))
  log(("COUNTER karate: his %s hand at %.2f m (the clip starts at %.2f), health %.0f%% -> %s"):format(h.hand, k.d, math.sqrt(CFG.tdKa.root[k.body][1] ^ 2 + CFG.tdKa.root[k.body][2] ^ 2), c.hp0 or -1, k.tag))
end
function BX.ka.wait(p)
  local a = BX.ka.ask
  a.n = a.n + 1
  if a.n < 3 then return end
  BX.ka.ask = nil
  local ok, r = false, "V is gone"
  if p then ok, r = pcall(tdStart, p, a.c) end
  if ok and r then return end
  if not ok then log("karate start FAILED: " .. tostring(r)) end
  if S.td then pcall(tdEnd, p, "error") return end
  pcall(function() if a.c.npc:HasIndividualTimeDilation(cn(HANG)) then a.c.npc:UnsetIndividualTimeDilation(cn("None")) end end)
  pcall(unlockHim, "karate did not start")
  restoreCounter(a.c, "karate did not start")
end
-- the foot lands: what a counter takes from his health; a kick that finishes him drops him there
function BX.ka.tick(p, d, t, sys)
  if not d.kicked and t >= CFG.tdKa.kick then
    d.kicked = true
    local hp0, drop = healthPct(d.npc), math.min(S.drop or CFG.dropEst, CFG.tdKa.kickMax)
    local r = sys:KarateHit(p, d.npc, drop)
    d.down = r == "down"
    BX.ka.free(p, d, sys)
    log(("  %.3f s the kick lands: health %.0f%% - %.0f%% -> %s"):format(t, hp0 or -1, drop, r == "" and "he stays up" or r))
  end
  if d.free and not d.left then
    local why = BX.ka.key
    if not why then pcall(function() local VM = GetMod("CompleteThirdPersonOverhaul_Motion"); if (VM.mx or 0) ^ 2 + (VM.my or 0) ^ 2 > 0.25 then why = "the stick" end end) end
    if why then
      d.left, d.leftAt = why, S.clock
      pcall(function() sys:LetGoV(p) end)
      log(("  V leaves the clip %.3f s in, %.3f s after the kick (%s)"):format(t, t - CFG.tdKa.kick, why))
    end
  end
  if d.down and not d.letGo and sys:BossDown(d.npc) ~= "" then
    if sys:IsRag(d.npc) then d.letGo = true; log(("  limp %.2f s in"):format(t)); pcall(function() sys:LetGo(d.npc) end) end
  end
end
BX.ka.keys = { MeleeAttack = true, MeleeLightAttack = true, MeleeStrongAttack = true, QuickMelee = true, MeleeBlock = true, Dodge = true, DodgeDirection = true, Jump = true, Sprint = true, ToggleSprint = true, Crouch = true, ToggleCrouch = true }
-- the kick has landed: V can be hit and can act again, and the game's counter state ends so that the next attack can start
function BX.ka.free(p, d, sys)
  d.free, BX.ka.key = true, nil
  if S.clock - (S.stateAt or -9) < 0.1 then S.cut = S.clock end      -- only a counter state that is still running
  local ok, err = pcall(function() sys:Unprotect(p, nil) end)
  if not ok then log("  V could not be freed at the kick: " .. tostring(err)) end
end
-- V is out, he is still in his clip: V is wholly the game's, he is watched until his clip ends
function BX.ka.goSolo(p, d, sys)
  S.td = nil
  tdRestore(d)
  BX.ka.solo = d
  pcall(function() ctoCore().TakedownMove(false, "Melee Counterattack") end)
  log(("  V is free %.2f s in, he plays on"):format(S.clock - d.t1))
end
function BX.ka.soloEnd(why)
  local d, sys = BX.ka.solo, tdSystem()
  if not d then return end
  BX.ka.solo = nil
  pcall(function() sys:Unprotect(nil, d.npc) end)
  pcall(BX.ka.done, d, sys)
  local same = false
  pcall(function() same = S.lock and S.lock.hash == d.npc:GetEntityID().hash end)
  if same then pcall(unlockHim, "his clip is over") end
  log(("KARATE over for him (%s) %.2f s after the pair began"):format(why, S.clock - d.t1))
end
function BX.ka.wake(n)
  local w = n:GetWorldPosition(); local g = BX.ka.ground(w)
  local z = (g and math.abs(g - w.z) < 0.6) and g or w.z
  local m = NewObject("handle:AITeleportCommand")
  m.position = Vector4.new(w.x, w.y, z, 1); m.rotation = n:GetWorldYaw(); m.doNavTest = false
  return n:GetAIControllerComponent():SendCommand(m), w.z - z
end
-- his head above his feet, nil = unreadable
function BX.ka.head(n)
  local h
  pcall(function() local _, x = n:FindComponentByName(cn("Item_Attachment_Slot")):GetSlotTransform(cn("Head")); h = x:GetWorldPosition():ToVector4().z - n:GetWorldPosition().z end)
  return h
end
-- after the pair: on the ground and thinking again at once; still on the spot after CFG.tdKa.still s = his stagger ends; beaten = he goes down
function BX.ka.back(dt)
  local q = BX.ka.stag
  local n = q.npc
  q.t = q.t + dt
  if n:IsDead() or not n:IsAttached() then BX.ka.stag = nil; return end
  if not q.sent then
    if tdSystem():InPair(n) and q.t < 0.5 then return end
    if q.stag then   -- the game's own stagger always plays 2.7 s: faster = the 1.5 s asked for
      local okS = applyEffect(n, CFG.stagger)
      local okT = pcall(function() n:SetIndividualTimeDilation(cn("McKarateStagger"), CFG.tdKa.stagRate, CFG.tdKa.still, cn("None"), cn("None"), false, true) end)
      log(("  %s%s, speed %.2f%s"):format(CFG.stagger, okS and " applied" or " FAILED", CFG.tdKa.stagRate, okT and "" or " FAILED"))
      q.fast = true
    end
    local ok, dz = BX.ka.wake(n)
    q.sent, q.t = true, 0
    local w = n:GetWorldPosition(); q.x, q.y = w.x, w.y
    log(("  his AI is woken (%s), he was %.2f m above the ground"):format(ok and "ok" or "REFUSED", dz))
    return
  end
  if q.fast then   -- faster only while he staggers: normal speed again before he can move, or at once when he moves or is beaten
    local w = n:GetWorldPosition()
    if q.t >= CFG.tdKa.still - 0.05 or math.abs(w.x - q.x) + math.abs(w.y - q.y) > 0.05 or not ScriptedPuppet.IsActive(n) then
      q.fast = nil
      n:UnsetIndividualTimeDilation(cn("None"))
      log(("  his speed is normal again, %.2f s after it"):format(q.t))
    end
  end
  if not ScriptedPuppet.IsActive(n) then
    q.ko = q.ko or q.t
    if q.t - q.ko < 1.2 then return end
    local h = BX.ka.head(n)
    if h and h > 1.2 and not n:IsRagdolling() then
      n:SetDisableRagdoll(false, true, true); n:QueueEvent(CreateForceRagdollEvent(cn("McKarateDown")))
      log("  beaten but still standing: dropped")
    end
    BX.ka.stag = nil
    return
  end
  if q.stag and not q.again and q.t > CFG.tdKa.still then   -- only his stagger; the stun is the player's own setting
    q.again = true
    local w = n:GetWorldPosition()
    if math.abs(w.x - q.x) + math.abs(w.y - q.y) < 0.10 then
      pcall(function() StatusEffectHelper.RemoveStatusEffect(n, TweakDBID.new(CFG.stagger)) end)
      BX.ka.wake(n)
      log(("  still on the spot %.2f s after it: woken again"):format(q.t))
    end
  end
  if q.t > 15 then BX.ka.stag = nil end
end
function BX.ka.soloTick()
  local d, sys = BX.ka.solo, tdSystem()
  local dead = false
  pcall(function() dead = d.npc:IsDead() end)
  if dead then BX.ka.soloEnd("he died"); return end
  if not sys:InPair(d.npc) then BX.ka.soloEnd("his clip ended"); return end
  if S.clock - d.t1 >= CFG.tdKa.tdLen then BX.ka.soloEnd("his clip is over"); return end   -- the game keeps him in the pair after it
  sys:HoldTick(d.npc)
end
-- the pair is over: he is the game's again, on his feet
function BX.ka.done(d, sys)
  if not d.letGo and sys:InPair(d.npc) then d.letGo = true; sys:LetGo(d.npc) end
  if d.down or not d.kicked or d.npc:IsDead() then return end
  local hp = healthPct(d.npc)
  local what = "back in the fight"
  if d.left and S.clock - d.t1 < CFG.tdKa.tdLen - 0.25 then what = "his clip was cut short" end
  if hp and stuns(hp) then
    for _, r in ipairs(CFG.stun) do
      local has = false
      pcall(function() has = TweakDB:GetRecord(r) ~= nil end)
      if has then what = r .. (applyEffect(d.npc, r) and " applied" or " FAILED"); break end
    end
  end
  BX.ka.stag = { npc = d.npc, t = 0, stag = what == "back in the fight" }
  pcall(openGuard, d.npc)
  log(("  let go on his feet, health %.0f%%: %s"):format(hp or -1, what))
end

-- ---------------------------------------------------------------- the Judo takedown
BX.ju = {}
function BX.ju.on() return S.stance == 0 or S.judo == true end
-- nil = it can play against him now: c.plan and c.tdDir are set. Else why not
function BX.ju.plan(p, c, gate)
  local K, sys = CFG.tdJu, tdSystem()
  local why = gate(p, c, true)
  if why then return why end
  local body = sys:Body(c.npc)
  local set = (isMale(p) and "m" or "f") .. "_" .. tostring(body)
  if not CFG.juClips[set] then return "no clip for " .. set end
  local st = sys:JudoState(); if st ~= "loaded" then return "the files are " .. tostring(st) end
  local np, vp = c.npc:GetWorldPosition(), p:GetWorldPosition()
  local s = c.hand == "LEFT" and 1 or -1
  local F, first = math.atan2(np.y - vp.y, np.x - vp.x) - math.atan2(K.root[2] * s, K.root[1]), nil     -- V's facing: he then stands where the clip has him
  for _, g in ipairs({ 0, 15, -15, 30, -30, 45, -45 }) do
    local f = F + math.rad(g)
    local r = sys:JudoRoom(p, math.cos(f), math.sin(f), s); first = first or r
    if r == "" then
      c.tdDir = { x = math.cos(f), y = math.sin(f) }
      c.plan = { slope = sys:Slope(), turn = math.deg(BX.ang(f - math.atan2(c.uy, c.ux))), at = S.clock, body = body, bx = "judo", tag = ("mc_ju_%s_%s%d"):format(set, c.hand == "LEFT" and "b" or "a", sys:Slope()) }
      log(("  judo: room there, slope %+.2f m per metre, V turns %.0f deg -> %s"):format((c.plan.slope - 6) * 0.04, c.plan.turn, c.plan.tag))
      return nil
    end
  end
  return first
end
-- his face, both voices and the bone, each once at its time. V's own sounds are left out once V is up by an input
function BX.ju.act(p, d, t, sys)
  local list = CFG.tdJu.acts
  d.act = d.act or 1
  while list[d.act] and t >= list[d.act][1] do
    local a = list[d.act]; d.act = d.act + 1
    local ok, r = true, "left out, V is already up"
    if a[2] == "face" then ok, r = pcall(function() return sys:Face(d.npc, a[3], a[4]) end)
    elseif a[2] == "voice" then
      if not d.voice then
        d.voice = 0
        pcall(function() d.voice = tonumber(string.match(tostring(d.npc:GetEntityID().hash), "(%d%d?%d?)%D*$")) or 0 end)
      end
      ok, r = pcall(function() return sys:Voice(d.npc, a[3], d.voice) end)
    elseif a[2] == "sound" then ok, r = pcall(function() return sys:Sound(d.npc, cn(a[3])) end)
    elseif p and not d.left then ok, r = pcall(function() return sys:Sound(p, cn(a[3])) end) end
    log(("  %.3f s %s %s%s (due %.3f): %s"):format(t, a[2], tostring(a[3]), a[4] and "/" .. a[4] or "", a[1], ok and tostring(r) or ("FAILED: " .. tostring(r))))
  end
end
function BX.ju.tick(p, d, t, sys)
  BX.ju.act(p, d, t, sys)
  if not d.free and t >= CFG.tdJu.free then
    pcall(function() sys:JudoGuard(p, CFG.tdJu.tdLen - CFG.tdJu.free + 0.5) end)     -- V still lies there: nobody can hurt V yet
    BX.ka.free(p, d, sys)
    log(("  %.3f s V is free"):format(t))
  end
  if not d.free or d.left or d.ko then return end
  if BX.ka.key == "MeleeBlock" then BX.ka.key = nil end                -- Block is what started it and may still be held
  local why = BX.ka.key
  if not why then pcall(function() local VM = GetMod("CompleteThirdPersonOverhaul_Motion"); if (VM.mx or 0) ^ 2 + (VM.my or 0) ^ 2 > 0.25 then why = "the stick" end end) end
  if why then
    d.left, d.leftAt = why, S.clock
    pcall(function() sys:JudoGuard(p, CFG.tdJu.up) end)
    pcall(function() sys:LetGoV(p) end)
    log(("  V gets up at once, %.3f s in (%s)"):format(t, why))
  end
end
-- V is out, he is still in his clip: watched until he is knocked out
function BX.ju.goSolo(p, d)
  S.td = nil
  tdRestore(d)
  BX.ju.solo = d
  pcall(function() ctoCore().TakedownMove(false, "Melee Counterattack") end)
  log(("  V is out %.2f s in, he plays on"):format(S.clock - d.t1))
end
function BX.ju.soloTick()
  local d, sys, p = BX.ju.solo, tdSystem(), player()
  local t, dead = S.clock - d.t1, false
  pcall(function() dead = d.npc:IsDead() end)
  if dead or not d.npc:IsAttached() then d.ko = d.ko or S.clock; BX.ju.soloEnd(dead and "he died" or "he is gone"); return end
  if not d.ko then sys:HoldTick(d.npc); BX.ju.act(p, d, t, sys) end
  if t >= CFG.tdJu.tdKo and not d.ko and p then tdKnockOut(p, d, ("%.2f s in, alone"):format(t)) end
  BX.limp(d, sys, sys:InPair(d.npc))
  if d.letGo and S.clock - d.ko > 0.6 or t > CFG.tdJu.tdLen + 1 then BX.ju.soloEnd("he is out") end
end
function BX.ju.soloEnd(why)
  local d, sys, p = BX.ju.solo, tdSystem(), player()
  if not d then return end
  BX.ju.solo = nil
  if not d.ko and p then tdKnockOut(p, d, why) end                     -- his arm is broken: he never gets up from it
  if not d.letGo then d.letGo = true; pcall(function() if sys:InPair(d.npc) then sys:LetGo(d.npc) end end) end
  pcall(function() sys:Unprotect(nil, d.npc) end)
  local same = false
  pcall(function() same = S.lock and S.lock.hash == d.npc:GetEntityID().hash end)
  if same then pcall(unlockHim, "the takedown is over") end
  log(("JUDO over for him (%s) %.2f s after the pair began"):format(why, S.clock - d.t1))
  if not S.after then S.after = { npc = d.npc, t0 = S.clock, n = 0 } end
end
-- knocked out: his body goes limp first, then the clip lets him go
function BX.limp(d, sys, inN)
  if not d.ko or d.letGo then return end
  if d.boss and not d.beaten then
    d.beaten = sys:BossDown(d.npc) ~= ""
    if d.beaten then log(("  beaten %.2f s after it"):format(S.clock - d.ko)) end
  end
  local rag = sys:IsRag(d.npc)
  if rag or S.clock - d.ko > 0.3 then
    d.letGo = true
    log(("  %s %.2f s after it"):format(rag and "limp" or "NOT limp", S.clock - d.ko))
    if inN then pcall(function() sys:LetGo(d.npc) end) end
  end
end

-- the counters Boxing picks from. overhand: both V; his left punch gets the mirrored clip
BX.moves = { hook = { profileId = BX.profileId, frames = BX.frames, clipHit = BX.clipHit, pass = BX.pass, home = BX.home },
  overhand = { profileId = "melee_counter_overhand", frames = 217, clipHit = 77, pass = 0.34, home = 1.35,
    box = { head = { 1.275, 0.280 }, travel = { -0.000, 0.001, 0.005, 0.010, 0.017, 0.023, 0.030, 0.035, 0.039, 0.040, 0.039, 0.038, 0.035, 0.031, 0.027, 0.022, 0.016, 0.010, 0.004, -0.003, -0.010, -0.017, -0.024, -0.031, -0.038, -0.044, -0.050, -0.055, -0.060, -0.064, -0.067, -0.069, -0.070, -0.070, -0.070, -0.071, -0.070, -0.068, -0.066, -0.062, -0.061, -0.062, -0.065, -0.072, -0.080, -0.084, -0.087, -0.073, -0.046, -0.017, 0.016, 0.052, 0.088, 0.119, 0.141, 0.157, 0.166, 0.169, 0.172, 0.173, 0.177, 0.182, 0.186, 0.191, 0.198, 0.208, 0.224, 0.241, 0.262, 0.283, 0.303, 0.313, 0.318, 0.320, 0.323, 0.330, 0.346, 0.365, 0.362, 0.360, 0.358, 0.359, 0.361, 0.362, 0.363, 0.365, 0.367, 0.370, 0.373, 0.375, 0.377, 0.379, 0.376, 0.375, 0.376, 0.374, 0.376, 0.379, 0.382, 0.385, 0.388, 0.392, 0.396, 0.396, 0.401, 0.406, 0.411, 0.416, 0.421, 0.427, 0.428, 0.434, 0.440, 0.449, 0.455, 0.459, 0.464, 0.469, 0.478, 0.482, 0.490, 0.494, 0.497, 0.505, 0.508, 0.511, 0.513, 0.515, 0.517, 0.522, 0.524, 0.524, 0.524, 0.520, 0.519, 0.518, 0.515, 0.513, 0.506, 0.503, 0.500, 0.497, 0.494, 0.495, 0.492, 0.489, 0.486, 0.487, 0.484, 0.481, 0.478, 0.476, 0.473, 0.470, 0.468, 0.466, 0.463, 0.461, 0.459, 0.457, 0.455, 0.453, 0.451, 0.449, 0.448, 0.446, 0.444, 0.443, 0.442, 0.441, 0.440, 0.439, 0.438, 0.437, 0.437, 0.437, 0.437, 0.437, 0.437, 0.437, 0.437, 0.438, 0.438, 0.439, 0.439, 0.440, 0.440, 0.441, 0.442, 0.442, 0.443, 0.444, 0.444, 0.445, 0.446, 0.447, 0.448, 0.449, 0.450, 0.451, 0.452, 0.453, 0.454, 0.454, 0.455, 0.456, 0.457, 0.457, 0.458, 0.458, 0.459, 0.459, 0.459, 0.460, 0.460, 0.460, 0.460 }, side = { 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, -0.003, -0.008, -0.014, -0.018, -0.022, -0.027, -0.032, -0.037, -0.041, -0.045, -0.049, -0.052, -0.054, -0.055, -0.053, -0.051, -0.045, -0.038, -0.037, -0.040, -0.042, -0.042, -0.040, -0.036, -0.029, -0.022, -0.016, -0.010, -0.004, 0.000, 0.004, 0.004, 0.002, 0.002, 0.002, 0.002, 0.001, -0.001, -0.002, -0.003, -0.005, -0.007, -0.009, -0.007, 0.001, 0.001, 0.002, 0.004, 0.004, 0.003, 0.002, -0.001, -0.004, -0.006, -0.008, -0.010, -0.012, -0.013, -0.014, -0.015, -0.015, -0.016, -0.017, -0.017, -0.018, -0.018, -0.019, -0.019, -0.020, -0.021, -0.021, -0.022, -0.023, -0.023, -0.024, -0.024, -0.025, -0.026, -0.027, -0.028, -0.029, -0.031, -0.031, -0.032, -0.033, -0.034, -0.034, -0.033, -0.033, -0.033, -0.032, -0.032, -0.031, -0.030, -0.029, -0.028, -0.026, -0.025, -0.024, -0.022, -0.021, -0.019, -0.017, -0.016, -0.015, -0.013, -0.012, -0.011, -0.010, -0.009, -0.008, -0.007, -0.006, -0.005, -0.004, -0.003, -0.003, -0.002, -0.002, -0.001, -0.001, -0.000, -0.000, -0.000, 0.000, -0.000, -0.000, -0.000, -0.000, -0.001, -0.001, -0.001, -0.001, -0.001, -0.001, -0.000, -0.000, -0.000, 0.000, 0.000, 0.000, 0.001, 0.001, 0.001, 0.001, 0.001, 0.001, 0.001, 0.002, 0.002, 0.002, 0.002, 0.002, 0.002, 0.002, 0.003, 0.003, 0.003, 0.003, 0.003, 0.003, 0.003, 0.003, 0.003, 0.003, 0.003, 0.003, 0.002, 0.002, 0.002, 0.002, 0.001, 0.001, 0.001, 0.001, 0.001, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000 } } } }

-- the left overhand: the mirrored clip (CTO slot Power1). Made by ohmirror.py
BX.moves.overhand.boxL = { head = { 1.275, -0.280 }, travel = { -0.000, -0.003, -0.012, -0.026, -0.044, -0.067, -0.089, -0.114, -0.137, -0.157, -0.173, -0.183, -0.180, -0.172, -0.165, -0.156, -0.145, -0.133, -0.121, -0.109, -0.095, -0.080, -0.065, -0.050, -0.035, -0.018, -0.002, 0.014, 0.033, 0.052, 0.070, 0.089, 0.108, 0.128, 0.144, 0.158, 0.172, 0.186, 0.196, 0.207, 0.213, 0.216, 0.215, 0.208, 0.198, 0.191, 0.184, 0.191, 0.209, 0.231, 0.256, 0.283, 0.310, 0.332, 0.346, 0.354, 0.357, 0.353, 0.351, 0.351, 0.353, 0.357, 0.360, 0.366, 0.373, 0.384, 0.401, 0.420, 0.443, 0.466, 0.487, 0.499, 0.505, 0.508, 0.514, 0.525, 0.544, 0.567, 0.571, 0.577, 0.582, 0.591, 0.601, 0.610, 0.619, 0.627, 0.623, 0.620, 0.616, 0.611, 0.603, 0.595, 0.582, 0.569, 0.557, 0.541, 0.529, 0.518, 0.506, 0.493, 0.480, 0.473, 0.466, 0.456, 0.450, 0.443, 0.435, 0.428, 0.420, 0.421, 0.418, 0.419, 0.421, 0.427, 0.431, 0.433, 0.437, 0.442, 0.453, 0.459, 0.469, 0.477, 0.484, 0.497, 0.505, 0.514, 0.523, 0.531, 0.540, 0.553, 0.564, 0.573, 0.582, 0.589, 0.599, 0.609, 0.617, 0.626, 0.631, 0.639, 0.644, 0.649, 0.654, 0.660, 0.657, 0.654, 0.651, 0.647, 0.635, 0.623, 0.611, 0.598, 0.585, 0.571, 0.558, 0.546, 0.534, 0.523, 0.512, 0.506, 0.500, 0.495, 0.490, 0.486, 0.484, 0.481, 0.479, 0.478, 0.478, 0.479, 0.481, 0.483, 0.485, 0.489, 0.494, 0.497, 0.501, 0.506, 0.510, 0.513, 0.515, 0.518, 0.520, 0.522, 0.521, 0.521, 0.520, 0.519, 0.518, 0.516, 0.516, 0.516, 0.515, 0.515, 0.515, 0.516, 0.516, 0.517, 0.518, 0.519, 0.520, 0.521, 0.522, 0.521, 0.522, 0.522, 0.522, 0.520, 0.520, 0.518, 0.517, 0.514, 0.511, 0.508, 0.504, 0.499, 0.495 }, side = { -0.000, -0.002, -0.008, -0.015, -0.024, -0.033, -0.043, -0.051, -0.057, -0.062, -0.065, -0.066, -0.063, -0.060, -0.056, -0.053, -0.052, -0.051, -0.050, -0.053, -0.058, -0.064, -0.069, -0.080, -0.090, -0.101, -0.113, -0.128, -0.140, -0.153, -0.167, -0.181, -0.192, -0.201, -0.208, -0.214, -0.219, -0.223, -0.226, -0.226, -0.224, -0.221, -0.216, -0.210, -0.205, -0.199, -0.193, -0.189, -0.184, -0.181, -0.180, -0.170, -0.157, -0.144, -0.133, -0.121, -0.111, -0.105, -0.098, -0.093, -0.089, -0.084, -0.079, -0.073, -0.064, -0.052, -0.043, -0.034, -0.024, -0.014, -0.004, 0.005, 0.013, 0.022, 0.031, 0.040, 0.045, 0.043, 0.051, 0.057, 0.063, 0.070, 0.077, 0.084, 0.094, 0.102, 0.104, 0.107, 0.110, 0.111, 0.110, 0.109, 0.108, 0.105, 0.103, 0.101, 0.099, 0.097, 0.094, 0.093, 0.093, 0.094, 0.097, 0.099, 0.102, 0.109, 0.115, 0.121, 0.127, 0.132, 0.136, 0.141, 0.146, 0.150, 0.156, 0.159, 0.163, 0.168, 0.173, 0.178, 0.181, 0.186, 0.191, 0.195, 0.199, 0.203, 0.206, 0.210, 0.213, 0.215, 0.218, 0.221, 0.223, 0.225, 0.226, 0.227, 0.229, 0.231, 0.233, 0.235, 0.236, 0.237, 0.238, 0.239, 0.239, 0.238, 0.238, 0.237, 0.235, 0.234, 0.233, 0.232, 0.230, 0.229, 0.227, 0.226, 0.224, 0.222, 0.220, 0.218, 0.216, 0.214, 0.213, 0.211, 0.209, 0.207, 0.204, 0.201, 0.196, 0.193, 0.189, 0.183, 0.178, 0.172, 0.164, 0.156, 0.148, 0.139, 0.129, 0.119, 0.109, 0.098, 0.088, 0.078, 0.069, 0.060, 0.052, 0.045, 0.037, 0.030, 0.024, 0.019, 0.015, 0.010, 0.006, 0.003, 0.000, -0.003, -0.005, -0.007, -0.008, -0.009, -0.010, -0.010, -0.010, -0.010, -0.010, -0.010, -0.010, -0.009, -0.008, -0.008, -0.007, -0.007, -0.006, -0.006, -0.005 } }

function BX.enabled(hand, male)
  local out = {}
  if BX.crossOk() then out[#out + 1] = "cross" end
  if S.stance == 0 or S.boxing then
    out[#out + 1] = "hook"
    if (not BX.profile or BX.profile("overhand")) then out[#out + 1] = "overhand" end
  end
  if #out == 0 and BX.ju.on(male) then out[1] = "cross" end          -- Judo has no strike of its own: Block let go early plays Default's
  return out
end
-- at random, never the same twice in a row. BX.force: the simulator pins one
function BX.pick(list, last)
  local from = {}
  for _, n in ipairs(list) do
    if n == BX.force then return n end
    if n ~= last or #list == 1 then from[#from + 1] = n end
  end
  return from[math.random(#from)]
end

function BX.ang(a) return math.atan2(math.sin(a), math.cos(a)) end
function BX.ease(u) u = math.max(0, math.min(1, u)); return u * u * (3 - 2 * u) end
function BX.profile(move)
  local id = move == "overhand" and "melee_counter_overhand" or BX.profileId
  BX.idx = BX.idx or {}
  if BX.idx[id] then return BX.idx[id] end
  local ok, list = pcall(function() return Game.VMotionProfiles() end)
  if not ok or type(list) ~= "string" then return nil end
  for line in string.gmatch(list, "[^\n]+") do
    local i, got = string.match(line, "^(%d+)|([^|]*)|")
    if got == id then BX.idx[id] = tonumber(i); log("boxing profile " .. id .. " is CTO profile " .. i); return BX.idx[id] end
  end
  once("bxmissing" .. id, "animation profile " .. id .. " is not installed: its counter does not play")
  return nil
end
-- S.stance: 0 All, 1 Select (only the styles switched on; Default = the cross and its double leg)
-- hook and cross both allowed: the first is random, then never the same twice in a row
function BX.crossOk() return S.stance == 0 or S.dflt == true end
function BX.want() return S.stance == 0 or S.boxing == true end
function BX.head(npc)
  local h = handPos(npc, "Head")
  if not h then pcall(function() local ok, xf = npc:GetSlotComponent():GetSlotTransform(cn("Head")); if ok and xf then h = xfPos(xf) end end) end
  return h
end

-- who could be punching. The game's list of enemies near V came back empty on all 113 Block presses measured 2026-12-16,
-- so also: whoever hit V last, and whoever V looks at
function BX.who()
  local out = {}
  for _, n in ipairs(BX.near) do out[#out + 1] = n end
  if S.last and S.last.npc then out[#out + 1] = S.last.npc end
  pcall(function() local o = Game.GetTargetingSystem():GetLookAtObject(player(), false, false); if o and o:IsNPC() then out[#out + 1] = o end end)
  return out
end

-- V's fist is through him and the way back to the stance begins: V is the game's again from this frame. CTO's clip is
-- ended (into the run if the stick is pushed) and so is the game's counter state, which otherwise holds V up to 2 s
function BX.handoff(p, c)
  local moving = false
  pcall(function()
    local VM = GetMod("CompleteThirdPersonOverhaul_Motion")
    moving = (VM.mx or 0) ^ 2 + (VM.my or 0) ^ 2 > 0.25
    local A = VM.malign
    if A and A.enterAt and A.enterAt >= 0 then A.cut(VM.clock - A.enterAt) end
  end)
  pcall(function() Game.VMotionKatana(moving and -22 or -1) end)
  S.cut = S.clock
  if c.forceStagger then BX.stag = { npc = c.npc, at = c.firedAt + CFG.reactWait } end
  finish(("V handed back %.2f s in"):format(S.clock - c.t0))
end

-- every frame with the fists up: has he started a punch? The game calls the hit before his arm straightens, so what shows
-- is his wind-up: within armD, one hand at armSpeed or more against his own body in the last 0.12 s and clearly faster than
-- the other (which also says which hand). Measured: about 85 ms before the hit, the right hand 9 times in 10
function BX.watch(p, dt)
  if BX.stag and S.clock >= BX.stag.at then              -- the forced stagger, when V was handed back before it was due
    local q = BX.stag; BX.stag = nil
    if S.lock and not S.lock.reacted then
      local okG = applyEffect(q.npc, CFG.stagger)
      log("  the game gave him no stagger: forced (" .. CFG.stagger .. (okG and ")" or " FAILED)"))
    end
  end
  if not BX.early or S.cur or S.td then BX.prev, BX.hist = nil, {}; return end
  if S.clock - (BX.at or -9) > 0.25 then
    BX.at, BX.near = S.clock, {}
    local st = applySettings()
    BX.on = st.enabled and BX.want() and vUnarmed(p) and ctoThirdPerson() and BX.profile() ~= nil
    if BX.on then
      local ok, list = pcall(function() return tdSystem():Near(p, BX.scan) end)
      if ok and type(list) == "table" then BX.near = list elseif not ok then once("bxnear", "enemies near V could not be listed: " .. tostring(list)) end
    end
  end
  if not BX.on or dt < 0.001 then BX.prev, BX.hist = nil, {}; return end
  if BX.prev and S.clock - BX.prev.t < 0.03 then return end
  local vp, npc, np, rd = p:GetWorldPosition(), nil, nil, nil
  for _, n in ipairs(BX.who()) do pcall(function()
    local q = n:GetWorldPosition()
    local d = math.sqrt((q.x - vp.x) ^ 2 + (q.y - vp.y) ^ 2)
    if not rd or d < rd then npc, np, rd = n, q, d end
  end) end
  if not npc or rd > 4 then BX.prev, BX.hist = nil, {}; return end
  local L, R = handPos(npc, "LeftHand"), handPos(npc, "RightHand")
  if not (L and R) then BX.prev, BX.hist = nil, {}; return end
  local c = { t = S.clock, key = tostring(npc:GetEntityID().hash), l = { L.x - np.x, L.y - np.y, L.z - np.z }, r = { R.x - np.x, R.y - np.y, R.z - np.z } }
  local q = BX.prev
  BX.prev = c
  if not q or q.key ~= c.key then BX.hist = {}; return end
  local function sp(a, b) return math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2 + (a[3] - b[3]) ^ 2) / (c.t - q.t) end
  local H = BX.hist or {}; BX.hist = H
  H[#H + 1] = { t = c.t, l = sp(c.l, q.l), r = sp(c.r, q.r) }
  while H[1] and H[1].t < c.t - 0.12 do table.remove(H, 1) end
  if not (S.block.at and S.clock - S.block.at <= BX.press) or BX.used == S.block.at or rd > BX.armD then return end
  local ls, rs = 0, 0
  for _, h in ipairs(H) do ls, rs = math.max(ls, h.l), math.max(rs, h.r) end
  if math.max(ls, rs) < BX.armSpeed or math.abs(ls - rs) < BX.armLead then return end
  BX.used = S.block.at                               -- one try for each press
  local hand = ls > rs and "LEFT" or "RIGHT"
  log(("BOXING: his %s arm winds up (%.1f / %.1f m/s, %.2f m from V, %.2f s after the press): V ducks"):format(hand, math.max(ls, rs), math.min(ls, rs), rd, S.clock - S.block.at))
  BX.start(p, npc, hand, rd, true)
end

function BX.start(p, npc, hand, d, early, move)
  move = move or "hook"
  local M = BX.moves[move]
  local idx = BX.profile(move)
  if not idx then return false end
  pcall(function() local VM = GetMod("CompleteThirdPersonOverhaul_Motion"); VM.throwAt = VM.clock; VM.throwRelAt = VM.clock end)
  local prevCut, prevRate, prev = fullCut(), strikeRate(), meleeProfile()
  local okP = setMeleeProfile(idx, true)
  local rate, cut = strikeRate(3.0) or 3.0, fullCut(0)
  local code = hand == "LEFT" and CFG.codeB or CFG.codeA
  local okK, fr = pcall(function() return Game.VMotionKatana(code) end)
  local np, vp = npc:GetWorldPosition(), p:GetWorldPosition()
  local ux, uy = np.x - vp.x, np.y - vp.y
  local ul = math.sqrt(ux * ux + uy * uy)
  if ul < 1e-3 then local f = p:GetWorldForward(); ux, uy = f.x, f.y; ul = math.sqrt(ux * ux + uy * uy) end
  local male, fps = isMale(p), CFG.clipFps * rate
  S.cur = { box = true, conf = false, npc = npc, hand = hand, t0 = S.clock, prevProfile = prev, prevRate = prevRate, prevCut = prevCut, fps = fps, hit = M.clipHit / fps, len = (M.frames - 1) / fps, move = move, frames = M.frames, home = M.home, pass = M.pass,
            tHang = M.pass, v0 = { x = vp.x, y = vp.y, z = vp.z }, ux = ux / ul, uy = uy / ul, from = { x = np.x, y = np.y, z = np.z }, fired = false, moved = 0, held = 0, high = 0,
            male = male, box1 = (hand == "LEFT" and M.boxL) or M.box or (male and BX.male or BX.female)[hand == "LEFT" and "R" or "L"], step = CFG.stepMax }
  log(("COUNTER boxing (%s V, %s %s): his %s hand at %.2f m, %s | profile %d -> %d (%s) | clip %d %s, speed %.2f, cut %s, hook at %.2f s"):format(male and "male" or "female", (move == "overhand" and (hand == "LEFT" and "left" or "right")) or (hand == "LEFT" and "right" or "left"), move == "overhand" and "overhand" or "hook", hand, d,
      early and "on his arm" or "at the block", prev, idx, okP and "ok" or "FAILED", code, okK and ("playing, " .. tostring(fr) .. " frames") or "FAILED", rate, tostring(cut), S.cur.hit))
  return true
end

-- the perfect block came: from here it is a counter (damage on the fist, stagger / stun, his attacks locked)
function BX.confirm(p)
  local c, h = S.cur, S.last
  local t = S.clock - c.t0
  if not h or S.clock - h.t > CFG.hitAge or h.npc:GetEntityID().hash ~= c.npc:GetEntityID().hash then
    log("boxing: the perfect block was against someone else: called off"); BX.off("another enemy"); return false
  end
  if h.hand ~= c.hand then
    log(("  the hit says his %s hand (%s), V's clip is for his %s"):format(h.hand, h.why, c.hand))
    if t < 0.17 then                                 -- early enough to take the right clip
      local d = math.sqrt((c.from.x - c.v0.x) ^ 2 + (c.from.y - c.v0.y) ^ 2)
      local move = BX.pick(BX.enabled(h.hand, c.male), nil); if move == "cross" then move = "hook" end
      BX.off("the other hand", true); if not BX.start(p, h.npc, h.hand, d, false, move) then return false end
      c, t = S.cur, 0
    end
  end
  c.conf, BX.last = true, c.move
  pcall(function() local VM = GetMod("CompleteThirdPersonOverhaul_Motion"); VM.throwAt = VM.clock; VM.throwRelAt = VM.clock end)
  c.hp0 = healthPct(c.npc)
  c.hpPred = c.hp0 and (c.hp0 - (S.drop or CFG.dropEst)) or nil
  c.sev = (c.hpPred and stuns(c.hpPred)) and CFG.sevStun or CFG.sevStagger
  local okS, n, wait = setSeverity(c.sev), setTiming(c.hit - t), c.pass - t
  if wait > 0.02 then c.waited = wait; hangHim(c.npc, wait) end
  local okL, errL = pcall(lockHim, c.npc, S.clock + c.len - t)
  if not okL then log("his attacks could not be locked: " .. tostring(errL)) end
  log(("  perfect block %.2f s into the duck (%s): hook due in %.2f s, his punch waits %.2f s | health %.0f%%, severity %d %s, damage moved on %d record(s)"):format(t, h.rec, c.hit - t, math.max(0, wait > 0.02 and wait or 0), c.hp0 or -1, c.sev, okS and "set" or "FAILED", n))
  return true
end

function BX.off(why, quiet)
  local c = S.cur
  if not c then return end
  S.cur = nil
  pcall(function() Game.VMotionKatana(-1) end)
  restoreCounter(c, why)
  if not quiet then log("boxing called off: " .. why) end
end

-- V is ducking, no perfect block yet
function BX.wait(p, c, t)
  pcall(function() local VM = GetMod("CompleteThirdPersonOverhaul_Motion"); VM.throwAt = VM.clock; VM.throwRelAt = VM.clock end)
  if not ctoThirdPerson() then BX.off("left third person"); return end
  if S.last and S.last.t > c.t0 and S.clock - S.last.t > BX.noBlock then BX.off(("his hit landed without a perfect block, %.2f s in"):format(t)); return end
  if t > BX.noHit then BX.off("no hit came"); return end
  pcall(function() Game.VMotionHit(-1, 0, 0) end)
  local ok, err = pcall(BX.place, p, c, t)
  if not ok then once("bxplace", "boxing placement failed: " .. tostring(err)) end
end

function BX.impact(c)
  if not (c.box and c.move == "overhand") or c.hitFx then return end
  c.hitFx = true
  pcall(function() GetMod("CompleteThirdPersonOverhaul").state.vmImpact(CFG.tdBeats[#CFG.tdBeats][2], CFG.tdBeats[#CFG.tdBeats][3]) end)
  local ok, r = pcall(function() local sys = tdSystem(); if not sys:Bleeds(c.npc) then return "he does not bleed" end; return sys:Spray(c.npc, cn("blood_nose_punch_strong")) end)
  log("  overhand lands: blood " .. (ok and (r == "" and "ok" or tostring(r)) or ("FAILED: " .. tostring(r))))
end

-- at the perfect block: the hook, the overhand or the cross
function BX.route(p)
  BX.used = S.block.at                               -- this press has had its perfect block: no duck on top of its counter
  local h, why = S.last, BX.want() and "the boxing counter cannot play" or "no style with animations is on"
  log("stance: " .. STANCES[S.stance or 1].name .. (S.stance == 1 and (", Default " .. (S.dflt and "on" or "off") .. ", Boxing " .. (S.boxing and "on" or "off") .. ", Karate " .. (S.karate and "on" or "off") .. ", Judo " .. (S.judo and "on" or "off")) or ""))
  local list = h and BX.enabled(h.hand, isMale(p)) or {}
  if h and (S.stance == 0 or S.karate) then
    local okK, no = pcall(BX.ka.no, p, h)
    if not okK then no = "the check failed: " .. tostring(no) end
    if no then log("karate: " .. no) else list[#list + 1] = "karate" end
  end
  local move = #list > 0 and BX.pick(list, BX.last) or nil
  if move == "karate" then BX.last = move; BX.ka.start(p, h); return end
  if h and BX.want() and move ~= "cross" and BX.profile(move) and S.clock - h.t <= CFG.hitAge then
    local a, b = h.npc:GetWorldPosition(), p:GetWorldPosition()
    local d = math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2)
    if d > math.min(BX.maxD, CFG.maxPull) then why = ("he is %.2f m away"):format(d)
    elseif BX.start(p, h.npc, h.hand, d, false, move) then BX.confirm(p); return end
  end
  -- the cross and its double leg are Default's: with Default off they never play
  if not BX.crossOk() and move ~= "cross" then log("no counter of ours (" .. why .. "): the game's own"); return end
  if BX.want() and move ~= "cross" then log("boxing: " .. why .. ": the cross") end
  startCounter(p)
  if S.cur then BX.last = "cross" end
end

-- V's one placement a frame: turned and stepped so that his live head is where the hook lands, the feet under the clip's own body
function BX.place(p, c, t)
  local vp, np = p:GetWorldPosition(), c.npc:GetWorldPosition()
  pcall(function() local st = GetMod("CompleteThirdPersonOverhaul").state; st.vmHoldAt = st.clock end)
  if t <= c.hit or not c.headAt then c.headAt = BX.head(c.npc) or { x = np.x, y = np.y, z = np.z + 1.35 } end
  local H, b = c.headAt, c.box1
  local dx, dy = H.x - c.v0.x, H.y - c.v0.y
  local D, r, beta = math.sqrt(dx * dx + dy * dy), math.sqrt(b.head[1] ^ 2 + b.head[2] ^ 2), math.atan2(b.head[2], b.head[1])
  local F0 = math.atan2(c.uy, c.ux)
  local w = BX.ease((t - 0.08) / (c.hit - 0.14))
  local step, turn = 0, 0
  if D > 0.2 then
    turn = math.max(-math.rad(BX.turnMax), math.min(math.rad(BX.turnMax), BX.ang(math.atan2(dy, dx) - beta - F0)))
    step = math.max(-BX.backMax, math.min(c.step, D - r))
    if step < -0.04 and c.wall == nil then
      c.wall = false
      pcall(function() local a = Vector4.new(c.v0.x, c.v0.y, c.v0.z + 0.9, 1); local k = (BX.backMax + 0.35) / D
        c.wall = Game.GetSpatialQueriesSystem():SyncRaycastByCollisionGroup(a, Vector4.new(a.x - dx * k, a.y - dy * k, a.z, 1), cn("Static"), false, false) == true end)
      if c.wall then log("  a wall behind V: no step back") end
    end
    if c.wall and step < 0 then step = 0 end
    dx, dy = dx / D, dy / D
  else dx, dy = c.ux, c.uy end
  local F = F0 + turn * w
  if c.tdDir then F = math.atan2(c.tdDir.y, c.tdDir.x) end
  local fx, fy = math.cos(F), math.sin(F)
  local fr = math.max(0, math.min(c.frames - 1, t * c.fps)); local i = math.floor(fr)
  local function at(T) local a = T[i + 1]; return a + (T[math.min(#T, i + 2)] - a) * (fr - i) end
  local ah, le = at(b.travel), at(b.side)
  local x, y = c.v0.x + dx * step * w + fx * ah - fy * le, c.v0.y + dy * step * w + fy * ah + fx * le
  local gx, gy = x - np.x, y - np.y; local gap = math.sqrt(gx * gx + gy * gy)
  if gap < BX.gapMin and gap > 0.05 and not c.wall then    -- never inside him: at most backOff m/s away
    local give = math.min(BX.gapMin - gap, (c.give or 0) + CFG.backOff * 0.033); c.give = give
    x, y = x + gx / gap * give, y + gy / gap * give; gap = gap + give
  end
  if not c.near or gap < c.near then c.near = gap end
  if t <= c.hit then c.hitGap = gap end
  c.moved = math.max(c.moved, math.abs(step * w))
  if t >= c.hit and not c.said then
    c.said = true
    local ax, ay = H.x - x + fx * ah - fy * le, H.y - y + fy * ah + fx * le
    log(("  at the hook: his head joint %.2f m ahead (%.2f wanted), %+.2f m left (%+.2f), %.2f m up (%s) | V stepped %+.2f m, turned %.0f deg"):format(
        ax * fx + ay * fy, b.head[1], -ax * fy + ay * fx, b.head[2], H.z - vp.z, c.move == "overhand" and "overhand: 1.37 in the preview" or "1.35 in the preview, good 1.28-1.50", step, math.deg(turn)))
  end
  c.sx, c.sy = 0, 0
  local dz, lim = vp.z - c.v0.z, 0.04 + CFG.slope * math.abs(step)
  if dz > c.high then c.high = dz end
  c.p3, c.p2 = c.p2, c.lastX and { c.lastX, c.lastY } or nil
  c.lastX, c.lastY = x, y
  local yaw = math.deg(F) - 90
  pcall(function() GetMod("CompleteThirdPersonOverhaul").MeleeTurned(yaw) end)
  Game.GetTeleportationFacility():Teleport(p, Vector4.new(x, y, c.v0.z + math.max(-lim, math.min(lim, dz)), 1), EulerAngles.new(0, 0, yaw))
end

-- each frame: place V, keep her facing him, then the finisher as her fist lands
local function tick(p, dt)
  local c = S.cur
  if not c then return end
  local t = S.clock - c.t0
  -- CTPO Redux 1.4 reads its tune file again after a pack pick (the cut is back on 0.1 to 1 s into the move): held at 0
  if c.prevCut and fullCut() ~= 0 then
    fullCut(0)
    if not c.cutSaid then c.cutSaid = true; log(("  CTO put its cut of long strikes back on %.2f s in: held off"):format(t)) end
  end
  for k in pairs(S.layers or {}) do if Game.VMotionTune(k, 0, 0) ~= 0 then Game.VMotionTune(k, 0, 1) end end
  if c.box and not c.conf then BX.wait(p, c, t); return end
  if not ctoThirdPerson() then finish("left third person"); return end
  c.yaw = nil
  local okF, errF = true, nil
  if not c.box then okF, errF = pcall(holdFacing, p, c, dt) end
  if not okF then once("faceerr", "facing hold failed: " .. tostring(errF)) end
  if not c.tdSaid then
    local at, how = tdPress(c)
    if c.plan then
      if t >= c.tHang and (c.plan.turn == 0 or S.clock - c.plan.at >= 0.08) then c.tdSaid = true; if tdStart(p, c) then return end; c.tdDir = nil end
    elseif S.clock - at < CFG.tdHold and not blockHeld(c) and t > 0.03 then
      c.tdSaid = true
      log(("  Block let go %.2f s after its press (%s): the cross"):format(S.clock - at, how))
    elseif S.clock - at >= CFG.tdHold then
      log(("  Block held %.2f s (press %s)"):format(S.clock - at, how))
      if not tdPlan(p, c) then c.tdSaid = true end
    end
  end
  -- 1.4.9: his time slow from her glove to her fist
  if t >= CFG.holdFrom and t < c.hit - CFG.hitLead and not c.fired then holdHim(c, true) end
  if t >= c.hit - CFG.hitLead and not c.ready then
    c.ready = true
    holdHim(c, false)
    log(("  fist %.2f s in: his time back, stagger timer %s"):format(t, clearStaggerTimer(c.npc)))
  end
  -- no stagger of his own after the hit (stagger timer, V out of stamina, an unstoppable attack of his): forced
  if c.forceStagger and S.clock - c.firedAt >= CFG.reactWait then
    c.forceStagger = nil
    if S.lock and not S.lock.reacted then
      local okG = applyEffect(c.npc, CFG.stagger)
      log("  the game gave him no stagger: forced (" .. CFG.stagger .. (okG and ")" or " FAILED)"))
    end
  end
  -- the game's damage from V arrived last frame (its health pool is settled now): the finisher with it
  if c.dmgAt and S.clock > c.dmgAt then fireFinisher(c, ("his damage %s, %+.2f s from the fist"):format(c.dmg or "?", c.dmgAt - c.t0 - c.hit)) end
  if t >= c.hit + CFG.hitWait then fireFinisher(c, "no damage from V arrived") end
  if c.box and c.fired and t >= c.hit + c.home then BX.handoff(p, c); return end
  if t >= c.len then finish("done"); return end
  -- 1.3.1: CTO's heavy flinch on V (his blocked punch counted as a hit) cut short at the start of the move
  if t <= CFG.flinchCut then
    local okF2 = pcall(function() Game.VMotionHit(-1, 0, 0) end)
    if not okF2 then once("noflinch", "CTO's flinch could not be cut short (VMotionHit missing?)") end
  end
  -- 1.5.1: from the base game's own time on, the move lets go as soon as the player walks her or starts something else
  if t >= c.hit + CFG.afterHit then
    local go = c.left
    if not go and c.lastX then
      local vp = p:GetWorldPosition()
      -- from the nearest of her last placements: one that lands a frame or two late is not her walking
      local off = 9
      for _, q in ipairs({ { c.lastX, c.lastY }, c.p2 or { 1e9, 0 }, c.p3 or { 1e9, 0 } }) do off = math.min(off, math.sqrt((vp.x - q[1]) ^ 2 + (vp.y - q[2]) ^ 2)) end
      local v = off / math.max(dt or 0.016, 0.004)
      c.goN = v > CFG.goSpeed and (c.goN or 0) + 1 or 0
      go = c.goN >= 3 and ("the player walks her, %.1f m/s"):format(v)
    end
    if go then finish(go); return end
  end
  local okT, errT = pcall(c.box and BX.place or placeV, p, c, t)
  if not okT then once("placev", "V's placement failed: " .. tostring(errT)) end
end

-- ---------------------------------------------------------------- hooks
registerForEvent("onInit", function()
  log("CTPO Melee Counterattacks 1.11.0 loaded")
  tdWatchTime()
  local okT = tdSystem() ~= nil
  log("takedown helper " .. (okT and "ok" or "MISSING"))
  findProfile()

  -- hits: an enemy's fist on V (remember who, which hand), and V's counter hit on him (logged)
  local okH = pcall(function() ObserveAfter("PlayerPuppet", "OnHit", function(self, ev)
    local inst, target = nil, nil
    pcall(function() inst = ev.attackData:GetInstigator() end)
    pcall(function() target = ev.target end)
    if not inst or not target then return end
    local byV, onV = false, false
    pcall(function() byV = inst:IsPlayer() end)
    pcall(function() onV = target:IsPlayer() end)
    if byV then
      if S.cur and target == S.cur.npc then log(("V's counter hit him %.2f s into the move"):format(S.clock - S.cur.t0)) end
      return
    end
    if not onV then return end
    if S.lock then pcall(function()
      if inst:GetEntityID().hash == S.lock.hash then
        S.lock.hits = S.lock.hits + 1
        log(("HE HIT V WHILE LOCKED, %.2f s after the parry"):format(S.clock - S.lock.t0))
      end
    end) end
    local wt = ""
    pcall(function() wt = itemTypeOf(ev.attackData:GetWeapon()) end)
    if wt == "" then pcall(function() wt = itemTypeOf(ScriptedPuppet.GetWeaponRight(inst)) end) end   -- his hand's weapon
    if wt == "" then once("nowt", "enemy weapon type unreadable on a hit: treated as armed (no counter)") end
    local rec = "?"
    pcall(function() rec = idName(ev.attackData:GetAttackDefinition():GetRecord():GetID()):gsub("^NPCAttacks%.", "") end)
    if not unarmedType(wt) then S.last = nil; return end   -- armed attack: never a counter of ours
    local hand, why = attackHand(inst, ev.hitPosition)
    S.last = { npc = inst, t = S.clock, hand = hand, why = why, rec = rec }
  end) end)
  log("hit hook " .. (okH and "ok" or "FAILED: no counters"))

  -- the game's counter: decided BEFORE its state starts, so CTO's own reaction can still be held off
  local okC = pcall(function() ObserveBefore("MeleeDeflectAttackEvents", "OnEnter", function()
    local p = player()
    if p and S.cur and S.cur.box and not S.cur.conf then
      local ok, r = pcall(BX.confirm, p)
      if not ok then log("boxing confirm FAILED: " .. tostring(r)); BX.off("error") elseif r then return end
    end
    if not p or S.cur or S.td or BX.ka.ask then return end
    pcall(function() log("takedown files: " .. tdLoad(p)) end)
    if not applySettings().enabled then log("counter: switched off in the settings: the game's own"); return end
    local un, wt = vUnarmed(p)
    if not un then log("counter with " .. wt .. ": not fists / Gorilla Arms, the game's own"); return end
    if not ctoThirdPerson() then log("counter in first person: the game's own"); return end
    local ok, err = pcall(BX.route, p)
    if not ok then log("counter FAILED: " .. tostring(err)) end
  end) end)
  log("counter hook " .. (okC and "ok" or "FAILED: no counters"))

  -- 1.4.9: our counter without the game's slow motion (its state starts one only while its own flag is off)
  local okX = pcall(function() ObserveAfter("MeleeAttackGenericEvents", "OnExit", function()
    local c = S.cur
    S.cut = nil
    if c and c.fired then c.left = "the counter's state ended" end   -- an attack, a block or a dodge took over
  end) end)
  if not okX then log("state exit hook FAILED: the move always runs to its end") end
  local okM = pcall(function() ObserveAfter("MeleeDeflectAttackEvents", "OnEnter", function(self)
    local c = S.cur or BX.ka.ask and BX.ka.ask.c
    if not c or c.slowDone or not CFG.noSlowMo then return end
    c.slowDone = true
    local n = fieldOf(self, "slowMoSet", "boolean")
    if n then pcall(function() self[n] = true end) end
    local _, v = fieldOf(self, "slowMoSet", "boolean")
    c.slowOff = v == true
    log("  the game's slow motion kept off: " .. (c.slowOff and "yes" or "NO: ended as it starts"))
  end) end)
  -- 1.4.9: the hit itself. The state reads its attack's delay anew each frame: it is held back until her fist is there
  -- and let go on that frame, so the damage, the flash and his stagger cannot drift from the punch
  local okU = pcall(function() ObserveBefore("MeleeAttackGenericEvents", "OnUpdate", function(self, _, sc, si)
    S.stateAt = S.clock
    if S.cut and not S.cur and (not S.td or S.td.free) and S.clock - S.cut < 0.6 then    -- V was handed back: the state ends now
      pcall(function() local ad = sc:GetConditionScriptableParameter(cn("MeleeAttackData")); ad.idleTransitionTime = math.min(ad.idleTransitionTime, self:GetInStateTime()) end)
    end
    if S.cur then pcall(function() S.cur.live = si:GetActionValue(cn("MeleeBlock")) > 0 end) end
    if S.td and not S.td.free or BX.ka.ask then      -- the cross is off: its damage never goes out
      local ok, err = pcall(function() local ad = sc:GetConditionScriptableParameter(cn("MeleeAttackData")); ad.attackEffectDelay = self:GetInStateTime() + 0.5 end)
      if not ok then once("tdheld", "the cross's damage could not be held back: " .. tostring(err)) end
      return
    end
    local c = S.cur
    if not c or c.sentT then return end
    local t = S.clock - c.t0
    if not c.slowOff and CFG.noSlowMo then pcall(function()
      local ts = Game.GetTimeSystem()
      if ts:IsTimeDilationActive(cn("deflect")) then ts:UnsetTimeDilation(cn("deflect"), cn("None")); if not c.slowLog then c.slowLog = true; log(("  slow motion ended %.2f s in"):format(t)) end end
    end) end
    local ok, err = pcall(function()
      local ad = sc:GetConditionScriptableParameter(cn("MeleeAttackData"))
      local st = self:GetInStateTime()
      if t >= c.hit - CFG.hitLead then
        ad.attackEffectDelay = math.min(ad.attackEffectDelay, st)
        c.sentT = t
        log(("  the game's attack released %.2f s in (its own clock %.2f s)"):format(t, st))
      elseif ad.attackEffectDelay <= st + 0.02 then ad.attackEffectDelay = st + 0.05 end
    end)
    if not ok then once("live", "the hit could not be tied to the fist: " .. tostring(err)) end
  end) end)
  log("slow-motion / hit hooks " .. ((okM and okU) and "ok" or "FAILED: the hit comes at the time set at the start"))

  -- Block's press and release
  local okB = pcall(function() ObserveAfter("PlayerPuppet", "OnAction", function(_, action)
    local key = Game.NameToString(ListenerAction.GetName(action))
    if S.td and S.td.free and not BX.ka.key and BX.ka.keys[key] and (ListenerAction.GetValue(action) or 0) > 0.5 then BX.ka.key = key end
    if key ~= "MeleeBlock" then return end
    local down = (ListenerAction.GetValue(action) or 0) > 0.5
    if down and not S.block.down then S.block.at = S.clock end
    S.block.down = down
  end) end)
  log("block button hook " .. (okB and "ok" or "FAILED: the press time is estimated"))

  -- 1.2.0: the counter's damage (the game's own, from V) on the enemy being countered
  local okD = pcall(function() ObserveAfter("NPCPuppet", "OnDamageReceived", function(self, ev)
    -- while his guard is open: count V's punches that landed / were blocked (for the test log)
    local o = S.open
    if o and not (S.cur and not S.cur.fired) then
      local mine, same, blk, dmg = false, false, false, 0
      pcall(function() mine = ev.hitEvent.attackData:GetInstigator():IsPlayer() end)
      pcall(function() same = self:GetEntityID().hash == o.hash end)
      if mine and same then
        pcall(function() blk = ev.hitEvent.attackData:HasFlag(hitFlag.WasBlocked) end)
        pcall(function() dmg = ev.totalDamageReceived end)
        if blk or dmg <= 0 then o.blocked = o.blocked + 1 else o.landed = o.landed + 1 end
        log(("open guard: V's punch %s (%.0f damage) at +%.2f s"):format(blk and "BLOCKED" or "landed", dmg, S.clock - o.t0))
      end
    end
    local c = S.cur
    if not c or c.fired or c.dmgAt then return end
    local mine, same = false, false
    pcall(function() mine = ev.hitEvent.attackData:GetInstigator():IsPlayer() end)
    pcall(function() same = self:GetEntityID().hash == c.npc:GetEntityID().hash end)
    if not (mine and same) then return end
    c.dmgAt = S.clock
    pcall(function() c.dmg = ("%.0f"):format(ev.totalDamageReceived) end)
  end) end)
  log("damage hook " .. (okD and "ok" or "FAILED: the finisher falls back to the timer"))
end)

registerForEvent("onUpdate", function(dt)
  S.clock = S.clock + dt
  if S.open and S.clock - S.open.t0 >= S.open.len then pcall(closeGuard, "time") end
  if S.lock then local ok, err = pcall(tickLock); if not ok then log("lock FAILED: " .. tostring(err)); pcall(unlockHim, "error") end end
  if not S.tdReady and S.clock - (S.tdAsk or -9) > 1 then          -- the takedown's files: ready before the first fight
    S.tdAsk = S.clock
    pcall(function() local p = player(); if p then local r = tdLoad(p); if r ~= "loading" then S.tdReady = true; log(("takedown files (%s V): %s"):format(isMale(p) and "male" or "female", r)) end end end)
  end
  if S.cam then pcall(camTick) end
  if S.after then pcall(tdAfter) end
  if BX.ka.ask then local ok, err = pcall(BX.ka.wait, player()); if not ok then BX.ka.ask = nil; log("karate FAILED: " .. tostring(err)) end end
  if BX.ka.koOff and S.clock - BX.ka.koOff > 3.5 then BX.ka.finisherKO(true) end
  if BX.ka.stag then local ok, err = pcall(BX.ka.back, dt); if not ok then BX.ka.stag = nil; log("karate wake FAILED: " .. tostring(err)) end end
  if BX.ka.solo then local ok, err = pcall(BX.ka.soloTick); if not ok then log("karate solo FAILED: " .. tostring(err)); pcall(BX.ka.soloEnd, "error"); BX.ka.solo = nil end end
  if BX.ju.solo then local ok, err = pcall(BX.ju.soloTick); if not ok then log("judo solo FAILED: " .. tostring(err)); pcall(BX.ju.soloEnd, "error"); BX.ju.solo = nil end end
  if S.td then
    local p = player()
    if p then local ok, err = pcall(tdTick, p, dt); if not ok then log("takedown FAILED: " .. tostring(err)); pcall(function() tdSystem():LetGoV(p) end); pcall(tdEnd, p, "error") end else S.td = nil end
  end
  do local p = player(); if p then local ok, err = pcall(BX.watch, p, dt); if not ok then once("bxwatch", "boxing watch FAILED: " .. tostring(err)) end end end
  if S.cur then
    local p = player()
    if p then local ok, err = pcall(tick, p, dt); if not ok then log("tick FAILED: " .. tostring(err)); finish("error") end end
  end
end)

-- ---------------------------------------------------------------- the CET window "CTPO Counter Melee" (1.5.0)
-- the page's rows and words; shown with the CET overlay. A slider writes when it is let go, not while it is dragged
local UI = { open = false, edit = {}, note = nil }
registerForEvent("onOverlayOpen", function() S.uiOpen = true; pcall(mixBack, S.cam); UI.open = true; UI.note = nil end)
registerForEvent("onOverlayClose", function() S.uiOpen = false; UI.open = false; UI.edit = {} end)

local function uiSet(sys, i, v)
  local ok, done = pcall(function() return sys:SetRow(i, v) end)
  UI.note = not (ok and done == true) and ("Could not change \"" .. ROWS[i].name .. "\".") or nil
end

local function drawSettings()
  local sys = settingsSystem()
  if not sys then ImGui.TextWrapped("Load a save to change these settings."); return end
  local busy, live = false, true
  pcall(function() busy = sys:Busy() == true; live = sys:Live() == true end)
  if busy then ImGui.TextWrapped("Mod Settings is open or has changes not applied yet. Apply or close it to change these settings here.") end
  if not live then ImGui.TextWrapped("Mod Settings is not installed: changes last until you close the game.") end
  local v = readSettings(sys)
  if busy then ImGui.BeginDisabled(true) end
  for _, i in ipairs({ 1, 2, 8, 9, 10, 11, 12, 13, 14, 15, 3, 4, 5, 6, 7 }) do
    local row = ROWS[i]
    local cur = v[row.key]
    if row.style and v.stance ~= 1 then
    elseif row.kind == "bool" then
      local x, hit = ImGui.Checkbox(row.name, cur)
      if hit and not busy then uiSet(sys, i, x and 1 or 0) end
    elseif row.kind == "stance" then
      local names = {}
      for n = 0, #STANCES do names[#names + 1] = STANCES[n].name end
      local x, hit = ImGui.Combo(row.name, cur, names, #names)
      if hit and not busy and x ~= cur then uiSet(sys, i, x) end
    else
      local x, hit = ImGui.SliderFloat(row.name, UI.edit[i] or cur, row.min, row.max, row.fmt)
      if hit then UI.edit[i] = math.max(row.min, math.min(row.max, math.floor(x / row.step + 0.5) * row.step)) end
      if UI.edit[i] and not ImGui.IsItemActive() then
        if not busy then uiSet(sys, i, UI.edit[i]) end
        UI.edit[i] = nil
      end
    end
    if (not row.style or v.stance == 1) and ImGui.IsItemHovered() then ImGui.SetTooltip((row.tip:gsub("%%", "%%%%"))) end
  end
  if ImGui.Button("Reset to defaults") and not busy then
    UI.edit = {}
    local ok, done = pcall(function() return sys:ResetAll() end)
    UI.note = not (ok and done == true) and "Could not reset the settings." or nil
  end
  if busy then ImGui.EndDisabled() end
  ImGui.TextWrapped("Changes apply from your next counterattack.")
  if UI.note then ImGui.TextWrapped(UI.note) end
end

registerForEvent("onDraw", function()
  if not UI.open then return end
  ImGui.SetNextWindowSize(520, 325, ImGuiCond.FirstUseEver)
  if ImGui.Begin("CTPO Counter Melee") then
    local ok, err = pcall(drawSettings)
    if not ok then once("ui", "settings window: " .. tostring(err)) end
  end
  ImGui.End()
end)

-- a save loaded / the game shut down mid-counter: CTO's pick goes back
registerForEvent("onShutdown", function() pcall(BX.ka.soloEnd, "shutdown"); pcall(BX.ju.soloEnd, "shutdown"); if S.td then pcall(tdEnd, player(), "shutdown") end; pcall(camOff); if S.cur then finish("shutdown") end; pcall(closeGuard, "shutdown"); pcall(unlockHim, "shutdown") end)

-- live tuning: GetMod("MeleeCounterattack").cfg.tdKa / .bx; lost when the game closes
CFG.bx = BX
return { cfg = CFG }
