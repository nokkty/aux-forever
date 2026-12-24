select(2, ...) 'aux.tabs.crafting'

local aux = require 'aux'
local gui = require 'aux.gui'
local listing = require 'aux.gui.listing'
local money = require 'aux.util.money'
local info = require 'aux.util.info'
local inventory = require 'aux.core.inventory'
local search_tab = require 'aux.tabs.search'

-- auxForever: the Crafting tab UI. Left pane lists only profitable learned recipes with their
-- profit and margin %; right pane shows the selected recipe's required components, inventory
-- Have/Need counts, a craft count stepper, and a per-component Buy button to purchase only the
-- extra materials needed directly from this page.

local LEFT_WIDTH = 420
local COMP_ROW_HEIGHT = 30
local COMP_HEAD_HEIGHT = 24
local DETAIL_HEADER_H = 66
local BOTTOM_BAR_H = 44
local GAP = '   '

local function plain_money(amount, color)
    return money.to_string(amount, true, nil, color)
end

M.frame = CreateFrame('Frame', nil, aux.frame)
frame:SetAllPoints(aux.frame.body)
frame:Hide()

------------------------------------------------------------------------
-- Left Pane: Profitable Recipes List
------------------------------------------------------------------------
local left = gui.panel(frame)
left:SetPoint('TOPLEFT', aux.frame.body, 'TOPLEFT', 4, -6)
left:SetPoint('BOTTOMLEFT', aux.frame.content, 'BOTTOMLEFT', 0, 0)
left:SetWidth(LEFT_WIDTH)

-- Row 1: Profession dropdown, Min profit, Scan Prices button
M.prof_dropdown = gui.dropdown(left)
prof_dropdown:SetPoint('TOPLEFT', left, 'TOPLEFT', 8, -8)
prof_dropdown:SetWidth(154)
prof_dropdown.enter = prof_dropdown.ClearFocus

local prof_option_ids = {'all'}
prof_dropdown.selection_change = function()
    local idx = prof_dropdown:GetIndex() or 1
    local id = prof_option_ids[idx] or 'all'
    set_profession(id)
end

local min_label = gui.label(left, gui.font_size.small)
min_label:SetPoint('LEFT', prof_dropdown, 'RIGHT', 8, 0)
min_label:SetText('Min')
gui.text_color(min_label, aux.color.label.enabled)

M.min_profit_input = gui.editbox(left)
gui.set_size(min_profit_input, 70, 24)
min_profit_input:SetPoint('LEFT', min_label, 'RIGHT', 4, 0)
min_profit_input:SetAlignment('RIGHT')
min_profit_input.formatter = function(text)
    local v = money.from_string(text)
    return v and money.to_string(v, true, nil, aux.color.text.enabled) or text
end
min_profit_input.enter = function(self)
    local v = money.from_string(self:GetText())
    if v and v >= 0 then
        set_min_profit(max(1, v))
    end
    self:ClearFocus()
end
min_profit_input.focus_loss = function(self)
    local v = money.from_string(self:GetText())
    if v and v >= 0 then
        set_min_profit(max(1, v))
    else
        self:SetText(money.to_string(saved().min_profit or 1, nil, true, nil, true))
    end
end

M.scan_button = gui.button(left, gui.font_size.small)
scan_button:SetPoint('TOPRIGHT', left, 'TOPRIGHT', -8, -8)
scan_button:SetSize(96, 24)
scan_button:SetText('Scan Prices')
gui.set_primary(scan_button)
scan_button:SetScript('OnClick', function() scan_all_prices() end)

-- Row 2: Recipe name filter
M.filter_input = gui.editbox(left)
gui.set_size(filter_input, LEFT_WIDTH - 16, 22)
filter_input:SetPoint('TOPLEFT', left, 'TOPLEFT', 8, -38)
filter_input.reset_text = ''
filter_input.formatter = function(text)
    if text == '' then
        return aux.color.label.disabled('Filter profitable recipes...')
    end
    return text
end
filter_input.change = function(self, is_user_input)
    if is_user_input then
        set_filter(self:GetText() or '')
    end
end
filter_input.enter = filter_input.ClearFocus

-- Recipe list table
local left_list_panel = CreateFrame('Frame', nil, left)
left_list_panel:SetPoint('TOPLEFT', left, 'TOPLEFT', 2, -66)
left_list_panel:SetPoint('BOTTOMRIGHT', left, 'BOTTOMRIGHT', -2, 24)
M.recipe_list_panel = left_list_panel

local recipe_col_keys = {'name', 'profit', 'margin'}
local recipe_col_info = {
    {name = 'Recipe', width = .54, align = 'LEFT', headAlign = 'LEFT'},
    {name = 'Profit', width = .27, align = 'RIGHT', headAlign = 'RIGHT'},
    {name = 'Margin', width = .19, align = 'RIGHT', headAlign = 'RIGHT'},
}

M.recipe_listing = listing.new(left_list_panel, 22)
recipe_listing:SetColInfo(recipe_col_info)
recipe_listing:SetSelection(function(data)
    local sel = selected_recipe()
    return sel ~= nil and data and data.entry and data.entry.recipe_id == sel.recipe_id
end)

local function wire_header_sorts()
    for i, col in ipairs(recipe_listing.headCols or empty) do
        if not col._craft_sort_wired then
            col._craft_sort_wired = true
            col:EnableMouse(true)
            local key = recipe_col_keys[i]
            col:SetScript('OnMouseUp', function()
                if key then set_sort(key) end
            end)
        end
    end
end

recipe_listing:SetHandler('OnClick', function(_, data, _, button)
    local entry = data and data.entry
    if not entry then return end
    if button == 'RightButton' then
        aux.set_tab(1)
        search_tab.set_filter(strlower(entry.name) .. '/exact')
        search_tab.execute(nil, false)
    else
        select_recipe(entry.recipe_id)
    end
end)

recipe_listing:SetHandler('OnEnter', function(_, data, row_frame)
    local entry = data and data.entry
    if not entry or not entry.parts then return end
    GameTooltip:SetOwner(row_frame, 'ANCHOR_RIGHT')
    search_tab.recipe_cost_tooltip(GameTooltip, entry.parts)
    gui.add_click_hint(GameTooltip, 'Click: buy components' .. gui.HINT_SEPARATOR .. 'Right-click: search output', true)
    GameTooltip:Show()
end)

recipe_listing:SetHandler('OnLeave', function()
    GameTooltip:Hide()
end)

local left_empty = gui.label(left_list_panel, gui.font_size.small)
left_empty:SetPoint('LEFT', left_list_panel, 'LEFT', 16, 0)
left_empty:SetPoint('RIGHT', left_list_panel, 'RIGHT', -16, 0)
left_empty:SetJustifyH('CENTER')
left_empty:SetWordWrap(true)
gui.text_color(left_empty, aux.color.label.disabled)
left_empty:Hide()

local left_status = gui.label(left, gui.font_size.small)
left_status:SetPoint('BOTTOMLEFT', left, 'BOTTOMLEFT', 8, 6)
left_status:SetPoint('BOTTOMRIGHT', left, 'BOTTOMRIGHT', -8, 6)
left_status:SetJustifyH('LEFT')
gui.text_color(left_status, aux.color.label.enabled)

------------------------------------------------------------------------
-- Right Pane: Selected Recipe Components & Direct Purchasing
------------------------------------------------------------------------
local right = gui.panel(frame)
right:SetPoint('TOPLEFT', aux.frame.content, 'TOPLEFT', LEFT_WIDTH + 6, 0)
right:SetPoint('BOTTOMRIGHT', aux.frame.content, 'BOTTOMRIGHT', 0, 0)
M.detail_panel_root = right

local right_title = gui.label(frame, gui.font_size.large)
right_title:SetPoint('BOTTOMLEFT', aux.frame.content, 'TOPLEFT', LEFT_WIDTH + 16, 10)
local right_status = gui.label(frame, gui.font_size.small)
right_status:SetPoint('BOTTOMRIGHT', aux.frame.content, 'TOPRIGHT', -10, 12)
gui.text_color(right_status, aux.color.label.enabled)

-- Empty state when no recipe is selected
local empty_panel = CreateFrame('Frame', nil, right)
empty_panel:SetAllPoints()
local empty_title = gui.label(empty_panel, gui.font_size.large)
empty_title:SetPoint('CENTER', empty_panel, 'CENTER', 0, 26)
empty_title:SetText('Select a profitable recipe')
local empty_body = gui.label(empty_panel, gui.font_size.small)
empty_body:SetPoint('TOP', empty_title, 'BOTTOM', 0, -8)
empty_body:SetWidth(420)
empty_body:SetJustifyH('CENTER')
empty_body:SetWordWrap(true)
gui.text_color(empty_body, aux.color.label.enabled)

-- Detail container when a recipe is selected
local detail = CreateFrame('Frame', nil, right)
detail:SetAllPoints()
detail:Hide()

-- Selected recipe header
local detail_header = CreateFrame('Frame', nil, detail)
detail_header:SetPoint('TOPLEFT', detail, 'TOPLEFT', 8, -6)
detail_header:SetPoint('TOPRIGHT', detail, 'TOPRIGHT', -8, -6)
detail_header:SetHeight(DETAIL_HEADER_H)

local item_icon = detail_header:CreateTexture(nil, 'ARTWORK')
item_icon:SetSize(32, 32)
item_icon:SetPoint('TOPLEFT', detail_header, 'TOPLEFT', 2, -2)

local item_title = gui.label(detail_header, gui.font_size.large)
item_title:SetPoint('TOPLEFT', item_icon, 'TOPRIGHT', 8, 1)
item_title:SetJustifyH('LEFT')

local item_sub = gui.label(detail_header, gui.font_size.small)
item_sub:SetPoint('TOPLEFT', item_title, 'BOTTOMLEFT', 0, -4)
item_sub:SetJustifyH('LEFT')
gui.text_color(item_sub, aux.color.label.enabled)

local batch_line = gui.label(detail_header, gui.font_size.small)
batch_line:SetPoint('BOTTOMLEFT', detail_header, 'BOTTOMLEFT', 2, 4)
batch_line:SetPoint('BOTTOMRIGHT', detail_header, 'BOTTOMRIGHT', -100, 4)
batch_line:SetJustifyH('LEFT')
gui.text_color(batch_line, aux.color.label.enabled)

-- Craft count stepper (top right of header)
M.plus_button = gui.button(detail_header, gui.font_size.medium)
plus_button:SetSize(24, 24)
plus_button:SetPoint('TOPRIGHT', detail_header, 'TOPRIGHT', 0, -2)
plus_button:SetText('+')
plus_button:SetScript('OnClick', function() set_craft_count(get_craft_count() + 1) end)

M.craft_input = gui.editbox(detail_header)
gui.set_size(craft_input, 46, 24)
craft_input:SetPoint('RIGHT', plus_button, 'LEFT', -2, 0)
craft_input:SetNumeric(true)
craft_input:SetMaxLetters(3)
craft_input:SetAlignment('CENTER')
craft_input.reset_text = '1'
craft_input.formatter = function(text)
    return text == '' and tostring(get_craft_count()) or text
end
craft_input.change = function(self, is_user_input)
    if not is_user_input then return end
    local n = tonumber(self:GetText())
    if n and n >= 1 then
        set_craft_count(n)
    end
end
craft_input.enter = function(self)
    local n = tonumber(self:GetText())
    set_craft_count(n and n >= 1 and n or 1)
    self:ClearFocus()
end
craft_input.focus_loss = function(self)
    local n = tonumber(self:GetText())
    if not n or n < 1 then
        self:SetText(tostring(get_craft_count()))
    else
        set_craft_count(n)
    end
end

M.minus_button = gui.button(detail_header, gui.font_size.medium)
minus_button:SetSize(24, 24)
minus_button:SetPoint('RIGHT', craft_input, 'LEFT', -2, 0)
minus_button:SetText('-')
minus_button:SetScript('OnClick', function() set_craft_count(get_craft_count() - 1) end)

local craft_label = gui.label(detail_header, gui.font_size.small)
craft_label:SetPoint('RIGHT', minus_button, 'LEFT', -6, 0)
craft_label:SetText('Craft')
gui.text_color(craft_label, aux.color.label.enabled)

M.refresh_button = gui.button(detail_header, gui.font_size.small)
refresh_button:SetSize(96, 22)
refresh_button:SetPoint('BOTTOMRIGHT', detail_header, 'BOTTOMRIGHT', 0, 2)
refresh_button:SetText('Refresh AH')
refresh_button:SetScript('OnClick', function() scan_selected_recipe() end)

item_title:SetPoint('RIGHT', craft_label, 'LEFT', -8, 0)
item_sub:SetPoint('RIGHT', craft_label, 'LEFT', -8, 0)

-- Components column header
local comp_area = CreateFrame('Frame', nil, detail)
comp_area:SetPoint('TOPLEFT', detail_header, 'BOTTOMLEFT', -6, -4)
comp_area:SetPoint('BOTTOMRIGHT', detail, 'BOTTOMRIGHT', -2, BOTTOM_BAR_H + 2)

local comp_header = CreateFrame('Frame', nil, comp_area)
comp_header:SetPoint('TOPLEFT', comp_area, 'TOPLEFT', 0, 0)
comp_header:SetPoint('TOPRIGHT', comp_area, 'TOPRIGHT', 0, 0)
comp_header:SetHeight(COMP_HEAD_HEIGHT)
gui.set_frame_style(comp_header, aux.color.header.background, aux.color.window.border, 0, 0, 1, 0, 0)
gui.add_sheen(comp_header, .26)

local function make_head_label(text, align)
    local fs = comp_header:CreateFontString(nil, 'OVERLAY')
    fs:SetFont(gui.font, 12)
    fs:SetJustifyH(align or 'LEFT')
    fs:SetText(text)
    gui.text_color(fs, aux.color.header.text)
    return fs
end

local ch_name = make_head_label('Component', 'LEFT')
local ch_have = make_head_label('Inventory', 'RIGHT')
local ch_need = make_head_label('Need', 'RIGHT')
local ch_cost = make_head_label('Price', 'RIGHT')
local ch_act  = make_head_label('Buy', 'CENTER')

local ACTION_W = 112
local COST_W = 92
local NEED_W = 54
local HAVE_W = 86

ch_act:SetPoint('TOPRIGHT', comp_header, 'TOPRIGHT', -6, 0)
ch_act:SetPoint('BOTTOMRIGHT', comp_header, 'BOTTOMRIGHT', -6, 0)
ch_act:SetWidth(ACTION_W)

ch_cost:SetPoint('TOPRIGHT', ch_act, 'TOPLEFT', -6, 0)
ch_cost:SetPoint('BOTTOMRIGHT', ch_act, 'BOTTOMLEFT', -6, 0)
ch_cost:SetWidth(COST_W)

ch_need:SetPoint('TOPRIGHT', ch_cost, 'TOPLEFT', -6, 0)
ch_need:SetPoint('BOTTOMRIGHT', ch_cost, 'BOTTOMLEFT', -6, 0)
ch_need:SetWidth(NEED_W)

ch_have:SetPoint('TOPRIGHT', ch_need, 'TOPLEFT', -6, 0)
ch_have:SetPoint('BOTTOMRIGHT', ch_need, 'BOTTOMLEFT', -6, 0)
ch_have:SetWidth(HAVE_W)

ch_name:SetPoint('TOPLEFT', comp_header, 'TOPLEFT', 8, 0)
ch_name:SetPoint('BOTTOMRIGHT', ch_have, 'BOTTOMLEFT', -6, 0)

-- Scrollable component rows with real per-row Buy buttons
local comp_list_content = CreateFrame('Frame', nil, comp_area)
comp_list_content:SetPoint('TOPLEFT', comp_header, 'BOTTOMLEFT', 0, -2)
comp_list_content:SetPoint('BOTTOMRIGHT', comp_area, 'BOTTOMRIGHT', 0, 0)

local comp_scroll = CreateFrame('ScrollFrame', gui.unique_name(), comp_list_content, 'FauxScrollFrameTemplate')
comp_scroll:SetAllPoints(comp_list_content)
local comp_bar = _G[comp_scroll:GetName() .. 'ScrollBar']
if comp_bar then
    comp_bar:ClearAllPoints()
    comp_bar:SetPoint('TOPRIGHT', comp_list_content, -4, -2)
    comp_bar:SetPoint('BOTTOMRIGHT', comp_list_content, -4, 4)
    comp_bar:SetWidth(10)
    local thumb = comp_bar:GetThumbTexture()
    if thumb then
        thumb:SetPoint('CENTER', 0, 0)
        gui.texture_color(thumb, aux.color.scrollbar)
        thumb:SetHeight(120)
        thumb:SetWidth(6)
    end
    local up = _G[comp_scroll:GetName() .. 'ScrollBarScrollUpButton']
    local down = _G[comp_scroll:GetName() .. 'ScrollBarScrollDownButton']
    if up then up:Hide() end
    if down then down:Hide() end
end

local comp_rows = {}
M.component_rows = comp_rows

local function show_component_tooltip(row_frame)
    local row = row_frame and row_frame._data
    if not row then return end
    GameTooltip:SetOwner(row_frame, 'ANCHOR_RIGHT')
    GameTooltip:AddLine(row.display_name or row.name, 1, 1, 1)
    local r, g, b = aux.color.label.enabled()
    local cc = get_craft_count()
    GameTooltip:AddDoubleLine('Required', cc > 1 and (row.required .. ' (' .. row.per_craft .. ' × ' .. cc .. ')') or tostring(row.required), r, g, b, 1, 1, 1)
    if row.have >= row.required then
        GameTooltip:AddDoubleLine('In inventory', aux.color.green(tostring(row.have) .. ' (ready)'), r, g, b, 1, 1, 1)
    else
        GameTooltip:AddDoubleLine('In inventory', tostring(row.have), r, g, b, 1, 1, 1)
        GameTooltip:AddDoubleLine('Still need to buy', tostring(row.need), r, g, b, 1, 1, 1)
    end
    if (row.bought_now or 0) > 0 then
        GameTooltip:AddDoubleLine('Bought this visit', tostring(row.bought_now) .. ' (in mail)', r, g, b, 1, 1, 1)
    end
    if row.vendor_reliable then
        GameTooltip:AddDoubleLine('Vendor price', plain_money(ceil(row.vendor_unit)) .. ' each', r, g, b, 1, 1, 1)
    end
    if row.ah_available > 0 then
        GameTooltip:AddDoubleLine('Auction house', row.ah_available .. ' listed · from ' .. plain_money(ceil(row.ah_min_unit or 0)) .. ' each', r, g, b, 1, 1, 1)
        if row.need > 0 and row.ah_total and row.ah_total > 0 then
            GameTooltip:AddDoubleLine('AH cost for ' .. min(row.need, row.ah_covered), plain_money(row.ah_total), r, g, b, 1, 1, 1)
        end
    elseif row.status == 'scanning' then
        GameTooltip:AddLine('Reading live auction house listings...', r, g, b)
    else
        GameTooltip:AddLine('Not currently listed on the auction house.', aux.color.red())
    end
    if row.short then
        GameTooltip:AddLine('Only ' .. row.ah_available .. ' listed right now (need ' .. row.need .. ').', aux.color.yellow())
    end
    GameTooltip:Show()
end

local function create_comp_row(index)
    local row = CreateFrame('Frame', nil, comp_list_content)
    row:SetHeight(COMP_ROW_HEIGHT)
    row:SetPoint('TOPLEFT', comp_list_content, 'TOPLEFT', 0, -(index - 1) * COMP_ROW_HEIGHT)
    row:SetPoint('TOPRIGHT', comp_list_content, 'TOPRIGHT', 0, -(index - 1) * COMP_ROW_HEIGHT)
    row:EnableMouse(true)
    gui.row_stripe(row, index)
    row.hover = gui.row_hover(row)

    row:SetScript('OnEnter', function(self)
        if self.hover then self.hover:Show() end
        show_component_tooltip(self)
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
            buy_component(row._data.item_id)
        end
    end)
    row.buy_button:SetScript('OnEnter', function()
        if row.hover then row.hover:Show() end
        show_component_tooltip(row)
    end)
    row.buy_button:SetScript('OnLeave', function()
        if row.hover then row.hover:Hide() end
        GameTooltip:Hide()
    end)

    row.done_label = gui.label(row, gui.font_size.small)
    row.done_label:SetPoint('RIGHT', row, 'RIGHT', -6, 0)
    row.done_label:SetWidth(ACTION_W)
    row.done_label:SetJustifyH('CENTER')
    row.done_label:SetText(aux.color.green('Have enough'))
    row.done_label:Hide()

    row.cost_text = gui.label(row, gui.font_size.small)
    row.cost_text:SetPoint('RIGHT', row.buy_button, 'LEFT', -6, 0)
    row.cost_text:SetWidth(COST_W)
    row.cost_text:SetJustifyH('RIGHT')

    row.need_text = gui.label(row, gui.font_size.small)
    row.need_text:SetPoint('RIGHT', row.cost_text, 'LEFT', -6, 0)
    row.need_text:SetWidth(NEED_W)
    row.need_text:SetJustifyH('RIGHT')

    row.have_text = gui.label(row, gui.font_size.small)
    row.have_text:SetPoint('RIGHT', row.need_text, 'LEFT', -6, 0)
    row.have_text:SetWidth(HAVE_W)
    row.have_text:SetJustifyH('RIGHT')

    row.icon = row:CreateTexture(nil, 'ARTWORK')
    row.icon:SetSize(20, 20)
    row.icon:SetPoint('LEFT', row, 'LEFT', 6, 0)

    row.name_text = gui.label(row, gui.font_size.small)
    row.name_text:SetPoint('LEFT', row.icon, 'RIGHT', 6, 0)
    row.name_text:SetPoint('RIGHT', row.have_text, 'LEFT', -6, 0)
    row.name_text:SetJustifyH('LEFT')
    row.name_text:SetWordWrap(false)

    row:Hide()
    comp_rows[index] = row
    return row
end

-- Bottom summary & purchase feedback bar
local bottom_bar = CreateFrame('Frame', nil, detail, 'BackdropTemplate')
bottom_bar:SetPoint('BOTTOMLEFT', detail, 'BOTTOMLEFT', 4, 4)
bottom_bar:SetPoint('BOTTOMRIGHT', detail, 'BOTTOMRIGHT', -4, 4)
bottom_bar:SetHeight(BOTTOM_BAR_H - 6)
gui.set_frame_style(bottom_bar, aux.color.content.background, aux.color.content.border)

local totals_text = gui.label(bottom_bar, gui.font_size.small)
totals_text:SetPoint('TOPLEFT', bottom_bar, 'TOPLEFT', 8, -5)
totals_text:SetPoint('TOPRIGHT', bottom_bar, 'TOPRIGHT', -8, -5)
totals_text:SetJustifyH('LEFT')

local feedback_text = gui.label(bottom_bar, gui.font_size.small)
feedback_text:SetPoint('BOTTOMLEFT', bottom_bar, 'BOTTOMLEFT', 8, 5)
feedback_text:SetPoint('BOTTOMRIGHT', bottom_bar, 'BOTTOMRIGHT', -8, 5)
feedback_text:SetJustifyH('LEFT')
gui.text_color(feedback_text, aux.color.label.enabled)

------------------------------------------------------------------------
-- Render / Refresh
------------------------------------------------------------------------

local function style_row_button(btn, look, text, enabled)
    btn:SetText(text)
    if enabled then btn:Enable() else btn:Disable() end
    gui.apply_look(btn, look)
end

local function update_component_rows()
    local plan = selected_component_plan()
    local list = plan and plan.rows or empty
    local h = comp_list_content:GetHeight() or 0
    local visible = h >= COMP_ROW_HEIGHT and floor(h / COMP_ROW_HEIGHT) or 8
    local need_scroll = #list > visible

    if comp_scroll then
        FauxScrollFrame_Update(comp_scroll, #list, visible, COMP_ROW_HEIGHT)
    end
    local offset = comp_scroll and FauxScrollFrame_GetOffset(comp_scroll) or 0
    local right_inset = need_scroll and -16 or 0

    local p = get_purchase_state()
    local busy_other = (p.state ~= PURCHASE_IDLE) or (aux.bid_in_progress and aux.bid_in_progress())

    while #comp_rows < visible do
        create_comp_row(#comp_rows + 1)
    end

    for i = 1, #comp_rows do
        local row_frame = comp_rows[i]
        local data = i <= visible and list[i + offset] or nil
        row_frame._data = data
        if not data then
            row_frame:Hide()
        else
            row_frame:SetPoint('TOPRIGHT', comp_list_content, 'TOPRIGHT', right_inset, -(i - 1) * COMP_ROW_HEIGHT)
            row_frame.icon:SetTexture(data.texture or 134400)
            row_frame.name_text:SetText(data.display_name or data.name)

            local inv_str = data.have .. ' / ' .. data.required
            if data.need == 0 then
                row_frame.have_text:SetText(aux.color.green(inv_str))
                row_frame.need_text:SetText(aux.color.green('0'))
                row_frame.cost_text:SetText(aux.color.green('-'))
                row_frame.buy_button:Hide()
                row_frame.done_label:Show()
            else
                row_frame.have_text:SetText(data.have > 0 and aux.color.yellow(inv_str) or aux.color.label.enabled(inv_str))
                row_frame.need_text:SetText(tostring(data.need))
                row_frame.done_label:Hide()
                row_frame.buy_button:Show()

                local is_this_quoting = p.state == PURCHASE_QUOTING and p.item_id == data.item_id
                local is_this_quoted = p.state == PURCHASE_QUOTED and p.item_id == data.item_id
                local is_this_buying = p.state == PURCHASE_BUYING and p.item_id == data.item_id
                local is_this_confirm = p.item_confirm and p.item_confirm.item_id == data.item_id

                if data.status == 'scanning' then
                    row_frame.cost_text:SetText(data.buy_cost and aux.color.label.disabled('~' .. plain_money(data.buy_cost)) or aux.color.label.disabled('Reading...'))
                    style_row_button(row_frame.buy_button, 'default', 'Loading...', false)
                elseif data.status == 'vendor' then
                    row_frame.cost_text:SetText(aux.color.yellow('Vendor ' .. plain_money(data.vendor_total)))
                    if data.ah_available > 0 and data.buy_qty > 0 then
                        local can = not busy_other and (data.ah_total or 0) <= GetMoney()
                        if is_this_quoting then
                            style_row_button(row_frame.buy_button, 'default', 'Pricing...', false)
                        elseif is_this_quoted or is_this_confirm then
                            style_row_button(row_frame.buy_button, 'confirm', 'Confirm', true)
                        elseif is_this_buying then
                            style_row_button(row_frame.buy_button, 'confirm', 'Buying...', false)
                        else
                            style_row_button(row_frame.buy_button, 'default', 'Buy ' .. data.buy_qty .. ' AH', can)
                        end
                    else
                        style_row_button(row_frame.buy_button, 'default', 'Vendor', false)
                    end
                elseif data.status == 'ah' and data.buy_qty > 0 then
                    local cost_str = data.buy_cost and plain_money(data.buy_cost) or '-'
                    if data.short then cost_str = cost_str .. aux.color.yellow('!') end
                    row_frame.cost_text:SetText(cost_str)
                    if is_this_quoting then
                        style_row_button(row_frame.buy_button, 'primary', 'Pricing...', false)
                    elseif is_this_quoted or is_this_confirm then
                        style_row_button(row_frame.buy_button, 'confirm', 'Confirm', true)
                    elseif is_this_buying then
                        style_row_button(row_frame.buy_button, 'confirm', 'Buying...', false)
                    else
                        local can = not busy_other and (data.buy_cost or 0) <= GetMoney()
                        style_row_button(row_frame.buy_button, 'primary', 'Buy ' .. data.buy_qty, can)
                    end
                else
                    row_frame.cost_text:SetText(aux.color.red('Not listed'))
                    style_row_button(row_frame.buy_button, 'default', 'Not listed', false)
                end
            end

            row_frame:Show()
        end
    end
end

if comp_scroll then
    comp_scroll:SetScript('OnVerticalScroll', function(self, offset)
        FauxScrollFrame_OnVerticalScroll(self, offset, COMP_ROW_HEIGHT, update_component_rows)
    end)
end
comp_list_content:SetScript('OnSizeChanged', function()
    if detail:IsShown() then update_component_rows() end
end)

local function refresh_left()
    local c = saved()
    local profs = player_professions()
    local options = {'All professions'}
    prof_option_ids = {'all'}
    local selected_idx = 1
    for _, prof in ipairs(profs) do
        local label = prof.scanned and (prof.name .. ' (' .. prof.recipe_count .. ')') or (prof.name .. ' (open once)')
        tinsert(options, label)
        tinsert(prof_option_ids, prof.id)
        if c.profession == prof.id then
            selected_idx = #options
        end
    end
    prof_dropdown:SetOptions(options)
    if prof_dropdown:GetIndex() ~= selected_idx then
        prof_dropdown:SetIndex(selected_idx)
    end

    if not min_profit_input:HasFocus() then
        local txt = money.to_string(c.min_profit or 1, nil, true, nil, true)
        if min_profit_input:GetText() ~= txt then
            min_profit_input:SetText(txt)
        end
    end

    if is_scanning_all() then
        scan_button:SetText('Stop')
    else
        scan_button:SetText('Scan Prices')
    end

    local sort_col, desc = get_sort()
    local arrow = desc and ' v' or ' ^'
    recipe_col_info[1].name = 'Recipe' .. (sort_col == 'name' and arrow or '')
    recipe_col_info[2].name = 'Profit' .. (sort_col == 'profit' and arrow or '')
    recipe_col_info[3].name = 'Margin' .. (sort_col == 'margin' and arrow or '')
    recipe_listing:SetColInfo(recipe_col_info)
    wire_header_sorts()

    local list = profitable_recipes()
    local rows = {}
    for _, entry in ipairs(list) do
        local label = entry.display_name .. (entry.output_count > 1 and (' ×' .. entry.output_count) or '')
        tinsert(rows, {
            entry = entry,
            cols = {
                {value = label},
                {value = plain_money(entry.profit, aux.color.green)},
                {value = aux.color.green(format('+%d%%', floor(entry.margin + .5)))},
            },
        })
    end
    recipe_listing:SetData(rows)

    local rc = recipe_counts()
    local prog = scan_progress()
    if prog then
        left_status:SetText(format('Scanning AH prices (%d of %d)...', prog.done, prog.total))
    elseif rc.total == 0 then
        left_status:SetText('No recipes cached yet')
    else
        local msg = format('%d profitable of %d recipes', rc.profitable, rc.total)
        if rc.unpriced > 0 then
            msg = msg .. format(' (%d unpriced)', rc.unpriced)
        end
        left_status:SetText(msg)
    end

    if #list == 0 then
        local unscanned = {}
        for _, prof in ipairs(profs) do
            if not prof.scanned then tinsert(unscanned, prof.name) end
        end
        if rc.total == 0 and #unscanned > 0 then
            left_empty:SetText('Open ' .. table.concat(unscanned, ' or ') .. ' once so aux can read your learned recipes.')
        elseif rc.total == 0 then
            left_empty:SetText('Open a crafting profession window once so aux can read your learned recipes.')
        elseif rc.unpriced == rc.total then
            left_empty:SetText('No auction house prices yet.\nClick Scan Prices or run a Full scan.')
        else
            left_empty:SetText('No profitable recipes match.\nTry Scan Prices or lower Min profit.')
        end
        left_empty:Show()
    else
        left_empty:Hide()
    end
end

local function refresh_right()
    local sel = selected_recipe()
    local plan = selected_component_plan()
    if not sel or not plan then
        right_title:SetText('Crafting')
        local profs = player_professions()
        local unscanned = {}
        for _, prof in ipairs(profs) do
            if not prof.scanned then tinsert(unscanned, prof.name) end
        end
        if #unscanned > 0 then
            empty_body:SetText('Open ' .. table.concat(unscanned, ', ') .. ' once to load your recipes, then click any profitable recipe on the left to buy its components here.')
        else
            empty_body:SetText('Click any profitable recipe on the left to see its required components, your current inventory counts, and buy what you need directly from this page.')
        end
        right_status:SetText('')
        detail:Hide()
        empty_panel:Show()
        return
    end

    empty_panel:Hide()
    detail:Show()

    right_title:SetText(sel.prof_name ~= '' and (sel.prof_name .. ' — Craft & Buy') or 'Craft & Buy')
    if is_scanning_recipe() then
        right_status:SetText('Reading live auction house listings...')
    else
        right_status:SetText('Live auction house listings')
    end

    item_icon:SetTexture(sel.texture or 134400)
    local title_str = sel.display_name .. (sel.output_count > 1 and ('  ' .. aux.color.label.enabled('(makes ' .. sel.output_count .. ')')) or '')
    item_title:SetText(title_str)

    local sub_parts = {}
    if sel.cost then tinsert(sub_parts, '1 craft cost ' .. plain_money(sel.cost)) end
    if sel.net then tinsert(sub_parts, 'sells ' .. plain_money(sel.net) .. ' after cut') end
    if sel.profit then
        local c = sel.profit >= 0 and aux.color.green or aux.color.red
        tinsert(sub_parts, c((sel.profit >= 0 and 'profit ' or 'loss ') .. plain_money(abs(sel.profit), c)))
    end
    item_sub:SetText(table.concat(sub_parts, '  ·  '))

    local cc = plan.craft_count
    local b_str = 'Batch (' .. cc .. '): cost ' .. plain_money(plan.full_cost)
        .. (plan.full_missing > 0 and aux.color.label.disabled('+') or '')
    if plan.sell_net then
        b_str = b_str .. '  ·  sells ' .. plain_money(plan.sell_net) .. ' after cut'
        if plan.batch_profit then
            if plan.batch_profit >= 0 then
                b_str = b_str .. '  ·  ' .. aux.color.green('profit ' .. plain_money(plan.batch_profit, aux.color.green))
            else
                b_str = b_str .. '  ·  ' .. aux.color.red('loss ' .. plain_money(-plan.batch_profit, aux.color.red))
            end
        end
    end
    batch_line:SetText(b_str)

    local cc_text = tostring(cc)
    if not craft_input:HasFocus() and craft_input:GetText() ~= cc_text then
        craft_input:SetText(cc_text)
        if craft_input.overlay then craft_input.overlay:SetText(cc_text) end
    end
    if cc <= 1 then minus_button:Disable() else minus_button:Enable() end
    if cc >= MAX_CRAFTS then plus_button:Disable() else plus_button:Enable() end

    update_component_rows()

    if plan.ah_remaining == 0 and plan.vendor_remaining == 0 and plan.missing_count == 0 and not is_scanning_recipe() then
        totals_text:SetText(aux.color.green('All components ready for ' .. cc .. (cc == 1 and ' craft!' or ' crafts!')))
    else
        local tparts = {}
        if plan.still_to_buy_ah > 0 then
            tinsert(tparts, 'AH ' .. plain_money(plan.still_to_buy_ah) .. ' (' .. plan.ah_remaining .. ')')
        end
        if plan.still_to_buy_vendor > 0 then
            tinsert(tparts, 'Vendor ' .. plain_money(plan.still_to_buy_vendor) .. ' (' .. plan.vendor_remaining .. ')')
        end
        if plan.missing_count > 0 then
            tinsert(tparts, aux.color.red(plan.missing_count .. ' not listed'))
        end
        totals_text:SetText(#tparts > 0 and ('Still to buy: ' .. table.concat(tparts, '  ·  ')) or 'Checking live listings...')
    end

    local msg, col = get_status()
    if msg then
        feedback_text:SetText(msg)
        gui.text_color(feedback_text, col or aux.color.label.enabled)
    else
        feedback_text:SetText('Click Buy beside any component to purchase only the extra units needed.')
        gui.text_color(feedback_text, aux.color.label.enabled)
    end
end

function M.refresh()
    if not frame:IsShown() then return end
    refresh_left()
    refresh_right()
end

on_change(refresh)
