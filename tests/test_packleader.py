"""Runs PackLeader against a small fake game client (pip install lupa)."""
import pathlib
import lupa.lua51 as lupa

ROOT = pathlib.Path(__file__).parent.parent / "PackLeader"
FILES = [l.strip().replace("\\", "/") for l in (ROOT / "PackLeader.toc").read_text().splitlines()
         if l.strip() and not l.startswith("#")]
FAKE = r"""
SECRET = setmetatable({}, {__index=function() error("touched a hidden value") end})
function issecretvalue(v) return rawequal(v, SECRET) end
now, class, target, dead, said, frames, named = 0, "HUNTER", true, false, {}, {}, {}
r = {shot=true, melee=false, i1=true, i3=false}
function GetTime() return now end
function UnitClass() return "x", class end
function UnitExists(u) if u=="pet" then return pet end return target end
function UnitCanAttack() return true end
function UnitIsDead(u) return u~="pet" and dead end
costs = {[75]={}, [14283]={{type=0,cost=85}}, [8618]={}}
C_Spell = { IsSpellInRange=function(id) if id==75 then return r.shot end return r.melee end,
            GetSpellPowerCost=function(id) return costs[id] end }
function CheckInteractDistance(_, i) if i==1 then return r.i1 end return r.i3 end
combat, dungeon, ghost, pet, growl, ammo, ammoID, buff, hawkKnown = false, false, false, true, true, 900, 3030, "Hawk", true
names = {[13165]="Hawk",[14319]="Hawk",[5118]="Cheetah",[13159]="Pack",[13163]="Monkey",[2649]="Growl",[75]="Auto Shot"}
C_Spell.GetSpellName=function(id) return names[id] end
C_Secrets={ShouldAurasBeSecret=function() return combat end}
C_UnitAuras={GetAuraDataByIndex=function(_, i) if combat then error("hidden") end
  if i==1 then return {name="Fortitude"} end if i==2 and buff then return {name=buff,sourceUnit=buffSource or "player"} end end}
C_SpellBook={IsSpellKnown=function(id) return hawkKnown and id==14319 end}
function InCombatLockdown() return combat end
function IsInInstance() return dungeon, dungeon and "party" or "none" end
function UnitIsDeadOrGhost() return ghost end
function GetPetActionInfo(i) if i==4 then return "Growl",1,false,false,true,growl,14917 end return "Bite" end
function GetInventoryItemID() return ammoID end
function GetInventoryItemCount() return ammo end
function warn() step(0.25) return shown("warnings") and words("warnings") or "" end
UIParent, SlashCmdList = {}, {}
function print(t) said[#said+1]=t end
local function object(name)
  local o = {shown=true, name=name}
  return setmetatable(o, {__index=function(_, k) if k:match("^%l") then return nil end return function(self, a, b, c, d, e)
    if k=="CreateTexture" or k=="CreateFontString" then return object() end
    if k=="GetFrameLevel" then return 1 end
    if k=="Show" then self.shown=true elseif k=="Hide" then self.shown=false
    elseif k=="SetShown" then assert(type(a)=="boolean"); self.shown=a
    elseif k=="IsShown" then return self.shown
    elseif k=="SetVertexColor" or k=="SetStatusBarColor" then self.color=a..","..b
    elseif k=="SetText" then self.words=a elseif k=="SetValue" then self.value=a
    elseif k=="GetPoint" then return "TOP", nil, "TOP", 11, -22
    elseif k=="SetPoint" then self.point={a,b,c,d,e}
    elseif k=="SetScript" then self["on"..a]=b
    elseif k=="RegisterEvent" and a==badEvent then error("unknown event") end
  end end})
end
function CreateFrame(_, name) local f=object(name); frames[#frames+1]=f; if name then named[name]=f end return f end
function fire(e, ...) for _, f in ipairs(frames) do if rawget(f,"onOnEvent") then f.onOnEvent(f, e, ...) end end end
function step(t) now=now+t; for _, f in ipairs(frames) do if rawget(f,"onOnUpdate") then f.onOnUpdate(f, t) end end end
function shown(k) return named["PackLeader_"..k].shown end
function words(k) return named["PackLeader_"..k].text.words end
"""


def client(setup="", always_show=False):
    lua = lupa.LuaRuntime()
    lua.execute(FAKE + setup)
    lua.execute("PL = {}")
    load = lua.eval("function(src, name) return assert(loadstring(src, name))('PackLeader', PL) end")
    for f in FILES:
        load((ROOT / f).read_text(), "@" + f)
    assert lua.eval("PL.ALWAYS_SHOW") is True  # change this test when the release switches it off
    lua.execute(f'PL.ALWAYS_SHOW={str(always_show).lower()}; fire("PLAYER_LOGIN")')
    return lua


def test_range_zones():
    zone = client().eval("function(s,m,a,b) local z=PL.Range.zone({shot=s,melee=m,within28=a,within10=b}) "
                         "return z and z.name..z.from..'-'..z.to end")
    # combinations recorded in the game on 2026-12-29
    assert zone(True, False, False, False) == "range28-35"
    assert zone(True, False, True, False) == "range8-28"
    assert zone(False, False, True, False) == "dead5-8"
    assert zone(False, False, True, True) == "dead5-8"
    assert zone(False, True, True, True) == "melee0-5"
    assert zone(False, False, False, False) == "far35-40"
    assert zone(False, None, True, True) == "close0-8"  # Wing Clip not learned yet
    assert zone(None, None, None, None) is None


def test_range_bar():
    lua = client()
    lua.execute("step(0.2)")
    assert lua.eval('shown("range")') and lua.eval('words("range")') == "8-28 yd"
    lua.execute("r.shot=false; step(0.1)")
    assert lua.eval('words("range")') == "DEAD ZONE"
    lua.execute("r.shot=SECRET; r.i1=SECRET; step(0.1)")
    assert lua.eval('words("range")') == "?"
    lua.execute("target=false; step(0.1)")
    assert not lua.eval('shown("range")')


def test_colors():
    lua = client()
    color = lua.eval("function() step(0.1) return named.PackLeader_range.tint.color end")
    assert color() == "0.25,0.75"  # green in range
    lua.execute("r.shot=false")
    assert color() == "0.85,0.2"  # red in the dead zone
    lua.execute("r.melee=true")
    assert color() == "0.55,0.33"  # brown in melee
    lua.execute('fire("UNIT_SPELLCAST_SUCCEEDED","player","x",14283); step(1)')
    assert lua.eval("named.PackLeader_mana.fill.color") == "0.15,0.35"  # blue


def test_shot_cycle():
    lua = client()
    lua.execute("step(0.1)")
    assert not lua.eval('shown("shot")')
    lua.execute('fire("PLAYER_SWING",1.739,2)')
    phase = lua.eval("function(t) local s=PL.Shot.new(); s:fired(0,1.739); local x=s:state(t); return x and x.phase end")
    assert [phase(t) for t in (0, 1.2, 1.3, 1.7, 2.0, 4.8)] == ["move", "move", "stand", "stand", "late", None]
    lua.execute("step(0.5)")
    assert lua.eval('shown("shot")')
    lua.execute('fire("PLAYER_SWING",1.652,0); fire("PLAYER_SWING",SECRET,SECRET); step(5)')
    assert not lua.eval('shown("shot")')


def test_mana_rule():
    lua = client()
    cast = 'fire("UNIT_SPELLCAST_SUCCEEDED","player","x",%s)'
    lua.execute(cast % 8618 + cast % 75 + cast % "SECRET" + "step(0.1)")
    assert not lua.eval('shown("mana")')
    lua.execute(cast % 14283 + "step(4)")
    assert lua.eval('words("mana")') == "1.0"
    lua.execute(cast % 14283 + "step(4)")
    assert lua.eval('words("mana")') == "1.0"  # a second cast restarts the count
    lua.execute("step(1.1)")
    assert lua.eval('words("mana")') == "Regenerating"
    lua.execute('for i=1,3 do fire("UNIT_POWER_UPDATE","player","MANA") step(2) end')
    assert lua.eval('shown("mana")')
    lua.execute("step(2)")  # no more changes: mana is full
    assert not lua.eval('shown("mana")')


def test_commands_and_settings():
    lua = client()
    cmd = lua.eval("SlashCmdList.PACKLEADER")
    cmd("move")
    assert all(lua.eval(f'shown("{k}")') for k in ("range", "shot", "mana", "warnings"))
    lua.execute("named.PackLeader_shot:onOnDragStop()")
    assert list(lua.eval("PackLeaderDB.positions.shot").values()) == ["TOP", "TOP", 11, -22]
    cmd("mana")
    assert not lua.eval('shown("mana")')
    cmd("move")
    cmd("distance")
    lua.execute("step(0.2)")
    assert not lua.eval('shown("range")')
    cmd("distance"), cmd(""), cmd("reset")
    lua.execute("step(0.2)")
    assert lua.eval('shown("range")') and len(lua.eval("PackLeaderDB.positions")) == 0


def test_bars_always_visible_during_development():
    lua = client("target=false", always_show=True)
    lua.execute("step(0.3)")
    assert [lua.eval(f'words("{k}")') for k in ("range", "shot", "mana")] == ["Distance: no target", "Auto shot", "5-second rule"]
    assert all(lua.eval(f'shown("{k}")') for k in ("range", "shot", "mana")) and not lua.eval('shown("warnings")')
    lua.execute('target=true; fire("PLAYER_SWING",2,2); step(0.5)')
    assert lua.eval('words("range")') == "8-28 yd" and lua.eval('words("shot")') == "1.5"
    lua.eval("SlashCmdList.PACKLEADER")("shot")
    lua.execute("step(0.3)")
    assert not lua.eval('shown("shot")')


def test_warnings():
    lua = client()
    warn = lua.eval("warn")
    lua.execute("ammo=1; ammoID=nil; step(4)")
    assert warn() == ""  # wrong values right after loading are ignored
    lua.execute("ammo=900; ammoID=3030; step(1)")
    assert warn() == ""
    # Growl: on in a dungeon, then off after leaving, then on again
    lua.execute("dungeon=true")
    assert warn() == "Growl is ON in a dungeon"
    lua.execute("growl=false")
    assert warn() == ""
    lua.execute("dungeon=false")
    assert warn() == "Growl is still OFF"
    lua.execute("pet=false")
    assert warn() == ""
    lua.execute("pet=true; growl=true")
    assert warn() == ""
    lua.execute("growl=false")
    assert warn() == ""  # turned off on purpose, long after the dungeon
    # aspects
    lua.execute('buff="Cheetah"')
    assert warn() == ""
    lua.execute("combat=true")
    assert warn() == "Aspect of the Cheetah in combat"
    lua.execute('fire("UNIT_SPELLCAST_SUCCEEDED","player","x",14319)')
    assert warn() == ""
    lua.execute('fire("UNIT_SPELLCAST_SUCCEEDED","player","x",13163)')
    assert warn() == "Aspect of the Hawk is not active"
    lua.execute("hawkKnown=false")
    assert warn() == ""
    lua.execute('hawkKnown=true; combat=false; buff="Pack"; buffSource="party1"; step(0.25); combat=true')
    assert warn() == "Aspect of the Hawk is not active"
    lua.execute('fire("PLAYER_DEAD"); ghost=true')
    assert warn() == ""
    # ammo
    lua.execute('ghost=false; combat=false; buff="Hawk"; ammo=150')
    assert warn() == "Low ammo: 150"
    lua.eval("SlashCmdList.PACKLEADER")("ammo 100")
    assert warn() == "" and lua.eval("PackLeaderDB.ammoLimit") == 100
    lua.execute("ammoID=nil; ammo=1")
    assert warn() == "No ammo"
    lua.eval("SlashCmdList.PACKLEADER")("warnings")
    assert warn() == ""


def test_hidden_data_gives_no_warning():
    lua = client("combat=true; ammo=SECRET; growl=SECRET; dungeon=SECRET; ammoID=SECRET")
    lua.execute("step(6)")
    assert lua.eval("warn")() == ""


def test_saved_settings_other_class_and_unknown_event():
    lua = client('PackLeaderDB={positions={mana={"TOP","TOP",1,2}},off={shot=true}}; badEvent="PLAYER_SWING"')
    assert lua.eval("named.PackLeader_mana.point[4]") == 1
    lua.execute('fire("PLAYER_SWING",2,2); step(0.1)')
    assert not lua.eval('shown("shot")')
    mage = client('class="MAGE"')
    assert mage.eval("PackLeaderDB") is None and mage.eval("SlashCmdList.PACKLEADER") is None


if __name__ == "__main__":
    for name, fn in list(globals().items()):
        if name.startswith("test_"):
            fn()
            print("ok", name)
