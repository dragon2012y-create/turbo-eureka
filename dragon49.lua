--// DRAGON HUB — Dashboard UI (ลบ UI เก่าทั้งหมด แล้วเขียนใหม่ตามรูป)
--// ไม่ใช้ WindUI / ไม่มีหน้าคีย์ — เป็น UI ล้วนๆ ที่เขียนเอง

--------------------------------------------------
-- ตั้งค่า (แก้ได้)
--------------------------------------------------
local CONFIG = {
    Name     = "DRAGON HUB",
    Subtitle = "Steal with Spider Arms",
    Discord  = "discord.gg/yourlink",
    Pages    = { "Dashboard", "Steal", "Pets", "Training", "Misc", "Config" },
}

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local StatsService     = game:GetService("Stats")
local camera           = workspace.CurrentCamera
local lp               = Players.LocalPlayer

--------------------------------------------------
-- สี
--------------------------------------------------
local C = {
    Window  = Color3.fromRGB(13, 14, 19),
    Side    = Color3.fromRGB(14, 15, 20),
    Card    = Color3.fromRGB(19, 20, 27),
    Line    = Color3.fromRGB(32, 33, 42),
    Text    = Color3.fromRGB(235, 236, 245),
    Sub     = Color3.fromRGB(120, 122, 138),
    Accent  = Color3.fromRGB(150, 85, 235),
    Green   = Color3.fromRGB(60, 200, 110),
    Yellow  = Color3.fromRGB(245, 190, 40),
    Red     = Color3.fromRGB(240, 75, 70),
    Blue    = Color3.fromRGB(60, 150, 255),
    Discord = Color3.fromRGB(88, 101, 242),
}

--------------------------------------------------
-- ตัวช่วย
--------------------------------------------------
local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end
local function corner(o, r) return new("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function stroke(o, color, t, tr)
    return new("UIStroke", { Color = color, Thickness = t or 1, Transparency = tr or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
local function label(parent, props)
    props.BackgroundTransparency = 1
    props.Font = props.Font or Enum.Font.Gotham
    props.TextColor3 = props.TextColor3 or C.Text
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    return new("TextLabel", props, parent)
end
local function pad(o, l, t, r, b)
    return new("UIPadding", { PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t),
        PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b) }, o)
end
local function tween(o, t, props) TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad), props):Play() end

local function makeDraggable(handle, target)
    local dragging, startPos, startInput
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, startInput, startPos = true, i.Position, target.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startInput
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

--------------------------------------------------
-- ScreenGui
--------------------------------------------------
local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
local ok = pcall(function() return parentGui.Name end)
if not ok then parentGui = lp:WaitForChild("PlayerGui") end

pcall(function()
    local old = parentGui:FindFirstChild("DRAGON_Dashboard")
    if old then old:Destroy() end
end)

local gui = new("ScreenGui", {
    Name = "DRAGON_Dashboard", ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parentGui)

--------------------------------------------------
-- หน้าต่างหลัก
--------------------------------------------------
local W, H = 640, 340
local window = new("Frame", {
    Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(W, H), BackgroundColor3 = C.Window, BorderSizePixel = 0,
    ClipsDescendants = true,
}, gui)
corner(window, 18)
stroke(window, C.Line, 1, 0.2)

local uiScale = new("UIScale", {}, window)
local function updateScale()
    local vp = camera.ViewportSize
    uiScale.Scale = math.min(1, (vp.X - 20) / W, (vp.Y - 20) / H)
end
updateScale()
camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)

--------------------------------------------------
-- ปุ่มลอยด้านบน (สี่เหลี่ยมมีเพชร) เปิด/ปิดเมนู
--------------------------------------------------
local toggleBtn = new("TextButton", {
    Name = "Toggle", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6),
    Size = UDim2.fromOffset(46, 46), BackgroundColor3 = Color3.fromRGB(14, 12, 24),
    Text = "◆", TextSize = 26, TextColor3 = C.Accent, Font = Enum.Font.GothamBold,
    AutoButtonColor = false, ZIndex = 50,
}, gui)
corner(toggleBtn, 12)
stroke(toggleBtn, C.Accent, 1, 0.6)

local isOpen = true
local function setOpen(v)
    isOpen = v
    window.Visible = v
end
toggleBtn.MouseButton1Click:Connect(function() setOpen(not isOpen) end)
makeDraggable(toggleBtn, toggleBtn)

--------------------------------------------------
-- Sidebar
--------------------------------------------------
local SIDE_W = 210
local side = new("Frame", {
    Size = UDim2.new(0, SIDE_W, 1, 0), BackgroundColor3 = C.Side, BorderSizePixel = 0,
}, window)
new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
    Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = C.Line, BorderSizePixel = 0 }, side)

-- จุดเขียว/เหลือง/แดง (บนซ้าย)
local function dot(x, color, onClick)
    local b = new("TextButton", {
        Position = UDim2.fromOffset(x, 17), Size = UDim2.fromOffset(13, 13),
        BackgroundColor3 = color, Text = "", AutoButtonColor = false, BorderSizePixel = 0,
    }, side)
    corner(b, 99)
    if onClick then b.MouseButton1Click:Connect(onClick) end
    return b
end
dot(14, C.Red, function() gui:Destroy() end)
dot(32, C.Yellow, function() setOpen(false) end)
dot(50, Color3.fromRGB(40, 42, 50), nil)

-- ปุ่มภาษา
local langButtons = {}
local function setLang(name)
    for n, b in pairs(langButtons) do
        local on = (n == name)
        tween(b, 0.15, { BackgroundColor3 = on and C.Accent or Color3.fromRGB(28, 29, 38) })
        b.TextColor3 = on and Color3.new(1, 1, 1) or C.Sub
    end
end
for i, n in ipairs({ "English", "Indonesia" }) do
    local b = new("TextButton", {
        Position = UDim2.fromOffset(70 + (i - 1) * 70, 12), Size = UDim2.fromOffset(66, 24),
        BackgroundColor3 = Color3.fromRGB(28, 29, 38), Text = n, TextSize = 11,
        Font = Enum.Font.GothamBold, TextColor3 = C.Sub, AutoButtonColor = false,
    }, side)
    corner(b, 7)
    langButtons[n] = b
    b.MouseButton1Click:Connect(function() setLang(n) end)
end
setLang("English")

-- แบรนด์
new("Frame", { Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = C.Line, BorderSizePixel = 0 }, side)

local logo = new("TextLabel", {
    Position = UDim2.fromOffset(14, 58), Size = UDim2.fromOffset(40, 40),
    BackgroundColor3 = Color3.fromRGB(22, 20, 34), Text = "◆", TextSize = 22,
    TextColor3 = C.Accent, Font = Enum.Font.GothamBold,
}, side)
corner(logo, 10)
label(side, { Position = UDim2.fromOffset(64, 60), Size = UDim2.new(1, -110, 0, 20),
    Text = CONFIG.Name, TextSize = 16, Font = Enum.Font.GothamBold, TextColor3 = Color3.fromRGB(170, 110, 255) })
label(side, { Position = UDim2.fromOffset(64, 80), Size = UDim2.new(1, -110, 0, 16),
    Text = CONFIG.Subtitle, TextSize = 11, TextColor3 = C.Sub, TextTruncate = Enum.TextTruncate.AtEnd })
label(side, { Position = UDim2.new(1, -34, 0, 66), Size = UDim2.fromOffset(24, 24),
    Text = "🌐", TextSize = 16, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = C.Sub })

new("Frame", { Position = UDim2.fromOffset(0, 110), Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = C.Line, BorderSizePixel = 0 }, side)

-- รายการเมนู
local nav = new("ScrollingFrame", {
    Position = UDim2.fromOffset(0, 118), Size = UDim2.new(1, 0, 1, -118 - 64),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
    AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
}, side)
new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, nav)
pad(nav, 12, 2, 12, 2)

-- ผู้ใช้ด้านล่าง
local userBar = new("Frame", {
    AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
    Size = UDim2.new(1, 0, 0, 62), BackgroundColor3 = C.Side, BorderSizePixel = 0,
}, side)
new("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.Line, BorderSizePixel = 0 }, userBar)
local sbAvatar = new("ImageLabel", {
    Position = UDim2.fromOffset(14, 12), Size = UDim2.fromOffset(40, 40),
    BackgroundColor3 = Color3.fromRGB(30, 30, 40), Image = "",
}, userBar)
corner(sbAvatar, 99)
label(userBar, { Position = UDim2.fromOffset(62, 14), Size = UDim2.new(1, -70, 0, 18),
    Text = lp.DisplayName, TextSize = 13, Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd })
label(userBar, { Position = UDim2.fromOffset(62, 32), Size = UDim2.new(1, -70, 0, 14),
    Text = "@" .. lp.Name, TextSize = 11, TextColor3 = C.Sub, TextTruncate = Enum.TextTruncate.AtEnd })

--------------------------------------------------
-- ฝั่งขวา: header
--------------------------------------------------
local main = new("Frame", {
    Position = UDim2.fromOffset(SIDE_W, 0), Size = UDim2.new(1, -SIDE_W, 1, 0),
    BackgroundTransparency = 1,
}, window)

local header = new("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1 }, main)
new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
    Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.Line, BorderSizePixel = 0 }, header)

local pageTitle = label(header, { Position = UDim2.fromOffset(16, 0), Size = UDim2.fromOffset(110, 48),
    Text = "Dashboard", TextSize = 15, TextColor3 = Color3.fromRGB(200, 202, 215) })

local search = new("TextBox", {
    Position = UDim2.new(0, 126, 0.5, -15), Size = UDim2.new(1, -126 - 100, 0, 30),
    BackgroundColor3 = Color3.fromRGB(22, 23, 31), Text = "", PlaceholderText = "Search feature...",
    PlaceholderColor3 = C.Sub, TextColor3 = C.Text, TextSize = 12, Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
}, header)
corner(search, 8)
pad(search, 10, 0, 10, 0)

local fpsTop = label(header, { Position = UDim2.new(1, -92, 0, 0), Size = UDim2.fromOffset(56, 48),
    Text = "-- FPS", TextSize = 12, TextColor3 = Color3.fromRGB(200, 202, 215),
    TextXAlignment = Enum.TextXAlignment.Right })
local moveIcon = label(header, { Position = UDim2.new(1, -32, 0, 0), Size = UDim2.fromOffset(24, 48),
    Text = "✥", TextSize = 18, TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Center })
makeDraggable(header, window)

--------------------------------------------------
-- หน้าเพจ
--------------------------------------------------
local pagesHolder = new("Frame", {
    Position = UDim2.fromOffset(0, 49), Size = UDim2.new(1, 0, 1, -49), BackgroundTransparency = 1,
}, main)

local pages, navItems = {}, {}

local function makePage(name)
    local p = new("ScrollingFrame", {
        Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = C.Line,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false,
    }, pagesHolder)
    new("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, p)
    pad(p, 14, 12, 14, 12)
    pages[name] = p
    return p
end

local function showPage(name)
    for n, p in pairs(pages) do p.Visible = (n == name) end
    for n, item in pairs(navItems) do
        local on = (n == name)
        tween(item.btn, 0.15, { BackgroundTransparency = on and 0 or 1 })
        item.txt.TextColor3 = on and C.Text or C.Sub
    end
    pageTitle.Text = name
end

for i, name in ipairs(CONFIG.Pages) do
    makePage(name)
    local btn = new("TextButton", {
        LayoutOrder = i, Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Color3.fromRGB(20, 21, 28),
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Name = name,
    }, nav)
    corner(btn, 10)
    local txt = label(btn, { Size = UDim2.new(1, -28, 1, 0), Position = UDim2.fromOffset(18, 0),
        Text = name, TextSize = 15, TextColor3 = C.Sub })
    navItems[name] = { btn = btn, txt = txt }
    btn.MouseButton1Click:Connect(function() showPage(name) end)
end

-- ค้นหา: กรองรายการเมนู
search:GetPropertyChangedSignal("Text"):Connect(function()
    local q = search.Text:lower()
    for n, item in pairs(navItems) do
        item.btn.Visible = (q == "") or n:lower():find(q, 1, true) ~= nil
    end
end)

-- หน้าเปล่าสำหรับเมนูอื่น
for _, name in ipairs(CONFIG.Pages) do
    if name ~= "Dashboard" then
        label(pages[name], { Size = UDim2.new(1, 0, 0, 24), Text = name .. " — ยังไม่มีเนื้อหา",
            TextSize = 13, TextColor3 = C.Sub })
    end
end

--------------------------------------------------
-- Dashboard
--------------------------------------------------
local dash = pages["Dashboard"]

-- การ์ดโปรไฟล์
local profile = new("Frame", {
    LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 96), BackgroundColor3 = Color3.fromRGB(28, 26, 48),
}, dash)
corner(profile, 14)
stroke(profile, Color3.fromRGB(60, 52, 100), 1, 0.4)
new("UIGradient", {
    Color = ColorSequence.new(Color3.fromRGB(40, 30, 70), Color3.fromRGB(20, 24, 40)),
    Rotation = 20,
}, profile)

local avatar = new("ImageLabel", {
    Position = UDim2.fromOffset(14, 16), Size = UDim2.fromOffset(62, 62),
    BackgroundColor3 = Color3.fromRGB(30, 30, 40), Image = "",
}, profile)
corner(avatar, 99)
stroke(avatar, C.Accent, 2, 0)
local online = new("Frame", { Position = UDim2.fromOffset(60, 60), Size = UDim2.fromOffset(14, 14),
    BackgroundColor3 = C.Green, ZIndex = 3 }, profile)
corner(online, 99)
stroke(online, Color3.fromRGB(28, 26, 48), 2, 0)

label(profile, { Position = UDim2.fromOffset(92, 16), Size = UDim2.new(1, -230, 0, 24),
    Text = lp.DisplayName, TextSize = 18, Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd })
local greet = label(profile, { Position = UDim2.fromOffset(92, 42), Size = UDim2.new(1, -230, 0, 16),
    Text = "", TextSize = 11, TextColor3 = C.Sub, TextTruncate = Enum.TextTruncate.AtEnd })
label(profile, { Position = UDim2.fromOffset(92, 62), Size = UDim2.new(1, -230, 0, 16),
    Text = CONFIG.Subtitle .. " · " .. (UserInputService.TouchEnabled and "Mobile" or "PC"),
    TextSize = 11, TextColor3 = C.Sub, TextTruncate = Enum.TextTruncate.AtEnd })

do
    local h = tonumber(os.date("%H")) or 12
    local g = (h < 5 and "Good night") or (h < 12 and "Good morning") or (h < 18 and "Good afternoon") or (h < 22 and "Good evening") or "Good night"
    greet.Text = g .. " · @" .. lp.Name
end

local function pill(yPos)
    local f = new("Frame", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, yPos), Size = UDim2.fromOffset(104, 30),
        BackgroundColor3 = Color3.fromRGB(16, 16, 24),
    }, profile)
    corner(f, 99)
    stroke(f, Color3.fromRGB(60, 55, 90), 1, 0.5)
    local d = new("Frame", { Position = UDim2.fromOffset(12, 10), Size = UDim2.fromOffset(10, 10),
        BackgroundColor3 = C.Green }, f)
    corner(d, 99)
    local t = label(f, { Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -32, 1, 0),
        Text = "--", TextSize = 12, Font = Enum.Font.GothamMedium })
    return d, t
end
local pingDot, pingTxt = pill(14)
local fpsDot, fpsTxt = pill(52)

-- การ์ด Discord
local discord = new("Frame", {
    LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = C.Card,
}, dash)
corner(discord, 12)
stroke(discord, C.Line, 1, 0.3)
local dIcon = label(discord, { Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(40, 40),
    Text = "D", TextSize = 20, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Center })
dIcon.BackgroundTransparency = 0
dIcon.BackgroundColor3 = C.Discord
corner(dIcon, 10)
label(discord, { Position = UDim2.fromOffset(62, 9), Size = UDim2.new(1, -170, 0, 14),
    Text = "Join our Discord", TextSize = 11, TextColor3 = C.Sub })
label(discord, { Position = UDim2.fromOffset(62, 25), Size = UDim2.new(1, -170, 0, 20),
    Text = CONFIG.Discord, TextSize = 15, Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd })
local copyBtn = new("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(80, 28),
    BackgroundTransparency = 1, Text = "Tap to copy", TextSize = 11, Font = Enum.Font.GothamMedium,
    TextColor3 = C.Blue, AutoButtonColor = false,
}, discord)
copyBtn.MouseButton1Click:Connect(function()
    pcall(function() setclipboard(CONFIG.Discord) end)
    copyBtn.Text = "Copied!"
    task.delay(1.2, function() if copyBtn then copyBtn.Text = "Tap to copy" end end)
end)

-- หัวข้อ Account
local accHead = new("Frame", { LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1 }, dash)
local accDot = new("Frame", { Position = UDim2.fromOffset(2, 6), Size = UDim2.fromOffset(8, 8),
    BackgroundColor3 = C.Accent }, accHead)
corner(accDot, 99)
label(accHead, { Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -18, 1, 0),
    Text = "Account", TextSize = 13, TextColor3 = Color3.fromRGB(190, 192, 205) })

-- กริด 3 คอลัมน์
local grid = new("Frame", { LayoutOrder = 4, Size = UDim2.new(1, 0, 0, 66 * 2 + 8), BackgroundTransparency = 1 }, dash)
new("UIGridLayout", {
    CellSize = UDim2.new(1 / 3, -6, 0, 66), CellPadding = UDim2.fromOffset(8, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, grid)

local statLabels = {}
local function statCard(order, key, title, value, sub, color)
    local card = new("Frame", { LayoutOrder = order, BackgroundColor3 = C.Card }, grid)
    corner(card, 12)
    stroke(card, C.Line, 1, 0.3)
    local bar = new("Frame", { Position = UDim2.fromOffset(0, 14), Size = UDim2.new(0, 3, 1, -28),
        BackgroundColor3 = color, BorderSizePixel = 0 }, card)
    corner(bar, 99)
    label(card, { Position = UDim2.fromOffset(14, 7), Size = UDim2.new(1, -18, 0, 14),
        Text = title, TextSize = 11, TextColor3 = C.Sub })
    local v = label(card, { Position = UDim2.fromOffset(14, 20), Size = UDim2.new(1, -18, 0, 26),
        Text = value, TextSize = 21, Font = Enum.Font.GothamBold })
    local s = label(card, { Position = UDim2.fromOffset(14, 46), Size = UDim2.new(1, -18, 0, 14),
        Text = sub, TextSize = 10, TextColor3 = C.Sub, TextTruncate = Enum.TextTruncate.AtEnd })
    statLabels[key] = { value = v, sub = s }
end

statCard(1, "Money",    "Money",      "0",   "Income 0/s",  C.Yellow)
statCard(2, "MoneySec", "Money / sec", "0",  "measured",    C.Green)
statCard(3, "Strength", "Strength",   "0",   "0 arms",      C.Blue)
statCard(4, "Trainer",  "Trainer",    "0/0", "—",           C.Accent)
statCard(5, "Pets",     "Pets",       "0/0", "0 pets",      C.Blue)
statCard(6, "Smasher",  "Smasher",    "0/0", "0 eggs / smash", C.Accent)

-- แถบ Next Arm
local nextCard = new("Frame", { LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = C.Card }, dash)
corner(nextCard, 12)
stroke(nextCard, C.Line, 1, 0.3)
local nBar = new("Frame", { Position = UDim2.fromOffset(0, 12), Size = UDim2.new(0, 3, 1, -24),
    BackgroundColor3 = C.Accent, BorderSizePixel = 0 }, nextCard)
corner(nBar, 99)
label(nextCard, { Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -80, 0, 16),
    Text = "Next Arm", TextSize = 11, TextColor3 = C.Sub })
local nextPct = label(nextCard, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 8),
    Size = UDim2.fromOffset(50, 16), Text = "0%", TextSize = 11, TextColor3 = C.Sub,
    TextXAlignment = Enum.TextXAlignment.Right })
local track = new("Frame", { Position = UDim2.fromOffset(14, 34), Size = UDim2.new(1, -28, 0, 8),
    BackgroundColor3 = Color3.fromRGB(30, 31, 40), BorderSizePixel = 0 }, nextCard)
corner(track, 99)
local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.Accent, BorderSizePixel = 0 }, track)
corner(fill, 99)

--------------------------------------------------
-- API สำหรับให้สคริปต์อื่นอัปเดตตัวเลข
--   DragonUI.SetStat("Money", "2.8M", "Income 1.6K/s")
--   DragonUI.SetNextArm(0.47)
--------------------------------------------------
local API = {}
function API.SetStat(key, value, sub)
    local s = statLabels[key]
    if not s then return end
    if value ~= nil then s.value.Text = tostring(value) end
    if sub ~= nil then s.sub.Text = tostring(sub) end
end
function API.SetNextArm(p)
    p = math.clamp(tonumber(p) or 0, 0, 1)
    nextPct.Text = math.floor(p * 100 + 0.5) .. "%"
    tween(fill, 0.25, { Size = UDim2.fromScale(p, 1) })
end
function API.Show() setOpen(true) end
function API.Hide() setOpen(false) end
function API.Destroy() gui:Destroy() end
pcall(function() getgenv().DragonUI = API end)

--------------------------------------------------
-- รูปโปรไฟล์ / FPS / Ping
--------------------------------------------------
task.spawn(function()
    local ok2, img = pcall(function()
        return Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
    end)
    if ok2 then avatar.Image = img; sbAvatar.Image = img end
end)

local function levelColor(v, good, mid, invert)
    if invert then
        return (v <= good and C.Green) or (v <= mid and C.Yellow) or C.Red
    end
    return (v >= good and C.Green) or (v >= mid and C.Yellow) or C.Red
end

local frames, last = 0, os.clock()
RunService.RenderStepped:Connect(function()
    frames += 1
    local now = os.clock()
    if now - last >= 0.5 then
        local fps = math.floor(frames / (now - last) + 0.5)
        frames, last = 0, now
        fpsTop.Text = fps .. " FPS"
        fpsTxt.Text = fps .. " FPS"
        fpsDot.BackgroundColor3 = levelColor(fps, 50, 30, false)

        local ping = 0
        pcall(function() ping = math.floor(StatsService.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
        pingTxt.Text = ping .. " ms"
        pingDot.BackgroundColor3 = levelColor(ping, 120, 250, true)
    end
end)

showPage("Dashboard")
