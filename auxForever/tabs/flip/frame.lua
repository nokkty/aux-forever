select(2, ...) 'aux.tabs.flip'

local aux = require 'aux'
local gui = require 'aux.gui'
local money = require 'aux.util.money'
local search_tab = require 'aux.tabs.search'

-- auxForever: the Flip tab UI. Top bar holds Scan/Stop, Min margin %, Min profit, and Buy Next;
-- summary banner shows total AH cost, vendor payout, and total profit across all listed flips;
-- scrollable table lists every qualifying item with its own per-row Buy button.

local ROW_HEIGHT = 30
local HEAD_HEIGHT = 24
local BANNER_HEIGHT = 32
local FOOTER_HEIGHT = 28

local ACTION_W = 116
local MARGIN_W = 74
local PROFIT_W = 112
local VENDOR_W = 104
local COST_W   = 104
local QTY_W    = 58

local function plain_money(amount, color)
    return money.to_string(amount, true, nil, color)
end

M.frame = CreateFrame('Frame', nil, aux.frame)
frame:SetAllPoints(aux.frame.body)
frame:Hide()

------------------------------------------------------------------------
-- Top Controls Bar (above aux.frame.content)
------------------------------------------------------------------------
M.scan_button = gui.button(frame, gui.font_size.medium)
scan_button:SetSize(96, 24)
scan_button:SetPoint('BOTTOMLEFT', aux.frame.content, 'TOPLEFT', 2, 8)
scan_button:SetText('Scan')
gui.set_primary(scan_button)
scan_button:SetScript('OnClick', function() start_scan() end)

local margin_label = gui.label(frame, gui.font_size.small)
margin_label:SetPoint('LEFT', scan_button, 'RIGHT', 14, 0)
margin_label:SetText('Min margin')
gui.text_color(margin_label, aux.color.label.enabled)

M.margin_input = gui.editbox(frame)
gui.set_size(margin_input, 48, 24)
margin_input:SetPoint('LEFT', margin_label, 'RIGHT', 6, 0)
margin_input:SetAlignment('RIGHT')
margin_input.formatter = function(text)
    local v = tonumber(text)
    return v and (format('%g%%', v)) or text
end
margin_input.enter = function(self)
    local v = tonumber(gsub(self:GetText() or '', '%%', ''))
    if v and v >= 0 then
        set_min_margin(v)
    end
    self:ClearFocus()
end
margin_input.focus_loss = function(self)
    local v = tonumber(gsub(self:GetText() or '', '%%', ''))
    if v and v >= 0 then
        set_min_margin(v)
    else
        self:SetText(format('%g', get_min_margin()))
    end
end

local profit_label = gui.label(frame, gui.font_size.small)
profit_label:SetPoint('LEFT', margin_input, 'RIGHT', 14, 0)
profit_label:SetText('Min profit')
gui.text_color(profit_label, aux.color.label.enabled)

M.profit_input = gui.editbox(frame)
gui.set_size(profit_input, 76, 24)
profit_input:SetPoint('LEFT', profit_label, 'RIGHT', 6, 0)
profit_input:SetAlignment('RIGHT')
profit_input.formatter = function(text)
    local v = money.from_string(text)
    return v and money.to_string(v, true, nil, aux.color.text.enabled) or text
end
profit_input.enter = function(self)
    local v = money.from_string(self:GetText())
    if v and v >= 0 then
        set_min_profit(max(1, v))
    end
    self:ClearFocus()
end
profit_input.focus_loss = function(self)
    local v = money.from_string(self:GetText())
    if v and v >= 0 then
        set_min_profit(max(1, v))
    else
        self:SetText(money.to_string(get_min_profit(), nil, true, nil, true))
    end
end

M.buy_next_button = gui.button(frame, gui.font_size.medium)
buy_next_button:SetSize(156, 24)
buy_next_button:SetPoint('BOTTOMRIGHT', aux.frame.content, 'TOPRIGHT', -2, 8)
buy_next_button:SetText('Buy Next')
buy_next_button:SetScript('OnClick', function() buy_next() end)

local top_status = gui.label(frame, gui.font_size.small)
top_status:SetPoint('RIGHT', buy_next_button, 'LEFT', -12, 0)
top_status:SetPoint('LEFT', profit_input, 'RIGHT', 12, 0)
top_status:SetJustifyH('RIGHT')
gui.text_color(top_status, aux.color.label.enabled)

------------------------------------------------------------------------
-- Main Content Panel: Earnings Banner + Table + Footer
------------------------------------------------------------------------
local panel = gui.panel(frame)
panel:SetPoint('TOPLEFT', aux.frame.content, 'TOPLEFT', 0, 0)
panel:SetPoint('BOTTOMRIGHT', aux.frame.content, 'BOTTOMRIGHT', 0, 0)
M.panel = panel

-- Summary earnings banner
local banner = CreateFrame('Frame', nil, panel, 'BackdropTemplate')
banner:SetPoint('TOPLEFT', panel, 'TOPLEFT', 4, -4)
banner:SetPoint('TOPRIGHT', panel, 'TOPRIGHT', -4, -4)
banner:SetHeight(BANNER_HEIGHT)
gui.set_frame_style(banner, aux.color.content.background, aux.color.content.border)

local banner_left = gui.label(banner, gui.font_size.medium)
banner_left:SetPoint('LEFT', banner, 'LEFT', 10, 0)
banner_left:SetJustifyH('LEFT')
M.banner_left = banner_left

local banner_right = gui.label(banner, gui.font_size.small)
banner_right:SetPoint('RIGHT', banner, 'RIGHT', -10, 0)
banner_right:SetJustifyH('RIGHT')
M.banner_right = banner_right

-- Column header bar
local header = CreateFrame('Frame', nil, panel)
header:SetPoint('TOPLEFT', banner, 'BOTTOMLEFT', -2, -4)
header:SetPoint('TOPRIGHT', banner, 'BOTTOMRIGHT', 2, -4)
header:SetHeight(HEAD_HEIGHT)
gui.set_frame_style(header, aux.color.header.background, aux.color.window.border, 0, 0, 1, 0, 0)
gui.add_sheen(header, .26)

local function make_head_col(text, align, sort_key)
    local btn = CreateFrame('Button', nil, header)
    local fs = btn:CreateFontString(nil, 'OVERLAY')
    fs:SetAllPoints()
    fs:SetFont(gui.font, 12)
    fs:SetJustifyH(align or 'LEFT')
    fs:SetText(text)
    gui.text_color(fs, aux.color.header.text)
    btn.text = fs
    btn._label = text
    btn._sort_key = sort_key
    if sort_key then
        btn:SetScript('OnClick', function() set_sort(sort_key) end)
    end
    return btn
end

local col_act    = make_head_col('Action', 'CENTER', nil)
local col_margin = make_head_col('Margin', 'RIGHT', 'margin')
local col_profit = make_head_col('Profit', 'RIGHT', 'profit')
local col_vendor = make_head_col('Vendor', 'RIGHT', 'vendor')
local col_cost   = make_head_col('AH Cost', 'RIGHT', 'cost')
local col_qty    = make_head_col('Qty', 'RIGHT', 'qty')
local col_name   = make_head_col('Item', 'LEFT', 'name')

local head_cols = {col_name, col_qty, col_cost, col_vendor, col_profit, col_margin, col_act}

col_act:SetPoint('TOPRIGHT', header, 'TOPRIGHT', -6, 0)
col_act:SetPoint('BOTTOMRIGHT', header, 'BOTTOMRIGHT', -6, 0)
col_act:SetWidth(ACTION_W)

col_margin:SetPoint('TOPRIGHT', col_act, 'TOPLEFT', -8, 0)
col_margin:SetPoint('BOTTOMRIGHT', col_act, 'BOTTOMLEFT', -8, 0)
col_margin:SetWidth(MARGIN_W)

col_profit:SetPoint('TOPRIGHT', col_margin, 'TOPLEFT', -8, 0)
col_profit:SetPoint('BOTTOMRIGHT', col_margin, 'BOTTOMLEFT', -8, 0)
col_profit:SetWidth(PROFIT_W)

col_vendor:SetPoint('TOPRIGHT', col_profit, 'TOPLEFT', -8, 0)
col_vendor:SetPoint('BOTTOMRIGHT', col_profit, 'BOTTOMLEFT', -8, 0)
col_vendor:SetWidth(VENDOR_W)

col_cost:SetPoint('TOPRIGHT', col_vendor, 'TOPLEFT', -8, 0)
col_cost:SetPoint('BOTTOMRIGHT', col_vendor, 'BOTTOMLEFT', -8, 0)
col_cost:SetWidth(COST_W)

col_qty:SetPoint('TOPRIGHT', col_cost, 'TOPLEFT', -8, 0)
col_qty:SetPoint('BOTTOMRIGHT', col_cost, 'BOTTOMLEFT', -8, 0)
col_qty:SetWidth(QTY_W)

col_name:SetPoint('TOPLEFT', header, 'TOPLEFT', 8, 0)
col_name:SetPoint('BOTTOMRIGHT', col_qty, 'BOTTOMLEFT', -8, 0)

-- Footer feedback strip
local footer = CreateFrame('Frame', nil, panel)
footer:SetPoint('BOTTOMLEFT', panel, 'BOTTOMLEFT', 6, 4)
footer:SetPoint('BOTTOMRIGHT', panel, 'BOTTOMRIGHT', -6, 4)
footer:SetHeight(FOOTER_HEIGHT)

local footer_text = gui.label(footer, gui.font_size.small)
footer_text:SetPoint('LEFT', footer, 'LEFT', 4, 0)
footer_text:SetPoint('RIGHT', footer, 'RIGHT', -4, 0)
footer_text:SetJustifyH('LEFT')
gui.text_color(footer_text, aux.color.label.enabled)

-- Scrollable list area
local list_content = CreateFrame('Frame', nil, panel)
list_content:SetPoint('TOPLEFT', header, 'BOTTOMLEFT', 0, -2)
list_content:SetPoint('BOTTOMRIGHT', footer, 'TOPRIGHT', 4, 2)

local scroll = CreateFrame('ScrollFrame', gui.unique_name(), list_content, 'FauxScrollFrameTemplate')
scroll:SetAllPoints(list_content)
local scroll_bar = _G[scroll:GetName() .. 'ScrollBar']
if scroll_bar then
    scroll_bar:ClearAllPoints()
    scroll_bar:SetPoint('TOPRIGHT', list_content, -4, -2)
    scroll_bar:SetPoint('BOTTOMRIGHT', list_content, -4, 4)
    scroll_bar:SetWidth(10)
    local thumb = scroll_bar:GetThumbTexture()
    if thumb then
        thumb:SetPoint('CENTER', 0, 0)
        gui.texture_color(thumb, aux.color.scrollbar)
        thumb:SetHeight(120)
        thumb:SetWidth(6)
    end
    local up = _G[scroll:GetName() .. 'ScrollBarScrollUpButton']
    local down = _G[scroll:GetName() .. 'ScrollBarScrollDownButton']
    if up then up:Hide() end
    if down then down:Hide() end
end

local empty_label = gui.label(list_content, gui.font_size.medium)
empty_label:SetPoint('CENTER', list_content, 'CENTER', 0, 6)
empty_label:SetWidth(520)
empty_label:SetJustifyH('CENTER')
empty_label:SetWordWrap(true)
gui.text_color(empty_label, aux.color.label.disabled)

local rows = {}
M.flip_rows = rows

local function show_flip_tooltip(row_frame)
    local entry = row_frame and row_frame._data
    if not entry then return end
    GameTooltip:SetOwner(row_frame, 'ANCHOR_RIGHT')
    GameTooltip:AddLine(entry.display_name or entry.name, 1, 1, 1)
    local r, g, b = aux.color.label.enabled()
    GameTooltip:AddDoubleLine('Vendor price each', plain_money(entry.vendor), r, g, b, 1, 1, 1)
    if entry.min_unit == entry.max_unit then
        GameTooltip:AddDoubleLine('AH price each', plain_money(entry.min_unit), r, g, b, 1, 1, 1)
    else
        GameTooltip:AddDoubleLine('AH price range', plain_money(entry.min_unit) .. ' - ' .. plain_money(entry.max_unit), r, g, b, 1, 1, 1)
    end
    local unit_word = entry.is_commodity and (entry.listing_count == 1 and 'tier' or 'tiers') or (entry.listing_count == 1 and 'auction' or 'auctions')
    GameTooltip:AddDoubleLine('Qualifying quantity', entry.buy_qty .. ' (' .. entry.listing_count .. ' ' .. unit_word .. ')', r, g, b, 1, 1, 1)
    GameTooltip:AddLine(' ')
    GameTooltip:AddDoubleLine('Total AH cost', plain_money(entry.buy_cost), r, g, b, 1, 1, 1)
    GameTooltip:AddDoubleLine('Total vendor payout', plain_money(entry.vendor_total), r, g, b, 1, 1, 1)
    GameTooltip:AddDoubleLine(aux.color.green('Total profit'),
        plain_money(entry.total_profit, aux.color.green) .. aux.color.green(format(' (+%d%%)', floor(entry.margin + .5))),
        1, 1, 1, 1, 1, 1)
    gui.add_click_hint(GameTooltip, 'Buy: purchase qualifying units' .. gui.HINT_SEPARATOR .. 'Right-click: search on AH', true)
    GameTooltip:Show()
end

local function create_row(index)
    local row = CreateFrame('Button', nil, list_content)
    row:SetHeight(ROW_HEIGHT)
    row:SetPoint('TOPLEFT', list_content, 'TOPLEFT', 0, -(index - 1) * ROW_HEIGHT)
    row:SetPoint('TOPRIGHT', list_content, 'TOPRIGHT', 0, -(index - 1) * ROW_HEIGHT)
    row:RegisterForClicks('RightButtonUp')
    gui.row_stripe(row, index)
    row.hover = gui.row_hover(row)

    row:SetScript('OnClick', function(self, button)
        if button == 'RightButton' and self._data then
            aux.set_tab(1)
            search_tab.set_filter(strlower(self._data.name) .. '/exact')
            search_tab.execute(nil, false)
        end
    end)
    row:SetScript('OnEnter', function(self)
        if self.hover then self.hover:Show() end
        show_flip_tooltip(self)
    end)
    row:SetScript('OnLeave', function(self)
        if self.hover then self.hover:Hide() end
        GameTooltip:Hide()
    end)

    row.buy_button = gui.button(row, gui.font_size.small)
    row.buy_button:SetSize(ACTION_W, 22)
    row.buy_button:SetPoint('RIGHT', row, 'RIGHT', -6, 0)
    row.buy_button:SetScript('OnClick', function()
        if row._data then
            buy_flip(row._data.key)
        end
    end)
    row.buy_button:SetScript('OnEnter', function()
        if row.hover then row.hover:Show() end
        show_flip_tooltip(row)
    end)
    row.buy_button:SetScript('OnLeave', function()
        if row.hover then row.hover:Hide() end
        GameTooltip:Hide()
    end)

    row.margin_text = gui.label(row, gui.font_size.small)
    row.margin_text:SetPoint('RIGHT', row.buy_button, 'LEFT', -8, 0)
    row.margin_text:SetWidth(MARGIN_W)
    row.margin_text:SetJustifyH('RIGHT')

    row.profit_text = gui.label(row, gui.font_size.small)
    row.profit_text:SetPoint('RIGHT', row.margin_text, 'LEFT', -8, 0)
    row.profit_text:SetWidth(PROFIT_W)
    row.profit_text:SetJustifyH('RIGHT')

    row.vendor_text = gui.label(row, gui.font_size.small)
    row.vendor_text:SetPoint('RIGHT', row.profit_text, 'LEFT', -8, 0)
    row.vendor_text:SetWidth(VENDOR_W)
    row.vendor_text:SetJustifyH('RIGHT')

    row.cost_text = gui.label(row, gui.font_size.small)
    row.cost_text:SetPoint('RIGHT', row.vendor_text, 'LEFT', -8, 0)
    row.cost_text:SetWidth(COST_W)
    row.cost_text:SetJustifyH('RIGHT')

    row.qty_text = gui.label(row, gui.font_size.small)
    row.qty_text:SetPoint('RIGHT', row.cost_text, 'LEFT', -8, 0)
    row.qty_text:SetWidth(QTY_W)
    row.qty_text:SetJustifyH('RIGHT')

    row.icon = row:CreateTexture(nil, 'ARTWORK')
    row.icon:SetSize(20, 20)
    row.icon:SetPoint('LEFT', row, 'LEFT', 6, 0)

    row.name_text = gui.label(row, gui.font_size.small)
    row.name_text:SetPoint('LEFT', row.icon, 'RIGHT', 6, 0)
    row.name_text:SetPoint('RIGHT', row.qty_text, 'LEFT', -8, 0)
    row.name_text:SetJustifyH('LEFT')
    row.name_text:SetWordWrap(false)

    row:Hide()
    rows[index] = row
    return row
end

------------------------------------------------------------------------
-- Render / Refresh
------------------------------------------------------------------------

local function style_btn(btn, look, text, enabled)
    btn:SetText(text)
    if enabled then btn:Enable() else btn:Disable() end
    gui.apply_look(btn, look)
end

local function update_rows()
    local list = flip_list()
    local h = list_content:GetHeight() or 0
    local visible = h >= ROW_HEIGHT and floor(h / ROW_HEIGHT) or 12
    local need_scroll = #list > visible

    if scroll then
        FauxScrollFrame_Update(scroll, #list, visible, ROW_HEIGHT)
    end
    local offset = scroll and FauxScrollFrame_GetOffset(scroll) or 0
    local right_inset = need_scroll and -16 or 0

    local p = get_purchase_state()
    local busy_other = (p.state ~= PURCHASE_IDLE) or (aux.bid_in_progress and aux.bid_in_progress())
    local money_now = GetMoney()

    while #rows < visible do
        create_row(#rows + 1)
    end

    for i = 1, #rows do
        local row = rows[i]
        local entry = i <= visible and list[i + offset] or nil
        row._data = entry
        if not entry then
            row:Hide()
        else
            row:SetPoint('TOPRIGHT', list_content, 'TOPRIGHT', right_inset, -(i - 1) * ROW_HEIGHT)
            row.icon:SetTexture(entry.texture or 134400)
            row.name_text:SetText(entry.display_name or entry.name)
            row.qty_text:SetText(tostring(entry.buy_qty))
            row.cost_text:SetText(plain_money(entry.buy_cost))
            row.vendor_text:SetText(plain_money(entry.vendor_total))
            row.profit_text:SetText(plain_money(entry.total_profit, aux.color.green))
            row.margin_text:SetText(aux.color.green(format('+%d%%', floor(entry.margin + .5))))

            local is_quoting = p.state == PURCHASE_QUOTING and p.key == entry.key
            local is_quoted = p.state == PURCHASE_QUOTED and p.key == entry.key
            local is_buying = p.state == PURCHASE_BUYING and p.key == entry.key
            local is_confirm = p.item_confirm and p.item_confirm.key == entry.key

            if is_quoting then
                style_btn(row.buy_button, 'primary', 'Pricing...', false)
            elseif is_quoted or is_confirm then
                style_btn(row.buy_button, 'confirm', 'Confirm', true)
            elseif is_buying then
                style_btn(row.buy_button, 'confirm', 'Buying...', false)
            else
                local can = not busy_other and (entry.next_cost or 0) <= money_now
                local btn_label
                if entry.is_commodity then
                    btn_label = 'Buy ' .. entry.buy_qty
                elseif entry.listing_count > 1 then
                    btn_label = 'Buy 1/' .. entry.listing_count
                else
                    btn_label = 'Buy'
                end
                style_btn(row.buy_button, 'primary', btn_label, can)
            end
            row:Show()
        end
    end

    if #list == 0 then
        local st = get_scan_state()
        if st then
            if st.phase == 'browse' then
                empty_label:SetText('Scanning the auction house for items listed below vendor price...')
            else
                empty_label:SetText(format('Checking %d of %d below-vendor candidates...', st.done, st.total))
            end
        else
            empty_label:SetText('Click Scan to find auction house items selling below their vendor price.')
        end
        empty_label:Show()
    else
        empty_label:Hide()
    end
end

if scroll then
    scroll:SetScript('OnVerticalScroll', function(self, offset)
        FauxScrollFrame_OnVerticalScroll(self, offset, ROW_HEIGHT, update_rows)
    end)
end
list_content:SetScript('OnSizeChanged', function()
    if frame:IsShown() then update_rows() end
end)

function M.refresh()
    if not frame:IsShown() then return end

    if not margin_input:HasFocus() then
        local mtxt = format('%g', get_min_margin())
        if margin_input:GetText() ~= mtxt then
            margin_input:SetText(mtxt)
        end
    end
    if not profit_input:HasFocus() then
        local ptxt = money.to_string(get_min_profit(), nil, true, nil, true)
        if profit_input:GetText() ~= ptxt then
            profit_input:SetText(ptxt)
        end
    end

    scan_button:SetText(is_scanning() and 'Stop' or 'Scan')

    local st = get_scan_state()
    if st then
        if st.phase == 'browse' then
            top_status:SetText('Reading auction house list...')
        else
            top_status:SetText(format('Checking candidates (%d of %d)...', st.done, st.total))
        end
    elseif needs_rescan_for_margin() then
        top_status:SetText(aux.color.yellow('Margin lowered — click Scan to check for more items'))
    else
        top_status:SetText('')
    end

    local sort_col, desc = get_sort()
    local arrow = desc and ' v' or ' ^'
    for _, col in ipairs(head_cols) do
        if col._sort_key then
            col.text:SetText(col._label .. (sort_col == col._sort_key and arrow or ''))
        end
    end

    local t = flip_totals()
    if t.items > 0 then
        local item_word = t.items == 1 and 'flip' or 'flips'
        local unit_word = t.units == 1 and 'item' or 'items'
        banner_left:SetText(
            format('%d %s (%d %s)', t.items, item_word, t.units, unit_word)
            .. '  ·  Cost ' .. plain_money(t.cost)
            .. '  ·  Vendor ' .. plain_money(t.vendor)
            .. '  ·  ' .. aux.color.green('Earn ' .. plain_money(t.profit, aux.color.green))
        )
    else
        banner_left:SetText(aux.color.label.enabled('No vendor flips found yet'))
    end

    local s = session_totals()
    if s.units > 0 then
        banner_right:SetText(aux.color.green(format('Bought: %d (%s earned)', s.units, plain_money(s.profit, aux.color.green))))
    else
        banner_right:SetText('')
    end

    local next_entry = next_buyable_flip()
    local p = get_purchase_state()
    local busy = (p.state ~= PURCHASE_IDLE) or (aux.bid_in_progress and aux.bid_in_progress())
    if next_entry then
        local can = not busy and (next_entry.next_cost or 0) <= GetMoney()
        if p.state == PURCHASE_QUOTED and p.key == next_entry.key then
            style_btn(buy_next_button, 'confirm', 'Confirm ' .. plain_money(p.quote_total or next_entry.next_cost), true)
        elseif p.item_confirm and p.item_confirm.key == next_entry.key then
            style_btn(buy_next_button, 'confirm', 'Confirm ' .. plain_money(p.item_confirm.price), true)
        elseif p.state == PURCHASE_QUOTING then
            style_btn(buy_next_button, 'primary', 'Pricing...', false)
        elseif p.state == PURCHASE_BUYING then
            style_btn(buy_next_button, 'confirm', 'Buying...', false)
        else
            local label = next_entry.is_commodity
                and ('Buy Next (' .. next_entry.next_qty .. ')')
                or ('Buy Next (+' .. plain_money(next_entry.next_profit) .. ')')
            style_btn(buy_next_button, 'primary', label, can)
        end
    else
        style_btn(buy_next_button, 'default', 'Buy Next', false)
    end

    update_rows()

    local msg, col = get_status()
    if msg then
        footer_text:SetText(msg)
        gui.text_color(footer_text, col or aux.color.label.enabled)
    else
        footer_text:SetText('Click Buy beside any item or Buy Next to sweep all qualifying flips below vendor price.')
        gui.text_color(footer_text, aux.color.label.enabled)
    end
end

on_change(refresh)
