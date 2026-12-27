-- Individual To-do : a personal to-do list stored only on this client.
-- Settings (toggle key, items per page, size, opacity) are in the Mods screen.
-- Click the input field and type. Press Enter or the Add button to add an item.
-- Click [ ] to tick an item, click x to delete it. Drag the header to move the window.
-- Use the arrows at the bottom to change pages.
-- Console commands: todo_add("..."), todo_done(n), todo_del(n)  (n = index in the whole list)
-- All images and fonts come from the game.

local G = GLOBAL

-- Player settings from the Mods screen (with fallback defaults)
local TOGGLE_KEY = GetModConfigData("toggle_key") or G.KEY_L
local VISIBLE_ROWS = GetModConfigData("rows") or 3
local UI_SIZE = GetModConfigData("size") or 1
local OPACITY = GetModConfigData("opacity") or 1

local SAVE_NAME = "client_todo_list_v2"
local MAX_ITEMS = 50
local ROW_H = 40
local PANEL_W = 440
local MARGIN = 60             -- inner margin from the frame edge (UI units, before size scaling)
local HEADER_H = 115
local FOOTER_H = 50
local PANEL_H = HEADER_H + VISIBLE_ROWS * ROW_H + FOOTER_H
local INK = { 1, 1, 1, 1 }
local DIM = { 0.75, 0.75, 0.75, 1 }

-- Input field and Add button (top)
local FIELD_W, FIELD_H = 240, 38
local FIELD_X, FIELD_Y = MARGIN, -85
local ADD_W = 70
local ADD_X = MARGIN + FIELD_W + 10

-- List rows
local CHECK_X = MARGIN
local LABEL_X, LABEL_W = 95, 250
local DEL_X = PANEL_W - MARGIN - 26

local ROOT_X, ROOT_Y = 30, -200

local items = {}
local ui = { page = 0 }
local save_name = nil         -- save file of the current world, set by load_items()

-- One list per world. The master shard's session id is the same on the surface and in the caves.
local function get_world_id()
    local net = G.TheWorld and G.TheWorld.net
    local shardstate = net and net.components.shardstate
    local id = shardstate and shardstate:GetMasterSessionId()
    if id == nil or id == "" then
        id = G.TheNet:GetSessionIdentifier()
    end
    return id
end

local function save()
    if not save_name then return end
    local rows = {}
    for _, it in ipairs(items) do
        table.insert(rows, (it.done and "1" or "0") .. "|" .. it.text)
    end
    G.TheSim:SetPersistentString(save_name, table.concat(rows, "\n"), false)
end

local function page_count()
    return math.max(1, math.ceil(#items / VISIBLE_ROWS))
end

local function refresh()
    if not ui.rows then return end
    ui.page = math.max(0, math.min(ui.page, page_count() - 1))
    local base = ui.page * VISIBLE_ROWS
    for i = 1, VISIBLE_ROWS do
        local row = ui.rows[i]
        local it = items[base + i]
        if it then
            local on = it.done
            row.box:SetTextures("images/ui.xml",
                on and "checkbox_on.tex" or "checkbox_off.tex",
                on and "checkbox_on_highlight.tex" or "checkbox_off_highlight.tex",
                on and "checkbox_on_disabled.tex" or "checkbox_off_disabled.tex")
            row.label:SetString(it.text)
            -- strike-through spans the whole row, from the text to the x button
            local w = DEL_X - 6 - LABEL_X
            row.strike:SetSize(w, 4)
            row.strike:SetPosition(LABEL_X + w / 2, row.y)
            if on then row.strike:Show() else row.strike:Hide() end
            row.box:Show()
            row.label:Show()
            row.del:Show()
            row.line:Show()
        else
            row.box:Hide()
            row.label:Hide()
            row.strike:Hide()
            row.del:Hide()
            row.line:Hide()
        end
    end
    if ui.footer then
        local pages = page_count()
        ui.footer:SetString((ui.page + 1) .. " / " .. pages)
        if ui.prev then
            if ui.page > 0 then ui.prev:Enable() else ui.prev:Disable() end
        end
        if ui.next then
            if ui.page < pages - 1 then ui.next:Enable() else ui.next:Disable() end
        end
    end
end

local function add_item(text)
    text = text and text:gsub("^%s+", ""):gsub("%s+$", "") or ""
    if text == "" then return end
    if #items >= MAX_ITEMS then return end
    table.insert(items, { done = false, text = text })
    save()
    refresh()
end

local function toggle_item(n)
    local it = items[n]
    if not it then return end
    it.done = not it.done
    save()
    refresh()
end

local function delete_item(n)
    if not items[n] then return end
    table.remove(items, n)
    save()
    refresh()
end

local function load_items()
    save_name = SAVE_NAME .. "_" .. tostring(get_world_id())
    items = {}
    ui.page = 0
    G.TheSim:GetPersistentString(save_name, function(success, str)
        items = {}
        if success and str and #str > 0 then
            for line in string.gmatch(str, "[^\n]+") do
                local flag, text = string.match(line, "^([01])|(.*)$")
                if text then
                    table.insert(items, { done = flag == "1", text = text })
                end
            end
        end
        refresh()
    end)
end

G.todo_add = add_item
G.todo_done = toggle_item
G.todo_del = delete_item

AddClassPostConstruct("widgets/controls", function(self)
    local Widget = require "widgets/widget"
    local Image = require "widgets/image"
    local Text = require "widgets/text"
    local TextEdit = require "widgets/textedit"
    local ImageButton = require "widgets/imagebutton"

    -- Button made of an Image, a Text label and a transparent click target. (cx, cy) is the button center.
    local function make_button(parent, cx, cy, w, h, atlas, tex, label, onclick, font_size)
        local g = parent:AddChild(Widget("todo_btn"))
        g:SetPosition(cx, cy)

        local bg = g:AddChild(Image(atlas, tex))
        bg:SetSize(w, h)

        -- The game's Text sits slightly low, so nudge it up 5 px
        local TEXT_DY = 5
        local t = nil
        local function set_pressed(on)
            local dy = on and -3 or 0
            bg:SetPosition(0, dy)
            if t then t:SetPosition(0, TEXT_DY + dy) end
        end

        if label then
            t = g:AddChild(Text(G.BODYTEXTFONT, font_size, label))
            t:SetColour(1, 1, 1, 1)
            t:SetPosition(0, TEXT_DY)
        end

        local hit = g:AddChild(Image("images/global.xml", "square.tex"))
        hit:SetSize(w, h)
        hit:SetTint(0, 0, 0, 0)
        hit.OnMouseButton = function(_, button, down)
            if button ~= G.MOUSEBUTTON_LEFT then return false end
            if down then
                if label then set_pressed(true) end
                onclick()
            else
                if label then set_pressed(false) end
            end
            return true
        end
        return g
    end

    -- Main window: anchored to the top-left of the screen, scales with the game HUD, draggable
    local root = self:AddChild(Widget("client_todo_root"))
    root:SetScaleMode(G.SCALEMODE_PROPORTIONAL)
    root:SetHAnchor(G.ANCHOR_LEFT)
    root:SetVAnchor(G.ANCHOR_TOP)
    root:SetPosition(ROOT_X, ROOT_Y)
    root:Hide()
    ui.root = root

    -- content holds the player's size setting (keeps root's SCALEMODE untouched)
    local content = root:AddChild(Widget("client_todo_content"))
    content:SetScale(UI_SIZE, UI_SIZE, 1)

    local frame = content:AddChild(Image("images/fepanels.xml", "tallframe.tex"))
    frame:SetSize(PANEL_W + 30, PANEL_H + 30)
    frame:SetPosition(PANEL_W / 2, -PANEL_H / 2)
    frame:SetTint(1, 1, 1, OPACITY)

    local paper = content:AddChild(Image("images/fepanel_fills.xml", "panel_fill_tall.tex"))
    paper:SetSize(PANEL_W, PANEL_H)
    paper:SetPosition(PANEL_W / 2, -PANEL_H / 2)
    paper:SetTint(1, 1, 1, OPACITY)
    paper:MoveToBack()

    -- Header: drag to move the window
    local handle = content:AddChild(Image("images/global.xml", "square.tex"))
    handle:SetSize(PANEL_W, 50)
    handle:SetPosition(PANEL_W / 2, -25)
    handle:SetTint(0, 0, 0, 0)

    local drag = nil
    local input                 -- the TextEdit, created below
    local start_typing = nil    -- frames left before the input field starts editing
    handle.OnMouseButton = function(_, button, down)
        if button ~= G.MOUSEBUTTON_LEFT then return false end
        if down then
            local p = G.TheInput:GetScreenPosition()
            local pos = root:GetPosition()
            drag = { mx = p.x, my = p.y, px = pos.x, py = pos.y }
            root:StartUpdating()
        else
            drag = nil
            root:StopUpdating()
        end
        return true
    end
    root.OnUpdate = function(_)
        -- Start editing only after the mouse button is released. Otherwise the game
        -- treats that release as a click outside the text box and ends editing at once.
        if start_typing and not G.TheInput:IsControlPressed(G.CONTROL_PRIMARY) then
            start_typing = start_typing - 1
            if start_typing <= 0 then
                start_typing = nil
                input:SetEditing(true)
                root:StopUpdating()
            end
        end
        if not drag then return end
        if not G.TheInput:IsControlPressed(G.CONTROL_PRIMARY) then
            drag = nil
            root:StopUpdating()
            return
        end
        local p = G.TheInput:GetScreenPosition()
        local sw, sh = G.TheSim:GetScreenSize()
        local dx = (p.x - drag.mx) * G.RESOLUTION_X / sw
        local dy = (p.y - drag.my) * G.RESOLUTION_Y / sh
        root:SetPosition(drag.px + dx, drag.py + dy)
    end

    local title = content:AddChild(Text(G.TITLEFONT, 44, "To-do List"))
    title:SetColour(INK[1], INK[2], INK[3], INK[4])
    title:SetPosition(PANEL_W / 2, -35)

    -- Input: a clickable frame with a TextEdit on top
    make_button(content, FIELD_X + FIELD_W / 2, FIELD_Y, FIELD_W, FIELD_H,
        "images/frontend.xml", "textbox_solid_grey.tex", nil, function()
            start_typing = 2
            root:StartUpdating()
        end, 22)

    input = content:AddChild(TextEdit(G.BODYTEXTFONT, 22, ""))
    -- Same mechanism as the chat box: while editing, all keys go to this field and
    -- the character cannot move, attack or use other controls.
    input:SetForceEdit(true)
    input:SetHAlign(G.ANCHOR_LEFT)
    input:SetRegionSize(FIELD_W - 20, 34)
    input:SetPosition(FIELD_X + 10 + (FIELD_W - 20) / 2, FIELD_Y)
    input:SetTextLengthLimit(60)
    input:SetHelpTextEdit("Write something to do...")
    input:SetIdleTextColour(DIM[1], DIM[2], DIM[3], DIM[4])
    input:SetEditTextColour(INK[1], INK[2], INK[3], INK[4])
    input:EnableWordWrap(false)
    ui.input = input

    input.OnTextEntered = function(str)
        add_item(str)
        input:SetString("")
    end

    make_button(content, ADD_X + ADD_W / 2, FIELD_Y, ADD_W, FIELD_H,
        "images/frontend.xml", "button_square.tex", "Add", function()
            add_item(input:GetString())
            input:SetString("")
            input:SetEditing(false)
        end, 22)

    -- List rows (count from the setting)
    ui.rows = {}
    for i = 1, VISIBLE_ROWS do
        local y = -HEADER_H - (i - 1) * ROW_H - ROW_H / 2

        local box = content:AddChild(ImageButton("images/ui.xml", "checkbox_off.tex", "checkbox_off_highlight.tex", "checkbox_off_disabled.tex"))
        box:ForceImageSize(26, 26)
        box:SetFocusScale(1, 1, 1)
        box.image:SetHRegPoint(G.ANCHOR_LEFT)
        box:SetPosition(CHECK_X, y)
        box:SetOnClick(function() toggle_item(ui.page * VISIBLE_ROWS + i) end)

        local label = content:AddChild(Text(G.BODYTEXTFONT, 26, ""))
        label:SetHAlign(G.ANCHOR_LEFT)
        label:SetRegionSize(LABEL_W, 36)
        label:SetColour(INK[1], INK[2], INK[3], INK[4])
        label:SetPosition(LABEL_X + LABEL_W / 2, y)

        local strike = content:AddChild(Image("images/ui.xml", "line_horizontal_3.tex"))
        strike:SetPosition(LABEL_X, y)
        strike:SetTint(0, 0, 0, 1)
        strike:Hide()

        local del = make_button(content, DEL_X + 13, y, 26, 26,
            "images/frontend.xml", "button_square.tex", "x", function()
                delete_item(ui.page * VISIBLE_ROWS + i)
            end, 20)

        local line = content:AddChild(Image("images/ui.xml", "line_horizontal_3.tex"))
        line:SetSize(PANEL_W - 2 * MARGIN, 2)
        line:SetPosition(PANEL_W / 2, y - ROW_H / 2)
        line:SetTint(INK[1], INK[2], INK[3], 0.3)

        ui.rows[i] = { box = box, label = label, strike = strike, del = del, line = line, y = y }
    end

    -- Footer: left/right arrows and page number
    local footer_y = -(HEADER_H + VISIBLE_ROWS * ROW_H + FOOTER_H / 2) + 8

    ui.prev = content:AddChild(ImageButton("images/ui.xml", "arrow2_left.tex", "arrow2_left_over.tex", "arrow_left_disabled.tex", "arrow2_left_down.tex"))
    ui.prev:ForceImageSize(30, 30)
    ui.prev:SetFocusScale(1, 1, 1)
    ui.prev:SetPosition(PANEL_W / 2 - 60, footer_y)
    ui.prev:SetOnClick(function()
        ui.page = ui.page - 1
        refresh()
    end)

    ui.next = content:AddChild(ImageButton("images/ui.xml", "arrow2_right.tex", "arrow2_right_over.tex", "arrow_right_disabled.tex", "arrow2_right_down.tex"))
    ui.next:ForceImageSize(30, 30)
    ui.next:SetFocusScale(1, 1, 1)
    ui.next:SetPosition(PANEL_W / 2 + 60, footer_y)
    ui.next:SetOnClick(function()
        ui.page = ui.page + 1
        refresh()
    end)

    ui.footer = content:AddChild(Text(G.BODYTEXTFONT, 22, ""))
    ui.footer:SetColour(DIM[1], DIM[2], DIM[3], DIM[4])
    ui.footer:SetPosition(PANEL_W / 2, footer_y)

    load_items()

    G.TheInput:AddKeyDownHandler(TOGGLE_KEY, function()
        if G.ThePlayer == nil then return end
        -- Don't toggle while typing in the input field
        if input.editing then return end
        -- Don't toggle while another screen is open (chat, console, menus)
        local screen = G.TheFrontEnd:GetActiveScreen()
        if screen == nil or screen.name ~= "HUD" then return end
        if root:IsVisible() then
            root:Hide()
        else
            root:Show()
        end
    end)
end)
