-- 1 IQ Hub | monochrome cosmic
-- B: toggle UI | R: reload manifest | U: unload all + close hub

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")
local LP = Players.LocalPlayer

-- =================================================================
--  COSMIC UI LIBRARY (monochrome)
-- =================================================================
local CosmicUI = {}
CosmicUI.__index = CosmicUI

local Theme = {
    bgTop      = Color3.fromRGB(11, 12, 17),
    bgBottom   = Color3.fromRGB(4, 5, 8),
    panel      = Color3.fromRGB(12, 13, 19),
    panelHover = Color3.fromRGB(20, 22, 30),
    text       = Color3.fromRGB(255, 255, 255),
    textMid    = Color3.fromRGB(190, 195, 205),
    textDim    = Color3.fromRGB(110, 115, 125),
    line       = Color3.fromRGB(255, 255, 255),
    danger     = Color3.fromRGB(255, 255, 255),
}
CosmicUI.Theme = Theme

local function inst(class, props, parent)
    local i = Instance.new(class)
    if props then
        for k, v in pairs(props) do
            pcall(function() i[k] = v end)
        end
    end
    if parent then i.Parent = parent end
    return i
end

local function corner(p, r)
    return inst("UICorner", { CornerRadius = UDim.new(0, r or 6) }, p)
end

local function hairline(p, transparency)
    return inst("UIStroke", {
        Color = Theme.line,
        Thickness = 1,
        Transparency = transparency or 0.82,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, p)
end

function CosmicUI:CreateWindow(opts)
    opts = opts or {}
    local win = setmetatable({ tabs = {}, currentTab = nil, conns = {} }, CosmicUI)
    win.W = opts.Width or 520
    win.H = opts.Height or 420

    local guiParent
    if type(gethui) == "function" then
        local ok, h = pcall(gethui)
        guiParent = (ok and h) or LP:WaitForChild("PlayerGui")
    else
        guiParent = LP:WaitForChild("PlayerGui")
    end

    win.gui = inst("ScreenGui", {
        Name = opts.Name or "UI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, guiParent)

    win.root = inst("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.new(0, win.W, 0, win.H),
        BackgroundColor3 = Theme.bgTop,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, win.gui)
    corner(win.root, 10)
    inst("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.bgTop),
            ColorSequenceKeypoint.new(1, Theme.bgBottom),
        }),
        Rotation = 90,
    }, win.root)
    hairline(win.root, 0.75)

    -- ================= COSMIC BACKGROUND =================
    local starLayer = inst("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 1,
    }, win.root)

    local band = inst("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.55, 0),
        Size = UDim2.new(2.2, 0, 0, 70),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Rotation = -22,
        ZIndex = 1,
    }, starLayer)
    inst("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0.94),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Rotation = 90,
    }, band)

    local function makeRing(pos, size, period, dir)
        local ring = inst("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = pos,
            Size = UDim2.new(0, size, 0, size),
            BackgroundTransparency = 1,
            Rotation = 0,
            ZIndex = 1,
        }, starLayer)
        inst("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
        local st = inst("UIStroke", {
            Color = Color3.new(1, 1, 1),
            Thickness = 1,
            Transparency = 0.94,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, ring)
        inst("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.25, 0),
                NumberSequenceKeypoint.new(0.75, 0),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }, st)
        TweenService:Create(ring, TweenInfo.new(period, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {
            Rotation = 360 * dir,
        }):Play()
        return ring
    end
    makeRing(UDim2.new(0.85, 0, 0.15, 0), 200, 45, 1)
    makeRing(UDim2.new(0.12, 0, 0.9, 0), 140, 60, -1)

    local starData = {}
    local layerDefs = {
        { count = 45, minS = 1, maxS = 1, minA = 0.55, maxA = 0.85 },
        { count = 22, minS = 1, maxS = 2, minA = 0.35, maxA = 0.65 },
        { count = 8,  minS = 2, maxS = 3, minA = 0.15, maxA = 0.40 },
    }
    for _, def in ipairs(layerDefs) do
        for _ = 1, def.count do
            local s = math.random(def.minS, def.maxS)
            local a = def.minA + math.random() * (def.maxA - def.minA)
            local d = inst("Frame", {
                Size = UDim2.new(0, s, 0, s),
                Position = UDim2.new(math.random(), 0, math.random(), 0),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BackgroundTransparency = a,
                BorderSizePixel = 0,
                ZIndex = 1,
            }, starLayer)
            starData[#starData + 1] = { obj = d, base = a }
        end
    end

    task.spawn(function()
        while starLayer.Parent do
            task.wait(0.3)
            for _ = 1, 5 do
                local entry = starData[math.random(1, #starData)]
                if entry and entry.obj and entry.obj.Parent then
                    local newA = math.clamp(entry.base + (math.random() - 0.5) * 0.55, 0.10, 0.95)
                    TweenService:Create(entry.obj, TweenInfo.new(0.6, Enum.EasingStyle.Sine), {
                        BackgroundTransparency = newA,
                    }):Play()
                end
            end
        end
    end)

    local function spawnShootingStar()
        local startX = math.random(10, 70) / 100
        local startY = math.random(0, 40) / 100
        local len = math.random(50, 110)
        local angDeg = math.random(20, 55)
        local angRad = math.rad(angDeg)
        local dur = 0.9 + math.random() * 0.6

        local streak = inst("Frame", {
            Size = UDim2.new(0, len, 0, 1),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(startX, 0, startY, 0),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.3,
            BorderSizePixel = 0,
            Rotation = angDeg,
            ZIndex = 1,
        }, starLayer)
        corner(streak, 100)

        local dist = math.random(160, 320)
        local endX = startX + (math.cos(angRad) * dist) / win.W
        local endY = startY + (math.sin(angRad) * dist) / win.H

        TweenService:Create(streak, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = UDim2.new(endX, 0, endY, 0),
            BackgroundTransparency = 1,
        }):Play()
        task.delay(dur + 0.1, function()
            if streak.Parent then streak:Destroy() end
        end)
    end

    task.spawn(function()
        while starLayer.Parent do
            task.wait(math.random(40, 90) / 10)
            spawnShootingStar()
        end
    end)

    -- title bar
    win.titleBar = inst("Frame", {
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundTransparency = 1,
        ZIndex = 3,
    }, win.root)

    inst("Frame", {
        Size = UDim2.new(0, 2, 0, 26),
        Position = UDim2.new(0, 16, 0.5, -13),
        BackgroundColor3 = Theme.text,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, win.titleBar)

    inst("TextLabel", {
        Size = UDim2.new(1, -140, 0, 20),
        Position = UDim2.new(0, 26, 0, 8),
        BackgroundTransparency = 1,
        Text = opts.Name or "UI",
        TextColor3 = Theme.text,
        TextSize = 15,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3,
    }, win.titleBar)

    inst("TextLabel", {
        Size = UDim2.new(1, -140, 0, 12),
        Position = UDim2.new(0, 26, 0, 27),
        BackgroundTransparency = 1,
        Text = opts.Subtitle or "",
        TextColor3 = Theme.textDim,
        TextSize = 9,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3,
    }, win.titleBar)

    local function winBtn(glyph, xOff, cb)
        local b = inst("TextButton", {
            Size = UDim2.new(0, 24, 0, 24),
            Position = UDim2.new(1, xOff, 0.5, -12),
            BackgroundColor3 = Theme.panel,
            BackgroundTransparency = 0.4,
            Text = glyph,
            TextColor3 = Theme.textMid,
            TextSize = 14,
            Font = Enum.Font.GothamBold,
            AutoButtonColor = false,
            ZIndex = 3,
        }, win.titleBar)
        corner(b, 4)
        b.MouseButton1Click:Connect(cb)
        b.MouseEnter:Connect(function()
            TweenService:Create(b, TweenInfo.new(0.1), {
                BackgroundTransparency = 0, TextColor3 = Theme.text,
            }):Play()
        end)
        b.MouseLeave:Connect(function()
            TweenService:Create(b, TweenInfo.new(0.1), {
                BackgroundTransparency = 0.4, TextColor3 = Theme.textMid,
            }):Play()
        end)
        return b
    end

    local minBtn = winBtn("–", -64, nil)
    winBtn("×", -36, function() win.gui.Enabled = false end)

    local dragging, dragStart, startPos
    win.titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = win.root.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    win.titleBar.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            win.root.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)

    inst("Frame", {
        Size = UDim2.new(1, -32, 0, 1),
        Position = UDim2.new(0, 16, 0, 44),
        BackgroundColor3 = Theme.line,
        BackgroundTransparency = 0.88,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, win.root)

    win.tabBar = inst("Frame", {
        Position = UDim2.new(0, 0, 0, 45),
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundTransparency = 1,
        ZIndex = 3,
    }, win.root)
    inst("UIPadding", { PaddingLeft = UDim.new(0, 16) }, win.tabBar)
    inst("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 18),
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, win.tabBar)

    win.content = inst("Frame", {
        Position = UDim2.new(0, 0, 0, 80),
        Size = UDim2.new(1, 0, 1, -80),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 2,
    }, win.root)

    win.notifArea = inst("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -24, 1, -24),
        Size = UDim2.new(0, 280, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex = 10,
    }, win.gui)
    inst("UIListLayout", {
        Padding = UDim.new(0, 6),
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, win.notifArea)

    local minimized = false
    minBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        minBtn.Text = minimized and "+" or "–"
        win.tabBar.Visible = not minimized
        win.content.Visible = not minimized
        win.root.Size = minimized and UDim2.new(0, win.W, 0, 44) or UDim2.new(0, win.W, 0, win.H)
    end)

    local keyConn = UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.KeyCode == (opts.ToggleKey or Enum.KeyCode.B) then
            if win.gui and win.gui.Parent then
                win.gui.Enabled = not win.gui.Enabled
            end
        end
    end)
    win.conns[#win.conns + 1] = keyConn

    return win
end

function CosmicUI:Destroy()
    for _, c in ipairs(self.conns) do
        pcall(function() c:Disconnect() end)
    end
    self.conns = {}
    if self.gui then
        pcall(function() self.gui:Destroy() end)
        self.gui = nil
    end
end

function CosmicUI:Notify(opts)
    if not self.notifArea or not self.notifArea.Parent then return end
    local n = inst("Frame", {
        Size = UDim2.new(1, 0, 0, 52),
        BackgroundColor3 = Theme.panel,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        ZIndex = 10,
    }, self.notifArea)
    corner(n, 6)
    hairline(n, 0.7)
    inst("TextLabel", {
        Size = UDim2.new(1, -20, 0, 16),
        Position = UDim2.new(0, 10, 0, 6),
        BackgroundTransparency = 1,
        Text = opts.Title or "Notify",
        TextColor3 = Theme.text,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 10,
    }, n)
    inst("TextLabel", {
        Size = UDim2.new(1, -20, 0, 16),
        Position = UDim2.new(0, 10, 0, 26),
        BackgroundTransparency = 1,
        Text = opts.Content or "",
        TextColor3 = Theme.textMid,
        TextSize = 10,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 10,
    }, n)
    task.delay(opts.Duration or 3, function()
        if n.Parent then n:Destroy() end
    end)
end

function CosmicUI:CreateTab(name, order)
    local tab = setmetatable({ name = name, win = self, order = order or (#self.tabs + 1) }, self)
    self.tabs[#self.tabs + 1] = tab

    tab.btn = inst("TextButton", {
        Size = UDim2.new(0, 0, 0, 30),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.textDim,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        LayoutOrder = tab.order,
        ZIndex = 3,
    }, self.tabBar)
    inst("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2) }, tab.btn)

    tab.underline = inst("Frame", {
        Size = UDim2.new(1, 0, 0, 2),
        Position = UDim2.new(0, 0, 1, -2),
        BackgroundColor3 = Theme.text,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, tab.btn)

    tab.page = inst("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
        ScrollBarImageTransparency = 0.6,
        CanvasSize = UDim2.new(0, 0, 0, 2000),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
        ZIndex = 2,
    }, self.content)
    inst("UIPadding", {
        PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16),
        PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 16),
    }, tab.page)
    local pageLayout = inst("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, tab.page)

    local function updateCanvas()
        local h = pageLayout.AbsoluteContentSize.Y + 40
        if h > 0 then
            tab.page.CanvasSize = UDim2.new(0, 0, 0, math.max(h, 200))
        end
    end
    pageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvas)
    tab.page.ChildAdded:Connect(function() task.defer(updateCanvas) end)
    tab.page.ChildRemoved:Connect(function() task.defer(updateCanvas) end)
    task.defer(updateCanvas)
    tab.updateCanvas = updateCanvas

    tab.btn.MouseButton1Click:Connect(function() self:_selectTab(tab) end)
    tab.btn.MouseEnter:Connect(function()
        if self.currentTab ~= tab then tab.btn.TextColor3 = Theme.textMid end
    end)
    tab.btn.MouseLeave:Connect(function()
        if self.currentTab ~= tab then tab.btn.TextColor3 = Theme.textDim end
    end)

    if not self.currentTab then self:_selectTab(tab) end
    return tab
end

function CosmicUI:_selectTab(tab)
    if self.currentTab then
        local old = self.currentTab
        old.page.Visible = false
        old.btn.TextColor3 = Theme.textDim
        TweenService:Create(old.underline, TweenInfo.new(0.12), { BackgroundTransparency = 1 }):Play()
    end
    self.currentTab = tab
    tab.page.Visible = true
    tab.btn.TextColor3 = Theme.text
    TweenService:Create(tab.underline, TweenInfo.new(0.12), { BackgroundTransparency = 0 }):Play()
    if tab.updateCanvas then task.defer(tab.updateCanvas) end
end

function CosmicUI:Toggle()
    if self.gui then self.gui.Enabled = not self.gui.Enabled end
end

function CosmicUI:CreateSection(name, order)
    return inst("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        Text = name:upper(),
        TextColor3 = Theme.textDim,
        TextSize = 9,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = order or 0,
        ZIndex = 2,
    }, self.page)
end

function CosmicUI:CreateButton(opts)
    local primary = opts.Primary or false
    local row = inst("TextButton", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = primary and Theme.text or Theme.panel,
        BackgroundTransparency = primary and 0 or 0.3,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = opts.Order or 0,
        ZIndex = 2,
    }, self.page)
    corner(row, 5)
    local st = hairline(row, primary and 1 or 0.82)

    inst("TextLabel", {
        Size = UDim2.new(1, -24, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Text = opts.Name,
        TextColor3 = primary and Color3.fromRGB(0, 0, 0) or Theme.text,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 2,
    }, row)

    row.MouseButton1Click:Connect(function()
        if opts.Callback then pcall(opts.Callback) end
    end)

    if primary then
        row.MouseEnter:Connect(function()
            TweenService:Create(row, TweenInfo.new(0.1), { BackgroundColor3 = Color3.fromRGB(220, 220, 220) }):Play()
        end)
        row.MouseLeave:Connect(function()
            TweenService:Create(row, TweenInfo.new(0.1), { BackgroundColor3 = Theme.text }):Play()
        end)
    else
        row.MouseEnter:Connect(function()
            TweenService:Create(row, TweenInfo.new(0.1), { BackgroundColor3 = Theme.panelHover, BackgroundTransparency = 0.1 }):Play()
            st.Transparency = 0.55
        end)
        row.MouseLeave:Connect(function()
            TweenService:Create(row, TweenInfo.new(0.1), { BackgroundColor3 = Theme.panel, BackgroundTransparency = 0.3 }):Play()
            st.Transparency = 0.82
        end)
    end
    return row
end

function CosmicUI:CreateParagraph(opts)
    local p = inst("Frame", {
        Size = UDim2.new(1, 0, 0, 60),
        BackgroundColor3 = Theme.panel,
        BackgroundTransparency = 0.35,
        LayoutOrder = opts.Order or 0,
        ZIndex = 2,
    }, self.page)
    corner(p, 5)
    hairline(p, 0.85)
    inst("UIPadding", {
        PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
    }, p)

    local t = inst("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        Text = opts.Title or "",
        TextColor3 = Theme.text,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 2,
    }, p)
    local c = inst("TextLabel", {
        Size = UDim2.new(1, 0, 0, 20),
        Position = UDim2.new(0, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = opts.Content or "",
        TextColor3 = Theme.textMid,
        TextSize = 11,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        ZIndex = 2,
    }, p)

    local obj = { Instance = p }
    function obj:Set(newOpts)
        t.Text = newOpts.Title or ""
        c.Text = newOpts.Content or ""
        local availW = math.max(50, p.AbsoluteSize.X - 24)
        local txtSize = TextService:GetTextSize(
            c.Text, c.TextSize, c.Font, Vector2.new(availW, 10000)
        )
        c.Size = UDim2.new(1, 0, 0, txtSize.Y + 2)
        p.Size = UDim2.new(1, 0, 0, 20 + txtSize.Y + 20)
        if self.updateCanvas then task.defer(self.updateCanvas) end
    end
    return obj
end

function CosmicUI:CreateToggle(opts)
    local row = inst("TextButton", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Theme.panel,
        BackgroundTransparency = 0.35,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = opts.Order or 0,
        ZIndex = 2,
    }, self.page)
    corner(row, 5)
    local st = hairline(row, 0.85)

    local label = inst("TextLabel", {
        Size = UDim2.new(1, -60, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Text = opts.Name,
        TextColor3 = Theme.textMid,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 2,
    }, row)

    local sw = inst("Frame", {
        Size = UDim2.new(0, 30, 0, 14),
        Position = UDim2.new(1, -42, 0.5, -7),
        BackgroundColor3 = Theme.line,
        BackgroundTransparency = 0.88,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, row)
    corner(sw, 100)
    hairline(sw, 0.7)

    local knob = inst("Frame", {
        Size = UDim2.new(0, 10, 0, 10),
        Position = UDim2.new(0, 2, 0.5, -5),
        BackgroundColor3 = Theme.textMid,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, sw)
    corner(knob, 100)

    local active = opts.CurrentValue or false
    local function apply(v, noCb)
        active = v
        if active then
            TweenService:Create(sw, TweenInfo.new(0.15), { BackgroundTransparency = 0.55 }):Play()
            TweenService:Create(knob, TweenInfo.new(0.15), {
                Position = UDim2.new(1, -12, 0.5, -5),
                BackgroundColor3 = Theme.text,
            }):Play()
            TweenService:Create(row, TweenInfo.new(0.15), { BackgroundTransparency = 0.1 }):Play()
            label.TextColor3 = Theme.text
        else
            TweenService:Create(sw, TweenInfo.new(0.15), { BackgroundTransparency = 0.88 }):Play()
            TweenService:Create(knob, TweenInfo.new(0.15), {
                Position = UDim2.new(0, 2, 0.5, -5),
                BackgroundColor3 = Theme.textMid,
            }):Play()
            TweenService:Create(row, TweenInfo.new(0.15), { BackgroundTransparency = 0.35 }):Play()
            label.TextColor3 = Theme.textMid
        end
        if not noCb and opts.Callback then pcall(opts.Callback, active) end
    end
    row.MouseButton1Click:Connect(function() apply(not active) end)
    row.MouseEnter:Connect(function()
        if not active then
            TweenService:Create(row, TweenInfo.new(0.1), { BackgroundTransparency = 0.15 }):Play()
            st.Transparency = 0.6
        end
    end)
    row.MouseLeave:Connect(function()
        if not active then
            TweenService:Create(row, TweenInfo.new(0.1), { BackgroundTransparency = 0.35 }):Play()
            st.Transparency = 0.85
        end
    end)

    apply(active, true)
    return { Set = function(v) apply(v, true) end, Get = function() return active end, Instance = row }
end

function CosmicUI:CreateSlider(opts)
    local row = inst("Frame", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = Theme.panel,
        BackgroundTransparency = 0.35,
        LayoutOrder = opts.Order or 0,
        ZIndex = 2,
    }, self.page)
    corner(row, 5)
    hairline(row, 0.85)

    inst("TextLabel", {
        Size = UDim2.new(1, -80, 0, 16),
        Position = UDim2.new(0, 12, 0, 5),
        BackgroundTransparency = 1,
        Text = opts.Name,
        TextColor3 = Theme.textMid,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 2,
    }, row)
    local valLabel = inst("TextLabel", {
        Size = UDim2.new(0, 70, 0, 16),
        Position = UDim2.new(1, -82, 0, 5),
        BackgroundTransparency = 1,
        Text = tostring(opts.CurrentValue or opts.Range[1]),
        TextColor3 = Theme.text,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 2,
    }, row)

    local barBg = inst("TextButton", {
        Size = UDim2.new(1, -24, 0, 3),
        Position = UDim2.new(0, 12, 1, -13),
        BackgroundColor3 = Theme.line,
        BackgroundTransparency = 0.85,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 2,
    }, row)
    corner(barBg, 100)

    local barFill = inst("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Theme.text,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, barBg)
    corner(barFill, 100)

    local knob = inst("Frame", {
        Size = UDim2.new(0, 10, 0, 10),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = Theme.text,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, barBg)
    corner(knob, 100)

    local min, max = opts.Range[1], opts.Range[2]
    local step = opts.Increment or 1
    local value = opts.CurrentValue or min
    local dragging = false

    local function setValue(v, noCb)
        v = math.clamp(v, min, max)
        v = math.floor(v / step + 0.5) * step
        value = v
        local alpha = (max > min) and ((v - min) / (max - min)) or 0
        barFill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, 0.5, 0)
        valLabel.Text = tostring(v) .. (opts.Suffix and " " .. opts.Suffix or "")
        if not noCb and opts.Callback then pcall(opts.Callback, v) end
    end

    local function fromX(x)
        local rel = (x - barBg.AbsolutePosition.X) / math.max(1, barBg.AbsoluteSize.X)
        setValue(min + math.clamp(rel, 0, 1) * (max - min))
    end

    barBg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            fromX(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            fromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    setValue(value, true)
    return { Set = function(v) setValue(v, true) end, Get = function() return value end, Instance = row }
end

function CosmicUI:CreateDropdown(opts)
    local container = inst("Frame", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundTransparency = 1,
        LayoutOrder = opts.Order or 0,
        ZIndex = 2,
    }, self.page)

    local btn = inst("TextButton", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Theme.panel,
        BackgroundTransparency = 0.3,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 2,
    }, container)
    corner(btn, 5)
    local st = hairline(btn, 0.82)

    inst("TextLabel", {
        Size = UDim2.new(0.4, -12, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Text = opts.Name,
        TextColor3 = Theme.textDim,
        TextSize = 11,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 2,
    }, btn)

    local valLabel = inst("TextLabel", {
        Size = UDim2.new(0.6, -34, 1, 0),
        Position = UDim2.new(0.4, 0, 0, 0),
        BackgroundTransparency = 1,
        Text = "—",
        TextColor3 = Theme.text,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 2,
    }, btn)

    local arrow = inst("TextLabel", {
        Size = UDim2.new(0, 18, 1, 0),
        Position = UDim2.new(1, -22, 0, 0),
        BackgroundTransparency = 1,
        Text = "▾",
        TextColor3 = Theme.textDim,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        ZIndex = 2,
    }, btn)

    local optionsFrame = inst("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        Position = UDim2.new(0, 0, 0, 38),
        BackgroundColor3 = Theme.panel,
        BackgroundTransparency = 0.05,
        Visible = false,
        ClipsDescendants = true,
        ZIndex = 3,
    }, container)
    corner(optionsFrame, 5)
    hairline(optionsFrame, 0.75)

    inst("UIListLayout", {
        Padding = UDim.new(0, 2),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, optionsFrame)
    inst("UIPadding", {
        PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
        PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4),
    }, optionsFrame)

    local selected = opts.CurrentOption
    local expanded = false

    local function resizeContainer()
        if expanded then
            local count = #(opts.Options or {})
            local h = 38 + count * 26 + 8
            container.Size = UDim2.new(1, 0, 0, h)
            optionsFrame.Size = UDim2.new(1, 0, 0, count * 26 + 8)
            optionsFrame.Visible = true
        else
            container.Size = UDim2.new(1, 0, 0, 34)
            optionsFrame.Visible = false
            optionsFrame.Size = UDim2.new(1, 0, 0, 0)
        end
        if self.updateCanvas then task.defer(self.updateCanvas) end
    end

    local function buildOptions()
        for _, c in ipairs(optionsFrame:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        local optsList = opts.Options or {}
        for i, opt in ipairs(optsList) do
            local o = inst("TextButton", {
                Size = UDim2.new(1, 0, 0, 24),
                BackgroundColor3 = Theme.panelHover,
                BackgroundTransparency = 1,
                Text = tostring(opt),
                TextColor3 = Theme.textMid,
                TextSize = 11,
                Font = Enum.Font.GothamMedium,
                AutoButtonColor = false,
                LayoutOrder = i,
                ZIndex = 4,
            }, optionsFrame)
            corner(o, 4)
            o.MouseButton1Click:Connect(function()
                selected = opt
                valLabel.Text = tostring(opt)
                expanded = false
                resizeContainer()
                arrow.Text = "▾"
                if opts.Callback then pcall(opts.Callback, opt) end
            end)
            o.MouseEnter:Connect(function()
                TweenService:Create(o, TweenInfo.new(0.08), { BackgroundTransparency = 0.85 }):Play()
                o.TextColor3 = Theme.text
            end)
            o.MouseLeave:Connect(function()
                TweenService:Create(o, TweenInfo.new(0.08), { BackgroundTransparency = 1 }):Play()
                o.TextColor3 = Theme.textMid
            end)
        end
    end

    btn.MouseButton1Click:Connect(function()
        expanded = not expanded
        arrow.Text = expanded and "▴" or "▾"
        resizeContainer()
    end)
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.1), { BackgroundTransparency = 0.1 }):Play()
        st.Transparency = 0.55
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.1), { BackgroundTransparency = 0.3 }):Play()
        st.Transparency = 0.82
    end)

    buildOptions()
    valLabel.Text = selected and tostring(selected) or "—"

    return {
        Set = function(v)
            selected = v
            valLabel.Text = v and tostring(v) or "—"
        end,
        Get = function() return selected end,
        Refresh = function(newOptions)
            opts.Options = newOptions or {}
            if selected and not table.find(opts.Options, selected) then
                selected = nil
                valLabel.Text = "—"
            end
            buildOptions()
            if expanded then resizeContainer() end
        end,
        Instance = container,
    }
end

-- =================================================================
--  HUB (1 IQ)
-- =================================================================

local CONFIG = {
    REPO = "jdhdudhrhr-maker/my-scripts",
    BRANCH = "main",
    MANIFEST = "manifest.json",
    CACHE_DIR = "hub/cache",
}

local CDN_BASE = string.format("https://cdn.jsdelivr.net/gh/%s@%s/", CONFIG.REPO, CONFIG.BRANCH)
local RAW_BASE = string.format("https://raw.githubusercontent.com/%s/%s/", CONFIG.REPO, CONFIG.BRANCH)

local hasFS = type(readfile) == "function" and type(writefile) == "function" and type(isfile) == "function"

local function ensureDir(path)
    if type(makefolder) ~= "function" then return end
    local parts = string.split(path, "/")
    local cur = ""
    for _, p in ipairs(parts) do
        cur = cur == "" and p or (cur .. "/" .. p)
        pcall(makefolder, cur)
    end
end

local function readCache(key)
    if not hasFS then return nil end
    local path = CONFIG.CACHE_DIR .. "/" .. key
    if not isfile(path) then return nil end
    local ok, src = pcall(readfile, path)
    return (ok and type(src) == "string") and src or nil
end

local function writeCache(key, content)
    if not hasFS then return end
    pcall(ensureDir, CONFIG.CACHE_DIR)
    pcall(writefile, CONFIG.CACHE_DIR .. "/" .. key, content)
end

local function stripBOM(s)
    if type(s) == "string" and s:sub(1, 3) == "\239\187\191" then
        return s:sub(4)
    end
    return s
end

local function fetchPath(relPath, cacheKey, opts)
    opts = opts or {}
    local suffix = ""
    if opts.bust then
        suffix = (relPath:find("%?") and "&" or "?") .. "_t=" .. tostring(os.time())
    end
    local urls = {
        CDN_BASE .. relPath .. suffix,
        RAW_BASE .. relPath .. suffix,
    }
    if type(game.HttpGet) == "function" then
        for _, url in ipairs(urls) do
            local ok, r = pcall(function() return game:HttpGet(url) end)
            if ok and type(r) == "string" and #r > 0 then
                r = stripBOM(r)
                if cacheKey then writeCache(cacheKey, r) end
                return r, true
            end
        end
    end
    if cacheKey then
        local c = readCache(cacheKey)
        if c then return stripBOM(c), false end
    end
    return nil, false
end

getgenv().HubUnload = getgenv().HubUnload or {}

local Window = CosmicUI:CreateWindow({
    Name = "1 IQ",
    Subtitle = "COSMIC // MULTI-GAME",
    Width = 520,
    Height = 420,
    ToggleKey = Enum.KeyCode.B,
})

local HubTab = Window:CreateTab("1 IQ", 1)
local InfoTab = Window:CreateTab("INFO", 2)

local state = {
    manifest = nil,
    source = "...",
    selectedGame = nil,
    selectedGameData = nil,
    selectedScript = nil,
    selectedScriptData = nil,
    launchBusy = false,
    unloading = false,
}

local gameDropdown, scriptDropdown

local function selectScript(title)
    state.selectedScript = title
    state.selectedScriptData = nil
    if state.selectedGameData and state.selectedGameData.scripts then
        for _, s in ipairs(state.selectedGameData.scripts) do
            if (s.title or s.name) == title then
                state.selectedScriptData = s
                break
            end
        end
    end
end

local function launchSelected()
    if state.launchBusy or state.unloading then return end
    local game = state.selectedGameData
    local scr = state.selectedScriptData
    if not game or not scr then
        Window:Notify({ Title = "Error", Content = "Выбери игру и скрипт" })
        return
    end
    state.launchBusy = true

    -- Полностью закрываем хаб перед запуском скрипта
    if Window.gui then
        Window.gui.Enabled = false
    end

    local relPath = scr.path or string.format("scripts/%s/%s", game.id, scr.name)
    local cacheKey = (game.id or "game") .. "_" .. (scr.name or scr.title or "script")
    local displayName = scr.title or scr.name or "script"
    local src, fromNet = fetchPath(relPath, cacheKey)
    if not src then
        warn("[1IQ] Не удалось загрузить " .. displayName)
        Window:Notify({ Title = "Load Failed", Content = displayName })
        if Window.gui then Window.gui.Enabled = true end
    else
        local fn, err = loadstring(src, "=" .. displayName)
        if not fn then
            warn("[1IQ] Compile error " .. displayName .. ": " .. tostring(err))
            Window:Notify({ Title = "Compile Error", Content = tostring(err) })
            if Window.gui then Window.gui.Enabled = true end
        else
            local ok, err2 = xpcall(fn, debug.traceback)
            if not ok then
                warn("[1IQ] Runtime error " .. displayName .. ": " .. tostring(err2))
                Window:Notify({ Title = "Runtime Error", Content = tostring(err2) })
                if Window.gui then Window.gui.Enabled = true end
            end
        end
    end
    state.launchBusy = false
end

local function selectGame(title, autoLaunch)
    state.selectedGame = title
    state.selectedGameData = nil
    local games = (state.manifest and state.manifest.games) or {}
    for _, g in ipairs(games) do
        if (g.title or g.id) == title then
            state.selectedGameData = g
            break
        end
    end
    local opts = {}
    if state.selectedGameData and state.selectedGameData.scripts then
        for _, s in ipairs(state.selectedGameData.scripts) do
            opts[#opts + 1] = s.title or s.name or "?"
        end
    end
    scriptDropdown:Refresh(opts)
    if opts[1] then
        scriptDropdown:Set(opts[1])
        selectScript(opts[1])
        -- Если у игры 1 скрипт и игрок сам выбрал игру в дропдауне — запускаем сразу и закрываем хаб
        if autoLaunch and #opts == 1 then
            task.defer(launchSelected)
        end
    else
        state.selectedScript = nil
        state.selectedScriptData = nil
    end
end

HubTab:CreateSection("SELECT", 1)

gameDropdown = HubTab:CreateDropdown({
    Name = "Game",
    Options = {},
    Order = 2,
    Callback = function(opt) selectGame(opt, true) end,
})

scriptDropdown = HubTab:CreateDropdown({
    Name = "Script",
    Options = {},
    Order = 3,
    Callback = function(opt)
        selectScript(opt)
        if #((state.selectedGameData and state.selectedGameData.scripts) or {}) == 1 then
            task.defer(launchSelected)
        end
    end,
})

HubTab:CreateSection("ACTIONS", 4)

local function unloadAll()
    state.unloading = true
    for name, fn in ipairs(getgenv().HubUnload) do
        pcall(fn)
        getgenv().HubUnload[name] = nil
    end
    if Window.Destroy then
        pcall(function() Window:Destroy() end)
    else
        if Window.gui then pcall(function() Window.gui:Destroy() end) end
    end
end

local function loadManifest(opts)
    local raw, fromNet = fetchPath(CONFIG.MANIFEST, CONFIG.MANIFEST, opts)
    if not raw then
        state.manifest = nil
        state.source = "offline"
        Window:Notify({ Title = "Offline", Content = "Не удалось загрузить manifest.json" })
        return
    end
    local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if not ok or type(data) ~= "table" then
        state.manifest = nil
        state.source = "invalid json"
        Window:Notify({ Title = "JSON Error", Content = "manifest.json сломан" })
        return
    end
    state.manifest = data
    state.source = fromNet and "online" or "cache"
    local opts_ = {}
    for _, g in ipairs(data.games or {}) do
        opts_[#opts_ + 1] = g.title or g.id or "?"
    end
    gameDropdown:Refresh(opts_)
    if opts_[1] then
        gameDropdown:Set(opts_[1])
        selectGame(opts_[1], false)
    else
        scriptDropdown:Refresh({})
    end
    Window:Notify({ Title = "Manifest Loaded", Content = string.format("%d game(s) · %s", #(data.games or {}), state.source) })
end

HubTab:CreateButton({
    Name = "RUN SELECTED",
    Order = 5,
    Primary = true,
    Callback = launchSelected,
})

HubTab:CreateButton({
    Name = "Reload Manifest",
    Order = 6,
    Callback = function() loadManifest({ bust = true }) end,
})

HubTab:CreateButton({
    Name = "Unload All",
    Order = 7,
    Callback = unloadAll,
})

InfoTab:CreateSection("ABOUT", 1)
local infoPara = InfoTab:CreateParagraph({
    Title = "Hub Info",
    Content = "Loading...",
    Order = 2,
})

local function updateInfo()
    local src = state.source or "?"
    local games = (state.manifest and state.manifest.games) or {}
    infoPara:Set({
        Title = "Hub Info",
        Content = string.format(
            "Repo: %s\nBranch: %s\nSource: %s\nGames: %d\nCache: %s",
            CONFIG.REPO, CONFIG.BRANCH, src, #games, CONFIG.CACHE_DIR
        ),
    })
end

local hubKeyConn = UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if state.unloading then return end
    if input.KeyCode == Enum.KeyCode.R then
        loadManifest({ bust = true })
    elseif input.KeyCode == Enum.KeyCode.U then
        unloadAll()
    end
end)
Window.conns[#Window.conns + 1] = hubKeyConn

task.spawn(function()
    pcall(ensureDir, CONFIG.CACHE_DIR)
    loadManifest()
    task.wait(0.2)
    updateInfo()
    Window:Notify({ Title = "1 IQ", Content = "B toggle · R reload · U unload" })
end)
