// Melee Counterattack, counter takedown (1.6.0): what the CET module cannot do itself. Loads our effect entry, checks the
// enemy and the floor, starts the pair the way the game starts its own finishers, knocks him out, reads the state back.

// is the part that lets him go limp switched on (the game switches it back on whenever a protection on him ends)
@addMethod(NPCPuppet)
public func McRagdollOn() -> Bool {
  return IsDefined(this.m_npcRagdollComponent) && this.m_npcRagdollComponent.IsEnabled();
}

// his ragdoll comes back by itself, whatever happens to the takedown
public class McTakedownRagBack extends DelayCallback {
  public let m_target: wref<NPCPuppet>;
  public let m_sys: wref<McTakedownSystem>;
  public let m_run: Int32;
  public func Call() -> Void {
    if IsDefined(this.m_sys) && this.m_sys.HoldRun() == this.m_run { this.m_sys.HoldOff(this.m_target); }
  }
}

// V can be hurt again, whatever happens to the takedown
public class McJudoGuardEnd extends DelayCallback {
  public let m_player: wref<PlayerPuppet>;
  public let m_sys: wref<McTakedownSystem>;
  public let m_run: Int32;
  public func Call() -> Void {
    if IsDefined(this.m_sys) && IsDefined(this.m_player) && this.m_sys.JudoGuardRun() == this.m_run { this.m_sys.JudoGuardOff(this.m_player); }
  }
}

// the blood stays on his face for a while, then fades; at once when he is gone
public class McBloodEnd extends DelayCallback {
  public let m_target: wref<NPCPuppet>;
  public let m_fx: ref<FxInstance>;
  public let m_left: Int32;
  public func Call() -> Void {
    if !IsDefined(this.m_fx) || !this.m_fx.IsValid() { return; }
    if !IsDefined(this.m_target) || !this.m_target.IsAttached() { this.m_fx.Kill(); return; }
    this.m_left -= 1;
    if this.m_left <= 0 { this.m_fx.BreakLoop(); return; }
    GameInstance.GetDelaySystem(this.m_target.GetGame()).DelayCallback(this, 2.0, true);
  }
}

public class McTakedownSystem extends ScriptableSystem {
  private let m_blood: array<ref<ResourceToken>>;
  private let m_ref: EffectRef;
  private let m_karate: EffectRef;
  private let m_judo: EffectRef;
  private let m_guard: Int32;
  private let m_asked: Bool;
  private let m_male: Bool;
  private let m_boss: Bool;
  private let m_slope: Int32;
  private let m_turn: Float;
  private let m_off: Float;
  private let m_held: wref<NPCPuppet>;
  private let m_run: Int32;

  // her takedowns or his: only the player's own V is loaded, never both
  public func Load(male: Bool) -> Void {
    if this.m_asked && Equals(this.m_male, male) { return; }
    this.m_male = male;
    if male {
      ResourceRef.LoadPath(this.m_ref.set, r"melee_counter\\takedown\\mc_takedown_m.es");
      ResourceRef.LoadPath(this.m_karate.set, r"melee_counter\\karate\\mc_karate_m.es");
      ResourceRef.LoadPath(this.m_judo.set, r"melee_counter\\judo\\mc_judo_m.es");
    } else {
      ResourceRef.LoadPath(this.m_ref.set, r"melee_counter\\takedown\\mc_takedown_f.es");
      ResourceRef.LoadPath(this.m_karate.set, r"melee_counter\\karate\\mc_karate_f.es");
      ResourceRef.LoadPath(this.m_judo.set, r"melee_counter\\judo\\mc_judo_f.es");
    }
    if !this.m_asked {
      this.AskBlood(r"melee_counter\\takedown\\mc_blood_nose.effect");
      this.AskBlood(r"melee_counter\\takedown\\mc_blood_drip.effect");
      this.AskBlood(r"melee_counter\\takedown\\mc_blood_mouth.effect");
      this.AskBlood(r"melee_counter\\takedown\\mc_blood_brow.effect");
      this.AskBlood(r"melee_counter\\takedown\\mc_blood_cheek.effect");
      this.AskBlood(r"melee_counter\\takedown\\mc_blood_neck.effect");
      this.AskBlood(r"melee_counter\\takedown\\mc_blood_full.effect");
      this.AskBlood(r"melee_counter\\takedown\\mc_blood_chest.effect");
      this.AskBlood(r"melee_counter\\takedown\\mc_blood_run.effect");
      this.AskBlood(r"melee_counter\\takedown\\mc_blood_pool.effect");
    }
    this.m_asked = true;
  }

  private func AskBlood(path: ResRef) -> Void {
    ArrayPush(this.m_blood, GameInstance.GetResourceDepot().LoadResource(path));
  }

  // a machine does not bleed
  public func Bleeds(target: ref<GameObject>) -> Bool {
    let npc: ref<NPCPuppet> = target as NPCPuppet;
    return IsDefined(npc) && !npc.IsAndroid() && !npc.IsMechanical();
  }

  // the moment the fist lands: one of the game's own effects every human body has, on the face (nose or mouth) or in the head
  public func Spray(target: ref<GameObject>, name: CName) -> String {
    let npc: ref<NPCPuppet> = target as NPCPuppet;
    if !IsDefined(npc) || !npc.IsAttached() { return "he is gone"; }
    GameObjectEffectHelper.StartEffectEvent(npc, name, false);
    return "";
  }

  // blood that stays on him and moves with his head or chest. which = 0 to 9 (the order above), place in his Head or Chest joint: x up the
  // face, y out of it (minus), z to his right. "" = it is there
  public func Stain(target: ref<GameObject>, slot: CName, which: Int32, x: Float, y: Float, z: Float, seconds: Float) -> String {
    let npc: ref<NPCPuppet> = target as NPCPuppet;
    let fx: FxResource;
    let head: WorldTransform;
    let local: WorldTransform;
    let pos: Vector4 = new Vector4(x, y, z, 1.0);
    let rot: Quaternion = new Quaternion(0.7071068, 0.0, 0.0, 0.7071068);
    let wp: WorldPosition;
    let inst: ref<FxInstance>;
    let end: ref<McBloodEnd>;
    if !IsDefined(npc) || !npc.IsAttached() { return "he is gone"; }
    if which < 0 || which >= ArraySize(this.m_blood) { return "no such file"; }
    if this.m_blood[which].IsFailed() { return "the file did not load"; }
    if !this.m_blood[which].IsLoaded() { return "the file is still loading"; }
    if !IsDefined(npc.GetSlotComponent()) || !npc.GetSlotComponent().GetSlotTransform(slot, head) { return "no such slot"; }
    if which == 0 { fx.effect *= r"melee_counter\\takedown\\mc_blood_nose.effect"; }
    if which == 1 { fx.effect *= r"melee_counter\\takedown\\mc_blood_drip.effect"; }
    if which == 2 { fx.effect *= r"melee_counter\\takedown\\mc_blood_mouth.effect"; }
    if which == 3 { fx.effect *= r"melee_counter\\takedown\\mc_blood_brow.effect"; }
    if which == 4 { fx.effect *= r"melee_counter\\takedown\\mc_blood_cheek.effect"; }
    if which == 5 { fx.effect *= r"melee_counter\\takedown\\mc_blood_neck.effect"; }
    if which == 6 { fx.effect *= r"melee_counter\\takedown\\mc_blood_full.effect"; }
    if which == 7 { fx.effect *= r"melee_counter\\takedown\\mc_blood_chest.effect"; }
    if which == 8 { fx.effect *= r"melee_counter\\takedown\\mc_blood_run.effect"; }
    if which == 9 { fx.effect *= r"melee_counter\\takedown\\mc_blood_pool.effect"; }
    WorldTransform.SetPosition(local, pos);
    WorldTransform.SetOrientation(local, rot);
    WorldPosition.SetVector4(wp, WorldPosition.ToVector4(WorldTransform.GetWorldPosition(head)) + Quaternion.Transform(WorldTransform.GetOrientation(head), new Vector4(x, y, z, 0.0)));
    WorldTransform.SetWorldPosition(head, wp);
    WorldTransform.SetOrientation(head, WorldTransform.GetOrientation(head) * rot);
    inst = GameInstance.GetFxSystem(npc.GetGame()).SpawnEffect(fx, head);
    if !IsDefined(inst) { return "the game made no effect"; }
    inst.AttachToSlot(npc, entAttachmentTarget.Transform, slot, local);
    end = new McBloodEnd();
    end.m_target = npc;
    end.m_fx = inst;
    end.m_left = Max(1, Cast<Int32>(seconds / 2.0));
    GameInstance.GetDelaySystem(npc.GetGame()).DelayCallback(end, 2.0, true);
    return "";
  }

  public func State() -> String {
    if ResourceRef.IsLoaded(this.m_ref.set) { return "loaded"; }
    if ResourceRef.IsFailed(this.m_ref.set) { return "failed"; }
    return this.m_asked ? "loading" : "not asked";
  }

  // which of our enemy bodies he has ("" = none: children, machines, unusual bodies). The big women of the Animals use the
  // big man's skeleton, and so do most bosses; Adam Smasher and Sasquatch are massive
  public func Body(target: ref<GameObject>) -> String {
    let npc: ref<NPCPuppet> = target as NPCPuppet;
    let b: CName;
    if !IsDefined(npc) { return ""; }
    b = npc.GetBodyType();
    if Equals(b, n"ManAverage") { return "ma"; }
    if Equals(b, n"WomanAverage") { return "wa"; }
    if Equals(b, n"ManBig") || Equals(b, n"WomanBig") { return "mb"; }
    if Equals(b, n"ManFat") { return "mf"; }
    if Equals(b, n"ManMassive") { return "mm"; }
    return "";
  }

  // the bodies men and women share: the cry that fits (the other clips carry their own)
  public func Cry(target: ref<GameObject>, long: Bool) -> String {
    let npc: ref<NPCPuppet> = target as NPCPuppet;
    let woman: Bool;
    if !IsDefined(npc) || !npc.IsAttached() { return "he is gone"; }
    woman = Equals(npc.GetResolvedGenderName(), n"Female");
    if long {
      GameObject.PlaySoundEvent(npc, woman ? n"ono_finisher_f_pain_long_set_01" : n"ono_finisher_m_pain_long_set_05");
    } else {
      GameObject.PlaySoundEvent(npc, woman ? n"ono_finisher_f_pain_short_set_01" : n"ono_finisher_m_pain_short_set_05");
    }
    return "";
  }

  // bosses, and whoever the game never lets fall unconscious: beaten the way damage beats them
  private func ByHealth(npc: ref<NPCPuppet>) -> Bool {
    return npc.IsBoss() || npc.IsMaxTac() || GameInstance.GetStatsSystem(npc.GetGame()).GetStatValue(Cast<StatsObjectID>(npc.GetEntityID()), gamedataStatType.UnconsciousImmunity) > 0.0;
  }

  // "" = he can be taken down
  public func Check(player: ref<PlayerPuppet>, target: ref<GameObject>) -> String {
    let npc: ref<NPCPuppet> = target as NPCPuppet;
    let gm: ref<GodModeSystem>;
    let ws: ref<WorkspotGameSystem>;
    if !IsDefined(player) || !IsDefined(npc) || !npc.IsAttached() { return "no enemy"; }
    if npc.IsDead() || ScriptedPuppet.IsDefeated(npc) { return "he is down already"; }
    if npc.IsMechanical() && !npc.IsAndroid() { return "a machine"; }
    if Equals(this.Body(npc), "") { return "no takedown for the body " + NameToString(npc.GetBodyType()); }
    gm = GameInstance.GetGodModeSystem(npc.GetGame());
    if gm.HasGodMode(npc.GetEntityID(), gameGodModeType.Immortal) || gm.HasGodMode(npc.GetEntityID(), gameGodModeType.Invulnerable) { return "he cannot be beaten (story)"; }
    if npc.IsRagdolling() { return "he is falling"; }
    ws = GameInstance.GetWorkspotSystem(npc.GetGame());
    if ws.IsActorInWorkspot(npc) || ws.IsActorInWorkspot(player) { return "one of them is in another animation"; }
    return "";
  }

  private func Hit(a: Vector4, b: Vector4, group: CName, out z: Float) -> Bool {
    let r: TraceResult;
    if GameInstance.GetSpatialQueriesSystem(this.GetGameInstance()).SyncRaycastByCollisionGroup(a, b, group, r, false, false) {
      z = r.position.Z;
      return true;
    }
    return false;
  }

  // The game drops a living enemy into his ragdoll when uneven ground touches him, and then our clip moves him no more
  // (tests 1 to 4: 7 of 16 takedowns, never before 2.45 s: the finisher effect on him, renewed every 2.5 s, let the game
  // switch his ragdoll back on). One protection of our own without a gap keeps it off while the pair plays
  public func HoldOn(npc: ref<NPCPuppet>, backstop: Float) -> Void {
    let cb: ref<McTakedownRagBack> = new McTakedownRagBack();
    this.m_run += 1;
    this.m_held = npc;
    GameInstance.GetGodModeSystem(npc.GetGame()).AddGodMode(npc.GetEntityID(), gameGodModeType.Invulnerable, n"McTakedownHim");
    npc.QueueEvent(CreateDisableRagdollEvent(n"McTakedown"));
    npc.SetDisableRagdoll(true);
    cb.m_target = npc;
    cb.m_sys = this;
    cb.m_run = this.m_run;
    GameInstance.GetDelaySystem(npc.GetGame()).DelayCallback(cb, backstop, true);
  }

  // each frame of the pair: "" = all is well; off again if something switched it on, and out of the ragdoll if he is in it
  public func HoldTick(target: ref<GameObject>) -> String {
    let npc: ref<NPCPuppet> = target as NPCPuppet;
    let r: String = "";
    if !IsDefined(npc) || !IsDefined(this.m_held) || npc.IsDead() { return ""; }
    if npc.IsRagdolling() {
      r = "limp";
      npc.QueueEvent(CreateDisableRagdollEvent(n"McTakedown"));
    } else {
      if npc.McRagdollOn() { r = "on"; }
    }
    if NotEquals(r, "") { npc.SetDisableRagdoll(true); }
    return r;
  }

  public func HoldRun() -> Int32 { return this.m_run; }

  public func HoldOff(npc: wref<NPCPuppet>) -> Void {
    if !IsDefined(this.m_held) || !IsDefined(npc) || NotEquals(this.m_held.GetEntityID(), npc.GetEntityID()) { return; }
    this.m_held = null;
    GameInstance.GetGodModeSystem(npc.GetGame()).RemoveGodMode(npc.GetEntityID(), gameGodModeType.Invulnerable, n"McTakedownHim");
    if npc.IsAttached() { npc.SetDisableRagdoll(false, true, true); }
  }

  // The ground from V along (dx, dy). Our clips exist for 13 slopes (-0.24 to +0.24 m per metre, 0.04 apart): "" = room
  // there, m_slope = the one that fits best (0-12), above all from 2 m on, where he lies; m_off = its biggest gap there
  private func Ground(o: Vector4, dx: Float, dy: Float, tol: Float) -> String {
    let d: Float = 0.5;
    let last: Float = o.Z;
    let a: Vector4;
    let b: Vector4;
    let z: Float;
    let best: Float;
    let zs: array<Float>;
    let k: Float;
    let j: Int32 = 0;
    let w: Float;
    let wOff: Float;
    let least: Float = 9999.0;
    let h: Float;
    let side: Float;
    let i: Int32 = 0;
    while d <= 4.05 {
      a = new Vector4(o.X + dx * d, o.Y + dy * d, last + 0.6, 1.0);
      b = new Vector4(a.X, a.Y, last - 0.9, 1.0);
      best = -9999.0;
      if this.Hit(a, b, n"Static", z) { best = z; }
      if this.Hit(a, b, n"Terrain", z) && z > best { best = z; }
      if best < -9998.0 { return "no floor " + FloatToStringPrec(d, 1) + " m ahead"; }
      ArrayPush(zs, best - o.Z);
      last = best;
      d += 0.5;
    }
    while j <= 12 {
      k = Cast<Float>(j - 6) * 0.04;
      w = 0.0;
      wOff = 0.0;
      i = 0;
      while i < ArraySize(zs) {
        h = zs[i] - k * 0.5 * Cast<Float>(i + 1);
        w = MaxF(w, AbsF(h) * (i >= 3 ? 1.0 : 0.4));
        if i >= 3 && AbsF(h) > AbsF(wOff) { wOff = h; }
        i += 1;
      }
      if w < least { least = w; this.m_slope = j; this.m_off = wOff; }
      j += 1;
    }
    k = Cast<Float>(this.m_slope - 6) * 0.04;
    if least > tol { return "the ground is " + FloatToStringPrec(this.m_off, 2) + " m off the best slope"; }
    side = -0.30;
    while side < 0.35 {
      h = 0.45;
      while h < 1.40 {
        a = new Vector4(o.X - dy * side, o.Y + dx * side, o.Z + h, 1.0);
        b = new Vector4(a.X + dx * 3.9, a.Y + dy * 3.9, a.Z + k * 3.9, 1.0);
        if this.Hit(a, b, n"Static", z) || this.Hit(a, b, n"Terrain", z) || this.Hit(a, b, n"Vehicle", z) {
          return "something is in the way, " + FloatToStringPrec(h, 2) + " m up";
        }
        h += 0.40;
      }
      side += 0.30;
    }
    return "";
  }

  // "" = there is room: straight at him, or with V turned a little (Turn(), degrees, + = to her left). Good ground first
  public func Plan(player: ref<PlayerPuppet>, dx: Float, dy: Float) -> String {
    let o: Vector4 = player.GetWorldPosition();
    let turns: array<Float> = [0.0, 15.0, -15.0, 30.0, -30.0, 45.0, -45.0];
    let first: String = "";
    let r: String;
    let pass: Int32 = 0;
    let i: Int32;
    let c: Float;
    let s: Float;
    while pass < 2 {
      i = 0;
      while i < ArraySize(turns) {
        c = CosF(Deg2Rad(turns[i]));
        s = SinF(Deg2Rad(turns[i]));
        r = this.Ground(o, dx * c - dy * s, dx * s + dy * c, pass == 0 ? 0.18 : 0.45);
        if Equals(r, "") { this.m_turn = turns[i]; return ""; }
        if Equals(first, "") { first = r; }
        i += 1;
      }
      pass += 1;
    }
    return first;
  }

  public func Slope() -> Int32 { return this.m_slope; }
  public func Turn() -> Float { return this.m_turn; }
  public func Off() -> Float { return this.m_off; }

  // the game's own finisher protections, 3.5 s each: asked again while the pair plays
  public func Protect(player: ref<PlayerPuppet>, target: ref<GameObject>) -> Void {
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(player.GetGame());
    if StatusEffectSystem.ObjectHasStatusEffect(player, t"BaseStatusEffect.PlayerInFinisherWorkspot") {
      ses.SetStatusEffectRemainingDuration(player.GetEntityID(), t"BaseStatusEffect.PlayerInFinisherWorkspot", 3.50);
    } else {
      StatusEffectHelper.ApplyStatusEffect(player, t"BaseStatusEffect.PlayerInFinisherWorkspot");
    }
    if !IsDefined(target) { return; }
    if StatusEffectSystem.ObjectHasStatusEffect(target, t"BaseStatusEffect.DefeatedFinisherWorkspot") {
      ses.SetStatusEffectRemainingDuration(target.GetEntityID(), t"BaseStatusEffect.DefeatedFinisherWorkspot", 3.50);
    } else {
      StatusEffectHelper.ApplyStatusEffect(target, t"BaseStatusEffect.DefeatedFinisherWorkspot");
    }
  }

  public func Unprotect(player: ref<PlayerPuppet>, target: ref<GameObject>) -> Void {
    if IsDefined(player) {
      StatusEffectHelper.RemoveStatusEffect(player, t"BaseStatusEffect.PlayerInFinisherWorkspot");
      GameInstance.GetGodModeSystem(player.GetGame()).RemoveGodMode(player.GetEntityID(), gameGodModeType.Invulnerable, n"McTakedown");
      SaveLocksManager.RequestSaveLockRemove(player.GetGame(), n"McTakedown");
    }
    if IsDefined(target) {
      this.HoldOff(target as NPCPuppet);
      StatusEffectHelper.RemoveStatusEffect(target, t"BaseStatusEffect.DefeatedFinisherWorkspot");
    }
  }

  // "" = started
  public func Start(player: ref<PlayerPuppet>, target: ref<GameObject>, tag: CName) -> String {
    let fx: ref<EffectInstance>;
    let r: EffectRef;
    if StrBeginsWith(NameToString(tag), "mc_ka_") {
      if !ResourceRef.IsLoaded(this.m_karate.set) { return "the karate entry is " + this.KarateState(); }
      r.set = this.m_karate.set;
    } else { if StrBeginsWith(NameToString(tag), "mc_ju_") {
      if NotEquals(this.JudoState(), "loaded") { return "the judo entry is " + this.JudoState(); }
      r.set = this.m_judo.set;
    } else {
      if !ResourceRef.IsLoaded(this.m_ref.set) { return "the effect entry is " + this.State(); }
      r.set = this.m_ref.set;
    } }
    r.tag = tag;
    fx = GameInstance.GetGameEffectSystem(player.GetGame()).CreateEffect(r, player);
    if !IsDefined(fx) { return "the game made no effect"; }
    EffectData.SetVector(fx.GetSharedData(), GetAllBlackboardDefs().EffectSharedData.position, target.GetWorldPosition());
    EffectData.SetEntity(fx.GetSharedData(), GetAllBlackboardDefs().EffectSharedData.entity, target);
    GameInstance.GetGodModeSystem(player.GetGame()).AddGodMode(player.GetEntityID(), gameGodModeType.Invulnerable, n"McTakedown");
    SaveLocksManager.RequestSaveLockAdd(player.GetGame(), n"McTakedown");
    this.Protect(player, target);
    this.HoldOn(target as NPCPuppet, 14.0);
    AnimationControllerComponent.PushEventToObjAndHeldItems(player, n"ForceReady");
    if !fx.Run() {
      this.Unprotect(player, target);
      return "the effect did not run: " + fx.GetLastError();
    }
    AnimationControllerComponent.PushEventToObjAndHeldItems(player, n"ForceReady");
    return "";
  }

  public func JudoState() -> String {
    if !this.m_asked { return "not asked"; }
    if ResourceRef.IsLoaded(this.m_judo.set) { return "loaded"; }
    if ResourceRef.IsFailed(this.m_judo.set) { return "failed"; }
    return "loading";
  }

  // The Judo takedown, V facing (dx, dy), his punch from V's left (side 1) or right (-1). "" = there is room, and m_slope = the slope that
  // fits best (0-12, 6 = flat, 0.04 m per metre apart): the floor is within 0.20 m of it wherever the two come down, nothing in between
  public func JudoRoom(player: ref<PlayerPuppet>, dx: Float, dy: Float, side: Float) -> String {
    let o: Vector4 = player.GetWorldPosition();
    let ahead: array<Float> = [1.60, 1.20, 1.20, 0.30, 0.30, -0.50, -0.50, -0.90];
    let left: array<Float> = [0.00, 0.70, -0.70, 0.85, -0.85, 0.60, -0.60, 0.00];
    let i: Int32 = 0;
    let a: Vector4;
    let b: Vector4;
    let z: Float;
    let best: Float;
    let h: Float;
    let zs: array<Float>;
    let k: Float;
    let w: Float;
    let least: Float = 9999.0;
    let j: Int32 = 0;
    while i < ArraySize(ahead) {
      a = new Vector4(o.X + dx * ahead[i] - dy * left[i] * side, o.Y + dy * ahead[i] + dx * left[i] * side, o.Z + 0.7, 1.0);
      b = new Vector4(a.X, a.Y, o.Z - 0.7, 1.0);
      best = -9999.0;
      if this.Hit(a, b, n"Static", z) { best = z; }
      if this.Hit(a, b, n"Terrain", z) && z > best { best = z; }
      if best < -9998.0 { return "no floor where they land"; }
      ArrayPush(zs, best - o.Z);
      i += 1;
    }
    while j <= 12 {
      k = Cast<Float>(j - 6) * 0.04;
      w = 0.0;
      i = 0;
      while i < ArraySize(zs) {
        w = MaxF(w, AbsF(zs[i] - k * ahead[i]));
        i += 1;
      }
      if w < least { least = w; this.m_slope = j; }
      j += 1;
    }
    k = Cast<Float>(this.m_slope - 6) * 0.04;
    if least > 0.20 { return "the ground is " + FloatToStringPrec(least, 2) + " m off the best slope"; }
    i = 0;
    while i < ArraySize(ahead) {
      h = 0.35;
      while h < 1.40 {
        a = new Vector4(o.X, o.Y, o.Z + h, 1.0);
        b = new Vector4(o.X + dx * ahead[i] - dy * left[i] * side, o.Y + dy * ahead[i] + dx * left[i] * side, o.Z + h + k * ahead[i], 1.0);
        if this.Hit(a, b, n"Static", z) || this.Hit(a, b, n"Terrain", z) || this.Hit(a, b, n"Vehicle", z) { return "something is in the way"; }
        h += 0.45;
      }
      i += 1;
    }
    return "";
  }

  // V cannot be hurt for so many seconds (V still lies there, or is getting up), and no save is made with it on. 0 = over now
  public func JudoGuard(player: ref<PlayerPuppet>, seconds: Float) -> Void {
    let cb: ref<McJudoGuardEnd>;
    this.m_guard += 1;
    if seconds <= 0.0 { this.JudoGuardOff(player); return; }
    GameInstance.GetGodModeSystem(player.GetGame()).AddGodMode(player.GetEntityID(), gameGodModeType.Invulnerable, n"McJudo");
    SaveLocksManager.RequestSaveLockAdd(player.GetGame(), n"McJudo");
    cb = new McJudoGuardEnd();
    cb.m_player = player;
    cb.m_sys = this;
    cb.m_run = this.m_guard;
    GameInstance.GetDelaySystem(player.GetGame()).DelayCallback(cb, seconds, true);
  }

  // one of the game's own faces on him, as its reaction system sets them. "ok" = sent
  public func Face(target: ref<GameObject>, category: Int32, idle: Int32) -> String {
    let npc: ref<NPCPuppet> = target as NPCPuppet;
    let f: ref<AnimFeature_FacialReaction>;
    if !IsDefined(npc) || !npc.IsAttached() || npc.IsDead() { return "he is gone or dead"; }
    f = new AnimFeature_FacialReaction();
    f.category = category;
    f.idle = idle;
    AnimationControllerComponent.ApplyFeatureToReplicate(npc, n"FacialReaction", f);
    return "ok";
  }

  // his voice: what = effort_short, effort_long, pain_short or pain_long. pick = any number, always the same for him: it chooses one of
  // the game's voice sets (5 for men, 4 for women). Gives back the sound's name
  public func Voice(target: ref<GameObject>, what: String, pick: Int32) -> String {
    let npc: ref<NPCPuppet> = target as NPCPuppet;
    let s: String;
    if !IsDefined(npc) || !npc.IsAttached() || npc.IsDead() { return "he is gone or dead"; }
    if Equals(npc.GetResolvedGenderName(), n"Female") {
      s = "ono_generic_f_" + what + "_set_0" + IntToString(pick % 4 + 1);
    } else {
      s = "ono_generic_m_" + what + "_set_0" + IntToString(pick % 5 + 1);
    }
    GameObject.PlaySoundEvent(npc, StringToName(s));
    return s;
  }

  public func Sound(target: ref<GameObject>, what: CName) -> String {
    if !IsDefined(target) || !target.IsAttached() { return "gone"; }
    GameObject.PlaySoundEvent(target, what);
    return "ok";
  }

  public func JudoGuardRun() -> Int32 { return this.m_guard; }

  public func JudoGuardOff(player: ref<PlayerPuppet>) -> Void {
    GameInstance.GetGodModeSystem(player.GetGame()).RemoveGodMode(player.GetEntityID(), gameGodModeType.Invulnerable, n"McJudo");
    SaveLocksManager.RequestSaveLockRemove(player.GetGame(), n"McJudo");
  }

  public func KarateState() -> String {
    if !this.m_asked { return "not asked"; }
    if ResourceRef.IsLoaded(this.m_karate.set) { return "loaded"; }
    if ResourceRef.IsFailed(this.m_karate.set) { return "failed"; }
    return "loading";
  }

  // the Karate counter, V facing (dx, dy); he ends 1.7 m ahead and 0.85 m to V's right (side 1) or left (-1). "" = room there, and
  // m_slope = the slope that fits best (0-12, 6 = flat, 0.04 m per metre apart), as for the takedowns
  public func KarateRoom(player: ref<PlayerPuppet>, dx: Float, dy: Float, side: Float) -> String {
    let o: Vector4 = player.GetWorldPosition();
    let a: Vector4;
    let b: Vector4;
    let z: Float;
    let best: Float;
    let d: Float = 0.5;
    let h: Float = 0.45;
    let ex: Float = dx * 1.7 + dy * 0.85 * side;
    let ey: Float = dy * 1.7 - dx * 0.85 * side;
    let zs: array<Float>;
    let k: Float;
    let w: Float;
    let off: Float;
    let least: Float = 9999.0;
    let i: Int32;
    let j: Int32 = 0;
    while d <= 1.05 {
      a = new Vector4(o.X + ex * d, o.Y + ey * d, o.Z + 0.7, 1.0);
      b = new Vector4(a.X, a.Y, o.Z - 0.7, 1.0);
      best = -9999.0;
      if this.Hit(a, b, n"Static", z) { best = z; }
      if this.Hit(a, b, n"Terrain", z) && z > best { best = z; }
      if best < -9998.0 { return "no floor where he goes"; }
      ArrayPush(zs, best - o.Z);
      d += 0.25;
    }
    while j <= 12 {
      k = Cast<Float>(j - 6) * 0.04;
      w = 0.0;
      i = 0;
      while i < ArraySize(zs) {
        off = zs[i] - k * 1.7 * (0.5 + 0.25 * Cast<Float>(i));
        w = MaxF(w, AbsF(off));
        i += 1;
      }
      if w < least { least = w; this.m_slope = j; }
      j += 1;
    }
    k = Cast<Float>(this.m_slope - 6) * 0.04;
    if least > 0.20 { return "the ground is " + FloatToStringPrec(least, 2) + " m off the best slope"; }
    while h < 1.40 {
      a = new Vector4(o.X, o.Y, o.Z + h, 1.0);
      b = new Vector4(o.X + ex * 1.2, o.Y + ey * 1.2, o.Z + h + k * 2.04, 1.0);
      if this.Hit(a, b, n"Static", z) || this.Hit(a, b, n"Terrain", z) || this.Hit(a, b, n"Vehicle", z) { return "something is in the way"; }
      b = new Vector4(o.X + dx * 1.6, o.Y + dy * 1.6, o.Z + h + k * 1.6, 1.0);
      if this.Hit(a, b, n"Static", z) || this.Hit(a, b, n"Terrain", z) || this.Hit(a, b, n"Vehicle", z) { return "something is in the way"; }
      h += 0.40;
    }
    return "";
  }

  // the kick lands: percent of his health goes. "" = he stays up, "down" = it finishes him (then BossDown each frame)
  public func KarateHit(player: ref<PlayerPuppet>, target: ref<GameObject>, percent: Float) -> String {
    let npc: ref<NPCPuppet> = target as NPCPuppet;
    let pools: ref<StatPoolsSystem>;
    let id: StatsObjectID;
    if !IsDefined(npc) || !npc.IsAttached() { return "he is gone"; }
    pools = GameInstance.GetStatPoolsSystem(npc.GetGame());
    id = Cast<StatsObjectID>(npc.GetEntityID());
    StatusEffectHelper.RemoveStatusEffect(npc, t"BaseStatusEffect.DefeatedFinisherWorkspot");
    GameInstance.GetGodModeSystem(npc.GetGame()).RemoveGodMode(npc.GetEntityID(), gameGodModeType.Invulnerable, n"McTakedownHim");
    if pools.GetStatPoolValue(id, gamedataStatPoolType.Health, true) <= percent {
      this.HoldOff(npc);
      pools.RequestSettingStatPoolValue(id, gamedataStatPoolType.Health, 0.0, player, false);
      return "down";
    }
    pools.RequestChangingStatPoolValue(id, gamedataStatPoolType.Health, -percent, player, false, true);
    return "";
  }

  public func InPair(who: ref<GameObject>) -> Bool {
    return IsDefined(who) && GameInstance.GetWorkspotSystem(who.GetGame()).IsActorInWorkspot(who);
  }

  // "" = done
  public func KnockOut(player: ref<PlayerPuppet>, target: ref<GameObject>) -> String {
    let npc: ref<NPCPuppet> = target as NPCPuppet;
    if !IsDefined(npc) || !npc.IsAttached() { return "he is gone"; }
    this.HoldOff(npc);
    if npc.IsDead() { return "he is dead"; }
    StatusEffectHelper.RemoveStatusEffect(npc, t"BaseStatusEffect.DefeatedFinisherWorkspot");
    this.m_boss = this.ByHealth(npc);
    if this.m_boss {
      if !ScriptedPuppet.IsDefeated(npc) {
        GameInstance.GetStatPoolsSystem(npc.GetGame()).RequestSettingStatPoolValue(Cast<StatsObjectID>(npc.GetEntityID()), gamedataStatPoolType.Health, 0.0, player, false);
      }
      return "boss";
    }
    if !ScriptedPuppet.IsDefeated(npc) {
      if !StatusEffectHelper.ApplyStatusEffect(npc, t"BaseStatusEffect.Unconscious", player.GetEntityID()) { return "the game refused the Unconscious state"; }
      ScriptedPuppet.SendActionSignal(npc, n"takedown_defeat", -1.00);
      ScriptedPuppet.SetBloodPuddleSettings(npc, false);
    }
    if !npc.IsRagdolling() { npc.QueueEvent(CreateForceRagdollEvent(n"McTakedown: knocked out")); }
    return "";
  }

  // a boss, each frame after his health is gone: limp as soon as the game has beaten him. "" = not yet
  public func BossDown(target: ref<GameObject>) -> String {
    let npc: ref<NPCPuppet> = target as NPCPuppet;
    if !IsDefined(npc) || !npc.IsAttached() { return "gone"; }
    if !ScriptedPuppet.IsDefeated(npc) && !npc.IsDead() { return ""; }
    if !npc.IsRagdolling() { npc.QueueEvent(CreateForceRagdollEvent(n"McTakedown: knocked out")); }
    return "beaten";
  }

  public func IsOut(target: ref<GameObject>) -> Bool {
    let npc: ref<NPCPuppet> = target as NPCPuppet;
    return IsDefined(npc) && StatusEffectSystem.ObjectHasStatusEffect(npc, t"BaseStatusEffect.Unconscious");
  }

  public func IsRag(target: ref<GameObject>) -> Bool {
    let npc: ref<NPCPuppet> = target as NPCPuppet;
    return IsDefined(npc) && npc.IsRagdolling();
  }

  public func LetGo(target: ref<GameObject>) -> Void {
    GameInstance.GetWorkspotSystem(target.GetGame()).StopNpcInWorkspot(target);
  }

  public func LetGoV(player: ref<PlayerPuppet>) -> Void {
    GameInstance.GetWorkspotSystem(player.GetGame()).SendFastExitSignal(player);
  }

  private func Slot(who: ref<GameObject>, slot: CName, out p: Vector4) -> Bool {
    let s: ref<ScriptedPuppet> = who as ScriptedPuppet;
    let w: WorldTransform;
    if !IsDefined(s) || !IsDefined(s.GetSlotComponent()) || !s.GetSlotComponent().GetSlotTransform(slot, w) { return false; }
    p = WorldPosition.ToVector4(WorldTransform.GetWorldPosition(w));
    return true;
  }

  // hostile people on their feet within range of V (the boxing counter watches their arms)
  public func Near(player: ref<PlayerPuppet>, range: Float) -> array<ref<NPCPuppet>> {
    let out: array<ref<NPCPuppet>>;
    let all: array<ref<NPCPuppet>> = player.GetNPCsAroundObject(range);
    let i: Int32 = 0;
    while i < ArraySize(all) {
      if IsDefined(all[i]) && ScriptedPuppet.IsActive(all[i]) && Equals(GameObject.GetAttitudeTowards(all[i], player), EAIAttitude.AIA_Hostile) { ArrayPush(out, all[i]); }
      i += 1;
    }
    return out;
  }

  // where they are, for the log
  public func Look(player: ref<PlayerPuppet>, target: ref<GameObject>) -> String {
    let l: Vector4;
    let r: Vector4;
    let h: Vector4;
    let hips: Vector4;
    let s: String;
    let n: Vector4 = target.GetWorldPosition();
    let v: Vector4 = player.GetWorldPosition();
    s = "roots " + FloatToStringPrec(Vector4.Distance2D(v, n), 2) + " m apart";
    if this.Slot(target, n"Hips", hips) { s += ", his hips " + FloatToStringPrec(hips.Z - n.Z, 2) + " m up"; }
    if this.Slot(target, n"Head", h) {
      s += ", head " + FloatToStringPrec(h.Z - n.Z, 2) + " m up";
      if this.Slot(player, n"LeftHand", l) { s += ", her left hand " + FloatToStringPrec(Vector4.Distance(l, h), 2) + " m from it"; }
      if this.Slot(player, n"RightHand", r) { s += ", right " + FloatToStringPrec(Vector4.Distance(r, h), 2) + " m"; }
    }
    return s;
  }

  public func After(target: ref<GameObject>) -> String {
    let npc: ref<NPCPuppet> = target as NPCPuppet;
    let p: Vector4;
    if !IsDefined(npc) || !npc.IsAttached() { return "gone"; }
    return "unconscious " + BoolToString(this.IsOut(npc)) + ", defeated " + BoolToString(ScriptedPuppet.IsDefeated(npc)) + ", dead " + BoolToString(npc.IsDead())
      + ", ragdoll " + BoolToString(npc.IsRagdolling()) + ", in the pair " + BoolToString(this.InPair(npc))
      + (this.Slot(npc, n"Hips", p) ? ", hips " + FloatToStringPrec(p.Z - npc.GetWorldPosition().Z, 2) + " m up" : "");
  }
}
