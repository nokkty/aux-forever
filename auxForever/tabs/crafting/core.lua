select(2, ...) 'aux.tabs.crafting'

local aux = require 'aux'
local info = require 'aux.util.info'
local money = require 'aux.util.money'
local history = require 'aux.core.history'
local inventory = require 'aux.core.inventory'
local scan = require 'aux.core.scan'
local search_tab = require 'aux.tabs.search'

-- auxForever: the Crafting tab (beside Upgrades). Lists only the character's learned recipes that
-- are currently profitable based on auction house prices (materials + finished product after the
-- AH cut). Selecting a recipe shows its required components on the right with live inventory
-- counts (Have/Need), a craft quantity stepper, and a per-component Buy button that purchases only
-- the extra units needed without leaving the tab.

local tab = aux.tab 'Crafting'

local AUCTION_CUT = aux.AUCTION_CUT
local MAX_CRAFTS = 999
local HOLD_SECONDS = .25

-- Pure gathering skill lines with no crafting recipes (Mining 186 is kept because of Smelting).
local GATHERING_ONLY = {
    [182] = true, -- Herbalism
    [393] = true, -- Skinning
    [356] = true, -- Fishing
    [794] = true, -- Archaeology
}

local IDLE, QUOTING, QUOTED, BUYING = aux.enum(4)
M.PURCHASE_IDLE, M.PURCHASE_QUOTING, M.PURCHASE_QUOTED, M.PURCHASE_BUYING = IDLE, QUOTING, QUOTED, BUYING
M.MAX_CRAFTS = MAX_CRAFTS

local profitable = {}
local counts = {total = 0, profitable = 0, unpriced = 0, unprofitable = 0}
local selected_recipe_id
local craft_count = 1
local filter_text = ''
local sort_by = 'profit'
local sort_desc = true

local bought_now = {}
local live_data = {scanning = false, tiers = {}, auctions = {}, loaded = {}, output_unit = nil}
local selected_plan
local scan_all_state
local active_scan_kind -- 'all' | 'recipe' | 'item' | nil
local pending_item_ids = {}

local purchase = {state = IDLE, listeners = {}, hold_until = 0}
local status_message, status_color
local listeners = {}

function M.on_change(f) tinsert(listeners, f) end
local function changed()
    for _, f in ipairs(listeners) do f() end
end

local function plain_money(amount, color)
    return money.to_string(amount, true, nil, color)
end

local function confirm_wanted()
    return aux.account_data and aux.account_data.buy_confirm and true or false
end

local function make_item_key(item_id)
    if C_AuctionHouse and C_AuctionHouse.MakeItemKey then
        local key = C_AuctionHouse.MakeItemKey(item_id)
        if type(key) == 'table' and key.itemID then
            return key
        end
    end
    return {itemID = item_id, itemLevel = 0, itemSuffix = 0, battlePetSpeciesID = 0}
end

-- Per-character saved crafting data in aux.character_data.crafting
local function saved()
    local cd = aux.character_data
    if not cd then return {recipes = {}, profession = 'all', min_profit = 1} end
    if type(cd.crafting) ~= 'table' then
        cd.crafting = {}
    end
    local c = cd.crafting
    if type(c.recipes) ~= 'table' then c.recipes = {} end
    if c.profession == nil then c.profession = 'all' end
    if type(c.min_profit) ~= 'number' or c.min_profit < 0 then c.min_profit = 1 end
    return c
end
M.saved = saved

------------------------------------------------------------------------
-- Profession & Learned Recipe Discovery
------------------------------------------------------------------------

local function count_table(t)
    local n = 0
    for _ in pairs(t or empty) do n = n + 1 end
    return n
end

-- Current crafting professions known by this character (from GetProfessions + cached buckets).
function M.player_professions()
    local c = saved()
    local list, seen, live_ids = {}, {}, {}
    local had_live = false

    if GetProfessions and GetProfessionInfo then
        local profs = {GetProfessions()}
        for i = 1, 5 do
            local idx = profs[i]
            if idx then
                local name, _, skill, _, _, _, skill_line = GetProfessionInfo(idx)
                if skill_line and skill_line > 0 and name and name ~= '' then
                    had_live = true
                    live_ids[skill_line] = true
                    local bucket = c.recipes[skill_line]
                    if not GATHERING_ONLY[skill_line] or (bucket and count_table(bucket.recipes) > 0) then
                        seen[skill_line] = true
                        tinsert(list, {
                            id = skill_line,
                            name = name,
                            skill = skill or 0,
                            recipe_count = bucket and count_table(bucket.recipes) or 0,
                            scanned = bucket ~= nil,
                        })
                    end
                end
            end
        end
    end

    -- Prune professions the character unlearned (only when GetProfessions answered).
    if had_live then
        for prof_id in pairs(c.recipes) do
            if not live_ids[prof_id] then
                c.recipes[prof_id] = nil
                if c.profession == prof_id then
                    c.profession = 'all'
                end
            end
        end
    end

    -- Include cached buckets not reported by GetProfessions (e.g. secondary/mocked).
    for prof_id, bucket in pairs(c.recipes) do
        if not seen[prof_id] and type(bucket) == 'table' then
            tinsert(list, {
                id = prof_id,
                name = bucket.name or ('Profession ' .. tostring(prof_id)),
                skill = 0,
                recipe_count = count_table(bucket.recipes),
                scanned = true,
            })
        end
    end

    sort(list, function(a, b) return (a.name or '') < (b.name or '') end)
    return list
end

local function is_own_tradeskill()
    if not C_TradeSkillUI then return false end
    if C_TradeSkillUI.IsTradeSkillLinked and C_TradeSkillUI.IsTradeSkillLinked() then return false end
    if C_TradeSkillUI.IsTradeSkillGuild and C_TradeSkillUI.IsTradeSkillGuild() then return false end
    if C_TradeSkillUI.IsNPCCrafting and C_TradeSkillUI.IsNPCCrafting() then return false end
    return true
end

-- Reads all learned craftable recipes from the currently open Blizzard Professions window and
-- caches them per character so the Crafting tab has them available at the Auction House.
function M.scan_open_profession()
    if not is_own_tradeskill() then return false end
    local prof_info = C_TradeSkillUI.GetBaseProfessionInfo and C_TradeSkillUI.GetBaseProfessionInfo()
    local prof_id = prof_info and prof_info.professionID
    if not prof_id or prof_id <= 0 then return false end
    local get_ids = C_TradeSkillUI.GetAllRecipeIDs or C_TradeSkillUI.GetFilteredRecipeIDs
    if not get_ids then return false end
    local ids = get_ids()
    if type(ids) ~= 'table' or #ids == 0 then return false end

    local learned = {}
    for _, recipe_id in ipairs(ids) do
        local rinfo = C_TradeSkillUI.GetRecipeInfo and C_TradeSkillUI.GetRecipeInfo(recipe_id)
        if rinfo and rinfo.learned and not rinfo.isDummyRecipe and not rinfo.isRecraft then
            local parts = search_tab.recipe_parts(recipe_id)
            if parts and parts.output and parts.output.item_id and #(parts.reagents or empty) > 0 then
                learned[recipe_id] = parts
            end
        end
    end

    local c = saved()
    c.recipes[prof_id] = {
        id = prof_id,
        name = prof_info.professionName or ('Profession ' .. prof_id),
        recipes = learned,
    }
    recompute()
    changed()
    return true
end

function M.on_new_recipe_learned(recipe_id)
    if not recipe_id then return end
    local parts = search_tab.recipe_parts(recipe_id)
    if not (parts and parts.output and parts.output.item_id and #(parts.reagents or empty) > 0) then
        return
    end
    local pinfo = C_TradeSkillUI and C_TradeSkillUI.GetProfessionInfoByRecipeID and C_TradeSkillUI.GetProfessionInfoByRecipeID(recipe_id)
    local prof_id = pinfo and pinfo.professionID
    if not prof_id or prof_id <= 0 then return end
    local c = saved()
    local bucket = c.recipes[prof_id]
    if not bucket then
        bucket = {
            id = prof_id,
            name = pinfo.professionName or ('Profession ' .. prof_id),
            recipes = {},
        }
        c.recipes[prof_id] = bucket
    end
    bucket.recipes[recipe_id] = parts
    recompute()
    changed()
end

------------------------------------------------------------------------
-- Profitable Recipe Calculation (Left Pane)
------------------------------------------------------------------------

local function find_entry(recipe_id)
    if not recipe_id then return nil end
    for _, entry in ipairs(profitable) do
        if entry.recipe_id == recipe_id then
            return entry
        end
    end
    return nil
end

local function find_cached_recipe(recipe_id)
    if not recipe_id then return nil end
    local c = saved()
    for prof_id, bucket in pairs(c.recipes) do
        local parts = bucket and bucket.recipes and bucket.recipes[recipe_id]
        if parts then
            return parts, prof_id, bucket.name
        end
    end
    return nil
end

local function sort_entries(list)
    sort(list, function(a, b)
        local va, vb
        if sort_by == 'name' then
            va, vb = strlower(a.name or ''), strlower(b.name or '')
        elseif sort_by == 'margin' then
            va, vb = a.margin or 0, b.margin or 0
        elseif sort_by == 'cost' then
            va, vb = a.cost or 0, b.cost or 0
        elseif sort_by == 'net' then
            va, vb = a.net or 0, b.net or 0
        else
            va, vb = a.profit or 0, b.profit or 0
        end
        if va ~= vb then
            if sort_desc then return va > vb else return va < vb end
        end
        return (a.name or '') < (b.name or '')
    end)
end

-- Computes only profitable learned recipes from AH prices (materials + finished product after cut).
function M.recompute()
    local c = saved()
    local prof_filter = c.profession
    local min_profit = max(1, floor(tonumber(c.min_profit) or 1))
    local needle = filter_text ~= '' and strlower(filter_text) or nil

    local list = {}
    local total, unpriced, unprofitable = 0, 0, 0

    for prof_id, bucket in pairs(c.recipes) do
        if prof_filter == 'all' or prof_filter == prof_id then
            for recipe_id, parts in pairs(bucket.recipes or empty) do
                if parts and parts.output and #(parts.reagents or empty) > 0 then
                    local out_info = info.item(parts.output.item_id)
                    if not out_info then
                        info.request_item(parts.output.item_id)
                        pending_item_ids[parts.output.item_id] = true
                    end
                    local name = (out_info and out_info.name) or parts.name or ('Recipe ' .. recipe_id)
                    if not needle or strfind(strlower(name), needle, 1, true)
                            or (parts.name and strfind(strlower(parts.name), needle, 1, true)) then
                        total = total + 1
                        local cost, missing = search_tab.recipe_usual_cost(parts)
                        local net, gross = search_tab.recipe_sale(parts)
                        if missing > 0 or not net then
                            unpriced = unpriced + 1
                        else
                            local profit = net - cost
                            if profit >= min_profit then
                                local margin = cost > 0 and (profit / cost * 100) or 0
                                local display = (out_info and info.display_name(parts.output.item_id, true)) or name
                                local out_count = parts.output.count or 1
                                tinsert(list, {
                                    recipe_id = recipe_id,
                                    prof_id = prof_id,
                                    prof_name = bucket.name or '',
                                    parts = parts,
                                    name = name,
                                    display_name = display,
                                    texture = out_info and out_info.texture,
                                    output_count = out_count,
                                    cost = cost,
                                    gross = gross,
                                    net = net,
                                    profit = profit,
                                    margin = margin,
                                })
                            else
                                unprofitable = unprofitable + 1
                            end
                        end
                    end
                end
            end
        end
    end

    sort_entries(list)
    profitable = list
    counts = {total = total, profitable = #list, unpriced = unpriced, unprofitable = unprofitable}

    if selected_recipe_id then
        rebuild_selected_plan()
    end
    return list, counts
end

function M.profitable_recipes() return profitable end
function M.recipe_counts() return counts end
function M.get_sort() return sort_by, sort_desc end

function M.set_sort(col)
    if sort_by == col then
        sort_desc = not sort_desc
    else
        sort_by = col
        sort_desc = (col ~= 'name')
    end
    sort_entries(profitable)
    changed()
end

function M.set_profession(prof_id)
    local c = saved()
    if c.profession == prof_id then return end
    c.profession = prof_id or 'all'
    recompute()
    changed()
end

function M.set_min_profit(copper)
    local c = saved()
    local v = max(1, floor(tonumber(copper) or 1))
    if c.min_profit == v then return end
    c.min_profit = v
    recompute()
    changed()
end

function M.set_filter(text)
    text = text or ''
    if filter_text == text then return end
    filter_text = text
    recompute()
    changed()
end

function M.get_filter() return filter_text end

------------------------------------------------------------------------
-- Selected Recipe Components, Inventory Tracking & Live AH Plan
------------------------------------------------------------------------

local function auctions_cost(auctions, need)
    local total, covered, available, min_unit = 0, 0, 0, nil
    local remaining = max(0, need or 0)
    for _, record in ipairs(auctions or empty) do
        local count = max(1, record.count or 1)
        local unit = ceil(record.unit_buyout_price or record.buyout_price or 0)
        if unit > 0 then
            if not min_unit then min_unit = unit end
            available = available + count
            if remaining > 0 then
                local taken = min(remaining, count)
                total = total + taken * unit
                covered = covered + taken
                remaining = remaining - taken
            end
        end
    end
    return total, covered, available, min_unit
end

-- Pure component plan for a recipe and craft count: merges duplicate reagents, reads inventory
-- Have counts (+ items bought this AH visit), calculates exact Need (never buys if Have >= Need),
-- and compares live AH tiers/auctions against unlimited vendor prices.
function M.build_component_plan(parts, count, live, bought_map, include_alts)
    count = max(1, min(MAX_CRAFTS, floor(tonumber(count) or 1)))
    include_alts = include_alts and inventory.is_enabled() and true or false
    bought_map = bought_map or empty
    live = live or empty

    local merged, order = {}, {}
    for _, part in ipairs(parts and parts.reagents or empty) do
        local id = part.item_id
        if id then
            if merged[id] then
                merged[id].per_craft = merged[id].per_craft + (part.count or 1)
            else
                merged[id] = {item_id = id, per_craft = part.count or 1}
                tinsert(order, id)
            end
        end
    end

    local plan = {
        recipe = parts,
        craft_count = count,
        rows = {},
        still_to_buy_ah = 0,
        still_to_buy_vendor = 0,
        ah_remaining = 0,
        vendor_remaining = 0,
        missing_count = 0,
        done_count = 0,
        full_cost = 0,
        full_missing = 0,
        sell_unit = nil,
        sell_net = nil,
        batch_profit = nil,
    }

    local scanning = live.scanning and true or false
    local loaded_map = live.loaded or empty

    for _, item_id in ipairs(order) do
        local spec = merged[item_id]
        local item_info = info.item(item_id)
        if not item_info then
            info.request_item(item_id)
            pending_item_ids[item_id] = true
        end

        local required = spec.per_craft * count
        local self_bags, extra_have, entries, account_bank = inventory.shopping_counts(item_id, include_alts)
        local bought = max(0, bought_map[item_id] or 0)
        local have = self_bags + extra_have + bought
        local need = max(0, required - have)

        local tiers = live.tiers and live.tiers[item_id] or empty
        local auctions = #tiers == 0 and (live.auctions and live.auctions[item_id] or empty) or empty
        local is_commodity = #tiers > 0
        local is_loaded = loaded_map[item_id] == true or not scanning

        local ah_total, ah_covered, ah_available, ah_min_unit, ah_max_unit
        if is_commodity then
            ah_total, ah_covered, ah_available, ah_min_unit, ah_max_unit = search_tab.shopping_tier_cost(tiers, need)
        else
            ah_total, ah_covered, ah_available, ah_min_unit = auctions_cost(auctions, need)
            ah_max_unit = ah_min_unit
        end

        local vendor_unit, vendor_limited = info.merchant_buy_info(item_id)
        local vendor_reliable = vendor_unit and not vendor_limited and true or false
        local vendor_total = vendor_reliable and (ceil(vendor_unit) * need) or nil

        -- Full batch cost (all required units, using live AH when loaded else history.latest)
        local full_ah
        if ah_available > 0 then
            local ft, fc, _, fm
            if is_commodity then
                ft, fc, _, fm = search_tab.shopping_tier_cost(tiers, required)
            else
                ft, fc, _, fm = auctions_cost(auctions, required)
            end
            full_ah = fc >= required and ft or (fm and ceil(fm) * required)
        else
            local latest = history.latest(item_id .. ':0')
            full_ah = latest and (ceil(latest) * required) or nil
        end
        local full_vendor = vendor_reliable and (ceil(vendor_unit) * required) or nil
        if full_vendor and (not full_ah or full_vendor <= full_ah) then
            plan.full_cost = plan.full_cost + full_vendor
        elseif full_ah then
            plan.full_cost = plan.full_cost + full_ah
        else
            plan.full_missing = plan.full_missing + 1
        end

        local status, buy_qty, buy_cost, short = 'missing', 0, nil, false
        if need == 0 then
            status = 'done'
            plan.done_count = plan.done_count + 1
        elseif not is_loaded and ah_available == 0 then
            status = 'scanning'
            local latest = history.latest(item_id .. ':0')
            if vendor_reliable and (not latest or vendor_unit <= latest) then
                buy_cost = vendor_total
            elseif latest then
                buy_cost = ceil(latest) * need
            end
        else
            local ah_avg = ah_covered > 0 and (ah_total / ah_covered) or nil
            local vendor_wins = false
            if vendor_reliable then
                if ah_available == 0 then
                    vendor_wins = true
                elseif ah_covered >= need then
                    vendor_wins = vendor_total <= ah_total
                elseif ah_avg then
                    vendor_wins = ceil(vendor_unit) <= ah_avg
                end
            end

            if vendor_wins then
                status = 'vendor'
                buy_cost = vendor_total
                if ah_available > 0 then
                    buy_qty = is_commodity and min(need, ah_covered) or max(1, auctions[1] and auctions[1].count or 1)
                end
                plan.still_to_buy_vendor = plan.still_to_buy_vendor + vendor_total
                plan.vendor_remaining = plan.vendor_remaining + 1
            elseif ah_available > 0 then
                status = 'ah'
                if is_commodity then
                    buy_qty = min(need, ah_covered)
                    buy_cost = ah_total
                    short = ah_covered < need
                else
                    local first = auctions[1]
                    buy_qty = max(1, first and first.count or 1)
                    buy_cost = first and first.buyout_price or ah_total
                    short = ah_available < need
                end
                plan.still_to_buy_ah = plan.still_to_buy_ah + ah_total
                plan.ah_remaining = plan.ah_remaining + 1
            else
                status = 'missing'
                plan.missing_count = plan.missing_count + 1
            end
        end

        tinsert(plan.rows, {
            item_id = item_id,
            name = item_info and item_info.name or ('item ' .. item_id),
            display_name = (item_info and info.display_name(item_id, true)) or ('item ' .. item_id),
            texture = item_info and item_info.texture,
            quality = item_info and item_info.quality or 1,
            per_craft = spec.per_craft,
            required = required,
            self_bags = self_bags,
            extra_have = extra_have,
            bought_now = bought,
            have = have,
            need = need,
            entries = entries,
            account_bank = account_bank,
            is_commodity = is_commodity,
            tiers = tiers,
            auctions = auctions,
            ah_available = ah_available,
            ah_covered = ah_covered,
            ah_total = ah_total,
            ah_min_unit = ah_min_unit,
            ah_max_unit = ah_max_unit,
            vendor_unit = vendor_unit,
            vendor_reliable = vendor_reliable,
            vendor_total = vendor_total,
            status = status,
            buy_qty = buy_qty,
            buy_cost = buy_cost,
            short = short,
        })
    end

    if parts and parts.output then
        local out_unit = live.output_unit
        if not out_unit then
            local latest = history.latest(parts.output.item_id .. ':0')
            out_unit = latest and ceil(latest) or nil
        end
        if out_unit then
            plan.sell_unit = out_unit
            plan.sell_net = floor(out_unit * (parts.output.count or 1) * count * (1 - AUCTION_CUT))
            if plan.full_missing == 0 then
                plan.batch_profit = plan.sell_net - plan.full_cost
            end
        end
    end

    return plan
end

function M.rebuild_selected_plan()
    if not selected_recipe_id then
        selected_plan = nil
        return nil
    end
    local entry = find_entry(selected_recipe_id)
    local parts = entry and entry.parts or find_cached_recipe(selected_recipe_id)
    if not parts then
        selected_plan = nil
        return nil
    end
    local include_alts = aux.account_data and aux.account_data.shopping_count_alts and true or false
    selected_plan = build_component_plan(parts, craft_count, live_data, bought_now, include_alts)
    return selected_plan
end

function M.selected_recipe()
    if not selected_recipe_id then return nil end
    local entry = find_entry(selected_recipe_id)
    if entry then return entry end
    local parts, prof_id, prof_name = find_cached_recipe(selected_recipe_id)
    if not parts then return nil end
    local out_info = parts.output and info.item(parts.output.item_id)
    local cost, missing = search_tab.recipe_usual_cost(parts)
    local net, gross = search_tab.recipe_sale(parts)
    local profit = (missing == 0 and net) and (net - cost) or nil
    return {
        recipe_id = parts.recipe_id,
        prof_id = prof_id,
        prof_name = prof_name or '',
        parts = parts,
        name = (out_info and out_info.name) or parts.name or ('Recipe ' .. parts.recipe_id),
        display_name = (out_info and info.display_name(parts.output.item_id, true)) or parts.name or ('Recipe ' .. parts.recipe_id),
        texture = out_info and out_info.texture,
        output_count = parts.output and parts.output.count or 1,
        cost = cost,
        gross = gross,
        net = net,
        profit = profit,
        margin = (profit and cost > 0) and (profit / cost * 100) or 0,
    }
end

function M.selected_component_plan() return selected_plan end
function M.get_craft_count() return craft_count end

function M.set_craft_count(n)
    n = max(1, min(MAX_CRAFTS, floor(tonumber(n) or 1)))
    if n == craft_count then return craft_count end
    cancel_purchase()
    craft_count = n
    rebuild_selected_plan()
    changed()
    return craft_count
end

------------------------------------------------------------------------
-- Live AH Scanning (All Recipes or Selected Recipe)
------------------------------------------------------------------------

local function record_live_auction(record, output_id)
    if not record or record.own or info.is_player(record.owner) then return end
    local id = record.item_id
    if not id then return end
    if record.commodity then
        if (record.count or 0) > 0 and (record.commodity_unit_price or 0) > 0 then
            live_data.tiers[id] = live_data.tiers[id] or {}
            tinsert(live_data.tiers[id], {
                item_id = id,
                count = record.count,
                commodity_unit_price = record.commodity_unit_price,
                unit_buyout_price = record.commodity_unit_price,
            })
            sort(live_data.tiers[id], function(a, b) return a.commodity_unit_price < b.commodity_unit_price end)
            if id == output_id and (not live_data.output_unit or record.commodity_unit_price < live_data.output_unit) then
                live_data.output_unit = ceil(record.commodity_unit_price)
            end
        end
    elseif (record.buyout_price or 0) > 0 then
        live_data.auctions[id] = live_data.auctions[id] or {}
        tinsert(live_data.auctions[id], record)
        sort(live_data.auctions[id], function(a, b)
            if a.unit_buyout_price ~= b.unit_buyout_price then
                return a.unit_buyout_price < b.unit_buyout_price
            end
            return (a.buyout_price or 0) < (b.buyout_price or 0)
        end)
        if id == output_id then
            local unit = ceil(record.unit_buyout_price or record.buyout_price)
            if not live_data.output_unit or unit < live_data.output_unit then
                live_data.output_unit = unit
            end
        end
    end
end

function M.scan_selected_recipe(only_item_id)
    local sel = selected_recipe()
    if not sel or not sel.parts then return false end
    local parts = sel.parts
    local output_id = parts.output and parts.output.item_id
    local ids, seen = {}, {}
    local function push(id)
        if id and not seen[id] then
            seen[id] = true
            tinsert(ids, id)
        end
    end

    if only_item_id then
        push(only_item_id)
        live_data.tiers[only_item_id] = nil
        live_data.auctions[only_item_id] = nil
        live_data.loaded[only_item_id] = nil
        if only_item_id == output_id then live_data.output_unit = nil end
    else
        live_data = {scanning = true, tiers = {}, auctions = {}, loaded = {}, output_unit = nil}
        for _, part in ipairs(parts.reagents or empty) do
            push(part.item_id)
        end
        if output_id then push(output_id) end
    end

    if #ids == 0 then
        live_data.scanning = false
        rebuild_selected_plan()
        changed()
        return false
    end

    local keys = {}
    for _, id in ipairs(ids) do
        tinsert(keys, make_item_key(id))
    end

    local target_recipe_id = selected_recipe_id
    live_data.scanning = true
    scan_all_state = nil
    active_scan_kind = only_item_id and 'item' or 'recipe'
    rebuild_selected_plan()
    changed()

    scan.start{
        type = 'list',
        quiet = true,
        queries = {{item_keys = keys}},
        on_auction = function(record)
            if selected_recipe_id ~= target_recipe_id then return end
            record_live_auction(record, output_id)
        end,
        on_page_loaded = function(page)
            if selected_recipe_id ~= target_recipe_id then return end
            local done_id = ids[page]
            if done_id then live_data.loaded[done_id] = true end
            rebuild_selected_plan()
            changed()
        end,
        on_complete = function()
            if active_scan_kind == 'recipe' or active_scan_kind == 'item' then
                active_scan_kind = nil
            end
            if selected_recipe_id ~= target_recipe_id then return end
            for _, id in ipairs(ids) do live_data.loaded[id] = true end
            live_data.scanning = false
            recompute()
            changed()
        end,
        on_abort = function()
            if active_scan_kind == 'recipe' or active_scan_kind == 'item' then
                active_scan_kind = nil
            end
            if selected_recipe_id ~= target_recipe_id then return end
            live_data.scanning = false
            rebuild_selected_plan()
            changed()
        end,
    }
    return true
end

function M.select_recipe(recipe_id, no_scan)
    if not recipe_id then
        cancel_purchase()
        selected_recipe_id = nil
        selected_plan = nil
        live_data = {scanning = false, tiers = {}, auctions = {}, loaded = {}, output_unit = nil}
        changed()
        return
    end
    local changing = selected_recipe_id ~= recipe_id
    cancel_purchase()
    selected_recipe_id = recipe_id
    if changing then
        craft_count = 1
        status_message, status_color = nil, nil
        live_data = {scanning = false, tiers = {}, auctions = {}, loaded = {}, output_unit = nil}
    end
    rebuild_selected_plan()
    changed()
    if not no_scan then
        scan_selected_recipe()
    end
end

-- Scans live AH prices for all recipes in the current profession filter (skipping unlimited vendor
-- reagents whose vendor price is already known so the scan is fast).
function M.scan_all_prices()
    if scan_all_state then
        stop_scan()
        return false
    end
    local c = saved()
    local prof_filter = c.profession
    local ids, seen = {}, {}
    local function push(id, skip_vendor)
        if not id or seen[id] then return end
        if skip_vendor then
            local v, limited = info.merchant_buy_info(id)
            if v and not limited then return end
        end
        seen[id] = true
        tinsert(ids, id)
    end

    for prof_id, bucket in pairs(c.recipes) do
        if prof_filter == 'all' or prof_filter == prof_id then
            for _, parts in pairs(bucket.recipes or empty) do
                if parts and parts.output and #(parts.reagents or empty) > 0 then
                    push(parts.output.item_id, false)
                    for _, part in ipairs(parts.reagents) do
                        push(part.item_id, true)
                    end
                end
            end
        end
    end

    if #ids == 0 then
        status_message, status_color = 'Open a profession window once so aux can read your recipes.', aux.color.yellow
        changed()
        return false
    end

    local keys = {}
    for _, id in ipairs(ids) do
        tinsert(keys, make_item_key(id))
    end

    scan_all_state = {done = 0, total = #keys}
    active_scan_kind = 'all'
    changed()

    scan.start{
        type = 'list',
        quiet = true,
        queries = {{item_keys = keys}},
        on_page_loaded = function(page)
            if active_scan_kind ~= 'all' or not scan_all_state then return end
            scan_all_state.done = page
            recompute()
            changed()
        end,
        on_complete = function()
            if active_scan_kind == 'all' then active_scan_kind = nil end
            scan_all_state = nil
            recompute()
            changed()
        end,
        on_abort = function()
            if active_scan_kind == 'all' then active_scan_kind = nil end
            scan_all_state = nil
            recompute()
            changed()
        end,
    }
    return true
end

function M.stop_scan()
    if active_scan_kind then
        active_scan_kind = nil
        scan_all_state = nil
        live_data.scanning = false
        scan.abort()
        changed()
    end
end

function M.is_scanning_all() return scan_all_state ~= nil end
function M.scan_progress() return scan_all_state end
function M.is_scanning_recipe() return live_data.scanning == true end

------------------------------------------------------------------------
-- Direct Per-Component Purchasing (Right Pane)
------------------------------------------------------------------------

local function kill_purchase_listeners()
    for _, id in ipairs(purchase.listeners) do
        aux.kill_listener(id)
    end
    purchase.listeners = {}
end

local function listen_purchase(event, f)
    tinsert(purchase.listeners, aux.event_listener(event, f))
end

local function set_status(text, color)
    status_message, status_color = text, color or aux.color.label.enabled
end

function M.get_status()
    return status_message, status_color
end

function M.get_purchase_state()
    return purchase
end

function M.cancel_purchase(text, color)
    kill_purchase_listeners()
    if purchase.state == QUOTING or purchase.state == QUOTED then
        if C_AuctionHouse and C_AuctionHouse.CancelCommoditiesPurchase then
            C_AuctionHouse.CancelCommoditiesPurchase()
        end
    end
    purchase.state = IDLE
    purchase.item_id = nil
    purchase.quantity = nil
    purchase.estimate = nil
    purchase.quote_total = nil
    purchase.item_confirm = nil
    if text then
        set_status(text, color)
    end
end

local function consume_live_tiers(item_id, n)
    local tiers = live_data.tiers and live_data.tiers[item_id]
    if not tiers then return end
    local remaining = n
    local i = 1
    while remaining > 0 and tiers[i] do
        local tier = tiers[i]
        if tier.count <= remaining then
            remaining = remaining - tier.count
            tremove(tiers, i)
        else
            tier.count = tier.count - remaining
            remaining = 0
        end
    end
end

local function remove_live_auction(item_id, record)
    local auctions = live_data.auctions and live_data.auctions[item_id]
    if not auctions then return end
    for i = #auctions, 1, -1 do
        if auctions[i] == record or (record.auction_id and auctions[i].auction_id == record.auction_id) then
            tremove(auctions, i)
            return
        end
    end
end

local function find_plan_row(item_id)
    if not selected_plan or not item_id then return nil end
    for _, row in ipairs(selected_plan.rows) do
        if row.item_id == item_id then return row end
    end
    return nil
end

-- Purchases the needed quantity of one component directly from its row button (must be called
-- inside a hardware click for StartCommoditiesPurchase / place_bid).
function M.buy_component(item_id)
    local row = find_plan_row(item_id)
    if not row or row.need <= 0 then return false end
    if GetTime() < (purchase.hold_until or 0) then return false end

    -- Commodity purchase flow
    if row.is_commodity and row.ah_available > 0 then
        local qty = min(row.need, row.ah_available)
        local est_total, covered = search_tab.shopping_tier_cost(row.tiers, qty)
        if qty < 1 or covered < qty then return false end

        -- Second click when "Confirm before buying" is enabled
        if purchase.state == QUOTED and purchase.item_id == item_id and purchase.quantity == qty then
            if (purchase.quote_total or 0) > GetMoney() then
                cancel_purchase('Not enough money for ' .. plain_money(purchase.quote_total), aux.color.red)
                changed()
                return false
            end
            purchase.state = BUYING
            set_status('Buying ' .. qty .. ' × ' .. row.name .. '...', aux.color.label.enabled)
            changed()
            C_AuctionHouse.ConfirmCommoditiesPurchase(item_id, qty)
            return true
        end

        if purchase.state ~= IDLE then return false end
        if est_total > GetMoney() then
            set_status('Not enough money for ' .. qty .. ' × ' .. row.name .. ' (' .. plain_money(est_total) .. ')', aux.color.red)
            changed()
            return false
        end

        purchase.state = QUOTING
        purchase.item_id = item_id
        purchase.quantity = qty
        purchase.estimate = est_total
        purchase.quote_total = nil
        purchase.item_confirm = nil
        set_status('Asking auction house for price of ' .. qty .. ' × ' .. row.name .. '...', aux.color.label.enabled)

        listen_purchase('COMMODITY_PRICE_UPDATED', function(_, quote_total)
            if purchase.state ~= QUOTING and purchase.state ~= QUOTED then return end
            if quote_total > purchase.estimate then
                cancel_purchase('Price went up to ' .. plain_money(quote_total) .. ' — nothing bought. Refreshing...', aux.color.red)
                changed()
                scan_selected_recipe(item_id)
                return
            elseif quote_total > GetMoney() then
                cancel_purchase('Not enough money for ' .. plain_money(quote_total) .. ' — nothing bought.', aux.color.red)
                changed()
                return
            end
            purchase.quote_total = quote_total
            if confirm_wanted() then
                purchase.state = QUOTED
                set_status('Server price: ' .. plain_money(quote_total) .. ' for ' .. qty .. ' × ' .. row.name .. ' — click Confirm to buy', aux.color.green)
                changed()
                return
            end
            purchase.state = BUYING
            set_status('Buying ' .. qty .. ' × ' .. row.name .. '...', aux.color.label.enabled)
            changed()
            C_AuctionHouse.ConfirmCommoditiesPurchase(item_id, qty)
        end)
        listen_purchase('COMMODITY_PRICE_UNAVAILABLE', function()
            cancel_purchase('That price is no longer available — refreshing...', aux.color.red)
            changed()
            scan_selected_recipe(item_id)
        end)
        listen_purchase('COMMODITY_PURCHASE_FAILED', function()
            cancel_purchase('Purchase failed — nothing was bought.', aux.color.red)
            changed()
        end)
        listen_purchase('AUCTION_HOUSE_SHOW_ERROR', function()
            if purchase.state ~= IDLE then
                cancel_purchase('The auction house refused the purchase.', aux.color.red)
                changed()
            end
        end)
        listen_purchase('AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED', function()
            if purchase.state == QUOTING then
                cancel_purchase('The auction house was busy — press Buy again.', aux.color.red)
                changed()
            end
        end)
        listen_purchase('COMMODITY_PURCHASE_SUCCEEDED', function()
            if purchase.state ~= BUYING then return end
            local paid = purchase.quote_total or purchase.estimate or 0
            local bought_qty = purchase.quantity or qty
            kill_purchase_listeners()
            purchase.state = IDLE
            purchase.item_id = nil
            purchase.quantity = nil
            purchase.estimate = nil
            purchase.quote_total = nil
            purchase.hold_until = GetTime() + HOLD_SECONDS
            consume_live_tiers(item_id, bought_qty)
            bought_now[item_id] = (bought_now[item_id] or 0) + bought_qty
            require('aux.core.ledger').record_ah_buy(item_id .. ':0', bought_qty, paid)
            set_status('Bought ' .. bought_qty .. ' × ' .. row.name .. ' for ' .. plain_money(paid) .. ' — on the way to your mailbox', aux.color.green)
            rebuild_selected_plan()
            changed()
        end)

        changed()
        C_AuctionHouse.StartCommoditiesPurchase(item_id, qty)
        return true
    end

    -- Non-commodity item purchase flow (buys cheapest auction; repeat clicks if multiple needed)
    if #(row.auctions or empty) > 0 then
        if purchase.state ~= IDLE or aux.bid_in_progress() then return false end
        local record = row.auctions[1]
        if not record or (record.buyout_price or 0) <= 0 then return false end
        if record.buyout_price > GetMoney() then
            set_status('Not enough money for ' .. row.name .. ' (' .. plain_money(record.buyout_price) .. ')', aux.color.red)
            changed()
            return false
        end
        if confirm_wanted() then
            local ic = purchase.item_confirm
            if not (ic and ic.item_id == item_id and ic.auction_id == record.auction_id and ic.price == record.buyout_price) then
                purchase.item_confirm = {item_id = item_id, auction_id = record.auction_id, price = record.buyout_price}
                set_status('Click Confirm to buy ' .. (record.count or 1) .. ' × ' .. row.name .. ' for ' .. plain_money(record.buyout_price), aux.color.green)
                changed()
                return true
            end
            purchase.item_confirm = nil
        end
        purchase.state = BUYING
        purchase.item_id = item_id
        set_status('Buying ' .. (record.count or 1) .. ' × ' .. row.name .. '...', aux.color.label.enabled)
        changed()
        local qty = max(1, record.count or 1)
        aux.place_bid(record.auction_id, record.buyout_price, function()
            purchase.state = IDLE
            purchase.item_id = nil
            purchase.hold_until = GetTime() + HOLD_SECONDS
            remove_live_auction(item_id, record)
            bought_now[item_id] = (bought_now[item_id] or 0) + qty
            set_status('Bought ' .. qty .. ' × ' .. row.name .. ' for ' .. plain_money(record.buyout_price) .. ' — on the way to your mailbox', aux.color.green)
            rebuild_selected_plan()
            changed()
        end, function()
            purchase.state = IDLE
            purchase.item_id = nil
            set_status('Could not buy ' .. row.name .. ' — refreshing listings...', aux.color.red)
            changed()
            scan_selected_recipe(item_id)
        end, {item_key = record.price_key or record.item_key, quantity = qty})
        return true
    end

    return false
end

-- Helper for tests / manual reset
function M.reset_bought()
    aux.wipe(bought_now)
end

------------------------------------------------------------------------
-- Tab Lifecycle & Events
------------------------------------------------------------------------

function tab.OPEN()
    frame:Show()
    scan_open_profession()
    recompute()
    changed()
end

function tab.CLOSE()
    cancel_purchase()
    stop_scan()
    frame:Hide()
end

function aux.event.AUX_LOADED()
    aux.event_listener('TRADE_SKILL_SHOW', function() scan_open_profession() end)
    aux.event_listener('TRADE_SKILL_DATA_SOURCE_CHANGED', function() scan_open_profession() end)
    aux.event_listener('TRADE_SKILL_LIST_UPDATE', function() scan_open_profession() end)
    aux.event_listener('NEW_RECIPE_LEARNED', function(recipe_id) on_new_recipe_learned(recipe_id) end)
    aux.event_listener('BAG_UPDATE_DELAYED', function()
        if frame and frame:IsShown() and selected_recipe_id then
            rebuild_selected_plan()
            changed()
        end
    end)
    aux.event_listener('GET_ITEM_INFO_RECEIVED', function(item_id, success)
        if item_id and pending_item_ids[item_id] and success ~= false then
            pending_item_ids[item_id] = nil
            if frame and frame:IsShown() then
                recompute()
                changed()
            end
        end
    end)
    aux.event_listener('AUCTION_HOUSE_CLOSED', function()
        cancel_purchase()
        aux.wipe(bought_now)
        live_data = {scanning = false, tiers = {}, auctions = {}, loaded = {}, output_unit = nil}
        selected_plan = nil
    end)
    scan.on_full_scan_end(function()
        recompute()
        if frame and frame:IsShown() then
            changed()
        end
    end)
end
