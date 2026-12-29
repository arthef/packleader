-- Pet abilities that are learned by taming a wild beast that has them. The game does not
-- tell add-ons which beast has what, so this is a built-in list for WoW Forever, build
-- 71619, compared across public guides on 2026-12-29. It gives examples, not every beast.
-- Names are English, so Core.lua uses this list only in an English client.
local _, PL = ...

local Beasts = { MAX = 3 }
PL.Beasts = Beasts

-- One line per rank: pet level | beast, lowest level, highest level, zone | another one
-- Order: what matters most to a hunter comes first.
local ABILITIES = {
    { "Bite", "Bat,Bear,Boar,Carrion Bird,Cat,Crocolisk,Fox,Gorilla,Hyena,Raptor,Spider,Tallstrider,Turtle,Wind Serpent,Wolf",
        "1|Ragged Scavenger,2,3,Tirisfal Glades|Juvenile Vuldren,1,1,Zephras Isle",
        "8|Starving Winter Wolf,8,9,Dun Morogh|Webwood Silkspinner,8,9,Teldrassil",
        "16|Bloodsnout Worg,16,17,Silverpine Forest|Wood Lurker,17,18,Loch Modan",
        "24|Black Ravager,24,25,Duskwood|Giant Moss Creeper,24,25,Hillsbrad Foothills",
        "32|Plains Creeper,32,33,Arathi Highlands|Sparkleshell Snapper,34,35,Thousand Needles",
        "40|Longtooth Runner,40,41,Feralas|Deathstrike Tarantula,40,41,Swamp of Sorrows",
        "48|Saltwater Snapjaw,49,50,The Hinterlands|Felpaw Ravager,51,52,Felwood",
        "56|Ghostfang Alpha,56,57,Mount Hyjal|Rabid Shardtooth,59,60,Winterspring" },
    { "Claw", "Bear,Bird of Prey,Carrion Bird,Cat,Crab,Raptor,Scorpid",
        "1|Scorpid Worker,3,3,Durotar|Scrawny Ursera,3,4,Zephras Isle",
        "8|Young Forest Bear,8,9,Elwynn Forest|Strigid Hunter,8,9,Teldrassil",
        "16|Black Bear Patriarch,16,17,Loch Modan|Shore Crawler,17,18,Westfall",
        "24|Elder Ashenvale Bear,25,26,Ashenvale|Scorpashi Snapper,30,31,Desolace",
        "32|Scorpashi Lasher,34,35,Desolace|Drywallow Snapper,37,38,Dustwallow Marsh",
        "40|Scorpid Hunter,40,41,Tanaris|Silt Crawler,40,41,Swamp of Sorrows",
        "48|Ironfur Patriarch,48,49,Feralas|Angerclaw Mauler,49,50,Felwood",
        "56|Elder Shardtooth,57,58,Winterspring" },
    { "Dash", "Bear,Boar,Cat,Crab,Crocolisk,Fox,Gorilla,Hyena,Raptor,Scorpid,Spider,Tallstrider,Turtle,Wolf",
        "30|Sandstrider,30,31,Desolace|Stranglethorn Tiger,32,33,Stranglethorn Vale",
        "40|Longtooth Runner,40,41,Feralas|Ridge Stalker Patriarch,40,41,Badlands",
        "50|Blackrock Worg,54,55,Burning Steppes|Frostsaber Huntress,58,59,Winterspring" },
    { "Dive", "Bat,Bird of Prey,Carrion Bird,Wind Serpent",
        "30|Young Mesa Buzzard,31,32,Arathi Highlands|Wayward Buzzard,35,37,Badlands",
        "40|Vale Screecher,41,43,Feralas|Roc,41,43,Tanaris",
        "50|Carrion Vulture,50,52,Western Plaguelands|Ironbeak Hunter,50,51,Felwood" },
    { "Charge", "Boar",
        "1|Mottled Boar,1,2,Durotar|Young Thistle Boar,1,2,Teldrassil",
        "12|Young Goretusk,12,13,Westfall|Mangy Mountain Boar,14,15,Loch Modan",
        "24|Bellygrub,24,24,Redridge Mountains",
        "36|Young Paletusk,36,37,Riverglades",
        "48|Ashmane Boar,48,49,Blasted Lands",
        "60|Plagued Swine,60,60,Eastern Plaguelands" },
    { "Prowl", "Cat",
        "30|Mountain Lion,32,33,Alterac Mountains|Ridge Stalker,36,37,Badlands",
        "40|Ridge Stalker Patriarch,40,41,Badlands|Elder Shadowmaw Panther,42,43,Stranglethorn Vale",
        "50|Jaguero Stalker,50,50,Stranglethorn Vale|Frostsaber Stalker,59,60,Winterspring" },
    { "Furious Howl", "Wolf",
        "10|Worg,10,11,Silverpine Forest|Coyote Packleader,11,12,Westfall",
        "24|Black Ravager Mastiff,25,26,Duskwood|Ghostpaw Alpha,27,28,Ashenvale",
        "40|Longtooth Runner,40,41,Feralas|Silvermane Wolf,43,44,The Hinterlands",
        "56|Ghostfang Alpha,56,57,Mount Hyjal" },
    { "Demoralizing Screech", "Carrion Bird",
        "8|Taloned Swoop,8,10,Mulgore|Young Fleshripper,10,11,Westfall",
        "24|Salt Flats Vulture,32,34,Thousand Needles|Dread Ripper,39,40,Desolace",
        "48|Carrion Vulture,50,52,Western Plaguelands",
        "56|Zaricotl (rare elite),55,56,Badlands" },
    { "Lightning Breath", "Wind Serpent",
        "1",
        "12|Thunderhawk Hatchling,18,20,The Barrens",
        "24|Cloud Serpent,25,26,Thousand Needles",
        "36|Vale Screecher,41,43,Feralas",
        "48|Mirrorscale,48,48,Feralas",
        "60|Vale Screamer,60,60,Feralas" },
    { "Scorpid Poison", "Scorpid",
        "8|Venomtail Scorpid,9,10,Durotar|Silithid Creeper,20,21,The Barrens",
        "24|Scorpashi Snapper,30,31,Desolace|Scorpid Reaver,31,32,Thousand Needles",
        "40|Scorpid Hunter,40,41,Tanaris",
        "56|Firetail Scorpid,56,57,Burning Steppes|Stonelash Flayer,57,58,Silithus" },
    { "Shell Shield", "Turtle", "20|Snapjaw,30,31,Hillsbrad Foothills" },
    { "Thunderstomp", "Gorilla",
        "30|Mistvale Gorilla,32,33,Stranglethorn Vale",
        "40|Elder Mistvale Gorilla,40,41,Stranglethorn Vale|Groddoc Thunderer,49,50,Feralas",
        "50|Un'Goro Thunderer,52,53,Un'Goro Crater",
        "60" },
    { "Trickster's Dance", "Fox", "20|Gray Fox,22,23,Duskwood" },
    { "Sonic Blast", "Bat",
        "12|Foothills Duskbat,12,13,Silverpine Forest",
        "24|Bloodwing Bat,24,26,Hillsbrad Foothills",
        "36|Roosting Duskbat,37,38,Riverglades",
        "48|Plaguebat,53,55,Eastern Plaguelands",
        "60|Gargantuan Plaguebat,60,60,Eastern Plaguelands" },
    { "Swipe", "Bear",
        "12|Giant Grizzled Bear,12,13,Silverpine Forest|Grizzled Black Bear,13,14,Loch Modan",
        "24|Elder Gray Bear,25,26,Hillsbrad Foothills|Maddened Rotclaw,25,26,Wetlands",
        "36|Ironfur Bear,41,42,Feralas",
        "48|Angerclaw Mauler,49,50,Felwood|Hyjal Bear,55,56,Mount Hyjal",
        "60|Rabid Shardtooth,59,60,Winterspring" },
    { "Mine!", "Bird of Prey",
        "10|Child of Jai'vhanel,10,12,Darkshore",
        "20|Carrodin (rare),25,25,Wetlands",
        "30",
        "40|Ironbeak Owl,48,49,Felwood|Winterspring Owl,54,56,Winterspring",
        "50|Hyjal Owl,56,57,Mount Hyjal|Winterspring Screecher,57,59,Winterspring" },
    { "Pinch", "Crab",
        "12|Tide Crawler,12,14,Darkshore|Sand Crawler,13,14,Westfall",
        "24|Enraged Reef Crawler,30,32,Desolace",
        "36|Sand Crawler,36,37,Riverglades|Silt Crawler,40,41,Swamp of Sorrows",
        "48|Shore Crawler,39,40,Riverglades",
        "60|Methuselah Crab,60,60,Swamp of Sorrows" },
    { "Dismember", "Crocolisk",
        "12|Loch Crocolisk,14,15,Loch Modan|Young Wetlands Crocolisk,21,22,Wetlands",
        "24|River Crocolisk,30,31,Stranglethorn Vale|Young Sawtooth Crocolisk,35,36,Swamp of Sorrows",
        "36|Drywallow Vicejaw,36,37,Dustwallow Marsh|Freshwater Crocolisk,38,39,Riverglades",
        "48|Elder Daggermaw,48,49,Dustwallow Marsh",
        "60" },
    { "Tendon Rip", "Hyena",
        "12|Hecklefang Hyena,15,16,The Barrens",
        "24|Galak Packhound,24,24,Thousand Needles|Pesterhide Hyena,26,27,Thousand Needles",
        "36|Rabid Bonepaw,36,38,Desolace|Blisterpaw Hyena,44,45,Tanaris",
        "48|Snickerfang Hyena,49,50,Blasted Lands",
        "60|Snickerfang Matriarch,60,60,Blasted Lands" },
    { "Savage Rend", "Raptor",
        "12|Sunscale Screecher,13,15,The Barrens",
        "24|Highland Raptor,23,24,Wetlands",
        "36|Highland Fleshstalker,36,37,Arathi Highlands|Bloodfen Screecher,36,37,Dustwallow Marsh",
        "48",
        "60|Venomhide Ravasaur,50,51,Un'Goro Crater" },
    { "Web", "Spider",
        "12|Moss Stalker,12,13,Silverpine Forest|Cliff Lurker,13,14,Loch Modan",
        "24|Black Widow Hatchling,24,25,Duskwood|Giant Moss Creeper,24,25,Hillsbrad Foothills",
        "36|Sorrow Spinner,36,37,Swamp of Sorrows|Darkmist Recluse,36,37,Dustwallow Marsh",
        "48|Searing Lava Spider,47,49,Searing Gorge|Venom Mist Lurker,50,51,Western Plaguelands",
        "60" },
    { "Dust Cloud", "Tallstrider",
        "12|Fleeting Plainstrider,12,13,The Barrens|Foreststrider,14,16,Darkshore",
        "24|Sandstrider,30,31,Desolace",
        "36|Crazed Sandstrider,37,39,Desolace|Roving Tallstrider,37,38,Riverglades",
        "48|Moonstrider,56,57,Moonglade",
        "60|Giant Moonstrider,60,60,Moonglade" },
    { "Cower", "*",
        "5|Juvenile Snow Leopard,5,6,Dun Morogh|Nightsaber,5,6,Teldrassil",
        "15|Ornery Plainstrider,16,17,The Barrens|Moonstalker Sire,17,18,Darkshore",
        "25|Crag Stalker,25,26,Thousand Needles|Feral Mountain Lion,27,28,Hillsbrad Foothills",
        "35|Ridge Stalker,36,37,Badlands|Crazed Sandstrider,37,39,Desolace",
        "45|Jaguero Stalker,50,50,Stranglethorn Vale|Plaguebat,53,55,Eastern Plaguelands",
        "55|Frostsaber Cub,55,56,Winterspring|Ta'shkal,57,58,Mount Hyjal" },
}

local function split(text, mark)
    local parts = {}
    for part in (text .. mark):gmatch("(.-)%" .. mark) do parts[#parts + 1] = part end
    return parts
end

local function hasFamily(ability, family)
    return ability[2] == "*" or ("," .. ability[2] .. ","):find("," .. family .. ",", 1, true) ~= nil
end

-- The beasts of one rank that this hunter is high enough to tame, or nil.
local function teachers(row, hunterLevel)
    local out = {}
    for i = 2, #row do
        local b = split(row[i], ",")
        local low, high = tonumber(b[2]), tonumber(b[3])
        if low <= hunterLevel then
            out[#out + 1] = ("%s (%s, %s)"):format(b[1], low == high and low or low .. "-" .. high, b[4])
        end
    end
    return out[1] and table.concat(out, " or ")
end

-- The best rank of each ability that the pet can use now, that it does not know, and that
-- the hunter cannot teach yet. pet: { family, level }; known: highest known rank by name;
-- petList: what Beast Training offers for this pet; learned: the highest rank by name that the
-- hunter was seen learning. Returns { name, rank, from } entries, or { name, rank, learned = true }
-- for what only has to be taught to the pet.
function Beasts.missing(pet, known, petList, hunterLevel, learned)
    local out, owned = {}, {}
    if not pet.family or not pet.level or not known or not petList or not hunterLevel then return out end
    for _, a in ipairs(petList) do owned[a.name .. " " .. PL.Suggestions.rankNumber(a.rank)] = true end
    for _, ability in ipairs(ABILITIES) do
        local name = ability[1]
        local knownRank = known[name]
        -- A known ability whose rank is still loading gives no suggestion.
        if hasFamily(ability, pet.family) and knownRank ~= 0 then
            local best = learned and learned[name] or 0
            if best > (knownRank or 0) and ability[best + 2] and tonumber(split(ability[best + 2], "|")[1]) <= pet.level then
                out[#out + 1] = { name = name, rank = best, learned = true }
            end
            for rank = #ability - 2, (knownRank or 0) + 1, -1 do
                local row = split(ability[rank + 2], "|")
                if tonumber(row[1]) <= pet.level then
                    if owned[name .. " " .. rank] or rank <= best then break end
                    local from = teachers(row, hunterLevel)
                    if from then
                        out[#out + 1] = { name = name, rank = rank, from = from }
                        break
                    end
                end
            end
        end
    end
    return out
end

function Beasts.isAbility(name)
    for _, ability in ipairs(ABILITIES) do
        if ability[1] == name then return true end
    end
    return false
end
Beasts.ABILITIES = ABILITIES
