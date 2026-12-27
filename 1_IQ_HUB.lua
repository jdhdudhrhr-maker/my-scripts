-- 1 IQ Hub | monochrome cosmic | B toggle, R reload, U full unload
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer

local alive = true
local threads = {}
local function track(fn)
    local t = task.spawn(fn)
    threads[#threads + 1] = t
    return t
end

local T = {
    bg1 = Color3.fromRGB(11, 12, 17), bg2 = Color3.fromRGB(4, 5, 8),
    panel = Color3.fromRGB(12, 13, 19), hover = Color3.fromRGB(20, 22, 30),
    text = Color3.fromRGB(255, 255, 255), mid = Color3.fromRGB(190, 195, 205),
    dim = Color3.fromRGB(110, 115, 125), line = Color3.fromRGB(255, 255, 255),
}

local function inst(c, p, parent)
    local i = Instance.new(c)
    if p then for k, v in pairs(p) do pcall(function() i[k] = v end) end end
    if parent then i.Parent = parent end
    return i
end
local function corner(p, r) return inst("UICorner", { CornerRadius = UDim.new(0, r or 6) }, p) end
local function stroke(p, tr) return inst("UIStroke", { Color = T.line, Thickness = 1, Transparency = tr or 0.82, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, p) end

local function toLabel(v)
    local t = type(v)
    if t == "string" then return v end
    if t == "number" or t == "boolean" then return tostring(v) end
    if t == "nil" then return "?" end
    if t == "table" then
        for _, k in ipairs({ "title", "name", "text", "label", "en", "ru", "value" }) do
            if type(v[k]) == "string" then return v[k] end
        end
        for _, x in pairs(v) do
            if type(x) == "string" then return x end
        end
        return "[object]"
    end
    return tostring(v)
end

-- ================= UNIVERSAL UNLOAD MANAGER =================
local session = {
    unloads = {},
    threads = {},
    conns = {},
    guis = {},
    genvSnap = {},
    gSnap = {},
    guiSnap = {},
}

local function collectGuis()
    local out = {}
    local function addFrom(parent)
        if not parent then return end
        local ok, kids = pcall(function() return parent:GetChildren() end)
        if not ok or type(kids) ~= "table" then return end
        for _, c in ipairs(kids) do
            if typeof(c) == "Instance" and c:IsA("ScreenGui") then
                out[c] = true
            end
        end
    end
    addFrom(LP and LP:FindFirstChild("PlayerGui"))
    if type(gethui) == "function" then
        local ok, h = pcall(gethui)
        if ok and h then addFrom(h) end
    end
    pcall(function() addFrom(game:GetService("CoreGui")) end)
    return out
end

local function snapshotBeforeLaunch()
    table.clear(session.genvSnap)
    table.clear(session.gSnap)
    table.clear(session.guiSnap)
    for k, v in pairs(getgenv()) do session.genvSnap[k] = v end
    for k, v in pairs(_G) do session.gSnap[k] = v end
    session.guiSnap = collectGuis()
end

local function isUnloadName(name)
    local n = tostring(name):lower()
    return n:find("unload") or n:find("destroy") or n:find("stop") or n:find("close")
        or n:find("exit") or n:find("kill") or n:find("terminate") or n:find("shutdown")
        or n:find("disable") or n:find("cleanup") or n:find("clean_up")
end

local visited = {}
local function scanValue(v, keyPath, depth)
    if depth > 2 then return end
    local tv = typeof(v)
    if tv == "function" then
        if isUnloadName(keyPath) then
            session.unloads[keyPath] = v
        end
        return
    end
    if tv == "thread" then
        session.threads[#session.threads + 1] = v
        return
    end
    if tv == "RBXScriptConnection" then
        session.conns[#session.conns + 1] = v
        return
    end
    if tv == "Instance" then
        if v:IsA("ScreenGui") then
            local isOld = session.guiSnap[v]
            if not isOld then session.guis[#session.guis + 1] = v end
        end
        return
    end
    if type(v) == "table" and not visited[v] then
        visited[v] = true
        local count = 0
        for k, sub in pairs(v) do
            count += 1
            if count > 300 then break end
            scanValue(sub, keyPath .. "." .. tostring(k), depth + 1)
        end
    end
end

local function captureUnloads()
    table.clear(session.unloads)
    table.clear(session.threads)
    table.clear(session.conns)
    table.clear(session.guis)
    table.clear(visited)

    local function check(container, snap, prefix)
        for k, v in pairs(container) do
            if snap[k] ~= v then
                if typeof(v) == "function" and isUnloadName(tostring(k)) then
                    session.unloads[prefix .. ":" .. tostring(k)] = v
                else
                    scanValue(v, prefix .. "." .. tostring(k), 0)
                end
            end
        end
    end

    check(getgenv(), session.genvSnap, "genv")
    check(_G, session.gSnap, "G")

    if type(getgenv().HubUnload) == "table" then
        for k, fn in pairs(getgenv().HubUnload) do
            if typeof(fn) == "function" then
                session.unloads["HubUnload:" .. tostring(k)] = fn
            end
        end
    end

    local nowGuis = collectGuis()
    for gui in pairs(nowGuis) do
        if not session.guiSnap[gui] then
            session.guis[#session.guis + 1] = gui
        end
    end
end

local function runUnloads(clearAfter)
    for k, fn in pairs(session.unloads) do
        pcall(fn)
        if clearAfter then session.unloads[k] = nil end
    end
    if getgenv().HubUnload then
        for k, fn in pairs(getgenv().HubUnload) do
            pcall(fn)
            getgenv().HubUnload[k] = nil
        end
    end
    for _, t in ipairs(session.threads) do
        pcall(function() task.cancel(t) end)
        pcall(function() coroutine.close(t) end)
    end
    if clearAfter then table.clear(session.threads) end
    for _, c in ipairs(session.conns) do
        pcall(function() c:Disconnect() end)
    end
    if clearAfter then table.clear(session.conns) end
    for _, g in ipairs(session.guis) do
        pcall(function() if g and g.Parent then g:Destroy() end end)
    end
    if clearAfter then table.clear(session.guis) end
end

-- ================= COSMIC UI =================
local CosmicUI = {}
CosmicUI.__index = CosmicUI

function CosmicUI:CreateWindow(opts)
    opts = opts or {}
    local win = setmetatable({ tabs = {}, conns = {} }, CosmicUI)
    win.W, win.H = opts.Width or 520, opts.Height or 420
    local parent = LP:WaitForChild("PlayerGui")
    if type(gethui) == "function" then local ok, h = pcall(gethui); if ok and h then parent = h end end

    win.gui = inst("ScreenGui", { Name = opts.Name or "UI", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, parent)
    win.root = inst("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, win.W, 0, win.H), BackgroundColor3 = T.bg1, BorderSizePixel = 0, ClipsDescendants = true }, win.gui)
    corner(win.root, 10)
    inst("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, T.bg1), ColorSequenceKeypoint.new(1, T.bg2) }), Rotation = 90 }, win.root)
    stroke(win.root, 0.75)

    local stars = inst("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 1 }, win.root)
    local function ring(pos, sz, per, dir)
        local r = inst("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = pos, Size = UDim2.new(0, sz, 0, sz), BackgroundTransparency = 1, ZIndex = 1 }, stars)
        inst("UICorner", { CornerRadius = UDim.new(1, 0) }, r)
        local st = inst("UIStroke", { Color = T.text, Thickness = 1, Transparency = 0.94 }, r)
        inst("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0), NumberSequenceKeypoint.new(0.75, 0), NumberSequenceKeypoint.new(1, 1) }) }, st)
        TweenService:Create(r, TweenInfo.new(per, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 360 * dir }):Play()
    end
    ring(UDim2.new(0.85, 0, 0.15, 0), 200, 45, 1)
    ring(UDim2.new(0.12, 0, 0.9, 0), 140, 60, -1)

    local starList = {}
    for i = 1, 70 do
        local s = (i % 8 == 0) and 2 or 1
        local a = 0.35 + math.random() * 0.5
        local d = inst("Frame", { Size = UDim2.new(0, s, 0, s), Position = UDim2.new(math.random(), 0, math.random(), 0), BackgroundColor3 = T.text, BackgroundTransparency = a, BorderSizePixel = 0, ZIndex = 1 }, stars)
        starList[i] = { o = d, b = a }
    end

    track(function()
        while alive and stars.Parent do
            task.wait(0.25)
            for _ = 1, 4 do
                local e = starList[math.random(1, #starList)]
                if e and e.o.Parent then
                    TweenService:Create(e.o, TweenInfo.new(0.5), { BackgroundTransparency = math.clamp(e.b + (math.random() - 0.5) * 0.5, 0.1, 0.95) }):Play()
                end
            end
        end
    end)

    track(function()
        while alive and stars.Parent do
            task.wait(math.random(4, 9))
            if not alive or not stars.Parent then break end
            local sx, sy = math.random(10, 70) / 100, math.random(0, 40) / 100
            local ang = math.random(20, 55); local rad = math.rad(ang)
            local dur = 1 + math.random() * 0.5
            local line = inst("Frame", { Size = UDim2.new(0, math.random(50, 110), 0, 1), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(sx, 0, sy, 0), BackgroundColor3 = T.text, BackgroundTransparency = 0.3, BorderSizePixel = 0, Rotation = ang, ZIndex = 1 }, stars)
            corner(line, 100)
            local d = math.random(160, 320)
            TweenService:Create(line, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.new(sx + (math.cos(rad) * d) / win.W, 0, sy + (math.sin(rad) * d) / win.H, 0), BackgroundTransparency = 1 }):Play()
            task.delay(dur + 0.1, function() if line.Parent then line:Destroy() end end)
        end
    end)

    win.bar = inst("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, ZIndex = 3 }, win.root)
    inst("Frame", { Size = UDim2.new(0, 2, 0, 26), Position = UDim2.new(0, 16, 0.5, -13), BackgroundColor3 = T.text, BorderSizePixel = 0, ZIndex = 3 }, win.bar)
    inst("TextLabel", { Size = UDim2.new(1, -140, 0, 20), Position = UDim2.new(0, 26, 0, 8), BackgroundTransparency = 1, Text = opts.Name or "UI", TextColor3 = T.text, TextSize = 15, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3 }, win.bar)
    inst("TextLabel", { Size = UDim2.new(1, -140, 0, 12), Position = UDim2.new(0, 26, 0, 27), BackgroundTransparency = 1, Text = opts.Subtitle or "", TextColor3 = T.dim, TextSize = 9, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3 }, win.bar)

    local function wbtn(g, x, cb)
        local b = inst("TextButton", { Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(1, x, 0.5, -12), BackgroundColor3 = T.panel, BackgroundTransparency = 0.4, Text = g, TextColor3 = T.mid, TextSize = 14, Font = Enum.Font.GothamBold, AutoButtonColor = false, ZIndex = 3 }, win.bar)
        corner(b, 4); if cb then b.MouseButton1Click:Connect(cb) end
        return b
    end
    local minB = wbtn("–", -64, nil)
    wbtn("×", -36, function() win.gui.Enabled = false end)
    local min = false
    minB.MouseButton1Click:Connect(function()
        min = not min; minB.Text = min and "+" or "–"
        win.tabsBar.Visible, win.content.Visible = not min, not min
        win.root.Size = min and UDim2.new(0, win.W, 0, 44) or UDim2.new(0, win.W, 0, win.H)
    end)

    local drag, ds, sp
    win.bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            drag, ds, sp = true, i.Position, win.root.Position
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then drag = false end end)
        end
    end)
    win.bar.InputChanged:Connect(function(i)
        if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
            local d = i.Position - ds
            win.root.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
        end
    end)

    inst("Frame", { Size = UDim2.new(1, -32, 0, 1), Position = UDim2.new(0, 16, 0, 44), BackgroundColor3 = T.line, BackgroundTransparency = 0.88, BorderSizePixel = 0, ZIndex = 3 }, win.root)
    win.tabsBar = inst("Frame", { Position = UDim2.new(0, 0, 0, 45), Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, ZIndex = 3 }, win.root)
    inst("UIPadding", { PaddingLeft = UDim.new(0, 16) }, win.tabsBar)
    inst("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 18), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, win.tabsBar)
    win.content = inst("Frame", { Position = UDim2.new(0, 0, 0, 80), Size = UDim2.new(1, 0, 1, -80), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2 }, win.root)
    win.notifs = inst("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -24, 1, -24), Size = UDim2.new(0, 280, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 10 }, win.gui)
    inst("UIListLayout", { Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom, SortOrder = Enum.SortOrder.LayoutOrder }, win.notifs)

    win.conns[#win.conns + 1] = UIS.InputBegan:Connect(function(i, gp)
        if gp then return end
        if i.KeyCode == (opts.ToggleKey or Enum.KeyCode.B) and win.gui and win.gui.Parent then
            win.gui.Enabled = not win.gui.Enabled
        end
    end)
    return win
end

function CosmicUI:Destroy()
    for _, c in ipairs(self.conns) do pcall(function() c:Disconnect() end) end
    self.conns = {}
    if self.gui then pcall(function() self.gui:Destroy() end); self.gui = nil end
end

function CosmicUI:Notify(o)
    if not self.notifs or not self.notifs.Parent then return end
    local n = inst("Frame", { Size = UDim2.new(1, 0, 0, 50), BackgroundColor3 = T.panel, BackgroundTransparency = 0.05, BorderSizePixel = 0, ZIndex = 10 }, self.notifs)
    corner(n, 6); stroke(n, 0.7)
    inst("TextLabel", { Size = UDim2.new(1, -20, 0, 16), Position = UDim2.new(0, 10, 0, 6), BackgroundTransparency = 1, Text = o.Title or "Notify", TextColor3 = T.text, TextSize = 12, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10 }, n)
    inst("TextLabel", { Size = UDim2.new(1, -20, 0, 16), Position = UDim2.new(0, 10, 0, 24), BackgroundTransparency = 1, Text = o.Content or "", TextColor3 = T.mid, TextSize = 10, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 10 }, n)
    task.delay(o.Duration or 3, function() if n.Parent then n:Destroy() end end)
end

function CosmicUI:CreateTab(name, order)
    local tab = setmetatable({ name = name, win = self, order = order or (#self.tabs + 1) }, CosmicUI)
    table.insert(self.tabs, tab)
    tab.btn = inst("TextButton", { Size = UDim2.new(0, 0, 0, 30), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = name, TextColor3 = T.dim, TextSize = 12, Font = Enum.Font.GothamBold, AutoButtonColor = false, LayoutOrder = tab.order, ZIndex = 3 }, self.tabsBar)
    inst("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2) }, tab.btn)
    tab.line = inst("Frame", { Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2), BackgroundColor3 = T.text, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3 }, tab.btn)
    tab.page = inst("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false, ZIndex = 2 }, self.content)
    inst("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 16) }, tab.page)
    inst("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, tab.page)
    tab.btn.MouseButton1Click:Connect(function() self:_selectTab(tab) end)
    if not self.currentTab then self:_selectTab(tab) end
    return tab
end

function CosmicUI:_selectTab(tab)
    if self.currentTab then
        self.currentTab.page.Visible = false
        self.currentTab.btn.TextColor3 = T.dim
        TweenService:Create(self.currentTab.line, TweenInfo.new(0.12), { BackgroundTransparency = 1 }):Play()
    end
    self.currentTab = tab
    tab.page.Visible = true
    tab.btn.TextColor3 = T.text
    TweenService:Create(tab.line, TweenInfo.new(0.12), { BackgroundTransparency = 0 }):Play()
end

function CosmicUI:CreateSection(name, order)
    return inst("TextLabel", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Text = name:upper(), TextColor3 = T.dim, TextSize = 9, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = order or 0, ZIndex = 2 }, self.page)
end

function CosmicUI:CreateButton(o)
    local prim = o.Primary or false
    local row = inst("TextButton", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = prim and T.text or T.panel, BackgroundTransparency = prim and 0 or 0.3, Text = "", AutoButtonColor = false, LayoutOrder = o.Order or 0, ZIndex = 2 }, self.page)
    corner(row, 5); local st = stroke(row, prim and 1 or 0.82)
    inst("TextLabel", { Size = UDim2.new(1, -24, 1, 0), Position = UDim2.new(0, 12, 0, 0), BackgroundTransparency = 1, Text = o.Name, TextColor3 = prim and Color3.new(0, 0, 0) or T.text, TextSize = 12, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2 }, row)
    row.MouseButton1Click:Connect(function() if o.Callback then pcall(o.Callback) end end)
    row.MouseEnter:Connect(function()
        if prim then TweenService:Create(row, TweenInfo.new(0.1), { BackgroundColor3 = Color3.fromRGB(220, 220, 220) }):Play()
        else TweenService:Create(row, TweenInfo.new(0.1), { BackgroundColor3 = T.hover, BackgroundTransparency = 0.1 }):Play(); st.Transparency = 0.55 end
    end)
    row.MouseLeave:Connect(function()
        if prim then TweenService:Create(row, TweenInfo.new(0.1), { BackgroundColor3 = T.text }):Play()
        else TweenService:Create(row, TweenInfo.new(0.1), { BackgroundColor3 = T.panel, BackgroundTransparency = 0.3 }):Play(); st.Transparency = 0.82 end
    end)
    return row
end

function CosmicUI:CreateDropdown(o)
    local cont = inst("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = o.Order or 0, ZIndex = 2 }, self.page)
    local btn = inst("TextButton", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = T.panel, BackgroundTransparency = 0.3, Text = "", AutoButtonColor = false, ZIndex = 2 }, cont)
    corner(btn, 5); local st = stroke(btn, 0.82)
    inst("TextLabel", { Size = UDim2.new(0.4, -12, 1, 0), Position = UDim2.new(0, 12, 0, 0), BackgroundTransparency = 1, Text = o.Name, TextColor3 = T.dim, TextSize = 11, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2 }, btn)
    local val = inst("TextLabel", { Size = UDim2.new(0.6, -34, 1, 0), Position = UDim2.new(0.4, 0, 0, 0), BackgroundTransparency = 1, Text = "—", TextColor3 = T.text, TextSize = 12, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 2 }, btn)
    local arr = inst("TextLabel", { Size = UDim2.new(0, 18, 1, 0), Position = UDim2.new(1, -22, 0, 0), BackgroundTransparency = 1, Text = "▾", TextColor3 = T.dim, TextSize = 11, Font = Enum.Font.GothamBold, ZIndex = 2 }, btn)
    local optsF = inst("Frame", { Size = UDim2.new(1, 0, 0, 0), Position = UDim2.new(0, 0, 0, 38), BackgroundColor3 = T.panel, BackgroundTransparency = 0.05, Visible = false, ClipsDescendants = true, ZIndex = 3 }, cont)
    corner(optsF, 5); stroke(optsF, 0.75)
    inst("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, optsF)
    inst("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }, optsF)
    local sel, exp = o.CurrentOption, false
    local function resize()
        if exp then
            local n = #(o.Options or {})
            cont.Size = UDim2.new(1, 0, 0, 38 + n * 26 + 8)
            optsF.Size = UDim2.new(1, 0, 0, n * 26 + 8); optsF.Visible = true
        else
            cont.Size = UDim2.new(1, 0, 0, 34); optsF.Visible = false; optsF.Size = UDim2.new(1, 0, 0, 0)
        end
    end
    local function build()
        for _, c in ipairs(optsF:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        for i, opt in ipairs(o.Options or {}) do
            local lbl = toLabel(opt)
            local b = inst("TextButton", { Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = T.hover, BackgroundTransparency = 1, Text = lbl, TextColor3 = T.mid, TextSize = 11, Font = Enum.Font.GothamMedium, AutoButtonColor = false, LayoutOrder = i, ZIndex = 4 }, optsF)
            corner(b, 4)
            b.MouseButton1Click:Connect(function()
                sel = opt; val.Text = toLabel(opt); exp = false; resize(); arr.Text = "▾"
                if o.Callback then pcall(o.Callback, opt) end
            end)
            b.MouseEnter:Connect(function() TweenService:Create(b, TweenInfo.new(0.08), { BackgroundTransparency = 0.85 }):Play(); b.TextColor3 = T.text end)
            b.MouseLeave:Connect(function() TweenService:Create(b, TweenInfo.new(0.08), { BackgroundTransparency = 1 }):Play(); b.TextColor3 = T.mid end)
        end
    end
    btn.MouseButton1Click:Connect(function() exp = not exp; arr.Text = exp and "▴" or "▾"; resize() end)
    btn.MouseEnter:Connect(function() TweenService:Create(btn, TweenInfo.new(0.1), { BackgroundTransparency = 0.1 }):Play(); st.Transparency = 0.55 end)
    btn.MouseLeave:Connect(function() TweenService:Create(btn, TweenInfo.new(0.1), { BackgroundTransparency = 0.3 }):Play(); st.Transparency = 0.82 end)
    build()
    val.Text = sel ~= nil and toLabel(sel) or "—"
    return {
        Set = function(v) sel = v; val.Text = v ~= nil and toLabel(v) or "—" end,
        Get = function() return sel end,
        Refresh = function(list)
            o.Options = list or {}
            if sel ~= nil and not table.find(o.Options, sel) then sel = nil; val.Text = "—" end
            build()
            if exp then resize() end
        end,
    }
end

-- ================= HUB =================
local CFG = { REPO = "jdhdudhrhr-maker/my-scripts", BRANCH = "main", MANIFEST = "manifest.json", CACHE = "hub/cache" }
local CDN = string.format("https://cdn.jsdelivr.net/gh/%s@%s/", CFG.REPO, CFG.BRANCH)
local RAW = string.format("https://raw.githubusercontent.com/%s/%s/", CFG.REPO, CFG.BRANCH)
local hasFS = type(readfile) == "function" and type(writefile) == "function" and type(isfile) == "function"

local function mkdir(p)
    if type(makefolder) ~= "function" then return end
    local cur = ""
    for _, x in ipairs(string.split(p, "/")) do cur = cur == "" and x or (cur .. "/" .. x); pcall(makefolder, cur) end
end
local function readCache(k)
    if not hasFS or not isfile(CFG.CACHE .. "/" .. k) then return nil end
    local ok, s = pcall(readfile, CFG.CACHE .. "/" .. k)
    return (ok and type(s) == "string") and s or nil
end
local function writeCache(k, s)
    if not hasFS then return end
    pcall(mkdir, CFG.CACHE); pcall(writefile, CFG.CACHE .. "/" .. k, s)
end
local function stripBOM(s)
    if type(s) == "string" and s:sub(1, 3) == "\239\187\191" then return s:sub(4) end
    return s
end
local function fetch(rel, key, bust)
    local sfx = bust and ((rel:find("%?") and "&" or "?") .. "_t=" .. os.time()) or ""
    for _, base in ipairs({ CDN, RAW }) do
        if type(game.HttpGet) == "function" then
            local ok, r = pcall(function() return game:HttpGet(base .. rel .. sfx) end)
            if ok and type(r) == "string" and #r > 0 then r = stripBOM(r); if key then writeCache(key, r) end; return r, true end
        end
    end
    local c = key and readCache(key); if c then return stripBOM(c), false end
    return nil, false
end

getgenv().HubUnload = getgenv().HubUnload or {}

local W = CosmicUI:CreateWindow({ Name = "1 IQ", Subtitle = "COSMIC // MULTI-GAME", Width = 520, Height = 420, ToggleKey = Enum.KeyCode.B })
local Tab = W:CreateTab("1 IQ", 1)
local Info = W:CreateTab("INFO", 2)
local st = { manifest = nil, source = "...", gameData = nil, scriptData = nil, busy = false, closed = false }
local gameDD, scriptDD

local hubUnloaded = false
local function closeHubOnly()
    if W then pcall(function() W:Destroy() end); W = nil end
    st.closed = true
end

local function fullUnload()
    if hubUnloaded then return end
    hubUnloaded = true
    alive = false

    runUnloads(true)
    session.genvSnap = {}; session.gSnap = {}; session.guiSnap = {}

    for _, t in ipairs(threads) do pcall(function() task.cancel(t) end) end
    table.clear(threads)

    closeHubOnly()
    if getgenv().OneIQ_KeyHandler then
        pcall(function() getgenv().OneIQ_KeyHandler:Disconnect() end)
        getgenv().OneIQ_KeyHandler = nil
    end
    if getgenv().OneIQ_Unload == fullUnload then getgenv().OneIQ_Unload = nil end
    warn("[1IQ] Hub fully unloaded.")
end
getgenv().OneIQ_Unload = fullUnload

local function selectScript(title)
    st.scriptData = nil
    if st.gameData and st.gameData.scripts then
        for _, s in ipairs(st.gameData.scripts) do
            if toLabel(s.title or s.name) == toLabel(title) then st.scriptData = s; break end
        end
    end
end

local function launch()
    if st.busy or hubUnloaded then return end
    local g, s = st.gameData, st.scriptData
    if not g or not s then if W then W:Notify({ Title = "Error", Content = "Выбери игру и скрипт" }) end; return end
    st.busy = true

    -- выгружаем предыдущий скрипт, если был
    runUnloads(true)

    local rel = toLabel(s.path or string.format("scripts/%s/%s", toLabel(g.id), toLabel(s.name)))
    local key = toLabel(g.id) .. "_" .. toLabel(s.name or s.title or "s")
    local name = toLabel(s.title or s.name or "script")
    local src = fetch(rel, key)
    if not src then
        warn("[1IQ] Load fail: " .. name)
        if W then W:Notify({ Title = "Load Failed", Content = name }) end
        st.busy = false
        return
    end

    closeHubOnly()
    snapshotBeforeLaunch()

    local fn, err = loadstring(src, "=" .. name)
    if not fn then warn("[1IQ] Compile: " .. tostring(err)); st.busy = false; return end
    local ok, err2 = xpcall(fn, debug.traceback)
    if not ok then warn("[1IQ] Runtime: " .. tostring(err2)) end

    captureUnloads()
    st.busy = false
end

local function selectGame(title, auto)
    st.gameData = nil
    local games = st.manifest and (st.manifest.games or st.manifest) or {}
    if type(games) ~= "table" then games = {} end
    for _, g in ipairs(games) do
        if toLabel(g.title or g.id) == toLabel(title) then st.gameData = g; break end
    end
    local opts = {}
    if st.gameData and st.gameData.scripts then
        for _, s in ipairs(st.gameData.scripts) do opts[#opts + 1] = toLabel(s.title or s.name or "?") end
    end
    scriptDD:Refresh(opts)
    if opts[1] then
        scriptDD:Set(opts[1])
        selectScript(opts[1])
        if auto and #opts == 1 then task.defer(launch) end
    else st.scriptData = nil end
end

local function loadManifest(bust)
    local raw = fetch(CFG.MANIFEST, CFG.MANIFEST, bust)
    if not raw then st.source = "offline"; if W then W:Notify({ Title = "Offline", Content = "manifest.json не загружен" }) end; return end
    local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if not ok or type(data) ~= "table" then st.source = "invalid"; return end
    st.manifest = data
    st.source = "online"
    local games = data.games or data
    if type(games) ~= "table" then games = {} end
    local list = {}
    for _, g in ipairs(games) do list[#list + 1] = toLabel(g.title or g.id or "?") end
    gameDD:Refresh(list)
    if list[1] then gameDD:Set(list[1]); selectGame(list[1], false) else scriptDD:Refresh({}) end
    if W then W:Notify({ Title = "Manifest", Content = string.format("%d game(s) · %s", #list, st.source) }) end
end

Tab:CreateSection("SELECT", 1)
gameDD = Tab:CreateDropdown({ Name = "Game", Options = {}, Order = 2, Callback = function(o) selectGame(o, true) end })
scriptDD = Tab:CreateDropdown({ Name = "Script", Options = {}, Order = 3, Callback = function(o)
    selectScript(o)
    if #((st.gameData and st.gameData.scripts) or {}) == 1 then task.defer(launch) end
end })
Tab:CreateSection("ACTIONS", 4)
Tab:CreateButton({ Name = "RUN SELECTED", Order = 5, Primary = true, Callback = launch })
Tab:CreateButton({ Name = "Reload Manifest", Order = 6, Callback = function() loadManifest(true) end })
Tab:CreateButton({ Name = "Unload All", Order = 7, Callback = function() fullUnload() end })

Info:CreateSection("ABOUT", 1)
local info = inst("TextLabel", { Size = UDim2.new(1, 0, 0, 120), BackgroundColor3 = T.panel, BackgroundTransparency = 0.35, Text = "Loading...", TextColor3 = T.mid, TextSize = 11, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, LayoutOrder = 2, ZIndex = 2 }, Info.page)
corner(info, 5); stroke(info, 0.85)
inst("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, info)
local function updateInfo()
    if not info.Parent then return end
    local games = st.manifest and (st.manifest.games or st.manifest) or {}
    local cnt = type(games) == "table" and #games or 0
    info.Text = string.format("Repo: %s\nBranch: %s\nSource: %s\nGames: %d\nCache: %s", CFG.REPO, CFG.BRANCH, st.source, cnt, CFG.CACHE)
end

-- глобальный обработчик клавиш, живёт после закрытия окна
if getgenv().OneIQ_KeyHandler then pcall(function() getgenv().OneIQ_KeyHandler:Disconnect() end) end
getgenv().OneIQ_KeyHandler = UIS.InputBegan:Connect(function(i, gp)
    if hubUnloaded then return end
    if UIS:GetFocusedTextBox() then return end
    if i.KeyCode == Enum.KeyCode.U then
        task.defer(function() fullUnload() end)
    elseif i.KeyCode == Enum.KeyCode.R then
        if W then task.defer(function() loadManifest(true) end) end
    end
end)

task.spawn(function()
    pcall(mkdir, CFG.CACHE)
    loadManifest(false)
    task.wait(0.2)
    updateInfo()
    if W then W:Notify({ Title = "1 IQ", Content = "B toggle · R reload · U full unload" }) end
end)
