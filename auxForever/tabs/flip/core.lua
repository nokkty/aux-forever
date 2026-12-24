select(2, ...) 'aux.tabs.flip'

local aux = require 'aux'
local info = require 'aux.util.info'
local money = require 'aux.util.money'
local scan = require 'aux.core.scan'
local search_tab = require 'aux.tabs.search'

-- auxForever: the Flip tab (beside Crafting). Scans the auction house for items listed below
-- their vendor sell price by at least the player's chosen profit margin, lists every qualifying
-- item with total quantity, AH cost, vendor payout, profit and margin %, shows total potential
-- earnings across all listed flips, and lets the player buy them directly row-by-row or via
-- Buy Next without leaving the tab.

local tab = aux.tab 'Flip'

local HOLD_SECONDS = .25
local IDLE, QUOTING, QUOTED, BUYING = aux.enum(4)
M.PURCHASE_IDLE, M.PURCHASE_QUOTING, M.PURCHASE_QUOTED, M.PURCHASE_BUYING = IDLE, QUOTING, QUOTED, BUYING

local scanned_items = {}   -- list of raw opened candidate items {key, item_id, item_key, name, display_name, texture, quality, vendor, is_commodity, tiers, auctions}
local flips = {}           -- filtered & evaluated flip rows meeting current min_margin & min_profit
local totals = {items = 0, units = 0, cost = 0, vendor = 0, profit = 0}
local session = {units = 0, cost = 0, profit = 0}
local sort_by = 'profit'
local sort_desc = true

local scan_state = nil     -- nil | {phase = 'browse'|'check', done = n, total = m, browsed = k}
local scanned_margin = nil -- lowest margin scanned in the last full browse
local last_scan_time = nil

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

local function min_margin()
    return max(0, tonumber(aux.account_data and aux.account_data.flip_margin) or 5)
end

local function min_profit()
    return max(1, floor(tonumber(aux.account_data and aux.account_data.flip_min_profit) or 100))
end

M.get_min_margin = min_margin
M.get_min_profit = min_profit

-- Profit margin (%) on cost: (vendor - unit_price) / unit_price * 100
function M.unit_margin(unit_price, vendor_price)
    if not unit_price or unit_price <= 0 or not vendor_price or vendor_price <= unit_price then
        return 0
    end
    return (vendor_price - unit_price) / unit_price * 100
end

-- Whether a single unit at unit_price qualifies as a vendor flip under margin_pct
function M.qualifies_unit(unit_price, vendor_price, margin_pct)
    if not unit_price or unit_price <= 0 or not vendor_price or vendor_price <= unit_price then
        return false
    end
    local m = margin_pct or min_margin()
    if m <= 0 then
        return true
    end
    return ((vendor_price - unit_price) / unit_price * 100) + 1e-9 >= m
end

-- Vendor sell price and basic metadata for an item_id (live GetItemInfo or aux item cache).
local function item_vendor_info(item_id)
    local name, _, quality, _, _, _, _, _, _, texture, sell_price = GetItemInfo(item_id)
    if name then
        return name, quality or 1, texture, sell_price or 0
    end
    info.request_item(item_id)
    local cached = info.item_info(item_id)
    if cached then
        return cached.name, cached.quality or 1, cached.texture, cached.sell_price or 0
    end
    return nil
end

------------------------------------------------------------------------
-- Evaluation & Filtering
------------------------------------------------------------------------

-- Pure evaluation of one scanned item's live tiers/auctions under margin_pct and min_prof.
-- Returns a flip entry table when qualifying units exist and total profit >= min_prof, else nil.
function M.evaluate_item(item, margin_pct, min_prof)
    local vendor = item and item.vendor or 0
    if vendor <= 0 then return nil end
    margin_pct = margin_pct ~= nil and margin_pct or min_margin()
    min_prof = min_prof ~= nil and min_prof or min_profit()

    local buy_qty, buy_cost = 0, 0
    local min_unit, max_unit
    local qual_tiers, qual_auctions = {}, {}

    if item.is_commodity then
        for _, tier in ipairs(item.tiers or empty) do
            local count = tier.count or 0
            local unit = ceil(tier.commodity_unit_price or tier.unit_buyout_price or 0)
            if count > 0 and qualifies_unit(unit, vendor, margin_pct) then
                buy_qty = buy_qty + count
                buy_cost = buy_cost + count * unit
                if not min_unit or unit < min_unit then min_unit = unit end
                if not max_unit or unit > max_unit then max_unit = unit end
                tinsert(qual_tiers, tier)
            end
        end
    else
        for _, record in ipairs(item.auctions or empty) do
            local count = max(1, record.count or 1)
            local buyout = record.buyout_price or 0
            local unit = ceil(record.unit_buyout_price or (buyout / count))
            if buyout > 0 and qualifies_unit(unit, vendor, margin_pct) then
                buy_qty = buy_qty + count
                buy_cost = buy_cost + buyout
                if not min_unit or unit < min_unit then min_unit = unit end
                if not max_unit or unit > max_unit then max_unit = unit end
                tinsert(qual_auctions, record)
            end
        end
    end

    if buy_qty <= 0 then return nil end
    local vendor_total = buy_qty * vendor
    local total_profit = vendor_total - buy_cost
    if total_profit <= 0 or total_profit < min_prof then return nil end

    local margin = buy_cost > 0 and (total_profit / buy_cost * 100) or 0
    local next_cost = item.is_commodity and buy_cost or (qual_auctions[1] and qual_auctions[1].buyout_price or buy_cost)
    local next_qty = item.is_commodity and buy_qty or max(1, qual_auctions[1] and qual_auctions[1].count or 1)
    local next_profit = next_qty * vendor - next_cost

    return {
        key = item.key,
        item_id = item.item_id,
        item_key = item.item_key,
        name = item.name or ('item ' .. tostring(item.item_id)),
        display_name = item.display_name or item.name or ('item ' .. tostring(item.item_id)),
        texture = item.texture,
        quality = item.quality or 1,
        vendor = vendor,
        is_commodity = item.is_commodity and true or false,
        buy_qty = buy_qty,
        buy_cost = buy_cost,
        vendor_total = vendor_total,
        total_profit = total_profit,
        margin = margin,
        min_unit = min_unit,
        max_unit = max_unit,
        qual_tiers = qual_tiers,
        qual_auctions = qual_auctions,
        listing_count = item.is_commodity and #qual_tiers or #qual_auctions,
        next_cost = next_cost,
        next_qty = next_qty,
        next_profit = next_profit,
        source = item,
    }
end

local function sort_flips(list)
    sort(list, function(a, b)
        local va, vb
        if sort_by == 'name' then
            va, vb = strlower(a.name or ''), strlower(b.name or '')
        elseif sort_by == 'qty' then
            va, vb = a.buy_qty or 0, b.buy_qty or 0
        elseif sort_by == 'cost' then
            va, vb = a.buy_cost or 0, b.buy_cost or 0
        elseif sort_by == 'vendor' then
            va, vb = a.vendor_total or 0, b.vendor_total or 0
        elseif sort_by == 'margin' then
            va, vb = a.margin or 0, b.margin or 0
        else
            va, vb = a.total_profit or 0, b.total_profit or 0
        end
        if va ~= vb then
            if sort_desc then return va > vb else return va < vb end
        end
        return (a.name or '') < (b.name or '')
    end)
end

function M.recompute()
    local m, mp = min_margin(), min_profit()
    local list = {}
    local t_units, t_cost, t_vendor, t_profit = 0, 0, 0, 0
    for _, item in ipairs(scanned_items) do
        local entry = evaluate_item(item, m, mp)
        if entry then
            tinsert(list, entry)
            t_units = t_units + entry.buy_qty
            t_cost = t_cost + entry.buy_cost
            t_vendor = t_vendor + entry.vendor_total
            t_profit = t_profit + entry.total_profit
        end
    end
    sort_flips(list)
    flips = list
    totals = {
        items = #list,
        units = t_units,
        cost = t_cost,
        vendor = t_vendor,
        profit = t_profit,
    }
    return list, totals
end

function M.flip_list() return flips end
function M.flip_totals() return totals end
function M.session_totals() return session end
function M.get_sort() return sort_by, sort_desc end
function M.is_scanning() return scan_state ~= nil end
function M.get_scan_state() return scan_state end
function M.needs_rescan_for_margin() return scanned_margin ~= nil and min_margin() < scanned_margin end

function M.set_sort(col)
    if sort_by == col then
        sort_desc = not sort_desc
    else
        sort_by = col
        sort_desc = (col ~= 'name')
    end
    sort_flips(flips)
    changed()
end

function M.set_min_margin(pct)
    local v = max(0, min(999, floor((tonumber(pct) or 0) * 10 + .5) / 10))
    if aux.account_data.flip_margin == v then return end
    aux.account_data.flip_margin = v
    cancel_purchase()
    recompute()
    changed()
end

function M.set_min_profit(copper)
    local v = max(1, floor(tonumber(copper) or 1))
    if aux.account_data.flip_min_profit == v then return end
    aux.account_data.flip_min_profit = v
    cancel_purchase()
    recompute()
    changed()
end

------------------------------------------------------------------------
-- Live AH Scanning (Browse all items -> Open below-vendor candidates)
------------------------------------------------------------------------

local function find_scanned_item(key)
    for i, item in ipairs(scanned_items) do
        if item.key == key then return item, i end
    end
    return nil
end

local function store_opened_item(item_key, key, records, vendor, name, quality, texture)
    local is_commodity = false
    local tiers, auctions = {}, {}
    for _, record in ipairs(records or empty) do
        if not record.own and not info.is_player(record.owner) and (record.buyout_price or 0) > 0 then
            if record.commodity then
                is_commodity = true
                tinsert(tiers, {
                    item_id = record.item_id,
                    count = record.count,
                    commodity_unit_price = record.commodity_unit_price,
                    unit_buyout_price = record.commodity_unit_price,
                })
            else
                tinsert(auctions, record)
            end
        end
    end
    sort(tiers, function(a, b) return a.commodity_unit_price < b.commodity_unit_price end)
    sort(auctions, function(a, b)
        if a.unit_buyout_price ~= b.unit_buyout_price then
            return a.unit_buyout_price < b.unit_buyout_price
        end
        return (a.buyout_price or 0) < (b.buyout_price or 0)
    end)

    local display = info.display_name(item_key.itemID, true) or name or ('item ' .. item_key.itemID)
    if (item_key.itemSuffix or 0) ~= 0 then
        local first = auctions[1]
        if first and first.name and first.name ~= '' then
            name = first.name
            local _, _, _, hex = GetItemQualityColor(quality or 1)
            display = hex and ('|c' .. hex .. name .. FONT_COLOR_CODE_CLOSE) or name
        end
    end

    local entry = {
        key = key,
        item_id = item_key.itemID,
        item_key = item_key,
        name = name or ('item ' .. item_key.itemID),
        display_name = display,
        texture = texture,
        quality = quality or 1,
        vendor = vendor,
        is_commodity = is_commodity,
        tiers = tiers,
        auctions = auctions,
    }
    local _, idx = find_scanned_item(key)
    if idx then
        scanned_items[idx] = entry
    else
        tinsert(scanned_items, entry)
    end
end

local function inspect_browse_results(results, margin_at_scan)
    local candidates, uncached = {}, {}
    for i, result in ipairs(results or empty) do
        local price = result.minPrice or 0
        if (result.totalQuantity or 0) > 0 and price > 0 and result.itemKey then
            local id = result.itemKey.itemID
            local name, quality, texture, vendor = item_vendor_info(id)
            if not name then
                tinsert(uncached, result)
            elseif vendor > 0 and qualifies_unit(price, vendor, margin_at_scan) then
                tinsert(candidates, {
                    item_key = result.itemKey,
                    key = scan.item_key_string(result.itemKey),
                    vendor = vendor,
                    name = name,
                    quality = quality,
                    texture = texture,
                })
            end
        end
        aux.coro_slice(i, 200)
    end

    -- Wait briefly for any uncached item info to load so vendor prices are not missed.
    if #uncached > 0 then
        local t0 = GetTime()
        while #uncached > 0 and GetTime() - t0 < 2 do
            aux.coro_wait()
            for i = #uncached, 1, -1 do
                local result = uncached[i]
                local id = result.itemKey.itemID
                local name, quality, texture, vendor = item_vendor_info(id)
                if name then
                    tremove(uncached, i)
                    local price = result.minPrice or 0
                    if vendor > 0 and qualifies_unit(price, vendor, margin_at_scan) then
                        tinsert(candidates, {
                            item_key = result.itemKey,
                            key = scan.item_key_string(result.itemKey),
                            vendor = vendor,
                            name = name,
                            quality = quality,
                            texture = texture,
                        })
                    end
                end
            end
        end
    end

    scan_state = {phase = 'check', done = 0, total = #candidates, browsed = #(results or empty)}
    changed()

    for i, cand in ipairs(candidates) do
        if scan.is_throttled() then break end
        local records = scan.read_item(cand.item_key)
        if records then
            store_opened_item(cand.item_key, cand.key, records, cand.vendor, cand.name, cand.quality, cand.texture)
            recompute()
        end
        scan_state.done = i
        changed()
    end
end

function M.start_scan()
    if scan_state then
        stop_scan()
        return false
    end
    cancel_purchase()
    scanned_items = {}
    flips = {}
    totals = {items = 0, units = 0, cost = 0, vendor = 0, profit = 0}
    local margin_at_scan = min_margin()
    scanned_margin = margin_at_scan
    scan_state = {phase = 'browse', done = 0, total = 0, browsed = 0}
    status_message, status_color = nil, nil
    changed()

    scan.start{
        type = 'list',
        quiet = true,
        queries = {{blizzard_query = {quality = 0}}},
        on_item_list = function(results)
            inspect_browse_results(results, margin_at_scan)
        end,
        on_complete = function()
            scan_state = nil
            last_scan_time = time()
            recompute()
            changed()
        end,
        on_abort = function()
            scan_state = nil
            recompute()
            changed()
        end,
    }
    return true
end

function M.stop_scan()
    if scan_state then
        scan_state = nil
        scan.abort()
        recompute()
        changed()
    end
end

-- Re-reads a single flip item's live listings (e.g., after a price jump).
function M.refresh_item(key)
    local item = find_scanned_item(key)
    if not item or not item.item_key then return false end
    local refreshed = {}
    scan.start{
        type = 'list',
        quiet = true,
        queries = {{item_keys = {item.item_key}}},
        on_auction = function(record)
            tinsert(refreshed, record)
        end,
        on_complete = function()
            store_opened_item(item.item_key, item.key, refreshed, item.vendor, item.name, item.quality, item.texture)
            recompute()
            changed()
        end,
        on_abort = function()
            recompute()
            changed()
        end,
    }
    return true
end

------------------------------------------------------------------------
-- Direct Buying (Per-Row Buy & Buy Next)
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

function M.get_status() return status_message, status_color end
function M.get_purchase_state() return purchase end

function M.cancel_purchase(text, color)
    kill_purchase_listeners()
    if purchase.state == QUOTING or purchase.state == QUOTED then
        if C_AuctionHouse and C_AuctionHouse.CancelCommoditiesPurchase then
            C_AuctionHouse.CancelCommoditiesPurchase()
        end
    end
    purchase.state = IDLE
    purchase.key = nil
    purchase.item_id = nil
    purchase.quantity = nil
    purchase.estimate = nil
    purchase.quote_total = nil
    purchase.item_confirm = nil
    if text then
        set_status(text, color)
    end
end

local function consume_tiers(tiers, n)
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

local function remove_auction(auctions, record)
    for i = #auctions, 1, -1 do
        if auctions[i] == record or (record.auction_id and auctions[i].auction_id == record.auction_id) then
            tremove(auctions, i)
            return
        end
    end
end

local function find_flip(key)
    for _, entry in ipairs(flips) do
        if entry.key == key then return entry end
    end
    return nil
end

-- Buys all qualifying units of a commodity flip in one click, or the cheapest qualifying auction
-- of a non-commodity flip. Must be invoked inside a hardware click.
function M.buy_flip(key)
    local entry = find_flip(key)
    if not entry or entry.buy_qty <= 0 then return false end
    if GetTime() < (purchase.hold_until or 0) then return false end

    if entry.is_commodity then
        local qty = entry.buy_qty
        local est_total, covered = search_tab.shopping_tier_cost(entry.qual_tiers, qty)
        if qty < 1 or covered < qty then return false end

        if purchase.state == QUOTED and purchase.key == key and purchase.quantity == qty then
            if (purchase.quote_total or 0) > GetMoney() then
                cancel_purchase('Not enough money for ' .. plain_money(purchase.quote_total), aux.color.red)
                changed()
                return false
            end
            purchase.state = BUYING
            set_status('Buying ' .. qty .. ' × ' .. entry.name .. '...', aux.color.label.enabled)
            changed()
            C_AuctionHouse.ConfirmCommoditiesPurchase(entry.item_id, qty)
            return true
        end

        if purchase.state ~= IDLE then return false end
        if est_total > GetMoney() then
            set_status('Not enough money for ' .. qty .. ' × ' .. entry.name .. ' (' .. plain_money(est_total) .. ')', aux.color.red)
            changed()
            return false
        end

        purchase.state = QUOTING
        purchase.key = key
        purchase.item_id = entry.item_id
        purchase.quantity = qty
        purchase.estimate = est_total
        purchase.quote_total = nil
        purchase.item_confirm = nil
        set_status('Asking auction house for price of ' .. qty .. ' × ' .. entry.name .. '...', aux.color.label.enabled)

        listen_purchase('COMMODITY_PRICE_UPDATED', function(_, quote_total)
            if purchase.state ~= QUOTING and purchase.state ~= QUOTED then return end
            -- Protect both the shown cost and the vendor flip profit margin
            local max_allowed = min(purchase.estimate, entry.vendor * qty - 1)
            if quote_total > max_allowed then
                cancel_purchase('Price went up to ' .. plain_money(quote_total) .. ' — nothing bought. Refreshing...', aux.color.red)
                changed()
                refresh_item(key)
                return
            elseif quote_total > GetMoney() then
                cancel_purchase('Not enough money for ' .. plain_money(quote_total) .. ' — nothing bought.', aux.color.red)
                changed()
                return
            end
            purchase.quote_total = quote_total
            if confirm_wanted() then
                purchase.state = QUOTED
                set_status('Server price: ' .. plain_money(quote_total) .. ' for ' .. qty .. ' × ' .. entry.name .. ' — click Confirm to buy', aux.color.green)
                changed()
                return
            end
            purchase.state = BUYING
            set_status('Buying ' .. qty .. ' × ' .. entry.name .. '...', aux.color.label.enabled)
            changed()
            C_AuctionHouse.ConfirmCommoditiesPurchase(entry.item_id, qty)
        end)
        listen_purchase('COMMODITY_PRICE_UNAVAILABLE', function()
            cancel_purchase('That price is no longer available — refreshing...', aux.color.red)
            changed()
            refresh_item(key)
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
            local earned = bought_qty * entry.vendor - paid
            kill_purchase_listeners()
            purchase.state = IDLE
            purchase.key = nil
            purchase.item_id = nil
            purchase.quantity = nil
            purchase.estimate = nil
            purchase.quote_total = nil
            purchase.hold_until = GetTime() + HOLD_SECONDS
            consume_tiers(entry.source.tiers, bought_qty)
            session.units = session.units + bought_qty
            session.cost = session.cost + paid
            session.profit = session.profit + earned
            require('aux.core.ledger').record_ah_buy(entry.item_id .. ':0', bought_qty, paid)
            set_status('Bought ' .. bought_qty .. ' × ' .. entry.name .. ' for ' .. plain_money(paid)
                .. ' (vendor profit ' .. plain_money(earned, aux.color.green) .. ')', aux.color.green)
            recompute()
            changed()
        end)

        changed()
        C_AuctionHouse.StartCommoditiesPurchase(entry.item_id, qty)
        return true
    end

    -- Non-commodity item purchase
    local record = entry.qual_auctions[1]
    if not record or (record.buyout_price or 0) <= 0 then return false end
    if purchase.state ~= IDLE or aux.bid_in_progress() then return false end
    if record.buyout_price > GetMoney() then
        set_status('Not enough money for ' .. entry.name .. ' (' .. plain_money(record.buyout_price) .. ')', aux.color.red)
        changed()
        return false
    end
    if confirm_wanted() then
        local ic = purchase.item_confirm
        if not (ic and ic.key == key and ic.auction_id == record.auction_id and ic.price == record.buyout_price) then
            purchase.item_confirm = {key = key, auction_id = record.auction_id, price = record.buyout_price}
            set_status('Click Confirm to buy ' .. entry.name .. ' for ' .. plain_money(record.buyout_price), aux.color.green)
            changed()
            return true
        end
        purchase.item_confirm = nil
    end

    local qty = max(1, record.count or 1)
    local paid = record.buyout_price
    local earned = qty * entry.vendor - paid
    purchase.state = BUYING
    purchase.key = key
    purchase.item_id = entry.item_id
    set_status('Buying ' .. qty .. ' × ' .. entry.name .. '...', aux.color.label.enabled)
    changed()
    aux.place_bid(record.auction_id, paid, function()
        purchase.state = IDLE
        purchase.key = nil
        purchase.item_id = nil
        purchase.hold_until = GetTime() + HOLD_SECONDS
        remove_auction(entry.source.auctions, record)
        session.units = session.units + qty
        session.cost = session.cost + paid
        session.profit = session.profit + earned
        set_status('Bought ' .. qty .. ' × ' .. entry.name .. ' for ' .. plain_money(paid)
            .. ' (vendor profit ' .. plain_money(earned, aux.color.green) .. ')', aux.color.green)
        recompute()
        changed()
    end, function()
        purchase.state = IDLE
        purchase.key = nil
        purchase.item_id = nil
        set_status('Could not buy ' .. entry.name .. ' — refreshing listings...', aux.color.red)
        changed()
        refresh_item(key)
    end, {item_key = record.price_key or record.item_key, quantity = qty})
    return true
end

-- Buys the top affordable flip in the list (allows sweeping all flips with repeated clicks).
function M.next_buyable_flip()
    local money_now = GetMoney()
    for _, entry in ipairs(flips) do
        if entry.buy_qty > 0 and (entry.next_cost or 0) <= money_now then
            return entry
        end
    end
    return flips[1]
end

function M.buy_next()
    local entry = next_buyable_flip()
    if not entry then return false end
    return buy_flip(entry.key)
end

-- Test helper
function M.reset_state()
    cancel_purchase()
    scanned_items = {}
    flips = {}
    totals = {items = 0, units = 0, cost = 0, vendor = 0, profit = 0}
    session = {units = 0, cost = 0, profit = 0}
    scanned_margin = nil
    last_scan_time = nil
    status_message, status_color = nil, nil
end

------------------------------------------------------------------------
-- Tab Lifecycle & Events
------------------------------------------------------------------------

function tab.OPEN()
    frame:Show()
    recompute()
    changed()
end

function tab.CLOSE()
    cancel_purchase()
    stop_scan()
    frame:Hide()
end

function aux.event.AUX_LOADED()
    aux.event_listener('AUCTION_HOUSE_CLOSED', function()
        cancel_purchase()
        stop_scan()
        session = {units = 0, cost = 0, profit = 0}
    end)
end
