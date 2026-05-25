-- StarUI | Roblox Exploit UI Library
-- Usage:
--   local UI  = loadstring(...)()
--   local win = UI.Window("My Script")
--   local tab = win:Tab("Main")
--   tab:Toggle("ESP",    false, function(v) CFG.esp = v end)
--   tab:Slider("Speed",  16, 0, 500, function(v) ... end)
--   tab:Button("Kill",   function() ... end)
--   tab:Dropdown("Mode", {"A","B"}, function(v) ... end)
--   tab:Textbox("Name",  "default", function(v) ... end)
--   tab:Keybind("Aim",   Enum.KeyCode.Q, function(k) ... end)
--   tab:Colorpicker("Col", Color3.fromRGB(255,0,0), function(c) ... end)
--   tab:Label("Section Header")
--   win:Notify("Done!", 3)

local UIS   = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local Plrs  = game:GetService("Players")

-- ── Theme ─────────────────────────────────────────────────────────────────────
local T = {
    Bg          = Color3.fromRGB(16, 16, 22),
    TitleBg     = Color3.fromRGB(22, 22, 30),
    Accent      = Color3.fromRGB(108, 84, 230),
    Element     = Color3.fromRGB(26, 26, 36),
    ElementHov  = Color3.fromRGB(34, 34, 48),
    TabBg       = Color3.fromRGB(20, 20, 28),
    TabActive   = Color3.fromRGB(28, 28, 40),
    PopupBg     = Color3.fromRGB(20, 20, 28),
    Track       = Color3.fromRGB(44, 44, 60),
    Text        = Color3.fromRGB(220, 220, 232),
    TextDim     = Color3.fromRGB(120, 120, 140),
    On          = Color3.fromRGB(72, 196, 116),
    Off         = Color3.fromRGB(190, 60, 60),
    Divider     = Color3.fromRGB(36, 36, 52),
    White       = Color3.fromRGB(255, 255, 255),
}

-- ── Helpers ───────────────────────────────────────────────────────────────────
local function tw(obj, props, t)
    Tween:Create(obj, TweenInfo.new(t or 0.14, Enum.EasingStyle.Quad), props):Play()
end

local function corner(p, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 6)
    c.Parent = p
end

local function pad(p, px)
    local u = UDim.new(0, px)
    local pd = Instance.new("UIPadding")
    pd.PaddingTop, pd.PaddingBottom, pd.PaddingLeft, pd.PaddingRight = u, u, u, u
    pd.Parent = p
end

local function newFrame(parent, size, pos, color, zi)
    local f = Instance.new("Frame")
    f.Size            = size or UDim2.new(1, 0, 1, 0)
    f.Position        = pos  or UDim2.new(0, 0, 0, 0)
    f.BackgroundColor3 = color or T.Element
    f.BorderSizePixel = 0
    if zi then f.ZIndex = zi end
    f.Parent = parent
    return f
end

local function newLabel(parent, text, size, color, xalign, zi)
    local l = Instance.new("TextLabel")
    l.Size            = UDim2.new(1, 0, 1, 0)
    l.BackgroundTransparency = 1
    l.Text            = text or ""
    l.TextSize        = size or 12
    l.Font            = Enum.Font.GothamMedium
    l.TextColor3      = color or T.Text
    l.TextXAlignment  = xalign or Enum.TextXAlignment.Left
    l.TextTruncate    = Enum.TextTruncate.AtEnd
    if zi then l.ZIndex = zi end
    l.Parent = parent
    return l
end

-- ── Library ───────────────────────────────────────────────────────────────────
local StarUI = {}

function StarUI.Window(title)
    local holder = (gethui and gethui()) or Plrs.LocalPlayer:FindFirstChildWhichIsA("PlayerGui")

    local sg = Instance.new("ScreenGui")
    sg.Name             = "StarUI"
    sg.ResetOnSpawn     = false
    sg.ZIndexBehavior   = Enum.ZIndexBehavior.Sibling
    sg.Parent           = holder

    -- ── Main frame ────────────────────────────────────────────────────────────
    local main = newFrame(sg, UDim2.new(0, 430, 0, 490), UDim2.new(0.5, -215, 0.5, -245), T.Bg)
    main.ClipsDescendants = true
    corner(main, 8)

    -- ── Title bar ─────────────────────────────────────────────────────────────
    local titleBar = newFrame(main, UDim2.new(1, 0, 0, 38), nil, T.TitleBg)

    newFrame(titleBar, UDim2.new(1, 0, 0, 2), UDim2.new(0, 0, 1, -2), T.Accent).ZIndex = 2

    local titleLbl = newLabel(titleBar, title, 13, T.Text)
    titleLbl.Size     = UDim2.new(1, -80, 1, 0)
    titleLbl.Position = UDim2.new(0, 12, 0, 0)
    titleLbl.Font     = Enum.Font.GothamBold

    local function headerBtn(xOff, bg, txt)
        local b = Instance.new("TextButton")
        b.Size             = UDim2.new(0, 26, 0, 18)
        b.Position         = UDim2.new(1, xOff, 0.5, -9)
        b.BackgroundColor3 = bg
        b.Text             = txt
        b.TextColor3       = T.Text
        b.Font             = Enum.Font.GothamBold
        b.TextSize         = 13
        b.BorderSizePixel  = 0
        b.Parent           = titleBar
        corner(b, 4)
        return b
    end

    local closeBtn = headerBtn(-30, Color3.fromRGB(190, 55, 55), "×")
    local minBtn   = headerBtn(-60, T.Element, "–")
    closeBtn.MouseButton1Click:Connect(function() sg:Destroy() end)

    local minimized = false
    minBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        tw(main, { Size = minimized and UDim2.new(0, 430, 0, 38) or UDim2.new(0, 430, 0, 490) }, 0.2)
    end)

    -- ── Drag ──────────────────────────────────────────────────────────────────
    do
        local drag, ds, sp
        titleBar.InputBegan:Connect(function(i)
            if i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
            drag = true; ds = i.Position; sp = main.Position
        end)
        UIS.InputChanged:Connect(function(i)
            if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
                local d = i.Position - ds
                main.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
            end
        end)
        UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
        end)
    end

    -- ── Tab bar ───────────────────────────────────────────────────────────────
    local tabBar  = newFrame(main, UDim2.new(1, 0, 0, 32), UDim2.new(0, 0, 0, 38), T.TabBg)
    local tabList = Instance.new("UIListLayout")
    tabList.FillDirection = Enum.FillDirection.Horizontal
    tabList.SortOrder     = Enum.SortOrder.LayoutOrder
    tabList.Parent        = tabBar

    -- ── Content area ──────────────────────────────────────────────────────────
    local content = newFrame(main, UDim2.new(1, 0, 1, -70), UDim2.new(0, 0, 0, 70))
    content.BackgroundTransparency = 1
    content.ClipsDescendants       = true

    local activeTab = nil
    local tabCount  = 0

    -- ── Window object ─────────────────────────────────────────────────────────
    local win = {}

    function win:Tab(name)
        tabCount += 1
        local myOrder = tabCount

        -- Tab button
        local tabBtn = Instance.new("TextButton")
        tabBtn.Size             = UDim2.new(0, 80, 1, 0)
        tabBtn.BackgroundColor3 = T.TabBg
        tabBtn.BorderSizePixel  = 0
        tabBtn.Text             = name
        tabBtn.TextColor3       = T.TextDim
        tabBtn.Font             = Enum.Font.GothamMedium
        tabBtn.TextSize         = 11
        tabBtn.LayoutOrder      = myOrder
        tabBtn.Parent           = tabBar

        local underline = newFrame(tabBtn, UDim2.new(1, 0, 0, 2), UDim2.new(0, 0, 1, -2), T.Accent)
        underline.Visible = false

        -- Scrolling content for this tab
        local scroll = Instance.new("ScrollingFrame")
        scroll.Size                = UDim2.new(1, 0, 1, 0)
        scroll.BackgroundTransparency = 1
        scroll.BorderSizePixel     = 0
        scroll.ScrollBarThickness  = 3
        scroll.ScrollBarImageColor3 = T.Accent
        scroll.CanvasSize          = UDim2.new(0, 0, 0, 0)
        scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        scroll.Visible             = false
        scroll.Parent              = content
        pad(scroll, 8)

        local rowList = Instance.new("UIListLayout")
        rowList.SortOrder = Enum.SortOrder.LayoutOrder
        rowList.Padding   = UDim.new(0, 4)
        rowList.Parent    = scroll

        local thisTab = { scroll = scroll, btn = tabBtn, underline = underline }

        local function activate()
            if activeTab and activeTab ~= thisTab then
                activeTab.scroll.Visible    = false
                activeTab.underline.Visible = false
                tw(activeTab.btn, { TextColor3 = T.TextDim, BackgroundColor3 = T.TabBg })
            end
            activeTab             = thisTab
            scroll.Visible        = true
            underline.Visible     = true
            tw(tabBtn, { TextColor3 = T.Text, BackgroundColor3 = T.TabActive })
        end
        tabBtn.MouseButton1Click:Connect(activate)
        if myOrder == 1 then activate() end

        -- ── Row helpers ───────────────────────────────────────────────────────
        local rowOrder = 0
        local function nextOrder() rowOrder += 1; return rowOrder end

        local function makeRow(h)
            local r = newFrame(scroll, UDim2.new(1, 0, 0, h or 32), nil, T.Element)
            r.LayoutOrder = nextOrder()
            corner(r, 5)
            return r
        end

        -- ── Tab object ────────────────────────────────────────────────────────
        local tab = {}

        -- Label / separator
        function tab:Label(text)
            local r = newFrame(scroll, UDim2.new(1, 0, 0, 22))
            r.BackgroundTransparency = 1
            r.LayoutOrder = nextOrder()
            local lbl = newLabel(r, "  " .. text, 10, T.TextDim)
            lbl.Size = UDim2.new(1, 0, 1, -6)
            newFrame(r, UDim2.new(1, 0, 0, 1), UDim2.new(0, 0, 1, -1), T.Divider)
        end

        -- Toggle
        function tab:Toggle(text, default, callback)
            local state = default == true
            local r     = makeRow(32)

            local lbl = newLabel(r, text, 12)
            lbl.Size     = UDim2.new(1, -52, 1, 0)
            lbl.Position = UDim2.new(0, 10, 0, 0)

            local track = newFrame(r, UDim2.new(0, 34, 0, 16), UDim2.new(1, -44, 0.5, -8), T.Off)
            corner(track, 8)

            local knob = newFrame(track, UDim2.new(0, 12, 0, 12), UDim2.new(0, 2, 0.5, -6), T.White)
            corner(knob, 6)

            local function refresh(instant)
                local fn = instant and function(o, p) for k, v in pairs(p) do o[k] = v end end or tw
                fn(track, { BackgroundColor3 = state and T.On or T.Off })
                fn(knob,  { Position = state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6) })
            end
            refresh(true)

            local hit = Instance.new("TextButton")
            hit.Size                = UDim2.new(1, 0, 1, 0)
            hit.BackgroundTransparency = 1
            hit.Text                = ""
            hit.Parent              = r
            hit.MouseButton1Click:Connect(function()
                state = not state
                refresh()
                if callback then callback(state) end
            end)

            local handle = {}
            function handle:Set(v) state = v == true; refresh() end
            function handle:Get() return state end
            return handle
        end

        -- Button
        function tab:Button(text, callback)
            local r = makeRow(32)

            local btn = Instance.new("TextButton")
            btn.Size                = UDim2.new(1, 0, 1, 0)
            btn.BackgroundTransparency = 1
            btn.Text                = text
            btn.TextColor3          = T.Text
            btn.Font                = Enum.Font.GothamMedium
            btn.TextSize            = 12
            btn.BorderSizePixel     = 0
            btn.Parent              = r

            btn.MouseEnter:Connect(function()  tw(r, { BackgroundColor3 = T.ElementHov }) end)
            btn.MouseLeave:Connect(function()  tw(r, { BackgroundColor3 = T.Element    }) end)
            btn.MouseButton1Click:Connect(function()
                tw(r, { BackgroundColor3 = T.Accent })
                task.delay(0.15, function() tw(r, { BackgroundColor3 = T.Element }) end)
                if callback then task.spawn(callback) end
            end)
        end

        -- Slider
        function tab:Slider(text, default, min, max, callback)
            local value = math.clamp(math.round(default or min), min, max)
            local r     = makeRow(50)

            local top = newFrame(r, UDim2.new(1, -20, 0, 18), UDim2.new(0, 10, 0, 6))
            top.BackgroundTransparency = 1
            newLabel(top, text, 11)

            local valLbl = newLabel(top, tostring(value), 11, T.TextDim, Enum.TextXAlignment.Right)

            local track = newFrame(r, UDim2.new(1, -20, 0, 6), UDim2.new(0, 10, 0, 34), T.Track)
            corner(track, 3)

            local fill = newFrame(track, UDim2.new((value - min) / (max - min), 0, 1, 0), nil, T.Accent)
            corner(fill, 3)

            local knob = newFrame(track, UDim2.new(0, 10, 0, 10),
                UDim2.new((value - min) / (max - min), -5, 0.5, -5), T.White)
            knob.ZIndex = 3
            corner(knob, 5)

            local function set(v)
                value = math.clamp(math.round(v), min, max)
                local f = (value - min) / (max - min)
                tw(fill, { Size     = UDim2.new(f, 0, 1, 0) },        0.05)
                tw(knob, { Position = UDim2.new(f, -5, 0.5, -5) },    0.05)
                valLbl.Text = tostring(value)
                if callback then callback(value) end
            end

            local sliding = false
            local hit = Instance.new("TextButton")
            hit.Size                = UDim2.new(1, 0, 1, 0)
            hit.BackgroundTransparency = 1
            hit.Text                = ""
            hit.ZIndex              = 4
            hit.Parent              = track
            hit.MouseButton1Down:Connect(function() sliding = true end)
            UIS.InputEnded:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 then sliding = false end
            end)
            UIS.InputChanged:Connect(function(i)
                if not sliding or i.UserInputType ~= Enum.UserInputType.MouseMovement then return end
                local rel = math.clamp((i.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                set(min + rel * (max - min))
            end)

            local handle = {}
            function handle:Set(v) set(v) end
            function handle:Get() return value end
            return handle
        end

        -- Dropdown (list parented to sg to escape ClipsDescendants)
        function tab:Dropdown(text, options, callback)
            local selected = options[1]
            local open     = false
            local r        = makeRow(32)

            local lbl = newLabel(r, text, 12)
            lbl.Size     = UDim2.new(0.48, -10, 1, 0)
            lbl.Position = UDim2.new(0, 10, 0, 0)

            local selBtn = Instance.new("TextButton")
            selBtn.Size             = UDim2.new(0.52, -10, 0, 22)
            selBtn.Position         = UDim2.new(0.48, 0, 0.5, -11)
            selBtn.BackgroundColor3 = T.PopupBg
            selBtn.BorderSizePixel  = 0
            selBtn.Text             = selected or "–"
            selBtn.TextColor3       = T.Text
            selBtn.Font             = Enum.Font.Gotham
            selBtn.TextSize         = 11
            selBtn.Parent           = r
            corner(selBtn, 4)

            local arrow = newLabel(selBtn, "▾", 10, T.TextDim, Enum.TextXAlignment.Right)
            arrow.Size = UDim2.new(0, 18, 1, 0)

            local listH = math.min(#options, 6) * 24
            local popup = newFrame(sg, UDim2.new(0, 100, 0, listH), nil, T.PopupBg, 20)
            popup.Visible = false
            corner(popup, 4)

            local pList = Instance.new("UIListLayout")
            pList.SortOrder = Enum.SortOrder.LayoutOrder
            pList.Parent    = popup

            for i, opt in ipairs(options) do
                local ob = Instance.new("TextButton")
                ob.Size                = UDim2.new(1, 0, 0, 24)
                ob.BackgroundTransparency = 1
                ob.Text                = opt
                ob.TextColor3          = T.TextDim
                ob.Font                = Enum.Font.Gotham
                ob.TextSize            = 11
                ob.LayoutOrder         = i
                ob.ZIndex              = 21
                ob.Parent              = popup
                ob.MouseEnter:Connect(function()  ob.TextColor3 = T.Text    end)
                ob.MouseLeave:Connect(function()  ob.TextColor3 = T.TextDim end)
                ob.MouseButton1Click:Connect(function()
                    selected      = opt
                    selBtn.Text   = opt
                    open          = false
                    popup.Visible = false
                    if callback then callback(opt) end
                end)
            end

            selBtn.MouseButton1Click:Connect(function()
                open = not open
                if open then
                    local abs = selBtn.AbsolutePosition
                    local sz  = selBtn.AbsoluteSize
                    popup.Position = UDim2.new(0, abs.X, 0, abs.Y + sz.Y + 2)
                    popup.Size     = UDim2.new(0, sz.X, 0, listH)
                end
                popup.Visible = open
            end)

            UIS.InputBegan:Connect(function(i)
                if open and i.UserInputType == Enum.UserInputType.MouseButton1 then
                    task.defer(function()
                        open = false; popup.Visible = false
                    end)
                end
            end)

            local handle = {}
            function handle:Set(v) selected = v; selBtn.Text = v end
            function handle:Get() return selected end
            return handle
        end

        -- Textbox
        function tab:Textbox(text, placeholder, callback)
            local r = makeRow(32)

            local lbl = newLabel(r, text, 12)
            lbl.Size     = UDim2.new(0.48, -10, 1, 0)
            lbl.Position = UDim2.new(0, 10, 0, 0)

            local box = Instance.new("TextBox")
            box.Size              = UDim2.new(0.52, -10, 0, 22)
            box.Position          = UDim2.new(0.48, 0, 0.5, -11)
            box.BackgroundColor3  = T.PopupBg
            box.BorderSizePixel   = 0
            box.Text              = ""
            box.PlaceholderText   = placeholder or ""
            box.TextColor3        = T.Text
            box.PlaceholderColor3 = T.TextDim
            box.Font              = Enum.Font.Gotham
            box.TextSize          = 11
            box.ClearTextOnFocus  = false
            box.Parent            = r
            corner(box, 4)
            pad(box, 5)

            box.FocusLost:Connect(function()
                if callback then callback(box.Text) end
            end)

            local handle = {}
            function handle:Set(v) box.Text = tostring(v) end
            function handle:Get() return box.Text end
            return handle
        end

        -- Keybind
        function tab:Keybind(text, default, callback)
            local key       = default
            local listening = false
            local r         = makeRow(32)

            local lbl = newLabel(r, text, 12)
            lbl.Size     = UDim2.new(1, -100, 1, 0)
            lbl.Position = UDim2.new(0, 10, 0, 0)

            local keyBtn = Instance.new("TextButton")
            keyBtn.Size             = UDim2.new(0, 82, 0, 22)
            keyBtn.Position         = UDim2.new(1, -92, 0.5, -11)
            keyBtn.BackgroundColor3 = T.PopupBg
            keyBtn.BorderSizePixel  = 0
            keyBtn.Text             = key and key.Name or "None"
            keyBtn.TextColor3       = T.Text
            keyBtn.Font             = Enum.Font.Gotham
            keyBtn.TextSize         = 11
            keyBtn.Parent           = r
            corner(keyBtn, 4)

            keyBtn.MouseButton1Click:Connect(function()
                listening         = true
                keyBtn.Text       = "..."
                keyBtn.TextColor3 = T.Accent
            end)

            UIS.InputBegan:Connect(function(inp)
                if not listening or inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
                listening         = false
                key               = inp.KeyCode
                keyBtn.Text       = key.Name
                keyBtn.TextColor3 = T.Text
                if callback then callback(key) end
            end)

            local handle = {}
            function handle:Get() return key end
            return handle
        end

        -- Color picker (RGB inputs + swatch)
        function tab:Colorpicker(text, default, callback)
            local color = default or Color3.fromRGB(255, 80, 80)
            local r     = makeRow(32)

            local lbl = newLabel(r, text, 12)
            lbl.Size     = UDim2.new(1, -118, 1, 0)
            lbl.Position = UDim2.new(0, 10, 0, 0)

            local swatch = newFrame(r, UDim2.new(0, 26, 0, 18), UDim2.new(1, -110, 0.5, -9), color)
            corner(swatch, 4)

            local channels = {"R", "G", "B"}
            local boxes    = {}
            local function getRGB()
                return
                    math.clamp(tonumber(boxes[1].Text) or 0, 0, 255),
                    math.clamp(tonumber(boxes[2].Text) or 0, 0, 255),
                    math.clamp(tonumber(boxes[3].Text) or 0, 0, 255)
            end

            for i = 1, 3 do
                local bx = Instance.new("TextBox")
                bx.Size             = UDim2.new(0, 26, 0, 18)
                bx.Position         = UDim2.new(1, -80 + (i-1)*28, 0.5, -9)
                bx.BackgroundColor3 = T.PopupBg
                bx.BorderSizePixel  = 0
                bx.TextColor3       = T.Text
                bx.Font             = Enum.Font.Gotham
                bx.TextSize         = 10
                bx.ClearTextOnFocus = false
                bx.Parent           = r
                corner(bx, 3)
                boxes[i] = bx

                local ch = i == 1 and color.R or i == 2 and color.G or color.B
                bx.Text = tostring(math.round(ch * 255))

                bx.FocusLost:Connect(function()
                    local rv, gv, bv = getRGB()
                    boxes[1].Text = tostring(rv)
                    boxes[2].Text = tostring(gv)
                    boxes[3].Text = tostring(bv)
                    color = Color3.fromRGB(rv, gv, bv)
                    swatch.BackgroundColor3 = color
                    if callback then callback(color) end
                end)
            end

            local handle = {}
            function handle:Set(c)
                color = c
                swatch.BackgroundColor3 = c
                boxes[1].Text = tostring(math.round(c.R * 255))
                boxes[2].Text = tostring(math.round(c.G * 255))
                boxes[3].Text = tostring(math.round(c.B * 255))
            end
            function handle:Get() return color end
            return handle
        end

        return tab
    end

    -- Toast notification
    function win:Notify(msg, duration)
        duration = duration or 3
        local toast = newFrame(sg, UDim2.new(0, 260, 0, 36),
            UDim2.new(1, -270, 1, 10), T.TitleBg, 30)
        toast.BackgroundTransparency = 1
        corner(toast, 6)
        pad(toast, 8)

        local accent = newFrame(toast, UDim2.new(0, 2, 1, -16), UDim2.new(0, 0, 0.5, -8), T.Accent, 31)
        corner(accent, 1)

        newLabel(toast, "  " .. msg, 11, T.Text, Enum.TextXAlignment.Left, 31)

        tw(toast, { BackgroundTransparency = 0, Position = UDim2.new(1, -270, 1, -46) }, 0.2)
        task.delay(duration, function()
            tw(toast, { BackgroundTransparency = 1, Position = UDim2.new(1, -270, 1, 10) }, 0.2)
            task.delay(0.25, function() toast:Destroy() end)
        end)
    end

    return win
end

return StarUI
