"""Runs the probe add-on against a small fake game client (pip install lupa)."""
import pathlib
import re
import lupa.lua51 as lupa

ROOT = pathlib.Path(__file__).parent.parent
SRC = ROOT / "tools/PackLeaderProbe/Probe.lua"
FAKE = r"""
SECRET = setmetatable({}, {__index=function() error("touched a hidden value") end,
  __tostring=function() error("touched a hidden value") end, __concat=function() error("touched a hidden value") end})
function issecretvalue(v) return rawequal(v, SECRET) end
combat, now, inside, class, texts, tick = false, 0, false, "HUNTER", {}, nil
function InCombatLockdown() return combat end
function GetTime() return now end
function IsInInstance() return inside, inside and "party" or "none" end
function GetBuildInfo() return "1.60.1", "71619", "", 16001 end
function UnitClass() return "Hunter", class end
function UnitExists() return true end
function UnitCanAttack() return true end
function UnitLevel(u) return u == "pet" and 29 or 30 end
function UnitIsUnit() return combat and SECRET or false end
threat = 0
function UnitThreatSituation() return threat end
dist = 40
C_Spell = { IsSpellInRange=function(id) if id==75 then return dist>8 and dist<35 end return dist<5 end,
  IsAutoRepeatSpell=function() return true end,
  GetSpellName=function(id) return id==75 and "Auto Shot" or "Aspect of the Hawk" end,
  GetSpellInfo=function() return {name="Auto Shot",minRange=8,maxRange=35} end }
function CheckInteractDistance(_, i) return dist < 10 end
C_UnitAuras = { GetPlayerAuraBySpellID=function(id) if combat then return SECRET end if id==13165 then return {name="Aspect of the Hawk"} end end,
  GetAuraDataByIndex=function(_, i) if combat then error("hidden") end if i==1 then return {name="Aspect of the Hawk",spellId=13165} end end }
C_Secrets = { GetSpellAuraSecrecy=function() return 2 end, ShouldAurasBeSecret=function() return combat end }
mana = 1000
function UnitPower() return combat and SECRET or mana end
function UnitPowerMax() return 1500 end
function GetManaRegen() return 10, 2 end
C_Spell.GetSpellPowerCost=function(id) if id==75 then return {} end return {{type=0,cost=50}} end
function GetShapeshiftForm() return 0 end
function GetPetExperience() return 100, 2000 end
C_PetInfo = { GetPetHappiness=function() return 3, 125, 5 end, CanPetEatItem=function(id) return id==1 end }
growl = true
function GetPetActionInfo(i) if i==4 then return "Growl", 1, false, false, true, growl, 2649 end end
function GetInventoryItemCount() return 800 end
function GetInventoryItemID() return 2512 end
function UnitRangedDamage() return 2.8, 10, 20 end
function GetUnitSpeed() return 0 end
C_Container = { GetContainerNumSlots=function() return 2 end, GetContainerItemID=function(_, s) return s end }
UIParent, SlashCmdList = {}, {}
installed = "0.9.6"
function IsInGroup() return false end
C_AddOns = { GetAddOnMetadata=function() return installed end }
function pack(key, text)
  local f = {text={GetText=function() return text end}, IsShown=function() return text ~= nil end}
  _G["PackLeader_"..key] = f; tick()
end
C_Timer = { NewTicker=function(_, f) tick = f end }
frames = {}
function CreateFrame()
  local f = {shown=true}
  setmetatable(f, {__index=function(_, k) if k:match("^%l") then return nil end return function(self, a, b)
    if k=="CreateFontString" then local t=CreateFrame(); frames[#frames]=nil; return t end
    if k=="SetScript" and a=="OnClick" then rawset(self,"click",b) end
    if k=="GetText" then return texts[self] end
    if k=="SetText" then texts[self]=a; last=a end
    if k=="SetScript" and a=="OnEvent" then fire=function(e, ...) b(self, e, ...) end end
    if k=="RegisterEvent" and a=="PLAYER_SWING" and noSwing then error("unknown event") end
    if k=="IsShown" then return self.shown end
    if k=="SetShown" then self.shown=a end
  end end})
  frames[#frames+1]=f
  return f
end
"""


def start(setup=""):
    lua = lupa.LuaRuntime()
    lua.execute(FAKE + setup)
    lua.execute(SRC.read_text())
    lua.execute('fire("PLAYER_LOGIN")')
    return lua


def result(lua, test, ctx, kind):
    return lua.eval(f'(PackLeaderProbeDB.runs[#PackLeaderProbeDB.runs].results["{test}"]["{ctx}"] or {{}})["{kind}"]')


def test_full_run():
    lua = start()
    for d in (40, 30, 7, 3):
        lua.execute(f"dist={d}; tick()")
    lua.execute("combat=true; growl=false; tick(); threat=3; tick()")
    for _ in range(10):
        lua.execute('fire("UNIT_SPELLCAST_SUCCEEDED","player","x",75); fire("PLAYER_SWING",2.8,2)')
    lua.execute('for i=1,2 do fire("UNIT_SPELLCAST_SUCCEEDED","player","x",13165) end inside=true; tick()')
    lua.execute('fire("UNIT_POWER_UPDATE","player","MANA"); now=5; tick()')
    lua.execute('now=10; combat=false; fire("UNIT_POWER_UPDATE","player","MANA"); tick()')
    assert "probe.failure" not in list(lua.eval("PackLeaderProbeDB.runs[#PackLeaderProbeDB.runs].results").keys())
    assert len(lua.eval("PackLeaderProbeDB.runs[#PackLeaderProbeDB.runs].logs.mana")) == 2
    assert result(lua, "aspect.hawk", "calm/world", "readable").last == "active, Aspect of the Hawk"
    assert result(lua, "aspect.hawk", "combat/world", "hidden")
    assert result(lua, "aggro.targetIsMe", "combat/world", "hidden")
    assert result(lua, "pet.growl", "combat/world", "readable")
    assert result(lua, "pet.loyalty", "calm/world", "missing")
    assert lua.eval("PackLeaderProbeDB.runs[#PackLeaderProbeDB.runs].results['pet.foodInBags']['calm/world'].readable.last") == "5"
    assert len(lua.eval("PackLeaderProbeDB.runs[#PackLeaderProbeDB.runs].logs.range")) >= 4
    assert len(lua.eval("PackLeaderProbeDB.runs[#PackLeaderProbeDB.runs].logs.swing")) == 10


def test_checklist():
    lua = start()
    pack, status = lua.eval("pack"), lua.eval("function(i) return PackLeaderProbeDB.checklist.status[i] end")
    version = re.search(r"Version: (.*)", (ROOT / "PackLeader/PackLeader.toc").read_text())[1]
    assert lua.eval("PackLeaderProbeDB.checklist.version") == version, "update the test list for this version"
    pack("suggestions", "- 1 unspent talent point")
    assert all(status(i) is None for i in range(1, 24))
    pack("suggestions", "- Tame for Bite (Rank 4): Black Ravager"), pack("aggro", "Someone else has it")
    assert status(23) is None  # alone, another player's target is not a group test
    lua.execute("function IsInGroup() return true end")
    pack("aggro", "Someone else has it")
    assert status(23) == "done" and all(status(i) is None for i in range(1, 23))
    pack("range", "8-28 yd")
    assert status(3) == "done"
    pack("suggestions", "- Learned Bite (Rank 4): teach it to Rex with Beast Training")
    assert status(12) == "done"
    lua.execute("""fire("CHAT_MSG_SYSTEM", "You have learned a new spell: |Hspell:75:0|h[Bite]|h."); fire("CHAT_MSG_SYSTEM", SECRET)
        fire("LEARNED_SPELL_IN_SKILL_LINE", 75)""")
    assert len(lua.eval("PackLeaderProbeDB.runs[1].logs.learned")) == 3
    assert lua.eval("PackLeaderProbeDB.runs[1].results['probe.failure']") is None
    assert len(lua.eval("PackLeaderProbeDB.runs[1].logs.suggestions")) == 3
    row = lua.eval("(function() for _, f in ipairs(frames) do if f.click then return f end end end)()")
    for button, mark in (("LeftButton", "done"), ("RightButton", "problem")):
        row.click(row, button)
        assert status(1) == mark
        row.click(row, button)
        assert status(1) is None
    row.click(row, "LeftButton")
    row.click(row, "RightButton")
    assert status(1) == "problem"  # from done to a problem in one click
    row.click(row, "LeftButton")
    row.click(row, "LeftButton")
    pack("aggro", "Aggro: no fight")
    assert status(1) == "done"  # "Always show the bars" turns green by itself


def test_beast_training_window():
    lua = start("""function UnitName() return "Rex" end ClassTrainerFrame={IsShown=function() return true end}; Enum={TrainerType={Pet=3},SpellBookSpellBank={Pet=1}}
      C_Trainer={GetTrainerType=function() return 3 end}; C_PetInfo.GetPetTrainingPoints=function() return 100, points or 40 end
      function GetNumTrainerServices() return 2 end
      function GetTrainerServiceTypeFilter() return true end
      function GetTrainerServiceInfo(i) return "Bite", "available", 1, 8*i, "Rank "..i end
      function GetTrainerServiceCost() return 5 end
      function GetTrainerServiceAbilityReq() end
      C_SpellBook={HasPetSpells=function() return 1, "PET" end, GetSpellBookItemName=function() return "Growl", "Rank 3" end}""")
    lua.execute("tick(); points=50; tick()")
    run = lua.eval("PackLeaderProbeDB.runs[1]")
    assert run.trainers["3/Rex"].key == "3/2/100, 50"
    assert run.trainers["3/Rex"].services[2] == "Bite, available, 1, 16, Rank 2 | cost 5 | needs nil"
    assert run.trainers["3/Rex"].petSpells[1] == "Growl, Rank 3"
    assert "probe.failure" not in list(run.results.keys())


def test_window_is_hidden_until_turned_on():
    lua = start()
    window = lua.eval("PackLeaderProbe")
    assert window.isShown() is False
    window.setShown(True)
    assert window.isShown() and lua.eval("PackLeaderProbeDB.shown")
    lua.eval("SlashCmdList.PACKLEADERPROBE")()
    assert window.isShown() is False and lua.eval("PackLeaderProbeDB.shown") is None
    assert start("PackLeaderProbeDB={runs={},shown=true}").eval("PackLeaderProbe.isShown()")


def test_checklist_is_kept_for_the_same_version():
    lua = start('PackLeaderProbeDB={runs={},checklist={version="0.9.6",status={"problem"}}}')
    assert lua.eval("PackLeaderProbeDB.checklist.status[1]") == "problem"
    lua = start('installed="0.1.0"; PackLeaderProbeDB={runs={},checklist={version="0.1.0",status={"problem"}}}')
    assert lua.eval("PackLeaderProbeDB.checklist.status[1]") is None
    # a new version keeps the lines that are done and still the same
    lua = start("""PackLeaderProbeDB={runs={},checklist={version="0.1.0",status={"done","problem","done"},
        tasks={"Play an hour, with a dungeon: no error windows","In a group, for example a dungeon: the aggro bar says when someone else has the target","gone"}}}""")
    status, tasks = lua.eval("PackLeaderProbeDB.checklist.status"), lua.eval("PackLeaderProbeDB.checklist.tasks")
    assert [tasks[i] for i in status.keys()] == ["Play an hour, with a dungeon: no error windows"]
    lua = start('installed="0.1.0"; PackLeaderProbeDB={runs={},checklist={version="0.1.0",status={"problem"}}}')
    lua.execute("tick()")
    assert "but PackLeader is 0.1.0" in lua.eval("last")


def test_hidden_everywhere_does_not_fail():
    lua = start("combat=true; function UnitThreatSituation() return SECRET end "
                "function GetPetExperience() return SECRET, SECRET end function UnitCanAttack() return SECRET end")
    lua.execute('tick(); fire("PLAYER_SWING", SECRET, SECRET); fire("UNIT_SPELLCAST_SUCCEEDED","player","x",SECRET)')
    assert "probe.failure" not in list(lua.eval("PackLeaderProbeDB.runs[#PackLeaderProbeDB.runs].results").keys())


def test_earlier_runs_are_kept():
    lua = start("PackLeaderProbeDB={runs={{old=1},{old=2},{old=3},{old=4},{old=5}}}")
    assert len(lua.eval("PackLeaderProbeDB.runs")) == 5
    assert lua.eval("PackLeaderProbeDB.runs[1].old") == 2
    assert lua.eval("PackLeaderProbeDB.runs[5].loadedRuns") == 5


def test_unknown_event_and_other_class():
    lua = lupa.LuaRuntime()
    lua.execute(FAKE + 'noSwing=true; class="MAGE"; print=function() end')
    lua.execute(SRC.read_text())
    lua.execute('fire("PLAYER_LOGIN"); fire("UNIT_SPELLCAST_SUCCEEDED","player","x",75)')
    assert lua.eval("PackLeaderProbeDB") is None and lua.eval("tick") is None


if __name__ == "__main__":
    for name, fn in list(globals().items()):
        if name.startswith("test_"):
            fn()
            print("ok", name)
