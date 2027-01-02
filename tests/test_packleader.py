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
petDead = false
function UnitIsDead(u) if u=="pet" then return petDead end return dead end
costs = {[75]={}, [14283]={{type=0,cost=85}}, [8618]={}}
C_Spell = { IsSpellInRange=function(id) if id==75 then return r.shot end return r.melee end,
            GetSpellPowerCost=function(id) return costs[id] end }
function CheckInteractDistance(_, i) if i==1 then return r.i1 end return r.i3 end
combat, dungeon, ghost, pet, growl, ammo, ammoID, buff, hawkKnown = false, false, false, true, true, 900, 3030, "Hawk", true
names = {[13165]="Hawk",[14319]="Hawk",[5118]="Cheetah",[13159]="Pack",[13163]="Monkey",[2649]="Growl",[75]="Auto Shot"}
C_Spell.GetSpellName=function(id) return names[id] end
subtext={}
C_Spell.GetSpellSubtext=function(id) return subtext[id] end
ERR_LEARN_SPELL_S="You have learned a new spell: %s."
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
threat, happiness, xp, level, bags = {}, 3, 450, 29, {}
function UnitThreatSituation(u) return threat[u] end
function UnitLevel(u) return u=="pet" and level or 30 end
function GetPetExperience() return xp, 1000 end
C_PetInfo={GetPetHappiness=function() return happiness, 125, 5 end, CanPetEatItem=function(id) return id>=100 end}
levels={[100]=5,[101]=25,[102]=35}
C_Item={GetItemInfo=function(id) return "food","link",1,levels[id] end, GetItemIconByID=function(id) return id end}
C_Container={GetContainerNumSlots=function(b) return b==0 and 4 or 0 end, GetContainerItemID=function(_, s) return bags[s] and bags[s][1] end,
  GetContainerItemInfo=function(_, s) return {stackCount=bags[s][2]} end}
GameTooltip={SetOwner=function() end, SetBagItem=function(_, b, s) tip=b..":"..s end, SetText=function(_, t) tip=t end, Show=function() end, Hide=function() end}
-- The game's own rule for a mouse click on an add-on's secure button (SecureTemplates.lua,
-- build 71619): one registered event, and either the press or the release counts.
function clickFeeds(keyDownSetting)
  local b = named.PackLeader_feed
  local onDown = b.attr.useOnKeyDown
  if onDown == nil then onDown = keyDownSetting end
  local registered = onDown and "LeftButtonDown" or "LeftButtonUp"
  return b.clicks == registered and b.attr.type == "spell" and b.attr["target-slot"] ~= nil
end
profs = {}  -- slot = { name, skill, maximum, line }; slots: two trades, first aid, fishing, cooking
function GetProfessions() local function has(i) return profs[i] and i or nil end return has(1),has(2),has(3),has(4),has(5) end
function GetProfessionInfo(i) local p=profs[i]; return p[1], 1, p[2], p[3], 1, 0, p[4], 0, nil, nil, p[1] end
function UnitFactionGroup() return "Horde", "Horde" end
petName, points, used, talents, trainer, services = "Rex", 50, 50, 0, 0, {}
function UnitName() return petName end
clock = 1000
function time() clock=clock+1; return clock end
UNKNOWNOBJECT="Unknown"
Constants={PetConsts={NUM_PET_SLOTS_HUNTER=3}}
atStable, stable = false, {}
C_StableInfo={IsAtStableMaster=function() return atStable end, GetStablePetInfo=function(i) return stable[i] end}
function tab(i) return PL.Bars.suggestions.tabs[i] end
family, locale = nil, "enUS"
function UnitCreatureFamily() return family, 1 end
function GetLocale() return locale end
C_PetInfo.GetPetTrainingPoints=function() return points, used end
C_ClassTalents={HasUnspentTalentPoints=function() return talents>0, talents, 0 end}
C_Trainer={GetTrainerType=function() return trainer end}
function GetNumTrainerServices() return #services end
function GetTrainerServiceInfo(i) local s=services[i]; return s[1], s[3], 1, s[4], s[2] end
function GetTrainerServiceCost(i) return services[i][5] end
names[3044]="Arcane Shot"
Enum={SpellBookSpellBank={Player=0,Pet=1},SpellBookItemType={Spell=1,FutureSpell=2}}
petBook, book = {{"Growl","Rank 3"},{"Stay",""}}, {{"Arcane Shot","Rank 2"},{"Volley","Rank 1",2}}
C_SpellBook.HasPetSpells=function() return petBook and #petBook, "PET" end
C_SpellBook.GetNumSpellBookSkillLines=function() return 1 end
C_SpellBook.GetSpellBookSkillLineInfo=function() return {itemIndexOffset=0, numSpellBookItems=#book} end
C_SpellBook.GetSpellBookItemName=function(i, bank) local e=(bank==1 and petBook or book)[i]; return e[1], e[2] end
C_SpellBook.GetSpellBookItemType=function(i, bank) return (bank==1 and petBook or book)[i][3] or 1 end
-- The game's settings functions, with the argument order from Blizzard_Settings.lua (build 71619).
settings, buttons, opened = {}, {}, nil
Settings={VarType={Boolean="boolean",Number="number"},
  RegisterVerticalLayoutCategory=function(n) return {GetID=function() return 77 end}, {AddInitializer=function(_, b) buttons[b.text]=b.click end} end,
  RegisterProxySetting=function(c, var, kind, name, default, get, set)
    assert(type(get())==kind and type(default)==kind and type(name)=="string"); settings[var]={get=get, set=set}; return settings[var] end,
  CreateCheckbox=function(c, s, tip) assert(s.get and type(tip)=="string") end,
  CreateSliderOptions=function() return {SetLabelFormatter=function(_, f) assert(f) end} end,
  CreateSlider=function(c, s, o, tip) assert(s.get and o and type(tip)=="string") end,
  RegisterAddOnCategory=function() end, OpenToCategory=function(id) opened=id end}
MinimalSliderWithSteppersMixin={Label={Right=2}}
function CreateSettingsButtonInitializer(name, text, click, tip, search) assert(search ~= nil); return {text=text, click=click} end
SettingsPanel={}
function HideUIPanel() end
function warn() step(0.25) return shown("warnings") and words("warnings") or "" end
UIParent, SlashCmdList = {GetCenter=function() return 500, 400 end}, {}
plate = nil
C_NamePlate={GetNamePlateForUnit=function() return plate end}
function print(t) said[#said+1]=t end
PROTECTED={Show=1,Hide=1,SetShown=1,SetPoint=1,ClearAllPoints=1,SetSize=1,EnableMouse=1,SetAttribute=1,StartMoving=1}
local function object(name)
  local o = {shown=true, name=name}
  return setmetatable(o, {__index=function(_, k) if k:match("^%l") then return nil end return function(self, a, b, c, d, e)
    if combat and (name=="PackLeader_pet" or name=="PackLeader_feed") and PROTECTED[k] then error("blocked in combat: "..k) end
    if k=="SetAttribute" then self.attr=self.attr or {}; self.attr[a]=b end
    if k=="RegisterForClicks" then self.clicks=a end
    if k=="CreateTexture" or k=="CreateFontString" then return object() end
    if k=="GetFrameLevel" then return 1 end
    if k=="Show" then self.shown=true elseif k=="Hide" then self.shown=false
    elseif k=="SetShown" then assert(type(a)=="boolean"); self.shown=a
    elseif k=="IsShown" then return self.shown
    elseif k=="SetTextColor" then self.textColor=a..","..b
    elseif k=="SetVertexColor" or k=="SetStatusBarColor" then self.color=a..","..b
    elseif k=="SetText" then self.words=a elseif k=="SetValue" then self.value=a
    elseif k=="StartMoving" then self.moved=true elseif k=="GetCenter" then return 510, 380 elseif k=="GetTop" then return 390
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
function words(k)
  if k=="suggestions" then local t=named.PackLeader_suggestions.shownText; return "- "..t:gsub("\n","\n- ") end
  return named["PackLeader_"..k].text.words
end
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


def test_colors():
    lua = client()
    color = lua.eval("function() step(0.1) return named.PackLeader_range.tint.color end")
    assert color() == "0.25,0.75"  # green in range
    lua.execute("r.shot=false")
    assert color() == "0.85,0.2"  # red in the dead zone
    lua.execute("r.melee=true")
    assert color() == "0.55,0.33"  # brown in melee
    lua.execute('combat=true; fire("UNIT_SPELLCAST_SUCCEEDED","player","x",14283); step(1)')
    assert lua.eval("named.PackLeader_mana.fill.color") == "0.15,0.35"  # blue


def test_shot_cycle():
    lua = client("combat=true")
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
    lua = client("combat=true")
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
    lua.execute("step(0.3)")
    cmd("move")
    assert all(lua.eval(f'shown("{k}")') for k in ("range", "shot", "mana", "warnings", "aggro", "pet"))
    lua.execute("local f=named.PackLeader_shot; f:onOnDragStart(); f:onOnDragStop()")
    assert lua.eval("named.PackLeader_group.moved") and lua.eval("PackLeaderDB.positions.shot") is None
    assert list(lua.eval("PackLeaderDB.positions.group").values()) == ["TOP", "TOP", 11, -22]
    # right-click splits an item off where it is, and again puts it back
    lua.execute('named.PackLeader_shot:onOnMouseUp("RightButton")')
    assert list(lua.eval("PackLeaderDB.positions.shot").values()) == ["CENTER", "CENTER", 10, -20]
    assert lua.eval('words("shot")') == "Auto shot (on its own)"
    lua.execute("local f=named.PackLeader_shot; f:onOnDragStart(); f:onOnDragStop()")
    assert lua.eval("named.PackLeader_shot.moved") and lua.eval("PackLeaderDB.positions.shot[3]") == 11
    lua.execute('named.PackLeader_shot:onOnMouseUp("RightButton"); named.PackLeader_mana:onOnMouseUp("LeftButton")')
    assert list(lua.eval("PackLeaderDB.positions").keys()) == ["group"] and lua.eval('words("shot")') == "Auto shot"
    cmd("mana")
    assert not lua.eval('shown("mana")')
    cmd("move")
    cmd("distance")
    lua.execute("step(0.2)")
    assert not lua.eval('shown("range")')
    cmd("distance"), cmd(""), cmd("reset")
    lua.execute("step(0.2)")
    assert lua.eval('shown("range")') and len(lua.eval("PackLeaderDB.positions")) == 0


def test_bars_only_during_a_fight():
    lua = client("target=false")
    cast = 'fire("PLAYER_SWING",2,2); fire("UNIT_SPELLCAST_SUCCEEDED","player","x",14283); step(0.5)'
    shown = lambda: [k for k in ("range", "shot", "mana", "aggro") if lua.eval(f'shown("{k}")')]  # noqa: E731
    lua.execute("step(0.3)")
    assert shown() == []
    lua.execute("target=true; step(0.3)")
    assert shown() == ["range"]  # the distance matters before the first shot
    lua.execute(cast)
    assert shown() == ["range"]
    lua.execute("combat=true; step(0.1)")
    assert shown() == ["range", "shot", "mana"]
    # the 5-second bar runs on after the fight, until the 5 seconds are up
    lua.execute("combat=false; step(0.1)")
    assert shown() == ["range", "mana"] and lua.eval('words("mana")') == "4.3"
    lua.execute("step(4)")
    assert shown() == ["range", "mana"]
    lua.execute("step(0.5)")
    assert shown() == ["range"]
    lua.execute(cast)  # a cast without a fight shows nothing
    assert shown() == ["range"]


def test_bars_always_on_the_screen():
    lua = client("target=false")
    bars = ("range", "shot", "mana", "aggro")
    lua.execute("step(0.3); settings.PackLeader_always.set(true); step(0.3)")
    assert [lua.eval(f'words("{k}")') for k in bars] == ["Distance: no target", "Auto shot", "5-second rule", "Aggro: no fight"]
    assert all(lua.eval(f'shown("{k}")') for k in bars) and not lua.eval('shown("warnings")')
    lua.execute('target=true; fire("PLAYER_SWING",2,2); step(0.5)')
    assert lua.eval('words("range")') == "8-28 yd" and lua.eval('words("shot")') == "1.5"
    cmd = lua.eval("SlashCmdList.PACKLEADER")
    cmd("shot")
    lua.execute("step(0.3)")
    assert not lua.eval('shown("shot")') and lua.eval('shown("mana")')  # turned off stays off
    cmd("always")
    lua.execute("target=false; step(0.3)")
    assert not any(lua.eval(f'shown("{k}")') for k in bars) and "only during a fight" in lua.eval("said[#said]")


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


def test_hawk_timers():
    lua = client()
    lua.execute("""names[1293241]="Summon Hawk"; names[1299999]="Summon Hawk"  -- a higher rank has another id
        function call(id) fire("UNIT_SPELLCAST_SUCCEEDED","player","x",id) end step(0.3)""")
    hawks = lambda: [b.text.words if b.shown else None for b in lua.eval("PL.Bars.hawk.places").values()]  # noqa: E731
    assert not lua.eval('shown("hawk")')
    lua.execute("call(14283); call(SECRET); step(0.1)")
    assert not lua.eval('shown("hawk")')
    lua.execute("call(1293241); step(0.1)")
    assert lua.eval('shown("hawk")') and hawks() == ["Hawk 18", None]
    lua.execute("step(7.9); call(1299999); step(0.5)")
    assert hawks() == ["Hawk 10", "Hawk 18"]
    lua.execute("step(0.5); call(1293241); step(0.5)")  # a third one takes the place of the first to leave
    assert hawks() == ["Hawk 18", "Hawk 17"]
    lua.execute("step(16.6)")
    assert hawks() == ["Hawk 1", None]
    lua.execute("call(1293241); step(0.1)")
    assert hawks() == ["Hawk 1", "Hawk 18"]
    lua.execute("step(18)")
    assert not lua.eval('shown("hawk")')
    lua.eval("SlashCmdList.PACKLEADER")("hawk")
    lua.execute("call(1293241); step(0.1)")
    assert not lua.eval('shown("hawk")')


def test_dismiss_and_move_a_warning():
    lua = client()
    warn, hit = lua.eval("warn"), 'PL.Bars.warnings.hit'
    click = f'{hit}:onOnMouseUp("RightButton")'
    lua.execute("dungeon=true; step(6)")
    assert warn() == "Growl is ON in a dungeon" and lua.eval(hit).shown
    lua.execute(f'{hit}:onOnMouseUp("LeftButton")')
    assert warn() == "Growl is ON in a dungeon"
    lua.execute("combat=true")
    assert warn() and not lua.eval(hit).shown  # clicks go through the text in a fight
    lua.execute("combat=false; step(0.3); " + click)
    assert warn() == ""
    # the same run: other warnings still show, and dying does not bring it back
    lua.execute("ammo=100")
    assert warn() == "Low ammo: 100"
    lua.execute("ammo=900; dungeon=false; ghost=true; step(0.3); dungeon=true; step(0.3); ghost=false")
    assert warn() == ""
    # the next run warns again
    lua.execute("dungeon=false; step(0.3); dungeon=true")
    assert warn() == "Growl is ON in a dungeon"
    # the reminder after it can go too
    lua.execute("growl=false; dungeon=false")
    assert warn() == "Growl is still OFF"
    lua.execute(click)
    assert warn() == ""
    # low ammo stays away until there is enough again, but an empty slot is another warning
    lua.execute("ammo=100")
    assert warn() == "Low ammo: 100"
    lua.execute(click)
    assert warn() == ""
    lua.execute("ammo=0")
    assert warn() == "No ammo"
    lua.execute("ammo=900; step(0.3); ammo=100")
    assert warn() == "Low ammo: 100"
    # dragging moves only the warnings
    lua.execute(f"{hit}:onOnDragStart(); {hit}:onOnDragStop()")
    assert lua.eval("named.PackLeader_warnings.moved") and not lua.eval("named.PackLeader_group.moved")
    assert list(lua.eval("PackLeaderDB.positions").keys()) == ["warnings"] and warn() == "Low ammo: 100"
    # not while moving everything
    lua.eval("SlashCmdList.PACKLEADER")("move")
    assert not lua.eval(hit).shown and lua.eval('words("warnings")') == "Warnings (on its own)"


def test_settings_page():
    lua = client()
    lua.execute("step(0.3)")
    cmd = lua.eval("SlashCmdList.PACKLEADER")
    cmd("")
    assert lua.eval("opened") == 77
    assert len(list(lua.eval("settings").keys())) == 13
    lua.execute("settings.PackLeader_range.set(false); step(0.3)")
    assert not lua.eval('shown("range")') and not lua.eval("settings.PackLeader_range.get()")
    cmd("distance")
    lua.execute("step(0.3)")
    assert lua.eval('shown("range")') and lua.eval("settings.PackLeader_range.get()")
    lua.execute("settings.PackLeader_ammo.set(1000); step(6)")
    assert lua.eval("warn")() == "Low ammo: 900"
    lua.execute("settings.PackLeader_ammo.set(0); ammo=0")
    assert lua.eval("warn")() == ""
    lua.execute('buttons["Move items"]()')
    assert lua.eval('words("shot")') == "Auto shot" and "drag any item" in lua.eval("said[#said]")
    lua.execute('buttons["Move items"](); buttons["Reset positions"](); opened=nil; combat=true')
    cmd("")
    assert lua.eval("opened") is None and "not during a fight" in lua.eval("said[#said]")
    # the test list has a checkbox only when the test tool is installed
    lua = client("list=false; PackLeaderProbe={isShown=function() return list end, setShown=function(on) list=on end}")
    lua.execute("settings.PackLeader_testList.set(true)")
    assert lua.eval("list") and lua.eval("settings.PackLeader_testList.get()")
    # without the game's settings functions, the commands still work
    lua = client("Settings=nil")
    lua.eval("SlashCmdList.PACKLEADER")("")
    assert "/packleader move" in lua.eval("said[#said]")


def test_hidden_data_gives_no_warning():
    lua = client("combat=true; ammo=SECRET; growl=SECRET; dungeon=SECRET; ammoID=SECRET")
    lua.execute("step(6)")
    assert lua.eval("warn")() == ""


def test_aggro():
    lua = client()
    lua.execute("step(0.1)")
    assert not lua.eval('shown("aggro")')
    look = lua.eval("function(me, p) threat={player=me, pet=p}; step(0.1); return shown('aggro') and words('aggro') end")
    assert look(0, 3) == "Your pet has it"
    assert look(1, 3) == "Careful: you are about to pull"
    assert look(3, 0) == look(2, None) == "ON YOU"
    assert look(0, 0) == look(0, None) == "Someone else has it"
    assert look(None, 3) == "Your pet has it"
    assert look(lua.eval("SECRET"), lua.eval("SECRET")) == "?"
    lua.execute("pet=false")
    assert look(3, 3) == "ON YOU" and look(None, 3) is False
    lua.execute("target=false")
    assert look(3, 0) is False


def test_sign_over_the_enemy():
    lua = client("threat={player=0, pet=3}")
    lua.execute("step(0.1)")
    assert not lua.eval('shown("enemy")')  # name plates are off
    lua.execute("plate={}; step(0.1)")
    assert lua.eval('shown("enemy")') and lua.eval('words("enemy")') == "PET"
    lua.execute("threat={player=3, pet=0}; step(0.1)")
    assert lua.eval('words("enemy")') == "ON YOU"
    lua.execute("threat={}; step(0.1)")
    assert not lua.eval('shown("enemy")')
    lua.execute("threat={player=3}; plate=SECRET; step(0.1)")
    assert not lua.eval('shown("enemy")')
    lua.execute("plate={}")
    lua.eval("SlashCmdList.PACKLEADER")("enemy")
    lua.execute("step(0.1)")
    assert not lua.eval('shown("enemy")') and lua.eval('shown("aggro")')


def test_suggestions():
    lua = client()
    text = lua.eval("""function() step(1); return shown("suggestions") and words("suggestions") end""")
    assert text() is False  # not right after loading
    lua.execute("step(6)")
    assert text() == "- Visit a hunter trainer once: to get told about new spells"
    # a hunter trainer: level 30 hunter, one rank for later, one learned, one that needs something else
    lua.execute("""services={{"Arcane Shot","Rank 3","available",28,1},{"Arcane Shot","Rank 4","available",30,1},
        {"Scare Beast","Rank 1","used",14,1},{"Volley","Rank 1","unavailable",40,1},{"Trueshot","","unavailable",20,1}}
        fire("TRAINER_SHOW")""")
    text()
    assert text() == "- New at the hunter trainer: Arcane Shot (Rank 4)"
    lua.execute('services={}; fire("TRAINER_CLOSED")')
    assert "Arcane Shot (Rank 4)" in text()
    lua.execute("function UnitLevel(u) return u=='pet' and level or 40 end")
    assert "Volley (Rank 1)" in text() and "Trueshot" not in text()
    # another kind of trainer changes nothing
    lua.execute("""services={{"Bows","","available",1,1}}; fire("TRAINER_SHOW")""")
    text()
    assert "Volley" in text() and "Bows" not in text()
    # Beast Training
    lua.execute('fire("TRAINER_CLOSED"); PackLeaderDB.trainerList={}; services={}; points=80')
    assert text() == "- Open Beast Training once: to see what Rex can learn"
    lua.execute("""trainer=3; services={{"Bite","Rank 4","available",24,20},{"Claw","Rank 5","unavailable",32,10},
        {"Dash","Rank 1","available",20,40},{"Growl","Rank 3","used",20,5}}; fire("TRAINER_SHOW")""")
    text()
    assert text() == "- Rex can learn: Bite (Rank 4)"  # Dash costs too much, Claw needs a higher level
    lua.execute('fire("TRAINER_CLOSED"); services={}; level=32')
    assert "Bite (Rank 4), Claw (Rank 5)" in text()
    lua.execute('petBook[3]={"Bite","Rank 4"}')
    assert text() == "- Rex can learn: Claw (Rank 5)"  # learned, seen in the spell book
    lua.execute('petBook[3][2]=""')
    assert text() == "- Rex can learn: Claw (Rank 5)"  # its rank is still loading: no claim
    lua.execute("petBook[3]=nil")
    text()
    # closing hides these until there is something new
    lua.execute("PL.Bars.suggestions.close:onOnClick()")
    assert text() is False
    lua.execute('petBook[3]={"Bite","Rank 4"}')
    assert text() is False  # Claw was closed before, so it stays away
    lua.execute("talents=1")
    assert text() == "- 1 unspent talent point"
    lua.execute("combat=true")
    assert text() is False
    lua.execute("combat=false; petName='Fang'")
    assert "what Fang can learn" in text()
    lua.eval("SlashCmdList.PACKLEADER")("suggestions")
    assert text() is False
    # the last ability was learned and the list hides what is known
    lua = client('PackLeaderDB={petLists={Rex={{name="Bite",rank="",level=1,cost=0}}},trainerList={}}; trainer=3')
    lua.execute('step(6); fire("TRAINER_SHOW")')
    text = lua.eval("""function() step(1); return shown("suggestions") end""")
    text(), text()
    assert text()  # an empty list never replaces a real one
    lua.execute('petBook[3]={"Bite",""}')
    assert not text()


def test_real_beast_training_list():
    """The list recorded in the game on 2026-12-29: every rank counts as available."""
    lua = client("points=135; used=51; level=27; trainer=3; PackLeaderDB={trainerList={}}")
    rows = """Great Stamina,1,1,5;Growl,1,1,0;Natural Armor,1,1,1;Bite,8,2,0;Claw,8,2,4;Growl,10,2,0;Great Stamina,12,2,10;
        Natural Armor,12,2,5;Claw,16,3,0;Great Stamina,18,3,15;Natural Armor,18,3,10;Growl,20,3,0;Great Stamina,24,4,0;
        Natural Armor,24,4,0;Great Stamina,30,5,25;Growl,30,4,0;Natural Armor,30,5,10"""
    add = lua.eval("function(n, l, r, c) services[#services+1]={n, 'Rank '..r, 'available', l, c} end")
    for row in rows.split(";"):
        name, level, rank, cost = row.strip().split(",")
        add(name, int(level), int(rank), int(cost))
    lua.execute("""petBook={{"Attack",""},{"Bite","Rank 2"},{"Claw","Rank 3"},{"Great Stamina","Rank 4"},{"Growl","Rank 3"},
        {"Natural Armor","Rank 4"}}; step(6); fire("TRAINER_SHOW"); step(1); step(1)""")
    assert not lua.eval('shown("suggestions")')
    lua.execute("level=30; step(1)")
    assert lua.eval('words("suggestions")') == "- Rex can learn: Great Stamina (Rank 5), Growl (Rank 4), Natural Armor (Rank 5)"
    lua.execute("petBook=nil; step(1)")
    assert not lua.eval('shown("suggestions")')


def test_beast_list_is_sound():
    lua = client()
    families = {"Bat", "Bear", "Bird of Prey", "Boar", "Carrion Bird", "Cat", "Crab", "Crocolisk", "Fox", "Gorilla",
                "Hyena", "Raptor", "Scorpid", "Spider", "Tallstrider", "Turtle", "Wind Serpent", "Wolf"}
    names = set()
    for ability in lua.eval("PL.Beasts.ABILITIES").values():
        name, who, *ranks = ability.values()
        names.add(name)
        assert who == "*" or set(who.split(",")) <= families, name
        levels = [int(rank.split("|")[0]) for rank in ranks]
        assert levels == sorted(set(levels)) and 1 <= levels[0] and levels[-1] <= 60, name
        for beast in (b for rank in ranks for b in rank.split("|")[1:]):
            who, low, high, zone, *spot = beast.split(",")
            assert len(spot) == 2 and all(0 < int(n) < 100 for n in spot), beast
            assert 1 <= int(low) <= int(high) <= 60 and who and zone, beast
    assert len(names) == 23


def test_abilities_from_wild_beasts():
    """Artur's pet on 2026-12-29: level 27 with Bite 2 and Claw 3."""
    setup = """level=27; family="Cat"; petBook={{"Bite","Rank 2"},{"Claw","Rank 3"},{"Cower","Rank 3"},{"Growl","Rank 3"}}
        PackLeaderDB={trainerList={},petLists={Rex={{name="Claw",rank="Rank 3",level=16,cost=0}}}}"""
    lua = client(setup)
    text = lua.eval("""function() step(1); return shown("suggestions") and words("suggestions") end""")
    lua.execute("step(6)")
    lines = text().split("\n")
    assert lines == [
        "- Tame for Bite (Rank 4): Black Ravager (24-25, Duskwood 66, 29) or Giant Moss Creeper (24-25, Hillsbrad Foothills 34, 57)",
        "- Tame for Claw (Rank 4): Elder Ashenvale Bear (25-26, Ashenvale 65, 60) or Scorpashi Snapper (30-31, Desolace 71, 29)"]
    line = lua.eval("PL.Bars.suggestions.lines[1]")
    assert line.head.words == "Tame for Bite (Rank 4)" and line.detail.words.startswith("Black Ravager (24-25")
    lua.eval("SlashCmdList.PACKLEADER")("move")
    assert not line.head.shown and not line.detail.shown
    lua.eval("SlashCmdList.PACKLEADER")("move")
    text()
    assert line.head.shown and line.detail.shown
    # taming: the pet is away, then a new beast is out that has no list yet
    before = text()
    lua.execute("pet=false")
    assert text() == before
    lua.execute("pet=true; petName='Black Ravager'; family='Wolf'; petBook={}; points=60")
    assert text() == before  # it gets a tab of its own
    lua.execute("tab(2):onOnClick('LeftButton')")
    assert "what Black Ravager can learn" in text() and "Tame for" not in text()
    lua.execute("tab(1):onOnClick('LeftButton')")
    lua.execute("pet=false; step(1); petName='Rex'; family='Cat'; pet=true; points=50; "
                "petBook={{'Bite','Rank 2'},{'Claw','Rank 3'},{'Cower','Rank 3'},{'Growl','Rank 3'}}")
    assert text() == before
    # the hunter has learned Bite 4 from a beast: now it is a matter of training
    lua.execute('table.insert(PackLeaderDB.petLists.Rex, {name="Bite",rank="Rank 4",level=24,cost=6}); points=135; used=51')
    assert "Rex can learn: Bite (Rank 4)" in text() and "Tame for Bite" not in text()
    # Dash from level 30, and only for beasts the hunter can tame
    lua.execute('level=30')
    assert "Tame for Dash (Rank 1): Sandstrider (30-31, Desolace 40, 26)" in text() and "Stranglethorn Tiger" not in text()
    lua.execute('PL.Bars.suggestions.close:onOnClick()')
    lua.execute('petBook[1][2]="Rank 4"')
    assert text() is False  # closed ones stay away
    # another language, hidden data, or no Beast Training list yet: no claims
    for change in ('locale="deDE"', "family=SECRET", "petBook=nil", "PackLeaderDB.petLists={}"):
        lua = client(setup)
        lua.execute("step(6); " + change)
        shown = lua.eval("""function() step(1); return shown("suggestions") and words("suggestions") end""")()
        assert not shown or "Tame for" not in shown, change


def test_learning_from_a_beast():
    """Artur learned Bite 4 from a Black Ravager on 2026-12-29: chat showed a new spell, [Bite]."""
    setup = """level=27; family="Cat"; petBook={{"Bite","Rank 2"},{"Claw","Rank 4"},{"Cower","Rank 3"}}
        names[901]="Bite"; names[902]="Raptor Strike"; points=135; used=51
        PackLeaderDB={trainerList={},petLists={Rex={{name="Claw",rank="Rank 3",level=16,cost=0}}}}"""
    chat = 'fire("CHAT_MSG_SYSTEM", "You have learned a new spell: |cff71d5ff|Hspell:901:0|h[Bite]|h|r.")'
    learned = "- Learned Bite (Rank 4): teach it to Rex with Beast Training"
    # by event or by chat, with the rank at once, later, or never
    for tell in ('fire("LEARNED_SPELL_IN_SKILL_LINE", 901, 1, false)', chat, chat + ' fire("LEARNED_SPELL_IN_SKILL_LINE", 901)'):
        for when in ("before", "later", "never"):
            lua = client(setup)
            text = lua.eval("""function() step(1); return shown("suggestions") and words("suggestions") end""")
            lua.execute("step(6)")
            assert text().startswith("- Tame for Bite (Rank 4)")
            head = lua.eval("PL.Bars.suggestions.lines[1].head")
            assert head.textColor == "1,0.9"
            lua.execute("pet=false; step(1)" + ('; subtext[901]="Rank 4"' if when == "before" else ""))
            lua.execute(tell)
            if when == "later":
                text()
                lua.execute('subtext[901]="Rank 4"')
            for _ in range(6):
                text()
            assert text() == learned, (tell, when)
            assert head.textColor == "0.3,0.9"
            # Beast Training offers it too: one line is enough. It goes when the pet knows it.
            lua.execute('pet=true; PackLeaderDB.petLists.Rex={{name="Bite",rank="Rank 4",level=24,cost=6}}')
            assert text() == learned
            lua.execute('petBook[1][2]="Rank 4"')
            assert text() is False
    # the X closes it too, and other lines do not count as learning
    lua = client(setup)
    text = lua.eval("""function() step(1); return shown("suggestions") and words("suggestions") end""")
    lua.execute('step(6); subtext[901]="Rank 4"; subtext[902]="Rank 1"')
    for other in ('"You have unlearned |Hspell:901|h[Bite]|h."', "SECRET", '"Hello"'):
        lua.execute('fire("CHAT_MSG_SYSTEM", ' + other + ")")
    lua.execute('fire("LEARNED_SPELL_IN_SKILL_LINE", SECRET); fire("LEARNED_SPELL_IN_SKILL_LINE", 902)')
    assert text().startswith("- Tame for Bite") and not list(lua.eval("PackLeaderDB.learned").keys())
    lua.execute('fire("LEARNED_SPELL_IN_SKILL_LINE", 901)')
    assert text() == learned
    lua.execute("PL.Bars.suggestions.close:onOnClick()")
    assert text() is False
    # a higher rank is still to be tamed for
    lua.execute('level=33; function UnitLevel() return 33 end')
    assert text().startswith("- Tame for Bite (Rank 5)")


def test_a_tab_for_each_pet():
    """Artur, 2026-12-29: taming the Elder Ashenvale Bear for Claw 4 replaced the suggestions for the cat."""
    lua = client("""level=27; family="Cat"; petBook={{"Bite","Rank 4"},{"Claw","Rank 3"},{"Cower","Rank 3"}}
        names[901]="Claw"; subtext[901]="Rank 4"; points=135; used=57
        PackLeaderDB={trainerList={},petLists={Rex={{name="Claw",rank="Rank 3",level=16,cost=0}}},tameFor={name="Old"}}""")
    text = lua.eval("""function() step(1); return shown("suggestions") and words("suggestions") end""")
    pets = lambda: sorted(lua.eval("PackLeaderDB.pets").keys())  # noqa: E731
    tab = lua.eval("tab")
    lua.execute("step(6)")
    cat = text()
    assert cat.startswith("- Tame for Claw (Rank 4)") and tab(1) is None and pets() == ["Rex"]
    # the cat is in the stable, and the bear is tamed. Its name is not known at once.
    lua.execute("pet=false; step(1); pet=true; petName='Unknown'; family='Bear'; level=25; petBook={{'Claw','Rank 4'}}; points=0; used=0")
    assert text() == cat and pets() == ["Rex"]
    lua.execute("""petName="Bear"; trainer=3; services={{"Claw","Rank 3","available",16,10}}; fire("TRAINER_SHOW")""")
    text()
    assert text() == cat and pets() == ["Bear", "Rex"]  # also with the bear's own Beast Training list
    assert [tab(1).text.words, tab(2).text.words] == ["Rex", "Bear"] and tab(1).shown and tab(2).shown
    lua.execute('fire("TRAINER_CLOSED"); services={}; fire("LEARNED_SPELL_IN_SKILL_LINE", 901)')
    text()
    assert text() == "- Learned Claw (Rank 4): teach it to Rex with Beast Training"
    # the bear's tab
    lua.execute("tab(2):onOnClick('LeftButton')")
    assert "Tame for Bite" in text() and "Rex" not in text()
    lua.execute("tab(1):onOnClick('LeftButton')")
    assert "teach it to Rex" in text()
    # moving hides the tabs, and they come back
    lua.eval("SlashCmdList.PACKLEADER")("move")
    assert not tab(1).shown
    lua.eval("SlashCmdList.PACKLEADER")("move")
    text()
    assert tab(1).shown
    # at the stable: unsure while the first slot is empty or hidden, then the released bear is gone
    lua.execute("atStable=true; pet=false; stable={nil,{name='Rex'}}")
    text()
    lua.execute("stable={{name=SECRET},{name='Rex'}}")
    text()
    assert pets() == ["Bear", "Rex"]
    lua.execute("stable={{name='Rex'}}")
    assert "teach it to Rex" in text() and pets() == ["Rex"] and not tab(1).shown
    # a right-click removes a tab; the next one comes to the front
    lua.execute("atStable=false; pet=true")
    text()
    assert pets() == ["Bear", "Rex"]
    lua.execute("tab(1):onOnClick('RightButton')")
    assert text() is False and pets() == ["Bear"] and "off the suggestions" in lua.eval("said[#said]")
    # never more than four, and the front one stays
    for name in ("A", "B", "C", "D", "E"):
        lua.execute(f"petName='{name}'")
        text()
    assert len(pets()) == 4 and "Bear" in pets() and "E" in pets()


def test_a_dead_pet_keeps_its_tab():
    """In the game on 2026-12-30: a pet was out, but no pet was remembered. A dead pet is the likely reason."""
    lua = client("""level=27; family="Cat"; petBook={{"Bite","Rank 3"}}; petDead=true; happiness=nil
        PackLeaderDB={trainerList={},petLists={Rex={}}}""")
    lua.execute("step(6); step(1)")
    assert "Tame for Bite (Rank 4)" in lua.eval('words("suggestions")')
    assert list(lua.eval("PackLeaderDB.pets").keys()) == ["Rex"]
    assert not lua.eval('shown("pet")')  # the pet panel is still only for a living pet
    # when the game hides the abilities of a dead pet, the old ones stay
    lua.execute("petBook={}; step(1)")
    assert lua.eval("PackLeaderDB.pets.Rex.known.Bite") == 3


def test_a_second_pet_with_the_same_name():
    start = """level=25; family="Bear"; petName="Bear"; petBook={{"Claw","Rank 3"}}
        PackLeaderDB={trainerList={},petLists={Bear={{name="Claw",rank="Rank 4",level=24,cost=0}}}}"""
    for change, kept in (("level=26", True), ("level=24", False), ("family='Cat'", False)):
        lua = client(start)
        lua.execute("step(6); step(1)")
        lua.execute(change + "; step(1)")
        assert (lua.eval("PackLeaderDB.petLists.Bear") is not None) == kept, change
        assert lua.eval("PackLeaderDB.pets.Bear.level == level and PackLeaderDB.pets.Bear.family == family")


def test_a_filter_in_beast_training_hides_nothing_from_the_list():
    lua = client("""level=25; family="Bear"; petBook={{"Claw","Rank 3"}}; trainer=3; filter={available=false,unavailable=true}
        function GetTrainerServiceTypeFilter(f) return filter[f] end
        services={{"Growl","Rank 4","unavailable",30,9},{"Bite","Rank 4","unavailable",24,6}}
        PackLeaderDB={trainerList={},petLists={Rex={{name="Claw",rank="Rank 4",level=24,cost=0}}}}""")
    lua.execute('step(6); fire("TRAINER_SHOW"); step(1); step(1)')
    assert lua.eval("#PackLeaderDB.petLists.Rex") == 1 and lua.eval('PackLeaderDB.hunterRanks["Bite 4"]')
    lua.execute("filter.available=true; step(1)")
    assert lua.eval("#PackLeaderDB.petLists.Rex") == 2


def test_what_the_hunter_knows_counts_for_every_pet():
    """Artur, 2026-12-29: a new pet still got "Tame for Bite (Rank 4)", although the hunter knew it from before."""
    saved = """level=25; family="Bear"; petName="Bear"; petBook={{"Claw","Rank 4"}}; points=100; used=100
        PackLeaderDB={trainerList={},petLists={Rex={{name="Bite",rank="Rank 4",level=24,cost=6}},Bear=%s}}"""
    for bears in ("{}", '{{name="Bite",rank="Rank 2",level=8,cost=0}}'):
        lua = client(saved % bears)
        text = lua.eval("""function() step(1); return shown("suggestions") and words("suggestions") end""")
        lua.execute("step(6)")
        assert "- Learned Bite (Rank 4): teach it to Bear with Beast Training" in text() and "Tame for Bite" not in text()
        assert lua.eval("PL.Bars.suggestions.lines[1].head.textColor") == "0.3,0.9"
        # opening Beast Training for one pet teaches the add-on for all
        lua.execute("""trainer=3; services={{"Swipe","Rank 2","available",24,9},{"Bite","Rank 4","available",24,6}}; points=120
            fire("TRAINER_SHOW")""")
        text()
        assert "Bear can learn: Swipe (Rank 2), Bite (Rank 4)" in text() and "Learned" not in text()
        lua.execute('fire("TRAINER_CLOSED"); petName="Ursa"; services={}; PackLeaderDB.petLists.Ursa={}')
        text()
        lua.execute("tab(2):onOnClick('LeftButton')")
        assert "Learned Swipe (Rank 2)" in text() and "Learned Bite (Rank 4)" in text()
    # a lower pet needs its own rank: knowing Bite 4 does not give Bite 3
    lua = client((saved % "{}").replace("level=25", "level=20"))
    lua.execute("step(6); step(1)")
    assert "Tame for Bite (Rank 3)" in lua.eval('words("suggestions")')


def test_nothing_new_for_the_chosen_pet():
    lua = client("""level=10; family="Cat"; petBook={{"Bite","Rank 2"},{"Claw","Rank 2"},{"Cower","Rank 1"}}; used=50
        PackLeaderDB={trainerList={},petLists={Rex={}}}""")
    text = lua.eval("""function() step(1); return shown("suggestions") and words("suggestions") end""")
    lua.execute("step(6)")
    assert text() is False
    lua.execute("petName='Fang'; points=80")
    assert text() == "- Nothing new for this pet"
    lua.execute("tab(2):onOnClick('LeftButton')")
    assert "what Fang can learn" in text()
    lua.execute("PL.Bars.suggestions.close:onOnClick()")
    assert text() is False  # the X closes the suggestions of all pets


def test_real_pet_trainer_list():
    """Part of the list recorded in the game on 2026-12-29, for a level 30 hunter."""
    lua = client("PackLeaderDB={trainerList={},petLists={Rex={}}}")
    lua.execute("""services={{"Arcane Resistance","Rank 1","available",20,440},{"Arcane Resistance","Rank 2","unavailable",30,1600},
        {"Great Stamina","Rank 6","unavailable",36,2800},{"Growl","Rank 5","unavailable",40,3600}}
        step(6); fire("TRAINER_SHOW"); step(1)""")
    assert lua.eval('words("suggestions")') == "- New at the pet trainer: Arcane Resistance (Rank 1)"
    # learned: the game leaves it out and offers the next rank
    lua.execute('table.remove(services, 1); services[1][3]="available"; step(1)')
    assert lua.eval('words("suggestions")') == "- New at the pet trainer: Arcane Resistance (Rank 2)"
    lua.execute('table.remove(services, 1); step(1); fire("TRAINER_CLOSED"); services={}; step(1)')
    assert not lua.eval('shown("suggestions")')
    lua.execute("function UnitLevel(u) return u=='pet' and level or 36 end step(1)")
    assert lua.eval('words("suggestions")') == "- New at the pet trainer: Great Stamina (Rank 6)"


def test_profession_ranks():
    lua = client("PackLeaderDB={trainerList={},petLists={}}; points=0; used=0")
    text = lua.eval("""function() step(1); return shown("suggestions") and words("suggestions") end""")
    lua.execute('step(6); profs[2]={"Skinning",199,225,393}')
    assert text() is False
    lua.execute("profs[2][2]=200")
    assert text() == "- Skinning: learn Artisan: Skill 200 of 225. Learn it from a trainer"
    lua.execute("profs[2][3]=300")
    assert text() is False  # learned
    rank = lua.eval("""function(line, skill, max, level, side) local r, w = PL.Suggestions.nextRank({line=line,skill=skill,max=max}, level, side)
        return r and r..", "..w end""")
    assert rank(393, 50, 75, 5, "Horde") == "Journeyman, from a trainer" and rank(393, 49, 75, 60, "Horde") is None
    assert rank(393, 200, 225, 24, "Horde") is None and rank(393, 300, 300, 60, "Horde") is None
    assert rank(165, 200, 225, 30, "Horde") is None  # crafting needs a higher level than gathering
    assert rank(165, 200, 225, 35, "Horde") == "Artisan, from a trainer"
    assert rank(185, 125, 150, 30, "Horde") == "Expert, from a book: Wulan, Desolace"
    assert rank(185, 125, 150, 30, None) == "Expert, from a book"
    assert rank(356, 125, 150, 19, "Alliance") is None
    assert rank(129, 224, 225, 60, "Alliance") is None
    assert rank(129, 225, 225, 35, "Alliance") == "Artisan, with a quest: Doctor Gustaf VanHowzen, Theramore"
    # closed: it stays away until the next rank; hidden data and a missing function give no claim
    lua.execute('profs={[5]={"Cooking",60,75,185}}')
    assert text() == "- Cooking: learn Journeyman: Skill 60 of 75. Learn it from a trainer"
    lua.execute("PL.Bars.suggestions.close:onOnClick()")
    assert text() is False
    lua.execute("profs[5][2]=125; profs[5][3]=150")
    assert "Cooking: learn Expert" in text()
    for change in ("profs[5][2]=SECRET", "GetProfessions=nil"):
        lua.execute(change)
        assert text() is False


def test_suggestions_with_hidden_data():
    lua = client("points=SECRET; petName=SECRET; trainer=SECRET; services={{SECRET,SECRET,SECRET,SECRET,SECRET}}")
    lua.execute('C_ClassTalents.HasUnspentTalentPoints=function() return SECRET, SECRET, SECRET end; fire("TRAINER_SHOW"); step(6); step(1)')
    assert lua.eval('words("suggestions")') == "- Visit a hunter trainer once: to get told about new spells"


def test_food_choice():
    lua = client()
    run = lua.eval("""function(pet, foods) local t = {}
        for i, f in ipairs(foods) do t[i] = {bag=0, slot=i, item=f[1], level=f[2], count=f[3]} end
        local best, n = PL.Food.pick(t, pet); return best and best.slot..":"..n end""")
    t = lambda text: lua.eval(text)  # noqa: E731
    assert run(30, t("{}")) is None
    assert run(30, t("{{1,45,5},{2,25,9},{3,5,20}}")) == "2:9"  # lowest food that is still good
    assert run(30, t("{{1,5,5},{2,15,9}}")) == "2:9"  # only weak food: the strongest
    assert run(30, t("{{1,25,20},{1,25,3}}")) == "2:23"  # smallest stack first, all counted
    assert run(None, t("{{1,0,1}}")) == "1:1"


AMMO_SHOP = """
        weapon, money, bought = 2504, 100000, {}
        -- class, kind, item level, hunter level it needs
        items = {[2504]={2,2,5,1},[2508]={2,3,5,1},[2516]={6,3,5,1},[2512]={6,2,5,1},[3030]={6,2,30,25},[11285]={6,2,45,40},[9]={7,1,1,1}}
        function GetInventoryItemID(_, slot) if slot==18 then return weapon end return ammoID end
        C_Item.GetItemInfoInstant=function(id) local i=items[id]; return id,"","","",1,i[1],i[2] end
        C_Item.GetItemInfo=function(id) if loading then return nil end return "x","link",1,items[id][3],items[id][4],"","",200 end
        function GetMoney() return money end
        goods = {9, 2512, 3030, 11285, 2516}
        function GetMerchantNumItems() return #goods end
        function GetMerchantItemID(i) return goods[i] end
        C_MerchantFrame={GetItemInfo=function(i) return {name="Item "..goods[i],price=500,stackCount=200,numAvailable=stock or -1,hasExtendedCost=false} end}
        function BuyMerchantItem(i, n) assert(n==nil); bought[#bought+1]=goods[i] end
        function visit() bought={}; step(4); fire("MERCHANT_SHOW"); step(0.3); step(0.3); local n=#bought; fire("MERCHANT_CLOSED"); return n, bought[1] end
        bags = {{2512,200},{3030,150}}; ammoID=2512
        free, family = 0, 0
        C_Container.GetContainerNumFreeSlots=function(b) if b==0 then return free, family end return 9, 0 end"""


def test_buys_the_best_ammo():
    lua = client(AMMO_SHOP)
    visit, cmd = lua.eval("visit"), lua.eval("SlashCmdList.PACKLEADER")
    assert visit()[0] == 0  # no quiver, and no amount set
    lua.execute("settings.PackLeader_buyAmmo.set(1000)")
    # level 30: the level 25 arrows, 150 are there, and 4 packs of 200 fit; the weak arrows do not count
    assert visit() == (4, 3030)
    assert "buying 800 Item 3030. Put it in your ammo slot" in lua.eval("said[#said]")
    lua.execute("ammoID=3030")
    visit()
    assert lua.eval("said[#said]").endswith("Item 3030.")
    # a gun needs bullets, and other hands or no weapon buy nothing
    lua.execute("weapon=2508")
    assert visit() == (5, 2516)
    for change in ("weapon=9", "weapon=nil", "weapon=SECRET", "weapon=2504; money=499", "money=SECRET", "money=100000; bags={{3030,900}}"):
        lua.execute(change)
        assert visit()[0] == 0, change
    # not more than the money and the stock allow
    lua.execute("bags={}; money=1100")
    assert visit()[0] == 2
    lua.execute("money=100000; stock=1")
    assert visit()[0] == 1
    # better ammo in the bags counts, when the hunter can use it
    lua.execute("stock=nil; bags={{11285,900}}")
    assert visit()[0] == 5
    lua.execute("items[11285][4]=30; goods={3030}")
    assert visit()[0] == 0
    # it waits while the game loads the items, and buys once
    lua.execute("bags={}; loading=true; bought={}; step(4); fire('MERCHANT_SHOW'); step(0.3); step(0.3)")
    assert lua.eval("#bought") == 0
    lua.execute("loading=false; step(0.3); step(0.3); step(5)")
    assert lua.eval("#bought") == 5
    cmd("buy 0")
    assert visit()[0] == 0 and "no extra ammo" in lua.eval("said[#said]")
    cmd("buy 400")
    assert visit()[0] == 2
    # refused by the game: one line, no error
    lua.execute("function BuyMerchantItem() error('blocked') end")
    visit()
    assert "did not let me" in lua.eval("said[#said]")


def test_fills_the_quiver():
    """Artur, 2027-01-02: filling the quiver or ammo pouch should be the default, and the amount an extra."""
    lua = client(AMMO_SHOP + "; free, family, bags = 4, 1, {{2512,200},{3030,150}}")
    visit = lua.eval("visit")
    assert lua.eval("settings.PackLeader_fill.get()")
    assert visit() == (4, 3030)  # the 50 that still fit on the stack are less than one pack
    lua.execute("bags={{3030,100},{3030,100}}")
    assert visit() == (5, 3030)  # room for 800 in empty slots and for 200 on two stacks
    lua.execute("free=0; bags={{2512,200},{2512,200}}")
    assert visit()[0] == 0  # weaker ammo keeps its slots
    lua.execute("free=3; family=2")
    assert visit()[0] == 0  # an ammo pouch does not hold arrows
    lua.execute("weapon=2508")
    assert visit() == (3, 2516)
    for change in ("family=SECRET", "family=2; free=SECRET", "C_Container.GetContainerNumFreeSlots=nil"):
        lua.execute(change)
        assert visit()[0] == 0, change
    # the larger one of both counts, not the sum
    lua = client(AMMO_SHOP + "; free, family, bags = 2, 1, {}")
    visit, cmd = lua.eval("visit"), lua.eval("SlashCmdList.PACKLEADER")
    lua.execute("settings.PackLeader_buyAmmo.set(1000)")
    assert visit()[0] == 5
    lua.execute("settings.PackLeader_buyAmmo.set(200)")
    assert visit()[0] == 2
    lua.execute("settings.PackLeader_fill.set(false)")
    assert visit()[0] == 1
    cmd("buy 0")
    assert visit()[0] == 0
    cmd("fill")
    assert visit()[0] == 2 and "pouch is on" in lua.eval("said[#said-1]")


def test_pet_panel():
    lua = client("bags={{7,1},{100,20},{101,12},{102,5}}")
    lua.execute("step(0.3)")
    assert not lua.eval('shown("pet")')  # pet data is wrong right after loading
    lua.execute("step(5); step(1)")
    assert lua.eval('shown("pet")') and "Level 29" in lua.eval('words("pet")') and "Happy" in lua.eval('words("pet")')
    assert lua.eval("named.PackLeader_pet.xp.words") == "XP 45%"
    feed = lua.eval("function(k) return named.PackLeader_feed.attr[k] end")
    assert (feed("type"), feed("spell"), feed("target-bag"), feed("target-slot")) == ("spell", 6991, 0, 3)
    assert lua.eval("clickFeeds(true)") and lua.eval("clickFeeds(false)")
    assert lua.eval('words("feed")') == "12"
    lua.execute("named.PackLeader_feed:onOnEnter()")
    assert lua.eval("tip") == "0:3"
    lua.execute("bags={}; level=30; happiness=1; step(1)")
    assert lua.eval('words("feed")') == "None" and feed("type") is None and feed("target-slot") is None
    assert lua.eval("named.PackLeader_pet.xp.words") == "Your level" and "Unhappy" in lua.eval('words("pet")')
    lua.execute("named.PackLeader_feed:onOnEnter()")
    assert "No food" in lua.eval("tip")
    lua.execute("pet=false; step(0.3)")
    assert not lua.eval('shown("pet")')


def test_pet_panel_in_combat():
    lua = client("bags={{101,12}}")
    cmd = lua.eval("SlashCmdList.PACKLEADER")
    lua.execute("step(6); step(1); combat=true; happiness=2; bags={}; step(1)")
    assert "Content" in lua.eval('words("pet")') and lua.eval('words("feed")') == "12"
    lua.execute("pet=false; step(1)")
    assert lua.eval('shown("pet")') and lua.eval('words("pet")') == "No pet"
    cmd("pet"), cmd("move"), cmd("reset")
    lua.execute("step(1)")
    assert "not during a fight" in lua.eval("said[#said]")
    lua.execute("combat=false; pet=true; step(1)")
    assert not lua.eval('shown("pet")')  # turned off during the fight, hidden after it
    cmd("pet"), cmd("move")
    lua.execute('fire("PLAYER_REGEN_DISABLED"); combat=true; step(1)')
    assert "Level" in lua.eval('words("pet")')  # moving ends when a fight starts
    lua = client("combat=true")  # logged in during a fight
    lua.execute("step(6)")
    assert lua.eval("named.PackLeader_pet") is None
    lua.execute("combat=false; step(1)")
    assert lua.eval('shown("pet")')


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
