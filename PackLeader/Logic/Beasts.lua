-- Pet abilities that are learned by taming a wild beast that has them. The game does not
-- tell add-ons which beast has what, so this is a built-in list for WoW Forever, build
-- 71619, compared across public guides on 2026-12-29. It gives examples, not every beast.
-- Names are English, so Core.lua uses this list only in an English client.
local _, PL = ...

local Beasts = { MAX = 3 }
PL.Beasts = Beasts

-- One line per rank: pet level | beast, lowest level, highest level, zone, x, y | another one
-- x, y: the middle of the place where most of these beasts live, on the Forever map. Worked
-- out from the spawn points that the QuestieDB project lists. For Sandstrider, Crazed
-- Sandstrider and Wayward Buzzard it lists none, so theirs is a single spot from forg.gg.
-- Order: what matters most to a hunter comes first.
local ABILITIES = {
    { "Bite", "Bat,Bear,Boar,Carrion Bird,Cat,Crocolisk,Fox,Gorilla,Hyena,Raptor,Spider,Tallstrider,Turtle,Wind Serpent,Wolf",
        "1|Ragged Scavenger,2,3,Tirisfal Glades,37,61|Juvenile Vuldren,1,1,Zephras Isle,45,25",
        "8|Starving Winter Wolf,8,9,Dun Morogh,34,42|Webwood Silkspinner,8,9,Teldrassil,44,44",
        "16|Bloodsnout Worg,16,17,Silverpine Forest,50,78|Wood Lurker,17,18,Loch Modan,76,38",
        "24|Black Ravager,24,25,Duskwood,66,29|Giant Moss Creeper,24,25,Hillsbrad Foothills,34,57",
        "32|Plains Creeper,32,33,Arathi Highlands,69,51|Sparkleshell Snapper,34,35,Thousand Needles,84,59",
        "40|Longtooth Runner,40,41,Feralas,29,47|Deathstrike Tarantula,40,41,Swamp of Sorrows,59,64",
        "48|Saltwater Snapjaw,49,50,The Hinterlands,81,60|Felpaw Ravager,51,52,Felwood,58,17",
        "56|Ghostfang Alpha,56,57,Mount Hyjal,27,44|Rabid Shardtooth,59,60,Winterspring,58,72" },
    { "Claw", "Bear,Bird of Prey,Carrion Bird,Cat,Crab,Raptor,Scorpid",
        "1|Scorpid Worker,3,3,Durotar,41,62|Scrawny Ursera,3,4,Zephras Isle,40,28",
        "8|Young Forest Bear,8,9,Elwynn Forest,47,80|Strigid Hunter,8,9,Teldrassil,39,46",
        "16|Black Bear Patriarch,16,17,Loch Modan,72,40|Shore Crawler,17,18,Westfall,26,66",
        "24|Elder Ashenvale Bear,25,26,Ashenvale,65,60|Scorpashi Snapper,30,31,Desolace,71,29",
        "32|Scorpashi Lasher,34,35,Desolace,69,59|Drywallow Snapper,37,38,Dustwallow Marsh,40,42",
        "40|Scorpid Hunter,40,41,Tanaris,54,32|Silt Crawler,40,41,Swamp of Sorrows,79,5",
        "48|Ironfur Patriarch,48,49,Feralas,43,24|Angerclaw Mauler,49,50,Felwood,44,65",
        "56|Elder Shardtooth,57,58,Winterspring,59,17" },
    { "Dash", "Bear,Boar,Cat,Crab,Crocolisk,Fox,Gorilla,Hyena,Raptor,Scorpid,Spider,Tallstrider,Turtle,Wolf",
        "30|Sandstrider,30,31,Desolace,40,26|Stranglethorn Tiger,32,33,Stranglethorn Vale,47,14",
        "40|Longtooth Runner,40,41,Feralas,29,47|Ridge Stalker Patriarch,40,41,Badlands,13,55",
        "50|Blackrock Worg,54,55,Burning Steppes,49,58|Frostsaber Huntress,58,59,Winterspring,52,12" },
    { "Dive", "Bat,Bird of Prey,Carrion Bird,Wind Serpent",
        "30|Young Mesa Buzzard,31,32,Arathi Highlands,25,35|Wayward Buzzard,35,37,Badlands,44,52",
        "40|Vale Screecher,41,43,Feralas,58,58|Roc,41,43,Tanaris,50,35",
        "50|Carrion Vulture,50,52,Western Plaguelands,30,55|Ironbeak Hunter,50,51,Felwood,42,54" },
    { "Charge", "Boar",
        "1|Mottled Boar,1,2,Durotar,44,65|Young Thistle Boar,1,2,Teldrassil,59,43",
        "12|Young Goretusk,12,13,Westfall,54,42|Mangy Mountain Boar,14,15,Loch Modan,63,60",
        "24|Bellygrub,24,24,Redridge Mountains,11,49",
        "36|Young Paletusk,36,37,Riverglades,73,39",
        "48|Ashmane Boar,48,49,Blasted Lands,58,30",
        "60|Plagued Swine,60,60,Eastern Plaguelands,12,26" },
    { "Prowl", "Cat",
        "30|Mountain Lion,32,33,Alterac Mountains,32,83|Ridge Stalker,36,37,Badlands,35,42",
        "40|Ridge Stalker Patriarch,40,41,Badlands,13,55|Elder Shadowmaw Panther,42,43,Stranglethorn Vale,36,58",
        "50|Jaguero Stalker,50,50,Stranglethorn Vale,38,83|Frostsaber Stalker,59,60,Winterspring,52,15" },
    { "Furious Howl", "Wolf",
        "10|Worg,10,11,Silverpine Forest,67,6|Coyote Packleader,11,12,Westfall,35,39",
        "24|Black Ravager Mastiff,25,26,Duskwood,66,31|Ghostpaw Alpha,27,28,Ashenvale,69,68",
        "40|Longtooth Runner,40,41,Feralas,29,47|Silvermane Wolf,43,44,The Hinterlands,36,49",
        "56|Ghostfang Alpha,56,57,Mount Hyjal,27,44" },
    { "Demoralizing Screech", "Carrion Bird",
        "8|Taloned Swoop,8,10,Mulgore,52,35|Young Fleshripper,10,11,Westfall,54,40",
        "24|Salt Flats Vulture,32,34,Thousand Needles,84,71|Dread Ripper,39,40,Desolace,62,76",
        "48|Carrion Vulture,50,52,Western Plaguelands,30,55",
        "56|Zaricotl (rare elite),55,56,Badlands,56,62" },
    { "Lightning Breath", "Wind Serpent",
        "1",
        "12|Thunderhawk Hatchling,18,20,The Barrens,47,49",
        "24|Cloud Serpent,25,26,Thousand Needles,37,55",
        "36|Vale Screecher,41,43,Feralas,58,58",
        "48|Mirrorscale,48,48,Feralas,49,46",
        "60|Vale Screamer,60,60,Feralas,53,49" },
    { "Scorpid Poison", "Scorpid",
        "8|Venomtail Scorpid,9,10,Durotar,42,19|Silithid Creeper,20,21,The Barrens,45,70",
        "24|Scorpashi Snapper,30,31,Desolace,71,29|Scorpid Reaver,31,32,Thousand Needles,74,55",
        "40|Scorpid Hunter,40,41,Tanaris,54,32",
        "56|Firetail Scorpid,56,57,Burning Steppes,28,58|Stonelash Flayer,57,58,Silithus,27,78" },
    { "Shell Shield", "Turtle", "20|Snapjaw,30,31,Hillsbrad Foothills,68,19" },
    { "Thunderstomp", "Gorilla",
        "30|Mistvale Gorilla,32,33,Stranglethorn Vale,38,18",
        "40|Elder Mistvale Gorilla,40,41,Stranglethorn Vale,33,65|Groddoc Thunderer,49,50,Feralas,42,22",
        "50|Un'Goro Thunderer,52,53,Un'Goro Crater,66,16",
        "60" },
    { "Trickster's Dance", "Fox", "20|Gray Fox,22,23,Duskwood,13,34" },
    { "Sonic Blast", "Bat",
        "12|Foothills Duskbat,12,13,Silverpine Forest,39,19",
        "24|Bloodwing Bat,24,26,Hillsbrad Foothills,15,52",
        "36|Roosting Duskbat,37,38,Riverglades,61,85",
        "48|Plaguebat,53,55,Eastern Plaguelands,14,64",
        "60|Gargantuan Plaguebat,60,60,Eastern Plaguelands,31,59" },
    { "Swipe", "Bear",
        "12|Giant Grizzled Bear,12,13,Silverpine Forest,40,16|Grizzled Black Bear,13,14,Loch Modan,64,73",
        "24|Elder Gray Bear,25,26,Hillsbrad Foothills,35,54|Maddened Rotclaw,25,26,Wetlands,61,37",
        "36|Ironfur Bear,41,42,Feralas,83,42",
        "48|Angerclaw Mauler,49,50,Felwood,44,65|Hyjal Bear,55,56,Mount Hyjal,80,71",
        "60|Rabid Shardtooth,59,60,Winterspring,58,72" },
    { "Mine!", "Bird of Prey",
        "10|Child of Jai'vhanel,10,12,Darkshore,44,59",
        "20|Carrodin (rare),25,25,Wetlands,47,64",
        "30",
        "40|Ironbeak Owl,48,49,Felwood,49,82|Winterspring Owl,54,56,Winterspring,63,33",
        "50|Hyjal Owl,56,57,Mount Hyjal,33,77|Winterspring Screecher,57,59,Winterspring,61,60" },
    { "Pinch", "Crab",
        "12|Tide Crawler,12,14,Darkshore,42,25|Sand Crawler,13,14,Westfall,47,11",
        "24|Enraged Reef Crawler,30,32,Desolace,33,30",
        "36|Sand Crawler,36,37,Riverglades,74,65|Silt Crawler,40,41,Swamp of Sorrows,79,5",
        "48|Shore Crawler,39,40,Riverglades,87,31",
        "60|Methuselah Crab,60,60,Swamp of Sorrows,83,94" },
    { "Dismember", "Crocolisk",
        "12|Loch Crocolisk,14,15,Loch Modan,56,38|Young Wetlands Crocolisk,21,22,Wetlands,64,72",
        "24|River Crocolisk,30,31,Stranglethorn Vale,37,11|Young Sawtooth Crocolisk,35,36,Swamp of Sorrows,29,36",
        "36|Drywallow Vicejaw,36,37,Dustwallow Marsh,51,27|Freshwater Crocolisk,38,39,Riverglades,49,69",
        "48|Elder Daggermaw,48,49,Dustwallow Marsh,50,59",
        "60" },
    { "Tendon Rip", "Hyena",
        "12|Hecklefang Hyena,15,16,The Barrens,51,43",
        "24|Galak Packhound,24,24,Thousand Needles,23,37|Pesterhide Hyena,26,27,Thousand Needles,35,51",
        "36|Rabid Bonepaw,36,38,Desolace,54,45|Blisterpaw Hyena,44,45,Tanaris,55,53",
        "48|Snickerfang Hyena,49,50,Blasted Lands,49,37",
        "60|Snickerfang Matriarch,60,60,Blasted Lands,58,40" },
    { "Savage Rend", "Raptor",
        "12|Sunscale Screecher,13,15,The Barrens,56,14",
        "24|Highland Raptor,23,24,Wetlands,55,28",
        "36|Highland Fleshstalker,36,37,Arathi Highlands,52,68|Bloodfen Screecher,36,37,Dustwallow Marsh,50,17",
        "48",
        "60|Venomhide Ravasaur,50,51,Un'Goro Crater,71,75" },
    { "Web", "Spider",
        "12|Moss Stalker,12,13,Silverpine Forest,35,15|Cliff Lurker,13,14,Loch Modan,67,52",
        "24|Black Widow Hatchling,24,25,Duskwood,30,51|Giant Moss Creeper,24,25,Hillsbrad Foothills,34,57",
        "36|Sorrow Spinner,36,37,Swamp of Sorrows,37,32|Darkmist Recluse,36,37,Dustwallow Marsh,33,23",
        "48|Searing Lava Spider,47,49,Searing Gorge,54,70|Venom Mist Lurker,50,51,Western Plaguelands,33,61",
        "60" },
    { "Dust Cloud", "Tallstrider",
        "12|Fleeting Plainstrider,12,13,The Barrens,48,34|Foreststrider,14,16,Darkshore,49,31",
        "24|Sandstrider,30,31,Desolace,40,26",
        "36|Crazed Sandstrider,37,39,Desolace,32,76|Roving Tallstrider,37,38,Riverglades,65,61",
        "48|Moonstrider,56,57,Moonglade,37,57",
        "60|Giant Moonstrider,60,60,Moonglade,39,34" },
    { "Cower", "*",
        "5|Juvenile Snow Leopard,5,6,Dun Morogh,42,60|Nightsaber,5,6,Teldrassil,52,60",
        "15|Ornery Plainstrider,16,17,The Barrens,54,49|Moonstalker Sire,17,18,Darkshore,42,83",
        "25|Crag Stalker,25,26,Thousand Needles,44,59|Feral Mountain Lion,27,28,Hillsbrad Foothills,65,69",
        "35|Ridge Stalker,36,37,Badlands,35,42|Crazed Sandstrider,37,39,Desolace,32,76",
        "45|Jaguero Stalker,50,50,Stranglethorn Vale,38,83|Plaguebat,53,55,Eastern Plaguelands,14,64",
        "55|Frostsaber Cub,55,56,Winterspring,52,11|Ta'shkal,57,58,Mount Hyjal,26,65" },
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
            out[#out + 1] = ("%s (%s, %s%s)"):format(b[1], low == high and low or low .. "-" .. high, b[4],
                b[6] and " " .. b[5] .. ", " .. b[6] or "")
        end
    end
    return out[1] and table.concat(out, " or ")
end

-- The best rank of each ability that the pet can use now, that it does not know, and that
-- the hunter cannot teach yet. pet: { family, level }; known: highest known rank by name;
-- petList: what Beast Training offers for this pet; learned: the highest rank by name that the
-- hunter was seen learning; hunterRanks: "Bite 4" = true for all that Beast Training ever listed.
-- Returns { name, rank, from } entries, or { name, rank, learned = true } for what only has to
-- be taught to the pet.
function Beasts.missing(pet, known, petList, hunterLevel, learned, hunterRanks)
    local out, owned = {}, {}
    if not pet.family or not pet.level or not known or not petList or not hunterLevel then return out end
    for _, a in ipairs(petList) do owned[a.name .. " " .. PL.Suggestions.rankNumber(a.rank)] = true end
    for _, ability in ipairs(ABILITIES) do
        local name = ability[1]
        local knownRank = known[name]
        -- A known ability whose rank is still loading gives no suggestion.
        if hasFamily(ability, pet.family) and knownRank ~= 0 then
            local toTame = false
            for rank = #ability - 2, (knownRank or 0) + 1, -1 do
                local row, key = split(ability[rank + 2], "|"), name .. " " .. rank
                if tonumber(row[1]) <= pet.level then
                    if learned[name] == rank or hunterRanks[key] and not owned[key] then
                        out[#out + 1] = { name = name, rank = rank, learned = true }
                        break
                    end
                    if owned[key] then break end
                    local from = not toTame and teachers(row, hunterLevel)
                    if from then
                        out[#out + 1] = { name = name, rank = rank, from = from }
                        toTame = true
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
