-- Decides what the suggestions window lists. The ability lists are the ones that the
-- game showed last in the Beast Training window and at a hunter trainer.
local _, PL = ...

local Suggestions = { MAX_NAMES = 4 }
PL.Suggestions = Suggestions

local function rankNumber(rank) return tonumber((rank or ""):match("%d+")) or 0 end
Suggestions.rankNumber = rankNumber

-- Keeps what is not learned yet. raw: { name, rank, level, cost, kind }, where kind is the
-- game's "available", "unavailable", or "used". An ability that is unavailable although the
-- level and the points are enough needs something else, so it is not suggested.
function Suggestions.remember(raw, level, points)
    local list = {}
    for _, a in ipairs(raw) do
        if a.kind ~= "used" then
            local enough = a.level <= (level or 0) and (not points or a.cost <= points)
            list[#list + 1] = {
                name = a.name, rank = a.rank, level = a.level, cost = a.cost,
                blocked = a.kind == "unavailable" and enough or nil,
            }
        end
    end
    return list
end

-- The game lists known ranks as "available" too, so compare with the spell book.
-- known: the highest known rank by name. A known name without a rank counts as known.
local function isKnown(a, known)
    local rank = known[a.name]
    return rank ~= nil and (rank == 0 or rankNumber(a.rank) <= rank)
end

-- The names that can be learned now, with only the highest rank of each.
-- taught: ranks by name that have a line of their own.
local function learnable(list, known, level, points, taught)
    local best, order = {}, {}
    if not known then return best end
    for _, a in ipairs(list) do
        local enough = level and a.level <= level and (not points or a.cost <= points)
        if enough and not a.blocked and not isKnown(a, known) and not (taught and isKnown(a, taught)) then
            if not best[a.name] then order[#order + 1] = a.name end
            if not best[a.name] or a.level > best[a.name].level then best[a.name] = a end
        end
    end
    local names = {}
    for i, name in ipairs(order) do
        local rank = best[name].rank
        names[i] = name .. (rank and rank ~= "" and " (" .. rank .. ")" or "")
    end
    return names
end

local function join(names)
    local shown = {}
    for i = 1, math.min(#names, Suggestions.MAX_NAMES) do shown[i] = names[i] end
    local more = #names - #shown
    return table.concat(shown, ", ") .. (more > 0 and " and " .. more .. " more" or "")
end

-- The next rank of a profession, by its current maximum: name, the skill it needs, and the
-- character level it needs for crafting, gathering, and secondary professions.
-- Sources, checked on 2026-12-29: see "Profession ranks" in research.md.
local RANKS = {
    { max = 75, name = "Journeyman", skill = 50, crafting = 10, gathering = 0, secondary = 0 },
    { max = 150, name = "Expert", skill = 125, crafting = 20, gathering = 10, secondary = 0 },
    { max = 225, name = "Artisan", skill = 200, crafting = 35, gathering = 25, secondary = 35, secondarySkill = 225 },
}
local COOKING, FIRST_AID, FISHING = 185, 129, 356
local GATHERING = { [182] = true, [186] = true, [393] = true } -- Herbalism, Mining, Skinning
-- Secondary professions go on with a book and a quest instead of a trainer.
local BOOKS = {
    [COOKING] = { Alliance = "Shandrina, Ashenvale", Horde = "Wulan, Desolace" },
    [FIRST_AID] = { Alliance = "Deneb Walker, Arathi Highlands", Horde = "Balai Lok'Wein, Dustwallow Marsh" },
    [FISHING] = { Alliance = "Old Man Heming, Booty Bay", Horde = "Old Man Heming, Booty Bay" },
}
local QUESTS = {
    [COOKING] = { Alliance = "Dirge Quikcleave, Gadgetzan", Horde = "Dirge Quikcleave, Gadgetzan" },
    [FIRST_AID] = { Alliance = "Doctor Gustaf VanHowzen, Theramore", Horde = "Doctor Gregory Victor, Hammerfall" },
    [FISHING] = { Alliance = "Nat Pagle, Dustwallow Marsh", Horde = "Nat Pagle, Dustwallow Marsh" },
}

-- p: { name, line, skill, max }. Returns the name of the rank that can be learned now and where, or nil.
function Suggestions.nextRank(p, level, faction)
    for i, rank in ipairs(RANKS) do
        if p.max <= rank.max then
            local isSecondary = BOOKS[p.line] ~= nil
            local kind = isSecondary and "secondary" or GATHERING[p.line] and "gathering" or "crafting"
            local skill = isSecondary and rank.secondarySkill or rank.skill
            local needed = p.line == FISHING and i == 2 and 20 or rank[kind]
            if p.skill < skill or level < needed then return nil end
            if not isSecondary or i == 1 then return rank.name, "from a trainer" end
            local who = (i == 2 and BOOKS or QUESTS)[p.line][faction]
            return rank.name, (i == 2 and "from a book" or "with a quest") .. (who and ": " .. who or "")
        end
    end
end

-- s: pet { name, level }, petPoints, petList, petKnown, missing (from Beasts.missing), hunterLevel, trainerList,
-- hunterKnown, petTrainerList, talentPoints, professions, faction. The pet is the one whose tab is shown; it can be away.
-- The known lists are spells by name with their highest rank, nil when hidden.
-- Returns { ids, head, detail, ready } entries. ready: the hunter has it, and only the pet still has to
-- learn it. An entry stays away while all of its ids are dismissed, so
-- learning one of two dismissed abilities does not bring back the other.
function Suggestions.list(s, dismissed)
    local out = {}
    local function suggest(prefix, names, head, detail, ready)
        local ids, new = {}, false
        for i, name in ipairs(names) do
            ids[i] = prefix .. name
            new = new or not dismissed[ids[i]]
        end
        if new then out[#out + 1] = { ids = ids, head = head, detail = detail, ready = ready } end
    end
    if s.talentPoints and s.talentPoints > 0 then
        suggest("talents ", { s.talentPoints },
            s.talentPoints == 1 and "1 unspent talent point" or s.talentPoints .. " unspent talent points")
    end
    local taught = {}
    for _, m in ipairs(s.missing or {}) do
        if m.learned then
            taught[m.name] = m.rank
            suggest("teach " .. s.pet.name .. " ", { m.name .. " " .. m.rank },
                ("Learned %s (Rank %d)"):format(m.name, m.rank),
                "teach it to " .. s.pet.name .. " with Beast Training", true)
        end
    end
    if s.pet and s.petPoints then
        if s.petList then
            local names = learnable(s.petList, s.petKnown, s.pet.level, s.petPoints, taught)
            if names[1] then
                suggest("pet " .. s.pet.name .. " ", names, s.pet.name .. " can learn", join(names), true)
            end
        elseif s.petPoints > 0 then
            suggest("look ", { s.pet.name }, "Open Beast Training once", "to see what " .. s.pet.name .. " can learn")
        end
    end
    local shown = #out
    for _, m in ipairs(s.missing or {}) do
        if #out - shown == PL.Beasts.MAX then break end
        if not m.learned then
            suggest("tame " .. s.pet.name .. " ", { m.name .. " " .. m.rank },
                ("Tame for %s (Rank %d)"):format(m.name, m.rank), m.from)
        end
    end
    if s.trainerList then
        local names = learnable(s.trainerList, s.hunterKnown, s.hunterLevel)
        if names[1] then
            suggest("trainer ", names, "New at the hunter trainer", join(names))
        end
    else
        suggest("visit", { "" }, "Visit a hunter trainer once", "to get told about new spells")
    end
    if s.petTrainerList then
        -- No spell book shows what was learned here; the list itself leaves that out.
        local names = learnable(s.petTrainerList, {}, s.hunterLevel)
        if names[1] then suggest("pet trainer ", names, "New at the pet trainer", join(names)) end
    end
    for _, p in ipairs(s.hunterLevel and s.professions or {}) do
        local rank, where = Suggestions.nextRank(p, s.hunterLevel, s.faction)
        if rank then
            suggest("profession ", { p.name .. " " .. rank }, p.name .. ": learn " .. rank,
                ("Skill %d of %d. Learn it %s"):format(p.skill, p.max, where))
        end
    end
    return out
end
