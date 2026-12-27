-- 1 IQ Hub (ASCII only) | B: toggle, R: reload, U: full unload
local P = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local HS = game:GetService("HttpService")
local LP = P.LocalPlayer

local alive, threads = true, {}
local function track(fn)
    local t = task.spawn(fn)
    threads[#threads + 1] = t
    return t
end

local T = {
    bg1 = Color3.fromRGB(11, 12, 17),
    bg2 = Color3.fromRGB(4, 5, 8),
    panel = Color3.fromRGB(12, 13, 19),
    hover = Color3.fromRGB(20, 22, 30),
    text = Color3.fromRGB(255, 255, 255),
    mid = Color3.fromRGB(190, 195, 205),
    dim = Color3.fromRGB(110, 115, 125),
}

local function inst(c, p, parent)
    local i = Instance.new(c)
    if p then
        for k, v in pairs(p) do
            pcall(function() i[k] = v end)
        end
    end
    if parent then i.Parent = parent end
    return i
end
local function corner(p, r) return inst("UICorner", {CornerRadius = UDim.new(0, r or 6)}, p) end
local function strk(p, tr) return inst("UIStroke", {Color = T.text, Thickness = 1, Transparency = tr or 0.82, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, p) end

local function lbl(v)
    local t = type(v)
    if t == "string" then return v end
    if t == "number" or t == "boolean" then return tostring(v) end
    if t == "table" then
        for _, k in ipairs({"title", "name", "text", "label", "file", "path"}) do
            if type(v[k]) == "string" then return v[k] end
        end
        for _, x in pairs(v) do
            if type(x) == "string" then return x end
        end
        return "[obj]"
    end
    return tostring(v)
end
local function toList(t)
    if type(t) ~= "table" then return {} end
    local o = {}
    for _, v in ipairs(t) do o[#o + 1] = v end
    if #o == 0 then
        for _, v in pairs(t) do o[#o + 1] = v end
    end
    return o
end
local function stripBOM(s)
    if type(s) == "string" and s:sub(1, 3) == "\239\187\191" then return s:sub(4) end
    return s
end

local function parseJSON(str)
    if type(str) ~= "string" then return nil end
    str = stripBOM(str)
    local ok, res = pcall(function() return HS:JSONDecode(str) end)
    if ok and type(res) == "table" then return res end
    local s = str
    s = s:gsub('"([^"\\]+)"%s*:', '["%1"]=')
    s = s:gsub('%[', '{'):gsub('%]', '}')
    s = s:gsub('%f[%w]null%f[%W]', 'nil')
    local fn = loadstring("return " .. s)
    if not fn then return nil end
    local ok2, res2 = pcall(fn)
    if ok2 and type(res2) == "table" then return res2 end
    return nil
end

-- unload manager
local ses = {un = {}, th = {}, cn = {}, gu = {}, ge = {}, gs = {}, gg = {}}
local function cG()
    local o = {}
    local function a(p)
        if not p then return end
        local ok, k = pcall(function() return p:GetChildren() end)
        if ok and type(k) == "table" then
            for _, c in ipairs(k) do
                if typeof(c) == "Instance" and c:IsA("ScreenGui") then
                    o[c] = true
                end
            end
        end
    end
    a(LP:FindFirstChild("PlayerGui"))
    if type(gethui) == "function" then
        local ok, h = pcall(gethui)
        if ok and h then a(h) end
    end
    pcall(function() a(game:GetService("CoreGui")) end)
    return o
end
local function snapB()
    table.clear(ses.ge); table.clear(ses.gs); table.clear(ses.gg)
    for k, v in pairs(getgenv()) do ses.ge[k] = v end
    for k, v in pairs(_G) do ses.gs[k] = v end
    ses.gg = cG()
end
local function isUN(n)
    n = tostring(n):lower()
    for _, k in ipairs({"unload", "destroy", "stop", "close", "exit", "kill", "terminate", "shutdown", "disable", "cleanup"}) do
        if n:find(k) then return true end
    end
    return false
end
local vis = {}
local function scanV(v, pa, d)
    if d > 2 then return end
    local tv = typeof(v)
    if tv == "function" then
        if isUN(pa) then ses.un[pa] = v end
    elseif tv == "thread" then
        ses.th[#ses.th + 1] = v
    elseif tv == "RBXScriptConnection" then
        ses.cn[#ses.cn + 1] = v
    elseif tv == "Instance" then
        if v:IsA("ScreenGui") and not ses.gg[v] then
            ses.gu[#ses.gu + 1] = v
        end
    elseif type(v) == "table" and not vis[v] then
        vis[v] = true
        local c = 0
        for k, s in pairs(v) do
            c += 1
            if c > 300 then break end
            scanV(s, pa .. "." .. tostring(k), d + 1)
        end
    end
end
local function capU()
    table.clear(ses.un); table.clear(ses.th); table.clear(ses.cn); table.clear(ses.gu); table.clear(vis)
    local function ck(ct, sn, pr)
        for k, v in pairs(ct) do
            if sn[k] ~= v then
                if typeof(v) == "function" and isUN(tostring(k)) then
                    ses.un[pr .. ":" .. tostring(k)] = v
                else
                    scanV(v, pr .. "." .. tostring(k), 0)
                end
            end
        end
    end
    ck(getgenv(), ses.ge, "genv")
    ck(_G, ses.gs, "G")
    if type(getgenv().HubUnload) == "table" then
        for k, fn in pairs(getgenv().HubUnload) do
            if typeof(fn) == "function" then
                ses.un["HubUnload:" .. tostring(k)] = fn
            end
        end
    end
    for g in pairs(cG()) do
        if not ses.gg[g] then ses.gu[#ses.gu + 1] = g end
    end
end
local function runU(cl)
    for k, fn in pairs(ses.un) do
        pcall(fn)
        if cl then ses.un[k] = nil end
    end
    if getgenv().HubUnload then
        for k, fn in pairs(getgenv().HubUnload) do
            pcall(fn)
            getgenv().HubUnload[k] = nil
        end
    end
    for _, t in ipairs(ses.th) do
        pcall(function() task.cancel(t) end)
        pcall(function() coroutine.close(t) end)
    end
    if cl then table.clear(ses.th) end
    for _, c in ipairs(ses.cn) do
        pcall(function() c:Disconnect() end)
    end
    if cl then table.clear(ses.cn) end
    for _, g in ipairs(ses.gu) do
        pcall(function() if g and g.Parent then g:Destroy() end end)
    end
    if cl then table.clear(ses.gu) end
end

-- UI
local gui = inst("ScreenGui", {Name = "OneIQ", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, LP:WaitForChild("PlayerGui"))
if type(gethui) == "function" then
    local ok, h = pcall(gethui)
    if ok and h then gui.Parent = h end
end

local root = inst("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 520, 0, 420), BackgroundColor3 = T.bg1, BorderSizePixel = 0, ClipsDescendants = true}, gui)
corner(root, 10)
inst("UIGradient", {Color = ColorSequence.new({ColorSequenceKeypoint.new(0, T.bg1), ColorSequenceKeypoint.new(1, T.bg2)}), Rotation = 90}, root)
strk(root, 0.75)

local stars = inst("Frame", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 1}, root)
local sList = {}
for i = 1, 60 do
    local s = (i % 8 == 0) and 2 or 1
    local a = 0.35 + math.random() * 0.5
    local d = inst("Frame", {Size = UDim2.new(0, s, 0, s), Position = UDim2.new(math.random(), 0, math.random(), 0), BackgroundColor3 = T.text, BackgroundTransparency = a, BorderSizePixel = 0, ZIndex = 1}, stars)
    sList[i] = {o = d, b = a}
end
track(function()
    while alive and stars.Parent do
        task.wait(0.25)
        for _ = 1, 4 do
            local e = sList[math.random(1, #sList)]
            if e and e.o.Parent then
                TS:Create(e.o, TweenInfo.new(0.5), {BackgroundTransparency = math.clamp(e.b + (math.random() - 0.5) * 0.5, 0.1, 0.95)}):Play()
            end
        end
    end
end)

inst("Frame", {Size = UDim2.new(0, 2, 0, 26), Position = UDim2.new(0, 16, 0, 10), BackgroundColor3 = T.text, BorderSizePixel = 0, ZIndex = 3}, root)
inst("TextLabel", {Size = UDim2.new(1, -140, 0, 20), Position = UDim2.new(0, 26, 0, 8), BackgroundTransparency = 1, Text = "1 IQ", TextColor3 = T.text, TextSize = 15, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3}, root)
inst("TextLabel", {Size = UDim2.new(1, -140, 0, 12), Position = UDim2.new(0, 26, 0, 27), BackgroundTransparency = 1, Text = "COSMIC // MULTI-GAME", TextColor3 = T.dim, TextSize = 9, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3}, root)

local closeB = inst("TextButton", {Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(1, -38, 0, 10), BackgroundColor3 = T.panel, BackgroundTransparency = 0.4, Text = "X", TextColor3 = T.mid, TextSize = 13, Font = Enum.Font.GothamBold, AutoButtonColor = false, ZIndex = 3}, root)
corner(closeB, 4)
closeB.MouseButton1Click:Connect(function() gui.Enabled = false end)

local drag, ds, sp
root.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        if i.Position.Y - root.AbsolutePosition.Y < 44 then
            drag, ds, sp = true, i.Position, root.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then drag = false end
            end)
        end
    end
end)
UIS.InputChanged:Connect(function(i)
    if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
        local d = i.Position - ds
        root.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
    end
end)

inst("Frame", {Size = UDim2.new(1, -32, 0, 1), Position = UDim2.new(0, 16, 0, 44), BackgroundColor3 = T.text, BackgroundTransparency = 0.88, BorderSizePixel = 0, ZIndex = 3}, root)

local content = inst("Frame", {Position = UDim2.new(0, 0, 0, 54), Size = UDim2.new(1, 0, 1, -80), BackgroundTransparency = 1, ZIndex = 2}, root)
inst("UIPadding", {PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 16)}, content)
inst("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, content)

local statusLbl = inst("TextLabel", {Size = UDim2.new(1, -32, 0, 18), Position = UDim2.new(0, 16, 1, -24), BackgroundTransparency = 1, Text = "STATUS: loading...", TextColor3 = T.dim, TextSize = 9, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3}, root)
local function setStatus(t)
    if statusLbl then statusLbl.Text = "STATUS: " .. tostring(t) end
end

local notifArea = inst("Frame", {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -24, 1, -24), Size = UDim2.new(0, 280, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 10}, gui)
inst("UIListLayout", {Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom, SortOrder = Enum.SortOrder.LayoutOrder}, notifArea)
local function notify(title, text, dur)
    if not notifArea or not notifArea.Parent then return end
    local n = inst("Frame", {Size = UDim2.new(1, 0, 0, 50), BackgroundColor3 = T.panel, BackgroundTransparency = 0.05, BorderSizePixel = 0, ZIndex = 10}, notifArea)
    corner(n, 6)
    strk(n, 0.7)
    inst("TextLabel", {Size = UDim2.new(1, -20, 0, 16), Position = UDim2.new(0, 10, 0, 6), BackgroundTransparency = 1, Text = tostring(title), TextColor3 = T.text, TextSize = 12, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10}, n)
    inst("TextLabel", {Size = UDim2.new(1, -20, 0, 16), Position = UDim2.new(0, 10, 0, 24), BackgroundTransparency = 1, Text = tostring(text), TextColor3 = T.mid, TextSize = 10, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 10}, n)
    task.delay(dur or 4, function()
        if n.Parent then n:Destroy() end
    end)
end

local function section(name, ord)
    inst("TextLabel", {Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Text = name:upper(), TextColor3 = T.dim, TextSize = 9, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = ord or 0, ZIndex = 2}, content)
end
local function button(name, ord, primary, cb)
    local b = inst("TextButton", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = primary and T.text or T.panel, BackgroundTransparency = primary and 0 or 0.3, Text = "", AutoButtonColor = false, LayoutOrder = ord or 0, ZIndex = 2}, content)
    corner(b, 5)
    local st = strk(b, primary and 1 or 0.82)
    inst("TextLabel", {Size = UDim2.new(1, -24, 1, 0), Position = UDim2.new(0, 12, 0, 0), BackgroundTransparency = 1, Text = name, TextColor3 = primary and Color3.new(0, 0, 0) or T.text, TextSize = 12, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2}, b)
    b.MouseButton1Click:Connect(function()
        if cb then pcall(cb) end
    end)
    b.MouseEnter:Connect(function()
        if primary then
            TS:Create(b, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(220, 220, 220)}):Play()
        else
            TS:Create(b, TweenInfo.new(0.1), {BackgroundColor3 = T.hover, BackgroundTransparency = 0.1}):Play()
            st.Transparency = 0.55
        end
    end)
    b.MouseLeave:Connect(function()
        if primary then
            TS:Create(b, TweenInfo.new(0.1), {BackgroundColor3 = T.text}):Play()
        else
            TS:Create(b, TweenInfo.new(0.1), {BackgroundColor3 = T.panel, BackgroundTransparency = 0.3}):Play()
            st.Transparency = 0.82
        end
    end)
end
local function dropdown(name, ord, cb)
    local cont = inst("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = ord or 0, ZIndex = 2}, content)
    local btn = inst("TextButton", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = T.panel, BackgroundTransparency = 0.3, Text = "", AutoButtonColor = false, ZIndex = 2}, cont)
    corner(btn, 5)
    local st = strk(btn, 0.82)
    inst("TextLabel", {Size = UDim2.new(0.4, -12, 1, 0), Position = UDim2.new(0, 12, 0, 0), BackgroundTransparency = 1, Text = name, TextColor3 = T.dim, TextSize = 11, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2}, btn)
    local val = inst("TextLabel", {Size = UDim2.new(0.6, -34, 1, 0), Position = UDim2.new(0.4, 0, 0, 0), BackgroundTransparency = 1, Text = "(loading)", TextColor3 = T.text, TextSize = 12, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 2}, btn)
    local arr = inst("TextLabel", {Size = UDim2.new(0, 18, 1, 0), Position = UDim2.new(1, -22, 0, 0), BackgroundTransparency = 1, Text = "v", TextColor3 = T.dim, TextSize = 11, Font = Enum.Font.GothamBold, ZIndex = 2}, btn)
    local optsF = inst("Frame", {Size = UDim2.new(1, 0, 0, 0), Position = UDim2.new(0, 0, 0, 38), BackgroundColor3 = T.panel, BackgroundTransparency = 0.05, Visible = false, ClipsDescendants = true, ZIndex = 3}, cont)
    corner(optsF, 5)
    strk(optsF, 0.75)
    inst("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}, optsF)
    inst("UIPadding", {PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4)}, optsF)
    local sel, exp, opts = nil, false, {}
    local function rs()
        if exp and #opts > 0 then
            local n = #opts
            cont.Size = UDim2.new(1, 0, 0, 38 + n * 26 + 8)
            optsF.Size = UDim2.new(1, 0, 0, n * 26 + 8)
            optsF.Visible = true
        else
            cont.Size = UDim2.new(1, 0, 0, 34)
            optsF.Visible = false
            optsF.Size = UDim2.new(1, 0, 0, 0)
            exp = false
        end
    end
    local function bd()
        for _, c in ipairs(optsF:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        for i, opt in ipairs(opts) do
            local b = inst("TextButton", {Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = T.hover, BackgroundTransparency = 1, Text = lbl(opt), TextColor3 = T.mid, TextSize = 11, Font = Enum.Font.GothamMedium, AutoButtonColor = false, LayoutOrder = i, ZIndex = 4}, optsF)
            corner(b, 4)
            b.MouseButton1Click:Connect(function()
                sel = opt
                val.Text = lbl(opt)
                exp = false
                rs()
                arr.Text = "v"
                if cb then pcall(cb, opt) end
            end)
            b.MouseEnter:Connect(function()
                TS:Create(b, TweenInfo.new(0.08), {BackgroundTransparency = 0.85}):Play()
                b.TextColor3 = T.text
            end)
            b.MouseLeave:Connect(function()
                TS:Create(b, TweenInfo.new(0.08), {BackgroundTransparency = 1}):Play()
                b.TextColor3 = T.mid
            end)
        end
    end
    btn.MouseButton1Click:Connect(function()
        if #opts == 0 then return end
        exp = not exp
        arr.Text = exp and "^" or "v"
        rs()
    end)
    btn.MouseEnter:Connect(function()
        TS:Create(btn, TweenInfo.new(0.1), {BackgroundTransparency = 0.1}):Play()
        st.Transparency = 0.55
    end)
    btn.MouseLeave:Connect(function()
        TS:Create(btn, TweenInfo.new(0.1), {BackgroundTransparency = 0.3}):Play()
        st.Transparency = 0.82
    end)
    bd()
    return {
        Set = function(v)
            sel = v
            val.Text = v ~= nil and lbl(v) or "(empty)"
        end,
        Get = function() return sel end,
        Refresh = function(l)
            opts = l or {}
            if #opts > 0 then
                if sel == nil or not table.find(opts, sel) then sel = opts[1] end
                val.Text = lbl(sel)
            else
                sel = nil
                val.Text = "(empty)"
            end
            bd()
            if exp then rs() end
        end,
    }
end

-- HUB
local CFG = {REPO = "jdhdudhrhr-maker/my-scripts", BRANCH = "main", MANIFEST = "manifest.json", CACHE = "hub/cache"}
local CDN = "https://cdn.jsdelivr.net/gh/" .. CFG.REPO .. "@" .. CFG.BRANCH .. "/"
local RAW = "https://raw.githubusercontent.com/" .. CFG.REPO .. "/" .. CFG.BRANCH .. "/"
local hasFS = type(readfile) == "function" and type(writefile) == "function" and type(isfile) == "function"

local function mkdir(p)
    if type(makefolder) ~= "function" then return end
    local cur = ""
    for _, x in ipairs(string.split(p, "/")) do
        cur = cur == "" and x or (cur .. "/" .. x)
        pcall(makefolder, cur)
    end
end
local function rcache(k)
    if not hasFS or not isfile(CFG.CACHE .. "/" .. k) then return nil end
    local ok, s = pcall(readfile, CFG.CACHE .. "/" .. k)
    return ok and type(s) == "string" and s or nil
end
local function wcache(k, s)
    if not hasFS then return end
    pcall(mkdir, CFG.CACHE)
    pcall(writefile, CFG.CACHE .. "/" .. k, s)
end

local function fetchRaw(rel, key, bust)
    local sfx = bust and ((rel:find("%?") and "&" or "?") .. "_t=" .. os.time()) or ""
    for _, b in ipairs({CDN, RAW}) do
        if type(game.HttpGet) == "function" then
            local ok, r = pcall(function() return game:HttpGet(b .. rel .. sfx) end)
            if ok and type(r) == "string" and #r > 0 then
                r = stripBOM(r)
                if key then wcache(key, r) end
                return r, true
            end
        end
    end
    local c = key and rcache(key)
    if c then return stripBOM(c), false end
    return nil, false
end
local function fetchJSON(rel, key, bust)
    local sfx = bust and ((rel:find("%?") and "&" or "?") .. "_t=" .. os.time()) or ""
    for _, b in ipairs({CDN, RAW}) do
        if type(game.HttpGet) == "function" then
            local ok, r = pcall(function() return game:HttpGet(b .. rel .. sfx) end)
            if ok and type(r) == "string" and #r > 0 then
                local d = parseJSON(r)
                if d then
                    if key then wcache(key, stripBOM(r)) end
                    return d, (b == CDN and "cdn" or "raw")
                end
            end
        end
    end
    local c = key and rcache(key)
    if c then
        local d = parseJSON(c)
        if d then return d, "cache" end
    end
    return nil, "offline"
end

getgenv().HubUnload = getgenv().HubUnload or {}

local st = {source = "loading", games = {}, gameData = nil, scriptData = nil, busy = false}
local gameDD, scriptDD
local hubUnloaded = false

local function fullUnload()
    if hubUnloaded then return end
    hubUnloaded = true
    alive = false
    runU(true)
    table.clear(ses.ge); table.clear(ses.gs); table.clear(ses.gg)
    for _, t in ipairs(threads) do
        pcall(function() task.cancel(t) end)
    end
    table.clear(threads)
    if gui then
        pcall(function() gui:Destroy() end)
        gui = nil
    end
    if getgenv().OneIQ_Key then
        pcall(function() getgenv().OneIQ_Key:Disconnect() end)
        getgenv().OneIQ_Key = nil
    end
    warn("[1IQ] fully unloaded")
end
getgenv().OneIQ_Unload = fullUnload

local function selectScript(t)
    st.scriptData = nil
    if st.gameData and st.gameData.scripts then
        for _, s in ipairs(toList(st.gameData.scripts)) do
            if lbl(s.title or s.name or s.file) == lbl(t) then
                st.scriptData = s
                break
            end
        end
    end
end

local function scriptCandidates(g, s)
    local cands = {}
    local function add(p)
        if type(p) == "string" and p ~= "" and not table.find(cands, p) then
            cands[#cands + 1] = p
        end
    end
    add(s.path)
    add(s.file)
    local sname = lbl(s.name or "")
    if sname:find("%.lua$") then add(sname) end
    local sid = lbl(g.id or g.name or "")
    local stitle = lbl(g.title or "")
    if sid ~= "" and sid ~= "?" then add(sid .. ".lua") end
    if stitle ~= "" and stitle ~= "?" then add(stitle:lower():gsub("%s+", "") .. ".lua") end
    if sname ~= "" and sname ~= "?" then
        if not sname:find("%.lua$") then sname = sname .. ".lua" end
        add(sname)
        if sid ~= "" and sid ~= "?" then
            add("scripts/" .. sid .. "/" .. sname)
            add(sid .. "/" .. sname)
        end
    end
    return cands
end

local function launch()
    if st.busy or hubUnloaded then return end
    local g, s = st.gameData, st.scriptData
    if not g or not s then
        notify("Error", "Select game and script")
        setStatus("no game/script selected")
        return
    end
    st.busy = true
    local name = lbl(s.title or s.name or "script")
    setStatus("fetching " .. name .. "...")
    local cands = scriptCandidates(g, s)
    if #cands == 0 then cands = {"rivals.lua"} end
    local src = nil
    for _, c in ipairs(cands) do
        local r = fetchRaw(c, nil, true)
        if r then
            src = r
            break
        end
    end
    if not src then
        warn("[1IQ] load fail: " .. name)
        notify("Load Failed", name .. " not found in repo")
        setStatus("failed: " .. name)
        st.busy = false
        return
    end
    local fn, err = loadstring(src, "=" .. name)
    if not fn then
        warn("[1IQ] compile: " .. tostring(err))
        notify("Compile Error", tostring(err))
        setStatus("compile error")
        st.busy = false
        return
    end
    runU(true)
    if gui then
        pcall(function() gui:Destroy() end)
        gui = nil
    end
    snapB()
    local ok, err2 = xpcall(fn, debug.traceback)
    if not ok then warn("[1IQ] runtime: " .. tostring(err2)) end
    capU()
    st.busy = false
end

local function selectGame(t, auto)
    st.gameData = nil
    for _, g in ipairs(st.games) do
        if lbl(g.title or g.id) == lbl(t) then
            st.gameData = g
            break
        end
    end
    local opts = {}
    if st.gameData and st.gameData.scripts then
        for _, s in ipairs(toList(st.gameData.scripts)) do
            opts[#opts + 1] = lbl(s.title or s.name or s.file or "?")
        end
    end
    scriptDD:Refresh(opts)
    if opts[1] then
        scriptDD:Set(opts[1])
        selectScript(opts[1])
        if auto and #opts == 1 then
            task.defer(launch)
        end
    else
        st.scriptData = nil
    end
end

local function loadManifest(bust)
    setStatus("loading manifest...")
    local d, src = fetchJSON(CFG.MANIFEST, CFG.MANIFEST, bust)
    st.source = src or "offline"
    if not d then
        st.games = {}
        gameDD:Refresh({})
        scriptDD:Refresh({})
        warn("[1IQ] manifest fail: " .. st.source)
        notify("Manifest Error", "Failed to load manifest.json")
        setStatus("manifest fail: " .. st.source)
        return
    end
    local games = d.games or d
    st.games = toList(games)
    local list = {}
    for _, g in ipairs(st.games) do
        list[#list + 1] = lbl(g.title or g.id or "?")
    end
    gameDD:Refresh(list)
    if list[1] then
        gameDD:Set(list[1])
        selectGame(list[1], false)
    else
        scriptDD:Refresh({})
    end
    warn("[1IQ] loaded: " .. #list .. " games (" .. st.source .. ")")
    notify("Manifest", #list .. " game(s) - " .. st.source)
    setStatus(#list .. " games - " .. st.source)
end

section("SELECT", 1)
gameDD = dropdown("Game", 2, function(o) selectGame(o, true) end)
scriptDD = dropdown("Script", 3, function(o)
    selectScript(o)
    if #toList((st.gameData and st.gameData.scripts) or {}) == 1 then
        task.defer(launch)
    end
end)
section("ACTIONS", 4)
button("RUN SELECTED", 5, true, launch)
button("Reload Manifest", 6, false, function() loadManifest(true) end)
button("Unload All", 7, false, fullUnload)

if getgenv().OneIQ_Key then
    pcall(function() getgenv().OneIQ_Key:Disconnect() end)
end
getgenv().OneIQ_Key = UIS.InputBegan:Connect(function(i)
    if hubUnloaded then return end
    if UIS:GetFocusedTextBox() then return end
    if i.KeyCode == Enum.KeyCode.U then
        task.defer(fullUnload)
    elseif i.KeyCode == Enum.KeyCode.R and gui then
        task.defer(function() loadManifest(true) end)
    end
end)

UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.B and gui then
        gui.Enabled = not gui.Enabled
    end
end)

task.spawn(function()
    pcall(mkdir, CFG.CACHE)
    loadManifest(false)
    task.wait(0.2)
    warn("[1IQ] ready - B toggle, R reload, U unload")
end)
