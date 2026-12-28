// CTO Counterattacks: the settings page of Melee Counterattack in Mod Settings (the framework CTO's own pages use).
// Mod Settings keeps the values. The CET side (MeleeCounterattack/init.lua) reads them at the start of each counter, and
// its CET window reads and writes the same ones through this system, so both menus always show the same.
// Without Mod Settings: no page, the defaults apply, the CET window then works until the game is closed.
// The defaults are version 1.0.1's values: with them the counters play exactly as before.

// new stances go at the END (saved choices keep their meaning), with the same number in init.lua's STANCES
enum CtoCounterStance {
  All = 0,
  Select = 1
}

public class CtoCounterSettings {
  @runtimeProperty("ModSettings.mod", "CTPO Counter Melee")
  @runtimeProperty("ModSettings.category", "Counterattacks")
  @runtimeProperty("ModSettings.category.order", "1")
  @runtimeProperty("ModSettings.displayName", "Counterattacks")
  @runtimeProperty("ModSettings.description", "On: a timed block against a fist attack plays this mod's counterattack. Off: the game and CTO handle the block as if this mod were not installed.")
  @runtimeProperty("ModSettings.order", "1")
  public let enabled: Bool = true;

  @runtimeProperty("ModSettings.mod", "CTPO Counter Melee")
  @runtimeProperty("ModSettings.category", "Stance")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "Stance")
  @runtimeProperty("ModSettings.description", "All: V takes turns between every fighting style. Select: only the styles switched on below.")
  @runtimeProperty("ModSettings.displayValues.All", "All")
  @runtimeProperty("ModSettings.displayValues.Select", "Select")
  @runtimeProperty("ModSettings.order", "2")
  public let stance: CtoCounterStance = CtoCounterStance.Select;

  @runtimeProperty("ModSettings.mod", "CTPO Counter Melee")
  @runtimeProperty("ModSettings.category", "Counterattacks")
  @runtimeProperty("ModSettings.category.order", "1")
  @runtimeProperty("ModSettings.displayName", "Counter distance (m)")
  @runtimeProperty("ModSettings.description", "How far away the enemy can be, in metres, for your counterattack to start. Farther away, the game's own counter plays.")
  @runtimeProperty("ModSettings.step", "0.1")
  @runtimeProperty("ModSettings.min", "1.0")
  @runtimeProperty("ModSettings.max", "4.5")
  @runtimeProperty("ModSettings.order", "3")
  public let distance: Float = 2.5;

  @runtimeProperty("ModSettings.mod", "CTPO Counter Melee")
  @runtimeProperty("ModSettings.category", "Enemy")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "Stun enemy at or below this health (%)")
  @runtimeProperty("ModSettings.description", "If the enemy's health is at or below this after your counter, he is stunned. Above it, he staggers. 0 = always stagger.")
  @runtimeProperty("ModSettings.step", "5")
  @runtimeProperty("ModSettings.min", "0")
  @runtimeProperty("ModSettings.max", "100")
  @runtimeProperty("ModSettings.order", "4")
  public let stunHealth: Int32 = 50;

  @runtimeProperty("ModSettings.mod", "CTPO Counter Melee")
  @runtimeProperty("ModSettings.category", "Enemy")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "Enemy can't block after counter (s)")
  @runtimeProperty("ModSettings.description", "How many seconds the enemy can't block after you counter him, so your next punches land. He can never block while he is still staggered or stunned.")
  @runtimeProperty("ModSettings.step", "0.5")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "6.0")
  @runtimeProperty("ModSettings.order", "5")
  public let noBlockTime: Float = 3.0;

  @runtimeProperty("ModSettings.mod", "CTPO Counter Melee")
  @runtimeProperty("ModSettings.category", "Counter takedown")
  @runtimeProperty("ModSettings.category.order", "4")
  @runtimeProperty("ModSettings.displayName", "Takedown enemy at or below this health (%)")
  @runtimeProperty("ModSettings.description", "Needs the Default style. Hold Block to take the enemy down if his health is at or below this when you block. Above it, the counter punch plays. 100 = at any health, 0 = never.")
  @runtimeProperty("ModSettings.step", "5")
  @runtimeProperty("ModSettings.min", "0")
  @runtimeProperty("ModSettings.max", "100")
  @runtimeProperty("ModSettings.order", "6")
  public let takedownHealth: Int32 = 100;

  @runtimeProperty("ModSettings.mod", "CTPO Counter Melee")
  @runtimeProperty("ModSettings.category", "Troubleshooting")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.displayName", "Write log")
  @runtimeProperty("ModSettings.description", "Records each counterattack in the mod's log file, for looking into problems.")
  @runtimeProperty("ModSettings.order", "7")
  public let writeLog: Bool = true;

  @runtimeProperty("ModSettings.mod", "CTPO Counter Melee")
  @runtimeProperty("ModSettings.category", "Stance")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "Default")
  @runtimeProperty("ModSettings.description", "Used when Stance is Select. V knocks the punch aside and throws a cross. The double leg takedown belongs to this style.")
  @runtimeProperty("ModSettings.order", "20")
  public let defaultStyle: Bool = true;

  @runtimeProperty("ModSettings.mod", "CTPO Counter Melee")
  @runtimeProperty("ModSettings.category", "Stance")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "Boxing")
  @runtimeProperty("ModSettings.description", "Used when Stance is Select. V ducks, weaves and throws a hook.")
  @runtimeProperty("ModSettings.order", "21")
  public let boxing: Bool = false;

  @runtimeProperty("ModSettings.mod", "CTPO Counter Melee")
  @runtimeProperty("ModSettings.category", "Stance")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "Muay Thai")
  @runtimeProperty("ModSettings.description", "Used when Stance is Select. This style has no animations yet.")
  @runtimeProperty("ModSettings.order", "22")
  public let muayThai: Bool = false;

  @runtimeProperty("ModSettings.mod", "CTPO Counter Melee")
  @runtimeProperty("ModSettings.category", "Stance")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "Kickboxing")
  @runtimeProperty("ModSettings.description", "Used when Stance is Select. This style has no animations yet.")
  @runtimeProperty("ModSettings.order", "23")
  public let kickboxing: Bool = false;

  @runtimeProperty("ModSettings.mod", "CTPO Counter Melee")
  @runtimeProperty("ModSettings.category", "Stance")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "MMA")
  @runtimeProperty("ModSettings.description", "Used when Stance is Select. This style has no animations yet.")
  @runtimeProperty("ModSettings.order", "24")
  public let mma: Bool = false;

  @runtimeProperty("ModSettings.mod", "CTPO Counter Melee")
  @runtimeProperty("ModSettings.category", "Stance")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "Wrestling")
  @runtimeProperty("ModSettings.description", "Used when Stance is Select. This style has no animations yet.")
  @runtimeProperty("ModSettings.order", "25")
  public let wrestling: Bool = false;

  @runtimeProperty("ModSettings.mod", "CTPO Counter Melee")
  @runtimeProperty("ModSettings.category", "Stance")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "Karate")
  @runtimeProperty("ModSettings.description", "Used when Stance is Select. V shoves the enemy back with both palms and lands a jumping high kick.")
  @runtimeProperty("ModSettings.order", "26")
  public let karate: Bool = false;

  @runtimeProperty("ModSettings.mod", "CTPO Counter Melee")
  @runtimeProperty("ModSettings.category", "Stance")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "Judo")
  @runtimeProperty("ModSettings.description", "Used when Stance is Select. Hold Block: V throws the enemy over the hip and breaks his arm with an armbar.")
  @runtimeProperty("ModSettings.order", "27")
  public let judo: Bool = false;
}

@if(ModuleExists("ModSettingsModule"))
public func CtoCounterLive(o: ref<CtoCounterSettings>) -> Bool {
  ModSettings.RegisterListenerToClass(o);
  return true;
}
@if(!ModuleExists("ModSettingsModule"))
public func CtoCounterLive(o: ref<CtoCounterSettings>) -> Bool { return false; }

@if(ModuleExists("ModSettingsModule"))
public func CtoCounterDrop(o: ref<CtoCounterSettings>) -> Void { ModSettings.UnregisterListenerToClass(o); }
@if(!ModuleExists("ModSettingsModule"))
public func CtoCounterDrop(o: ref<CtoCounterSettings>) -> Void {}

// the Mod Settings page is open, or holds changes not applied yet (any mod's): writing now would apply those too
@if(ModuleExists("ModSettingsModule"))
public func CtoCounterBusy() -> Bool {
  let ms: ref<ModSettings> = ModSettings.GetInstance();
  return IsDefined(ms) && (ms.isActive || ms.changesRequested);
}
@if(!ModuleExists("ModSettingsModule"))
public func CtoCounterBusy() -> Bool { return false; }

// one row (its variable's name) set to v, or to its default; true = found
@if(ModuleExists("ModSettingsModule"))
public func CtoCounterWrite(name: CName, v: Float, toDefault: Bool) -> Bool {
  let cats: array<CName> = ModSettings.GetCategories(n"CTPO Counter Melee");
  let c: Int32 = 0;
  while c < ArraySize(cats) {
    let vars: array<ref<ConfigVar>> = ModSettings.GetVars(n"CTPO Counter Melee", cats[c]);
    let i: Int32 = 0;
    while i < ArraySize(vars) {
      if Equals(vars[i].GetName(), name) {
        let b: ref<ModConfigVarBool> = vars[i] as ModConfigVarBool;
        let f: ref<ModConfigVarFloat> = vars[i] as ModConfigVarFloat;
        let n: ref<ModConfigVarInt32> = vars[i] as ModConfigVarInt32;
        let e: ref<ModConfigVarEnum> = vars[i] as ModConfigVarEnum;
        if IsDefined(b) { b.SetValue(toDefault ? b.GetDefaultValue() : v > 0.5); return true; }
        if IsDefined(f) { f.SetValue(toDefault ? f.GetDefaultValue() : v); return true; }
        if IsDefined(n) { n.SetValue(toDefault ? n.GetDefaultValue() : RoundMath(v)); return true; }
        if IsDefined(e) { e.SetIndex(toDefault ? e.GetDefaultIndex() : e.GetIndexFor(RoundMath(v))); return true; }
        return false;
      }
      i += 1;
    }
    c += 1;
  }
  return false;
}
@if(!ModuleExists("ModSettingsModule"))
public func CtoCounterWrite(name: CName, v: Float, toDefault: Bool) -> Bool { return false; }

@if(ModuleExists("ModSettingsModule"))
public func CtoCounterAccept() -> Void { ModSettings.AcceptChanges(); }
@if(!ModuleExists("ModSettingsModule"))
public func CtoCounterAccept() -> Void {}

public class CtoCounterSystem extends ScriptableSystem {
  private let m_cfg: ref<CtoCounterSettings>;
  private let m_live: Bool;

  private func OnAttach() -> Void {
    this.m_cfg = new CtoCounterSettings();
    this.m_live = CtoCounterLive(this.m_cfg);
  }
  private func OnDetach() -> Void {
    if this.m_live { CtoCounterDrop(this.m_cfg); }
  }

  public final func Ready() -> Bool { return IsDefined(this.m_cfg); }
  public final func Live() -> Bool { return this.m_live; }
  public final func Busy() -> Bool { return CtoCounterBusy(); }

  public final func Enabled() -> Bool { return this.m_cfg.enabled; }
  public final func Stance() -> Int32 { return EnumInt(this.m_cfg.stance); }
  public final func Distance() -> Float { return this.m_cfg.distance; }
  public final func StunHealth() -> Int32 { return this.m_cfg.stunHealth; }
  public final func NoBlockTime() -> Float { return this.m_cfg.noBlockTime; }
  public final func TakedownHealth() -> Int32 { return this.m_cfg.takedownHealth; }
  public final func WriteLog() -> Bool { return this.m_cfg.writeLog; }
  public final func DefaultStyle() -> Bool { return this.m_cfg.defaultStyle; }
  public final func Boxing() -> Bool { return this.m_cfg.boxing; }
  public final func MuayThai() -> Bool { return this.m_cfg.muayThai; }
  public final func Kickboxing() -> Bool { return this.m_cfg.kickboxing; }
  public final func Mma() -> Bool { return this.m_cfg.mma; }
  public final func Wrestling() -> Bool { return this.m_cfg.wrestling; }
  public final func Karate() -> Bool { return this.m_cfg.karate; }
  public final func Judo() -> Bool { return this.m_cfg.judo; }

  private final func RowName(row: Int32) -> CName {
    switch row {
      case 1: return n"enabled";
      case 2: return n"stance";
      case 3: return n"distance";
      case 4: return n"stunHealth";
      case 5: return n"noBlockTime";
      case 6: return n"takedownHealth";
      case 7: return n"writeLog";
      case 8: return n"defaultStyle";
      case 9: return n"boxing";
      case 10: return n"muayThai";
      case 11: return n"kickboxing";
      case 12: return n"mma";
      case 13: return n"wrestling";
      case 14: return n"karate";
      case 15: return n"judo";
    }
    return n"None";
  }

  // from the CET window: one row (1-15, in the page's order). On / off = 1 / 0, the stance = its number
  public final func SetRow(row: Int32, v: Float) -> Bool {
    if this.m_live {
      if CtoCounterBusy() || !CtoCounterWrite(this.RowName(row), v, false) { return false; }
      if row == 2 && v < 0.5 {
        let k: Int32 = 8;
        while k <= 15 { CtoCounterWrite(this.RowName(k), 1.0, false); k += 1; }
      }
      CtoCounterAccept();
      return true;
    }
    switch row {
      case 1: this.m_cfg.enabled = v > 0.5; break;
      case 2:
        this.m_cfg.stance = IntEnum<CtoCounterStance>(RoundMath(v));
        if v < 0.5 {
          this.m_cfg.defaultStyle = true; this.m_cfg.boxing = true; this.m_cfg.muayThai = true; this.m_cfg.kickboxing = true;
          this.m_cfg.mma = true; this.m_cfg.wrestling = true; this.m_cfg.karate = true; this.m_cfg.judo = true;
        }
        break;
      case 3: this.m_cfg.distance = v; break;
      case 4: this.m_cfg.stunHealth = RoundMath(v); break;
      case 5: this.m_cfg.noBlockTime = v; break;
      case 6: this.m_cfg.takedownHealth = RoundMath(v); break;
      case 7: this.m_cfg.writeLog = v > 0.5; break;
      case 8: this.m_cfg.defaultStyle = v > 0.5; break;
      case 9: this.m_cfg.boxing = v > 0.5; break;
      case 10: this.m_cfg.muayThai = v > 0.5; break;
      case 11: this.m_cfg.kickboxing = v > 0.5; break;
      case 12: this.m_cfg.mma = v > 0.5; break;
      case 13: this.m_cfg.wrestling = v > 0.5; break;
      case 14: this.m_cfg.karate = v > 0.5; break;
      case 15: this.m_cfg.judo = v > 0.5; break;
      default: return false;
    }
    return true;
  }

  public final func ResetAll() -> Bool {
    if !this.m_live { this.m_cfg = new CtoCounterSettings(); return true; }
    if CtoCounterBusy() { return false; }
    let i: Int32 = 1;
    while i <= 15 {
      CtoCounterWrite(this.RowName(i), 0.0, true);
      i += 1;
    }
    CtoCounterAccept();
    return true;
  }
}

// Stance on All: every style is switched on and its row is not drawn. Hooked on the game's own classes (a mod's script
// class cannot be wrapped), at a row's Setup and the Stance row's dots. NOT on Refresh: Mod Settings wraps that after us
// and does not call on while its page is open
@if(ModuleExists("ModSettingsModule"))
public func CtoCounterStyleRow(path: CName, name: CName) -> Bool {
  let vars: array<ref<ConfigVar>> = ModSettings.GetVars(n"CTPO Counter Melee", n"Stance");
  for v in vars {
    if NotEquals(v.GetName(), n"stance") && Equals(v.GetName(), name) && Equals(v.GetGroupPath(), path) { return true; }
  }
  return false;
}

@if(ModuleExists("ModSettingsModule"))
public func CtoCounterStanceRow(path: CName, name: CName) -> Bool {
  let vars: array<ref<ConfigVar>> = ModSettings.GetVars(n"CTPO Counter Melee", n"Stance");
  for v in vars {
    if Equals(name, n"stance") && Equals(v.GetName(), name) && Equals(v.GetGroupPath(), path) { return true; }
  }
  return false;
}

@if(ModuleExists("ModSettingsModule"))
public func CtoCounterStylesSync() -> Bool {
  let vars: array<ref<ConfigVar>> = ModSettings.GetVars(n"CTPO Counter Melee", n"Stance");
  let all: Bool = false;
  for v in vars {
    let e = v as ModConfigVarEnum;
    if IsDefined(e) && Equals(v.GetName(), n"stance") { all = e.GetIndex() == 0; }
  }
  if all {
    for v in vars {
      let b = v as ModConfigVarBool;
      if IsDefined(b) && !b.GetValue() { b.SetValue(true); }
    }
  }
  return all;
}

@if(ModuleExists("ModSettingsModule"))
@wrapMethod(SettingsSelectorController)
public func Setup(entry: ref<ConfigVar>, isPreGame: Bool) -> Void {
  wrappedMethod(entry, isPreGame);
  let ms: ref<ModSettings> = ModSettings.GetInstance();
  if !IsDefined(ms) || !ms.isActive || !IsDefined(entry) { return; }
  if CtoCounterStyleRow(entry.GetGroupPath(), entry.GetName()) && CtoCounterStylesSync() {
    this.GetRootWidget().SetVisible(false);
  }
}

@if(ModuleExists("ModSettingsModule"))
@wrapMethod(SettingsSelectorControllerList)
private final func SelectDot(index: Int32) -> Void {
  wrappedMethod(index);
  let ms: ref<ModSettings> = ModSettings.GetInstance();
  if !IsDefined(ms) || !ms.isActive { return; }
  if !CtoCounterStanceRow(this.GetGroupPath(), this.GetVarName()) { return; }
  let all: Bool = CtoCounterStylesSync();
  let list = this.GetRootWidget().parentWidget as inkCompoundWidget;
  if !IsDefined(list) { return; }
  let i: Int32 = 0;
  while i < list.GetNumChildren() {
    let child = list.GetWidgetByIndex(i);
    let row = child.GetController() as SettingsSelectorController;
    if IsDefined(row) && CtoCounterStyleRow(row.GetGroupPath(), row.GetVarName()) {
      child.SetVisible(!all);
      row.Refresh();
    }
    i += 1;
  }
}
