-- The settings page in the game's own options, under AddOns. Everything fits on one screen.
local _, PL = ...

local Options = {}
PL.Options = Options

local ITEMS = {
    { "range", "Distance bar", "Shows melee, dead zone, shooting range, or too far." },
    { "shot", "Auto shot bar", "Fills until the next auto shot. The mark shows when to stand still." },
    { "mana", "5-second rule bar", "Counts down until your mana starts to come back." },
    { "hawk", "Hawk timers", "How long each hawk from Summon Hawk stays." },
    { "aggro", "Aggro bar", "Shows who your target is attacking." },
    { "enemy", "Aggro sign over the enemy", "The same, above your target. Needs enemy name plates." },
    { "pet", "Pet panel", "Level, experience, mood, and a button that feeds your pet." },
    { "warnings", "Warnings", "Growl, wrong aspect, and low ammo. Outside a fight, drag a warning to move it, or right-click it to dismiss it." },
    { "suggestions", "Suggestions", "New abilities, beasts to tame, and unspent talent points. "
        .. "Turning this off and on brings back what you closed." },
}
local AMMO_MAX, AMMO_STEP = 2000, 50
local BUY_MAX, BUY_STEP = 4000, 200

-- actions: isOn(key), setOn(key, on), alwaysShow(), setAlwaysShow(on), ammo(), setAmmo(n),
-- fillQuiver(), setFillQuiver(on), buyAmmo(), setBuyAmmo(n), move(), reset()
function Options.create(actions)
    local category, layout = Settings.RegisterVerticalLayoutCategory("PackLeader")
    for _, item in ipairs(ITEMS) do
        local key = item[1]
        local setting = Settings.RegisterProxySetting(category, "PackLeader_" .. key, Settings.VarType.Boolean, item[2], true,
            function() return actions.isOn(key) end, function(on) actions.setOn(key, on) end)
        Settings.CreateCheckbox(category, setting, item[3])
    end
    local always = Settings.RegisterProxySetting(category, "PackLeader_always", Settings.VarType.Boolean,
        "Always show the bars", false, actions.alwaysShow, actions.setAlwaysShow)
    Settings.CreateCheckbox(category, always, "Keeps the distance, auto shot, 5-second rule, and aggro bars on the screen. "
        .. "When this is off, they show only during a fight, and the distance bar also when you target an enemy.")
    local ammo = Settings.RegisterProxySetting(category, "PackLeader_ammo", Settings.VarType.Number, "Low ammo warning below",
        200, actions.ammo, actions.setAmmo)
    local range = Settings.CreateSliderOptions(0, AMMO_MAX, AMMO_STEP)
    range:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right)
    Settings.CreateSlider(category, ammo, range, "How many arrows or bullets are left when the warning starts. 0 turns it off.")
    local fill = Settings.RegisterProxySetting(category, "PackLeader_fill", Settings.VarType.Boolean,
        "Fill the quiver or ammo pouch", true, actions.fillQuiver, actions.setFillQuiver)
    Settings.CreateCheckbox(category, fill, "When you open a shop that sells ammo, this buys the best kind for your weapon and level "
        .. "until your quiver or ammo pouch is full. It spends your gold.")
    local buy = Settings.RegisterProxySetting(category, "PackLeader_buyAmmo", Settings.VarType.Number, "Buy ammo up to",
        0, actions.buyAmmo, actions.setBuyAmmo)
    local amount = Settings.CreateSliderOptions(0, BUY_MAX, BUY_STEP)
    amount:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right)
    Settings.CreateSlider(category, buy, amount, "Optional, for more ammo than your quiver or ammo pouch holds. Opening a shop buys "
        .. "the best ammo until you have this many. Weaker ammo does not count. 0 means no extra ammo.")
    -- Only for testers: players without the test tool do not see this line.
    local test = PackLeaderProbe
    if test then
        local list = Settings.RegisterProxySetting(category, "PackLeader_testList", Settings.VarType.Boolean,
            "Show the test list", false, test.isShown, test.setShown)
        Settings.CreateCheckbox(category, list, "What to test in this version. It comes from the add-on PackLeader Probe.")
    end
    layout:AddInitializer(CreateSettingsButtonInitializer("Positions", "Move items", function()
        HideUIPanel(SettingsPanel)
        actions.move()
    end, "Drag any item to move all of them. Right-click an item to move it on its own.", false))
    layout:AddInitializer(CreateSettingsButtonInitializer("", "Reset positions", actions.reset,
        "Puts everything back in its first place.", false))
    Settings.RegisterAddOnCategory(category)
    Options.id = category:GetID()
end
