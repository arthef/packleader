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
function UnitExists() return target end
function UnitCanAttack() return true end
function UnitIsDead() return dead end
costs = {[75]={}, [14283]={{type=0,cost=85}}, [8618]={}}
C_Spell = { IsSpellInRange=function(id) if id==75 then return r.shot end return r.melee end,
            GetSpellPowerCost=function(id) return costs[id] end }
function CheckInteractDistance(_, i) if i==1 then return r.i1 end return r.i3 end
UIParent, SlashCmdList = {}, {}
function print(t) said[#said+1]=t end
local function object(name)
  local o = {shown=true, name=name}
  return setmetatable(o, {__index=function(_, k) return function(self, a, b, c, d, e)
    if k=="CreateTexture" or k=="CreateFontString" then return object() end
    if k=="GetFrameLevel" then return 1 end
    if k=="Show" then self.shown=true elseif k=="Hide" then self.shown=false
    elseif k=="SetShown" then assert(type(a)=="boolean"); self.shown=a
    elseif k=="IsShown" then return self.shown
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


def client(setup=""):
    lua = lupa.LuaRuntime()
    lua.execute(FAKE + setup)
    lua.execute("PL = {}")
    load = lua.eval("function(src, name) return assert(loadstring(src, name))('PackLeader', PL) end")
    for f in FILES:
        load((ROOT / f).read_text(), "@" + f)
    lua.execute('fire("PLAYER_LOGIN")')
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
    assert all(lua.eval(f'shown("{k}")') for k in ("range", "shot", "mana"))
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
