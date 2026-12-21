select(2, ...) 'aux.core.stats'

-- auxForever (Upgrades tab, docs/upgrades.md): gear stats, and scores by stat weights.
--
-- Stats come from the game's GetItemStats on an item link (E14 in docs/forever-auction-house.md,
-- Seen 2026-11-16). An auction house row has an item key, not a link: aux's hidden tooltip shows the
-- key (SetItemKey, which shows the version's ending) and gives its link (GetItem); that link's stats
-- were seen in game too. Never C_TooltipInfo.GetItemKey: the game blocks it for addons (E14, Seen).
--
-- Stats keep the game's names (ITEM_MOD_STRENGTH_SHORT, ITEM_MOD_DAMAGE_PER_SECOND_SHORT, ...), and
-- weights use the same names, so a stat the weights do not name counts 0 and no list of stat names
-- has to be guessed here. Nothing runs unless called.

-- equip location -> the inventory slots an item of it can replace
M.SLOTS = {
    INVTYPE_HEAD = {1}, INVTYPE_NECK = {2}, INVTYPE_SHOULDER = {3}, INVTYPE_CLOAK = {15},
    INVTYPE_CHEST = {5}, INVTYPE_ROBE = {5}, INVTYPE_WRIST = {9}, INVTYPE_HAND = {10},
    INVTYPE_WAIST = {6}, INVTYPE_LEGS = {7}, INVTYPE_FEET = {8},
    INVTYPE_FINGER = {11, 12}, INVTYPE_TRINKET = {13, 14},
    INVTYPE_WEAPON = {16, 17}, INVTYPE_WEAPONMAINHAND = {16}, INVTYPE_2HWEAPON = {16},
    INVTYPE_WEAPONOFFHAND = {17}, INVTYPE_SHIELD = {17}, INVTYPE_HOLDABLE = {17},
    INVTYPE_RANGED = {18}, INVTYPE_RANGEDRIGHT = {18}, INVTYPE_THROWN = {18}, INVTYPE_RELIC = {18},
}
local MAIN_HAND, OFF_HAND = 16, 17
-- what may sit in the off hand for a one-handed weapon to replace it: another weapon, not a
-- shield or a held item
local OFF_HAND_WEAPONS = {INVTYPE_WEAPON = true, INVTYPE_WEAPONOFFHAND = true}
local RANGED_LOCATIONS = {INVTYPE_RANGED = true, INVTYPE_RANGEDRIGHT = true, INVTYPE_THROWN = true}
local OFFHAND_LOCATIONS = {INVTYPE_WEAPONOFFHAND = true, INVTYPE_SHIELD = true, INVTYPE_HOLDABLE = true}
local SCHOOL_STATS = {
    ITEM_MOD_ARCANE_SPELL_DAMAGE_DONE_SHORT = true,
    ITEM_MOD_FIRE_SPELL_DAMAGE_DONE_SHORT = true,
    ITEM_MOD_FROST_SPELL_DAMAGE_DONE_SHORT = true,
    ITEM_MOD_HOLY_SPELL_DAMAGE_DONE_SHORT = true,
    ITEM_MOD_NATURE_SPELL_DAMAGE_DONE_SHORT = true,
    ITEM_MOD_SHADOW_SPELL_DAMAGE_DONE_SHORT = true,
    ITEM_MOD_ARCANE_DAMAGE_DONE_SHORT = true,
    ITEM_MOD_FIRE_DAMAGE_DONE_SHORT = true,
    ITEM_MOD_FROST_DAMAGE_DONE_SHORT = true,
    ITEM_MOD_HOLY_DAMAGE_DONE_SHORT = true,
    ITEM_MOD_NATURE_DAMAGE_DONE_SHORT = true,
    ITEM_MOD_SHADOW_DAMAGE_DONE_SHORT = true,
}

-- Shipped Full-scan ending_stats seed DB (data/ending_stats.lua), parsed lazily per itemID:ilvl group.
local seed_db = require 'aux.data.ending_stats'
local seed_cache = {}

local function parse_seed_group(group_key)
    local cached = seed_cache[group_key]
    if cached ~= nil then return cached or nil end
    local packed = seed_db and seed_db.ITEMS and seed_db.ITEMS[group_key]
    if type(packed) ~= 'string' then
        seed_cache[group_key] = false
        return nil
    end
    local keys = seed_db.KEYS or {}
    local tab = packed:find('\t', 1, true)
    if not tab then
        seed_cache[group_key] = false
        return nil
    end
    local lcp = packed:sub(1, tab - 1)
    local rest = packed:sub(tab + 1)
    local group = {}
    for rec in rest:gmatch('[^;]+') do
        local suf, stats_str = rec:match('^([^|]*)|(.*)$')
        if suf then
            local entry = {}
            for code, val in stats_str:gmatch('(%d+)=([%-%.%d]+)') do
                local key = keys[tonumber(code)]
                local num = tonumber(val)
                if key and num then
                    entry[key] = num
                end
            end
            group[lcp .. suf] = entry
        end
    end
    seed_cache[group_key] = group
    return group
end

function M.seed_ending_stats(item_id, item_level, name)
    if not item_id or not name or name == '' then return nil end
    local group = parse_seed_group(item_id .. ':' .. (item_level or 0))
    return group and group[strlower(name)] or nil
end

function M.seed_ending_count()
    return seed_db and seed_db.count or 0
end

-- Optional offline item database (Polestar_ItemDB via Polestar.ItemDB): base item stats and
-- equip locations without waiting on client item caching or AuxTooltip:SetItemKey.
local INV_LOCATIONS = {
    [1] = 'INVTYPE_HEAD', [2] = 'INVTYPE_NECK', [3] = 'INVTYPE_SHOULDER', [5] = 'INVTYPE_CHEST',
    [6] = 'INVTYPE_WAIST', [7] = 'INVTYPE_LEGS', [8] = 'INVTYPE_FEET', [9] = 'INVTYPE_WRIST',
    [10] = 'INVTYPE_HAND', [11] = 'INVTYPE_FINGER', [12] = 'INVTYPE_TRINKET', [13] = 'INVTYPE_WEAPON',
    [14] = 'INVTYPE_SHIELD', [15] = 'INVTYPE_RANGED', [16] = 'INVTYPE_CLOAK', [17] = 'INVTYPE_2HWEAPON',
    [20] = 'INVTYPE_ROBE', [21] = 'INVTYPE_WEAPONMAINHAND', [22] = 'INVTYPE_WEAPONOFFHAND',
    [23] = 'INVTYPE_HOLDABLE', [25] = 'INVTYPE_THROWN', [26] = 'INVTYPE_RANGEDRIGHT', [28] = 'INVTYPE_RELIC',
}

local POLESTAR_FLAT = {
    str = 'ITEM_MOD_STRENGTH_SHORT',
    agi = 'ITEM_MOD_AGILITY_SHORT',
    sta = 'ITEM_MOD_STAMINA_SHORT',
    int = 'ITEM_MOD_INTELLECT_SHORT',
    spi = 'ITEM_MOD_SPIRIT_SHORT',
    armor = 'RESISTANCE0_NAME',
    dps = 'ITEM_MOD_DAMAGE_PER_SECOND_SHORT',
    ap = 'ITEM_MOD_ATTACK_POWER_SHORT',
    rap = 'ITEM_MOD_RANGED_ATTACK_POWER_SHORT',
    defense = 'ITEM_MOD_DEFENSE_SKILL_RATING_SHORT',
    mp5 = 'ITEM_MOD_MANA_REGENERATION_SHORT',
    hp5 = 'ITEM_MOD_HEALTH_REGEN_SHORT',
    blockValue = 'ITEM_MOD_BLOCK_VALUE_SHORT',
    spellPierce = 'ITEM_MOD_SPELL_PENETRATION_SHORT',
    spArcane = 'ITEM_MOD_ARCANE_SPELL_DAMAGE_DONE_SHORT',
    spFire = 'ITEM_MOD_FIRE_SPELL_DAMAGE_DONE_SHORT',
    spFrost = 'ITEM_MOD_FROST_SPELL_DAMAGE_DONE_SHORT',
    spHoly = 'ITEM_MOD_HOLY_SPELL_DAMAGE_DONE_SHORT',
    spNature = 'ITEM_MOD_NATURE_SPELL_DAMAGE_DONE_SHORT',
    spShadow = 'ITEM_MOD_SHADOW_SPELL_DAMAGE_DONE_SHORT',
}

local POLESTAR_RATINGS = {
    dodge = {'ITEM_MOD_DODGE_RATING_SHORT', 12},
    parry = {'ITEM_MOD_PARRY_RATING_SHORT', 15},
    block = {'ITEM_MOD_BLOCK_RATING_SHORT', 5},
    haste = {'ITEM_MOD_HASTE_RATING_SHORT', 10},
    expertise = {'ITEM_MOD_EXPERTISE_RATING_SHORT', 10},
    armorPen = {'ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT', 10},
}

local db_cache = setmetatable({}, {__mode = 'k'})

local function polestar_record(item_id)
    local P = _G.Polestar
    local db = type(P) == 'table' and P.ItemDB
    if type(db) ~= 'table' or type(db.Get) ~= 'function' or not item_id then return end
    local ok, rec = pcall(db.Get, item_id)
    if ok and type(rec) == 'table' then return rec end
end

local function add_paired(out, a, b, common_key, a_key, b_key, scale)
    a, b = a or 0, b or 0
    if a > 0 and b > 0 then
        local common = min(a, b)
        out[common_key] = common * scale
        if a > common then out[a_key] = (a - common) * scale end
        if b > common then out[b_key] = (b - common) * scale end
    else
        if a ~= 0 then out[a_key] = a * scale end
        if b ~= 0 then out[b_key] = b * scale end
    end
end

local function convert_polestar_stats(rec)
    local cached = db_cache[rec]
    if cached then return cached end
    local src = rec.stats
    if type(src) ~= 'table' then return end
    local out = {}
    for k, v in pairs(src) do
        if type(v) == 'number' and v ~= 0 then
            local flat = POLESTAR_FLAT[k]
            if flat then
                out[flat] = v
            else
                local rating = POLESTAR_RATINGS[k]
                if rating then out[rating[1]] = v * rating[2] end
            end
        end
    end
    add_paired(out, src.sp, src.heal, 'ITEM_MOD_SPELL_POWER_SHORT', 'ITEM_MOD_SPELL_DAMAGE_DONE_SHORT', 'ITEM_MOD_SPELL_HEALING_DONE_SHORT', 1)
    add_paired(out, src.crit, src.spellCrit, 'ITEM_MOD_CRIT_RATING_SHORT', 'ITEM_MOD_CRIT_MELEE_RATING_SHORT', 'ITEM_MOD_CRIT_SPELL_RATING_SHORT', 14)
    add_paired(out, src.hit, src.spellHit, 'ITEM_MOD_HIT_RATING_SHORT', 'ITEM_MOD_HIT_MELEE_RATING_SHORT', 'ITEM_MOD_HIT_SPELL_RATING_SHORT', 10)
    db_cache[rec] = out
    return out
end

function M.db_stats(item_id)
    local rec = polestar_record(item_id)
    return rec and convert_polestar_stats(rec) or nil
end

function M.db_location(item_id)
    local rec = polestar_record(item_id)
    return rec and INV_LOCATIONS[rec.inv] or nil
end

local function get_stats(link)
    -- Forever has C_Item.GetItemStats only, no global GetItemStats (BlizzardInterfaceResources, forever)
    local get = C_Item and C_Item.GetItemStats
    local stats = link and get and get(link)
    return type(stats) == 'table' and stats or nil
end

-- the stats of an item link, not kept (for one-off reads of many links, such as a Full scan's)
function M.read_link_stats(link) return get_stats(link) end

-- the stats of an item link; nil while the game has not loaded the item
local link_cache = {}
function M.link_stats(link)
    if not link then return end
    local stats = link_cache[link] or get_stats(link)
    link_cache[link] = stats
    return stats
end

-- the stats of an auction house item key (one version of an item, its ending included), read once
-- per version; nil while the game has not loaded it (ask again later, it is not remembered).
-- Plain items (no ending) read from Polestar.ItemDB first when available.
local key_cache = {}
function M.key_stats(key)
    if not key then return end
    local suffix = key.itemSuffix or 0
    local from_db
    if suffix == 0 then
        from_db = db_stats(key.itemID)
        if from_db and next(from_db) ~= nil then return from_db end
    end
    if not AuxTooltip.SetItemKey then return from_db end
    local id = key.itemID .. ':' .. (key.itemLevel or 0) .. ':' .. suffix
    if key_cache[id] then return key_cache[id] end
    AuxTooltip:SetOwner(UIParent, 'ANCHOR_NONE')
    AuxTooltip:ClearLines()
    AuxTooltip:SetItemKey(key.itemID, key.itemLevel or 0, suffix, 0)
    local _, link = AuxTooltip:GetItem()
    AuxTooltip:Hide()
    local stats = get_stats(link)
    if stats then
        key_cache[id] = stats
        return stats
    end
    return from_db
end

local function effective_weight(name, weights, location, as_offhand)
    if not weights then return 0 end
    if name == 'ITEM_MOD_DAMAGE_PER_SECOND_SHORT' then
        if RANGED_LOCATIONS[location] and weights._ranged_dps ~= nil then
            return weights._ranged_dps
        end
        if as_offhand or location == 'INVTYPE_WEAPONOFFHAND' then
            if weights._offhand_dps ~= nil then
                return weights._offhand_dps
            end
            return (weights[name] or 0) * 0.5
        end
    end
    return weights[name] or 0
end

-- an item's score: each stat times its effective weight, with multi-school spell damage capped
-- at the highest single-school bonus times the spec's top spell/school weight
function M.score(stats, weights, location, as_offhand)
    local total, school_total, top_school = 0, 0, 0
    for name, value in pairs(stats or {}) do
        if type(value) == 'number' then
            local weight = effective_weight(name, weights, location, as_offhand)
            if SCHOOL_STATS[name] then
                school_total = school_total + value * weight
                if value > top_school then top_school = value end
            elseif weight ~= 0 then
                total = total + value * weight
            end
        end
    end
    if school_total > 0 and weights then
        local cap_weight = max(weights.ITEM_MOD_SPELL_POWER_SHORT or 0, weights.ITEM_MOD_SPELL_DAMAGE_DONE_SHORT or 0)
        for k in pairs(SCHOOL_STATS) do
            if (weights[k] or 0) > cap_weight then cap_weight = weights[k] end
        end
        local cap = top_school * cap_weight
        if school_total > cap then school_total = cap end
    end
    return total + school_total
end

local function equip_location(link)
    return link and select(9, GetItemInfo(link)) or nil
end

local function worn_in(slot, weights)
    local link = GetInventoryItemLink('player', slot)
    if not link then return 0, nil, true end
    local stats = link_stats(link)
    return score(stats, weights, equip_location(link), slot == OFF_HAND), link, stats ~= nil
end

-- What an item of this equip location would replace, by score: the weaker of two rings or
-- trinkets; a one-handed weapon's main hand, or the weaker hand when the off hand holds a weapon
-- too; for a two-hander both hands together. An empty slot scores 0. Returns the score, the link it
-- is compared with (nil for an empty slot or two hands), and false while a worn item has not
-- loaded (the score is then not to be trusted yet).
function M.worn_score(location, weights)
    local slots = SLOTS[location]
    if not slots then return end
    if location == 'INVTYPE_2HWEAPON' then
        local main, main_link, main_ready = worn_in(MAIN_HAND, weights)
        local off, off_link, off_ready = worn_in(OFF_HAND, weights)
        -- two items worn: no single one to name
        return main + off, not off_link and main_link or nil, main_ready and off_ready
    end
    local best_score, best_link, all_ready
    all_ready = true
    for _, slot in ipairs(slots) do
        local link = GetInventoryItemLink('player', slot)
        local counts = slot ~= OFF_HAND or location ~= 'INVTYPE_WEAPON' or OFF_HAND_WEAPONS[equip_location(link) or '']
        if counts then
            local value, worn_link, ready = worn_in(slot, weights)
            all_ready = all_ready and ready
            if not best_score or value < best_score then
                best_score, best_link = value, worn_link
            end
        end
    end
    return best_score or 0, best_link, all_ready
end

-- How an item compares with what it would replace: its score, the worn score, the gain, and the
-- gain in percent of the worn score (nil when nothing is worn there). For a generic one-handed
-- weapon while dual-wielding, evaluates main hand (100% DPS) vs off hand (50% DPS) and picks the
-- better upgrade.
function M.compare(stats, location, weights)
    if not SLOTS[location] then return end
    local own, worn, link, ready, as_offhand
    if location == 'INVTYPE_WEAPON' and OFF_HAND_WEAPONS[equip_location(GetInventoryItemLink('player', OFF_HAND)) or ''] then
        local mh_worn, mh_link, mh_ready = worn_in(MAIN_HAND, weights)
        local oh_worn, oh_link, oh_ready = worn_in(OFF_HAND, weights)
        local mh_own = score(stats, weights, location, false)
        local oh_own = score(stats, weights, location, true)
        ready = mh_ready and oh_ready
        if (oh_own - oh_worn) > (mh_own - mh_worn) then
            own, worn, link, as_offhand = oh_own, oh_worn, oh_link, true
        else
            own, worn, link, as_offhand = mh_own, mh_worn, mh_link, false
        end
    else
        as_offhand = OFFHAND_LOCATIONS[location] == true
        own = score(stats, weights, location, as_offhand)
        worn, link, ready = worn_score(location, weights)
        if not worn then return end
    end
    local gain = own - worn
    return {
        score = own,
        worn = worn,
        worn_link = link,
        ready = ready,
        as_offhand = as_offhand,
        gain = gain,
        percent = worn > 0 and gain / worn * 100 or nil,
    }
end

-- The stats that differ between an item and the worn one, biggest weighted change first, for the
-- Changes column: {name = 'ITEM_MOD_STRENGTH_SHORT', diff = 4}, ...
function M.changes(stats, worn_stats, weights, location, as_offhand)
    local seen, list = {}, {}
    local function add(name)
        if seen[name] then return end
        seen[name] = true
        local diff = ((stats or {})[name] or 0) - ((worn_stats or {})[name] or 0)
        if diff ~= 0 then
            tinsert(list, {name = name, diff = diff, weighted = diff * effective_weight(name, weights, location, as_offhand)})
        end
    end
    for name in pairs(stats or {}) do add(name) end
    for name in pairs(worn_stats or {}) do add(name) end
    sort(list, function(a, b)
        if abs(a.weighted) ~= abs(b.weighted) then return abs(a.weighted) > abs(b.weighted) end
        return a.name < b.name
    end)
    return list
end
