select(2, ...) 'aux.core.weights'

-- auxForever (Upgrades tab, docs/upgrades.md): each spec's stat priority, and the weights the
-- Upgrades tab scores gear with (core/stats.lua).
--
-- The stat priority lists come from Icy Veins' WoW Forever stat pages, one per spec, read
-- 2026-11-16 (docs/stat-priorities.md; Outside). Default weights are calibrated point-equivalent
-- values anchored to each spec's primary stat (~1.0), with percent stats (Hit, Crit, Haste,
-- Expertise, Armor Pen, Dodge, Avoidance) expressed per 1% and converted from Forever's combat
-- rating points via RATING_DIVISORS.
--
-- A weight is keyed by the names GetItemStats gives stats (core/stats.lua). The game knows these
-- names on Forever (E16, the global strings ITEM_MOD_*_SHORT printed in game, Ben 2026-11-16, Seen):
-- for several stats it has more than one (Hit, Hit (Melee), Hit (Spell), Hit (Ranged)), so each of
-- our stats lists every one of them. A real item gave Spell Power under ITEM_MOD_SPELL_POWER_SHORT
-- only (Brutal War Axe of the Sorcerer, Seen). On Forever, ITEM_MOD_SPELL_POWER_SHORT increases both
-- spell damage and healing, so it counts for both spell_power and healing.

-- our stat names -> the game's stat names
M.STATS = {
    strength = {'ITEM_MOD_STRENGTH_SHORT'},
    agility = {'ITEM_MOD_AGILITY_SHORT'},
    stamina = {'ITEM_MOD_STAMINA_SHORT'},
    intellect = {'ITEM_MOD_INTELLECT_SHORT'},
    spirit = {'ITEM_MOD_SPIRIT_SHORT'},
    -- "Weapon Damage" in the hunter, Subtlety and Retribution pages too: the stats give DPS only
    weapon_dps = {'ITEM_MOD_DAMAGE_PER_SECOND_SHORT'},
    -- handled via _ranged_dps in stats.lua so it does not overwrite melee ITEM_MOD_DAMAGE_PER_SECOND_SHORT
    ranged_dps = {},
    attack_power = {'ITEM_MOD_ATTACK_POWER_SHORT', 'ITEM_MOD_MELEE_ATTACK_POWER_SHORT', 'ITEM_MOD_RANGED_ATTACK_POWER_SHORT'},
    -- "Spell Power" and "Spell Damage" (the guides use both words)
    spell_power = {'ITEM_MOD_SPELL_POWER_SHORT', 'ITEM_MOD_SPELL_DAMAGE_DONE_SHORT'},
    -- Forever's combined Spell Power also adds healing
    healing = {'ITEM_MOD_SPELL_HEALING_DONE_SHORT', 'ITEM_MOD_SPELL_POWER_SHORT'},
    hit = {'ITEM_MOD_HIT_RATING_SHORT', 'ITEM_MOD_HIT_MELEE_RATING_SHORT', 'ITEM_MOD_HIT_SPELL_RATING_SHORT', 'ITEM_MOD_HIT_RANGED_RATING_SHORT'},
    crit = {'ITEM_MOD_CRIT_RATING_SHORT', 'ITEM_MOD_CRIT_MELEE_RATING_SHORT', 'ITEM_MOD_CRIT_SPELL_RATING_SHORT', 'ITEM_MOD_CRIT_RANGED_RATING_SHORT'},
    haste = {'ITEM_MOD_HASTE_RATING_SHORT'},
    expertise = {'ITEM_MOD_EXPERTISE_RATING_SHORT'},
    armor_pen = {'ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT'},
    -- "Spell Piercing" in game
    spell_pierce = {'ITEM_MOD_SPELL_PENETRATION_SHORT'},
    -- "Mana Regeneration per 5 sec" and "Mana Per 5 Sec."
    mp5 = {'ITEM_MOD_MANA_REGENERATION_SHORT', 'ITEM_MOD_POWER_REGEN0_SHORT'},
    -- base armor (RESISTANCE0_NAME, Retail's name; not in the printed list, which held only
    -- ITEM_MOD_ names) and "Bonus Armor"
    armor = {'RESISTANCE0_NAME', 'ITEM_MOD_EXTRA_ARMOR_SHORT'},
    defense = {'ITEM_MOD_DEFENSE_SKILL_RATING_SHORT'},
    dodge = {'ITEM_MOD_DODGE_RATING_SHORT'},
    -- "Avoidance": dodge, parry and block
    avoidance = {'ITEM_MOD_DODGE_RATING_SHORT', 'ITEM_MOD_PARRY_RATING_SHORT', 'ITEM_MOD_BLOCK_RATING_SHORT'},
    -- Subtlety's Weapon Skill: the melee weapon skills ("Daggers Skill", "Swords Skill", ...)
    weapon_skill = {'ITEM_MOD_DAGGERS_SHORT', 'ITEM_MOD_SWORDS_SHORT', 'ITEM_MOD_MACES_SHORT', 'ITEM_MOD_AXES_SHORT', 'ITEM_MOD_FIST_WEAPONS_SHORT'},
}

-- our stat names as the Upgrades tab shows them
M.STAT_NAMES = {
    strength = 'Strength', agility = 'Agility', stamina = 'Stamina', intellect = 'Intellect',
    spirit = 'Spirit', weapon_dps = 'Weapon DPS', ranged_dps = 'Ranged DPS', attack_power = 'Attack Power',
    spell_power = 'Spell Power', healing = 'Healing Power', hit = 'Hit', crit = 'Crit',
    haste = 'Haste', expertise = 'Expertise', armor_pen = 'Armor Pen', spell_pierce = 'Spell Pierce', mp5 = 'MP5',
    armor = 'Armor', defense = 'Defense', dodge = 'Dodge', avoidance = 'Avoidance',
    weapon_skill = 'Weapon Skill',
}

-- off-hand weapons hit for half damage when paired with a main-hand weapon
M.OFFHAND_DPS = 0.5

-- Forever combat rating points per 1% (from Forever's combat ratings table).
-- Defense rating is 1 point per 1 defense skill (not divided).
M.RATING_DIVISORS = {
    ITEM_MOD_CRIT_RATING_SHORT = 14,
    ITEM_MOD_CRIT_MELEE_RATING_SHORT = 14,
    ITEM_MOD_CRIT_RANGED_RATING_SHORT = 14,
    ITEM_MOD_CRIT_SPELL_RATING_SHORT = 14,
    ITEM_MOD_HIT_RATING_SHORT = 10,
    ITEM_MOD_HIT_MELEE_RATING_SHORT = 10,
    ITEM_MOD_HIT_RANGED_RATING_SHORT = 10,
    ITEM_MOD_HIT_SPELL_RATING_SHORT = 10,
    ITEM_MOD_HASTE_RATING_SHORT = 10,
    ITEM_MOD_EXPERTISE_RATING_SHORT = 10,
    ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT = 10,
    ITEM_MOD_DODGE_RATING_SHORT = 12,
    ITEM_MOD_PARRY_RATING_SHORT = 15,
    ITEM_MOD_BLOCK_RATING_SHORT = 5,
}

M.SCHOOL_KEYS = {
    arcane = {'ITEM_MOD_ARCANE_SPELL_DAMAGE_DONE_SHORT', 'ITEM_MOD_ARCANE_DAMAGE_DONE_SHORT'},
    fire = {'ITEM_MOD_FIRE_SPELL_DAMAGE_DONE_SHORT', 'ITEM_MOD_FIRE_DAMAGE_DONE_SHORT'},
    frost = {'ITEM_MOD_FROST_SPELL_DAMAGE_DONE_SHORT', 'ITEM_MOD_FROST_DAMAGE_DONE_SHORT'},
    holy = {'ITEM_MOD_HOLY_SPELL_DAMAGE_DONE_SHORT', 'ITEM_MOD_HOLY_DAMAGE_DONE_SHORT'},
    nature = {'ITEM_MOD_NATURE_SPELL_DAMAGE_DONE_SHORT', 'ITEM_MOD_NATURE_DAMAGE_DONE_SHORT'},
    shadow = {'ITEM_MOD_SHADOW_SPELL_DAMAGE_DONE_SHORT', 'ITEM_MOD_SHADOW_DAMAGE_DONE_SHORT'},
}

-- ap: how much Attack Power one point of a stat gives this spec, from its guide's own words (Icy
-- Veins, read 2026-11-16, docs/stat-priorities.md; Outside). Specs whose defaults omit Attack Power
-- get a weight for it from these (derived_attack_power).
local function spec(id, name, priority, page, defaults, ap, schools)
    return {id = id, name = name, priority = priority, page = page, defaults = defaults, ap = ap, schools = schools}
end

-- "Each point of Strength gives a Warrior 2 melee Attack Power"; Agility gives Warriors none
local WARRIOR_AP = {strength = 2}
-- Rogues: 1 Attack Power per point of Agility, and per point of Strength
local ROGUE_AP = {agility = 1, strength = 1}

-- by the class token UnitClass gives ('SHAMAN'); page: the Icy Veins page, without
-- https://www.icy-veins.com/wow-forever/ and -stat-priority
M.SPECS = {
    DRUID = {
        spec('balance', 'Balance', {'hit', 'crit', 'spell_power', 'intellect'}, 'balance-druid-ranged-dps-pve',
            {spell_power = 1.0, hit = 11, crit = 9, haste = 6, intellect = 0.8, spirit = 0.35, stamina = 0.4, mp5 = 1.8, armor = 0.005, weapon_dps = 0.2},
            nil, {nature = 0.9, arcane = 0.75}),
        spec('feral', 'Feral (damage and threat)', {'weapon_dps', 'expertise', 'hit', 'agility', 'strength'}, 'feral-druid-melee-dps-and-tank-pve',
            {strength = 1.0, agility = 1.0, weapon_dps = 6.5, expertise = 10, hit = 10, crit = 8.5, haste = 5, armor_pen = 3, stamina = 0.5, armor = 0.03, defense = 0.4, dodge = 4, intellect = 0.15, spirit = 0.1},
            {strength = 2}),
        spec('feral_tank', 'Feral (tank survival)', {'armor', 'defense', 'stamina', 'agility', 'dodge'}, 'feral-druid-melee-dps-and-tank-pve',
            {stamina = 1.0, armor = 0.08, defense = 1.2, agility = 0.85, dodge = 11, strength = 0.5, weapon_dps = 3.0, hit = 6, expertise = 7, crit = 4, haste = 2},
            {strength = 2}),
        spec('restoration', 'Restoration', {'healing', 'intellect', 'spirit', 'mp5', 'crit'}, 'restoration-druid-healer-pve',
            {healing = 1.0, intellect = 0.9, spirit = 0.65, mp5 = 2.2, crit = 5, haste = 3.5, stamina = 0.4, spell_power = 0.1, armor = 0.005}),
    },
    HUNTER = {
        spec('beast_mastery', 'Beast Mastery', {'ranged_dps', 'hit', 'crit', 'agility', 'attack_power'}, 'beast-mastery-hunter-ranged-dps-pve',
            {agility = 1.0, ranged_dps = 7.0, hit = 11, crit = 10, attack_power = 0.5, haste = 6.5, armor_pen = 3, weapon_dps = 0.5, stamina = 0.45, intellect = 0.35, spirit = 0.15, mp5 = 1.0, strength = 0.1, armor = 0.015}),
        spec('marksmanship', 'Marksmanship', {'ranged_dps', 'hit', 'crit', 'agility', 'attack_power'}, 'marksmanship-hunter-ranged-dps-pve',
            {agility = 1.0, ranged_dps = 7.5, hit = 11, crit = 10.5, attack_power = 0.5, haste = 7.0, armor_pen = 3.3, weapon_dps = 0.5, stamina = 0.4, intellect = 0.4, spirit = 0.15, mp5 = 1.0, strength = 0.1, armor = 0.015}),
        spec('survival', 'Survival', {'weapon_dps', 'hit', 'crit', 'agility', 'attack_power'}, 'survival-hunter-melee-dps-pve',
            {agility = 1.0, weapon_dps = 6.5, ranged_dps = 2.0, hit = 10.5, crit = 10, attack_power = 0.5, expertise = 8, haste = 6.0, armor_pen = 3, stamina = 0.5, intellect = 0.3, spirit = 0.15, strength = 0.25, armor = 0.02}),
    },
    MAGE = {
        spec('arcane', 'Arcane', {'hit', 'spell_power', 'crit', 'intellect', 'spirit', 'mp5'}, 'arcane-mage-ranged-dps-pve',
            {spell_power = 1.1, hit = 11, crit = 8, haste = 6, intellect = 0.9, spirit = 0.5, mp5 = 1.8, stamina = 0.45, ranged_dps = 1.2, armor = 0.005},
            nil, {arcane = 1.0, fire = 0.35, frost = 0.35}),
        spec('fire', 'Fire', {'hit', 'spell_power', 'crit', 'intellect', 'spirit', 'mp5'}, 'fire-mage-ranged-dps-pve',
            {spell_power = 1.1, hit = 11, crit = 9.5, haste = 7, intellect = 0.85, spirit = 0.45, mp5 = 1.6, stamina = 0.45, ranged_dps = 1.2, armor = 0.005},
            nil, {fire = 1.0, arcane = 0.2, frost = 0.2}),
        spec('frost', 'Frost', {'hit', 'spell_power', 'crit', 'intellect', 'mp5', 'spirit'}, 'frost-mage-ranged-dps-pve',
            {spell_power = 1.1, hit = 11, crit = 7.5, haste = 5.5, intellect = 0.85, mp5 = 1.8, spirit = 0.5, stamina = 0.5, ranged_dps = 1.2, armor = 0.005},
            nil, {frost = 1.0, arcane = 0.2, fire = 0.2}),
    },
    PALADIN = {
        spec('retribution', 'Retribution (Unsealed Wrath)', {'weapon_dps', 'hit', 'expertise', 'strength', 'spell_power'}, 'retribution-paladin-melee-dps-pve',
            {strength = 1.0, weapon_dps = 7.0, hit = 10, expertise = 9, crit = 8.5, haste = 5.5, armor_pen = 2.5, agility = 0.55, spell_power = 0.4, intellect = 0.3, stamina = 0.45, spirit = 0.1, mp5 = 0.8, armor = 0.02},
            {strength = 2}, {holy = 1.0}),
        spec('retribution_shock', 'Retribution (Holy Shock)', {'weapon_dps', 'hit', 'spell_power', 'crit', 'expertise'}, 'retribution-paladin-melee-dps-pve',
            {strength = 0.8, weapon_dps = 6.5, hit = 10, spell_power = 1.0, crit = 9.5, expertise = 8, haste = 5.5, intellect = 0.5, agility = 0.45, stamina = 0.45, mp5 = 1.2, armor = 0.02},
            {strength = 2}, {holy = 1.0}),
        spec('protection', 'Protection', {'stamina', 'defense', 'spell_power', 'intellect', 'strength'}, 'protection-paladin-tank-pve',
            {stamina = 1.0, defense = 1.2, armor = 0.06, avoidance = 9, dodge = 9, spell_power = 0.65, intellect = 0.45, strength = 0.5, hit = 5, expertise = 5, weapon_dps = 2.0, mp5 = 1.0, agility = 0.45},
            {strength = 2}, {holy = 1.0}),
        spec('holy', 'Holy', {'healing', 'intellect', 'spirit', 'mp5', 'crit'}, 'holy-paladin-healer-pve',
            {healing = 1.0, intellect = 0.95, spirit = 0.5, mp5 = 2.2, crit = 7.5, haste = 4.5, stamina = 0.4, spell_power = 0.15, armor = 0.01},
            nil, {holy = 1.0}),
    },
    PRIEST = {
        spec('discipline', 'Discipline', {'healing', 'mp5', 'spirit', 'intellect', 'crit'}, 'discipline-priest-healer-pve',
            {healing = 1.0, mp5 = 2.2, spirit = 0.75, intellect = 0.9, crit = 6, haste = 4, stamina = 0.45, spell_power = 0.3, ranged_dps = 1.5, armor = 0.005},
            nil, {holy = 0.5}),
        spec('holy', 'Holy', {'healing', 'mp5', 'spirit', 'intellect', 'crit'}, 'holy-priest-healer-pve',
            {healing = 1.0, mp5 = 2.2, spirit = 0.8, intellect = 0.9, crit = 6, haste = 4, stamina = 0.4, spell_power = 0.2, ranged_dps = 1.5, armor = 0.005},
            nil, {holy = 0.5}),
        spec('shadow', 'Shadow', {'hit', 'spell_power', 'crit', 'spell_pierce', 'spirit'}, 'shadow-priest-ranged-dps-pve',
            {spell_power = 1.1, hit = 11, crit = 5.5, haste = 5, spell_pierce = 1.5, spirit = 0.7, intellect = 0.8, stamina = 0.5, mp5 = 1.6, ranged_dps = 2.0, armor = 0.005},
            nil, {shadow = 1.0}),
    },
    ROGUE = {
        spec('assassination', 'Assassination', {'expertise', 'hit', 'agility', 'weapon_dps', 'crit'}, 'assassination-rogue-melee-dps-pve',
            {agility = 1.0, strength = 0.55, weapon_dps = 6.0, expertise = 11, hit = 11, crit = 9.5, haste = 6, armor_pen = 3, stamina = 0.4, ranged_dps = 0.3, armor = 0.015, dodge = 1.5},
            ROGUE_AP),
        spec('combat', 'Combat', {'expertise', 'hit', 'agility', 'weapon_dps', 'crit'}, 'combat-rogue-melee-dps-pve',
            {agility = 1.0, strength = 0.55, weapon_dps = 6.5, expertise = 11, hit = 11.5, crit = 9, haste = 6, armor_pen = 3.2, stamina = 0.4, ranged_dps = 0.3, armor = 0.015, dodge = 1.5},
            ROGUE_AP),
        spec('subtlety', 'Subtlety', {'weapon_dps', 'expertise', 'hit', 'weapon_skill', 'agility'}, 'subtlety-rogue-melee-dps-pve',
            {agility = 1.0, strength = 0.5, weapon_dps = 6.5, expertise = 10, hit = 10.5, weapon_skill = 3.0, crit = 9, haste = 5.5, armor_pen = 3, stamina = 0.45, ranged_dps = 0.3, armor = 0.015, dodge = 1.5},
            ROGUE_AP),
    },
    SHAMAN = {
        spec('elemental', 'Elemental', {'spell_power', 'hit', 'crit', 'intellect', 'mp5'}, 'elemental-shaman-ranged-dps-pve',
            {spell_power = 1.1, hit = 10.5, crit = 9, haste = 6.5, intellect = 0.9, mp5 = 1.8, spirit = 0.3, stamina = 0.45, weapon_dps = 0.5, armor = 0.01},
            nil, {nature = 1.0, fire = 0.35, frost = 0.2}),
        spec('enhancement', 'Enhancement', {'weapon_dps', 'hit', 'expertise', 'strength', 'intellect', 'spell_power'}, 'enhancement-shaman-melee-dps-pve',
            {strength = 1.0, weapon_dps = 7.0, hit = 10.5, expertise = 9.5, crit = 8.5, haste = 5.5, armor_pen = 2.5, agility = 0.65, intellect = 0.45, spell_power = 0.35, stamina = 0.45, spirit = 0.1, mp5 = 0.8, armor = 0.02},
            {strength = 2}, {nature = 1.0, fire = 0.5, frost = 0.3}),
        spec('restoration', 'Restoration', {'healing', 'crit', 'intellect', 'spirit', 'mp5'}, 'restoration-shaman-healer-pve',
            {healing = 1.0, crit = 6.5, intellect = 0.9, spirit = 0.45, mp5 = 2.4, haste = 4, stamina = 0.4, spell_power = 0.1, armor = 0.01},
            nil, {nature = 0.5}),
    },
    WARLOCK = {
        spec('affliction', 'Affliction', {'hit', 'spell_power', 'crit', 'haste', 'intellect'}, 'affliction-warlock-ranged-dps-pve',
            {spell_power = 1.1, hit = 11, crit = 5, haste = 6.5, intellect = 0.75, stamina = 0.65, spirit = 0.45, mp5 = 1.0, ranged_dps = 1.5, armor = 0.005},
            nil, {shadow = 1.0, fire = 0.2}),
        spec('demonology', 'Demonology', {'hit', 'spell_power', 'crit', 'haste', 'intellect'}, 'demonology-warlock-ranged-dps-pve',
            {spell_power = 1.0, hit = 10.5, crit = 6, haste = 6.5, intellect = 0.75, stamina = 0.8, spirit = 0.45, mp5 = 1.0, ranged_dps = 1.5, armor = 0.005},
            nil, {shadow = 0.85, fire = 0.2}),
        spec('destruction', 'Destruction', {'hit', 'spell_power', 'haste', 'crit', 'intellect'}, 'destruction-warlock-ranged-dps-pve',
            {spell_power = 1.1, hit = 11, haste = 7.5, crit = 8.5, intellect = 0.8, stamina = 0.55, spirit = 0.35, mp5 = 1.0, ranged_dps = 1.5, armor = 0.005},
            nil, {shadow = 0.8, fire = 0.7}),
    },
    WARRIOR = {
        spec('arms', 'Arms', {'weapon_dps', 'hit', 'expertise', 'crit', 'strength'}, 'arms-warrior-melee-dps-pve',
            {strength = 1.0, weapon_dps = 7.0, hit = 10.5, expertise = 9.5, crit = 9.5, haste = 5.5, armor_pen = 3.2, agility = 0.6, stamina = 0.45, ranged_dps = 0.4, armor = 0.02, defense = 0.2, dodge = 2},
            WARRIOR_AP),
        spec('fury', 'Fury', {'weapon_dps', 'hit', 'expertise', 'crit', 'strength'}, 'fury-warrior-melee-dps-pve',
            {strength = 1.0, weapon_dps = 6.5, hit = 11, expertise = 10, crit = 10, haste = 6, armor_pen = 3.3, agility = 0.65, stamina = 0.45, ranged_dps = 0.4, armor = 0.02, defense = 0.2, dodge = 2},
            WARRIOR_AP),
        spec('protection', 'Protection (threat)', {'expertise', 'hit', 'agility', 'strength', 'stamina'}, 'protection-warrior-tank-pve',
            {strength = 1.0, agility = 0.75, expertise = 10, hit = 10, stamina = 0.85, weapon_dps = 4.5, crit = 6, haste = 3.5, armor_pen = 2, armor = 0.05, defense = 0.9, avoidance = 6, dodge = 6, ranged_dps = 0.3},
            WARRIOR_AP),
        spec('protection_survival', 'Protection (survival)', {'stamina', 'armor', 'agility', 'avoidance', 'defense'}, 'protection-warrior-tank-pve',
            {stamina = 1.0, armor = 0.07, agility = 0.75, avoidance = 11, dodge = 11, defense = 1.3, strength = 0.55, hit = 6, expertise = 6, weapon_dps = 2.5, crit = 3.5, haste = 2, ranged_dps = 0.2},
            WARRIOR_AP),
    },
}

-- a class's specs, in the order above
function M.specs(class)
    return SPECS[class or ''] or {}
end

-- one spec of a class by its id, or nil
function M.spec(class, id)
    for _, s in ipairs(specs(class)) do
        if s.id == id then return s end
    end
end

-- the order the weights editor lists the stats in (tabs/upgrades/weights.lua)
M.STAT_ORDER = {
    'weapon_dps', 'ranged_dps', 'strength', 'agility', 'attack_power', 'stamina', 'intellect', 'spirit',
    'spell_power', 'healing', 'hit', 'crit', 'haste', 'expertise', 'armor_pen', 'spell_pierce', 'mp5', 'armor',
    'defense', 'dodge', 'avoidance', 'weapon_skill',
}

-- Attack Power for a spec whose defaults omit it: worth what the stats that give it are worth
-- per point of Attack Power they give (Strength 1.0 that gives 2 Attack Power: 0.5), the most of
-- them.
local function derived_attack_power(s, ranks)
    if not s.ap then return end
    local best
    for stat, amount in pairs(s.ap) do
        if ranks[stat] and amount > 0 then
            best = max(best or 0, ranks[stat] / amount)
        end
    end
    return best
end

-- the guide's calibrated weights by our stat names, and Attack Power from its conversions when
-- defaults do not name it
function M.default_ranks(s)
    local ranks = {}
    for name, value in pairs(s.defaults or {}) do
        ranks[name] = value
    end
    if not (s.defaults and s.defaults.attack_power) then
        ranks.attack_power = derived_attack_power(s, ranks)
    end
    return ranks
end

-- the weights in use by our stat names: the defaults, with the player's own numbers over them
-- (overrides: stat name -> number, from the weights editor; 0 turns a stat off). Derived Attack
-- Power follows the player's Strength or Agility unless they set Attack Power themselves.
function M.ranks(s, overrides)
    local ranks = default_ranks(s)
    for name, value in pairs(overrides or {}) do
        if STATS[name] and type(value) == 'number' then
            ranks[name] = value > 0 and value or nil
        end
    end
    if not (s.defaults and s.defaults.attack_power) and not (overrides and overrides.attack_power) then
        ranks.attack_power = derived_attack_power(s, ranks)
    end
    return ranks
end

-- a spec's weights by the game's stat names, for stats.score.
-- Combat ratings are divided by RATING_DIVISORS so per-1% weights apply per rating point.
-- _ranged_dps and _offhand_dps are stored for location-aware DPS scoring in stats.lua.
function M.weights(s, overrides)
    local r = ranks(s, overrides)
    local weights = {}
    for name, value in pairs(r) do
        for _, key in ipairs(STATS[name] or {}) do
            local divisor = RATING_DIVISORS[key]
            local per_point = divisor and (value / divisor) or value
            weights[key] = max(weights[key] or 0, per_point)
        end
    end
    weights._ranged_dps = r.ranged_dps or 0
    weights._offhand_dps = (r.weapon_dps or 0) * OFFHAND_DPS
    if s.schools and (r.spell_power or 0) > 0 then
        for school, share in pairs(s.schools) do
            for _, key in ipairs(SCHOOL_KEYS[school] or {}) do
                weights[key] = max(weights[key] or 0, r.spell_power * share)
            end
        end
    end
    return weights
end
