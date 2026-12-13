do
local okG, genv = pcall(function() return getgenv() end)
if not okG or type(genv) ~= "table" then genv = _G end
local fenv
pcall(function() fenv = getfenv(0) end)
local function get(name)
local v
pcall(function() v = genv[name] end)
if v == nil then pcall(function() v = _G[name] end) end
if v == nil and fenv then pcall(function() v = fenv[name] end) end
return v
end
local function put(name, value)
pcall(function() genv[name] = value end)
pcall(function() _G[name] = value end)
if fenv then pcall(function() fenv[name] = value end) end
end
local function alias(name, ...)
if type(get(name)) == "function" then return end
for _, other in ipairs({ ... }) do
local f = get(other)
if type(f) == "function" then put(name, f) return end
end
end
local function nested(tbl, field)
local t = get(tbl)
if type(t) == "table" and type(t[field]) == "function" then return t[field] end
end
if type(get("request")) ~= "function" then
local f = get("http_request") or get("httprequest")
or nested("syn", "request") or nested("http", "request") or nested("fluxus", "request")
if f then put("request", f) end
end
if type(get("http_request")) ~= "function" and type(get("request")) == "function" then
put("http_request", get("request"))
end
alias("getnamecallmethod", "get_namecall_method")
alias("getthreadidentity", "get_thread_identity", "getidentity", "get_thread_context", "getthreadcontext")
alias("getconnections", "get_signal_cons")
alias("firesignal", "fire_signal")
alias("getcustomasset", "getsynasset")
alias("gethui", "get_hidden_gui")
alias("setclipboard", "toclipboard", "set_clipboard")
alias("isfile", "is_file")
alias("readfile", "read_file")
alias("writefile", "write_file")
alias("makefolder", "make_folder")
alias("isfolder", "is_folder")
alias("listfiles", "list_files")
alias("delfile", "delete_file")
alias("getrawmetatable", "get_raw_metatable")
if type(get("getrawmetatable")) ~= "function" then
local dbg = get("debug")
if type(dbg) == "table" and type(dbg.getmetatable) == "function" then
put("getrawmetatable", dbg.getmetatable)
end
end
if type(get("newcclosure")) ~= "function" then put("newcclosure", function(f) return f end) end
if type(get("cloneref")) ~= "function" then put("cloneref", function(x) return x end) end
do
local sro, mkw, mkr = get("setreadonly"), get("make_writeable"), get("make_readonly")
local hasRaw = type(get("getrawmetatable")) == "function"
if hasRaw and (type(sro) == "function" or type(mkw) == "function") then
put("setreadonly", function(t, ro)
if type(sro) == "function" then
if pcall(sro, t, ro) then return end
end
if ro then
if type(mkr) == "function" then pcall(mkr, t) end
else
if type(mkw) == "function" then pcall(mkw, t) end
end
end)
end
end
if type(get("firesignal")) ~= "function" and type(get("getconnections")) == "function" then
local gc = get("getconnections")
put("firesignal", function(signal, ...)
local args = table.pack(...)
local ok, conns = pcall(gc, signal)
if not ok or type(conns) ~= "table" then return end
for _, c in ipairs(conns) do
pcall(function()
if type(c.Fire) == "function" then
c:Fire(table.unpack(args, 1, args.n))
elseif type(c.Function) == "function" then
c.Function(table.unpack(args, 1, args.n))
end
end)
end
end)
end
end
do
local env = (type(getgenv) == "function" and getgenv()) or _G
env.LOCOPANI_LOAD_ARGON = function()
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local C = {
bg = Color3.fromRGB(8, 8, 8),
bar = Color3.fromRGB(22, 22, 22),
row = Color3.fromRGB(34, 34, 34),
text = Color3.fromRGB(255, 248, 220),
dim = Color3.fromRGB(176, 169, 130),
accent = Color3.fromRGB(255, 205, 0),
white = Color3.new(1,1,1),
selected = Color3.fromRGB(82, 66, 0),
}
local FONT = Enum.Font.Gotham
local FONTB = Enum.Font.GothamMedium
local TS = 12
local ROW = 39
local LEFT = Enum.TextXAlignment.Left
local RIGHT = Enum.TextXAlignment.Right
local CENTER = Enum.TextXAlignment.Center
local Lib = { Flags = {}, SharedPreferences = {} }
local notifyHost = nil
-- On-demand tweens only; no per-frame animation loop.
local function smooth(obj, seconds, goal, style, direction)
    if not obj or not obj.Parent then return nil end
    local t = TweenService:Create(obj, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad,
        direction or Enum.EasingDirection.Out), goal)
    t:Play()
    return t
end
local function new(class, props, parent)
local o = Instance.new(class)
for k, v in pairs(props) do o[k] = v end
if parent then o.Parent = parent end
if o:IsA("GuiObject") and props.BackgroundColor3 and props.BackgroundTransparency ~= 1 then
    local rounding = Instance.new("UICorner")
    rounding.CornerRadius = UDim.new(0, 12)
    rounding.Parent = o
end
return o
end
local function label(parent, text, props)
local p = {
BackgroundTransparency = 1, BorderSizePixel = 0, Text = tostring(text or ""),
Font = FONT, TextSize = TS, TextColor3 = C.text, TextXAlignment = LEFT,
}
for k, v in pairs(props or {}) do p[k] = v end
return new("TextLabel", p, parent)
end
local function fire(cb, ...)
if type(cb) == "function" then task.spawn(cb, ...) end
end
local function isPress(i)
return i.UserInputType == Enum.UserInputType.MouseButton1
or i.UserInputType == Enum.UserInputType.Touch
end
local function setFlag(cfg, o, kind)
if not cfg or not cfg.Flag then return end
Lib.Flags[cfg.Flag] = o
local id = tostring(cfg.Flag)
local lower = string.lower(id)
local allowed = lower == "locopani_skychanger" or lower == "locopani_custom_skybox" or lower == "locopani_custom_maps"
    or lower == "locopani_ender_dragon" or lower == "locopani_character_aura"
    or lower == "locopani_uiscale" or lower == "locopani_showcharacter"
    or lower == "locopani_dynamicisland" or lower == "locopani_uifont"
    or lower == "locopani_uifontgame" or lower == "locopani_scorecolor_enabled"
    or lower == "locopani_scorecolor_color" or lower == "graphicsquality"
    or lower == "scoreeffectvisuals"
    or lower:match("^locopani_weather_") or lower:match("^locopani_companion_")
    or lower:match("^locopani_reze_") or lower:match("^locopani_custom_map_")
    or lower:match("^locopani_dragon_") or lower:match("^locopani_aura_")
    or lower:match("^locopani_sounds_")
if allowed and lower ~= "locopani_reze_test_event"
    and (kind == "toggle" or kind == "slider" or kind == "dropdown" or kind == "color") then
    Lib.SharedPreferences[id] = {control = o, cfg = cfg, kind = kind}
end
end
local function outline(target, alpha, width)
    local stroke = target:FindFirstChildOfClass("UIStroke")
    if not stroke then stroke = Instance.new("UIStroke"); stroke.Parent = target end
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color = C.white
    stroke.Transparency = alpha or .90
    stroke.Thickness = width or 1
    return stroke
end
-- Shared hover/press behavior for the icon rail and all interactive controls.
local function interactive(target, hit, iconScale)
    -- Borders and animated strokes belong exclusively to the category icons.
    local stroke = iconScale and outline(target, .90, 1) or nil
    local highlight
    local hovering, active, pressed = false, false, false
    local serial = 0
    local function paint(seconds)
        if not target.Parent then return end
        if stroke then
            smooth(stroke, seconds or .15, {Transparency = pressed and .20 or (hovering and .60 or (active and .65 or .90)),
                Thickness = pressed and 3.5 or (hovering and 2 or (active and 1.5 or 1))}, Enum.EasingStyle.Sine)
        else
            -- Lazy, borderless fill feedback; never changes a selected color or slider value.
            if not highlight and (hovering or pressed) then
                highlight = new("Frame", {Name="HoverFill", BackgroundColor3=C.white, BackgroundTransparency=1,
                    BorderSizePixel=0, Size=UDim2.fromScale(1,1), Active=false, ZIndex=hit.ZIndex+1},hit)
                local round = new("UICorner",{CornerRadius=UDim.new(0,12)},highlight)
            end
            if highlight then
                smooth(highlight,seconds or .15,{BackgroundTransparency=pressed and .88 or (hovering and .95 or 1)},Enum.EasingStyle.Sine)
            end
        end
        if iconScale then
            smooth(iconScale, seconds or .15, {Scale = pressed and 1.15 or (active and 1.10 or (hovering and 1.08 or 1))}, Enum.EasingStyle.Sine)
        end
    end
    hit.MouseEnter:Connect(function() hovering = true; paint() end)
    hit.MouseLeave:Connect(function() hovering = false; pressed = false; serial = serial + 1; paint() end)
    hit.InputBegan:Connect(function(i)
        if not isPress(i) then return end
        serial = serial + 1
        local ticket = serial
        pressed = true; paint(.10)
        task.delay(.10, function()
            if target.Parent and serial == ticket then pressed = false; paint(.12) end
        end)
    end)
    return function(value) active = value == true; paint(.18) end
end
local function hitArea(parent)
    local hit = new("TextButton", {
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
        Size = UDim2.fromScale(1, 1),
    }, parent)
    interactive(parent, hit)
    return hit
end
-- Draw small monochrome vector-style icons using Roblox UI primitives.
-- No external images, fonts, HTTP calls, or asset dependencies.
local function categoryIcon(parent, name, icon)
    local holder = new("Frame", {BackgroundTransparency=1, Size=UDim2.fromOffset(24,24),
        AnchorPoint=Vector2.new(.5,.5), Position=UDim2.fromScale(.5,.5)}, parent)
    local scale = new("UIScale", {Scale=1}, holder)
    local parts = {}
    local function segment(x1,y1,x2,y2,w)
        local dx,dy=x2-x1,y2-y1
        local f=Instance.new("Frame")
        f.AnchorPoint=Vector2.new(.5,.5); f.Position=UDim2.fromOffset((x1+x2)/2,(y1+y2)/2)
        f.Size=UDim2.fromOffset(math.sqrt(dx*dx+dy*dy),w or 1.6)
        f.Rotation=math.deg(math.atan2(dy,dx)); f.BorderSizePixel=0; f.BackgroundColor3=C.dim
        f.Parent=holder
        new("UICorner",{CornerRadius=UDim.new(1,0)},f)
        parts[#parts+1]={obj=f,prop="BackgroundColor3"}
    end
    local function shape(x,y,w,h,r,rotation)
        local f=new("Frame", {BackgroundTransparency=1, BorderSizePixel=0, AnchorPoint=Vector2.new(.5,.5),
            Position=UDim2.fromOffset(x+w/2,y+h/2), Size=UDim2.fromOffset(w,h), Rotation=rotation or 0},holder)
        new("UICorner", {CornerRadius=UDim.new(0,r or 2)}, f)
        local stroke=new("UIStroke",{Color=C.dim,Thickness=1.5,Transparency=0},f)
        parts[#parts+1]={obj=stroke,prop="Color"}
    end
    local function path(points)
        for i=1,#points-2,2 do segment(points[i],points[i+1],points[i+2],points[i+3]) end
    end
    local k=string.lower(tostring(icon or name or ""))
    local n=string.lower(tostring(name or ""))
    if k=="history" or n=="updates" then
        shape(4,4,16,16,8); path({12,7,12,12,16,14}); path({3,4,3,10,8,10})
    elseif k=="house" or n=="main" then
        path({3,11,12,3,21,11}); path({6,10,6,20,18,20,18,10}); path({10,20,10,14,14,14,14,20})
    elseif k=="sliders-horizontal" or n=="graphics" then
        for i=1,3 do local y=5+(i-1)*7; local x=({8,16,10})[i]; segment(3,y,x-3,y); segment(x+3,y,21,y); shape(x-3,y-3,6,6,3) end
    elseif k=="user-round" or n=="character" then
        shape(8,3,8,8,4); path({4,21,4,17,7,14,17,14,20,17,20,21})
    elseif k=="eye" or n=="visuals" then
        path({2,12,6,7,12,5,18,7,22,12,18,17,12,19,6,17,2,12}); shape(9,9,6,6,3)
    elseif k=="package" or string.find(n,"invent",1,true) then
        path({12,2,21,7,21,17,12,22,3,17,3,7,12,2}); path({3,7,12,12,21,7}); segment(12,12,12,22)
    elseif k=="volume-2" or n=="sounds" then
        path({3,9,7,9,12,4,12,20,7,15,3,15,3,9}); path({15,8,18,10,18,14,15,16}); path({18,4,21,7,22,12,21,17,18,20})
    elseif k=="gamepad-2" or n=="game join" then
        shape(2,6,20,12,5); segment(5,12,11,12); segment(8,9,8,15); shape(15,9,3,3,2); shape(18,12,3,3,2)
    elseif k=="settings-2" or n=="misc" then
        for i=1,3 do local x=5+(i-1)*7; local y=({8,15,10})[i]; segment(x,3,x,y-3); segment(x,y+3,x,21); shape(x-3,y-3,6,6,3) end
    elseif k=="palette" or n=="ui settings" then
        shape(5,5,14,14,7); shape(10,10,4,4,2)
        for i=0,7 do local r=i*math.pi/4; segment(12+7*math.cos(r),12+7*math.sin(r),12+10*math.cos(r),12+10*math.sin(r),2) end
    elseif k=="folder-cog" or n=="configs" then
        path({3,19,3,5,10,5,12,8,21,8,21,19,3,19}); segment(6,12,18,12)
    else
        for x=0,1 do for y=0,1 do shape(3+x*10,3+y*10,8,8,2) end end
    end
    local function colorActive(active)
        local color=active and C.white or C.dim
        for _,p in ipairs(parts) do smooth(p.obj,.18,{[p.prop]=color}) end
    end
    return scale,colorActive
end
local function rowFrame(parent, order, height)
local f = new("Frame", {
BackgroundColor3 = C.row, BorderSizePixel = 0,
Size = UDim2.new(1, 0, 0, height or ROW), LayoutOrder = order,
}, parent)
return f
end
function Lib:Notify(cfg)
cfg = cfg or {}
if not notifyHost or not notifyHost.Parent then return end
local text = tostring(cfg.Content or cfg.Title or "")
local n = new("TextLabel", {
BackgroundColor3 = C.bar, BorderSizePixel = 0, Text = text, Font = FONT,
TextSize = TS, TextColor3 = C.text, TextWrapped = true,
TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top,
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
LayoutOrder = math.floor(os.clock() * 100) % 1000000,
}, notifyHost)
new("UIPadding", {
PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5),
}, n)
n.BackgroundTransparency=1; n.TextTransparency=1
smooth(n,.22,{BackgroundTransparency=0,TextTransparency=0})
task.delay(tonumber(cfg.Duration) or 4, function()
    if not n.Parent then return end
    smooth(n,.22,{BackgroundTransparency=1,TextTransparency=1})
    task.delay(.24,function() if n.Parent then n:Destroy() end end)
end)
end
function Lib:CreateWindow(cfg)
cfg = cfg or {}
local W = { _visible = true, _conns = {} }
local dragFn = nil
local colorCommit = nil
local anyBinding = false
local sg = Instance.new("ScreenGui")
sg.Name = cfg.GuiName or "LOCOPANIMiniUI"
sg.ResetOnSpawn = false
sg.DisplayOrder = 999
sg.IgnoreGuiInset = true
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local host
pcall(function() if type(gethui) == "function" then host = gethui() end end)
if not host then
pcall(function()
sg.Parent = game:GetService("CoreGui")
if sg.Parent then host = sg.Parent end
end)
end
if not host then host = Players.LocalPlayer:WaitForChild("PlayerGui") end
pcall(function()
for _, old in ipairs(host:GetChildren()) do
if old.Name == sg.Name and old ~= sg then old:Destroy() end
end
end)
sg.Parent = host
W.ScreenGui = sg
local main = new("CanvasGroup", {
Name = "Main", BackgroundTransparency = 1, BorderSizePixel = 0, GroupTransparency = 1,
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(780, 520), ClipsDescendants=true,
}, sg)
W.Main = main
local shell = new("Frame", {Name="MainPanel", BackgroundColor3=C.bg, BackgroundTransparency=0,
    BorderSizePixel=0, Position=UDim2.fromOffset(76,6), Size=UDim2.new(1,-82,1,-30)}, main)
shell:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(0,16)
-- Fundo sólido preto; sem imagem decorativa.
local userScale = new("UIScale", { Name = "LOCOPANI_UserScale", Scale = 1 }, main)
W._LOCOPANI_UserScale = userScale
local modal = new("TextButton", {
BackgroundTransparency = 1, Text = "", Modal = true, Size = UDim2.fromOffset(0, 0),
}, main)
local title = new("Frame", {
BackgroundColor3=C.bar, BorderSizePixel=0, Active=true,
Position=UDim2.fromOffset(84,14), Size=UDim2.new(1,-98,0,42),
}, main)
label(title, tostring(cfg.Name or "Script banana store"), {
Font=FONTB, TextSize=15, Position=UDim2.fromOffset(12,0), Size=UDim2.fromOffset(178,42),
})
local closeBtn = new("TextButton", {
BackgroundTransparency=1, Text="×", Font=FONTB, TextSize=22, TextColor3=C.dim, AutoButtonColor=false,
AnchorPoint=Vector2.new(1,.5), Position=UDim2.new(1,-4,.5,0), Size=UDim2.fromOffset(34,34),
}, title)
interactive(closeBtn,closeBtn)
local sidebar = new("ScrollingFrame", {
Name="CategoryDock", BackgroundColor3=C.bg, BackgroundTransparency=0, BorderSizePixel=0,
Position=UDim2.fromOffset(6,50), Size=UDim2.new(0,58,1,-92), CanvasSize=UDim2.new(),
AutomaticCanvasSize=Enum.AutomaticSize.Y, ScrollBarThickness=2,
ScrollBarImageColor3=C.dim, ScrollingDirection=Enum.ScrollingDirection.Y,
}, main)
sidebar:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(0,15)
new("UIListLayout", {Padding=UDim.new(0,4), SortOrder=Enum.SortOrder.LayoutOrder,
FillDirection=Enum.FillDirection.Vertical, HorizontalAlignment=Enum.HorizontalAlignment.Center},sidebar)
new("UIPadding", {PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8),
PaddingLeft=UDim.new(0,5),PaddingRight=UDim.new(0,5)},sidebar)
local content = new("Frame", {
BackgroundTransparency=1, BorderSizePixel=0,
Position=UDim2.fromOffset(88,64), Size=UDim2.new(1,-260,1,-96),
},main)
local searchRow = new("Frame", {
BackgroundColor3=C.row, BorderSizePixel=0, Position=UDim2.fromOffset(194,6), Size=UDim2.new(1,-238,0,30),
},title)
label(searchRow,"⌕",{Size=UDim2.fromOffset(28,30),TextSize=19,TextXAlignment=CENTER,TextColor3=C.dim})
local searchBox = new("TextBox", {
BackgroundTransparency = 1, BorderSizePixel = 0, ClearTextOnFocus = false, Text = "",
PlaceholderText = "Pesquisar funções...", PlaceholderColor3 = C.dim,
Font = FONT, TextSize = TS, TextColor3 = C.text, TextXAlignment = LEFT,
Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -40, 1, 0),
ClipsDescendants = true,
}, searchRow)
local currentTitle=label(content,"",{Font=FONTB,TextSize=14,Size=UDim2.new(1,0,0,24)})
local pagesHost = new("Frame", {
BackgroundTransparency=1, BorderSizePixel=0, ClipsDescendants=true,
Position=UDim2.fromOffset(0,30), Size=UDim2.new(1,0,1,-30),
},content)
local fadeCurtain=new("Frame",{Name="PageTransition",BackgroundColor3=C.bg,BackgroundTransparency=1,
    Size=UDim2.fromScale(1,1),BorderSizePixel=0,ZIndex=20,Visible=false,Active=false},pagesHost)
local fadeTicket=0
local function revealPage()
    fadeTicket=fadeTicket+1; local token=fadeTicket
    fadeCurtain.Visible=true; fadeCurtain.BackgroundTransparency=0
    smooth(fadeCurtain,.24,{BackgroundTransparency=1},Enum.EasingStyle.Sine)
    task.delay(.25,function() if fadeCurtain.Parent and token==fadeTicket then fadeCurtain.Visible=false end end)
end
local results = new("ScrollingFrame", {
BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4,
ScrollingDirection = Enum.ScrollingDirection.Y,
}, pagesHost)
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, results)
new("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingTop = UDim.new(0, 3), PaddingRight = UDim.new(0, 7), PaddingBottom = UDim.new(0, 5) }, results)
local noRes = label(pagesHost, "Nenhum resultado", {
TextColor3 = C.dim, Visible = false, TextXAlignment = CENTER,
Size = UDim2.new(1, 0, 0, 24),
})
local charPanel = new("Frame", {
BackgroundColor3=C.bar, BackgroundTransparency=0, BorderSizePixel=0,
Position=UDim2.new(1,-164,0,64), Size=UDim2.new(0,148,1,-96),
},main)
local vp = new("ViewportFrame", {
BackgroundColor3 = C.row, BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, -18),
Ambient = Color3.fromRGB(200, 200, 210), LightColor = Color3.fromRGB(255, 255, 255),
LightDirection = Vector3.new(-1, -1, -1),
}, charPanel)
label(charPanel, "Arraste para girar", {
TextColor3 = C.dim, TextSize = 12, TextXAlignment = CENTER,
AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
Size = UDim2.new(1, 0, 0, 18),
})
local cam = new("Camera", { FieldOfView = 40 }, vp)
vp.CurrentCamera = cam
notifyHost = new("Frame", {
BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(220, 0),
AutomaticSize = Enum.AutomaticSize.Y,
}, sg)
new("UIListLayout", {
Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder,
}, notifyHost)
-- iPhone-style handle, plus title bar dragging. Only tween on input events.
local handle = new("TextButton", {Name="DragHandle", Text="", AutoButtonColor=false,
    BackgroundTransparency=1, AnchorPoint=Vector2.new(.5,1), Position=UDim2.new(.5,38,1,-3),
    Size=UDim2.fromOffset(150,20)},main)
local pill=new("Frame", {BackgroundColor3=C.white, BackgroundTransparency=.15, BorderSizePixel=0,
    AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(112,4)},handle)
handle.MouseEnter:Connect(function() smooth(pill,.15,{BackgroundTransparency=0,Size=UDim2.fromOffset(124,5)}) end)
handle.MouseLeave:Connect(function() smooth(pill,.15,{BackgroundTransparency=.15,Size=UDim2.fromOffset(112,4)}) end)
local movementTween
local function beginWindowDrag(i)
    if not isPress(i) then return end
    if movementTween then movementTween:Cancel() end
    local startPos=i.Position
    local startUI=main.Position
    dragFn=function(p)
        local dx,dy=p.X-startPos.X,p.Y-startPos.Y
        if movementTween then movementTween:Cancel() end
        movementTween=smooth(main,.25,{Position=UDim2.new(startUI.X.Scale,startUI.X.Offset+dx,
            startUI.Y.Scale,startUI.Y.Offset+dy)},Enum.EasingStyle.Back)
    end
end
title.InputBegan:Connect(beginWindowDrag)
handle.InputBegan:Connect(beginWindowDrag)
table.insert(W._conns, UIS.InputChanged:Connect(function(i)
if dragFn and (i.UserInputType == Enum.UserInputType.MouseMovement
or i.UserInputType == Enum.UserInputType.Touch) then
dragFn(i.Position)
end
end))
table.insert(W._conns, UIS.InputEnded:Connect(function(i)
if isPress(i) then
    dragFn = nil
    if colorCommit then local cb=colorCommit; colorCommit=nil; cb() end
end
end))
function W:SetSize(v)
if typeof(v) == "Vector2" then main.Size = UDim2.fromOffset(v.X, v.Y) end
end
local blur
pcall(function()
    blur=Instance.new("BlurEffect")
    blur.Name="LOCOPANI_WindowBlur"; blur.Size=0; blur.Enabled=false; blur.Parent=Lighting
end)
local visibilityTicket=0
local windowTween, blurTween
local function cleanupBlur()
    if blurTween then blurTween:Cancel(); blurTween=nil end
    if blur then blur:Destroy(); blur=nil end
end
sg.Destroying:Connect(cleanupBlur)
function W:SetVisibility(v)
    W._visible=v~=false
    visibilityTicket=visibilityTicket+1; local token=visibilityTicket
    if windowTween then windowTween:Cancel() end
    if blurTween then blurTween:Cancel() end
    if W._visible then
        main.Visible=true; main.Active=true; modal.Modal=true
        windowTween=smooth(main,.25,{GroupTransparency=0},Enum.EasingStyle.Sine)
        if blur and blur.Parent then blur.Enabled=true; blurTween=smooth(blur,.27,{Size=18},Enum.EasingStyle.Sine) end
    else
        dragFn=nil; modal.Modal=false; main.Active=false
        windowTween=smooth(main,.24,{GroupTransparency=1},Enum.EasingStyle.Sine)
        if blur and blur.Parent then blurTween=smooth(blur,.27,{Size=0},Enum.EasingStyle.Sine) end
        task.delay(.28,function()
            if token~=visibilityTicket or W._visible then return end
            if main.Parent then main.Visible=false end
            if blur and blur.Parent then blur.Enabled=false end
        end)
    end
end
-- External disabling/destroying of the ScreenGui must not leave blur behind.
sg:GetPropertyChangedSignal("Enabled"):Connect(function()
    if not sg.Enabled then
        if blurTween then blurTween:Cancel() end
        if blur and blur.Parent then blur.Size=0; blur.Enabled=false end
    elseif W._visible and blur and blur.Parent then
        blur.Enabled=true; blurTween=smooth(blur,.27,{Size=18},Enum.EasingStyle.Sine)
    end
end)
W:SetVisibility(true)
function W:Open() W:SetVisibility(true) end
function W:Close() W:SetVisibility(false) end
function W:Toggle() W:SetVisibility(not W._visible) end
function W:Destroy()
for _, c in ipairs(W._conns) do pcall(function() c:Disconnect() end) end
pcall(function() sg:Destroy() end)
end
closeBtn.MouseButton1Click:Connect(function() W:SetVisibility(false) end)
local toggleKey = cfg.ToggleUIKeybind or Enum.KeyCode.RightShift
table.insert(W._conns, UIS.InputBegan:Connect(function(input, gp)
if gp or anyBinding then return end
if input.UserInputType == Enum.UserInputType.Keyboard
and input.KeyCode == toggleKey then
W:SetVisibility(not W._visible)
end
end))
local function buildSlider(parent, order, name, mn, mx, inc, init, cb)
mn = tonumber(mn) or 0
mx = tonumber(mx) or 100
if mx < mn then mx = mn end
inc = tonumber(inc) or 1
if inc <= 0 then inc = 1 end
local dec = 0
local s = string.format("%.6f", inc):gsub("0+$", "")
local frac = s:match("%.(%d*)$")
if frac then dec = #frac end
local function fmt(v)
if dec > 0 then return string.format("%." .. dec .. "f", v) end
return tostring(math.floor(v + 0.5))
end
local function snap(v)
v = mn + math.floor((v - mn) / inc + 0.5) * inc
v = math.clamp(v, mn, mx)
if dec > 0 then v = tonumber(string.format("%." .. dec .. "f", v)) or v end
return v
end
local f = rowFrame(parent, order, 43)
local nameL = label(f, name, {
Position = UDim2.fromOffset(8, 2), Size = UDim2.new(0.7, -8, 0, 18),
TextTruncate = Enum.TextTruncate.AtEnd,
})
local valL = label(f, "", {
AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 2),
Size = UDim2.new(0.3, -8, 0, 18), TextXAlignment = RIGHT, TextColor3 = C.dim,
})
local track = new("Frame", {
BackgroundColor3 = C.bar, BorderSizePixel = 0,
Position = UDim2.new(0, 10, 0, 28), Size = UDim2.new(1, -20, 0, 6),
}, f)
local fill = new("Frame", {
BackgroundColor3 = C.accent, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1),
}, track)
local o = { CurrentValue = snap(tonumber(init) or mn), Frame = f, _nameL = nameL }
local function paint()
local r = 0
if mx > mn then r = (o.CurrentValue - mn) / (mx - mn) end
smooth(fill,.10,{Size=UDim2.fromScale(math.clamp(r,0,1),1)},Enum.EasingStyle.Sine)
valL.Text = fmt(o.CurrentValue)
end
paint()
local hit = hitArea(f)
local function update(x)
local w = math.max(track.AbsoluteSize.X, 1)
local r = math.clamp((x - track.AbsolutePosition.X) / w, 0, 1)
local v = snap(mn + r * (mx - mn))
if v ~= o.CurrentValue then
o.CurrentValue = v
paint()
fire(cb, v)
end
end
hit.InputBegan:Connect(function(i)
if isPress(i) then
update(i.Position.X)
dragFn = function(p) update(p.X) end
end
end)
function o:Set(v) o.CurrentValue = snap(tonumber(v) or mn); paint() end
function o:SetContent(t) nameL.Text = tostring(t) end
o.SetTitle = o.SetContent
function o:Destroy() f:Destroy() end
return o
end
local tabs = {}
local selected = nil
local function selectTab(t)
local changed=selected~=t
selected=t; currentTitle.Text=t.name
for _,x in ipairs(tabs) do
    local active=x==t
    x.page.Visible=active
    smooth(x.btn,.20,{BackgroundColor3=active and C.selected or C.bar},Enum.EasingStyle.Sine)
    x.setActive(active); x.colorActive(active)
end
if changed then revealPage() end
end
local entries = {}
local gid = 0
local function register(frame, order, nameObj)
gid = gid + 1
table.insert(entries, {
frame = frame, order = order, gid = gid, nameObj = nameObj, page = frame.Parent,
})
end
local function runSearch()
local q = string.lower(searchBox.Text or "")
q = q:gsub("^%s+", "")
q = q:gsub("%s+$", "")
for _, e in ipairs(entries) do
if e.frame.Parent == results then
e.frame.Parent = e.page
e.frame.LayoutOrder = e.order
end
end
if q == "" then
results.Visible = false
noRes.Visible = false
if selected then selected.page.Visible = true; currentTitle.Text=selected.name end
return
end
for _, t in ipairs(tabs) do t.page.Visible = false end
results.Visible = true
currentTitle.Text="Resultados"
local n = 0
for _, e in ipairs(entries) do
if e.frame.Parent then
local name = string.lower(tostring(e.nameObj.Text))
if string.find(name, q, 1, true) then
e.frame.Parent = results
e.frame.LayoutOrder = e.gid
n = n + 1
end
end
end
noRes.Visible = (n == 0)
end
searchBox:GetPropertyChangedSignal("Text"):Connect(runSearch)
local CHAR_FILE = "LOCOPANI_boneco.txt"
local charShown = true
pcall(function()
if type(isfile) == "function" and type(readfile) == "function" and isfile(CHAR_FILE) then
charShown = readfile(CHAR_FILE) ~= "0"
end
end)
local lp = Players.LocalPlayer
local previewWorld = new("WorldModel", {Name="LivePreview"}, vp)
local previewRun = game:GetService("RunService")
local charModel, auraModel, currentChar, currentAura = nil,nil,nil,nil
local charPairs, auraPairs, charConns = {},{},{}
local previewConn, dirty, dead = nil,true,false
local camCenter = Vector3.new(0, 0, 0)
local camFront = Vector3.new(0, 0, -1)
local camDist, yaw, targetYaw = 10,0,0
local lastExtent = 0
local function updateCam()
    local dir = CFrame.Angles(0, yaw, 0):VectorToWorldSpace(camFront)
    cam.CFrame = CFrame.new(camCenter + dir * camDist, camCenter)
end
local function clearChar()
    if charModel then charModel:Destroy(); charModel=nil end
    if auraModel then auraModel:Destroy(); auraModel=nil end
    charPairs={}; auraPairs={}; currentChar=nil; currentAura=nil; dirty=true; lastExtent=0
end
local function clearHooks()
    for _, c in ipairs(charConns) do c:Disconnect() end
    charConns={}
end
local function isVisual(inst)
    return inst:IsA("BasePart") or inst:IsA("Accessory") or inst:IsA("Clothing")
        or inst:IsA("ShirtGraphic") or inst:IsA("BodyColors") or inst:IsA("CharacterMesh")
        or inst:IsA("DataModelMesh") or inst:IsA("Decal") or inst:IsA("SurfaceAppearance")
end
local function hookChar(ch)
    clearHooks()
    if not ch then return end
    local function changed(inst) if isVisual(inst) then dirty=true end end
    charConns[1]=ch.DescendantAdded:Connect(changed)
    charConns[2]=ch.DescendantRemoving:Connect(changed)
end
local function mapClones(source,copy,pairsOut)
    if source:IsA("BasePart") or source:IsA("Decal") or source:IsA("DataModelMesh") or source:IsA("SurfaceAppearance") or source:IsA("Clothing") or source:IsA("ShirtGraphic") then
        pairsOut[#pairsOut+1]={source,copy}
    end
    local bins={}
    for _,child in ipairs(copy:GetChildren()) do
        local k=child.ClassName.."|"..child.Name
        bins[k]=bins[k] or {}; table.insert(bins[k],child)
    end
    for _,child in ipairs(source:GetChildren()) do
        local bin=bins[child.ClassName.."|"..child.Name]
        if bin and #bin>0 then mapClones(child,table.remove(bin,1),pairsOut) end
    end
end
local function safeClone(source,pairsOut)
    local old=source.Archivable; source.Archivable=true
    local ok,copy=pcall(function() return source:Clone() end)
    source.Archivable=old
    if not ok or not copy then return nil end
    mapClones(source,copy,pairsOut)
    for _,d in ipairs(copy:GetDescendants()) do
        if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("ForceField") or d:IsA("BillboardGui") or d:IsA("SurfaceGui") or d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") or d:IsA("Light") or d:IsA("Highlight") or d:IsA("Animator") then
            d:Destroy()
        elseif d:IsA("BasePart") then
            d.Anchored=true; d.CanCollide=false; d.CanTouch=false; d.CanQuery=false
        elseif d:IsA("Humanoid") then
            d.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
        end
    end
    return copy
end
local function copyProp(a,b,k)
    local ok,v=pcall(function() return a[k] end)
    if ok then pcall(function() if b[k]~=v then b[k]=v end end) end
end
local function syncPair(pair, origin, appearance)
    local a,b=pair[1],pair[2]
    if not a.Parent or not b.Parent then return end
    if a:IsA("BasePart") then
        b.CFrame=origin:ToObjectSpace(a.CFrame)
        if appearance then
            copyProp(a,b,"Size"); copyProp(a,b,"Color"); copyProp(a,b,"Material"); copyProp(a,b,"Transparency")
            if a:IsA("MeshPart") then copyProp(a,b,"TextureID") end
        end
    elseif appearance then
        if a:IsA("Decal") then copyProp(a,b,"Texture"); copyProp(a,b,"Color3"); copyProp(a,b,"Transparency")
        elseif a:IsA("SpecialMesh") then copyProp(a,b,"MeshId"); copyProp(a,b,"TextureId"); copyProp(a,b,"VertexColor"); copyProp(a,b,"Scale"); copyProp(a,b,"Offset")
        elseif a:IsA("SurfaceAppearance") then copyProp(a,b,"Color")
        elseif a:IsA("Shirt") then copyProp(a,b,"ShirtTemplate")
        elseif a:IsA("Pants") then copyProp(a,b,"PantsTemplate")
        elseif a:IsA("ShirtGraphic") then copyProp(a,b,"Graphic") end
    end
end
local function rebuild(ch,aura)
    if charModel then charModel:Destroy(); charModel=nil end
    if auraModel then auraModel:Destroy(); auraModel=nil end
    charPairs={}; auraPairs={}
    if ch~=currentChar then hookChar(ch) end
    currentChar=ch; currentAura=aura; dirty=false; lastExtent=0
    charModel=safeClone(ch,charPairs)
    if charModel then charModel.Parent=previewWorld end
    if aura then
        auraModel=safeClone(aura,auraPairs)
        if auraModel then auraModel.Parent=previewWorld end
    end
end
local acc, lookAcc=0,0
local function previewTick(dt)
    if dead or not charShown or not W._visible or not sg.Enabled then return end
    acc=acc+dt; lookAcc=lookAcc+dt
    if acc<1/30 then return end
    local step=acc; acc=0
    local ch=lp and lp.Character
    local root=ch and ch:FindFirstChild("HumanoidRootPart")
    if not root then if currentChar then clearChar() end; return end
    local aura=workspace:FindFirstChild("LOCOPANI_LocalCharacterAuras")
    if dirty or ch~=currentChar or aura~=currentAura then rebuild(ch,aura) end
    local origin=root.CFrame
    local appearance=lookAcc>=.12 or lastExtent==0
    if appearance then lookAcc=0 end
    local extent, horizontal=2.4,.9
    for _,list in ipairs({charPairs,auraPairs}) do
        for _,pair in ipairs(list) do
            syncPair(pair,origin,appearance)
            if appearance and pair[2]:IsA("BasePart") and pair[2].Parent and pair[2].Transparency<.98 then
                local b=pair[2]; local q=b.Position-Vector3.new(0,.15,0)
                extent=math.max(extent,math.abs(q.Y)+b.Size.Y*.5)
                horizontal=math.max(horizontal,Vector2.new(q.X,q.Z).Magnitude+math.max(b.Size.X,b.Size.Z)*.5)
            end
        end
    end
    if appearance then
        lastExtent=extent
        local half=math.tan(math.rad(cam.FieldOfView)/2)
        local aspect=math.max(vp.AbsoluteSize.X/math.max(vp.AbsoluteSize.Y,1),.18)
        camDist=math.max(extent/half,horizontal/(half*aspect))*1.12
        camCenter=Vector3.new(0,.15,0)
    end
    yaw=yaw+(targetYaw-yaw)*(1-math.exp(-step*18))
    updateCam()
end
local function refreshPreview()
    if dead then return end
    local enabled=charShown and W._visible and sg.Enabled
    if enabled and not previewConn then
        dirty=true; previewConn=previewRun.RenderStepped:Connect(previewTick)
    elseif not enabled and previewConn then
        previewConn:Disconnect(); previewConn=nil
        clearHooks(); clearChar()
    end
end
-- No rendering work while the panel is closed.
local previousVisibility=W.SetVisibility
function W:SetVisibility(v)
    previousVisibility(self,v)
    refreshPreview()
end
sg:GetPropertyChangedSignal("Enabled"):Connect(refreshPreview)
sg.Destroying:Connect(function()
    dead=true
    if previewConn then previewConn:Disconnect(); previewConn=nil end
    clearHooks(); clearChar()
end)
vp.InputBegan:Connect(function(i)
    if not isPress(i) then return end
    local x0,y0=i.Position.X,targetYaw
    dragFn=function(p) targetYaw=y0-(p.X-x0)*.012 end
end)
local function setChar(v, save)
    charShown=(v~=false); W.CharacterVisible=charShown; charPanel.Visible=charShown
    content.Size=UDim2.new(1,-(charShown and 260 or 102),1,-96)
    refreshPreview()
    if save then pcall(function() if type(writefile)=="function" then writefile(CHAR_FILE,charShown and "1" or "0") end end) end
end
function W:SetCharacterVisible(v) setChar(v, true) end
setChar(charShown, false)
function W:CreateTab(name, icon)
local T = {}
local ord = 0
local function nextOrder() ord = ord + 1; return ord end
local btn = new("TextButton", {
Name="Category_"..tostring(name or "Tab"), BackgroundColor3=C.bar, BorderSizePixel=0, AutoButtonColor=false,
Text="", Size=UDim2.fromOffset(38,36), LayoutOrder=#tabs+1,
},sidebar)
local iconScale,colorActive=categoryIcon(btn,name,icon)
local setActive=interactive(btn,btn,iconScale)
local page = new("ScrollingFrame", {
BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4,
ScrollingDirection = Enum.ScrollingDirection.Y,
}, pagesHost)
new("UIListLayout", {
Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
}, page)
new("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingTop = UDim.new(0, 3), PaddingRight = UDim.new(0, 7), PaddingBottom = UDim.new(0, 5) }, page)
local entry = {btn=btn,page=page,name=tostring(name or "Tab"),setActive=setActive,colorActive=colorActive}
table.insert(tabs, entry)
btn.MouseButton1Click:Connect(function()
    if searchBox.Text~="" then searchBox.Text="" end
    selectTab(entry)
end)
if not selected then selectTab(entry) end
function T:CreateSection(text)
local l = label(page, text, {
Font = FONTB, TextColor3 = C.accent, Size = UDim2.new(1, 0, 0, 20),
LayoutOrder = nextOrder(),
})
local o = {}
function o:SetTitle(t) l.Text = tostring(t) end
o.SetContent = o.SetTitle
function o:Destroy() l:Destroy() end
return o
end
function T:CreateLabel(text)
local l = label(page, text, {
TextColor3 = C.dim, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(),
})
local o = {}
function o:SetContent(t) l.Text = tostring(t) end
o.SetTitle = o.SetContent
o.SetText = o.SetContent
o.Set = o.SetContent
function o:Destroy() l:Destroy() end
return o
end
function T:CreateParagraph(c)
c = c or {}
local f = new("Frame", {
BackgroundColor3 = C.row, BorderSizePixel = 0,
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
LayoutOrder = nextOrder(),
}, page)
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, f)
new("UIPadding", {
PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
}, f)
local t = label(f, c.Title or "", {
Font = FONTB, Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 1,
})
local b = label(f, c.Content or "", {
TextColor3 = C.dim, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2,
})
local o = {}
function o:SetTitle(x) t.Text = tostring(x) end
function o:SetContent(x) b.Text = tostring(x) end
o.SetDesc = o.SetContent
o.SetText = o.SetContent
function o:Destroy() f:Destroy() end
return o
end
function T:CreateDivider()
local d = new("Frame", {
BackgroundColor3 = C.row, BorderSizePixel = 0,
Size = UDim2.new(1, 0, 0, 2), LayoutOrder = nextOrder(),
}, page)
local o = {}
function o:Destroy() d:Destroy() end
return o
end
function T:CreateToggle(c)
c = c or {}
local ord = nextOrder()
local f = rowFrame(page, ord)
local nameL = label(f, c.Name or "Toggle", {
Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -56, 1, 0),
TextTruncate = Enum.TextTruncate.AtEnd,
})
local box = new("Frame", {
BackgroundColor3 = C.bar, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(34, 18),
}, f)
local knob = new("Frame", { BackgroundColor3 = Color3.fromRGB(246,239,255), BorderSizePixel = 0,
    AnchorPoint = Vector2.new(.5,.5), Position = UDim2.new(0,9,.5,0), Size = UDim2.fromOffset(12,12)}, box)
local o = { CurrentValue = c.CurrentValue == true }
local function paint()
smooth(box,.18,{BackgroundColor3=o.CurrentValue and C.selected or C.bar},Enum.EasingStyle.Sine)
smooth(knob,.18,{Position=o.CurrentValue and UDim2.new(1,-9,.5,0) or UDim2.new(0,9,.5,0)},Enum.EasingStyle.Sine)
smooth(knob,.18,{BackgroundColor3=o.CurrentValue and C.white or C.dim},Enum.EasingStyle.Sine)
end
paint()
hitArea(f).MouseButton1Click:Connect(function()
o.CurrentValue = not o.CurrentValue
paint()
fire(c.Callback, o.CurrentValue)
end)
function o:Set(v) o.CurrentValue = (v == true); paint() end
function o:SetContent(t) nameL.Text = tostring(t) end
o.SetTitle = o.SetContent
function o:Destroy() f:Destroy() end
register(f, ord, nameL)
setFlag(c, o, "toggle")
return o
end
function T:CreateButton(c)
c = c or {}
local ord = nextOrder()
local b = new("TextButton", {
BackgroundColor3 = C.row, BorderSizePixel = 0, Text = tostring(c.Name or "Button"),
Font = FONT, TextSize = TS, TextColor3 = C.text,
Size = UDim2.new(1, 0, 0, ROW), LayoutOrder = ord,
}, page)
b.AutoButtonColor=false
interactive(b,b)
b.MouseButton1Click:Connect(function() fire(c.Callback) end)
local o = {}
function o:SetContent(t) b.Text = tostring(t) end
o.SetTitle = o.SetContent
function o:Destroy() b:Destroy() end
register(b, ord, b)
return o
end
function T:CreateSlider(c)
c = c or {}
local ord = nextOrder()
local r = c.Range or { 0, 100 }
local o = buildSlider(page, ord, c.Name or "Slider", r[1], r[2],
c.Increment, c.CurrentValue, c.Callback)
register(o.Frame, ord, o._nameL)
setFlag(c, o, "slider")
return o
end
function T:CreateDropdown(c)
c = c or {}
local ord = nextOrder()
local multi = c.MultipleOptions == true
local options = {}
local function setOptions(list)
options = {}
for _, v in ipairs(list or {}) do table.insert(options, tostring(v)) end
end
setOptions(c.Options)
local function toList(v)
local out = {}
if type(v) == "table" then
for _, x in ipairs(v) do table.insert(out, tostring(x)) end
elseif v ~= nil and v ~= "" then
table.insert(out, tostring(v))
end
if not multi and #out > 1 then out = { out[1] } end
return out
end
local o = { CurrentOption = toList(c.CurrentOption), Options = options }
local f = new("Frame", {
BackgroundTransparency = 1, BorderSizePixel = 0,
Size = UDim2.new(1, 0, 0, ROW), AutomaticSize = Enum.AutomaticSize.Y,
LayoutOrder = ord,
}, page)
new("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder }, f)
local head = rowFrame(f, 1)
local nameL = label(head, c.Name or "Dropdown", {
Position = UDim2.fromOffset(8, 0), Size = UDim2.new(0.5, -8, 1, 0),
TextTruncate = Enum.TextTruncate.AtEnd,
})
local valL = label(head, "", {
AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 0),
Size = UDim2.new(0.5, -16, 1, 0), TextXAlignment = RIGHT, TextColor3 = C.dim,
TextTruncate = Enum.TextTruncate.AtEnd,
})
local list = new("ScrollingFrame", {
BackgroundColor3 = C.bar, BorderSizePixel = 0, Visible = false,
Size = UDim2.new(1, 0, 0, 20), CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4,
ScrollingDirection = Enum.ScrollingDirection.Y, LayoutOrder = 2,
}, f)
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, list)
local buttons = {}
local function isSel(opt)
for _, v in ipairs(o.CurrentOption) do
if v == opt then return true end
end
return false
end
local function paint()
if #o.CurrentOption == 0 then
valL.Text = "-"
else
valL.Text = table.concat(o.CurrentOption, ", ")
end
for opt, b in pairs(buttons) do
b.BackgroundColor3 = isSel(opt) and C.selected or C.bar
end
end
local function build()
for _, ch in ipairs(list:GetChildren()) do
if ch:IsA("TextButton") then ch:Destroy() end
end
buttons = {}
for i, opt in ipairs(options) do
local b = new("TextButton", {
BackgroundColor3 = C.bar, BorderSizePixel = 0, AutoButtonColor = false,
Text = opt, Font = FONT, TextSize = TS, TextColor3 = C.text,
TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
Size = UDim2.new(1, 0, 0, 24), LayoutOrder = i,
}, list)
interactive(b,b)
new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, b)
b.MouseButton1Click:Connect(function()
if multi then
local nl, found = {}, false
for _, v in ipairs(o.CurrentOption) do
if v == opt then found = true else table.insert(nl, v) end
end
if not found then table.insert(nl, opt) end
o.CurrentOption = nl
else
o.CurrentOption = { opt }
list.Visible = false
end
paint()
local copy = {}
for _, v in ipairs(o.CurrentOption) do table.insert(copy, v) end
fire(c.Callback, copy)
end)
buttons[opt] = b
end
list.Size = UDim2.new(1, 0, 0, math.max(math.min(#options * 24, 144), 24))
o.Options = options
paint()
end
build()
hitArea(head).MouseButton1Click:Connect(function()
    list.Visible=not list.Visible
    if list.Visible then
        list.BackgroundTransparency=1; smooth(list,.22,{BackgroundTransparency=0})
        local first=math.max(1,math.floor(list.CanvasPosition.Y/24)+1)
        for i=first,math.min(first+6,#options) do
            local button=buttons[options[i]]
            if button then button.TextTransparency=1; smooth(button,.22,{TextTransparency=0}) end
        end
    end
end)
function o:Set(v) o.CurrentOption = toList(v); paint() end
function o:Refresh(newOptions)
setOptions(newOptions)
local keep = {}
for _, v in ipairs(o.CurrentOption) do
for _, opt in ipairs(options) do
if opt == v then table.insert(keep, v) break end
end
end
o.CurrentOption = keep
build()
end
o.SetOptions = o.Refresh
o.SetValues = o.Refresh
function o:SetContent(t) nameL.Text = tostring(t) end
o.SetTitle = o.SetContent
function o:Destroy() f:Destroy() end
register(f, ord, nameL)
setFlag(c, o, "dropdown")
return o
end
function T:CreateInput(c)
c = c or {}
local ord = nextOrder()
local f = rowFrame(page, ord)
local nameL = label(f, c.Name or "Input", {
Position = UDim2.fromOffset(8, 0), Size = UDim2.new(0.4, -8, 1, 0),
TextTruncate = Enum.TextTruncate.AtEnd,
})
local box = new("TextBox", {
BackgroundColor3 = C.bar, BorderSizePixel = 0, ClearTextOnFocus = false,
Text = tostring(c.CurrentValue or ""), PlaceholderText = tostring(c.PlaceholderText or ""),
PlaceholderColor3 = C.dim, Font = FONT, TextSize = TS, TextColor3 = C.text,
TextXAlignment = LEFT, AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.new(0.6, -8, 1, -6),
ClipsDescendants = true,
}, f)
interactive(box,box)
new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, box)
local o = { CurrentValue = box.Text }
box.FocusLost:Connect(function()
o.CurrentValue = box.Text
fire(c.Callback, box.Text)
end)
function o:Set(v) o.CurrentValue = tostring(v or ""); box.Text = o.CurrentValue end
function o:GetText() return box.Text end
function o:SetContent(t) nameL.Text = tostring(t) end
o.SetTitle = o.SetContent
function o:Destroy() f:Destroy() end
register(f, ord, nameL)
setFlag(c, o, "input")
return o
end
function T:CreateColorPicker(c)
c=c or {}
local ord=nextOrder()
local start=typeof(c.CurrentValue)=="Color3" and c.CurrentValue or Color3.fromRGB(96,205,255)
local o={CurrentValue=start}
local h,sat,val=start:ToHSV()
local f=new("Frame",{BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.new(1,0,0,ROW),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=ord},page)
new("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder},f)
local head=rowFrame(f,1)
local nameL=label(head,c.Name or "Color",{Position=UDim2.fromOffset(10,0),Size=UDim2.new(1,-70,1,0),TextTruncate=Enum.TextTruncate.AtEnd})
local swatch=new("Frame",{BackgroundColor3=start,BorderSizePixel=0,AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-12,.5,0),Size=UDim2.fromOffset(36,21)},head)
local panel=new("Frame",{BackgroundColor3=C.bar,BorderSizePixel=0,Visible=false,Size=UDim2.new(1,0,0,186),LayoutOrder=2},f)
local square=new("Frame",{BackgroundColor3=Color3.fromHSV(h,1,1),BorderSizePixel=0,Position=UDim2.fromOffset(10,10),Size=UDim2.new(1,-45,0,130),ClipsDescendants=true,Active=true},panel)
local white=new("Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Size=UDim2.fromScale(1,1)},square)
new("UIGradient",{Transparency=NumberSequence.new(0,1)},white)
local black=new("Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Size=UDim2.fromScale(1,1)},square)
new("UIGradient",{Rotation=90,Transparency=NumberSequence.new(1,0)},black)
local cursor=new("Frame",{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(12,12),BorderSizePixel=0,ZIndex=5},square)
new("UICorner",{CornerRadius=UDim.new(1,0)},cursor); outline(cursor,0,2)
local hue=new("Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Position=UDim2.new(1,-28,0,10),Size=UDim2.fromOffset(18,130),Active=true},panel)
local keys={}
for i=0,6 do keys[#keys+1]=ColorSequenceKeypoint.new(i/6,Color3.fromHSV(i/6,1,1)) end
new("UIGradient",{Rotation=90,Color=ColorSequence.new(keys)},hue)
local indicator=new("Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(23,4),ZIndex=5},hue)
outline(indicator,.25,1)
local hex=new("TextBox",{BackgroundColor3=C.row,BorderSizePixel=0,Position=UDim2.fromOffset(10,149),Size=UDim2.fromOffset(105,27),ClearTextOnFocus=false,Font=FONT,TextSize=13,TextColor3=C.text,Text=""},panel)
label(panel,"HEX  •  escolha a cor",{Position=UDim2.fromOffset(125,149),Size=UDim2.new(1,-135,0,27),TextColor3=C.dim,TextTruncate=Enum.TextTruncate.AtEnd})
local function paint()
    local col=Color3.fromHSV(h,sat,val); o.CurrentValue=col; swatch.BackgroundColor3=col
    square.BackgroundColor3=Color3.fromHSV(h,1,1)
    cursor.Position=UDim2.fromScale(sat,1-val); indicator.Position=UDim2.fromScale(.5,h)
    hex.Text=string.format("#%02X%02X%02X",math.floor(col.R*255+.5),math.floor(col.G*255+.5),math.floor(col.B*255+.5))
end
local function commit() if f.Parent then fire(c.Callback,o.CurrentValue) end end
local function begin(input,area,isHue)
    if not isPress(input) then return end
    if colorCommit then colorCommit(); colorCommit=nil end
    local function update(p)
        local a,z=area.AbsolutePosition,area.AbsoluteSize
        local x=math.clamp((p.X-a.X)/math.max(z.X,1),0,1)
        local y=math.clamp((p.Y-a.Y)/math.max(z.Y,1),0,1)
        if isHue then h=math.min(y,.999999) else sat=x; val=1-y end
        paint()
    end
    update(input.Position); dragFn=update; colorCommit=commit
end
local squareHit=hitArea(square); squareHit.ZIndex=6
local hueHit=hitArea(hue); hueHit.ZIndex=6
squareHit.InputBegan:Connect(function(i) begin(i,square,false) end)
hueHit.InputBegan:Connect(function(i) begin(i,hue,true) end)
hex.FocusLost:Connect(function()
    local code=hex.Text:gsub("#",""):gsub("%s","")
    if #code==6 and code:match("^%x+$") then
        local col=Color3.fromRGB(tonumber(code:sub(1,2),16),tonumber(code:sub(3,4),16),tonumber(code:sub(5,6),16))
        h,sat,val=col:ToHSV(); paint(); commit()
    else paint() end
end)
hitArea(head).MouseButton1Click:Connect(function() panel.Visible=not panel.Visible end)
function o:Set(col) if typeof(col)=="Color3" then h,sat,val=col:ToHSV(); paint() end end
function o:SetContent(t) nameL.Text=tostring(t) end
o.SetTitle=o.SetContent
function o:Destroy() f:Destroy() end
paint(); register(f,ord,nameL); setFlag(c,o,"color")
return o
end
function T:CreateKeybind(c)
c = c or {}
local ord = nextOrder()
local f = rowFrame(page, ord)
local nameL = label(f, c.Name or "Keybind", {
Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -90, 1, 0),
TextTruncate = Enum.TextTruncate.AtEnd,
})
local o = { CurrentKeybind = tostring(c.CurrentKeybind or "None"), State = false }
local btn = new("TextButton", {
BackgroundColor3 = C.bar, BorderSizePixel = 0, AutoButtonColor = false,
Text = o.CurrentKeybind, Font = FONT, TextSize = TS, TextColor3 = C.text,
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0),
Size = UDim2.fromOffset(76, 18),
}, f)
interactive(btn,btn)
local binding = false
btn.MouseButton1Click:Connect(function()
binding = true
anyBinding = true
btn.Text = "..."
end)
local conn = UIS.InputBegan:Connect(function(input, gp)
if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
if binding then
binding = false
task.defer(function() anyBinding = false end)
if input.KeyCode == Enum.KeyCode.Escape then
o.CurrentKeybind = "None"
else
o.CurrentKeybind = input.KeyCode.Name
end
btn.Text = o.CurrentKeybind
fire(c.Callback, o.CurrentKeybind)
return
end
if gp or o.CurrentKeybind == "None" then return end
if input.KeyCode.Name == o.CurrentKeybind then
if c.Toggle == true then
o.State = not o.State
fire(c.OnPressed, o.State)
else
fire(c.OnPressed)
end
end
end)
table.insert(W._conns, conn)
function o:Set(v)
o.CurrentKeybind = tostring(v or "None")
btn.Text = o.CurrentKeybind
end
function o:SetContent(t) nameL.Text = tostring(t) end
o.SetTitle = o.SetContent
function o:Destroy()
pcall(function() conn:Disconnect() end)
f:Destroy()
end
register(f, ord, nameL)
setFlag(c, o, "keybind")
return o
end
return T
end
return W
end
return Lib
end
end
local LOCOPANI_RAY_WINDOW
local LOCOPANI_RAYFIELD
local LOCOPANI_RAY_VISIBLE = true
do
local env = (type(getgenv) == "function" and getgenv()) or _G
if env.LOCOPANI_I18N and type(env.LOCOPANI_I18N.Destroy) == "function" then
pcall(env.LOCOPANI_I18N.Destroy)
end
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local I18N = { Lang = "pt" }
env.LOCOPANI_I18N = I18N
local LANG_FILE = "locopani_lang.dat"
local pickerState = {}
local LANGUAGES = {
{ "pt", "Português (Brasil)" },
{ "en", "English" },
{ "es", "Español" },
{ "fr", "Français" },
{ "de", "Deutsch" },
{ "it", "Italiano" },
{ "ru", "Русский (Russian)" },
{ "ja", "日本語 (Japanese)" },
{ "ko", "한국어 (Korean)" },
{ "zh", "中文 简体 (Chinese)" },
{ "zh-tw", "中文 繁體 (Chinese Traditional)" },
{ "ar", "العربية (Arabic)" },
{ "hi", "हिन्दी (Hindi)" },
{ "tr", "Türkçe" },
{ "id", "Bahasa Indonesia" },
{ "vi", "Tiếng Việt" },
{ "th", "ไทย (Thai)" },
{ "pl", "Polski" },
{ "nl", "Nederlands" },
{ "uk", "Українська (Ukrainian)" },
{ "ro", "Română" },
{ "cs", "Čeština" },
{ "sv", "Svenska" },
{ "el", "Ελληνικά (Greek)" },
{ "hu", "Magyar" },
{ "he", "עברית (Hebrew)" },
{ "fil", "Filipino" },
{ "ms", "Bahasa Melayu" },
{ "da", "Dansk" },
{ "fi", "Suomi" },
{ "no", "Norsk" },
{ "bg", "Български (Bulgarian)" },
{ "hr", "Hrvatski" },
{ "sk", "Slovenčina" },
{ "sr", "Српски (Serbian)" },
{ "bn", "বাংলা (Bengali)" },
{ "fa", "فارسی (Persian)" },
{ "ur", "اردو (Urdu)" },
{ "ca", "Català" },
{ "lt", "Lietuvių" },
{ "lv", "Latviešu" },
{ "et", "Eesti" },
{ "sl", "Slovenščina" },
}
local byCode, byName = {}, {}
for _, l in ipairs(LANGUAGES) do
byCode[l[1]] = l[2]
byName[l[2]] = l[1]
end
I18N.Languages = LANGUAGES
function I18N.GetDisplayName(code) return byCode[code] or byCode.pt end
function I18N.CodeFromDisplay(name) return byName[name] end
function I18N.GetDisplayNames()
local names = {}
for _, l in ipairs(LANGUAGES) do names[#names + 1] = l[2] end
return names
end
local DICT = {}
local function add(src, tr) DICT[src] = tr end
add("Escolha seu idioma", {
en = "Choose your language", es = "Elige tu idioma", fr = "Choisissez votre langue",
de = "Wähle deine Sprache", it = "Scegli la tua lingua", ru = "Выберите язык",
ja = "言語を選択してください", ko = "언어를 선택하세요", zh = "选择您的语言",
tr = "Dilinizi seçin", id = "Pilih bahasa Anda",
})
add("Selecione o idioma do LOCOPANI", {
en = "Select the language for LOCOPANI", es = "Selecciona el idioma de LOCOPANI",
fr = "Sélectionnez la langue de LOCOPANI", de = "Wähle die Sprache für LOCOPANI",
it = "Seleziona la lingua di LOCOPANI", ru = "Выберите язык LOCOPANI",
ja = "LOCOPANIの言語を選択してください", ko = "LOCOPANI 언어를 선택하세요",
zh = "选择 LOCOPANI 的语言", tr = "LOCOPANI için dili seçin",
id = "Pilih bahasa untuk LOCOPANI",
})
add("Continuar", {
en = "Continue", es = "Continuar", fr = "Continuer", de = "Weiter", it = "Continua",
ru = "Продолжить", ja = "続ける", ko = "계속", zh = "继续", tr = "Devam", id = "Lanjutkan",
})
add("Você conseguirá mudar depois nas configurações", {
en = "You will be able to change it later in the settings",
es = "Podrás cambiarlo después en los ajustes",
fr = "Vous pourrez la modifier plus tard dans les paramètres",
de = "Du kannst sie später in den Einstellungen ändern",
it = "Potrai cambiarla più tardi nelle impostazioni",
ru = "Вы сможете изменить его позже в настройках",
ja = "あとで設定から変更できます",
ko = "나중에 설정에서 변경할 수 있습니다",
zh = "您可以稍后在设置中更改",
tr = "Daha sonra ayarlardan değiştirebilirsiniz",
id = "Anda dapat mengubahnya nanti di pengaturan",
})
add("Idioma", {
en = "Language", es = "Idioma", fr = "Langue", de = "Sprache", it = "Lingua",
ru = "Язык", ja = "言語", ko = "언어", zh = "语言", tr = "Dil", id = "Bahasa",
})
add("Idioma alterado.", {
en = "Language changed.", es = "Idioma cambiado.", fr = "Langue modifiée.",
de = "Sprache geändert.", it = "Lingua modificata.", ru = "Язык изменён.",
ja = "言語を変更しました。", ko = "언어가 변경되었습니다.", zh = "语言已更改。",
tr = "Dil değiştirildi.", id = "Bahasa diubah.",
})
add("Acesso ao LOCOPANI", {
en = "LOCOPANI Access", es = "Acceso a LOCOPANI", fr = "Accès à LOCOPANI",
de = "LOCOPANI-Zugang", it = "Accesso a LOCOPANI", ru = "Доступ к LOCOPANI",
ja = "LOCOPANIへのアクセス", ko = "LOCOPANI 접속", zh = "LOCOPANI 访问",
tr = "LOCOPANI Erişimi", id = "Akses LOCOPANI",
})
add("PEGAR ID ROBLOX", {
en = "GET ROBLOX ID", es = "COPIAR ID DE ROBLOX", fr = "COPIER L'ID ROBLOX",
de = "ROBLOX-ID KOPIEREN", it = "COPIA ID ROBLOX", ru = "СКОПИРОВАТЬ ID ROBLOX",
ja = "ROBLOX IDを取得", ko = "ROBLOX ID 복사", zh = "获取 ROBLOX ID",
tr = "ROBLOX ID'Yİ KOPYALA", id = "SALIN ID ROBLOX",
})
add("ID do Roblox copiado:", {
en = "Roblox ID copied:", es = "ID de Roblox copiado:", fr = "ID Roblox copié :",
de = "Roblox-ID kopiert:", it = "ID Roblox copiato:", ru = "ID Roblox скопирован:",
ja = "ROBLOX IDをコピーしました:", ko = "ROBLOX ID 복사됨:", zh = "已复制 ROBLOX ID：",
tr = "ROBLOX ID kopyalandı:", id = "ID Roblox disalin:",
})
add("Status", {
en = "Status", es = "Estado", fr = "Statut", de = "Status", it = "Stato",
ru = "Статус", ja = "ステータス", ko = "상태", zh = "状态", tr = "Durum", id = "Status",
})
add("Digite sua chave de acesso e clique em Validar key.", {
en = "Enter your access key and click Validate key.",
es = "Escribe tu clave de acceso y haz clic en Validar clave.",
fr = "Saisissez votre clé d'accès et cliquez sur Valider la clé.",
de = "Gib deinen Zugangsschlüssel ein und klicke auf Schlüssel prüfen.",
it = "Inserisci la tua chiave di accesso e clicca su Convalida chiave.",
ru = "Введите ключ доступа и нажмите «Проверить ключ».",
ja = "アクセスキーを入力して「キーを認証」をクリックしてください。",
ko = "액세스 키를 입력하고 키 인증을 클릭하세요.",
zh = "输入您的访问密钥并点击验证密钥。",
tr = "Erişim anahtarınızı girin ve Anahtarı doğrula'ya tıklayın.",
id = "Masukkan kunci akses Anda lalu klik Validasi kunci.",
})
add("Validar key", {
en = "Validate key", es = "Validar clave", fr = "Valider la clé", de = "Schlüssel prüfen",
it = "Convalida chiave", ru = "Проверить ключ", ja = "キーを認証", ko = "키 인증",
zh = "验证密钥", tr = "Anahtarı doğrula", id = "Validasi kunci",
})
add("Digite sua chave de acesso.", {
en = "Enter your access key.", es = "Escribe tu clave de acceso.",
fr = "Saisissez votre clé d'accès.", de = "Gib deinen Zugangsschlüssel ein.",
it = "Inserisci la tua chiave di accesso.", ru = "Введите ключ доступа.",
ja = "アクセスキーを入力してください。", ko = "액세스 키를 입력하세요.",
zh = "请输入您的访问密钥。", tr = "Erişim anahtarınızı girin.",
id = "Masukkan kunci akses Anda.",
})
add("Verificando key no Supabase...", {
en = "Verifying key on Supabase...", es = "Verificando la clave en Supabase...",
fr = "Vérification de la clé sur Supabase...", de = "Schlüssel wird bei Supabase geprüft...",
it = "Verifica della chiave su Supabase...", ru = "Проверка ключа в Supabase...",
ja = "Supabaseでキーを確認中...", ko = "Supabase에서 키 확인 중...",
zh = "正在通过 Supabase 验证密钥...", tr = "Anahtar Supabase'de doğrulanıyor...",
id = "Memverifikasi kunci di Supabase...",
})
add("Chave validada. Iniciando LOCOPANI...", {
en = "Key validated. Starting LOCOPANI...", es = "Clave validada. Iniciando LOCOPANI...",
fr = "Clé validée. Démarrage de LOCOPANI...", de = "Schlüssel bestätigt. LOCOPANI wird gestartet...",
it = "Chiave convalidata. Avvio di LOCOPANI...", ru = "Ключ подтверждён. Запуск LOCOPANI...",
ja = "キーが認証されました。LOCOPANIを起動しています...",
ko = "키가 인증되었습니다. LOCOPANI를 시작합니다...",
zh = "密钥已验证，正在启动 LOCOPANI...", tr = "Anahtar doğrulandı. LOCOPANI başlatılıyor...",
id = "Kunci tervalidasi. Memulai LOCOPANI...",
})
add("Chave inválida.", {
en = "Invalid key.", es = "Clave inválida.", fr = "Clé invalide.", de = "Ungültiger Schlüssel.",
it = "Chiave non valida.", ru = "Недействительный ключ.", ja = "無効なキーです。",
ko = "잘못된 키입니다.", zh = "密钥无效。", tr = "Geçersiz anahtar.", id = "Kunci tidak valid.",
})
add("Esta chave já pertence a outro jogador.", {
en = "This key already belongs to another player.",
es = "Esta clave ya pertenece a otro jugador.",
fr = "Cette clé appartient déjà à un autre joueur.",
de = "Dieser Schlüssel gehört bereits einem anderen Spieler.",
it = "Questa chiave appartiene già a un altro giocatore.",
ru = "Этот ключ уже принадлежит другому игроку.",
ja = "このキーはすでに別のプレイヤーに登録されています。",
ko = "이 키는 이미 다른 플레이어에게 등록되어 있습니다.",
zh = "此密钥已属于其他玩家。",
tr = "Bu anahtar zaten başka bir oyuncuya ait.",
id = "Kunci ini sudah dimiliki pemain lain.",
})
function I18N.T(src, lang)
src = tostring(src)
lang = lang or I18N.Lang
if lang == "pt" then return src end
local e = DICT[src]
if not e then return src end
return e[lang] or e[string.match(lang, "^(%a+)")] or e.en or src
end
local reverse = nil
function I18N.AddStrings(lang, map)
if type(map) ~= "table" then return end
for src, tr in pairs(map) do
DICT[src] = DICT[src] or {}
DICT[src][lang] = tr
end
reverse = nil
end
local function getSaved()
local isfileFn = env.isfile or isfile
local readfileFn = env.readfile or readfile
if type(isfileFn) ~= "function" or type(readfileFn) ~= "function" then return nil end
local okE, exists = pcall(isfileFn, LANG_FILE)
if not okE or not exists then return nil end
local okR, txt = pcall(readfileFn, LANG_FILE)
if not okR or type(txt) ~= "string" then return nil end
txt = string.lower((string.gsub(txt, "%s+", "")))
if byCode[txt] then return txt end
return nil
end
local function saveLang(code)
local writefileFn = env.writefile or writefile
if type(writefileFn) == "function" then
pcall(writefileFn, LANG_FILE, code)
end
end
local function guessLanguage()
local ok, id = pcall(function()
return game:GetService("LocalizationService").RobloxLocaleId
end)
if ok and type(id) == "string" then
id = string.lower((string.gsub(id, "_", "-")))
if byCode[id] then return id end
local base = string.match(id, "^(%a+)")
if base and byCode[base] then return base end
end
return "pt"
end
local HttpService = game:GetService("HttpService")
local GOOGLE_CODES = { zh = "zh-CN", ["zh-tw"] = "zh-TW", fil = "tl", he = "iw" }
local EXCLUDE = { LOCOPANILanguage = true, LOCOPANILoading = true, LOCOPANIFX = true }
local records = setmetatable({}, { __mode = "k" })
local caches = {}
local queue, queued = {}, {}
local queuedTotal, batchCount = 0, 0
local cacheDirty = {}
local needScan, needRestore, autoStarted = false, false, false
local requestFn = nil
local function getRequest()
if requestFn ~= nil then return requestFn or nil end
local f = env.request or env.http_request or env.httprequest
or (type(request) == "function" and request) or (type(http_request) == "function" and http_request)
or (type(httprequest) == "function" and httprequest) or nil
if type(f) ~= "function" then
for _, c in ipairs({ env.syn, env.http, env.fluxus, syn, http, fluxus }) do
if type(c) == "table" and type(c.request) == "function" then f = c.request break end
end
end
requestFn = (type(f) == "function" and f) or false
return requestFn or nil
end
function I18N.HasHttp() return getRequest() ~= nil end
local function buildReverse()
reverse = {}
for src, e in pairs(DICT) do
reverse[src] = src
for _, tr in pairs(e) do reverse[tr] = src end
end
end
local function cacheFile(lang)
return "locopani_tr_" .. (string.gsub(lang, "[^%w]", "_")) .. ".json"
end
local function getCache(lang)
local c = caches[lang]
if c then return c end
c = {}
caches[lang] = c
local isfileFn = env.isfile or isfile
local readfileFn = env.readfile or readfile
if type(isfileFn) == "function" and type(readfileFn) == "function" then
local ok, exists = pcall(isfileFn, cacheFile(lang))
if ok and exists then
local okR, txt = pcall(readfileFn, cacheFile(lang))
if okR and type(txt) == "string" then
local okJ, data = pcall(function() return HttpService:JSONDecode(txt) end)
if okJ and type(data) == "table" then
for k, v in pairs(data) do
if type(v) == "string" then c[k] = v end
end
end
end
end
end
return c
end
local function saveCache(lang)
local writefileFn = env.writefile or writefile
local c = caches[lang]
if type(writefileFn) ~= "function" or not c then return end
local out = {}
for k, v in pairs(c) do
if type(v) == "string" then out[k] = v end
end
local okJ, txt = pcall(function() return HttpService:JSONEncode(out) end)
if okJ then pcall(writefileFn, cacheFile(lang), txt) end
end
local function googleBatch(tl, strings)
local req = getRequest()
if not req then return nil end
local url = "https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl="
.. tl .. "&dt=t&q=" .. HttpService:UrlEncode(table.concat(strings, "\n"))
local ok, res = pcall(req, { Url = url, Method = "GET" })
if not ok or type(res) ~= "table" then return nil end
local code = tonumber(res.StatusCode or res.Status or 0) or 0
local body = res.Body or res.body
if type(body) ~= "string" or (code ~= 0 and (code < 200 or code >= 300)) then return nil end
local okJ, data = pcall(function() return HttpService:JSONDecode(body) end)
if not okJ or type(data) ~= "table" or type(data[1]) ~= "table" then return nil end
local parts = {}
for _, seg in ipairs(data[1]) do
if type(seg) == "table" and type(seg[1]) == "string" then parts[#parts + 1] = seg[1] end
end
local joined = string.gsub(table.concat(parts), "\n+$", "")
local out = {}
for line in string.gmatch(joined .. "\n", "(.-)\n") do out[#out + 1] = line end
if #out ~= #strings then return nil end
return out
end
local function shouldSkip(s)
if #s < 2 or #s > 400 then return true end
if not string.find(s, "%a") then return true end
if string.find(s, "%d") then return true end
if string.find(s, "\n", 1, true) then return true end
if string.find(s, "<", 1, true) and string.find(s, ">", 1, true) then return true end
if string.find(s, "XXXX", 1, true) then return true end
if string.find(s, "^[%w_]+$") and string.find(s, "_", 1, true) then return true end
return false
end
local function enqueue(lang, s)
local key = lang .. "|" .. s
if queued[key] or queuedTotal > 1500 then return end
queued[key] = true
queuedTotal = queuedTotal + 1
queue[#queue + 1] = { lang = lang, text = s }
end
local function machine(lang, source)
local lead, core, trail = string.match(source, "^(%s*)(.-)(%s*)$")
if core == "" or byName[core] or shouldSkip(core) then return source end
local v = getCache(lang)[core]
if v ~= nil then
if v then return lead .. v .. trail end
return source
end
if not getRequest() then return source end
enqueue(lang, core)
return nil
end
local function lookup(source, lang)
if not reverse then buildReverse() end
local src = reverse[source]
if src then
local e = DICT[src]
local exact = e and e[lang]
if exact then return exact end
if lang == "pt" then return src end
if not getRequest() then return I18N.T(src, lang) end
source = src
end
return machine(lang, source)
end
local function handle(inst, prop, lang)
local cur = inst[prop]
if type(cur) ~= "string" or cur == "" then return end
local rec = records[inst]
if not rec then rec = {}; records[inst] = rec end
local r = rec[prop]
if lang == "pt" then
if not reverse then buildReverse() end
local base = (r and r.shown == cur and r.orig) or cur
local pt = reverse[base] or base
if pt ~= cur then inst[prop] = pt end
rec[prop] = nil
return
end
local source
if r and r.shown ~= nil and r.shown == cur then
source = r.orig
elseif r and r.orig == cur then
source = cur
else
source = cur
r = { orig = cur }
rec[prop] = r
end
local res = lookup(source, lang)
if res ~= nil then
if res ~= cur then inst[prop] = res end
r.shown = res
end
end
local function getRoots()
local roots = {}
pcall(function()
if type(gethui) == "function" then
local h = gethui()
if typeof(h) == "Instance" then roots[#roots + 1] = h end
end
end)
pcall(function() roots[#roots + 1] = game:GetService("CoreGui") end)
pcall(function()
local pg = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
if pg then roots[#roots + 1] = pg end
end)
return roots
end
local function scan()
local lang = I18N.Lang
local n = 0
for _, root in ipairs(getRoots()) do
for _, g in ipairs(root:GetChildren()) do
if g:IsA("ScreenGui") and string.sub(g.Name, 1, 8) == "LOCOPANI" and not EXCLUDE[g.Name] then
for _, inst in ipairs(g:GetDescendants()) do
if inst:IsA("TextLabel") or inst:IsA("TextButton") then
pcall(handle, inst, "Text", lang)
elseif inst:IsA("TextBox") then
pcall(handle, inst, "PlaceholderText", lang)
end
n = n + 1
if n % 250 == 0 then task.wait() end
end
end
end
end
end
local function worker()
while not I18N._dead do
local first = queue[1]
if first and getRequest() and batchCount < 600 then
local lang = first.lang
local batch, chars, i = {}, 0, 1
while queue[i] and #batch < 20 do
local it = queue[i]
if it.lang == lang then
if chars + #it.text > 700 and #batch > 0 then break end
batch[#batch + 1] = it.text
chars = chars + #it.text + 1
table.remove(queue, i)
else
i = i + 1
end
end
batchCount = batchCount + 1
local gl = GOOGLE_CODES[lang] or lang
local res = googleBatch(gl, batch)
if not res then
res = {}
for j, s in ipairs(batch) do
local r1 = googleBatch(gl, { s })
res[j] = (r1 and r1[1]) or false
task.wait(0.1)
end
end
local c = getCache(lang)
for j, s in ipairs(batch) do
c[s] = res[j] or false
queued[lang .. "|" .. s] = nil
end
cacheDirty[lang] = true
needScan = true
task.wait(0.2)
else
for lang in pairs(cacheDirty) do
saveCache(lang)
cacheDirty[lang] = nil
end
task.wait(0.4)
end
end
end
function I18N.StartAuto()
needScan = true
if autoStarted then return end
autoStarted = true
task.spawn(worker)
task.spawn(function()
local last = 0
while not I18N._dead do
if I18N.Lang ~= "pt" or needRestore then
if needScan or needRestore or os.clock() - last > 2.5 then
needScan = false
needRestore = false
pcall(scan)
last = os.clock()
end
end
task.wait(0.4)
end
end)
end
function I18N.SetLanguage(code)
if not byCode[code] then return false end
I18N.Lang = code
saveLang(code)
queue = {}
queued = {}
needRestore = true
I18N.StartAuto()
return true
end
local function parentGui(gui)
pcall(function()
if syn and syn.protect_gui then syn.protect_gui(gui) end
end)
if type(gethui) == "function" then
local ok, hui = pcall(gethui)
if ok and typeof(hui) == "Instance" and pcall(function() gui.Parent = hui end) then
return
end
end
if pcall(function() gui.Parent = game:GetService("CoreGui") end) then return end
gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
end
local function corner(obj, radius)
local c = Instance.new("UICorner")
c.CornerRadius = UDim.new(0, radius)
c.Parent = obj
return c
end
local function border(obj, color, thickness, transparency)
local s = Instance.new("UIStroke")
s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
s.Color = color
s.Thickness = thickness
s.Transparency = transparency or 0
s.Parent = obj
return s
end
local function cleanupPicker()
if pickerState.fx then
pcall(pickerState.fx.Destroy)
pickerState.fx = nil
end
if pickerState.conn then
pcall(function() pickerState.conn:Disconnect() end)
pickerState.conn = nil
end
if pickerState.gui then
pcall(function() pickerState.gui:Destroy() end)
pickerState.gui = nil
end
if pickerState.blur then
pcall(function() pickerState.blur:Destroy() end)
pickerState.blur = nil
end
end
function I18N.Destroy()
I18N._dead = true
cleanupPicker()
end
function I18N.AttachFX()
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local gui = Instance.new("ScreenGui")
gui.Name = "LOCOPANIFX"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 2147483647
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
parentGui(gui)
local layer = Instance.new("Frame")
layer.Size = UDim2.fromScale(1, 1)
layer.BackgroundTransparency = 1
layer.BorderSizePixel = 0
layer.Active = false
layer.Parent = gui
local function circle(parent, size, color, transparency)
local f = Instance.new("Frame")
f.AnchorPoint = Vector2.new(0.5, 0.5)
f.Size = UDim2.fromOffset(size, size)
f.BackgroundColor3 = color
f.BackgroundTransparency = transparency
f.BorderSizePixel = 0
f.Active = false
f.Parent = parent
local c = Instance.new("UICorner")
c.CornerRadius = UDim.new(1, 0)
c.Parent = f
return f
end
local N = 11
local headColor, tailColor = Color3.fromRGB(190, 110, 255), Color3.fromRGB(100, 45, 210)
local blobs = {}
for i = 1, N do
local sz = math.floor(26 - (i - 1) * 1.9)
local f = circle(layer, sz, headColor:Lerp(tailColor, (i - 1) / (N - 1)), 0.05 + i * 0.03)
f.ZIndex = N - i + 1
border(f, Color3.fromRGB(225, 190, 255), 1.5, 0.5)
blobs[i] = { frame = f, x = 0, y = 0, size = sz }
end
local head = blobs[1].frame
local shine = circle(head, 8, Color3.new(1, 1, 1), 0.35)
shine.Position = UDim2.new(0.32, 0, 0.3, 0)
local drops, bubbles = {}, {}
local target = UserInputService:GetMouseLocation()
local hasMouse = UserInputService.MouseEnabled
local lastTouch = -10
local first = true
local inset = 0
pcall(function() inset = GuiService:GetGuiInset().Y end)
local function spawnBubbles(pos)
for _ = 1, 7 do
if #bubbles >= 70 then break end
local sz = math.random(10, 26)
local f = circle(layer, sz, Color3.fromRGB(200, 150, 255), 0.82)
f.ZIndex = 50
local st = border(f, Color3.fromRGB(235, 210, 255), 1.5, 0.25)
local dot = circle(f, math.max(3, sz * 0.22), Color3.new(1, 1, 1), 0.2)
dot.Position = UDim2.new(0.3, 0, 0.28, 0)
bubbles[#bubbles + 1] = {
frame = f, stroke = st, dot = dot, sz = sz,
x = pos.X + math.random(-14, 14), y = pos.Y + math.random(-8, 8),
vx = math.random(-25, 25), vy = -math.random(40, 110),
life = 0, maxLife = 0.9 + math.random() * 0.9, phase = math.random() * 6.28,
}
end
end
local conns = {}
conns[#conns + 1] = UserInputService.InputBegan:Connect(function(input)
local ut = input.UserInputType
if ut == Enum.UserInputType.MouseButton1 then
spawnBubbles(UserInputService:GetMouseLocation())
elseif ut == Enum.UserInputType.Touch then
local p = Vector2.new(input.Position.X, input.Position.Y + inset)
target = p
lastTouch = os.clock()
spawnBubbles(p)
end
end)
conns[#conns + 1] = UserInputService.InputChanged:Connect(function(input)
if input.UserInputType == Enum.UserInputType.Touch then
target = Vector2.new(input.Position.X, input.Position.Y + inset)
lastTouch = os.clock()
end
end)
conns[#conns + 1] = RunService.RenderStepped:Connect(function(dt)
dt = math.min(dt, 0.05)
if hasMouse then
target = UserInputService:GetMouseLocation()
layer.Visible = true
else
layer.Visible = os.clock() - lastTouch < 0.9
end
local h = blobs[1]
if first then
for _, b in ipairs(blobs) do b.x, b.y = target.X, target.Y end
first = false
end
local ox, oy = h.x, h.y
local k = 1 - math.exp(-dt * 30)
h.x = h.x + (target.X - h.x) * k
h.y = h.y + (target.Y - h.y) * k
for i = 2, N do
local p, b = blobs[i - 1], blobs[i]
local kk = 1 - math.exp(-dt * (26 - i * 1.6))
b.x = b.x + (p.x - b.x) * kk
b.y = b.y + (p.y - b.y) * kk
end
for _, b in ipairs(blobs) do
b.frame.Position = UDim2.fromOffset(b.x, b.y)
end
local vx, vy = target.X - h.x, target.Y - h.y
local len = math.sqrt(vx * vx + vy * vy)
local st = math.clamp(len / 50, 0, 0.7)
head.Size = UDim2.fromOffset(26 * (1 + st), 26 * (1 - st * 0.45))
head.Rotation = math.deg(math.atan2(vy, vx))
shine.Rotation = -head.Rotation
local speed = math.sqrt((h.x - ox) ^ 2 + (h.y - oy) ^ 2) / math.max(dt, 0.001)
if speed > 600 and #drops < 14 and math.random() < dt * 14 then
local sz = math.random(4, 8)
local f = circle(layer, sz, Color3.fromRGB(165, 85, 245), 0.1)
f.ZIndex = 1
drops[#drops + 1] = { frame = f, x = h.x, y = h.y, vx = math.random(-30, 30), vy = 0, life = 1 }
end
for i = #drops, 1, -1 do
local d = drops[i]
d.life = d.life - dt * 1.1
d.vy = d.vy + 900 * dt
d.x = d.x + d.vx * dt
d.y = d.y + d.vy * dt
if d.life <= 0 then
d.frame:Destroy()
table.remove(drops, i)
else
d.frame.Position = UDim2.fromOffset(d.x, d.y)
d.frame.BackgroundTransparency = 1 - d.life * 0.9
end
end
for i = #bubbles, 1, -1 do
local b = bubbles[i]
b.life = b.life + dt
local t = b.life / b.maxLife
if t >= 1 then
b.frame:Destroy()
table.remove(bubbles, i)
else
b.x = b.x + b.vx * dt + math.sin(b.life * 5 + b.phase) * 0.6
b.y = b.y + b.vy * dt
local pop = math.clamp((t - 0.82) / 0.18, 0, 1)
local s = b.sz * (1 + 0.25 * t) * (1 + 0.5 * pop)
b.frame.Size = UDim2.fromOffset(s, s)
b.frame.Position = UDim2.fromOffset(b.x, b.y)
b.frame.BackgroundTransparency = 0.82 + 0.18 * pop
b.stroke.Transparency = 0.25 + 0.75 * pop
b.dot.BackgroundTransparency = 0.2 + 0.8 * pop
end
end
end)
local fx = {}
function fx.Destroy()
for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
conns = {}
pcall(function() gui:Destroy() end)
end
return fx
end
function I18N.ShowPicker()
if pickerState.gui then cleanupPicker() end
local selected = guessLanguage()
local confirmed = false
local gui = Instance.new("ScreenGui")
gui.Name = "LOCOPANILanguage"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 2147483646
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
parentGui(gui)
pickerState.gui = gui
pcall(function() pickerState.fx = I18N.AttachFX() end)
pcall(function()
local b = Instance.new("BlurEffect")
b.Size = 0
b.Parent = game:GetService("Lighting")
pickerState.blur = b
TweenService:Create(b, TweenInfo.new(0.5), { Size = 26 }):Play()
end)
local bg = Instance.new("Frame")
bg.Name = "Background"
bg.Size = UDim2.fromScale(1, 1)
bg.BackgroundColor3 = Color3.new(1, 1, 1)
bg.BackgroundTransparency = 1
bg.BorderSizePixel = 0
bg.Active = true
bg.ZIndex = 1
bg.Parent = gui
local bgGrad = Instance.new("UIGradient")
bgGrad.Color = ColorSequence.new(Color3.fromRGB(0, 0, 0), Color3.fromRGB(28, 8, 52))
bgGrad.Rotation = 90
bgGrad.Parent = bg
TweenService:Create(bg, TweenInfo.new(0.5), { BackgroundTransparency = 0.15 }):Play()
local stage = Instance.new("Frame")
stage.Name = "Particles"
stage.Size = UDim2.fromScale(1, 1)
stage.BackgroundTransparency = 1
stage.BorderSizePixel = 0
stage.ZIndex = 2
stage.Parent = gui
local sizes = { 2, 2, 3, 3, 3, 4, 4, 5, 6, 7 }
local flakes = {}
for i = 1, 58 do
local sz = sizes[math.random(1, #sizes)]
local fr = Instance.new("Frame")
fr.AnchorPoint = Vector2.new(0.5, 0.5)
fr.Size = UDim2.fromOffset(sz, sz)
fr.BackgroundColor3 = Color3.fromRGB(math.random(150, 235), math.random(80, 185), 255)
fr.BorderSizePixel = 0
fr.Parent = stage
corner(fr, sz)
if sz >= 5 then border(fr, Color3.fromRGB(170, 90, 255), 3, 0.8) end
flakes[i] = {
frame = fr,
x = math.random(),
y = math.random(),
speed = 0.03 + sz * 0.012 + math.random() * 0.05,
drift = 0.004 + math.random() * 0.016,
amp = 0.006 + math.random() * 0.016,
freq = 0.5 + math.random() * 1.4,
phase = math.random() * 6.28,
base = 0.55 - sz * 0.04,
}
end
local W, H = 400, 310
local holder = Instance.new("Frame")
holder.Name = "Holder"
holder.AnchorPoint = Vector2.new(0.5, 0.5)
holder.Position = UDim2.fromScale(0.5, 0.5)
holder.Size = UDim2.fromOffset(W, H)
holder.BackgroundTransparency = 1
holder.BorderSizePixel = 0
holder.ZIndex = 3
holder.Parent = gui
local fit = 1
pcall(function()
local vs = workspace.CurrentCamera.ViewportSize
fit = math.clamp(math.min((vs.X - 24) / W, (vs.Y - 24) / H), 0.5, 1)
end)
local uiScale = Instance.new("UIScale")
uiScale.Scale = fit * 0.8
uiScale.Parent = holder
TweenService:Create(uiScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
{ Scale = fit }):Play()
local glows = {}
for i = 1, 8 do
local g = Instance.new("Frame")
g.AnchorPoint = Vector2.new(0.5, 0.5)
g.Position = UDim2.new(0.5, 0, 0.5, 6)
g.BackgroundColor3 = Color3.fromRGB(150, 70, 255)
g.BackgroundTransparency = 0.9
g.BorderSizePixel = 0
g.ZIndex = 1
g.Parent = holder
corner(g, 22 + i * 7)
g.Size = UDim2.fromOffset(W + i * 16, H + i * 16)
glows[i] = { frame = g, pad = i * 16 }
end
local shadow = Instance.new("Frame")
shadow.AnchorPoint = Vector2.new(0.5, 0.5)
shadow.Position = UDim2.new(0.5, 0, 0.5, 20)
shadow.Size = UDim2.new(1, -10, 1, 0)
shadow.BackgroundColor3 = Color3.new(0, 0, 0)
shadow.BackgroundTransparency = 0.55
shadow.BorderSizePixel = 0
shadow.ZIndex = 2
shadow.Parent = holder
corner(shadow, 22)
local thickness = Instance.new("Frame")
thickness.AnchorPoint = Vector2.new(0.5, 0.5)
thickness.Position = UDim2.new(0.5, 0, 0.5, 10)
thickness.Size = UDim2.new(1, 0, 1, 0)
thickness.BackgroundColor3 = Color3.fromRGB(58, 20, 120)
thickness.BorderSizePixel = 0
thickness.ZIndex = 3
thickness.Parent = holder
corner(thickness, 20)
local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.fromScale(1, 1)
panel.BackgroundColor3 = Color3.new(1, 1, 1)
panel.BorderSizePixel = 0
panel.ZIndex = 4
panel.Parent = holder
corner(panel, 20)
local panelGrad = Instance.new("UIGradient")
panelGrad.Color = ColorSequence.new(Color3.fromRGB(100, 46, 184), Color3.fromRGB(38, 14, 80))
panelGrad.Rotation = 90
panelGrad.Parent = panel
local panelStroke = border(panel, Color3.new(1, 1, 1), 2, 0)
local strokeGrad = Instance.new("UIGradient")
strokeGrad.Color = ColorSequence.new(Color3.fromRGB(225, 180, 255), Color3.fromRGB(115, 55, 215))
strokeGrad.Rotation = 60
strokeGrad.Parent = panelStroke
local sheen = Instance.new("Frame")
sheen.Position = UDim2.new(0, 4, 0, 4)
sheen.Size = UDim2.new(1, -8, 0.45, 0)
sheen.BackgroundColor3 = Color3.new(1, 1, 1)
sheen.BorderSizePixel = 0
sheen.ZIndex = 1
sheen.Parent = panel
corner(sheen, 17)
local sheenGrad = Instance.new("UIGradient")
sheenGrad.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0.82),
NumberSequenceKeypoint.new(1, 1),
})
sheenGrad.Rotation = 90
sheenGrad.Parent = sheen
local title = Instance.new("TextLabel")
title.Position = UDim2.new(0, 24, 0, 20)
title.Size = UDim2.new(1, -48, 0, 28)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 22
title.TextColor3 = Color3.fromRGB(240, 225, 255)
title.ZIndex = 3
title.Parent = panel
local titleStroke = Instance.new("UIStroke")
titleStroke.Color = Color3.fromRGB(150, 70, 255)
titleStroke.Thickness = 1
titleStroke.Transparency = 0.5
titleStroke.Parent = title
local sub = Instance.new("TextLabel")
sub.Position = UDim2.new(0, 24, 0, 52)
sub.Size = UDim2.new(1, -48, 0, 18)
sub.BackgroundTransparency = 1
sub.Font = Enum.Font.Gotham
sub.TextSize = 13
sub.TextColor3 = Color3.fromRGB(190, 160, 235)
sub.ZIndex = 3
sub.Parent = panel
local dropBox = Instance.new("Frame")
dropBox.Position = UDim2.new(0, 24, 0, 88)
dropBox.Size = UDim2.new(1, -48, 0, 44)
dropBox.BackgroundColor3 = Color3.fromRGB(24, 10, 50)
dropBox.BorderSizePixel = 0
dropBox.ZIndex = 3
dropBox.Parent = panel
corner(dropBox, 10)
local dropStroke = border(dropBox, Color3.fromRGB(160, 90, 255), 1.5, 0.1)
local dropLabel = Instance.new("TextLabel")
dropLabel.Position = UDim2.new(0, 14, 0, 0)
dropLabel.Size = UDim2.new(1, -48, 1, 0)
dropLabel.BackgroundTransparency = 1
dropLabel.Font = Enum.Font.GothamMedium
dropLabel.TextSize = 15
dropLabel.TextColor3 = Color3.new(1, 1, 1)
dropLabel.TextXAlignment = Enum.TextXAlignment.Left
dropLabel.TextTruncate = Enum.TextTruncate.AtEnd
dropLabel.ZIndex = 4
dropLabel.Parent = dropBox
local arrow = Instance.new("TextLabel")
arrow.AnchorPoint = Vector2.new(0.5, 0.5)
arrow.Position = UDim2.new(1, -22, 0.5, 0)
arrow.Size = UDim2.fromOffset(20, 20)
arrow.BackgroundTransparency = 1
arrow.Font = Enum.Font.GothamBold
arrow.Text = "▼"
arrow.TextSize = 11
arrow.TextColor3 = Color3.fromRGB(190, 130, 255)
arrow.ZIndex = 4
arrow.Parent = dropBox
local dropClick = Instance.new("TextButton")
dropClick.Size = UDim2.fromScale(1, 1)
dropClick.BackgroundTransparency = 1
dropClick.Text = ""
dropClick.ZIndex = 5
dropClick.Parent = dropBox
local LIST_H = 150
local list = Instance.new("ScrollingFrame")
list.Name = "LanguageList"
list.Position = UDim2.new(0, 24, 0, 138)
list.Size = UDim2.new(1, -48, 0, 0)
list.BackgroundColor3 = Color3.fromRGB(18, 7, 38)
list.BorderSizePixel = 0
list.Visible = false
list.ScrollBarThickness = 4
list.ScrollBarImageColor3 = Color3.fromRGB(170, 100, 255)
list.CanvasSize = UDim2.new(0, 0, 0, 0)
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.ScrollingDirection = Enum.ScrollingDirection.Y
list.ZIndex = 30
list.Parent = panel
corner(list, 10)
border(list, Color3.fromRGB(160, 90, 255), 1.5, 0.1)
local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 2)
layout.Parent = list
local listPad = Instance.new("UIPadding")
listPad.PaddingTop = UDim.new(0, 6)
listPad.PaddingBottom = UDim.new(0, 6)
listPad.PaddingLeft = UDim.new(0, 6)
listPad.PaddingRight = UDim.new(0, 6)
listPad.Parent = list
local contGlow = Instance.new("Frame")
contGlow.Position = UDim2.new(0, 18, 0, 156)
contGlow.Size = UDim2.new(1, -36, 0, 54)
contGlow.BackgroundColor3 = Color3.fromRGB(150, 70, 255)
contGlow.BackgroundTransparency = 0.8
contGlow.BorderSizePixel = 0
contGlow.ZIndex = 2
contGlow.Parent = panel
corner(contGlow, 16)
local cont = Instance.new("TextButton")
cont.Position = UDim2.new(0, 24, 0, 160)
cont.Size = UDim2.new(1, -48, 0, 46)
cont.BackgroundColor3 = Color3.new(1, 1, 1)
cont.BorderSizePixel = 0
cont.AutoButtonColor = false
cont.Font = Enum.Font.GothamBold
cont.TextSize = 16
cont.TextColor3 = Color3.new(1, 1, 1)
cont.ZIndex = 3
cont.Parent = panel
corner(cont, 12)
local contGrad = Instance.new("UIGradient")
contGrad.Color = ColorSequence.new(Color3.fromRGB(178, 96, 255), Color3.fromRGB(112, 50, 224))
contGrad.Rotation = 90
contGrad.Parent = cont
local contStroke = border(cont, Color3.fromRGB(228, 195, 255), 1.5, 0.15)
local contScale = Instance.new("UIScale")
contScale.Parent = cont
local note = Instance.new("TextLabel")
note.Position = UDim2.new(0, 24, 0, 232)
note.Size = UDim2.new(1, -48, 0, 40)
note.BackgroundTransparency = 1
note.Font = Enum.Font.Gotham
note.TextSize = 12
note.TextWrapped = true
note.TextYAlignment = Enum.TextYAlignment.Top
note.TextColor3 = Color3.fromRGB(175, 145, 225)
note.ZIndex = 3
note.Parent = panel
local items = {}
local open = false
local function refreshTexts()
title.Text = I18N.T("Escolha seu idioma", selected)
sub.Text = I18N.T("Selecione o idioma do LOCOPANI", selected)
cont.Text = I18N.T("Continuar", selected)
note.Text = I18N.T("Você conseguirá mudar depois nas configurações", selected)
dropLabel.Text = byCode[selected] or selected
end
local function paintItems()
for code, b in pairs(items) do
if code == selected then
b.BackgroundTransparency = 0.15
b.TextColor3 = Color3.new(1, 1, 1)
else
b.BackgroundTransparency = 1
b.TextColor3 = Color3.fromRGB(225, 205, 255)
end
end
end
local function setOpen(v)
open = v
if v then
list.Visible = true
TweenService:Create(list, TweenInfo.new(0.18, Enum.EasingStyle.Quad),
{ Size = UDim2.new(1, -48, 0, LIST_H) }):Play()
pcall(function()
for i, l in ipairs(LANGUAGES) do
if l[1] == selected then
list.CanvasPosition = Vector2.new(0, math.max(0, (i - 1) * 34 - 40))
break
end
end
end)
else
TweenService:Create(list, TweenInfo.new(0.14, Enum.EasingStyle.Quad),
{ Size = UDim2.new(1, -48, 0, 0) }):Play()
task.delay(0.16, function()
if not open and list.Parent then list.Visible = false end
end)
end
TweenService:Create(arrow, TweenInfo.new(0.18), { Rotation = v and 180 or 0 }):Play()
TweenService:Create(dropStroke, TweenInfo.new(0.18), { Transparency = v and 0 or 0.1 }):Play()
end
local function choose(code)
selected = code
paintItems()
refreshTexts()
setOpen(false)
end
for i, l in ipairs(LANGUAGES) do
local code, name = l[1], l[2]
local b = Instance.new("TextButton")
b.Name = code
b.LayoutOrder = i
b.Size = UDim2.new(1, -4, 0, 32)
b.BackgroundColor3 = Color3.fromRGB(120, 55, 215)
b.BackgroundTransparency = 1
b.BorderSizePixel = 0
b.AutoButtonColor = false
b.Font = Enum.Font.Gotham
b.TextSize = 14
b.TextColor3 = Color3.fromRGB(225, 205, 255)
b.TextXAlignment = Enum.TextXAlignment.Left
b.Text = name
b.ZIndex = 31
b.Parent = list
corner(b, 7)
local pad = Instance.new("UIPadding")
pad.PaddingLeft = UDim.new(0, 10)
pad.Parent = b
items[code] = b
b.MouseEnter:Connect(function()
if selected ~= code then
TweenService:Create(b, TweenInfo.new(0.1), { BackgroundTransparency = 0.6 }):Play()
end
end)
b.MouseLeave:Connect(function()
if selected ~= code then
TweenService:Create(b, TweenInfo.new(0.1), { BackgroundTransparency = 1 }):Play()
end
end)
b.MouseButton1Click:Connect(function() choose(code) end)
end
dropClick.MouseButton1Click:Connect(function() setOpen(not open) end)
cont.MouseEnter:Connect(function()
TweenService:Create(contStroke, TweenInfo.new(0.12), { Transparency = 0 }):Play()
TweenService:Create(contGlow, TweenInfo.new(0.12), { BackgroundTransparency = 0.65 }):Play()
end)
cont.MouseLeave:Connect(function()
TweenService:Create(contStroke, TweenInfo.new(0.12), { Transparency = 0.15 }):Play()
TweenService:Create(contGlow, TweenInfo.new(0.12), { BackgroundTransparency = 0.8 }):Play()
end)
cont.MouseButton1Down:Connect(function()
TweenService:Create(contScale, TweenInfo.new(0.08), { Scale = 0.96 }):Play()
end)
cont.MouseButton1Up:Connect(function()
TweenService:Create(contScale, TweenInfo.new(0.08), { Scale = 1 }):Play()
end)
cont.MouseButton1Click:Connect(function() confirmed = true end)
refreshTexts()
paintItems()
local t0 = os.clock()
pickerState.conn = RunService.RenderStepped:Connect(function(dt)
dt = math.min(dt, 0.1)
local t = os.clock() - t0
for _, fl in ipairs(flakes) do
fl.y = fl.y - fl.speed * dt
fl.x = fl.x + fl.drift * dt
if fl.y < -0.05 then
fl.y = 1.05
fl.x = math.random()
end
if fl.x > 1.05 then fl.x = -0.05 end
fl.frame.Position = UDim2.fromScale(fl.x + math.sin(t * fl.freq + fl.phase) * fl.amp, fl.y)
fl.frame.BackgroundTransparency = fl.base + 0.15 * math.sin(t * 2 + fl.phase)
end
for _, g in ipairs(glows) do
g.frame.BackgroundTransparency = 0.9 - 0.02 * math.sin(t * 2.2)
end
end)
while not confirmed and gui.Parent do
task.wait(0.05)
end
I18N.Lang = selected
saveLang(selected)
pcall(function()
TweenService:Create(uiScale, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
{ Scale = fit * 0.85 }):Play()
TweenService:Create(bg, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
if pickerState.blur then
TweenService:Create(pickerState.blur, TweenInfo.new(0.3), { Size = 0 }):Play()
end
end)
task.wait(0.32)
cleanupPicker()
return selected
end
function I18N.EnsureLanguage()
local saved = getSaved()
if saved then
I18N.Lang = saved
I18N.StartAuto()
return saved
end
local loader = env.LOCOPANI_LOADER
pcall(function() if loader then loader.Hide(true) end end)
local ok, chosen = pcall(I18N.ShowPicker)
cleanupPicker()
pcall(function() if loader then loader.Show() end end)
if not ok or not byCode[chosen] then
I18N.Lang = guessLanguage()
end
I18N.StartAuto()
return I18N.Lang
end
end
local function LOCOPANI_BuildConfigUI(v174, LOCOPANI_RAY_WINDOW, LOCOPANI_RayControl, LOCOPANI_ARGON)
pcall(function() v174:SetConfigFolder("LOCOPANI") end)
local configTab = LOCOPANI_RAY_WINDOW:Tab({ Title = "Configs", Icon = "folder-cog" })
local configName = ""
local selectedConfig = nil
local configStatus
local configDropdown
local configNames = {}
configTab:Input({
Title = "Nome para salvar",
Placeholder = "Digite um nome para salvar",
Callback = function(value)
configName = tostring(value or "")
end,
})
local function setConfigStatus(message)
if configStatus and configStatus.Set then
pcall(function() configStatus:Set(message) end)
end
pcall(function() v174:Notify(message) end)
end
local function cleanConfigName(name)
name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
name = name:gsub("[^%w_%-]", "_")
if #name > 48 then name = name:sub(1, 48) end
return name
end
local function refreshConfigList()
local found = {}
local ok, files = pcall(function() return v174:ListConfigs() end)
if ok and type(files) == "table" then
for _, item in ipairs(files) do
local name = tostring(item):match("([^/\\]+)%.json$") or tostring(item)
name = name:gsub("%.json$", "")
if name ~= "" then found[name] = true end
end
end
configNames = {}
for name in pairs(found) do table.insert(configNames, name) end
table.sort(configNames, function(a, b) return string.lower(a) < string.lower(b) end)
if configDropdown and configDropdown.SetValues then
configDropdown:SetValues(configNames)
end
if selectedConfig and not found[selectedConfig] then selectedConfig = nil end
return configNames
end
configDropdown = LOCOPANI_RayControl("Dropdown", configTab, "Configurações", {
Values = {},
Default = nil,
Placeholder = "Selecione uma configuração",
}, function(selected)
if type(selected) == "table" then selected = selected[1] end
if type(selected) == "string" and selected ~= "" then
selectedConfig = selected
configName = selected
end
end)
local function getConfigTarget()
if tostring(configName or ""):gsub("%s+", "") ~= "" then
return cleanConfigName(configName)
end
return cleanConfigName(selectedConfig)
end
configTab:Button({
Title = "Atualizar lista",
Callback = function()
refreshConfigList()
setConfigStatus("Lista de configurações atualizada.")
end,
})
configTab:Button({
Title = "Salvar configuração",
Callback = function()
local name = cleanConfigName(configName)
if name == "" then
setConfigStatus("Digite um nome para a nova configuração.")
return
end
local saveCallOk, saveResult = pcall(function() return v174:SaveConfig(name) end)
if saveCallOk and saveResult == true then
selectedConfig = name
refreshConfigList()
if configDropdown and configDropdown.Set then
pcall(function() configDropdown:Set(name) end)
elseif configDropdown and configDropdown._control and configDropdown._control.Set then
pcall(function() configDropdown._control:Set(name) end)
end
setConfigStatus("Configuração salva: " .. name)
else
setConfigStatus("Não foi possível salvar. Verifique se o executor suporta arquivos.")
end
end,
})
configTab:Button({
Title = "Carregar selecionada",
Callback = function()
local name = getConfigTarget()
if name == "" then
setConfigStatus("Selecione uma configuração na lista ou digite um nome.")
return
end
if v174:LoadConfig(name) then
selectedConfig = name
setConfigStatus("Configuração carregada: " .. name)
else
setConfigStatus("Configuração não encontrada ou arquivo indisponível: " .. name)
end
end,
})
configTab:Button({
Title = "Excluir configuração selecionada",
Callback = function()
local name = cleanConfigName(selectedConfig)
if name == "" then
setConfigStatus("Selecione no menu a configuração que deseja excluir.")
return
end
local env = (type(getgenv) == "function" and getgenv()) or _G
local isfileFn = env.isfile or isfile
local deleteFn = env.delfile or delfile
local path = "LOCOPANI/configs/" .. name .. ".json"
if type(deleteFn) ~= "function" then
setConfigStatus("Este executor não suporta excluir arquivos (delfile).")
return
end
local exists = false
if type(isfileFn) == "function" then
local okExists, result = pcall(isfileFn, path)
exists = okExists and result == true
else
local listFn = env.listfiles or listfiles
if type(listFn) == "function" then
local okList, files = pcall(listFn, "LOCOPANI/configs")
if okList and type(files) == "table" then
for _, filePath in ipairs(files) do
local base = tostring(filePath):match("([^/\\]+)%.json$")
if base == name then exists = true break end
end
end
end
end
if not exists then
setConfigStatus("A configuração selecionada não foi encontrada.")
refreshConfigList()
return
end
local okDelete, deleteErr = pcall(deleteFn, path)
if not okDelete then
setConfigStatus("Falha ao excluir a configuração: " .. tostring(deleteErr))
return
end
local readFn = env.readfile or readfile
local writeFn = env.writefile or writefile
if type(readFn) == "function" and type(writeFn) == "function" then
local okRead, autoName = pcall(readFn, "LOCOPANI/autoload.txt")
if okRead and tostring(autoName or ""):gsub("^%s+", ""):gsub("%s+$", "") == name then
pcall(writeFn, "LOCOPANI/autoload.txt", "")
end
end
selectedConfig = nil
configName = ""
refreshConfigList()
setConfigStatus("Configuração excluída: " .. name)
end,
})
configTab:Button({
Title = "Ativar autoload",
Callback = function()
local name = getConfigTarget()
if name == "" then
setConfigStatus("Selecione uma configuração na lista primeiro.")
return
end
local env = (type(getgenv) == "function" and getgenv()) or _G
local writeFn = env.writefile or writefile
if type(writeFn) ~= "function" then
setConfigStatus("Este executor não suporta salvar arquivos.")
return
end
local env2 = (type(getgenv) == "function" and getgenv()) or _G
local isfileFn = env2.isfile or isfile
local exists = false
if type(isfileFn) == "function" then
local okExists, result = pcall(isfileFn, "LOCOPANI/configs/" .. name .. ".json")
exists = okExists and result == true
else
local listFn = env2.listfiles or listfiles
if type(listFn) == "function" then
local okList, files = pcall(listFn, "LOCOPANI/configs")
if okList and type(files) == "table" then
for _, filePath in ipairs(files) do
if tostring(filePath):match("([^/\\\\]+)%.json$") == name then
exists = true
break
end
end
end
end
end
if not exists then
setConfigStatus("Essa configuração ainda não existe. Salve-a primeiro.")
return
end
pcall(function()
local mk = env.makefolder or makefolder
if type(mk) == "function" then
pcall(mk, "LOCOPANI")
pcall(mk, "LOCOPANI/configs")
end
end)
local ok = pcall(writeFn, "LOCOPANI/autoload.txt", name)
if ok then
setConfigStatus("Autoload ativado: " .. name)
else
setConfigStatus("Não foi possível definir o autoload.")
end
end,
})
configTab:Button({
Title = "Desativar autoload",
Callback = function()
local env = (type(getgenv) == "function" and getgenv()) or _G
local writeFn = env.writefile or writefile
if type(writeFn) ~= "function" then
setConfigStatus("Este executor não suporta arquivos.")
return
end
local ok = pcall(writeFn, "LOCOPANI/autoload.txt", "")
if ok then
setConfigStatus("Autoload desativado.")
else
setConfigStatus("Não foi possível desativar o autoload.")
end
end,
})
-- Shared visual preferences: data only, no executable code, no credentials.
configTab:Section({ Title = "Config Compartilhada" })
local shareHttp = game:GetService("HttpService")
local shareCode = ""
local shareInput
local shareBusy = false
local function shareRegistry()
    return LOCOPANI_ARGON and LOCOPANI_ARGON.SharedPreferences or {}
end
local function shareValue(entry)
    local control = entry.control
    if entry.kind == "dropdown" then
        return table.clone(control.CurrentOption or {})
    elseif entry.kind == "color" then
        local color = control.CurrentValue
        if typeof(color) ~= "Color3" then return nil end
        return {math.floor(color.R*255+.5), math.floor(color.G*255+.5), math.floor(color.B*255+.5)}
    end
    return control.CurrentValue
end
local function validShareValue(entry, value)
    if entry.kind == "toggle" then
        if type(value) == "boolean" then return true, value end
    elseif entry.kind == "slider" then
        if type(value) == "number" and value == value and math.abs(value) < math.huge then
            local range = entry.cfg.Range or {0,100}
            local low, high = tonumber(range[1]) or 0, tonumber(range[2]) or 100
            return true, math.clamp(value, low, math.max(low,high))
        end
    elseif entry.kind == "color" then
        if type(value) == "table" and #value == 3 then
            for i = 1,3 do
                if type(value[i]) ~= "number" or value[i] ~= value[i] or value[i] < 0 or value[i] > 255 then return false end
            end
            return true, Color3.fromRGB(value[1],value[2],value[3])
        end
    elseif entry.kind == "dropdown" then
        if type(value) ~= "table" or #value > 256 then return false end
        if entry.cfg.MultipleOptions ~= true and #value > 1 then return false end
        local allowed = {}
        for _, item in ipairs(entry.control.Options or entry.cfg.Options or {}) do allowed[tostring(item)] = true end
        local result, seen = {}, {}
        for _, item in ipairs(value) do
            if type(item) ~= "string" or not allowed[item] then return false end
            if not seen[item] then result[#result+1] = item; seen[item] = true end
        end
        return true, result
    end
    return false
end
shareInput = configTab:Input({
    Title = "Código da config", Placeholder = "Cole aqui o código LOCOPANI-VIS1...",
    Callback = function(value) shareCode = tostring(value or "") end,
})
configTab:Button({Title = "Copiar configurações", Callback = function()
    local values, count = {}, 0
    for id, entry in pairs(shareRegistry()) do
        local value = shareValue(entry)
        if value ~= nil then values[id] = {kind=entry.kind, value=value}; count = count + 1 end
    end
    local ok, payload = pcall(shareHttp.JSONEncode, shareHttp, {version=1, preferences=values})
    if not ok then setConfigStatus("Não foi possível gerar o código."); return end
    local code = "LOCOPANI-VIS1:" .. payload
    shareCode = code
    if shareInput and shareInput.Set then pcall(shareInput.Set, shareInput, code) end
    local clipboard = setclipboard or toclipboard
    if type(clipboard) == "function" and pcall(clipboard, code) then
        setConfigStatus("Config copiada: " .. count .. " preferências visuais.")
    else
        setConfigStatus("Código gerado no campo acima. Selecione e copie manualmente.")
    end
end})
configTab:Button({Title = "Importar configurações", Callback = function()
    if shareBusy then return end
    local raw = tostring(shareInput and shareInput.GetText and shareInput:GetText() or shareCode):match("^%s*(.-)%s*$") or ""
    if #raw > 65536 or raw:sub(1,14) ~= "LOCOPANI-VIS1:" then
        setConfigStatus("Código inválido. Cole um código LOCOPANI-VIS1 completo."); return
    end
    local ok, decoded = pcall(shareHttp.JSONDecode, shareHttp, raw:sub(15))
    if not ok or type(decoded) ~= "table" or decoded.version ~= 1 or type(decoded.preferences) ~= "table" then
        setConfigStatus("Config inválida ou versão incompatível."); return
    end
    local pending, ignored = {}, 0
    local registry = shareRegistry()
    for id, record in pairs(decoded.preferences) do
        local entry = registry[id]
        if entry and type(record) == "table" and record.kind == entry.kind then
            local valid, value = validShareValue(entry, record.value)
            if valid then pending[#pending+1] = {id=id, entry=entry, value=value}
            else ignored=ignored+1 end
        else ignored=ignored+1 end
    end
    if #pending == 0 then setConfigStatus("Nenhuma preferência compatível encontrada."); return end
    -- Apply parameters before enabling effects. Disabled effects first to avoid rebuilds.
    local function priority(item)
        if item.entry.kind == "toggle" then return item.value == false and 0 or 3 end
        if item.id == "locopani_weather_mode" then return 2 end
        if item.id == "locopani_reze_overlay_side" then return .5 end
        return 1
    end
    table.sort(pending,function(a,b)
        local ap,bp=priority(a),priority(b)
        if ap==bp then return a.id<b.id end
        return ap<bp
    end)
    shareBusy=true
    local applied,failed=0,0
    for _, item in ipairs(pending) do
        local entry, value = item.entry, item.value
        local success = pcall(function()
            entry.control:Set(value)
            if type(entry.cfg.Callback)=="function" then
                local actual = entry.kind=="dropdown" and table.clone(entry.control.CurrentOption or {}) or entry.control.CurrentValue
                entry.cfg.Callback(actual)
            end
        end)
        if success then applied=applied+1 else failed=failed+1 end
    end
    shareBusy=false
    setConfigStatus(string.format("Config importada: %d aplicadas, %d ignoradas, %d falhas.",applied,ignored,failed))
end})
configTab:Paragraph({Title="Compartilhamento", Desc="Copia preferências visuais e de interface; não inclui chaves, textos livres nem automações de partida. Não executa código recebido."})
refreshConfigList()
end
local LOCOPANI_BOOTSTRAP_ENV = (type(getgenv) == "function" and getgenv()) or _G
pcall(function()
local I18N = LOCOPANI_BOOTSTRAP_ENV and LOCOPANI_BOOTSTRAP_ENV.LOCOPANI_I18N
if I18N and I18N.EnsureLanguage then I18N.EnsureLanguage() end
end)
local players, replicatedStorage, userInputService, tweenService, httpService, workspaceService,
runService, lighting, teleportService, collectionService, replicatedFirst, soundService, v174,
options, toggles, localPlayer2, currentCamera2, v175, v176, v177, v178, v179, v182, v183,
v184, v185, v186, v187, v188, v189, v190, v191, v192, v193, v194, v195, v196, v197, v198,
v199, v200, v201, v202, scoreEffect, v203, v204, v205, v206, v207, v208, v209, v210, jersey,
v211, ball, v212, v213, v214, v215, v216, v217, v218, v219, v220, v221, v222, v223, v224,
v225, v226, v227, v228, v229, v231, ballService, serve, effects, doMove, stopAllEmotes,
effect, v235, v238, f50, v242, v243, v255, v308, v323, v329, v336, textButton2, textButton3,
textButton4, v395, textButton5, bodyVelocity, f96, textButton6, v418, v440, v451, v495,
LocopaniWindow, v545, v546
do
players = game:GetService("Players")
replicatedStorage = game:GetService("ReplicatedStorage")
userInputService = game:GetService("UserInputService")
tweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
httpService = game:GetService("HttpService")
workspaceService = game:GetService("Workspace")
runService = game:GetService("RunService")
lighting = game:GetService("Lighting")
teleportService = game:GetService("TeleportService")
collectionService = game:GetService("CollectionService")
replicatedFirst = game:GetService("ReplicatedFirst")
soundService = game:GetService("SoundService")
local function f1()
local TypeName = type(getgenv) == "function" and getgenv() or _G
local GetFenv = (function()
local okF, e = pcall(function() return getfenv(1) end)
if okF and type(e) == "table" then return e end
return {}
end)()
local v2 = {}
local function f2(p1)
for index, value in ipairs({ GetFenv, TypeName, _G }) do
local Value = value
local v4, v5 = pcall(function() return Value[p1] end)
if v4 and type(v5) == "function" then
return v5
end
end
return nil
end
local function f3(p2)
local v6, v7 = pcall(function() return GetFenv[p2] or TypeName[p2] end)
if v6 and type(v7) == "table" then
return v7
end
return nil
end
local function f4(p3, p4)
if not p4 then
table.insert(v2, p3)
return
end
pcall(function() TypeName[p3] = p4 end)
pcall(function() GetFenv[p3] = p4 end)
end
local f2_2 = f2("getconnections") or f2("get_signal_cons")
f4("getconnections", f2_2)
local f2_3 = f2("firesignal") or f2("fire_signal")
local v10
if f2_3 and f2_2 and function(p5, ...)
for index2, value2 in ipairs(f2_2(p5)) do
end
end then
local BindableEvent = Instance.new("BindableEvent")
v10 = false
BindableEvent.Event:Connect(function() v10 = true end)
pcall(f2_3, BindableEvent.Event, true)
task.wait(0.1)
BindableEvent:Destroy()
if not v10 then
f2_3 = nil
end
end
local f2_4 = f2("request") or f2("http_request")
if not f2_4 then
local f3_2 = f3("syn")
f2_4 = f3_2 and f3_2.request
end
if not f2_4 then
local f3_2 = f3("http")
f2_4 = f3_2 and f3_2.request
end
if not f2_4 then
local f3_2 = f3("fluxus")
f2_4 = f3_2 and f3_2.request
end
f4("httpGet", function(p6)
local v11, v12 = pcall(function() return game:HttpGet(p6) end)
if v11 and type(v12) == "string" and #v12 > 0 then
return v12
elseif f2_4 then
local v13, v14 = pcall(f2_4, { Url = p6, Method = "GET" })
if v13 and type(v14) == "table" and type(v14.Body) == "string" then
return v14.Body
end
error("Locopani: no working HTTP method for " .. tostring(p6), 0)
return
else
error("Locopani: no working HTTP method for " .. tostring(p6), 0)
return
end
end)
local f2_5 = f2("gethui") or f2("get_hidden_gui")
local f2_6 = f2("protect_gui")
if not f2_6 then
local f3_3 = f3("syn")
f2_6 = f3_3 and f3_3.protect_gui
end
f4("hidegui", function(p7)
if f2_6 then
pcall(f2_6, p7)
end
if f2_5 then
local v16, v17 = pcall(f2_5)
if v16 and typeof(v17) == "Instance" then
p7.Parent = v17
return
end
end
local v18, v19 = pcall(game.GetService, game, "CoreGui")
if v18 and v19 then
if pcall(function() p7.Parent = v19 end) then
return
end
p7.Parent = players.LocalPlayer:WaitForChild("PlayerGui")
return
end
p7.Parent = players.LocalPlayer:WaitForChild("PlayerGui")
end)
if #v2 > 0 then
warn("Locopani: this executor has no " .. table.concat(v2, ", ")
.. " - features that need them stay off")
end
end
f1()
local TypeName_2 = type(getgenv) == "function" and getgenv() or _G
local RawValue = rawget(TypeName_2, "LOCOPANI_SESSION")
or rawget(TypeName_2, "Locopani_Season")
or rawget(TypeName_2, "Locopani_SESSION")
local TypeName_3 = type(RawValue) == "table"
and (RawValue.vault or RawValue.TypeName_3) or nil
if type(RawValue) == "table" and type(RawValue.unload) == "function" then
pcall(RawValue.unload)
end
local v20 = getrawmetatable and getrawmetatable(game)
local v21 = v20 and rawget(v20, "__namecall")
local v22 = {}
v22.TypeName_3 = TypeName_3
v22.active = true
function v22.unload()
v22.active = false
if type(v22.restoreLocalSky) == "function" then pcall(v22.restoreLocalSky) end
if type(v22.destroyLocalWeather) == "function" then pcall(v22.destroyLocalWeather) end
if type(v22.destroyCustomMaps) == "function" then pcall(v22.destroyCustomMaps) end
if type(v22.destroyEnderDragon) == "function" then pcall(v22.destroyEnderDragon) end
if type(v22.destroyCharacterAura) == "function" then pcall(v22.destroyCharacterAura) end
if type(v22.destroyAnimeCompanion) == "function" then pcall(v22.destroyAnimeCompanion) end
if type(v22.destroyRezeReactions) == "function" then pcall(v22.destroyRezeReactions) end
if type(v22.destroyScoreColor) == "function" then pcall(v22.destroyScoreColor) end
if type(v22.destroyLocalSounds) == "function" then pcall(v22.destroyLocalSounds) end
if v22.effectProtections then
v22.effectProtections.pull = false
v22.effectProtections.slow = false
pcall(function() v22.effectProtections:refresh() end)
end
if type(v451) == "table" then
v451.controlEnabled = false
v451.refreshToken = nil
end
local savedInventory = v22.vault or v22.TypeName_3
if savedInventory and savedInventory.inventory then
pcall(function()
local Module = require(replicatedStorage.Packages.Knit).GetController("InventoryController")
if Module and Module.Inventory then
if type(v451) == "table" and type(v451.writeInventory) == "function" then
v451.writeInventory(Module, savedInventory.inventory)
else
Module.Inventory:set(savedInventory.inventory)
end
end
end)
end
if v22.ui and v22.ui.Unload then
pcall(function() v22.ui:Unload() end)
end
for index3, value3 in ipairs(v22.links or {}) do
local Value3 = value3
pcall(function() Value3:Disconnect() end)
end
pcall(function()
local v24 = {}
for index4, value4 in ipairs(v22.tags or {}) do
v24[value4] = true
end
if not next(v24) then
return
else
local v25 = {}
if type(gethui) == "function" then
local v26, v27 = pcall(gethui)
if v26 and v27 then
table.insert(v25, v27)
end
end
local Game = game
table.insert(v25, Game:GetService("CoreGui"))
if workspace.CurrentCamera then
table.insert(v25, workspace.CurrentCamera)
end
if players.LocalPlayer then
local PlayerGui = players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
if PlayerGui then
table.insert(v25, PlayerGui)
end
end
for index5, value5 in ipairs(v25) do
end
for index6, value6 in ipairs(workspace:GetChildren()) do
if value6:IsA("Model") and value6.Name:match("^CLIENT_BALL_%d+$") then
for index7, value7 in ipairs(value6:GetChildren()) do
if v24[value7.Name] then
value7:Destroy()
end
end
end
end
for index8, value8 in ipairs(players:GetPlayers()) do
if value8.Character then
for index9, value9 in ipairs(value8.Character:GetChildren()) do
if v24[value9.Name] then
value9:Destroy()
end
end
end
end
return
end
end)
if v20 and v21 then
pcall(setreadonly, v20, false)
v20.__namecall = v21
pcall(setreadonly, v20, true)
end
end
v22.links = {}
v22.tags = {}
TypeName_2.LOCOPANI_SESSION = v22
TypeName_2.Locopani_Season = v22
local function f5()
local LocalPlayer = players.LocalPlayer
local v29 = {
Accent = Color3.fromRGB(245, 245, 247),
AccentSoft = Color3.fromRGB(42, 42, 46),
Shell = Color3.fromRGB(8, 8, 9),
ShellTop = Color3.fromRGB(24, 24, 26),
Panel = Color3.fromRGB(15, 15, 17),
Raised = Color3.fromRGB(30, 30, 33),
Sunken = Color3.fromRGB(5, 5, 6),
Line = Color3.fromRGB(72, 72, 77),
LineSoft = Color3.fromRGB(38, 38, 42),
Text = Color3.fromRGB(250, 250, 252),
SubText = Color3.fromRGB(184, 184, 190),
Faint = Color3.fromRGB(132, 132, 140),
}
local UDim_2 = UDim.new(1, 0)
local TweenInfo_2 = TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local v30 = {
Options = {},
Toggles = {},
Theme = v29,
CornerRadius = 12,
ForceCheckbox = false,
ShowToggleFrameInKeybinds = true,
NotifySide = "Right",
Unloaded = false,
ToggleKeybind = nil,
DefaultToggleKey = "RightShift",
}
local v31 = {}
local v32 = {}
local v33 = {}
local v34 = {}
local v35 = "Locopani"
local function f6(p8, p9, p10)
local Instance_2 = Instance.new(p8)
for key, value10 in pairs(p9) do
Instance_2[key] = value10
end
if p10 then
Instance_2.Parent = p10
end
return Instance_2
end
local function f7(p11, cornerRadius, p12)
local f6_2 = f6("UICorner", { CornerRadius = cornerRadius }, p11)
if p12 then
table.insert(v32, f6_2)
end
return f6_2
end
local function f8(p13, p14, p15, p16)
return f6("UIStroke", {
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
LineJoinMode = Enum.LineJoinMode.Round,
Color = p14 or v29.Line,
Thickness = p15 or 1,
Transparency = p16 or 0,
}, p13)
end
local function f9(p17, p18, p19, p20, p21)
return f6("UIPadding", {
PaddingLeft = UDim.new(0, p18 or 0),
PaddingRight = UDim.new(0, p19 or 0),
PaddingTop = UDim.new(0, p20 or 0),
PaddingBottom = UDim.new(0, p21 or 0),
}, p17)
end
local function f10(p22, p23, p24)
return f6("UIListLayout", {
FillDirection = p24 or Enum.FillDirection.Vertical,
SortOrder = Enum.SortOrder.LayoutOrder,
Padding = UDim.new(0, p23 or 0),
}, p22)
end
local function f11(p25, p26, p27)
local New = tweenService:Create(p25, p27 and TweenInfo.new(
p27, Enum.EasingStyle.Quart, Enum.EasingDirection.Out
) or TweenInfo_2, p26)
New:Play()
return New
end
local function f12(p28, p29)
local Connection = p28:Connect(p29)
table.insert(v31, Connection)
return Connection
end
local function f13()
return string.char(
math.random(97, 122), math.random(97, 122), math.random(97, 122), math.random(97, 122)
) .. tostring(math.random(100000, 999999))
end
local f6_3 = f6("ScreenGui", {
Name = f13(),
ResetOnSpawn = false,
IgnoreGuiInset = true,
AutoLocalize = false,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
DisplayOrder = 9999,
})
local v38 = false
if type(hidegui) == "function" then
v38 = pcall(hidegui, f6_3)
end
if not v38 or not f6_3.Parent then
f6_3.Parent = LocalPlayer:WaitForChild("PlayerGui")
end
pcall(function() userInputService.MouseIconEnabled = true end)
local f6_4 = f6("Frame", {
BackgroundColor3 = v29.Raised,
BorderSizePixel = 0,
AutomaticSize = Enum.AutomaticSize.XY,
Size = UDim2.fromOffset(0, 0),
Visible = false,
ZIndex = 190,
}, f6_3)
f7(f6_4, UDim.new(0, 8))
f8(f6_4, v29.Line, 1)
f9(f6_4, 10, 10, 7, 7)
local f6_5 = f6("TextLabel", {
BackgroundTransparency = 1,
AutomaticSize = Enum.AutomaticSize.XY,
Font = Enum.Font.GothamMedium,
TextSize = 12,
TextColor3 = v29.Text,
TextXAlignment = Enum.TextXAlignment.Left,
Text = "",
ZIndex = 191,
}, f6_4)
local f6_6 = f6("Frame", {
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, -18, 0, 18),
Size = UDim2.fromOffset(280, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
ZIndex = 180,
}, f6_3)
f10(f6_6, 8)
local f6_7 = f6("Frame", {
Position = UDim2.fromOffset(24, 120),
Size = UDim2.fromOffset(190, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundColor3 = v29.Panel,
BorderSizePixel = 0,
Visible = false,
ZIndex = 60,
}, f6_3)
f7(f6_7, UDim.new(0, v30.CornerRadius), true)
f8(f6_7, v29.LineSoft, 1)
f9(f6_7, 12, 12, 10, 12)
f10(f6_7, 6)
f6("TextLabel", {
Size = UDim2.new(1, 0, 0, 16),
BackgroundTransparency = 1,
Font = Enum.Font.GothamBold,
TextSize = 12,
TextColor3 = v29.Text,
TextXAlignment = Enum.TextXAlignment.Left,
Text = "Keybinds",
LayoutOrder = 0,
ZIndex = 61,
}, f6_7)
local f6_8 = f6("Frame", {
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
LayoutOrder = 1,
ZIndex = 61,
}, f6_7)
f10(f6_8, 4)
v30.KeybindFrame = f6_7
v30.Root = f6_3
local function f14()
return userInputService:GetMouseLocation() + Vector2.new(0, GuiService:GetGuiInset().Y)
end
local function f15(p30, p31)
if not p31 or p31 == "" then
return
end
f12(p30.MouseEnter, function()
f6_5.Text = p31
local f14_2 = f14()
f6_4.Position = UDim2.fromOffset(f14_2.X + 16, f14_2.Y + 18)
f6_4.Visible = true
end)
f12(p30.MouseMoved, function()
if f6_4.Visible then
local f14_3 = f14()
f6_4.Position = UDim2.fromOffset(f14_3.X + 16, f14_3.Y + 18)
end
end)
f12(p30.MouseLeave, function() f6_4.Visible = false end)
end
function v30:Notify(p32, p33)
local P33 = p33
local P32 = p32
if type(p32) == "table" then
P32 = p32.Description or p32.Title or p32.Text or ""
P33 = P33 or p32.Time
end
local f6_9 = f6("Frame", {
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundColor3 = v29.Raised,
BorderSizePixel = 0,
BackgroundTransparency = 1,
ZIndex = 181,
}, f6_6)
f7(f6_9, UDim.new(0, 10))
local f8_2 = f8(f6_9, v29.Line, 1, 1)
f9(f6_9, 12, 12, 10, 10)
local f6_10 = f6("TextLabel", {
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Font = Enum.Font.GothamMedium,
TextSize = 12,
TextColor3 = v29.Text,
TextTransparency = 1,
TextXAlignment = Enum.TextXAlignment.Left,
TextWrapped = true,
Text = tostring(P32),
ZIndex = 182,
}, f6_9)
f11(f6_9, { BackgroundTransparency = 0 })
f11(f8_2, { Transparency = 0 })
f11(f6_10, { TextTransparency = 0 })
task.delay(P33 or 4, function()
if not f6_9.Parent then
return
end
f11(f6_9, { BackgroundTransparency = 1 })
f11(f8_2, { Transparency = 1 })
f11(f6_10, { TextTransparency = 1 })
task.wait(0.24)
f6_9:Destroy()
end)
end
function v30:SetNotifySide(p34)
v30.NotifySide = p34
if p34 == "Left" then
f6_6.AnchorPoint = Vector2.new(0, 0)
f6_6.Position = UDim2.new(0, 18, 0, 18)
else
f6_6.AnchorPoint = Vector2.new(1, 0)
f6_6.Position = UDim2.new(1, -18, 0, 18)
end
end
local function f16()
for index10, value11 in ipairs(f6_8:GetChildren()) do
if value11:IsA("Frame") then
value11:Destroy()
end
end
local count = 0
for index11, value12 in ipairs(v33) do
if not value12.NoUI and value12.Value and value12.Value ~= "" then
count = count + 1
local f6_11 = f6("Frame", {
Size = UDim2.new(1, 0, 0, 20),
BackgroundTransparency = 1,
LayoutOrder = count,
ZIndex = 62,
}, f6_8)
f6("TextLabel", {
Size = UDim2.new(1, -54, 1, 0),
BackgroundTransparency = 1,
Font = Enum.Font.GothamMedium,
TextSize = 11,
TextColor3 = v29.SubText,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
Text = value12.Label,
ZIndex = 62,
}, f6_11)
local f6_12 = f6("Frame", {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, 0, 0.5, 0),
Size = UDim2.fromOffset(52, 18),
BackgroundColor3 = v29.Sunken,
BorderSizePixel = 0,
ZIndex = 62,
}, f6_11)
f7(f6_12, UDim_2)
f8(f6_12, v29.Line, 1)
f6("TextLabel", {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Font = Enum.Font.GothamBold,
TextSize = 10,
TextColor3 = v29.Accent,
TextTruncate = Enum.TextTruncate.AtEnd,
Text = value12.Value,
ZIndex = 63,
}, f6_12)
end
end
end
local function f17(p35, p36)
local v52 = false
local position, position2
f12(p35.InputBegan, function(p37)
if p37.UserInputType == Enum.UserInputType.MouseButton1
or p37.UserInputType == Enum.UserInputType.Touch then
v52 = true
position = p37.Position
position2 = p36.Position
end
end)
f12(p35.InputEnded, function(p38)
if p38.UserInputType == Enum.UserInputType.MouseButton1
or p38.UserInputType == Enum.UserInputType.Touch then
v52 = false
end
end)
f12(userInputService.InputChanged, function(p39)
if not v52 then
return
end
if p39.UserInputType == Enum.UserInputType.MouseMovement
or p39.UserInputType == Enum.UserInputType.Touch then
local v53 = p39.Position - position
p36.Position = UDim2.new(
position2.X.Scale, position2.X.Offset + v53.X, position2.Y.Scale,
position2.Y.Offset + v53.Y
)
end
end)
end
f17(f6_7, f6_7)
local function f18(p40)
local v54 = { Holder = p40, Order = 0 }
local function f19(p41, p42)
v54.Order = v54.Order + 1
local f6_13 = f6("Frame", {
Size = UDim2.new(1, 0, 0, p41 or 0),
BackgroundTransparency = 1,
LayoutOrder = v54.Order,
}, p40)
if p42 then
f6_13.AutomaticSize = Enum.AutomaticSize.Y
end
return f6_13
end
local function f20(p43, text)
return f6("TextLabel", {
Size = UDim2.new(1, 0, 0, 15),
BackgroundTransparency = 1,
Font = Enum.Font.GothamMedium,
TextSize = 12,
TextColor3 = v29.SubText,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
Text = text,
LayoutOrder = 0,
}, p43)
end
function v54:AddToggle(p44, p45)
local P45 = p45
P45 = P45 or {}
local f19_2 = f19(30)
local f6_14 = f6("TextLabel", {
Size = UDim2.new(1, -54, 1, 0),
BackgroundTransparency = 1,
Font = Enum.Font.GothamMedium,
TextSize = 12,
TextColor3 = v29.SubText,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
Text = P45.Text or p44,
}, f19_2)
local ForceCheckbox = v30.ForceCheckbox
local f6_15 = f6("Frame", {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, 0, 0.5, 0),
Size = ForceCheckbox and UDim2.fromOffset(21, 21) or UDim2.fromOffset(42, 22),
BackgroundColor3 = v29.Sunken,
BorderSizePixel = 0,
}, f19_2)
f7(f6_15, ForceCheckbox and UDim.new(0, 6) or UDim_2)
local f8_3 = f8(f6_15, v29.Line, 1)
local f6_16 = f6("Frame", {
Position = ForceCheckbox and UDim2.fromOffset(5, 5) or UDim2.fromOffset(3, 3),
Size = ForceCheckbox and UDim2.fromOffset(11, 11) or UDim2.fromOffset(16, 16),
BackgroundColor3 = v29.Faint,
BorderSizePixel = 0,
}, f6_15)
f7(f6_16, ForceCheckbox and UDim.new(0, 3) or UDim_2)
if not ForceCheckbox then
f8(f6_16, v29.Line, 1)
end
local f6_17 = f6("TextButton", {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Text = "",
AutoButtonColor = false,
}, f19_2)
f15(f6_17, P45.Tooltip)
local v63 = {
Value = false,
Type = "Toggle",
Index = p44,
Callbacks = {},
}
local function f21()
if v63.Value then
f11(f6_15, { BackgroundColor3 = v29.AccentSoft })
f11(f8_3, { Color = v29.Accent })
f11(f6_16, { BackgroundColor3 = v29.Text })
f11(f6_14, { TextColor3 = v29.Text })
if not ForceCheckbox then
f11(f6_16, { Position = UDim2.fromOffset(23, 3) })
end
else
f11(f6_15, { BackgroundColor3 = v29.Sunken })
f11(f8_3, { Color = v29.Line })
f11(f6_16, { BackgroundColor3 = v29.Faint })
f11(f6_14, { TextColor3 = v29.SubText })
if not ForceCheckbox then
f11(f6_16, { Position = UDim2.fromOffset(3, 3) })
end
end
end
function v63:SetValue(p46, p47)
v63.Value = p46 and true or false
f21()
if p47 then
return
end
if P45.Callback then
task.spawn(P45.Callback, v63.Value)
end
for index12, value13 in ipairs(v63.Callbacks) do
task.spawn(value13, v63.Value)
end
end
function v63.OnChanged(p48, p49)
table.insert(v63.Callbacks, p49)
task.spawn(p49, v63.Value)
return v63
end
f12(f6_17.MouseButton1Click, function() v63:SetValue(not v63.Value) end)
v63:SetValue(P45.Default and true or false, true)
if P45.Default then
if P45.Callback then
task.spawn(P45.Callback, true)
end
end
v30.Toggles[p44] = v63
return v63
end
function v54:AddSlider(p50, p51)
local P51 = p51
P51 = P51 or {}
local f19_3 = f19(44)
f15(f19_3, P51.Tooltip)
f6("TextLabel", {
Size = UDim2.new(1, -70, 0, 16),
BackgroundTransparency = 1,
Font = Enum.Font.GothamMedium,
TextSize = 12,
TextColor3 = v29.SubText,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
Text = P51.Text or p50,
}, f19_3)
local f6_18 = f6("TextLabel", {
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, 0, 0, 0),
Size = UDim2.fromOffset(70, 16),
BackgroundTransparency = 1,
Font = Enum.Font.GothamBold,
TextSize = 12,
TextColor3 = v29.Accent,
TextXAlignment = Enum.TextXAlignment.Right,
Text = "0",
}, f19_3)
local f6_19 = f6("Frame", {
Position = UDim2.new(0, 0, 0, 26),
Size = UDim2.new(1, 0, 0, 10),
BackgroundColor3 = v29.Sunken,
BorderSizePixel = 0,
}, f19_3)
f7(f6_19, UDim_2)
f8(f6_19, v29.Line, 1)
local f6_20 = f6("Frame", {
Size = UDim2.new(0, 0, 1, 0),
BackgroundColor3 = v29.Accent,
BorderSizePixel = 0,
}, f6_19)
f7(f6_20, UDim_2)
local f6_21 = f6("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0, 0, 0.5, 0),
Size = UDim2.fromOffset(14, 14),
BackgroundColor3 = v29.Text,
BorderSizePixel = 0,
ZIndex = 3,
}, f6_19)
f7(f6_21, UDim_2)
f8(f6_21, v29.Accent, 1)
local min = P51.Min or 0
local max = P51.Max or 100
local v70 = 10 ^ (P51.Rounding or 0)
local v71 = {
Value = P51.Default or min,
Type = "Slider",
Index = p50,
Min = min,
Max = max,
Callbacks = {},
}
local function f22()
local v72 = max - min
local Clamp = v72 > 0 and math.clamp((v71.Value - min) / v72, 0, 1) or 0
f6_20.Size = UDim2.new(Clamp, 0, 1, 0)
f6_21.Position = UDim2.new(Clamp, 0, 0.5, 0)
f6_18.Text = tostring(v71.Value) .. (P51.Suffix or "")
end
function v71:SetValue(p52, p53)
local ToNumber = tonumber(p52) or min
local MathClamp = math.clamp(ToNumber, min, max)
local MathFloor = math.floor(MathClamp * v70 + 0.5) / v70
v71.Value = MathFloor
f22()
if p53 then
return
end
if P51.Callback then
task.spawn(P51.Callback, MathFloor)
end
for index13, value14 in ipairs(v71.Callbacks) do
task.spawn(value14, MathFloor)
end
end
function v71.OnChanged(p54, p55)
table.insert(v71.Callbacks, p55)
task.spawn(p55, v71.Value)
return v71
end
local function f23(p56)
local X = f6_19.AbsoluteSize.X
if X <= 0 then
return
end
v71:SetValue(min + (max - min) * math.clamp((p56 - f6_19.AbsolutePosition.X) / X, 0, 1))
end
local v77 = false
f12(f6_19.InputBegan, function(p57)
if p57.UserInputType == Enum.UserInputType.MouseButton1
or p57.UserInputType == Enum.UserInputType.Touch then
v77 = true
f11(f6_21, { Size = UDim2.fromOffset(18, 18) })
f23(p57.Position.X)
end
end)
f12(userInputService.InputEnded, function(p58)
if p58.UserInputType == Enum.UserInputType.MouseButton1
or p58.UserInputType == Enum.UserInputType.Touch then
if v77 then
v77 = false
f11(f6_21, { Size = UDim2.fromOffset(14, 14) })
end
end
end)
f12(userInputService.InputChanged, function(p59)
if v77
and (p59.UserInputType == Enum.UserInputType.MouseMovement
or p59.UserInputType == Enum.UserInputType.Touch) then
f23(p59.Position.X)
end
end)
v71:SetValue(P51.Default or min, true)
if P51.Default ~= nil and P51.Callback then
task.spawn(P51.Callback, v71.Value)
end
v30.Options[p50] = v71
return v71
end
function v54:AddDropdown(p60, p61)
local P61 = p61
P61 = P61 or {}
local f19_4 = f19(0, true)
f10(f19_4, 6)
f15(f19_4, P61.Tooltip)
f20(f19_4, P61.Text or p60)
local f6_22 = f6("TextButton", {
Size = UDim2.new(1, 0, 0, 30),
BackgroundColor3 = v29.Sunken,
BorderSizePixel = 0,
Font = Enum.Font.GothamMedium,
TextSize = 12,
TextColor3 = v29.Text,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
Text = "",
AutoButtonColor = false,
LayoutOrder = 1,
}, f19_4)
f7(f6_22, UDim_2)
local f8_4 = f8(f6_22, v29.Line, 1)
f9(f6_22, 14, 30, 0, 0)
local f6_23 = f6("TextLabel", {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -12, 0.5, 0),
Size = UDim2.fromOffset(12, 12),
BackgroundTransparency = 1,
Font = Enum.Font.GothamBold,
TextSize = 12,
TextColor3 = v29.Faint,
Text = ">",
Rotation = 90,
}, f6_22)
local f6_24 = f6("Frame", {
Size = UDim2.new(1, 0, 0, 0),
BackgroundColor3 = v29.Sunken,
BorderSizePixel = 0,
Visible = false,
LayoutOrder = 2,
ClipsDescendants = true,
}, f19_4)
f7(f6_24, UDim.new(0, 10))
f8(f6_24, v29.Line, 1)
local f6_25 = f6("ScrollingFrame", {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
BorderSizePixel = 0,
CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollBarThickness = 2,
ScrollBarImageColor3 = v29.Line,
ScrollingDirection = Enum.ScrollingDirection.Y,
}, f6_24)
f10(f6_25, 3)
f9(f6_25, 5, 7, 5, 5)
local v85 = {
Value = nil,
Type = "Dropdown",
Index = p60,
Values = P61.Values or {},
Callbacks = {},
Open = false,
}
local v86 = {}
local function f24()
if P61.Multi then
local selectedLabels = {}
for _, item in ipairs(v85.Values) do
if type(v85.Value) == "table" and v85.Value[item] then
table.insert(selectedLabels, tostring(item))
end
end
f6_22.Text = #selectedLabels > 0 and table.concat(selectedLabels, ", ") or "Nenhum selecionado"
else
f6_22.Text = tostring(v85.Value or "--")
end
for key2, value15 in pairs(v86) do
local isSelected
if P61.Multi then
isSelected = type(v85.Value) == "table" and v85.Value[key2] == true
else
isSelected = key2 == v85.Value
end
if isSelected then
f11(value15.Frame, { BackgroundColor3 = v29.AccentSoft })
f11(value15.Edge, { Transparency = 0, Color = v29.Accent })
f11(value15.Label, { TextColor3 = v29.Text })
else
f11(value15.Frame, { BackgroundColor3 = v29.Raised })
f11(value15.Edge, { Transparency = 1, Color = v29.Line })
f11(value15.Label, { TextColor3 = v29.SubText })
end
end
end
function v85:SetValue(p62, p63)
if P61.Multi then
v85.Value = type(p62) == "table" and p62 or {}
else
v85.Value = p62
end
f24()
if p63 then
return
end
if P61.Callback then
task.spawn(P61.Callback, p62)
end
for index14, value16 in ipairs(v85.Callbacks) do
task.spawn(value16, p62)
end
end
function v85.OnChanged(p64, p65)
table.insert(v85.Callbacks, p65)
task.spawn(p65, v85.Value)
return v85
end
local function f25()
v85.Open = false
f6_24.Visible = false
f6_24.Size = UDim2.new(1, 0, 0, 0)
f11(f6_23, { Rotation = 90 })
f11(f8_4, { Color = v29.Line })
end
function v85:SetValues(p66)
v85.Values = p66 or {}
v86 = {}
for index15, value17 in ipairs(f6_25:GetChildren()) do
if value17:IsA("TextButton") then
value17:Destroy()
end
end
for index16, value18 in ipairs(v85.Values) do
local Value18 = value18
local f6_26 = f6("TextButton", {
Size = UDim2.new(1, 0, 0, 26),
BackgroundColor3 = v29.Raised,
BorderSizePixel = 0,
Font = Enum.Font.GothamMedium,
TextSize = 12,
TextColor3 = v29.SubText,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
Text = "",
AutoButtonColor = false,
LayoutOrder = index16,
}, f6_25)
f7(f6_26, UDim_2)
local f8_5 = f8(f6_26, v29.Line, 1, 1)
local UDim2_2 = UDim2.new(1, -24, 1, 0)
local UDim2_3 = UDim2.fromOffset(12, 0)
local ToString = tostring(Value18)
v86[Value18] = {
Frame = f6_26,
Edge = f8_5,
Label = f6("TextLabel", {
Size = UDim2_2,
Position = UDim2_3,
BackgroundTransparency = 1,
Font = Enum.Font.GothamMedium,
TextSize = 12,
TextColor3 = v29.SubText,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
Text = ToString,
}, f6_26),
}
f12(f6_26.MouseButton1Click, function()
if P61.Multi then
local selected = {}
if type(v85.Value) == "table" then
for selectedName, enabled in pairs(v85.Value) do
if enabled then selected[selectedName] = true end
end
end
selected[Value18] = not selected[Value18] or nil
v85:SetValue(selected)
else
v85:SetValue(Value18)
f25()
end
end)
end
f24()
end
f12(f6_22.MouseButton1Click, function()
v85.Open = not v85.Open
if v85.Open then
local MathClamp_2 = math.clamp(#v85.Values * 29 + 10, 36, 168)
f6_24.Visible = true
f6_24.Size = UDim2.new(1, 0, 0, 0)
f11(f6_24, { Size = UDim2.new(1, 0, 0, MathClamp_2) })
f11(f6_23, { Rotation = 270 })
f11(f8_4, { Color = v29.Accent })
else
f25()
end
end)
v85:SetValues(P61.Values or {})
v85:SetValue(P61.Default, true)
if P61.Default ~= nil and P61.Callback then
task.spawn(P61.Callback, P61.Default)
end
v30.Options[p60] = v85
return v85
end
function v54:AddInput(p67, p68)
local P68 = p68
P68 = P68 or {}
local f19_5 = f19(0, true)
f10(f19_5, 6)
f15(f19_5, P68.Tooltip)
f20(f19_5, P68.Text or p67)
local UDim2_4 = UDim2.new(1, 0, 0, 30)
local f6_27 = f6("TextBox", {
Size = UDim2_4,
BackgroundColor3 = v29.Sunken,
BorderSizePixel = 0,
Font = Enum.Font.GothamMedium,
TextSize = 12,
TextColor3 = v29.Text,
PlaceholderColor3 = v29.Faint,
PlaceholderText = P68.Placeholder or "",
TextXAlignment = Enum.TextXAlignment.Left,
ClearTextOnFocus = false,
Text = P68.Default or "",
LayoutOrder = 1,
}, f19_5)
f7(f6_27, UDim_2)
local f8_6 = f8(f6_27, v29.Line, 1)
f9(f6_27, 14, 14, 0, 0)
local v94 = {
Value = P68.Default or "",
Type = "Input",
Index = p67,
Callbacks = {},
}
local function f26(p69)
v94.Value = p69
if P68.Callback then
task.spawn(P68.Callback, p69)
end
for index17, value19 in ipairs(v94.Callbacks) do
task.spawn(value19, p69)
end
end
function v94:SetValue(p70, p71)
local ToString_2 = tostring(p70 or "")
f6_27.Text = ToString_2
if p71 then
v94.Value = ToString_2
return
end
f26(ToString_2)
end
function v94.OnChanged(p72, p73)
table.insert(v94.Callbacks, p73)
task.spawn(p73, v94.Value)
return v94
end
f12(f6_27.Focused, function() f11(f8_6, { Color = v29.Accent }) end)
f12(f6_27.FocusLost, function()
f11(f8_6, { Color = v29.Line })
local Text = f6_27.Text
if P68.Numeric and Text ~= "" and not tonumber(Text) then
f6_27.Text = v94.Value
return
end
f26(Text)
end)
if not P68.Finished then
f12(f6_27:GetPropertyChangedSignal("Text"), function()
if f6_27:IsFocused() then
local Text_2 = f6_27.Text
if P68.Numeric and Text_2 ~= "" and not tonumber(Text_2) then
return
end
f26(Text_2)
return
end
end)
end
v30.Options[p67] = v94
return v94
end
function v54:AddTextBox(p74, p75)
local P75 = p75
P75 = P75 or {}
local f19_6 = f19(0, true)
f10(f19_6, 6)
f15(f19_6, P75.Tooltip)
f20(f19_6, P75.Text or p74)
local f6_28 = f6("Frame", {
Size = UDim2.new(1, 0, 0, P75.Height or 140),
BackgroundColor3 = v29.Sunken,
BorderSizePixel = 0,
LayoutOrder = 1,
}, f19_6)
f7(f6_28, UDim.new(0, 10))
local f8_7 = f8(f6_28, v29.Line, 1)
local f6_29 = f6("TextBox", {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Font = Enum.Font.Code,
TextSize = 12,
TextColor3 = v29.Text,
PlaceholderColor3 = v29.Faint,
PlaceholderText = P75.Placeholder or "",
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Top,
ClearTextOnFocus = false,
MultiLine = true,
TextWrapped = false,
Text = P75.Default or "",
}, f6_28)
f9(f6_29, 12, 12, 10, 10)
local v101 = {
Value = P75.Default or "",
Type = "TextBox",
Index = p74,
Callbacks = {},
}
local function f27(p76)
v101.Value = p76
if P75.Callback then
task.spawn(P75.Callback, p76)
end
for index18, value20 in ipairs(v101.Callbacks) do
task.spawn(value20, p76)
end
end
function v101:SetValue(p77, p78)
local ToString_3 = tostring(p77 or "")
f6_29.Text = ToString_3
if p78 then
v101.Value = ToString_3
return
end
f27(ToString_3)
end
function v101:GetValue()
return f6_29.Text
end
function v101.OnChanged(p79, p80)
table.insert(v101.Callbacks, p80)
return v101
end
f12(f6_29.Focused, function() f11(f8_7, { Color = v29.Accent }) end)
f12(f6_29.FocusLost, function() f11(f8_7, { Color = v29.Line }) end)
if not P75.Finished then
f12(f6_29:GetPropertyChangedSignal("Text"), function()
if f6_29:IsFocused() then
f27(f6_29.Text)
end
end)
end
v30.Options[p74] = v101
return v101
end
function v54:AddButton(p81, p82)
local text5, func
if type(p81) == "table" then
text5 = p81.Text
func = p81.Func or p81.Callback
else
func = p82
text5 = p81
end
local f19_7 = f19(32)
local f6_30 = f6("TextButton", {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = v29.Raised,
BorderSizePixel = 0,
Font = Enum.Font.GothamBold,
TextSize = 12,
TextColor3 = v29.Text,
Text = text5 or "Button",
AutoButtonColor = false,
}, f19_7)
f7(f6_30, UDim_2)
local f8_8 = f8(f6_30, v29.Line, 1)
f12(f6_30.MouseEnter, function()
f11(f6_30, { BackgroundColor3 = v29.AccentSoft })
f11(f8_8, { Color = v29.Accent })
end)
f12(f6_30.MouseLeave, function()
f11(f6_30, { BackgroundColor3 = v29.Raised })
f11(f8_8, { Color = v29.Line })
end)
f12(f6_30.MouseButton1Click, function()
f11(f6_30, { BackgroundColor3 = v29.Accent }, 0.08)
task.delay(0.1, function() f11(f6_30, { BackgroundColor3 = v29.Raised }) end)
if func then
task.spawn(func)
end
end)
local v106 = { Instance = f6_30 }
function v106:SetText(text6)
f6_30.Text = text6
end
return v106
end
function v54:AddDivider()
local f19_8 = f19(9)
local f6_31 = f6("Frame", {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 0, 0.5, 0),
Size = UDim2.new(1, 0, 0, 1),
BackgroundColor3 = v29.LineSoft,
BorderSizePixel = 0,
}, f19_8)
f7(f6_31, UDim_2)
return { Instance = f6_31 }
end
function v54:AddLabel(p83, p84)
local f19_9 = f19(0, true)
local f6_32 = f6("TextLabel", {
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Font = Enum.Font.GothamMedium,
TextSize = 12,
TextColor3 = v29.SubText,
TextXAlignment = Enum.TextXAlignment.Left,
TextWrapped = p84 and true or false,
Text = p83 or "",
}, f19_9)
local v111 = { Instance = f6_32 }
function v111:SetText(text7)
f6_32.Text = text7
return v111
end
function v111:AddKeyPicker(p85, p86)
local P86 = p86
P86 = P86 or {}
f6_32.Size = UDim2.new(1, -66, 0, 0)
local f6_33 = f6("TextButton", {
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, 0, 0, 0),
Size = UDim2.fromOffset(62, 22),
BackgroundColor3 = v29.Sunken,
BorderSizePixel = 0,
Font = Enum.Font.GothamBold,
TextSize = 11,
TextColor3 = v29.Accent,
TextTruncate = Enum.TextTruncate.AtEnd,
Text = "",
AutoButtonColor = false,
}, f19_9)
f7(f6_33, UDim_2)
local f8_9 = f8(f6_33, v29.Line, 1)
local v115 = {
Value = P86.Default or "",
Mode = P86.Mode or "Toggle",
Type = "KeyPicker",
Index = p85,
Label = P86.Text or p83 or p85,
NoUI = P86.NoUI and true or false,
Active = false,
Callbacks = {},
Listening = false,
}
local function f28()
f6_33.Text = v115.Listening and "..." or v115.Value ~= "" and v115.Value or "None"
f11(f8_9, { Color = v115.Listening and v29.Accent or v29.Line })
end
function v115:SetValue(p87, p88)
local P87 = p87
if type(P87) == "table" then
v115.Mode = P87[2] or v115.Mode
P87 = P87[1]
end
v115.Value = tostring(P87 or "")
f28()
f16()
if not p88 then
for index19, value21 in ipairs(v115.Callbacks) do
task.spawn(value21, v115.Value)
end
end
end
function v115.OnChanged(p89, p90)
table.insert(v115.Callbacks, p90)
return v115
end
function v115:GetState()
return v115.Active
end
f12(f6_33.MouseButton1Click, function()
v115.Listening = true
f28()
end)
f12(userInputService.InputBegan, function(p91, p92)
if v115.Listening then
if p91.UserInputType == Enum.UserInputType.Keyboard then
v115.Listening = false
if p91.KeyCode == Enum.KeyCode.Backspace then
v115:SetValue("")
else
v115:SetValue(p91.KeyCode.Name)
end
end
return
end
if p92 or v115.Value == "" then
return
elseif userInputService:GetFocusedTextBox() then
return
elseif p91.UserInputType ~= Enum.UserInputType.Keyboard then
return
else
if p91.KeyCode.Name ~= v115.Value then
return
end
if v115.Mode == "Toggle" then
v115.Active = not v115.Active
else
v115.Active = true
end
if P86.Callback then
task.spawn(P86.Callback, v115.Active)
end
return
end
end)
f12(userInputService.InputEnded, function(p93)
if v115.Mode == "Hold" and p93.UserInputType == Enum.UserInputType.Keyboard
and p93.KeyCode.Name == v115.Value then
v115.Active = false
if P86.Callback then
task.spawn(P86.Callback, false)
end
end
end)
table.insert(v33, v115)
v115:SetValue(P86.Default or "", true)
v30.Options[p85] = v115
return v115
end
return v111
end
return v54
end
local v117, v118, v119, v120, v121
function v30:CreateWindow(p94)
local v122 = p94 or {}
v117 = f6("Frame", {
Name = f13(),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(780, 550),
BackgroundColor3 = v29.Shell,
BorderSizePixel = 0,
ClipsDescendants = true,
Visible = false,
}, f6_3)
f7(v117, UDim.new(0, v30.CornerRadius), true)
f8(v117, v29.Line, 1)
local f6_34 = f6("UIScale", { Scale = 1 }, v117)
local function f29()
if not v118 then
return
else
local AbsoluteSize = f6_3.AbsoluteSize
if AbsoluteSize.X < 1 or AbsoluteSize.Y < 1 then
local CurrentCamera = workspace.CurrentCamera
AbsoluteSize = CurrentCamera and CurrentCamera.ViewportSize
or Vector2.new(1280, 720)
end
local MathMin = math.min(1, (AbsoluteSize.X - 24) / 780, (AbsoluteSize.Y - 24) / 550)
v118.Scale = math.clamp(math.min(v30.DPI or 1, MathMin), 0.35, 2)
return
end
end
v118 = f6_34
v30.Refit = f29
f12(f6_3:GetPropertyChangedSignal("AbsoluteSize"), f29)
task.defer(f29)
f6(
"UIGradient", { Rotation = 90, Color = ColorSequence.new(v29.ShellTop, v29.Shell) },
v117
)
local f6_35 = f6(
"Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1 }, v117
)
f17(f6_35, v117)
local f6_36 = f6("ImageLabel", {
Position = UDim2.fromOffset(18, 15),
Size = UDim2.fromOffset(26, 26),
BackgroundColor3 = v29.Raised,
BorderSizePixel = 0,
ScaleType = Enum.ScaleType.Fit,
Image = v122.Icon and "rbxassetid://" .. tostring(v122.Icon) or "",
}, f6_35)
f7(f6_36, UDim_2)
f8(f6_36, v29.Line, 1)
f6("TextLabel", {
Position = UDim2.fromOffset(54, 14),
Size = UDim2.fromOffset(240, 16),
BackgroundTransparency = 1,
Font = Enum.Font.GothamBold,
TextSize = 15,
TextColor3 = v29.Text,
TextXAlignment = Enum.TextXAlignment.Left,
Text = v122.Title or "Menu",
}, f6_35)
f6("TextLabel", {
Position = UDim2.fromOffset(54, 31),
Size = UDim2.fromOffset(300, 14),
BackgroundTransparency = 1,
Font = Enum.Font.GothamMedium,
TextSize = 11,
TextColor3 = v29.Faint,
TextXAlignment = Enum.TextXAlignment.Left,
Text = v122.Footer or "",
}, f6_35)
local f6_37 = f6("TextButton", {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -18, 0.5, 0),
Size = UDim2.fromOffset(26, 26),
BackgroundColor3 = v29.Raised,
BorderSizePixel = 0,
Font = Enum.Font.GothamBold,
TextSize = 12,
TextColor3 = v29.SubText,
Text = "X",
AutoButtonColor = false,
}, f6_35)
f7(f6_37, UDim_2)
local f8_10 = f8(f6_37, v29.Line, 1)
f12(f6_37.MouseEnter, function()
f11(f6_37, { BackgroundColor3 = v29.AccentSoft })
f11(f8_10, { Color = v29.Accent })
end)
f12(f6_37.MouseLeave, function()
f11(f6_37, { BackgroundColor3 = v29.Raised })
f11(f8_10, { Color = v29.Line })
end)
f12(f6_37.MouseButton1Click, function() v117.Visible = false end)
f6("Frame", {
Position = UDim2.fromOffset(0, 56),
Size = UDim2.new(1, 0, 0, 1),
BackgroundColor3 = v29.LineSoft,
BorderSizePixel = 0,
}, v117)
v119 = f6("ScrollingFrame", {
Position = UDim2.fromOffset(0, 57),
Size = UDim2.new(0, 170, 1, -57),
BackgroundTransparency = 1,
BorderSizePixel = 0,
CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollBarThickness = 0,
ScrollingDirection = Enum.ScrollingDirection.Y,
}, v117)
f10(v119, 6)
f9(v119, 14, 14, 14, 14)
local f6_38 = f6("Frame", {
Position = UDim2.fromOffset(170, 57),
Size = UDim2.new(0, 1, 1, -57),
BackgroundColor3 = v29.LineSoft,
BorderSizePixel = 0,
}, v117)
v120 = f6("Frame", {
Position = UDim2.fromOffset(171, 57),
Size = UDim2.new(1, -171, 1, -57),
BackgroundTransparency = 1,
}, v117)
local v130 = false
local Size = v117.Size
local f6_39 = f6("TextButton", {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -50, 0.5, 0),
Size = UDim2.fromOffset(26, 26),
BackgroundColor3 = v29.Raised,
BorderSizePixel = 0,
Font = Enum.Font.GothamBold,
TextSize = 14,
TextColor3 = v29.SubText,
Text = "-",
AutoButtonColor = false,
}, f6_35)
f7(f6_39, UDim_2)
local f8_11 = f8(f6_39, v29.Line, 1)
f12(f6_39.MouseEnter, function()
f11(f6_39, { BackgroundColor3 = v29.AccentSoft })
f11(f8_11, { Color = v29.Accent })
end)
f12(f6_39.MouseLeave, function()
f11(f6_39, { BackgroundColor3 = v29.Raised })
f11(f8_11, { Color = v29.Line })
end)
local function f30(p95)
v130 = p95 and true or false
f6_39.Text = v130 and "+" or "-"
if not v130 then
v119.Visible = true
f6_38.Visible = true
v120.Visible = true
end
f11(
v117, { Size = v130 and UDim2.new(Size.X.Scale, Size.X.Offset, 0, 56) or Size }, 0.22
)
if v130 then
task.delay(0.24, function()
if v130 then
v119.Visible = false
f6_38.Visible = false
v120.Visible = false
end
end)
end
end
f12(f6_39.MouseButton1Click, function() f30(not v130) end)
local v133 = { Instance = v117 }
function v133.SetMinimized(p96, p97)
f30(p97)
end
function v133.IsMinimized(p98)
return v130
end
function v133:AddTab(text8)
local f6_40 = f6("TextButton", {
Size = UDim2.new(1, 0, 0, 34),
BackgroundColor3 = v29.Panel,
BackgroundTransparency = 1,
BorderSizePixel = 0,
Text = "",
AutoButtonColor = false,
LayoutOrder = #v34 + 1,
}, v119)
f7(f6_40, UDim_2)
local f8_12 = f8(f6_40, v29.Line, 1, 1)
local f6_41 = f6("Frame", {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 11, 0.5, 0),
Size = UDim2.fromOffset(3, 0),
BackgroundColor3 = v29.Accent,
BorderSizePixel = 0,
}, f6_40)
f7(f6_41, UDim_2)
local f6_42 = f6("TextLabel", {
Position = UDim2.fromOffset(24, 0),
Size = UDim2.new(1, -34, 1, 0),
BackgroundTransparency = 1,
Font = Enum.Font.GothamMedium,
TextSize = 12,
TextColor3 = v29.SubText,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
Text = text8,
}, f6_40)
local f6_43 = f6("Frame", {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Visible = false,
}, v120)
local pageMotionScale = f6("UIScale", { Scale = 1 }, f6_43)
f9(f6_43, 14, 14, 14, 0)
local f6_44 = f6("ScrollingFrame", {
Size = UDim2.new(0.5, -7, 1, 0),
BackgroundTransparency = 1,
BorderSizePixel = 0,
CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollBarThickness = 2,
ScrollBarImageColor3 = v29.Line,
ScrollingDirection = Enum.ScrollingDirection.Y,
}, f6_43)
f10(f6_44, 12)
f9(f6_44, 2, 8, 2, 16)
local f6_45 = f6("ScrollingFrame", {
Position = UDim2.new(0.5, 7, 0, 0),
Size = UDim2.new(0.5, -7, 1, 0),
BackgroundTransparency = 1,
BorderSizePixel = 0,
CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollBarThickness = 2,
ScrollBarImageColor3 = v29.Line,
ScrollingDirection = Enum.ScrollingDirection.Y,
}, f6_43)
f10(f6_45, 12)
f9(f6_45, 2, 8, 2, 16)
local v141 = {
Page = f6_43,
Left = f6_44,
Right = f6_45,
Button = f6_40,
}
function v141:Select()
for index20, value22 in ipairs(v34) do
value22.Page.Visible = false
f11(value22.Button, { BackgroundTransparency = 1 })
f11(value22.Edge, { Transparency = 1 })
f11(value22.Label, { TextColor3 = v29.SubText })
f11(value22.Mark, { Size = UDim2.fromOffset(3, 0) })
end
f6_43.Visible = true
pageMotionScale.Scale = 0.985
f11(pageMotionScale, { Scale = 1 }, 0.13)
f11(f6_40, { BackgroundTransparency = 0.86, BackgroundColor3 = v29.Accent })
f11(f8_12, { Transparency = 0.45, Color = v29.Accent })
f11(f6_42, { TextColor3 = v29.Text })
f11(f6_41, { Size = UDim2.fromOffset(3, 16) })
v121 = v141
end
local function f31(p99, p100)
local f6_46 = f6("Frame", {
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundColor3 = v29.Panel,
BorderSizePixel = 0,
LayoutOrder = #p99:GetChildren(),
}, p99)
f7(f6_46, UDim.new(0, v30.CornerRadius), true)
f8(f6_46, v29.LineSoft, 1)
f9(f6_46, 14, 14, 12, 14)
local f6_47 = f6("Frame", {
Size = UDim2.new(1, 0, 0, 20),
BackgroundTransparency = 1,
LayoutOrder = 0,
}, f6_46)
f7(f6("Frame", {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 0, 0.5, 0),
Size = UDim2.fromOffset(3, 13),
BackgroundColor3 = v29.Accent,
BorderSizePixel = 0,
}, f6_47), UDim_2)
f6("TextLabel", {
Position = UDim2.fromOffset(12, 0),
Size = UDim2.new(1, -12, 1, 0),
BackgroundTransparency = 1,
Font = Enum.Font.GothamBold,
TextSize = 12,
TextColor3 = v29.Text,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
Text = p100 or "",
}, f6_47)
local f6_48 = f6("Frame", {
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
LayoutOrder = 1,
}, f6_46)
f10(f6_48, 9)
f9(f6_48, 0, 0, 8, 0)
f10(f6_46, 0)
return f18(f6_48)
end
function v141:AddLeftGroupbox(p101)
return f31(f6_44, p101)
end
function v141:AddRightGroupbox(p102)
return f31(f6_45, p102)
end
f12(f6_40.MouseButton1Click, function() v141:Select() end)
f12(f6_40.MouseEnter, function()
if v121 ~= v141 then
f11(f6_40, { BackgroundTransparency = 0.92, BackgroundColor3 = v29.Text })
end
end)
f12(f6_40.MouseLeave, function()
if v121 ~= v141 then
f11(f6_40, { BackgroundTransparency = 1 })
end
end)
table.insert(v34, {
Page = f6_43,
Button = f6_40,
Edge = f8_12,
Label = f6_42,
Mark = f6_41,
})
if #v34 == 1 then
v141:Select()
end
return v141
end
function v133:SetCornerRadius(p103)
v30.CornerRadius = p103
for index21, value23 in ipairs(v32) do
value23.CornerRadius = UDim.new(0, p103)
end
end
function v133.Toggle(p104)
v117.Visible = not v117.Visible
end
v30.Window = v133
v30:SetNotifySide(v122.NotifySide or "Right")
v117.Visible = true
v117.Size = UDim2.fromOffset(780, 490)
f11(v117, { Size = UDim2.fromOffset(780, 550) }, 0.28)
return v133
end
f12(userInputService.InputBegan, function(p105, p106)
if p106 or v30.Unloaded or not v117 then
return
elseif p105.UserInputType ~= Enum.UserInputType.Keyboard then
return
elseif userInputService:GetFocusedTextBox() then
return
else
local DefaultToggleKey = v30.ToggleKeybind and v30.ToggleKeybind.Value or v30.DefaultToggleKey
if DefaultToggleKey ~= "" and p105.KeyCode.Name == DefaultToggleKey then
v117.Visible = false
end
return
end
end)
function v30:SetDPIScale(p107)
v30.DPI = math.clamp((tonumber(p107) or 100) / 100, 0.5, 2)
if v30.Refit then
v30.Refit()
elseif v118 then
v118.Scale = v30.DPI
end
end
function v30:Unload()
v30.Unloaded = true
for index22, value25 in ipairs(v31) do
end
v31 = {}
f6_3:Destroy()
end
local function f32()
local RawValue_2 = rawget(_G, "writefile") or writefile
local RawValue_3 = rawget(_G, "readfile") or readfile
local RawValue_4 = rawget(_G, "listfiles") or listfiles
local RawValue_5 = rawget(_G, "isfile") or isfile
local RawValue_6 = rawget(_G, "isfolder") or isfolder
local RawValue_7 = rawget(_G, "makefolder") or makefolder
local RawValue_8 = rawget(_G, "delfile") or delfile
if type(RawValue_2) ~= "function" or type(RawValue_3) ~= "function" or type(RawValue_4) ~= "function" then
return nil
end
return {
write = RawValue_2,
read = RawValue_3,
list = RawValue_4,
exists = RawValue_5,
folder = RawValue_6,
mkdir = RawValue_7,
remove = RawValue_8,
}
end
function v30:SetConfigFolder(p108)
v35 = p108
end
local function f33(p109)
if p109.folder and p109.mkdir then
if not p109.folder(v35) then
p109.mkdir(v35)
end
if not p109.folder(v35 .. "/configs") then
p109.mkdir(v35 .. "/configs")
end
end
end
local function f34()
local v152 = { toggles = {}, options = {} }
for key3, value26 in pairs(v30.Toggles) do
v152.toggles[key3] = value26.Value
end
for key4, value27 in pairs(v30.Options) do
if value27.Type == "KeyPicker" then
v152.options[key4] = { value27.Value, value27.Mode }
else
v152.options[key4] = value27.Value
end
end
return v152
end
local function f35(p110)
for key5, value28 in pairs(p110.toggles or {}) do
local Toggles = v30.Toggles[key5]
if Toggles then
Toggles:SetValue(value28)
end
end
for key6, value29 in pairs(p110.options or {}) do
local Options = v30.Options[key6]
if Options and Options.SetValue then
Options:SetValue(value29)
end
end
end
function v30:SaveConfig(p111)
local f32_2 = f32()
if not f32_2 or not p111 or p111 == "" then
return false
else
f33(f32_2)
local v156, v157 = pcall(httpService.JSONEncode, httpService, f34())
if not v156 then
return false
end
return pcall(f32_2.write, v35 .. "/configs/" .. p111 .. ".json", v157)
end
end
function v30:LoadConfig(p112)
local f32_3 = f32()
if not f32_3 or not p112 or p112 == "" then
return false
else
local v159, v160 = pcall(f32_3.read, v35 .. "/configs/" .. p112 .. ".json")
if not v159 or type(v160) ~= "string" then
return false
else
local v161, v162 = pcall(httpService.JSONDecode, httpService, v160)
if not v161 or type(v162) ~= "table" then
return false
end
f35(v162)
return true
end
end
end
function v30:ListConfigs()
local v163 = {}
local f32_4 = f32()
if not f32_4 then
return v163
else
f33(f32_4)
local v165, v166 = pcall(f32_4.list, v35 .. "/configs")
if not v165 or type(v166) ~= "table" then
return v163
end
for index23, value30 in ipairs(v166) do
local StringMatch = string.match(value30, "([^/\\]+)%.json$")
if StringMatch then
table.insert(v163, StringMatch)
end
end
return v163
end
end
function v30:LoadAutoloadConfig()
local f32_5 = f32()
if not f32_5 then
return
else
local v169, v170 = pcall(f32_5.read, v35 .. "/autoload.txt")
if v169 and type(v170) == "string" and v170 ~= "" then
v30:LoadConfig(v170)
end
return
end
end
function v30:BuildConfigSection(p113)
local AddRightGroupbox = p113:AddRightGroupbox("Configuration")
local f32_6 = f32()
local addInput, addDropdown, addLabel
if not f32_6 then
AddRightGroupbox:AddLabel("This executor has no file API, configs are off", true)
return AddRightGroupbox
else
addInput = AddRightGroupbox:AddInput("ConfigName", {
Default = "",
Text = "Config name",
Placeholder = "default",
})
addDropdown = AddRightGroupbox:AddDropdown("ConfigList", {
Values = v30:ListConfigs(),
Default = nil,
Text = "Saved configs",
})
AddRightGroupbox:AddButton({
Text = "Create",
Func = function()
if v30:SaveConfig(addInput.Value) then
addDropdown:SetValues(v30:ListConfigs())
v30:Notify("Saved config " .. addInput.Value)
end
end,
})
AddRightGroupbox:AddButton({
Text = "Load",
Func = function()
if addDropdown.Value and v30:LoadConfig(addDropdown.Value) then
v30:Notify("Loaded config " .. addDropdown.Value)
end
end,
})
AddRightGroupbox:AddButton({
Text = "Overwrite",
Func = function()
if addDropdown.Value and v30:SaveConfig(addDropdown.Value) then
v30:Notify("Overwrote config " .. addDropdown.Value)
end
end,
})
AddRightGroupbox:AddButton({
Text = "Delete",
Func = function()
if addDropdown.Value and f32_6.remove then
pcall(f32_6.remove, v35 .. "/configs/" .. addDropdown.Value .. ".json")
addDropdown:SetValues(v30:ListConfigs())
addDropdown:SetValue(nil, true)
v30:Notify("Deleted config")
end
end,
})
AddRightGroupbox:AddButton({
Text = "Refresh list",
Func = function() addDropdown:SetValues(v30:ListConfigs()) end,
})
addLabel = AddRightGroupbox:AddLabel("Autoload: none", true)
AddRightGroupbox:AddButton({
Text = "Set as autoload",
Func = function()
if addDropdown.Value then
pcall(f32_6.write, v35 .. "/autoload.txt", addDropdown.Value)
addLabel:SetText("Autoload: " .. addDropdown.Value)
end
end,
})
AddRightGroupbox:AddButton({
Text = "Clear autoload",
Func = function()
pcall(f32_6.write, v35 .. "/autoload.txt", "")
addLabel:SetText("Autoload: none")
end,
})
local v172, v173 = pcall(f32_6.read, v35 .. "/autoload.txt")
if v172 and type(v173) == "string" and v173 ~= "" then
addLabel:SetText("Autoload: " .. v173)
end
return AddRightGroupbox
end
end
return v30
end
v174 = f5()
end
do
local LOCOPANI_SESSION = (type(getgenv) == "function" and getgenv() or _G).LOCOPANI_SESSION
if type(LOCOPANI_SESSION) == "table" then
LOCOPANI_SESSION.ui = v174
end
options = v174.Options
toggles = v174.Toggles
v174.ForceCheckbox = false
v174.ShowToggleFrameInKeybinds = true
localPlayer2 = players.LocalPlayer
currentCamera2 = workspaceService.CurrentCamera
v175 = require(replicatedFirst.Controllers.AnimationController)
v176 = string.char(math.random(97, 122), math.random(97, 122), math.random(97, 122))
.. tostring(math.random(100000, 999999))
v177 = string.char(math.random(97, 122), math.random(97, 122), math.random(97, 122))
.. tostring(math.random(100000, 999999))
local LOCOPANI_SESSION_2 = (type(getgenv) == "function" and getgenv() or _G).LOCOPANI_SESSION
if type(LOCOPANI_SESSION_2) == "table" and type(LOCOPANI_SESSION_2.tags) == "table" then
table.insert(LOCOPANI_SESSION_2.tags, v176)
table.insert(LOCOPANI_SESSION_2.tags, v177)
end
end
local function f36(p114)
local LOCOPANI_SESSION_3 = (type(getgenv) == "function" and getgenv() or _G).LOCOPANI_SESSION
if type(LOCOPANI_SESSION_3) == "table" and type(LOCOPANI_SESSION_3.links) == "table" then
table.insert(LOCOPANI_SESSION_3.links, p114)
end
return p114
end
v178 = false
v179 = 5
local Color3_2 = Color3.fromRGB(0, 0, 255)
local function f37()
for index24, value31 in ipairs(workspaceService:GetChildren()) do
if value31:IsA("Model") and value31.Name:match("^CLIENT_BALL_%d+$") then
local LOCOPANIBALL = value31:FindFirstChild("LOCOPANI.BALL")
if LOCOPANIBALL then
LOCOPANIBALL:Destroy()
end
end
end
end
local function f38(p115)
for index25, value32 in ipairs(p115:GetDescendants()) do
if value32:IsA("BasePart") then
return value32
end
end
return nil
end
local Color = Color3_2
local transparency = 0.3
local function f39(p116)
if not v178 then
return
end
for index26, value33 in ipairs(workspaceService:GetChildren()) do
if value33:IsA("Model") and value33.Name:match("^CLIENT_BALL_%d+$") then
local LOCOPANIBALL2 = value33:FindFirstChild("LOCOPANI.BALL")
if not LOCOPANIBALL2 then
local f38_2 = f38(value33)
if f38_2 then
local Part = Instance.new("Part")
Part.Name = "LOCOPANI.BALL"
Part.Shape = Enum.PartType.Ball
Part.Size = Vector3.new(2, 2, 2) * p116
Part.CFrame = f38_2.CFrame
Part.Anchored = true
Part.CanCollide = false
Part.Transparency = transparency
Part.Material = Enum.Material.ForceField
Part.Color = Color
Part.Parent = value33
end
else
LOCOPANIBALL2.Size = Vector3.new(2, 2, 2) * p116
LOCOPANIBALL2.Color = Color
LOCOPANIBALL2.Transparency = transparency
end
end
end
end
do
local function f40()
if not v178 then
return
end
for index27, value34 in ipairs(workspaceService:GetChildren()) do
if value34:IsA("Model") and value34.Name:match("^CLIENT_BALL_%d+$") then
local LOCOPANIBALL4 = value34:FindFirstChild("LOCOPANI.BALL")
local f38_3 = f38(value34)
if LOCOPANIBALL4 and f38_3 then
LOCOPANIBALL4.CFrame = f38_3.CFrame
end
end
end
end
workspaceService.ChildAdded:Connect(function(child)
if child:IsA("Model") and child.Name:match("^CLIENT_BALL_%d+$") then
task.wait(0.1)
if v178 then
f39(v179)
end
end
end)
runService.RenderStepped:Connect(function() f40() end)
function enableHitbox()
v178 = true
f39(v179)
end
function disableHitbox()
v178 = false
f37()
end
function isHitboxEnabled()
return v178
end
function setHitboxScale(p117)
v179 = p117 or 5
if v178 then
f39(v179)
end
end
function getHitboxScale()
return v179
end
function setHitboxColor(p118)
Color = p118 or Color3.fromRGB(0, 0, 255)
if v178 then
f39(v179)
end
end
function setHitboxTransparency(p119)
transparency = p119 or 0.3
if v178 then
f39(v179)
end
end
_G.enableHitbox = enableHitbox
_G.disableHitbox = disableHitbox
end
_G.isHitboxEnabled = isHitboxEnabled
_G.setHitboxScale = setHitboxScale
_G.getHitboxScale = getHitboxScale
_G.setHitboxColor = setHitboxColor
_G.setHitboxTransparency = setHitboxTransparency
v182 = false
v183 = false
v184 = false
v185 = false
v186 = false
v187 = false
v188 = false
v189 = false
v190 = false
v191 = false
v192 = false
v193 = false
v194 = {}
v195 = {}
v196 = false
v197 = false
v198 = false
v199 = false
v200 = 16
v201 = false
v202 = false
scoreEffect = "SupernovaScoreEffect"
v203 = false
v204 = false
v205 = {}
v206 = false
v207 = "UltimateChampionPlayerCard"
v208 = false
v209 = false
v210 = {}
jersey = "DragonTuxedoJersey"
v211 = {}
ball = "ClassicBall"
v212 = {}
v213 = false
v214 = false
v215 = {}
v216 = {}
v217 = "Normal"
v218 = "Normal"
v219 = false
v220 = false
v221 = false
do
v222 = false
v223 = false
v224 = false
v225 = false
v226 = {}
v227 = {}
v228 = {}
v229 = {}
local v230 = {
Color3.fromRGB(255, 0, 0), Color3.fromRGB(0, 255, 0), Color3.fromRGB(0, 0, 255),
Color3.fromRGB(255, 165, 0), Color3.fromRGB(128, 0, 128), Color3.fromRGB(255, 255, 0),
Color3.fromRGB(139, 0, 0), Color3.fromRGB(0, 100, 0),
}
v231 = {}
ballService = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.BallService
serve = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.GameService.RF.Serve
end
effects = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.BallService.RE.Effects
doMove = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.BallService.RE.DoMove
stopAllEmotes = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.AnimationService.RE.StopAllEmotes
effect = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.GameService.RE.Effect
do
_G.LOCOPANI_CustomChatTitle = _G.LOCOPANI_CustomChatTitle or {
Enabled = false,
Text = "CUSTOM TITLE",
Color = Color3.fromRGB(96, 205, 255),
}
function _G.LOCOPANI_ApplyUserTitle()
if not localPlayer2 then return end
local customTitle = _G.LOCOPANI_CustomChatTitle
if customTitle and customTitle.Enabled then
local titleText = tostring(customTitle.Text or "")
if titleText == "" then
localPlayer2:SetAttribute("User_Title", "")
return
end
local color = customTitle.Color or Color3.fromRGB(96, 205, 255)
local r = math.clamp(math.floor(color.R * 255 + 0.5), 0, 255)
local g = math.clamp(math.floor(color.G * 255 + 0.5), 0, 255)
local b = math.clamp(math.floor(color.B * 255 + 0.5), 0, 255)
local hex = string.format("#%02X%02X%02X", r, g, b)
titleText = titleText:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
localPlayer2:SetAttribute("User_Title", '<font color="' .. hex .. '"><b>' .. titleText .. '</b></font>')
return
end
if _G.CustomProtect and _G.CustomProtect.Enabled then
localPlayer2:SetAttribute("User_Title", tostring(_G.CustomProtect.Title or ""))
elseif _G.Protect and _G.Protect.IsEnabled and _G.Protect.IsEnabled() then
localPlayer2:SetAttribute("User_Title", tostring(_G.Protect.Title or "<font color='#FF0000'><b>Pro</b></font>"))
else
localPlayer2:SetAttribute("User_Title", "")
end
end
end
function LOCOPANI_SafeReplace(text, candidates, replacement)
if type(text) ~= "string" or text == "" then return text end
local list = {}
for _, c in ipairs(candidates) do
if type(c) == "string" and c ~= "" then table.insert(list, c) end
end
table.sort(list, function(a, b) return #a > #b end)
local PH = "\1LOCOPANI\2"
local out, changed = text, false
for _, c in ipairs(list) do
local parts, pos = {}, 1
while true do
local a, b = string.find(out, c, pos, true)
if not a then break end
table.insert(parts, string.sub(out, pos, a - 1))
table.insert(parts, PH)
pos = b + 1
changed = true
end
if #parts > 0 then
table.insert(parts, string.sub(out, pos))
out = table.concat(parts)
end
end
if not changed then return text end
local pieces, pos = {}, 1
while true do
local a, b = string.find(out, PH, pos, true)
if not a then break end
table.insert(pieces, string.sub(out, pos, a - 1))
table.insert(pieces, replacement)
pos = b + 1
end
table.insert(pieces, string.sub(out, pos))
return table.concat(pieces)
end
local v232 = {
NameTag = "LOCOPANI PROTECTION",
Title = "<font color='#FF0000'><b>Pro</b></font>",
NotifConn = nil,
NotifConn2 = nil,
CardLoopConn = nil,
CharWatcher = nil,
Enabled = true,
}
local function f41()
if not v232.Enabled then
return
end
if localPlayer2 and localPlayer2.Character then
local Nametag = localPlayer2.Character:FindFirstChild("Nametag")
if Nametag then
local PlayerName = Nametag:FindFirstChild("PlayerName")
if PlayerName and PlayerName:IsA("TextLabel") then
if _G.CustomProtect and _G.CustomProtect.Enabled then
PlayerName.Text = tostring(_G.CustomProtect.Name or "CUSTOM NAME")
else
PlayerName.Text = v232.NameTag
end
end
end
end
end
local function f42()
if not v232.Enabled then
return
end
if localPlayer2 then
_G.LOCOPANI_ApplyUserTitle()
end
end
local function f43()
if v232.CardLoopConn then
v232.CardLoopConn:Disconnect()
v232.CardLoopConn = nil
end
end
local f44
local function f45()
if v232.NotifConn then
v232.NotifConn:Disconnect()
v232.NotifConn = nil
end
if v232.NotifConn2 then
v232.NotifConn2:Disconnect()
v232.NotifConn2 = nil
end
if not v232.Enabled then
return
elseif not localPlayer2 then
return
else
local Interface = localPlayer2.PlayerGui:FindFirstChild("Interface")
if Interface then
Interface = Interface:FindFirstChild("Persistent")
if Interface then
Interface = Interface:FindFirstChild("Notifications")
end
end
if not Interface then
return
end
for index28, value35 in ipairs(Interface:GetChildren()) do
f44(value35)
end
v232.NotifConn = Interface.ChildAdded:Connect(function(child2) f44(child2) end)
v232.NotifConn2 = Interface.DescendantAdded:Connect(function(descendant)
if descendant:IsA("TextLabel") then
if not v232.Enabled or not localPlayer2 then
return
end
if _G.CustomProtect and _G.CustomProtect.Enabled then
return
end
local text9 = descendant.Text or ""
if string.find(text9, localPlayer2.Name, 1, true) then
descendant.Text = LOCOPANI_SafeReplace(text9, { localPlayer2.Name }, v232.NameTag)
end
end
end)
return
end
end
function f44(p120)
if _G.CustomProtect and _G.CustomProtect.Enabled then
return
end
if not v232.Enabled then
return
elseif not p120 then
return
elseif not localPlayer2 then
return
else
local TextLabel = p120:FindFirstChild("TextLabel")
if not TextLabel then
for index29, value36 in ipairs(p120:GetDescendants()) do
if value36:IsA("TextLabel") then
TextLabel = value36
break
end
end
end
if not TextLabel then
return
else
local text10 = TextLabel.Text or ""
if string.find(text10, localPlayer2.Name) then
TextLabel.Text = LOCOPANI_SafeReplace(text10, { localPlayer2.Name }, v232.NameTag)
end
return
end
end
end
local function f46()
if _G.CustomProtect and _G.CustomProtect.Enabled then
return
end
if not v232.Enabled then
return
else
local StringUpper = string.upper(localPlayer2.Name)
local Interface_2 = localPlayer2.PlayerGui:FindFirstChild("Interface")
if Interface_2 then
local Persistent = Interface_2:FindFirstChild("Persistent")
if Persistent then
for index30, value37 in ipairs(Persistent:GetChildren()) do
if value37.Name == "FlashPlayerCardFrame" then
local Username = value37:FindFirstChild("Username", true)
if Username and Username:IsA("TextLabel") then
local StringUpper_2 = string.upper(Username.Text or "")
if string.find(StringUpper_2, StringUpper) then
Username.Text = v232.NameTag
end
end
end
end
end
end
return
end
end
local function f47()
if v232.CardLoopConn then
v232.CardLoopConn:Disconnect()
v232.CardLoopConn = nil
end
if not v232.Enabled then
return
end
v232.CardLoopConn = runService.Heartbeat:Connect(function() f46() end)
end
local f48
local function f49(p121)
v232.Enabled = p121 and true or false
if p121 then
f41()
f42()
f45()
f47()
f48()
f46()
else
if v232.NotifConn then
v232.NotifConn:Disconnect()
v232.NotifConn = nil
end
if v232.NotifConn2 then
v232.NotifConn2:Disconnect()
v232.NotifConn2 = nil
end
if v232.CharWatcher then
v232.CharWatcher:Disconnect()
v232.CharWatcher = nil
end
f43()
if localPlayer2.Character then
local Nametag_2 = localPlayer2.Character:FindFirstChild("Nametag")
if Nametag_2 then
local PlayerName_2 = Nametag_2:FindFirstChild("PlayerName")
if PlayerName_2 and PlayerName_2:IsA("TextLabel") then
PlayerName_2.Text = localPlayer2.Name
end
end
end
_G.LOCOPANI_ApplyUserTitle()
end
end
function f48()
if v232.CharWatcher then
v232.CharWatcher:Disconnect()
v232.CharWatcher = nil
end
if not v232.Enabled then
return
end
v232.CharWatcher = localPlayer2.CharacterAdded:Connect(function()
task.wait(0.5)
f41()
f42()
f45()
end)
end
f41()
f42()
f45()
f47()
f48()
f46()
_G.Protect = {
Toggle = f49,
Update = function()
f41()
f42()
f46()
end,
SetName = function(nameTag) v232.NameTag = nameTag end,
SetTitle = function(title) v232.Title = title end,
Title = v232.Title,
IsEnabled = function() return v232.Enabled end,
}
_G.LOCOPANI = {
Enable = function() f49(true) end,
Disable = function() f49(false) end,
SetNameTag = function(nameTag2)
v232.NameTag = nameTag2
f41()
end,
SetTitle = function(title2)
v232.Title = title2
f42()
end,
IsEnabled = function() return v232.Enabled end,
}
_G.LOCOPANI_ApplyUserTitle()
v235 = {
Enabled = false,
Name = "CUSTOM NAME",
Title = "<font color='#00FF00'><b>Custom</b></font>",
NotifConn = nil,
NotifConn2 = nil,
CardLoopConn = nil,
CharWatcher = nil,
}
function v235.updateNametag()
if not v235.Enabled then
return
end
if localPlayer2 and localPlayer2.Character then
local Nametag_3 = localPlayer2.Character:FindFirstChild("Nametag")
if Nametag_3 then
local PlayerName_3 = Nametag_3:FindFirstChild("PlayerName")
if PlayerName_3 and PlayerName_3:IsA("TextLabel") then
PlayerName_3.Text = v235.Name
end
end
end
end
function v235.updateTitle()
if not v235.Enabled then
return
end
if localPlayer2 then
_G.LOCOPANI_ApplyUserTitle()
end
end
v235.TextWatchers = v235.TextWatchers or {}
function v235.replaceLegendName(label)
if not v235.Enabled or not localPlayer2 or not label
or not label:IsA("TextLabel") then
return
end
local text = label.Text or ""
local playerName = localPlayer2.Name
local customName = tostring(v235.Name or "CUSTOM NAME")
local oldProtectName = tostring(v232 and v232.NameTag or "LOCOPANI PROTECTION")
if text == "" then
return
end
text = LOCOPANI_SafeReplace(text, { playerName, oldProtectName, "LOCOPANI PROTECT" }, customName)
if label.Text ~= text then
label.Text = text
end
end
function v235.watchLegendLabel(label)
if not label or not label:IsA("TextLabel") then
return
end
v235.replaceLegendName(label)
if v235.TextWatchers[label] then
return
end
local ok, connection = pcall(function()
return label:GetPropertyChangedSignal("Text"):Connect(function()
v235.replaceLegendName(label)
end)
end)
if ok and connection then
v235.TextWatchers[label] = connection
end
end
function v235.processNotification(item)
if not v235.Enabled or not item then
return
end
if item:IsA("TextLabel") then
v235.watchLegendLabel(item)
end
for _, descendant in ipairs(item:GetDescendants()) do
if descendant:IsA("TextLabel") then
v235.watchLegendLabel(descendant)
end
end
end
function v235.setupNotifications()
if v235.NotifConn then
v235.NotifConn:Disconnect()
v235.NotifConn = nil
end
if v235.NotifConn2 then
v235.NotifConn2:Disconnect()
v235.NotifConn2 = nil
end
for label, connection in pairs(v235.TextWatchers) do
if connection then
pcall(function() connection:Disconnect() end)
end
v235.TextWatchers[label] = nil
end
if not v235.Enabled or not localPlayer2 then
return
end
local playerGui = localPlayer2:FindFirstChildOfClass("PlayerGui")
local interface = playerGui and playerGui:FindFirstChild("Interface")
if not interface then
return
end
v235.processNotification(interface)
v235.NotifConn = interface.DescendantAdded:Connect(function(descendant)
if not v235.Enabled then
return
end
if descendant:IsA("TextLabel") then
v235.watchLegendLabel(descendant)
else
v235.processNotification(descendant)
end
end)
v235.NotifConn2 = interface.ChildAdded:Connect(function(child)
v235.processNotification(child)
end)
end
function v235.protectPlayerCard()
if not v235.Enabled then
return
else
local StringUpper_3 = string.upper(localPlayer2.Name)
local Interface_4 = localPlayer2.PlayerGui:FindFirstChild("Interface")
if Interface_4 then
local Persistent_2 = Interface_4:FindFirstChild("Persistent")
if Persistent_2 then
for index33, value40 in ipairs(Persistent_2:GetChildren()) do
if value40.Name == "FlashPlayerCardFrame" then
local Username_2 = value40:FindFirstChild("Username", true)
if Username_2 and Username_2:IsA("TextLabel") then
local StringUpper_4 = string.upper(Username_2.Text or "")
if string.find(StringUpper_4, StringUpper_3) then
Username_2.Text = v235.Name
end
end
end
end
end
end
return
end
end
function v235.startCardLoop()
if v235.CardLoopConn then
v235.CardLoopConn:Disconnect()
v235.CardLoopConn = nil
end
if not v235.Enabled then
return
end
v235.CardLoopConn = runService.Heartbeat:Connect(function() v235.protectPlayerCard() end)
end
function v235.stopCardLoop()
if v235.CardLoopConn then
v235.CardLoopConn:Disconnect()
v235.CardLoopConn = nil
end
end
function v235.installCharacterWatcher()
if v235.CharWatcher then
v235.CharWatcher:Disconnect()
v235.CharWatcher = nil
end
if not v235.Enabled then
return
end
v235.CharWatcher = localPlayer2.CharacterAdded:Connect(function()
task.wait(0.5)
v235.updateNametag()
v235.updateTitle()
v235.setupNotifications()
v235.protectPlayerCard()
if v235.refreshLeaderboardMask then
v235.refreshLeaderboardMask()
end
end)
end
function v235.toggle(p123)
v235.Enabled = p123 and true or false
if p123 then
v235.updateNametag()
v235.updateTitle()
v235.setupNotifications()
v235.startCardLoop()
v235.installCharacterWatcher()
v235.protectPlayerCard()
if v235.refreshLeaderboardMask then
v235.refreshLeaderboardMask()
end
else
if v235.NotifConn then
v235.NotifConn:Disconnect()
v235.NotifConn = nil
end
if v235.NotifConn2 then
v235.NotifConn2:Disconnect()
v235.NotifConn2 = nil
end
if v235.CharWatcher then
v235.CharWatcher:Disconnect()
v235.CharWatcher = nil
end
v235.stopCardLoop()
for label, connection in pairs(v235.TextWatchers or {}) do
if connection then
pcall(function() connection:Disconnect() end)
end
v235.TextWatchers[label] = nil
end
if localPlayer2.Character then
local Nametag_4 = localPlayer2.Character:FindFirstChild("Nametag")
if Nametag_4 then
local PlayerName_4 = Nametag_4:FindFirstChild("PlayerName")
if PlayerName_4 and PlayerName_4:IsA("TextLabel") then
PlayerName_4.Text = localPlayer2.Name
end
end
end
_G.LOCOPANI_ApplyUserTitle()
end
end
function v235.setName(p124)
v235.Name = p124 or "CUSTOM NAME"
if v235.Enabled then
v235.updateNametag()
v235.protectPlayerCard()
if v235.refreshLeaderboardMask then
v235.refreshLeaderboardMask()
end
end
end
function v235.setTitle(p125)
v235.Title = p125 or ""
if v235.Enabled then
v235.updateTitle()
end
end
_G.CustomProtect = v235
do
local LOCOPANI_NameMaskConnections = {}
local LOCOPANI_NameMaskBusy = setmetatable({}, { __mode = "k" })
local function LOCOPANI_ApplyNameMask(label)
if not label or not label.Parent then
return
end
local player = localPlayer2
if not player then
return
end
local customEnabled = v235 and v235.Enabled == true
local protectEnabled = v232 and v232.Enabled == true
if not customEnabled and not protectEnabled then
return
end
local realName = tostring(player.Name or "")
if realName == "" then
return
end
local replacement
if customEnabled then
local configuredName = nil
pcall(function()
configuredName = options and options.customprotectname and options.customprotectname.Value
end)
if type(configuredName) ~= "string" or configuredName:gsub("%s+", "") == "" then
configuredName = v235.Name
end
replacement = tostring(configuredName or "CUSTOM NAME")
else
replacement = tostring(v232.NameTag or "LOCOPANI PROTECTION")
end
local ok, currentText = pcall(function()
return label.Text
end)
if not ok or type(currentText) ~= "string" or currentText == "" then
return
end
local updatedText = currentText
local candidates = { realName, tostring(v232 and v232.NameTag or "LOCOPANI PROTECTION"), "LOCOPANI PROTECT", "CUSTOM NAME" }
updatedText = LOCOPANI_SafeReplace(updatedText, candidates, replacement)
if updatedText ~= currentText then
LOCOPANI_NameMaskBusy[label] = true
pcall(function()
label.Text = updatedText
end)
LOCOPANI_NameMaskBusy[label] = nil
end
end
v235.refreshLeaderboardMask = function()
for label in pairs(LOCOPANI_NameMaskConnections) do
if label and label.Parent then
LOCOPANI_ApplyNameMask(label)
else
LOCOPANI_NameMaskConnections[label] = nil
end
end
end
local function LOCOPANI_WatchNameLabel(instance)
if not (instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox")) then
return
end
if LOCOPANI_NameMaskConnections[instance] then
LOCOPANI_ApplyNameMask(instance)
return
end
local ok, connection = pcall(function()
return instance:GetPropertyChangedSignal("Text"):Connect(function()
if not LOCOPANI_NameMaskBusy[instance] then
LOCOPANI_ApplyNameMask(instance)
end
end)
end)
if ok and connection then
LOCOPANI_NameMaskConnections[instance] = connection
end
LOCOPANI_ApplyNameMask(instance)
end
task.spawn(function()
local player = localPlayer2
if not player then
return
end
local playerGui = player:FindFirstChildOfClass("PlayerGui")
while not playerGui and player.Parent do
task.wait(1)
playerGui = player:FindFirstChildOfClass("PlayerGui")
end
if not playerGui then
return
end
for _, instance in ipairs(playerGui:GetDescendants()) do
LOCOPANI_WatchNameLabel(instance)
end
playerGui.DescendantAdded:Connect(function(instance)
LOCOPANI_WatchNameLabel(instance)
end)
end)
end
v238 = { EffectEnabled = false, CardEnabled = false, BallEnabled = false }
LOCOPANI_RandomPool = { ScoreEffect = {}, Ball = {}, PlayerCard = {} }
do
local function f51()
local f50_2 = f50("Ball")
if f50_2 then
ball = f50_2
if v220 then
sweep()
end
v174:Notify("Random Ball: " .. f50_2)
end
end
local function f52()
local f50_3 = f50("ScoreEffect")
if f50_3 then
scoreEffect = f50_3
v174:Notify("Random Effect: " .. f50_3)
end
end
function f50(p126)
if p126 == "PlayerCard" then
local pool = LOCOPANI_RandomPool.PlayerCard
local chosen, all = {}, {}
for _, name in ipairs(v210 or {}) do
if type(name) == "string" and name ~= "" then
all[#all + 1] = name
if pool and pool[name] == true then chosen[#chosen + 1] = name end
end
end
if #chosen == 0 then chosen = all end
if #chosen == 0 then return nil end
return chosen[math.random(1, #chosen)]
end
local pool = LOCOPANI_RandomPool and LOCOPANI_RandomPool[p126]
if type(pool) == "table" then
local chosen = {}
for name, enabled in pairs(pool) do
if enabled == true then table.insert(chosen, name) end
end
if #chosen > 0 then
return chosen[math.random(1, #chosen)]
end
end
local names = {}
if type(p126) == "string" then
local folder = replicatedStorage:FindFirstChild("Assets") and replicatedStorage.Assets:FindFirstChild(p126)
or replicatedStorage:FindFirstChild(p126)
or (replicatedStorage:FindFirstChild("Content") and replicatedStorage.Content:FindFirstChild(p126))
if folder then
for _, child in ipairs(folder:GetChildren()) do
if child:IsA("ModuleScript") or child:IsA("Model") or child:IsA("Folder") then
table.insert(names, child.Name)
end
end
end
end
if #names == 0 then
local fallback = (p126 == "Ball" and v212) or (p126 == "ScoreEffect" and v205)
or (p126 == "PlayerCard" and v210) or nil
if type(fallback) == "table" then
for _, name in ipairs(fallback) do table.insert(names, name) end
end
end
if #names == 0 then
return nil
end
return names[math.random(1, #names)]
end
local function f53(p127)
if not v238.EffectEnabled then
return
end
end
local function f54(p128)
if not v238.BallEnabled then
return
end
if p128:IsA("Model") and p128.Name:match("^CLIENT_BALL_") then
task.wait(0.1)
f51()
end
end
workspace.ChildAdded:Connect(function(child4) f54(child4) end)
workspace.DescendantAdded:Connect(function(descendant3) f53(descendant3) end)
task.wait(1)
for index35, value42 in ipairs(workspace:GetChildren()) do
f54(value42)
end
for index36, value43 in ipairs(workspace:GetDescendants()) do
f53(value43)
end
end
local f55
local function f56()
if v209 then
return
end
if not v206 and not v238.CardEnabled then
return
else
local Interface_5 = localPlayer2.PlayerGui:FindFirstChild("Interface")
if Interface_5 then
local Persistent_3 = Interface_5:FindFirstChild("Persistent")
if Persistent_3 then
for index37, value44 in ipairs(Persistent_3:GetChildren()) do
if value44.Name == "FlashPlayerCardFrame" then
local Username_3 = value44:FindFirstChild("Username", true)
if Username_3 and Username_3:IsA("TextLabel") then
local StringUpper_5 = string.upper(Username_3.Text or "")
local StringUpper_6 = string.upper(localPlayer2.Name)
if string.find(StringUpper_5, StringUpper_6) then
if v228.__cardFiredFor == value44 then
return
end
if v238.CardEnabled then
local f50_4 = f50("PlayerCard")
if f50_4 then
v207 = f50_4
v174:Notify("Random Card: " .. f50_4)
end
end
v228.__cardFiredFor = value44
value44:Destroy()
task.wait(0.1)
f55()
end
end
end
end
return
end
return
end
return
end
end
function f55()
if v208 or v209 then
return
else
local OnFlashCard = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.PlayerCardService.RE.OnFlashCard
if OnFlashCard and firesignal then
v209 = true
v208 = true
firesignal(OnFlashCard.OnClientEvent, {
PlayerCardItemId = v207,
Context = { Custom = {}, PlacementId = "ScoredPoint" },
Player = localPlayer2,
})
task.wait(0.3)
v208 = false
v209 = false
end
return
end
end
local connect2
local playerCardGuiConn
local playerCardInterfaceConn
local playerCardPersistentConn
local playerCardPending = false
local function f57()
if connect2 then
connect2:Disconnect()
connect2 = nil
end
if playerCardGuiConn then
playerCardGuiConn:Disconnect()
playerCardGuiConn = nil
end
if playerCardInterfaceConn then
playerCardInterfaceConn:Disconnect()
playerCardInterfaceConn = nil
end
playerCardPersistentConn = nil
playerCardPending = false
v228.__cardFiredFor = nil
v208 = false
v209 = false
end
local function f58()
if connect2 or playerCardGuiConn then
return
end
local function attachPersistent(persistent)
if not persistent or not persistent:IsA("Instance") then return end
if connect2 and playerCardPersistentConn == persistent then return end
if connect2 then
connect2:Disconnect()
connect2 = nil
end
playerCardPersistentConn = persistent
local function onCardAdded(child5)
if child5.Name ~= "FlashPlayerCardFrame" or playerCardPending then return end
playerCardPending = true
task.spawn(function()
for attempt = 1, 12 do
if not child5.Parent then break end
local username = child5:FindFirstChild("Username", true)
if username and username:IsA("TextLabel") and username.Text ~= "" then
break
end
task.wait(0.05)
end
if child5.Parent then
local ok, err = pcall(f56)
if not ok then warn("[LOCOPANI] PlayerCard: " .. tostring(err)) end
end
playerCardPending = false
end)
end
connect2 = persistent.ChildAdded:Connect(onCardAdded)
for _, existingCard in ipairs(persistent:GetChildren()) do
if existingCard.Name == "FlashPlayerCardFrame" then
onCardAdded(existingCard)
end
end
end
local function attachInterface(interface)
if not interface then return end
local persistent = interface:FindFirstChild("Persistent")
if persistent then attachPersistent(persistent) end
if playerCardInterfaceConn then
playerCardInterfaceConn:Disconnect()
playerCardInterfaceConn = nil
end
playerCardInterfaceConn = interface.ChildAdded:Connect(function(child)
if child.Name == "Persistent" then attachPersistent(child) end
end)
end
local playerGui = localPlayer2:FindFirstChildOfClass("PlayerGui") or localPlayer2:WaitForChild("PlayerGui", 10)
if not playerGui then return end
local interface = playerGui:FindFirstChild("Interface")
if interface then attachInterface(interface) end
playerCardGuiConn = playerGui.ChildAdded:Connect(function(child)
if child.Name == "Interface" then attachInterface(child) end
end)
end
_G.PlayerCard = {
Enable = f58,
Disable = f57,
SetCard = function(p129) v207 = p129 end,
GetCard = function() return v207 end,
Fire = f55,
Apply = function(p130)
if p130 and p130 ~= "" then
v207 = p130
end
if not v206 then
v174:Notify("Turn PlayerCard Changer on first")
return
end
v228.__cardFiredFor = nil
f55()
end,
}
v242 = {
enabled = false,
Color3_2 = Color3.fromRGB(255, 0, 0),
currentPlayer = nil,
originalColors = {},
connection = nil,
}
function v242.saveAndPaint(p131)
if not p131 then
return
end
for index38, value45 in ipairs(p131:GetDescendants()) do
if value45:IsA("BasePart") then
if v242.originalColors[value45] == nil then
v242.originalColors[value45] = value45.Color
end
value45.Color = v242.Color3_2
end
end
end
function v242.restoreColors(p132)
if not p132 then
return
end
for index39, value46 in ipairs(p132:GetDescendants()) do
if value46:IsA("BasePart") and v242.originalColors[value46] then
value46.Color = v242.originalColors[value46]
v242.originalColors[value46] = nil
end
end
end
function v242.clearCurrent()
if v242.currentPlayer then
local Character = v242.currentPlayer.Character
if Character then
v242.restoreColors(Character)
end
v242.currentPlayer = nil
end
end
function v242.start()
if v242.connection then
return
else
local BallTouched = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.BallService.RE.BallTouched
if not BallTouched then
return
end
v242.connection = BallTouched.OnClientEvent:Connect(function(p133)
if not v242.enabled then
return
end
if not (typeof(p133) == "Instance" and p133:IsA("Player")) then
return
end
if v242.currentPlayer and v242.currentPlayer ~= p133 then
local Character_2 = v242.currentPlayer.Character
if Character_2 then
v242.restoreColors(Character_2)
end
end
if v242.currentPlayer ~= p133 then
local Character_3 = p133.Character
if Character_3 then
v242.saveAndPaint(Character_3)
else
p133.CharacterAdded:Once(function(p134)
task.wait(0.1)
if v242.enabled then
v242.saveAndPaint(p134)
end
end)
end
end
v242.currentPlayer = p133
end)
return
end
end
function v242.stop()
if v242.connection then
v242.connection:Disconnect()
v242.connection = nil
end
v242.clearCurrent()
end
function v242.setColor(color3)
v242.Color3_2 = color3
if v242.enabled and v242.currentPlayer then
local Character_4 = v242.currentPlayer.Character
if Character_4 then
v242.saveAndPaint(Character_4)
end
end
end
v243 = {
enabled = false,
wasInRange = false,
cooldownActive = false,
radius = 20,
connection = nil,
charConnection = nil,
}
function v243.getNearestBall()
local MathHuge = math.MathHuge
local Character_5 = localPlayer2.Character
local v244
if not Character_5 then
return nil, nil
else
local HumanoidRootPart = Character_5:FindFirstChild("HumanoidRootPart")
if not HumanoidRootPart then
return nil, nil
end
for index40, value47 in ipairs(workspaceService:GetChildren()) do
if value47:IsA("Model") and value47.Name:match("^CLIENT_BALL_%d+$") then
for index41, value48 in ipairs(value47:GetDescendants()) do
if value48:IsA("BasePart") then
local Magnitude = (value48.Position - HumanoidRootPart.Position).Magnitude
if Magnitude < MathHuge then
v244 = value48
MathHuge = Magnitude
end
break
end
end
end
end
return v244, MathHuge
end
end
function v243.isOnGround()
local Character_6 = localPlayer2.Character
if not Character_6 then
return false
else
local Humanoid = Character_6:FindFirstChild("Humanoid")
if not Humanoid then
return false
end
return Humanoid.FloorMaterial ~= Enum.Material.Air
end
end
function v243.triggerCooldown()
v243.cooldownActive = true
v243.wasInRange = true
task.delay(5, function()
v243.cooldownActive = false
v243.wasInRange = false
end)
end
do
function v243.step()
if not v243.enabled then
return
elseif v243.cooldownActive then
return
else
local Character_7 = localPlayer2.Character
if not Character_7 then
return
else
local Humanoid_2 = Character_7:FindFirstChild("Humanoid")
if not Humanoid_2 then
return
end
if Humanoid_2:GetState() == Enum.HumanoidStateType.Jumping
or Humanoid_2:GetState() == Enum.HumanoidStateType.Freefall or Humanoid_2.Jump == true then
v243.wasInRange = false
return
elseif not v243.isOnGround() then
v243.wasInRange = false
return
else
local v245, v246 = v243.getNearestBall()
if not v245 then
v243.wasInRange = false
return
else
local v247 = v246 <= v243.radius
if v247 and not v243.wasInRange then
if firesignal then
firesignal(doMove.OnClientEvent, "Set", false, false)
firesignal(stopAllEmotes.OnClientEvent)
end
v243.triggerCooldown()
end
v243.wasInRange = v247
return
end
end
end
end
end
function v243.start()
if v243.connection then
return
end
v243.connection = runService.Heartbeat:Connect(v243.step)
f36(v243.connection)
if not v243.charConnection then
v243.charConnection = localPlayer2.CharacterAdded:Connect(function()
v243.wasInRange = false
v243.cooldownActive = false
end)
f36(v243.charConnection)
end
end
function v243.stop()
if v243.connection then
v243.connection:Disconnect()
v243.connection = nil
end
if v243.charConnection then
v243.charConnection:Disconnect()
v243.charConnection = nil
end
v243.wasInRange = false
v243.cooldownActive = false
end
function v243.setRadius(p135)
v243.radius = p135 or 20
end
_G.AutoReceive = {
SetEnabled = function(p136)
v243.enabled = p136
if p136 then
v243.start()
else
v243.stop()
end
end,
IsEnabled = function() return v243.enabled end,
SetRadius = function(p137) v243.setRadius(p137) end,
}
local function f59()
v212 = {}
local seen = {}
local Assets = replicatedStorage:FindFirstChild("Assets")
local Ball = Assets and Assets:FindFirstChild("Ball")
if Ball then
for _, asset in ipairs(Ball:GetChildren()) do
if asset:IsA("Model") and not seen[asset.Name] then
seen[asset.Name] = true
table.insert(v212, asset.Name)
end
end
end
local entities = replicatedStorage:FindFirstChild("Content")
and replicatedStorage.Content:FindFirstChild("Item")
and replicatedStorage.Content.Item:FindFirstChild("Entities")
if entities then
for _, module in ipairs(entities:GetChildren()) do
if module:IsA("ModuleScript") then
local okItem, itemData = pcall(require, module)
if okItem and type(itemData) == "table" and itemData.Type == "Ball"
and not seen[module.Name] then
seen[module.Name] = true
table.insert(v212, module.Name)
end
end
end
end
table.sort(v212)
if #v212 == 0 then
table.insert(v212, "ClassicBall")
table.insert(v212, "ExtremeBall")
table.insert(v212, "MediumBall")
end
return v212
end
local function f60()
v210 = {}
local seen = {}
local content = replicatedStorage:FindFirstChild("Content")
local itemFolder = content and content:FindFirstChild("Item")
local Entities = itemFolder and itemFolder:FindFirstChild("Entities")
if Entities then
for _, module in ipairs(Entities:GetChildren()) do
if module:IsA("ModuleScript") then
local okItem, itemData = pcall(require, module)
local itemName = module.Name
local isCard = string.match(itemName, "Card") ~= nil
or string.match(itemName, "PlayerCard") ~= nil
or (okItem and type(itemData) == "table"
and (itemData.Type == "PlayerCard" or itemData.Type == "Card"))
if isCard and not seen[itemName] then
seen[itemName] = true
table.insert(v210, itemName)
end
end
end
end
table.sort(v210)
if #v210 == 0 then
table.insert(v210, "ContentCreatorPlayerCard")
table.insert(v210, "UltimateChampionPlayerCard")
table.insert(v210, "ProPlayerCard")
end
return v210
end
local function f61()
v205 = {}
local seen = {}
local Assets = replicatedStorage:FindFirstChild("Assets")
local ScoreEffect = Assets and Assets:FindFirstChild("ScoreEffect")
if ScoreEffect then
for _, asset in ipairs(ScoreEffect:GetChildren()) do
if asset:IsA("ModuleScript") and not seen[asset.Name] then
seen[asset.Name] = true
table.insert(v205, asset.Name)
end
end
end
local Entities = replicatedStorage:FindFirstChild("Content")
and replicatedStorage.Content:FindFirstChild("Item")
and replicatedStorage.Content.Item:FindFirstChild("Entities")
if Entities then
for _, module in ipairs(Entities:GetChildren()) do
if module:IsA("ModuleScript") then
local okItem, itemData = pcall(require, module)
if okItem and type(itemData) == "table" and itemData.Type == "ScoreEffect"
and not seen[module.Name] then
seen[module.Name] = true
table.insert(v205, module.Name)
end
end
end
end
local Effects = Assets and Assets:FindFirstChild("Effects")
if Effects then
for _, name in ipairs({ "GroundHit1", "GroundHit2", "SupernovaScoreEffect" }) do
if Effects:FindFirstChild(name) and not seen[name] then
seen[name] = true
table.insert(v205, name)
end
end
end
table.sort(v205)
if #v205 == 0 then
table.insert(v205, "SupernovaScoreEffect")
table.insert(v205, "GroundHit1")
table.insert(v205, "GroundHit2")
end
return v205
end
v205 = f61()
local function f62()
local GetRawMetatable = getrawmetatable(game)
local namecall = GetRawMetatable.__namecall
setreadonly(GetRawMetatable, false)
function GetRawMetatable.__namecall(p138, ...)
local GetNamecallMethod = getnamecallmethod()
local v250 = ...
if p138 == ballService.RF.Interact and GetNamecallMethod == "InvokeServer" then
if type(v250) == "table" and v250.Move == "Spike" then
if v222 and firesignal and localPlayer2 and localPlayer2.Character then
firesignal(effects.OnClientEvent, {
Character = localPlayer2.Character,
Sound = "PowerSpike",
Effect = "SpecialChargeSpikeVFX",
})
elseif v223 and firesignal and localPlayer2 and localPlayer2.Character then
firesignal(effects.OnClientEvent, {
Character = localPlayer2.Character,
Sound = "PowerSpike",
Effect = "HidariSpikeVFX",
})
end
end
return namecall(p138, v250)
end
return namecall(p138, ...)
end
setreadonly(GetRawMetatable, true)
end
v210 = f60()
v212 = f59()
if getrawmetatable and setreadonly and getnamecallmethod then
pcall(f62)
end
end
local function f63()
local MathHuge_2 = math.huge
local Character_8 = localPlayer2.Character
local v251
if not Character_8 then
return nil
else
local HumanoidRootPart_2 = Character_8:FindFirstChild("HumanoidRootPart")
if not HumanoidRootPart_2 then
return nil
end
for index46, value53 in ipairs(workspaceService:GetChildren()) do
if value53:IsA("Model") and value53.Name:match("^CLIENT_BALL_%d+$") then
for index47, value54 in ipairs(value53:GetDescendants()) do
if value54:IsA("BasePart") then
local Magnitude_2 = (value54.Position - HumanoidRootPart_2.Position).Magnitude
if Magnitude_2 < MathHuge_2 then
MathHuge_2 = Magnitude_2
v251 = value54
end
break
end
end
end
end
return v251
end
end
local function f64()
v182 = true
if v183 then
return
end
local namecall2
if not (getrawmetatable and setreadonly and getnamecallmethod) then
return
else
local GetRawMetatable_2 = getrawmetatable(game)
namecall2 = GetRawMetatable_2.__namecall
setreadonly(GetRawMetatable_2, false)
function GetRawMetatable_2.__namecall(p139, ...)
local GetNamecallMethod_2 = getnamecallmethod()
local v254 = ...
if p139 == ballService.RF.Interact and GetNamecallMethod_2 == "InvokeServer" then
if type(v254) == "table" and v254.Move == "Spike" and v182 then
local LookVector = currentCamera2.CFrame.LookVector
v254.LookVector = LookVector
v254.Direction = LookVector
if v254.MoveDirection then
v254.MoveDirection = LookVector
end
end
return namecall2(p139, v254)
end
return namecall2(p139, ...)
end
setreadonly(GetRawMetatable_2, true)
v183 = true
return
end
end
local function f65()
for index48, value55 in ipairs(workspaceService:GetChildren()) do
if value55:IsA("Model") and value55.Name:match("^CLIENT_BALL_%d+$") then
local Match = value55.Name:match("%d+")
if Match then
return tonumber(Match)
end
end
end
return nil
end
local function f66()
v182 = false
end
v255 = { enabled = false, side = "Auto", reach = "All" }
local function f67()
v184 = true
if v185 then
return
end
local namecall3
if not (getrawmetatable and setreadonly and getnamecallmethod) then
return
else
local GetRawMetatable_3 = getrawmetatable(game)
namecall3 = GetRawMetatable_3.__namecall
setreadonly(GetRawMetatable_3, false)
function GetRawMetatable_3.__namecall(p140, ...)
local GetNamecallMethod_3 = getnamecallmethod()
local v258 = ...
if p140 == ballService.RF.Interact and GetNamecallMethod_3 == "InvokeServer" then
if type(v258) == "table" and v258.Move == "Spike" and v184 then
if v258.TiltDirection and v258.LookVector then
local TiltDirection = v258.TiltDirection
if math.abs(TiltDirection.X) > 0.01 or math.abs(TiltDirection.Z) > 0.01 then
local LookVector_2 = v258.LookVector
local Vector3_2 = Vector3.new(TiltDirection.X, 0, TiltDirection.Z)
v258.LookVector = Vector3.new(
LookVector_2.X + Vector3_2.X * 0.3, LookVector_2.Y, LookVector_2.Z + Vector3_2.Z * 0.3
).Unit
v258.TiltDirection = Vector3.new(
TiltDirection.X * 1.35, TiltDirection.Y, TiltDirection.Z * 1.35
)
end
end
end
return namecall3(p140, v258)
end
return namecall3(p140, ...)
end
setreadonly(GetRawMetatable_3, true)
v185 = true
return
end
end
local function f68()
v184 = false
end
do
function v255.physics()
local v259, v260 = pcall(require, replicatedStorage.Common.Physics)
return v259 and v260 or nil
end
function v255.bounds()
local Physics = v255.physics()
local map, court
if Physics and Physics._getCourtlines then
local v262, v263 = pcall(Physics._getCourtlines)
if v262 and v263 and v263:IsA("BasePart") then
return v263.Position, v263.Size * 0.5, v263.Position.Y
end
map = workspaceService:FindFirstChild("Map")
court = map and map:FindFirstChild("Court")
if court then
return court.Position, court.Size * 0.5 - Vector3.new(1, 0, 1), court.Position.Y + court.Size.Y * 0.5
end
return nil
end
map = workspaceService:FindFirstChild("Map")
court = map and map:FindFirstChild("Court")
if court then
return court.Position, court.Size * 0.5 - Vector3.new(1, 0, 1), court.Position.Y + court.Size.Y * 0.5
end
return nil
end
function v255.trackBall(p141, p142, p143)
if p143 <= 0 then
return
end
v255.drift = (p141.Position - p142) / p143
end
function v255.origin()
local f63_2 = f63()
local Character_9 = localPlayer2.Character
and localPlayer2.Character:FindFirstChild("HumanoidRootPart")
if not f63_2 then
return Character_9 and Character_9.Position or Vector3.zero
else
local v265 = not Character_9
local drift = v255.drift
if v265 or typeof(drift) ~= "Vector3" or drift.Magnitude < 1 then
return f63_2.Position
else
local Position = f63_2.Position - Character_9.Position
local AssemblyLinearVelocity = drift - Character_9.AssemblyLinearVelocity
local Dot = AssemblyLinearVelocity:Dot(AssemblyLinearVelocity)
if Dot < 1 then
return f63_2.Position
else
local Dot_2 = Position:Dot(AssemblyLinearVelocity)
local MathClamp_3 = math.clamp(-Dot_2 / Dot, 0, 0.45)
return f63_2.Position + drift * MathClamp_3
end
end
end
end
local function f69()
local Character_10 = localPlayer2.Character
and localPlayer2.Character:FindFirstChild("HumanoidRootPart")
local v269 = not Character_10
local v270, v271, v272 = v255.bounds()
local v273
if v269 or not v270 then
return nil
else
local MathMax = math.max(v271.X - 2, 1)
local MathMax_2 = math.max(v271.Z - 2, 1)
local Map = workspaceService:FindFirstChild("Map")
local BallCollideOnly = Map and Map:FindFirstChild("BallCollideOnly")
local Net = BallCollideOnly and BallCollideOnly:FindFirstChild("Net")
local Z = Net and Net.Position.Z or v270.Z
local Value_2 = localPlayer2.Team and localPlayer2.Team:GetAttribute("Index")
if Value_2 == 1 then
v273 = 1
elseif Value_2 == 2 then
v273 = -1
else
v273 = Character_10.Position.Z < Z and 1 or -1
end
local v276 = v270.Z + v273 * MathMax_2
local v277 = v270.X + v273 * MathMax
local v278 = v270.X - v273 * MathMax
local Origin = v255.origin()
local MathAbs = math.abs(Character_10.Position.Z - Z)
local Clamp_2 = 1 - math.clamp(MathAbs / (v271.Z / 3), 0, 1)
v255.lean = Clamp_2
local v282 = v270.Z + v273 * MathMax_2 * 0.3
local reach = v255.reach
local v283 = reach == "Nearest"
local V283 = v283
V283 = v283 or reach ~= "Back" and Clamp_2 > 0
local side = v255.side
if side == "Left" then
return Vector3.new(v277, v272, V283 and v282 or v276)
elseif side == "Right" then
return Vector3.new(v278, v272, V283 and v282 or v276)
else
local v285 = {}
if reach ~= "Nearest" then
v285[#v285 + 1] = { at = Vector3.new(v277, v272, v276), reward = 0 }
v285[#v285 + 1] = { at = Vector3.new(v278, v272, v276), reward = 0 }
end
if V283 then
v285[#v285 + 1] = { at = Vector3.new(v277, v272, v282), reward = 0.45 * Clamp_2 }
v285[#v285 + 1] = { at = Vector3.new(v278, v272, v282), reward = 0.45 * Clamp_2 }
end
local currentCamera3 = workspaceService.CurrentCamera or currentCamera2
local LookVector_3 = currentCamera3 and currentCamera3.CFrame.LookVector
or Character_10.CFrame.LookVector
local Vector3_3 = Vector3.new(LookVector_3.X, 0, LookVector_3.Z)
if Vector3_3.Magnitude < 0.01 then
return v285[1].at
else
local Unit = Vector3_3.Unit
local Physics_2 = v255.physics()
local GetCourtlines = Physics_2 and Physics_2._getCourtlines and Physics_2._getCourtlines()
local v287 = {}
for index50, value56 in ipairs(players:GetPlayers()) do
if value56 ~= localPlayer2
and (not localPlayer2.Team or value56.Team ~= localPlayer2.Team) then
local Character_11 = value56.Character
local Character9 = Character_11
Character9 = Character_11
and value56.Character:FindFirstChild("HumanoidRootPart")
if Character9 then
v287[#v287 + 1] = Vector3.new(
Character9.Position.X, v272, Character9.Position.Z
)
end
end
end
local v288 = {}
for index51, value57 in ipairs(v285) do
local v289 = true
if GetCourtlines and Physics_2.isPositionInCourt then
local v290, v291 = pcall(
Physics_2.isPositionInCourt, value57.at, GetCourtlines, 0, nil
)
v289 = not v290 or v291
end
if v289 then
local Vector3_4 = Vector3.new(value57.at.X - Origin.X, 0, value57.at.Z - Origin.Z)
if Vector3_4.Magnitude > 0.01 then
local Dot_3 = Vector3_4.Unit:Dot(Unit)
v288[#v288 + 1] = { spot = value57.at, dot = Dot_3, reward = value57.reward }
end
end
end
if #v288 == 0 then
return v285[1].at
else
local v292 = nil
for index52, value58 in ipairs(v288) do
if not v292 or value58.dot > v292.dot then
v292 = value58
end
end
local X_2 = v292.spot.X >= v270.X
local spot = nil
local v294 = nil
for index53, value59 in ipairs(v288) do
if value59.spot.X >= v270.X == X_2 then
local v295 = 60
for index54, value60 in ipairs(v287) do
local Magnitude_3 = (value60 - value59.spot).Magnitude
if Magnitude_3 < v295 then
v295 = Magnitude_3
end
end
local MathMin_2 = math.min(v295, 45) / 45 + value59.reward
if not v294 or MathMin_2 > v294 then
v294 = MathMin_2
spot = value59.spot
end
end
end
return spot or v292.spot
end
end
end
end
end
function v255.facing()
local f69_2 = f69()
if not f69_2 then
return nil
else
local Origin_2 = v255.origin()
local Vector3_5 = Vector3.new(f69_2.X - Origin_2.X, 0, f69_2.Z - Origin_2.Z)
local Character_12 = localPlayer2.Character
and localPlayer2.Character:FindFirstChild("HumanoidRootPart")
if Character_12 then
local Map_2 = workspaceService:FindFirstChild("Map")
local BallCollideOnly_2 = Map_2 and Map_2:FindFirstChild("BallCollideOnly")
local Net_2 = BallCollideOnly_2 and BallCollideOnly_2:FindFirstChild("Net")
local Z_2 = Net_2 and Net_2.Position.Z
if Z_2 then
local v299 = Character_12.Position.Z > Z_2 and 1 or -1
if Vector3_5.Z * v299 >= 0 then
Vector3_5 = Vector3.new(
f69_2.X - Character_12.Position.X, 0, f69_2.Z - Character_12.Position.Z
)
end
if Vector3_5.Z * v299 >= 0 then
Vector3_5 = Vector3.new(Vector3_5.X, 0, -v299 * math.max(math.abs(Vector3_5.Z), 1))
end
end
end
if Vector3_5.Magnitude < 0.01 then
return nil
end
return Vector3_5.Unit
end
end
function v255.installAim()
if v255.aimed then
return
end
local namecall4
if not (getrawmetatable and setreadonly and getnamecallmethod) then
return
else
local GetRawMetatable_4 = getrawmetatable(game)
namecall4 = GetRawMetatable_4.__namecall
setreadonly(GetRawMetatable_4, false)
function GetRawMetatable_4.__namecall(p144, ...)
local GetNamecallMethod_4 = getnamecallmethod()
local v302 = { ... }
if p144 == ballService.RF.Interact and GetNamecallMethod_4 == "InvokeServer" then
local v303 = v302[1]
if v255.enabled and type(v303) == "table"
and (v303.Move == "Spike" or v303.Move == "ServeSpike") then
local steer = v255.enabled and v255.steer or nil
if typeof(steer) ~= "Vector3" and currentCamera2 then
steer = currentCamera2.CFrame.LookVector
end
if typeof(steer) == "Vector3" then
local Vector3_6 = Vector3.new(steer.X, 0, steer.Z)
if Vector3_6.Magnitude > 0.01 then
local New_2 = (Vector3_6.Unit - Vector3.new(0, 0.35, 0)).Unit
if v255.enabled then
v303.LookVector = New_2
v303.Direction = New_2
end
end
end
end
return namecall4(p144, v303)
end
return namecall4(p144, unpack(v302))
end
setreadonly(GetRawMetatable_4, true)
v255.aimed = true
return
end
end
end
local namecall5, v304
local function f70()
v186 = true
if v187 then
return
end
if not (getrawmetatable and setreadonly and getnamecallmethod) then
return
end
v304 = getrawmetatable(game)
namecall5 = v304.__namecall
setreadonly(v304, false)
function v304.__namecall(p145, ...)
local GetNamecallMethod_5 = getnamecallmethod()
local v306 = { ... }
if p145 == ballService.RF.Interact and GetNamecallMethod_5 == "InvokeServer" then
local v307 = v306[1]
if type(v307) == "table" and v307.Move == "Spike" and v186 then
v307.Charge = 1
v307.SpecialCharge = 1
v307.HoldDuration = 1
if type(v307.CustomClient) == "table" then
v307.CustomClient.HoldDuration = 1
else
v307.CustomClient = { HoldDuration = 1 }
end
end
return namecall5(p145, unpack(v306))
end
return namecall5(p145, ...)
end
setreadonly(v304, true)
v187 = true
end
local function f71()
v186 = false
end
v308 = {
enabled = false,
gui = nil,
loopThread = nil,
heartbeatLink = nil,
state = {
tp = false,
block = false,
spike = false,
jump = false,
interval = 0.05,
},
jumpState = false,
}
function v308.getRF(p146)
local v309, v310 = pcall(function()
return replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.BallService.RF[p146]
end)
if v309 and v310 then
return v310
else
local v311, v312 = pcall(function()
local Packages = replicatedStorage:FindFirstChild("Packages")
if not Packages then
return nil
else
local Index = Packages:FindFirstChild("_Index")
if not Index then
return nil
end
for v313, v314 in Index:GetChildren() do
if v314.Name:find("knit") then
local Knit = v314:FindFirstChild("knit")
if Knit then
local Services = Knit:FindFirstChild("Services")
local Services_2 = Services
Services_2 = Services and Knit.Services:FindFirstChild("BallService")
if Services_2 then
local RF = Services_2:FindFirstChild("RF")
if RF then
return RF:FindFirstChild(p146)
end
end
end
end
end
return nil
end
end)
return v311 and v312 or nil
end
end
v308.remotes = {
CreateHitbox = v308.getRF("CreateHitbox"),
Interact = v308.getRF("Interact"),
Jump = v308.getRF("Jump"),
UpdateTilt = v308.getRF("UpdateTilt"),
}
function v308.getBall()
for index56, value61 in ipairs(workspaceService:GetDescendants()) do
if typeof(value61.Name) == "string" and value61.Name:sub(1, 12) == "CLIENT_BALL_" then
local IsType = value61:IsA("BasePart") and value61
local BasePart = IsType
BasePart = IsType or value61:FindFirstChildWhichIsA("BasePart", true)
if BasePart then
local Value_3 = value61:GetAttribute("ServerId")
or BasePart:GetAttribute("ServerId") or value61:GetAttribute("Id")
or BasePart:GetAttribute("Id") or tonumber(value61.Name:sub(13))
if Value_3 then
return BasePart, Value_3
end
end
end
end
return nil, 0
end
function v308.getHRP()
local Character_13 = localPlayer2.Character
return Character_13 and Character_13:FindFirstChild("HumanoidRootPart")
end
function v308.timestamp()
local v315, v316 = pcall(function() return workspaceService:GetServerTimeNow() end)
if v315 and typeof(v316) == "number" then
return v316
end
return tick()
end
function v308.buildGUI()
local frame, textBox
if v308.gui then
return
else
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = v176 .. "_Farm"
ScreenGui.ResetOnSpawn = false
hidegui(ScreenGui)
if not ScreenGui.Parent then
ScreenGui.Parent = localPlayer2:WaitForChild("PlayerGui")
end
frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 150, 0, 175)
frame.Position = UDim2.new(0.05, 0, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = ScreenGui
local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = frame
local TextLabel_3 = Instance.new("TextLabel")
TextLabel_3.Size = UDim2.new(1, 0, 0, 22)
TextLabel_3.BackgroundTransparency = 1
TextLabel_3.Text = "Auto Farm"
TextLabel_3.TextColor3 = Color3.fromRGB(238, 240, 248)
TextLabel_3.Font = Enum.Font.GothamBold
TextLabel_3.TextSize = 13
TextLabel_3.Parent = frame
local function f72(p147, p148, p149)
local TextButton = Instance.new("TextButton")
TextButton.Size = UDim2.new(0, 134, 0, 24)
TextButton.Position = UDim2.new(0, 8, 0, p147)
TextButton.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
TextButton.Text = p148 .. " OFF"
TextButton.TextColor3 = Color3.fromRGB(238, 240, 248)
TextButton.TextSize = 12
TextButton.Font = Enum.Font.GothamBold
TextButton.AutoButtonColor = false
TextButton.Parent = frame
local UICorner_2 = Instance.new("UICorner")
UICorner_2.CornerRadius = UDim.new(0, 6)
UICorner_2.Parent = TextButton
TextButton.MouseButton1Click:Connect(function()
v308.state[p149] = not v308.state[p149]
TextButton.Text = p148 .. " " .. (v308.state[p149] and "ON" or "OFF")
TextButton.BackgroundColor3 = v308.state[p149] and Color3.fromRGB(0, 140, 0)
or Color3.fromRGB(55, 55, 55)
end)
end
f72(26, "TP", "tp")
f72(54, "BALL", "block")
f72(82, "SPIKE", "spike")
f72(110, "JUMP", "jump")
textBox = Instance.new("TextBox")
textBox.Size = UDim2.new(0, 134, 0, 24)
textBox.Position = UDim2.new(0, 8, 0, 140)
textBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
textBox.Text = "0.05"
textBox.PlaceholderText = "interval"
textBox.TextColor3 = Color3.fromRGB(238, 240, 248)
textBox.TextSize = 13
textBox.Font = Enum.Font.GothamMedium
textBox.ClearTextOnFocus = false
textBox.Parent = frame
local UICorner_3 = Instance.new("UICorner")
UICorner_3.CornerRadius = UDim.new(0, 6)
UICorner_3.Parent = textBox
textBox:GetPropertyChangedSignal("Text"):Connect(function()
v308.state.interval = tonumber(textBox.Text) or 0.05
end)
v308.gui = ScreenGui
return
end
end
function v308.destroyGUI()
if v308.gui then
v308.gui:Destroy()
v308.gui = nil
end
end
function v308.start()
if v308.enabled then
return
end
v308.enabled = true
v308.buildGUI()
if v308.heartbeatLink then
v308.heartbeatLink:Disconnect()
end
v308.heartbeatLink = runService.Heartbeat:Connect(function()
if not v308.enabled or not v308.state.tp then
return
end
local GetBall = v308.getBall()
local GetHRP = v308.getHRP()
if GetBall and GetHRP then
pcall(function() GetHRP.CFrame = GetBall.CFrame end)
end
end)
f36(v308.heartbeatLink)
v308.loopThread = task.spawn(function()
while v308.enabled do
local interval = v308.state.interval or 0.05
local v319, v320 = v308.getBall()
local GetHRP_2 = v308.getHRP()
local LookVector_4 = currentCamera2 and currentCamera2.CFrame.LookVector
or Vector3.new(0, 0, -1)
local lookVector5 = GetHRP_2 and GetHRP_2.CFrame.LookVector or Vector3.zero
local Vector3_7 = Vector3.new(0, 1, 0)
local Timestamp = v308.timestamp()
if v308.state.block and v320 ~= 0 and v319 and v308.remotes.CreateHitbox
and v308.remotes.Interact then
local Random = "Block" .. math.random(1000000, 9999999)
pcall(function()
v308.remotes.CreateHitbox:InvokeServer({
BallId = v320,
Charge = 1,
Key = Random,
ClientTimestamp = Timestamp,
Move = "Block",
})
end)
pcall(function()
v308.remotes.Interact:InvokeServer({
Charge = 1,
Move = "Block",
SpecialCharge = 0,
TiltDirection = Vector3_7,
BallId = v320,
MoveDirection = lookVector5,
Key = Random,
From = "Client",
LookVector = LookVector_4,
Timestamp = Timestamp,
ClientCanRunSpecial = false,
CustomClient = {},
})
end)
if v308.remotes.UpdateTilt then
pcall(function() v308.remotes.UpdateTilt:InvokeServer(Vector3_7) end)
end
end
if v308.state.spike and v320 ~= 0 and v319 and v308.remotes.Interact then
local Vector3_8 = Vector3.new(LookVector_4.X, 1, LookVector_4.Z)
pcall(function()
v308.remotes.Interact:InvokeServer({
Charge = 1,
Move = "Spike",
SpecialCharge = 0,
TiltDirection = Vector3_8,
LookVector = LookVector_4,
MoveDirection = lookVector5,
ClientCanRunSpecial = false,
From = "Client",
Timestamp = Timestamp,
BallId = v320,
CustomClient = {},
})
end)
if v308.remotes.UpdateTilt then
pcall(function() v308.remotes.UpdateTilt:InvokeServer(Vector3_8) end)
end
end
if v308.state.jump and v308.remotes.Jump then
v308.jumpState = not v308.jumpState
pcall(function() v308.remotes.Jump:InvokeServer(v308.jumpState) end)
end
task.wait(interval)
end
end)
end
function v308.stop()
v308.enabled = false
if v308.heartbeatLink then
v308.heartbeatLink:Disconnect()
v308.heartbeatLink = nil
end
v308.loopThread = nil
v308.state.tp = false
v308.state.block = false
v308.state.spike = false
v308.state.jump = false
v308.jumpState = false
v308.destroyGUI()
end
v323 = {
enabled = false,
connection = nil,
lookVector = nil,
direction = nil,
tilt = nil,
mode = "Nearest",
}
function v323.isSameTeam(p150)
local Team = localPlayer2.Team
if not Team then
return false
end
return p150.Team == Team
end
function v323.getTarget()
local Character_14 = localPlayer2.Character
if not Character_14 then
return nil
else
local HumanoidRootPart_3 = Character_14:FindFirstChild("HumanoidRootPart")
if not HumanoidRootPart_3 then
return nil
else
local v324 = {}
for index57, value62 in ipairs(players:GetPlayers()) do
if value62 ~= localPlayer2 and v323.isSameTeam(value62) then
local Character_15 = value62.Character
if Character_15 then
local HumanoidRootPart_4 = Character_15:FindFirstChild("HumanoidRootPart")
local Humanoid_3 = Character_15:FindFirstChildOfClass("Humanoid")
if HumanoidRootPart_4 and Humanoid_3 and Humanoid_3.Health > 0 then
table.insert(v324, HumanoidRootPart_4)
end
end
end
end
if #v324 == 0 then
return nil
elseif v323.mode == "Random" then
return v324[math.random(1, #v324)]
else
local v325 = nil
local MathHuge_3 = math.huge
for index58, value63 in ipairs(v324) do
local Magnitude_4 = (value63.Position - HumanoidRootPart_3.Position).Magnitude
if Magnitude_4 < MathHuge_3 then
v325 = value63
MathHuge_3 = Magnitude_4
end
end
return v325
end
end
end
end
function v323.calculateDirection()
local Character_16 = localPlayer2.Character
if not Character_16 then
v323.lookVector = nil
v323.direction = nil
v323.tilt = nil
return
else
local HumanoidRootPart_5 = Character_16:FindFirstChild("HumanoidRootPart")
if not HumanoidRootPart_5 then
v323.lookVector = nil
v323.direction = nil
v323.tilt = nil
return
else
local GetTarget = v323.getTarget()
if not GetTarget then
v323.lookVector = nil
v323.direction = nil
v323.tilt = nil
return
else
local Position_2 = HumanoidRootPart_5.Position
local Position_3 = GetTarget.Position
local Vector3_9 = Vector3.new(Position_3.X - Position_2.X, 0, Position_3.Z - Position_2.Z)
if Vector3_9.Magnitude < 0.01 then
v323.lookVector = nil
v323.direction = nil
v323.tilt = nil
return
else
local Unit_2 = Vector3_9.Unit
v323.lookVector = Vector3.new(Unit_2.X, 0, Unit_2.Z)
v323.direction = Vector3.new(Unit_2.X, 0, Unit_2.Z)
v323.tilt = Vector3.new(Unit_2.X, 1, Unit_2.Z)
return
end
end
end
end
end
function v323.fire()
if not v323.lookVector then
return false
end
local f65_2 = f65()
if not f65_2 then
return false
end
pcall(function()
local Interact = ballService.RF.Interact
local Workspace = workspace
Interact:InvokeServer({
Charge = 1,
Move = "JumpSet",
SpecialCharge = 1,
TiltDirection = v323.tilt,
LookVector = v323.lookVector,
Direction = v323.direction,
MoveDirection = Vector3.new(0, 0, 0),
ClientCanRunSpecial = false,
From = "Client",
Timestamp = Workspace:GetServerTimeNow(),
BallId = f65_2,
CustomClient = {},
})
end)
return true
end
function v323.start()
if v323.connection then
return
end
v323.connection = runService.Heartbeat:Connect(function()
if v323.enabled then
v323.calculateDirection()
end
end)
f36(v323.connection)
end
function v323.stop()
if v323.connection then
v323.connection:Disconnect()
v323.connection = nil
end
v323.lookVector = nil
v323.direction = nil
v323.tilt = nil
end
_G.AutoSet = v323
v329 = {
enabled = false,
connection = nil,
namecallOld = nil,
hooked = false,
direction = nil,
targetName = nil,
mode = "Nearest",
}
function v329.isSameTeam(p151)
local Team_2 = localPlayer2.Team
if not Team_2 then
return false
end
return p151.Team == Team_2
end
function v329.getTarget()
local Character_17 = localPlayer2.Character
if not Character_17 then
return nil
else
local HumanoidRootPart_6 = Character_17:FindFirstChild("HumanoidRootPart")
if not HumanoidRootPart_6 then
return nil
else
local v330 = {}
for index59, value64 in ipairs(players:GetPlayers()) do
if value64 ~= localPlayer2 and v329.isSameTeam(value64) then
local Character_18 = value64.Character
if Character_18 then
local HumanoidRootPart_7 = Character_18:FindFirstChild("HumanoidRootPart")
local Humanoid_4 = Character_18:FindFirstChildOfClass("Humanoid")
if HumanoidRootPart_7 and Humanoid_4 and Humanoid_4.Health > 0 then
table.insert(v330, HumanoidRootPart_7)
end
end
end
end
if #v330 == 0 then
return nil
elseif v329.mode == "Random" then
return v330[math.random(1, #v330)]
else
local v331 = nil
local MathHuge_4 = math.huge
for index60, value65 in ipairs(v330) do
local Magnitude_5 = (value65.Position - HumanoidRootPart_6.Position).Magnitude
if Magnitude_5 < MathHuge_4 then
MathHuge_4 = Magnitude_5
v331 = value65
end
end
return v331
end
end
end
end
function v329.calculateDirection()
local Character_19 = localPlayer2.Character
if not Character_19 then
v329.direction = nil
v329.targetName = nil
return
else
local HumanoidRootPart_8 = Character_19:FindFirstChild("HumanoidRootPart")
if not HumanoidRootPart_8 then
v329.direction = nil
v329.targetName = nil
return
else
local GetTarget_2 = v329.getTarget()
if not GetTarget_2 then
v329.direction = nil
v329.targetName = nil
return
else
local Position_4 = HumanoidRootPart_8.Position
local Position_5 = GetTarget_2.Position
local Vector3_10 = Vector3.new(Position_5.X - Position_4.X, 0, Position_5.Z - Position_4.Z)
if Vector3_10.Magnitude < 0.01 then
v329.direction = nil
v329.targetName = nil
return
end
v329.direction = Vector3_10.Unit
v329.targetName = GetTarget_2.Parent.Name
return
end
end
end
end
function v329.start()
if not ballService then
return
end
if v329.connection then
return
end
v329.connection = runService.Heartbeat:Connect(function()
if v329.enabled then
v329.calculateDirection()
end
end)
f36(v329.connection)
if v329.hooked then
return
end
if not (getrawmetatable and setreadonly and getnamecallmethod) then
return
else
local GetRawMetatable_5 = getrawmetatable(game)
v329.namecallOld = GetRawMetatable_5.__namecall
setreadonly(GetRawMetatable_5, false)
function GetRawMetatable_5.__namecall(p152, ...)
local GetNamecallMethod_6 = getnamecallmethod()
local v335 = ...
if v329.enabled and p152 == ballService.RF.Interact and GetNamecallMethod_6 == "InvokeServer" then
if type(v335) == "table" and v335.Move == "JumpSet" then
if v329.direction then
v335.LookVector = Vector3.new(v329.direction.X, 0, v329.direction.Z)
v335.TiltDirection = Vector3.new(v329.direction.X, 1, v329.direction.Z)
v335.MoveDirection = Vector3.new(0, 0, 0)
end
end
return v329.namecallOld(p152, v335)
end
return v329.namecallOld(p152, ...)
end
setreadonly(GetRawMetatable_5, true)
v329.hooked = true
return
end
end
function v329.stop()
if v329.connection then
v329.connection:Disconnect()
v329.connection = nil
end
v329.direction = nil
v329.targetName = nil
end
_G.AimSet = v329
v336 = { lastCount = 0 }
function v336.cleanName(p153)
return p153:gsub("^DFInt", ""):gsub("^DFFlag", ""):gsub("^FFFlag", ""):gsub("^FFlag", ""):gsub(
"^FInt", ""
):gsub(
"^FString", ""
):gsub(
"^FLog", ""
)
end
function v336.apply(p154)
local v337
if type(setfflag) ~= "function" then
v174:Notify("setfflag is not supported in this executor")
return 0
else
local v338, v339 = pcall(function() return httpService:JSONDecode(p154) end)
if not v338 or type(v339) ~= "table" then
v174:Notify("Invalid JSON")
return 0
else
v337 = 0
local count2 = 0
for key8, value66 in pairs(v339) do
local Key8 = key8
local Value66 = value66
count2 = count2 + 1
if count2 % 15 == 0 then
task.wait()
end
pcall(function()
local CleanName = v336.cleanName(Key8)
local v343
if type(getfflag) == "function" then
v343 = getfflag(CleanName)
end
if v343 ~= nil or type(getfflag) ~= "function" then
setfflag(CleanName, tostring(Value66))
v337 = v337 + 1
end
end)
end
v336.lastCount = v337
v174:Notify("Applied " .. v337 .. " fflag(s)")
return v337
end
end
end
function v336.example()
return [[
{
  "DFIntTaskSchedulerTargetFps": "9999",
  "FFlagDebugGraphicsDisableDirect3D11": "True"
}]]
end
local v344 = {
active = false,
links = {},
damped = {},
paused = {},
loud = {
[Enum.AnimationPriority.Action] = true,
[Enum.AnimationPriority.Action2] = true,
[Enum.AnimationPriority.Action3] = true,
[Enum.AnimationPriority.Action4] = true,
},
}
function v344.gag(p155)
if type(getconnections) ~= "function" then
return
else
local v345, v346 = pcall(getconnections, p155)
if not v345 or type(v346) ~= "table" then
return
end
for index61, value67 in ipairs(v346) do
local Value67 = value67
pcall(function()
if Value67.Enabled ~= false then
Value67:Disable()
v344.paused[#v344.paused + 1] = Value67
end
end)
end
return
end
end
function v344.quiet(p156)
if not p156:IsA("Sound") then
return
end
v344.damped[#v344.damped + 1] = { inst = p156, level = p156.Volume }
pcall(function()
p156.Volume = 0
p156:Stop()
end)
end
function v344.start()
if v344.active then
return
else
v344.active = true
v344.gag(effects.OnClientEvent)
v344.gag(effect.OnClientEvent)
v344.animUntil = os.clock() + 0.2
local Character_20 = localPlayer2.Character
local Character17 = Character_20
and Character_20:FindFirstChildWhichIsA("Animator", true)
if Character17 then
for index62, value68 in ipairs(Character17:GetPlayingAnimationTracks()) do
end
local AnimationPlayed = Character17.AnimationPlayed
v344.links[#v344.links + 1] = AnimationPlayed:Connect(function(p157)
if not v344.active or os.clock() > v344.animUntil then
return
end
end)
end
for index63, value69 in ipairs({ workspaceService, soundService, Character_20 }) do
if value69 then
local DescendantAdded = value69.DescendantAdded
v344.links[#v344.links + 1] = DescendantAdded:Connect(function(p158)
if v344.active then
v344.quiet(p158)
end
end)
end
end
return
end
end
function v344.stop()
if not v344.active then
return
end
v344.active = false
for index64, value70 in ipairs(v344.links) do
local Value70 = value70
pcall(function() Value70:Disconnect() end)
end
v344.links = {}
for index65, value71 in ipairs(v344.paused) do
local Value71 = value71
pcall(function() Value71:Enable() end)
end
v344.paused = {}
for index66, value72 in ipairs(v344.damped) do
local Value72 = value72
if Value72.inst.Parent then
pcall(function() Value72.inst.Volume = Value72.level end)
end
end
v344.damped = {}
end
local function f73()
local Character_21 = localPlayer2.Character
and localPlayer2.Character:FindFirstChild("HumanoidRootPart")
local v351
if not Character_21 then
return nil
else
local v352, v353, v354 = v255.bounds()
if not v352 then
return nil
else
local Map_3 = workspaceService:FindFirstChild("Map")
local BallCollideOnly_3 = Map_3 and Map_3:FindFirstChild("BallCollideOnly")
local Net_3 = BallCollideOnly_3 and BallCollideOnly_3:FindFirstChild("Net")
local Z_3 = Net_3 and Net_3.Position.Z or v352.Z
local v355 = Net_3 and Net_3.Position.Y + Net_3.Size.Y * 0.5 or v354
local Value_4 = localPlayer2.Team and localPlayer2.Team:GetAttribute("Index")
if Value_4 == 1 then
v351 = 1
elseif Value_4 == 2 then
v351 = -1
else
v351 = Character_21.Position.Z < Z_3 and 1 or -1
end
local f63_3 = f63()
local Position_6 = f63_3 and f63_3.Position
local Position7 = Position_6
Position7 = Position_6 or Character_21.Position + Vector3.new(0, 6, 0)
local MathAbs_2 = math.abs(Z_3 - Position7.Z)
local MathMax_3 = math.max(MathAbs_2, 2)
local MathClamp_4 = math.clamp(0.45 * (Position7.Y - v355) / MathMax_3, -0.05, 0.3)
local MathMax_4 = math.max(v353.Z - 2, 1)
local Vector3_11 = Vector3.new(
v352.X + (Position7.X - v352.X) * 0.25, v354, v352.Z + v351 * MathMax_4 * 0.55
)
local Vector3_12 = Vector3.new(Vector3_11.X - Position7.X, 0, Vector3_11.Z - Position7.Z)
if Vector3_12.Magnitude < 0.01 then
return nil
end
return (Vector3_12.Unit - Vector3.new(0, MathClamp_4, 0)).Unit
end
end
end
local v362 = { steer = nil, expiry = 0, hooked = false }
local connect3
local function f74()
if connect3 then
connect3:Disconnect()
connect3 = nil
end
v196 = false
end
function v362.install()
if v362.hooked then
return
end
local namecall6
if not (getrawmetatable and setreadonly and getnamecallmethod) then
return
else
local GetRawMetatable_6 = getrawmetatable(game)
namecall6 = GetRawMetatable_6.__namecall
setreadonly(GetRawMetatable_6, false)
function GetRawMetatable_6.__namecall(p159, ...)
local v364 = { ... }
local GetNamecallMethod_7 = getnamecallmethod()
if p159 == ballService.RF.Interact and GetNamecallMethod_7 == "InvokeServer" then
local v366 = v364[1]
local steer2 = v362.steer
if type(v366) == "table" and typeof(steer2) == "Vector3" and os.clock() < v362.expiry then
if v366.Move == "Spike" or v366.Move == "ServeSpike" then
v366.LookVector = steer2
v366.Direction = steer2
local Vector3_13 = Vector3.new(steer2.X, 0, steer2.Z)
if typeof(v366.TiltDirection) == "Vector3" and Vector3_13.Magnitude > 0.01 then
local Vector3_14 = Vector3.new(v366.TiltDirection.X, 0, v366.TiltDirection.Z).Magnitude
if Vector3_14 > 0.05 then
local v367 = Vector3_13.Unit * Vector3_14
v366.TiltDirection = Vector3.new(v367.X, v366.TiltDirection.Y, v367.Z)
end
end
end
end
return namecall6(p159, v366)
end
return namecall6(p159, unpack(v364))
end
setreadonly(GetRawMetatable_6, true)
v362.hooked = true
return
end
end
local function f75()
local v368
if not v188 then
return
elseif not firesignal then
return
else
local DoMove = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.BallService.RE.DoMove
v344.start()
v368 = v178
v178 = true
f39(300)
local f73_2 = f73() or currentCamera2.CFrame.LookVector
v362.steer = f73_2
v362.expiry = os.clock() + 0.8
v362.install()
firesignal(DoMove.OnClientEvent, "Spike", false, false, f73_2)
task.spawn(function()
task.wait(0.3)
v178 = v368
if v368 then
f39(v179)
else
f37()
end
v344.stop()
end)
return
end
end
local function f76()
if connect3 then
return
end
local DoMove_2 = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.BallService.RE.DoMove
connect3 = userInputService.JumpRequest:Connect(function()
if v196 then
task.wait(0.03)
if firesignal then
firesignal(DoMove_2.OnClientEvent, "Spike", false, false)
end
end
end)
v196 = true
end
do
local function f77()
local ScreenGui_2 = Instance.new("ScreenGui")
ScreenGui_2.Name = v176
hidegui(ScreenGui_2)
ScreenGui_2.ResetOnSpawn = false
textButton2 = Instance.new("TextButton")
textButton2.Size = UDim2.new(0, 50, 0, 50)
textButton2.Position = UDim2.new(0.5, -25, 0.85, -25)
textButton2.BackgroundColor3 = Color3.fromRGB(255, 165, 0)
textButton2.Text = "Spike"
textButton2.TextColor3 = Color3.fromRGB(255, 255, 255)
textButton2.TextScaled = true
textButton2.Font = Enum.Font.GothamBold
textButton2.Parent = ScreenGui_2
textButton2.BackgroundTransparency = 0.2
textButton2.BorderSizePixel = 0
textButton2.Selectable = false
local UICorner_4 = Instance.new("UICorner")
UICorner_4.CornerRadius = UDim.new(1, 0)
UICorner_4.Parent = textButton2
local v369 = false
local position8, position9
textButton2.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1
or input.UserInputType == Enum.UserInputType.Touch then
v369 = true
position8 = input.Position
position9 = textButton2.Position
input.Changed:Connect(function()
if input.UserInputState == Enum.UserInputState.End then
v369 = false
end
end)
end
end)
textButton2.InputChanged:Connect(function(input2)
if v369
and (input2.UserInputType == Enum.UserInputType.MouseMovement
or input2.UserInputType == Enum.UserInputType.Touch) then
local v370 = input2.Position - position8
textButton2.Position = UDim2.new(
position9.X.Scale, position9.X.Offset + v370.X, position9.Y.Scale,
position9.Y.Offset + v370.Y
)
end
end)
textButton2.MouseButton1Click:Connect(function() f75() end)
textButton2.Visible = false
return textButton2
end
textButton2 = f77()
f36(userInputService.JumpRequest:Connect(function()
if not v224 and not v225 then
return
end
local Character_22 = localPlayer2.Character
local v371
if not Character_22 or not Character_22.PrimaryPart then
return
elseif os.clock() - (v228.__kazanaAt or 0) < 0.35 then
return
else
v228.__kazanaAt = os.clock()
v371 = v225
local Effects_2 = replicatedStorage.Assets:FindFirstChild("Effects")
local Effects3 = Effects_2
and Effects_2:FindFirstChild(v371 and "KazanaWhite" or "KazanaBlue")
if not Effects3 then
return
end
v2090 = getthreadidentity and getthreadidentity()
pcall(function()
require(Effects3)(Character_22)
require(replicatedStorage.Tools.Sound).fromName(v371 and "Kazana_White" or "Kazana_Blue")({})
end)
return
end
end))
end
local f78
local function f79()
if not v191 then
return
else
local Character_23 = localPlayer2.Character
if not Character_23 then
return
else
local HumanoidRootPart_9 = Character_23:FindFirstChild("HumanoidRootPart")
if not HumanoidRootPart_9 then
return
else
local v372 = 10
local unit4 = nil
local f63_4 = f63()
if f63_4 then
local Vector3_15 = Vector3.new(
f63_4.Position.X - HumanoidRootPart_9.Position.X, 0,
f63_4.Position.Z - HumanoidRootPart_9.Position.Z
)
if Vector3_15.Magnitude > 0.01 then
unit4 = Vector3_15.Unit
v372 = math.clamp(Vector3_15.Magnitude - 1, 0, 16)
end
end
if not unit4 then
local LookVector_5 = currentCamera2.CFrame.LookVector
unit4 = Vector3.new(LookVector_5.X, 0, LookVector_5.Z).Unit
end
f78(unit4)
tweenService:Create(HumanoidRootPart_9, TweenInfo.new(0.2, Enum.EasingStyle.Linear), {
CFrame = CFrame.new(HumanoidRootPart_9.Position + unit4 * v372)
* CFrame.Angles(0, math.rad(HumanoidRootPart_9.Orientation.Y), 0),
}):Play()
return
end
end
end
end
function f78(direction)
local v374 = getthreadidentity and getthreadidentity()
pcall(function()
require(replicatedStorage.Content.Effect):Play("KuraiDashFX")({
Player = localPlayer2,
Direction = direction,
})
end)
end
local function f80()
local ScreenGui_3 = Instance.new("ScreenGui")
ScreenGui_3.Name = v176
hidegui(ScreenGui_3)
ScreenGui_3.ResetOnSpawn = false
textButton3 = Instance.new("TextButton")
textButton3.Size = UDim2.new(0, 50, 0, 50)
textButton3.Position = UDim2.new(0.15, -25, 0.8, -25)
textButton3.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
textButton3.Text = "Dash"
textButton3.TextColor3 = Color3.fromRGB(255, 255, 255)
textButton3.TextScaled = true
textButton3.Font = Enum.Font.GothamBold
textButton3.Parent = ScreenGui_3
textButton3.BackgroundTransparency = 0.2
textButton3.BorderSizePixel = 0
textButton3.Selectable = false
local UICorner_5 = Instance.new("UICorner")
UICorner_5.CornerRadius = UDim.new(1, 0)
UICorner_5.Parent = textButton3
local v375 = false
local position10, position11
textButton3.InputBegan:Connect(function(input3)
if input3.UserInputType == Enum.UserInputType.MouseButton1
or input3.UserInputType == Enum.UserInputType.Touch then
v375 = true
position10 = input3.Position
position11 = textButton3.Position
input3.Changed:Connect(function()
if input3.UserInputState == Enum.UserInputState.End then
v375 = false
end
end)
end
end)
textButton3.InputChanged:Connect(function(input4)
if v375
and (input4.UserInputType == Enum.UserInputType.MouseMovement
or input4.UserInputType == Enum.UserInputType.Touch) then
local v376 = input4.Position - position10
textButton3.Position = UDim2.new(
position11.X.Scale, position11.X.Offset + v376.X, position11.Y.Scale,
position11.Y.Offset + v376.Y
)
end
end)
textButton3.MouseButton1Click:Connect(f79)
textButton3.Visible = false
return textButton3
end
local function f81()
if not ballService then
return
else
local f65_3 = f65()
if not f65_3 then
return
else
local Vector3_16 = Vector3.new(0, -1, 0)
local Interact_2 = ballService.RF.Interact
if Interact_2 then
Interact_2:InvokeServer({
Charge = 1,
Move = "Block",
SpecialCharge = 0,
TiltDirection = Vector3.new(-0.1260179579258, 1, 0.99202799797058),
LookVector = Vector3_16,
MoveDirection = Vector3.new(0, 0, 0),
ClientCanRunSpecial = false,
From = "Client",
BallId = f65_3,
Timestamp = tick(),
CustomClient = {},
})
end
return
end
end
end
f80()
local function f82()
local ScreenGui_4 = Instance.new("ScreenGui")
ScreenGui_4.Name = v176
hidegui(ScreenGui_4)
ScreenGui_4.ResetOnSpawn = false
textButton4 = Instance.new("TextButton")
textButton4.Size = UDim2.new(0, 50, 0, 50)
textButton4.Position = UDim2.new(0.35, -25, 0.8, -25)
textButton4.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
textButton4.Text = "Stop"
textButton4.TextColor3 = Color3.fromRGB(255, 255, 255)
textButton4.TextScaled = true
textButton4.Font = Enum.Font.GothamBold
textButton4.Parent = ScreenGui_4
textButton4.BackgroundTransparency = 0.2
textButton4.BorderSizePixel = 0
textButton4.Selectable = false
local UICorner_6 = Instance.new("UICorner")
UICorner_6.CornerRadius = UDim.new(1, 0)
UICorner_6.Parent = textButton4
local v378 = false
local position12, position13
textButton4.InputBegan:Connect(function(input5)
if input5.UserInputType == Enum.UserInputType.MouseButton1
or input5.UserInputType == Enum.UserInputType.Touch then
v378 = true
position12 = input5.Position
position13 = textButton4.Position
input5.Changed:Connect(function()
if input5.UserInputState == Enum.UserInputState.End then
v378 = false
end
end)
end
end)
textButton4.InputChanged:Connect(function(input6)
if v378
and (input6.UserInputType == Enum.UserInputType.MouseMovement
or input6.UserInputType == Enum.UserInputType.Touch) then
local v379 = input6.Position - position12
textButton4.Position = UDim2.new(
position13.X.Scale, position13.X.Offset + v379.X, position13.Y.Scale,
position13.Y.Offset + v379.Y
)
end
end)
textButton4.MouseButton1Click:Connect(function() f81() end)
textButton4.Visible = v189
return textButton4
end
do
local function f83()
local v380 = {
enabled = false,
move = "Auto",
netRange = 9,
lateral = 14,
reach = 16,
delay = 0.05,
cooldown = 0.5,
autoJump = true,
}
local v381 = false
local v382 = 0
local function f84(p160)
local v383 = getthreadidentity and getthreadidentity()
return (pcall(p160))
end
local v384, gameController
local function f85()
if v384 and gameController then
return true
end
f84(function()
v384 = require(replicatedFirst.Controllers.GameController.Handlers)
gameController = require(replicatedStorage.Packages.Knit).GetController("GameController")
end)
return v384 ~= nil and gameController ~= nil
end
local function f86()
local Tagged = collectionService:GetTagged("Net")[1]
if Tagged and Tagged:IsA("BasePart") then
return Tagged
else
local Map_4 = workspaceService:FindFirstChild("Map")
local BallCollideOnly_4 = Map_4 and Map_4:FindFirstChild("BallCollideOnly")
return BallCollideOnly_4 and BallCollideOnly_4:FindFirstChild("Net")
end
end
local function f87(p161, p162)
local Team_3 = localPlayer2.Team
local Value_5 = Team_3 and Team_3:GetAttribute("Index")
if Value_5 == 1 then
return -1
end
if Value_5 == 2 then
return 1
end
return p161.Position.Z >= p162 and 1 or -1
end
local function f88(p163, p164)
local Z_4 = p164.Position.Z
local v386 = p164.Position.Y + p164.Size.Y * 0.5
local f87_2 = f87(p163, Z_4)
local v388 = (p163.Position.Z - Z_4) * f87_2
if v388 < 0 or v388 > v380.netRange then
return nil
else
local f63_5 = f63()
if not f63_5 then
return nil
elseif f63_5.Position.Y < v386 - 3 then
return nil
elseif math.abs(f63_5.Position.Z - Z_4) > v380.netRange + 6 then
return nil
elseif math.abs(f63_5.Position.X - p163.Position.X) > v380.lateral then
return nil
else
local Team_4 = localPlayer2.Team
for index69, value73 in ipairs(players:GetPlayers()) do
if value73 ~= localPlayer2 and (Team_4 == nil or value73.Team ~= Team_4) then
local Character_24 = value73.Character
local Character20 = Character_24
Character20 = Character_24
and Character_24:FindFirstChild("HumanoidRootPart")
if Character20 and Character_24:GetAttribute("Jumping") then
local v390 = (Character20.Position.Z - Z_4) * f87_2
if v390 < 0 and -v390 <= v380.netRange + 4
and (f63_5.Position - Character20.Position).Magnitude <= v380.reach
and math.abs(Character20.Position.X - p163.Position.X) <= v380.lateral then
return f63_5, Z_4, f87_2
end
end
end
end
return nil
end
end
end
local function f89(p165, p166, p167)
if v380.move ~= "Auto" then
return v380.move
end
if (p165.Position.Z - p166) * p167 > 0 then
return "Spike"
end
return "Block"
end
local function f90(actionName)
if not f85() then
return
end
local States = v384.States
if States.IsBusy:get() or States.IsStunned:get() or States.IsServing:get() then
return
end
if not States.IsPlaying:get() then
return
end
if replicatedStorage:GetAttribute("ServedByTeam") then
return
end
v381 = true
task.spawn(function()
if v380.autoJump and not States.IsJumping:get() then
f84(function() gameController:PerformJump() end)
end
if v380.delay > 0 then
task.wait(v380.delay)
end
f84(function()
gameController:DoMove({
ActionName = actionName,
IsAerial = true,
InputState = Enum.UserInputState.Begin,
Metadata = {},
})
end)
v382 = os.clock()
v381 = false
end)
end
f36(runService.Heartbeat:Connect(function()
if not v380.enabled or v381 then
return
elseif os.clock() - v382 < v380.cooldown then
return
else
local Character_25 = localPlayer2.Character
local Character21 = Character_25
and Character_25:FindFirstChild("HumanoidRootPart")
if not Character21 then
return
else
local f86_2 = f86()
if not f86_2 then
return
else
local v392, v393, v394 = f88(Character21, f86_2)
if not v392 then
return
end
f90(f89(v392, v393, v394))
return
end
end
end
end))
return { state = v380 }
end
v395 = f83()
end
local f91
local function f92()
local unit5
if not ballService then
return
else
local f65_4 = f65()
if not f65_4 then
return
else
local f91_2 = f91()
if not f91_2 then
return
else
local HumanoidRootPart_10 = f91_2.Character:FindFirstChild("HumanoidRootPart")
local Character_26 = localPlayer2.Character
and localPlayer2.Character:FindFirstChild("HumanoidRootPart")
if not HumanoidRootPart_10 or not Character_26 then
return
else
local Unit_3 = (HumanoidRootPart_10.Position - Character_26.Position).Unit
local Vector3_17 = Vector3.new(Unit_3.X, 1, Unit_3.Z)
local Vector3_18 = Vector3.new(Unit_3.X, 0, Unit_3.Z)
if Vector3_18.Magnitude > 0 then
unit5 = Vector3_18.Unit
else
unit5 = Vector3.new(0.1756955832243, 9.2147594443759e-8, -0.98444455862045)
end
local Interact_3 = ballService.RF.Interact
if Interact_3 then
Interact_3:InvokeServer({
Charge = 1,
Move = "JumpSet",
SpecialCharge = 0.99999963647062,
TiltDirection = Vector3_17,
LookVector = unit5,
MoveDirection = Vector3.new(0, 0, 0),
ClientCanRunSpecial = false,
From = "Client",
Timestamp = tick(),
BallId = f65_4,
CustomClient = {},
})
end
return
end
end
end
end
end
function f91()
local MathHuge_5 = math.huge
local Character_27 = localPlayer2.Character
and localPlayer2.Character:FindFirstChild("HumanoidRootPart")
if not Character_27 then
return nil
end
local v398
for index70, value74 in ipairs(players:GetPlayers()) do
if value74 ~= localPlayer2 and value74.Team == localPlayer2.Team then
local Character_28 = value74.Character
if Character_28 then
local HumanoidRootPart_11 = Character_28:FindFirstChild("HumanoidRootPart")
if HumanoidRootPart_11 then
local Magnitude_6 = (HumanoidRootPart_11.Position - Character_27.Position).Magnitude
if Magnitude_6 < MathHuge_5 then
MathHuge_5 = Magnitude_6
v398 = value74
end
end
end
end
end
return v398
end
local function f93()
local ScreenGui_5 = Instance.new("ScreenGui")
ScreenGui_5.Name = v176
hidegui(ScreenGui_5)
ScreenGui_5.ResetOnSpawn = false
textButton5 = Instance.new("TextButton")
textButton5.Size = UDim2.new(0, 50, 0, 50)
textButton5.Position = UDim2.new(0.65, -25, 0.8, -25)
textButton5.BackgroundColor3 = Color3.fromRGB(50, 150, 255)
textButton5.Text = "Aim"
textButton5.TextColor3 = Color3.fromRGB(255, 255, 255)
textButton5.TextScaled = true
textButton5.Font = Enum.Font.GothamBold
textButton5.Parent = ScreenGui_5
textButton5.BackgroundTransparency = 0.2
textButton5.BorderSizePixel = 0
textButton5.Selectable = false
local UICorner_7 = Instance.new("UICorner")
UICorner_7.CornerRadius = UDim.new(1, 0)
UICorner_7.Parent = textButton5
local v399 = false
local position14, position15
textButton5.InputBegan:Connect(function(input7)
if input7.UserInputType == Enum.UserInputType.MouseButton1
or input7.UserInputType == Enum.UserInputType.Touch then
v399 = true
position14 = input7.Position
position15 = textButton5.Position
input7.Changed:Connect(function()
if input7.UserInputState == Enum.UserInputState.End then
v399 = false
end
end)
end
end)
textButton5.InputChanged:Connect(function(input8)
if v399
and (input8.UserInputType == Enum.UserInputType.MouseMovement
or input8.UserInputType == Enum.UserInputType.Touch) then
local v400 = input8.Position - position14
textButton5.Position = UDim2.new(
position15.X.Scale, position15.X.Offset + v400.X, position15.Y.Scale,
position15.Y.Offset + v400.Y
)
end
end)
textButton5.MouseButton1Click:Connect(function() f92() end)
textButton5.Visible = v190
return textButton5
end
do
f36(runService.RenderStepped:Connect(function()
if not v199 then
if bodyVelocity then
bodyVelocity:Destroy()
bodyVelocity = nil
end
return
else
local Character_29 = localPlayer2.Character
local Humanoid_5 = Character_29 and Character_29:FindFirstChildOfClass("Humanoid")
local Character23 = Character_29
Character23 = Character_29 and Character_29:FindFirstChild("HumanoidRootPart")
local v401 = not Humanoid_5
local HumanoidRootPart21 = Character23
if v401 or not HumanoidRootPart21 then
return
else
if not bodyVelocity or bodyVelocity.Parent ~= HumanoidRootPart21 then
if bodyVelocity then
bodyVelocity:Destroy()
end
bodyVelocity = Instance.new("BodyVelocity")
bodyVelocity.Name = v176
bodyVelocity.MaxForce = Vector3.zero
bodyVelocity.Velocity = Vector3.zero
bodyVelocity.P = 12500
bodyVelocity.Parent = HumanoidRootPart21
end
local MoveDirection = Humanoid_5.MoveDirection
if MoveDirection.Magnitude == 0 then
if v228.__controls == nil then
local v403, v404 = pcall(function()
return require(localPlayer2.PlayerScripts.PlayerModule):GetControls()
end)
v228.__controls = v403 and v404 or false
end
if v228.__controls then
local v405, vectorToWorldSpace = pcall(
v228.__controls.GetMoveVector, v228.__controls
)
if v405 and typeof(vectorToWorldSpace) == "Vector3"
and vectorToWorldSpace.Magnitude > 0 then
local CurrentCamera_2 = workspaceService.CurrentCamera
if CurrentCamera_2 then
vectorToWorldSpace = CurrentCamera_2.CFrame:VectorToWorldSpace(vectorToWorldSpace)
end
MoveDirection = Vector3.new(vectorToWorldSpace.X, 0, vectorToWorldSpace.Z)
end
end
end
if Humanoid_5.FloorMaterial == Enum.Material.Air and MoveDirection.Magnitude > 0 then
bodyVelocity.MaxForce = Vector3.new(math.huge, 0, math.huge)
bodyVelocity.Velocity = MoveDirection.Unit * v200
else
bodyVelocity.MaxForce = Vector3.zero
bodyVelocity.Velocity = Vector3.zero
end
return
end
end
end))
local function f94(p168)
if not p168.Character or v194[p168] then
return
else
local Color3_3 = Color3.fromRGB(255, 72, 72)
local Highlight = Instance.new("Highlight")
Highlight.Name = v176
Highlight.Adornee = p168.Character
Highlight.FillColor = Color3_3
Highlight.FillTransparency = 0.72
Highlight.OutlineTransparency = 0
Highlight.OutlineColor = Color3_3
Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
Highlight.Parent = p168.Character
v194[p168] = Highlight
return
end
end
local function f95(p169)
if p169 == localPlayer2 then
return false
end
if not p169.Team or not localPlayer2.Team then
return false
end
return p169.Team ~= localPlayer2.Team
end
local function f97(p170)
if v195[p170] then
for key9, value75 in pairs(v195[p170]) do
value75:Disconnect()
end
v195[p170] = nil
end
f96(p170)
end
function f96(p171)
if v194[p171] then
v194[p171]:Destroy()
v194[p171] = nil
end
end
local function f98(p172)
if p172 == localPlayer2 then
return
else
local function f99(p173)
f97(p172)
local Humanoid_6 = p173:WaitForChild("Humanoid", 3)
if not Humanoid_6 or not p173:FindFirstChild("Head") then
return
else
local Connection_2 = Humanoid_6.StateChanged:Connect(function(p174, p175)
if not v193 or not f95(p172) then
f96(p172)
return
end
if p175 == Enum.HumanoidStateType.Jumping or p175 == Enum.HumanoidStateType.Freefall then
f94(p172)
elseif p175 == Enum.HumanoidStateType.Landed
or p175 == Enum.HumanoidStateType.Running then
f96(p172)
end
end)
local Connection_3 = runService.Heartbeat:Connect(function()
if not v193 or not p172.Character or not f95(p172) then
f96(p172)
return
else
local GetState = Humanoid_6:GetState()
if GetState == Enum.HumanoidStateType.Jumping
or GetState == Enum.HumanoidStateType.Freefall then
f94(p172)
else
f96(p172)
end
return
end
end)
v195[p172] = { f36(Connection_2), f36(Connection_3) }
return
end
end
if p172.Character then
f99(p172.Character)
end
f36(p172.CharacterAdded:Connect(f99))
return
end
end
for index71, value76 in ipairs(players:GetPlayers()) do
f98(value76)
end
f36(players.PlayerAdded:Connect(f98))
end
local function f100()
v197 = false
end
local namecall7, v406
local function f101()
v197 = true
if v198 then
return
end
if not (getrawmetatable and setreadonly and getnamecallmethod) then
return
end
v406 = getrawmetatable(game)
namecall7 = v406.__namecall
setreadonly(v406, false)
function v406.__namecall(p176, ...)
local GetNamecallMethod_8 = getnamecallmethod()
local v408 = p176 == serve
local V408 = v408
local v410 = { ... }
if v408 then
V408 = GetNamecallMethod_8 == "InvokeServer" and v197
end
if V408 then
v410[2] = 5
return namecall7(p176, unpack(v410))
end
return namecall7(p176, ...)
end
setreadonly(v406, true)
v198 = true
end
local connect6
local function f102()
local primaryPart, humanoid6, metadata, gameController2, v411
if not v192 then
return
else
local Character_30 = localPlayer2.Character
if not Character_30 or not Character_30.PrimaryPart then
return
end
primaryPart = Character_30.PrimaryPart
humanoid6 = Character_30:FindFirstChildOfClass("Humanoid")
if not humanoid6 or humanoid6.Health <= 0 then
return
end
metadata = { Acceleration = -10000, TerminalVelocity = -300, Duration = 2 }
gameController2 = nil
v2368 = getthreadidentity and getthreadidentity()
pcall(function()
local Module_2 = require(replicatedStorage.Content.Ability.LeadFeet)
if type(Module_2) == "table" and type(Module_2.Metadata) == "table" then
metadata = Module_2.Metadata
end
gameController2 = require(replicatedStorage.Packages.Knit).GetController("GameController")
if gameController2 then
gameController2.IsBusy:set(false)
end
require(replicatedStorage.Content.Effect):Play("LeadFeetFX")({ Player = localPlayer2 })
require(replicatedFirst.Controllers.GameController.Actions.Move.Jump).stop()
if gameController2 then
gameController2.IsBusy:set(true)
end
end)
if connect6 then
connect6:Disconnect()
connect6 = nil
end
v411 = os.clock() + (metadata.Duration or 2)
connect6 = runService.Heartbeat:Connect(function(delta)
if not primaryPart.Parent or humanoid6.FloorMaterial ~= Enum.Material.Air
or os.clock() >= v411 then
if gameController2 then
gameController2.IsBusy:set(false)
end
if connect6 then
connect6:Disconnect()
connect6 = nil
end
return
else
local AssemblyLinearVelocity_2 = primaryPart.AssemblyLinearVelocity
local MathMax_5 = math.max(AssemblyLinearVelocity_2.Y
+ (metadata.Acceleration or -10000) * delta, metadata.TerminalVelocity or -300)
primaryPart.AssemblyLinearVelocity = Vector3.new(
AssemblyLinearVelocity_2.X, MathMax_5, AssemblyLinearVelocity_2.Z
)
return
end
end)
return
end
end
do
local function f103()
local ScreenGui_6 = Instance.new("ScreenGui")
ScreenGui_6.Name = v176
hidegui(ScreenGui_6)
ScreenGui_6.ResetOnSpawn = false
textButton6 = Instance.new("TextButton")
textButton6.Size = UDim2.new(0, 50, 0, 50)
textButton6.Position = UDim2.new(0.25, -25, 0.8, -25)
textButton6.BackgroundColor3 = Color3.fromRGB(0, 255, 200)
textButton6.Text = "LF"
textButton6.TextColor3 = Color3.fromRGB(255, 255, 255)
textButton6.TextScaled = true
textButton6.Font = Enum.Font.GothamBold
textButton6.Parent = ScreenGui_6
textButton6.BackgroundTransparency = 0.2
textButton6.BorderSizePixel = 0
textButton6.Selectable = false
local UICorner_8 = Instance.new("UICorner")
UICorner_8.CornerRadius = UDim.new(1, 0)
UICorner_8.Parent = textButton6
local v414 = false
local position16, position17
textButton6.InputBegan:Connect(function(input9)
if input9.UserInputType == Enum.UserInputType.MouseButton1
or input9.UserInputType == Enum.UserInputType.Touch then
v414 = true
position16 = input9.Position
position17 = textButton6.Position
input9.Changed:Connect(function()
if input9.UserInputState == Enum.UserInputState.End then
v414 = false
end
end)
end
end)
textButton6.InputChanged:Connect(function(input10)
if v414
and (input10.UserInputType == Enum.UserInputType.MouseMovement
or input10.UserInputType == Enum.UserInputType.Touch) then
local v415 = input10.Position - position16
textButton6.Position = UDim2.new(
position17.X.Scale, position17.X.Offset + v415.X, position17.Y.Scale,
position17.Y.Offset + v415.Y
)
end
end)
textButton6.MouseButton1Click:Connect(f102)
textButton6.Visible = false
return textButton6
end
f103()
local function f104()
v211 = {}
local assets = replicatedStorage:FindFirstChild("Assets")
local jerseyAssets = assets and assets:FindFirstChild("Jersey")
if jerseyAssets then
for _, item in ipairs(jerseyAssets:GetChildren()) do
table.insert(v211, item.Name)
end
end
if #v211 == 0 then
local content = replicatedStorage:FindFirstChild("Content")
local itemFolder = content and content:FindFirstChild("Item")
local entities = itemFolder and itemFolder:FindFirstChild("Entities")
if entities then
for _, item in ipairs(entities:GetChildren()) do
if item:IsA("ModuleScript") then
table.insert(v211, item.Name)
end
end
end
end
table.sort(v211)
return v211
end
f104()
end
local function f105(p177, p178)
local Character_31 = localPlayer2.Character
if not Character_31 or not Character_31:FindFirstChild("UpperTorso") then
return false
end
local Assets_3 = replicatedStorage:FindFirstChild("Assets")
Assets_3 = Assets_3 and Assets_3:FindFirstChild("Jersey")
if not Assets_3 then
return false
else
if not v228.__jerseyHook then
v228.__jerseyHook = localPlayer2.CharacterAdded:Connect(function(character26)
v418 = nil
if character26:WaitForChild("UpperTorso", 10) and v219 then
task.wait(1)
f105(jersey)
end
end)
end
local function f106()
for index74, value79 in ipairs(Character_31:GetChildren()) do
if value79.Name == "JerseyFront" or value79.Name == "JerseyBack"
or value79.Name == "_jerseyInstances" or value79:IsA("Clothing")
or value79:IsA("ShirtGraphic") then
value79:Destroy()
end
end
end
if not v219 and p178 ~= true then
local v419 = v226[Character_31]
if v419 then
f106()
for index75, value80 in ipairs(v419) do
local Clone = value80:Clone()
if Clone:IsA("SurfaceGui") then
Clone.Adornee = Character_31:FindFirstChild("UpperTorso")
end
Clone.Parent = Character_31
end
v226[Character_31] = nil
end
v418 = nil
return true
else
if not v226[Character_31] then
local v420 = {}
for index76, value81 in ipairs(Character_31:GetChildren()) do
if value81.Name == "JerseyFront" or value81.Name == "JerseyBack"
or value81:IsA("Clothing") or value81:IsA("ShirtGraphic") then
table.insert(v420, value81:Clone())
end
end
v226[Character_31] = v420
end
local function f107()
local Shirt = Character_31:FindFirstChildOfClass("Shirt")
if not Shirt then
return nil
end
for index77, value82 in ipairs(Assets_3:GetChildren()) do
for index78, value83 in ipairs(value82:GetChildren()) do
local Shirt_2 = value83:FindFirstChild("Shirt")
if Shirt_2 and Shirt_2:IsA("Shirt") and Shirt_2.ShirtTemplate == Shirt.ShirtTemplate then
return value83.Name
end
end
end
return nil
end
local v421, v422 = pcall(require, replicatedStorage.Tools.Jersey)
if not v421 or type(v422) ~= "table" or not v422.set then
return false
else
v418 = v418 or f107()
local v423, v424 = pcall(v422.set, {
Player = localPlayer2,
Character = Character_31,
Id = p177 or jersey,
TeamName = v418,
})
if not v423 then
warn("[LOCOPANI] jersey apply failed: " .. tostring(v424))
return false
end
v418 = v418 or f107()
return true
end
end
end
end
local function f108()
local Assets_4 = replicatedStorage:FindFirstChild("Assets")
Assets_4 = Assets_4 and Assets_4:FindFirstChild("Ball")
local f109
if not Assets_4 then
return
else
function f109(p178)
local v425 = v227[p178]
if v425 then
v425:Destroy()
v227[p178] = nil
end
local v426 = v226[p178]
if v426 then
for key10, value84 in pairs(v426) do
local Key10 = key10
local Value84 = value84
if Key10.Parent then
pcall(function() Key10[Value84.field] = Value84.value end)
end
end
v226[p178] = nil
end
end
local function f110(p179)
local PrimaryPart = p179.PrimaryPart
local PrimaryPart2 = PrimaryPart
PrimaryPart2 = PrimaryPart or p179:FindFirstChildWhichIsA("BasePart")
local Assets3 = Assets_4
local BasePart2 = PrimaryPart2
local v431 = not BasePart2
local Child = Assets3:FindFirstChild(ball)
local v432
if v431 or not Child then
return
else
f109(p179)
local GetDescendants = p179.GetDescendants
v432 = {}
local function f111(p180, p181, p182)
v432[p180] = { field = p181, value = p180[p181] }
p180[p181] = p182
end
for index79, value85 in ipairs(GetDescendants(p179)) do
if value85:IsA("BasePart") then
if value85.Name ~= v176 then
f111(value85, "Transparency", 1)
end
elseif value85:IsA("Decal") or value85:IsA("Texture") then
f111(value85, "Transparency", 1)
elseif value85:IsA("Trail") or value85:IsA("ParticleEmitter") or value85:IsA("Beam")
or value85:IsA("Light") or value85:IsA("Smoke") or value85:IsA("Fire")
or value85:IsA("Sparkles") then
f111(value85, "Enabled", false)
end
end
v226[p179] = v432
local Clone_2 = Child:Clone()
Clone_2.Name = v177
Clone_2.Parent = p179
local v433 = {}
if Clone_2:IsA("BasePart") then
v433[#v433 + 1] = Clone_2
end
for index80, value86 in ipairs(Clone_2:GetDescendants()) do
if value86:IsA("BasePart") then
v433[#v433 + 1] = value86
end
end
local IsType_2 = Clone_2:IsA("Model") and Clone_2.PrimaryPart or nil
if not IsType_2 then
local v434 = nil
for index81, value87 in ipairs(v433) do
if value87:IsA("BasePart") then
local Z_5 = value87.Size.X * value87.Size.Y * value87.Size.Z
local MathAbs_3 = math.abs(value87.Size.X - value87.Size.Y) < 0.5
local V436 = MathAbs_3
V436 = MathAbs_3 and math.abs(value87.Size.Y - value87.Size.Z) < 0.5
local V435 = Z_5
if value87:IsA("Part") and value87.Shape == Enum.PartType.Ball then
V435 = V435 * 6
elseif V436 then
V435 = V435 * 3
end
if not v434 or V435 > v434 then
IsType_2 = value87
v434 = V435
end
end
end
end
if IsType_2 then
local ToObjectSpace = Clone_2:GetPivot():ToObjectSpace(IsType_2.CFrame)
Clone_2:PivotTo(BasePart2.CFrame * ToObjectSpace:Inverse())
else
Clone_2:PivotTo(BasePart2.CFrame)
end
for index82, value88 in ipairs(v433) do
value88.Anchored = false
value88.CanCollide = false
value88.CanQuery = false
value88.CanTouch = false
value88.Massless = true
local WeldConstraint = Instance.new("WeldConstraint")
WeldConstraint.Part0 = BasePart2
WeldConstraint.Part1 = value88
WeldConstraint.Parent = value88
end
v227[p179] = Clone_2
return
end
end
local v439 = {}
for key11 in pairs(v227) do
table.insert(v439, key11)
end
for index83, value89 in ipairs(v439) do
f109(value89)
end
if not v220 then
return
end
for index84, value90 in ipairs(workspaceService:GetChildren()) do
if value90:IsA("Model") and value90.Name:match("^CLIENT_BALL_") then
f110(value90)
end
end
if not v228.__ballHook then
v228.__ballHook = workspaceService.ChildAdded:Connect(function(child6)
if not v220 or not child6:IsA("Model") or not child6.Name:match("^CLIENT_BALL_") then
return
end
task.spawn(function()
local count3 = 0
while true do
count3 = 1 + count3
if not (40 >= count3) then
break
end
if child6.PrimaryPart or child6:FindFirstChildWhichIsA("BasePart") then
break
end
task.wait(0.05)
end
if v220 and child6.Parent then
f108()
end
end)
end)
end
return
end
end
v440 = { enabled = false, hooked = false, charge = 1 }
function v440.effect(isStrong)
local Character_32 = localPlayer2.Character
local v441 = not Character_32
local superDive
if v441 or not Character_32.PrimaryPart then
return
else
local Assets_5 = replicatedStorage:FindFirstChild("Assets")
local Effects_3 = Assets_5 and Assets_5:FindFirstChild("Effects")
superDive = Effects_3 and Effects_3:FindFirstChild("SuperDive")
if not superDive then
return
end
v2599 = getthreadidentity and getthreadidentity()
pcall(function() task.spawn(require(superDive), Character_32, { IsStrong = isStrong }) end)
return
end
end
function v440.install()
local dive
if v440.hooked then
return
else
local v442, v443 = pcall(require, replicatedStorage.Packages.Knit)
if not v442 then
return
else
local v444, v445 = pcall(v443.GetController, "GameController")
if not v444 or type(v445) ~= "table" or type(v445.Dive) ~= "function" then
return
end
dive = v445.Dive
function v445.Dive(p183, p184, ...)
local P184 = p184
if not v440.enabled then
return dive(p183, P184, ...)
else
local MathClamp_5 = math.clamp(v440.charge, 0, 1)
local v448, v449 = pcall(require, replicatedStorage.Content.Style.Kimiro.Special)
local Metadata = v448 and type(v449) == "table" and v449.Metadata
if type(Metadata) == "table" then
P184 = type(P184) == "table" and P184 or {}
P184.MaxForce = Metadata.MaxForce
P184.TimeScale = Metadata.TimeScale
P184.StretchSpeedFactor = Metadata.StretchSpeedFactor
P184.EasingStyle = Metadata.EasingStyle
P184.Debounce = Metadata.Debounce
if not P184.Target and typeof(Metadata.Power) == "NumberRange" then
local Character_33 = localPlayer2.Character
local Character28 = Character_33
Character28 = Character_33 and Character_33:FindFirstChildOfClass("Humanoid")
local moveDirection2 = Character28 and Character28.MoveDirection or Vector3.zero
if moveDirection2.Magnitude < 0.5 and Character_33 then
moveDirection2 = Character_33:GetPivot().LookVector
end
local Vector3_19 = Vector3.new(moveDirection2.X, 0, moveDirection2.Z)
if Vector3_19.Magnitude > 0.01 then
P184.Target = Vector3_19.Unit
* (Metadata.Power.Min + (Metadata.Power.Max - Metadata.Power.Min) * MathClamp_5)
end
end
end
local dive_2 = dive(p183, P184, ...)
if dive_2 ~= nil then
v440.effect(MathClamp_5 >= 0.5)
end
return dive_2
end
end
v440.hooked = true
return
end
end
end
v451 = { real = nil, want = {}, selected = {}, selectedItems = {}, featureEnabled = {}, controlEnabled = false }
function v451.status(message, isError, showNotification)
message = tostring(message)
if v451.lastStatus == message and not showNotification then return end
v451.lastStatus = message
if isError then warn("[LOCOPANI][Inventario Controlado] " .. v451.lastStatus) end
if showNotification then
pcall(function() v174:Notify("Inventário: " .. v451.lastStatus) end)
end
end
function v451.readInventory(controller)
if type(controller) ~= "table" then return nil, "controlador inválido" end
local state = controller.Inventory
if state == nil then return nil, "Inventory não existe" end
if type(state) == "function" then
local okAtom, atomValue = pcall(state)
if okAtom and type(atomValue) == "table" then
return atomValue, "atom()"
end
return nil, okAtom and ("Inventory()=" .. typeof(atomValue))
or ("Inventory(): " .. tostring(atomValue):sub(1, 160))
end
local diagnostics = {}
for _, methodName in ipairs({ "get", "Get", "GetValue", "getValue", "peek", "Peek" }) do
local okMethod, method = pcall(function() return state[methodName] end)
if okMethod and type(method) == "function" then
local okValue, value = pcall(method, state)
if okValue and type(value) == "table" then
return value, methodName
elseif okValue then
table.insert(diagnostics, methodName .. "()=" .. typeof(value))
else
table.insert(diagnostics, methodName .. "(): " .. tostring(value):sub(1, 120))
end
end
end
for _, fieldName in ipairs({ "Value", "value", "_value" }) do
local okValue, value = pcall(function() return state[fieldName] end)
if okValue and type(value) == "table" then
return value, fieldName
end
end
for _, methodName in ipairs({ "GetInventory", "GetInventoryData", "GetItems" }) do
local okMethod, method = pcall(function() return controller[methodName] end)
if okMethod and type(method) == "function" then
local okValue, value = pcall(method, controller)
if okValue and type(value) == "table" then
return value, "InventoryController:" .. methodName
end
end
end
if #diagnostics == 0 then
return nil, "nenhum getter reconhecido; Inventory=" .. typeof(state)
end
return nil, table.concat(diagnostics, "; "):sub(1, 250)
end
function v451.writeInventory(controller, value)
if type(value) ~= "table" or type(controller) ~= "table" then
return false, "inventário inválido"
end
local state = controller.Inventory
if state == nil then return false, "Inventory não existe" end
if type(state) == "function" then
local okAtom, current = pcall(state)
if not okAtom or type(current) ~= "table" then
return false, "Inventory não é um atom legível"
end
local okWrite, err = pcall(state, value)
if okWrite then return true, "atom(value)" end
return false, "atom(value): " .. tostring(err):sub(1, 160)
end
local errors = {}
for _, methodName in ipairs({ "set", "Set", "SetValue", "setValue" }) do
local okMethod, method = pcall(function() return state[methodName] end)
if okMethod and type(method) == "function" then
local okWrite, err = pcall(method, state, value)
if okWrite then return true, methodName end
table.insert(errors, methodName .. "(): " .. tostring(err):sub(1, 120))
end
end
return false, #errors > 0 and table.concat(errors, "; ") or "setter indisponível"
end
function v451.mark(p185, p186)
local report = p185 == "ControlledInventory"
local function unavailable(reason)
v451.status(reason, true, report)
return false, reason
end
v451.featureEnabled = v451.featureEnabled or {}
v451.featureEnabled[p185] = p186 == true
v451.want = {}
for featureType, featureEnabled in pairs(v451.featureEnabled) do
if featureEnabled == true and featureType ~= "ControlledInventory"
and featureType ~= "ControlledInventorySelection"
and featureType ~= "ControlledInventoryRefresh" then
v451.want[featureType] = true
end
end
if v451.controlEnabled == true or next(v451.want) ~= nil or v451.unlockAllJerseys == true then
local okWear, errWear = pcall(v451.wear)
if not okWear then warn("[LOCOPANI] wear falhou: " .. tostring(errWear)) end
end
local v452, v453 = pcall(require, replicatedStorage.Packages.Knit)
local v454
if not v452 then
return unavailable("Knit ainda não carregou; tentando novamente")
else
local v455, v456 = pcall(v453.GetController, "InventoryController")
if not v455 or type(v456) ~= "table" or not v456.Inventory then
return unavailable("InventoryController indisponível; tentando novamente")
else
local v458, readMethodOrError = v451.readInventory(v456)
if type(v458) ~= "table" then
return unavailable("falha ao ler inventário: " .. tostring(readMethodOrError))
else
v451.inventoryReadMethod = readMethodOrError
local TypeName_4 = type(getgenv) == "function" and getgenv() or _G
local TypeName_5 = type(TypeName_4.LOCOPANI_SESSION) == "table" and TypeName_4.LOCOPANI_SESSION
or nil
if not v451.real then
local vault2 = TypeName_5 and TypeName_5.vault or nil
if vault2 and type(vault2.inventory) == "table" then
v451.real = {}
for key12, value91 in pairs(vault2.inventory) do
v451.real[key12] = value91
end
v451.realTitle = vault2.title
v451.realEquipped = type(vault2.equipped) == "table" and vault2.equipped or {}
else
local v459 = {}
for key12, value91 in pairs(v458) do
v459[key12] = value91
end
v451.real = v459
v451.realTitle = localPlayer2:GetAttribute("User_Title")
local v460, v461 = pcall(function()
if type(v456.Equipped) == "function" then return v456.Equipped() end
return v456.Equipped:get()
end)
local v462 = {}
if v460 and type(v461) == "table" then
for key13, value92 in pairs(v461) do
v462[key13] = value92
end
end
v451.realEquipped = v462
if TypeName_5 then
TypeName_5.vault = {
inventory = v451.real,
title = v451.realTitle,
equipped = v451.realEquipped,
}
TypeName_5.TypeName_3 = TypeName_5.vault
end
end
end
local v463 = v451.controlEnabled == true or next(v451.want) ~= nil or v451.unlockAllJerseys == true
if not v463 then
if v451.real then
local restored, restoreError = v451.writeInventory(v456, v451.real)
if not restored then return unavailable("Falha ao restaurar: " .. tostring(restoreError)) end
end
v451.real = nil
if TypeName_5 then
TypeName_5.vault = nil
TypeName_5.TypeName_3 = nil
end
if report then v451.status("desativado; inventário original restaurado", false, true) end
return true
else
local itemFolder = replicatedStorage:FindFirstChild("Content")
itemFolder = itemFolder and itemFolder:FindFirstChild("Item")
local v467, v468 = false, nil
if itemFolder then v467, v468 = pcall(require, itemFolder) end
local Entities_3 = itemFolder and itemFolder:FindFirstChild("Entities")
if v451.controlEnabled ~= true and (not v467 or not Entities_3) then
return unavailable("Definições do Item ainda não carregaram")
end
v454 = {}
local controlledTypes = {
PlayerCard = true, Card = true, Ball = true, ScoreEffect = true,
Title = true, Jersey = true,
}
local controlledNames = {}
for _, list in ipairs({ v210 or {}, v212 or {}, v205 or {},
v451.titleNames or {}, v451.jerseyNames or {} }) do
for _, name in ipairs(list) do controlledNames[name] = true end
end
local function isControlledCosmetic(itemName)
if controlledNames[itemName] then return true end
if Entities_3 then
local itemModule = Entities_3:FindFirstChild(itemName)
if itemModule and itemModule:IsA("ModuleScript") then
local okItem, itemData = pcall(require, itemModule)
if okItem and type(itemData) == "table" and controlledTypes[itemData.Type] then
return true
end
end
end
local lowered = string.lower(tostring(itemName))
return string.find(lowered, "playercard", 1, true) ~= nil
or string.find(lowered, "card", 1, true) ~= nil
or string.find(lowered, "ball", 1, true) ~= nil
or string.find(lowered, "scoreeffect", 1, true) ~= nil
or string.find(lowered, "groundhit", 1, true) ~= nil
end
local recognizedCosmetics = 0
for key14, value93 in pairs(v451.real) do
local isCosmetic = isControlledCosmetic(key14)
if isCosmetic then recognizedCosmetics = recognizedCosmetics + 1 end
if v451.controlEnabled ~= true
or not isCosmetic
or (v451.selectedItems and v451.selectedItems[key14]) then
v454[key14] = value93
end
end
if v451.unlockAllJerseys == true then
for _, jerseyName in ipairs(v451.jerseyNames or v211 or {}) do
if type(jerseyName) == "string" and jerseyName ~= "" then
v454[jerseyName] = (v451.real and v451.real[jerseyName]) or 1
end
end
end
if v451.controlEnabled == true then
for itemName, enabled in pairs(v451.selectedItems or {}) do
if enabled then
v454[itemName] = (v451.real and v451.real[itemName]) or 1
end
end
else
for index85, value94 in ipairs(Entities_3:GetChildren()) do
if value94:IsA("ModuleScript") and not v454[value94.Name] then
local v470, v471 = pcall(require, value94)
if v470 and type(v471) == "table" and v471.Type then
for key15 in pairs(v451.want) do
if type(v468) == "table" and type(v468.Type) == "table"
and v471.Type == v468.Type[key15] then
v454[value94.Name] = 1
break
end
end
end
end
end
end
local function countKeys(t)
local n = 0
if type(t) == "table" then for _ in pairs(t) do n = n + 1 end end
return n
end
local cur = v451.readInventory(v456)
local okCur = type(cur) == "table"
local same = false
if okCur and type(cur) == "table" then
same = true
for k, v in pairs(v454) do if cur[k] ~= v then same = false break end end
if same then for k in pairs(cur) do if v454[k] == nil then same = false break end end end
end
if not same then
local before = countKeys(okCur and cur or nil)
local okSet, errSet = v451.writeInventory(v456, v454)
if not okSet then
return unavailable("Inventory:set() falhou: " .. tostring(errSet))
else
local chk, checkError = v451.readInventory(v456)
local okChk = type(chk) == "table"
local after = okChk and countKeys(chk) or -1
if not okChk or type(chk) ~= "table" then
return unavailable("Inventory:set() executou, mas a leitura falhou: " .. tostring(checkError))
end
for key, value in pairs(v454) do
if chk[key] ~= value then
return unavailable("O jogo rejeitou a atualização local do inventário")
end
end
for key in pairs(chk) do
if v454[key] == nil then
return unavailable("O jogo repôs itens após a atualização local")
end
end
if v451.controlEnabled == true and v451.lastReported ~= after then
v451.lastReported = after
v451.status(tostring(before) .. " → " .. tostring(after) .. " itens locais; reabra o inventário", false, true)
end
end
end
if report and same then
if v451.controlEnabled and recognizedCosmetics == 0 then
v451.status("nenhum cosmético reconhecido no inventário local do jogo", true, true)
else
v451.status("controle ativo; " .. tostring(countKeys(v454)) .. " itens locais. Reabra o inventário", false, true)
end
end
v451.lastAppliedCount = countKeys(v454)
return true
end
end
end
end
end
v451.refreshToken = {}
local LOCOPANI_InventoryRefreshToken = v451.refreshToken
task.spawn(function()
while task.wait(1) do
if v451.refreshToken ~= LOCOPANI_InventoryRefreshToken then break end
local session = type(getgenv) == "function" and getgenv() or _G
if type(session.LOCOPANI_SESSION) == "table" and session.LOCOPANI_SESSION.active == false then
break
end
if v451.controlEnabled == true then
local okR, errR = pcall(v451.mark, "ControlledInventoryRefresh", false)
if not okR then warn("[LOCOPANI] refresh falhou: " .. tostring(errR)) end
end
end
end)
function v451.typeOf(p187)
local content = replicatedStorage:FindFirstChild("Content")
local itemFolder = content and content:FindFirstChild("Item")
local entities = itemFolder and itemFolder:FindFirstChild("Entities")
local child = entities and entities:FindFirstChild(p187)
if child and child:IsA("ModuleScript") then
local okItem, itemData = pcall(require, child)
if okItem and type(itemData) == "table" and itemData.Type then
return itemData.Type, itemData
end
end
for _, name in ipairs(v210 or {}) do
if name == p187 then return "PlayerCard", { DisplayName = p187 } end
end
for _, name in ipairs(v205 or {}) do
if name == p187 then return "ScoreEffect", { DisplayName = p187 } end
end
for _, name in ipairs(v212 or {}) do
if name == p187 then return "Ball", { DisplayName = p187 } end
end
for _, name in ipairs(v451.titleNames or {}) do
if name == p187 then return "Title", { DisplayName = p187 } end
end
for _, name in ipairs(v451.jerseyNames or v211 or {}) do
if name == p187 then return "Jersey", { DisplayName = p187, Id = p187 } end
end
return nil
end
function v451.paint(p188, p189, p190)
local realEquipped = v451.realEquipped or {}
if p188 == "Title" then
pcall(function()
localPlayer2:SetAttribute(
"User_Title", p189 and (p190 and p190.DisplayName or p189) or v451.realTitle
)
end)
elseif p188 == "ScoreEffect" then
scoreEffect = p189 or realEquipped.ScoreEffect or "SupernovaScoreEffect"
elseif p188 == "Ball" then
ball = p189 or realEquipped.Ball or "ClassicBall"
task.spawn(function() pcall(f108) end)
elseif p188 == "Jersey" then
if p189 then
jersey = p189
v418 = nil
task.spawn(function() pcall(f105, jersey, true) end)
else
jersey = realEquipped.Jersey or "DragonTuxedoJersey"
v418 = nil
task.spawn(function() pcall(f105, jersey, v219 == true) end)
end
elseif p188 == "PlayerCard" then
if p189 then
v207 = p189
end
end
end
function v451.setSlot(p191, p192)
local okKnit, Knit = pcall(require, replicatedStorage.Packages.Knit)
if not okKnit or not Knit then return false end
local okController, inventoryController = pcall(Knit.GetController, "InventoryController")
if not okController or type(inventoryController) ~= "table" or not inventoryController.Equipped then
return false
end
local okEquipped, currentEquipped = pcall(function()
if type(inventoryController.Equipped) == "function" then
return inventoryController.Equipped()
end
return inventoryController.Equipped:get()
end)
if not okEquipped or type(currentEquipped) ~= "table" then return false end
local updatedEquipped = {}
for key, value in pairs(currentEquipped) do
updatedEquipped[key] = value
end
if p192 == nil or p192 == false or p192 == "" then
updatedEquipped[p191] = nil
else
updatedEquipped[p191] = p192
end
local okSet = pcall(function()
if type(inventoryController.Equipped) == "function" then
inventoryController.Equipped(updatedEquipped)
else
inventoryController.Equipped:set(updatedEquipped)
end
end)
if not okSet then return false end
return true
end
function v451.currentSlot(p193)
local v480, v481 = pcall(require, replicatedStorage.Packages.Knit)
local v482
if not v480 then
return nil
else
local v483
v483, v482 = pcall(v481.GetController, "InventoryController")
if not v483 or type(v482) ~= "table" or not v482.Equipped then
return nil
else
local v484, v485 = pcall(function()
if type(v482.Equipped) == "function" then return v482.Equipped() end
return v482.Equipped:get()
end)
if v484 and type(v485) == "table" then
return v485[p193]
end
return nil
end
end
end
function v451.dress(p194)
local v486, v487 = v451.typeOf(p194)
if not v486 then
return false
end
if v486 == "Title" or v486 == "ScoreEffect" or v486 == "Ball" or v486 == "Jersey"
or v486 == "PlayerCard" then
v451.paint(v486, p194, v487)
v451.setSlot(v486, p194)
return true
end
if v486 ~= "ProfileArt" then
return false
end
v451.setSlot(v486, p194)
return true
end
function v451.revert(p195)
local realEquipped2 = v451.realEquipped and v451.realEquipped[p195] or nil
v451.paint(p195, nil)
v451.setSlot(p195, realEquipped2)
end
function v451.wear()
if v451.worn then
return
end
local v488, namecall8
if not (getrawmetatable and setreadonly and getnamecallmethod) then
return
else
local v489
v489, v488 = pcall(function()
return replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.InventoryService.RF.Equip
end)
if not v489 or not v488 then
return
else
local GetRawMetatable_7 = getrawmetatable(game)
namecall8 = GetRawMetatable_7.__namecall
setreadonly(GetRawMetatable_7, false)
function GetRawMetatable_7.__namecall(p196, ...)
local v491 = { ... }
if p196 == v488 and getnamecallmethod() == "InvokeServer" then
local v492 = v491[1]
if type(v492) == "string" and v451.real then
local v493, v494 = v451.typeOf(v492)
if not v451.real[v492] then
if v493 and v451.currentSlot(v493) == v492 then
v451.revert(v493)
return true
end
v451.dress(v492)
return true
elseif v493 then
v451.paint(v493, v492, v494)
end
end
return namecall8(p196, unpack(v491))
end
return namecall8(p196, unpack(v491))
end
setreadonly(GetRawMetatable_7, true)
v451.worn = true
return
end
end
end
v495 = {
enabled = false,
marker = nil,
label = nil,
tracked = nil,
last = nil,
stamp = 0,
drift = Vector3.zero,
}
function v495.clear()
if v495.marker then
v495.marker:Destroy()
v495.marker = nil
v495.label = nil
end
v495.tracked = nil
v495.last = nil
v495.drift = Vector3.zero
end
function v495.build()
local Part_2 = Instance.new("Part")
Part_2.Name = v176
Part_2.Shape = Enum.PartType.Cylinder
Part_2.Size = Vector3.new(0.2, 7, 7)
Part_2.Anchored = true
Part_2.CanCollide = false
Part_2.CanQuery = false
Part_2.CanTouch = false
Part_2.Material = Enum.Material.Neon
Part_2.Transparency = 0.35
Part_2.CastShadow = false
Part_2.Parent = currentCamera2
local BillboardGui = Instance.new("BillboardGui")
BillboardGui.Size = UDim2.new(0, 90, 0, 30)
BillboardGui.StudsOffset = Vector3.new(0, 4, 0)
BillboardGui.AlwaysOnTop = true
BillboardGui.Parent = Part_2
local TextLabel_4 = Instance.new("TextLabel")
TextLabel_4.Size = UDim2.fromScale(1, 1)
TextLabel_4.BackgroundTransparency = 1
TextLabel_4.TextScaled = true
TextLabel_4.Font = Enum.Font.GothamBold
TextLabel_4.TextStrokeTransparency = 0
TextLabel_4.Parent = BillboardGui
v495.marker = Part_2
v495.label = TextLabel_4
end
function v495.gravity()
local v496, v497 = pcall(function()
local Module_5 = require(replicatedStorage.Configuration.Game)
local Module_6 = require(replicatedStorage.Common.State)
return Module_6.get(replicatedStorage, Module_6.Id.Modifier, "BallGravity", Module_5.Physics.Gravity)
end)
if v496 and type(v497) == "number" and v497 > 0 then
return v497
end
return 17
end
function v495.velocity(p197)
local v500, v501 = pcall(require, replicatedStorage.Packages.Knit)
if v500 then
local v502, v503 = pcall(v501.GetController, "BallController")
if v502 and type(v503) == "table" and type(v503.ActiveBalls) == "table" then
for key17, value96 in pairs(v503.ActiveBalls) do
local Ball_2 = value96.Ball
if Ball_2 and Ball_2.Parent and Ball_2:IsAncestorOf(p197)
and typeof(value96.Velocity) == "Vector3" then
return value96.Velocity
end
end
end
return v495.drift
end
return v495.drift
end
function v495.solve(p198, p199, p200, p201)
local v504 = p198.Y - p201
if v504 < 0 then
return nil
else
local v505 = p199.Y * p199.Y + 2 * p200 * v504
if v505 < 0 then
return nil
else
local Sqrt = (p199.Y + math.sqrt(v505)) / p200
if Sqrt ~= Sqrt or Sqrt <= 0 or Sqrt > 15 then
return nil
end
return Sqrt
end
end
end
function v495.netHit(p202, p203, p204, p205)
local Map_5 = workspaceService:FindFirstChild("Map")
local BallCollideOnly_5 = Map_5 and Map_5:FindFirstChild("BallCollideOnly")
local Net_4 = BallCollideOnly_5 and BallCollideOnly_5:FindFirstChild("Net")
if not Net_4 then
return false
else
local Z_6 = Net_4.Position.Z - p202.Z
if math.abs(p203.Z) < 0.01 then
return false
else
local Z_7 = Z_6 / p203.Z
if Z_7 <= 0 or Z_7 >= p205 then
return false
else
local v509 = p202.Y + p203.Y * Z_7 - 0.5 * p204 * Z_7 * Z_7
local v510 = p202.X + p203.X * Z_7
if v509 > Net_4.Position.Y + Net_4.Size.Y * 0.5
or v509 < Net_4.Position.Y - Net_4.Size.Y * 0.5 then
return false
end
return math.abs(v510 - Net_4.Position.X) <= Net_4.Size.X * 0.5
end
end
end
end
function v495.predict(p206)
local v511, v512 = pcall(require, replicatedStorage.Common.Physics)
if not v511 then
return nil
else
local Gravity = v495.gravity()
local Position_7 = p206.Position
local Velocity = v495.velocity(p206)
if typeof(Velocity) ~= "Vector3" then
return nil
else
local LastFloorHeight = v512.LastFloorHeight
if not LastFloorHeight then
local v515, v516 = pcall(v512.calculateFloorHeight, Position_7, true)
LastFloorHeight = v515 and v516 or nil
end
if not LastFloorHeight then
return nil
else
local Solve = v495.solve(Position_7, Velocity, Gravity, LastFloorHeight)
if not Solve then
return nil
else
local Vector3_20 = Vector3.new(
Position_7.X + Velocity.X * Solve, LastFloorHeight, Position_7.Z + Velocity.Z * Solve
)
local v518, v519 = pcall(
v512.calculateFloorHeight, Vector3.new(Vector3_20.X, Position_7.Y, Vector3_20.Z), true
)
if v518 and type(v519) == "number" and math.abs(v519 - LastFloorHeight) > 0.05 then
local Solve_2 = v495.solve(Position_7, Velocity, Gravity, v519)
if Solve_2 then
Solve = Solve_2
Vector3_20 = Vector3.new(
Position_7.X + Velocity.X * Solve, v519, Position_7.Z + Velocity.Z * Solve
)
end
end
return Vector3_20, v512, Solve, v495.netHit(Position_7, Velocity, Gravity, Solve)
end
end
end
end
end
local RenderStepped = runService.RenderStepped
local function f112(p207)
v201 = p207
if not p207 then
local Character_34 = localPlayer2.Character
if Character_34 then
local Humanoid_7 = Character_34:FindFirstChild("Humanoid")
if Humanoid_7 and not (v255 and v255.enabled) then
Humanoid_7.AutoRotate = true
end
end
end
end
f36(RenderStepped:Connect(function()
local v521, color5
if not v495.enabled then
if v495.marker then
v495.clear()
end
return
else
local f63_6 = f63()
if not f63_6 then
if v495.marker then
v495.marker.Transparency = 1
end
v495.last = nil
return
else
local OsClock = os.clock()
if v495.tracked == f63_6 and v495.last and OsClock > v495.stamp then
v495.drift = (f63_6.Position - v495.last) / (OsClock - v495.stamp)
end
v495.tracked = f63_6
v495.last = f63_6.Position
v495.stamp = OsClock
local v524, v525, v526, v527 = v495.predict(f63_6)
if not v524 then
if v495.marker then
v495.marker.Transparency = 1
end
return
else
if not v495.marker then
v495.build()
end
local GetCourtlines_2 = v525._getCourtlines and v525._getCourtlines()
local v528 = true
if GetCourtlines_2 and v525.isPositionInCourt then
local v529, v530 = pcall(v525.isPositionInCourt, v524, nil, f63_6.Size.X * 0.5, nil)
v528 = not v529 or v530
end
if v527 then
color5 = Color3.fromRGB(250, 180, 40)
v521 = "NET"
elseif v528 then
color5 = Color3.fromRGB(60, 220, 90)
v521 = "IN"
else
local Color3_4 = Color3.fromRGB(235, 60, 60)
v521 = "OUT"
color5 = Color3_4
end
local MathClamp_6 = math.clamp(1 - v526 / 2, 0, 1)
local v532 = 6 + MathClamp_6 * 3
v495.marker.Size = Vector3.new(0.2, v532, v532)
v495.marker.Transparency = 0.35 - MathClamp_6 * 0.15
v495.marker.Color = color5
v495.marker.CFrame = CFrame.new(v524 + Vector3.new(0, 0.1, 0))
* CFrame.Angles(0, 0, math.rad(90))
v495.label.Text = v521 .. "  " .. string.format("%.1fs", v526)
v495.label.TextColor3 = color5
return
end
end
end
end))
LOCOPANI_SCORE_QUALITY_ENABLED = false
LOCOPANI_SCORE_QUALITY_TOKEN = 0
LOCOPANI_SCORE_QUALITY_ACTIVE = false
LOCOPANI_SCORE_QUALITY_PREV_RENDER = nil
LOCOPANI_SCORE_QUALITY_PREV_SAVED = nil
LOCOPANI_SCORE_QUALITY_HAD_RENDER = false
LOCOPANI_SCORE_QUALITY_HAD_SAVED = false
function LOCOPANI_RestoreTemporaryScoreQuality()
if not LOCOPANI_SCORE_QUALITY_ACTIVE then
return
end
if LOCOPANI_SCORE_QUALITY_HAD_RENDER and LOCOPANI_SCORE_QUALITY_PREV_RENDER ~= nil then
pcall(function()
settings().Rendering.QualityLevel = LOCOPANI_SCORE_QUALITY_PREV_RENDER
end)
end
if LOCOPANI_SCORE_QUALITY_HAD_SAVED and LOCOPANI_SCORE_QUALITY_PREV_SAVED ~= nil then
pcall(function()
UserSettings():GetService("UserGameSettings").SavedQualityLevel = LOCOPANI_SCORE_QUALITY_PREV_SAVED
end)
end
LOCOPANI_SCORE_QUALITY_ACTIVE = false
LOCOPANI_SCORE_QUALITY_PREV_RENDER = nil
LOCOPANI_SCORE_QUALITY_PREV_SAVED = nil
LOCOPANI_SCORE_QUALITY_HAD_RENDER = false
LOCOPANI_SCORE_QUALITY_HAD_SAVED = false
end
function LOCOPANI_BoostTemporaryScoreQuality()
LOCOPANI_SCORE_QUALITY_ENABLED = false
LOCOPANI_RestoreTemporaryScoreQuality()
end
function LOCOPANI_SetTemporaryScoreQuality(enabled)
LOCOPANI_SCORE_QUALITY_ENABLED = false
LOCOPANI_RestoreTemporaryScoreQuality()
end
local connect7, connect8, connect9
local function f113()
if connect7 then
return
end
v203 = false
v204 = false
local HitGround = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.BallService.RE.HitGround
HitGround.OnClientEvent:Connect(function(...)
local v533 = { ... }
local Name_2 = localPlayer2.Name
for key18, value97 in pairs(v533) do
if tostring(value97) == Name_2 then
v204 = true
break
end
end
end)
local f114
function f114(p208)
if v203 then
return
elseif not v204 then
return
elseif not v202 then
return
else
v203 = true
local Child_3 = workspace:FindFirstChild(localPlayer2.Name)
or workspace:FindFirstChild("uwuwuwiiwuw6")
if v238 and v238.EffectEnabled then
local randomEffect = f50("ScoreEffect")
if randomEffect then
scoreEffect = randomEffect
pcall(function() v174:Notify("Random Effect: " .. randomEffect) end)
end
end
local ScoreEffect_2 = scoreEffect
local v535 = true
if ScoreEffect_2 == "GroundHit1" or ScoreEffect_2 == "GroundHit2" then
local v536 = ScoreEffect_2 == "GroundHit2"
ScoreEffect_2 = nil
v535 = v536
end
if firesignal then
firesignal(HitGround.OnClientEvent, table.unpack({
p208, v535, false, 5, ScoreEffect_2, Child_3,
Vector3.new(-0.0000020885916001134, 1, -0.000004710930170404),
}, 1, 7))
end
if LOCOPANI_SCORE_QUALITY_ENABLED and LOCOPANI_SCORE_QUALITY_ACTIVE then
LOCOPANI_SCORE_QUALITY_TOKEN = LOCOPANI_SCORE_QUALITY_TOKEN + 1
LOCOPANI_QUALITY_RESTORE_TOKEN = LOCOPANI_SCORE_QUALITY_TOKEN
task.delay(2.75, function()
if LOCOPANI_QUALITY_RESTORE_TOKEN == LOCOPANI_SCORE_QUALITY_TOKEN then
LOCOPANI_RestoreTemporaryScoreQuality()
end
end)
end
task.wait(0.5)
v203 = false
v204 = false
return
end
end
connect7 = workspace.ChildAdded:Connect(function(child7)
if child7.Name == "HitIndicator" then
if child7.Color == Color3.fromRGB(0, 255, 0) then
f114(child7.Position)
end
end
end)
connect8 = workspace.DescendantAdded:Connect(function(descendant4)
if descendant4.Name == "HitIndicator" and descendant4:IsA("BasePart") then
if descendant4.Color == Color3.fromRGB(0, 255, 0) then
f114(descendant4.Position)
end
end
end)
connect9 = workspace.DescendantRemoving:Connect(function(descendant5)
if descendant5.Name == "HitIndicator" then
v203 = false
v204 = false
end
end)
end
local function f115()
if connect7 then
connect7:Disconnect()
connect7 = nil
end
if connect8 then
connect8:Disconnect()
connect8 = nil
end
if connect9 then
connect9:Disconnect()
connect9 = nil
end
v203 = false
v204 = false
end
do
local connect10
local function f116(p209)
local Humanoid_8 = p209:WaitForChild("Humanoid")
local HumanoidRootPart_12 = p209:WaitForChild("HumanoidRootPart")
if connect10 then
connect10:Disconnect()
connect10 = nil
end
local rotateOverridden = false
local function restoreRotate()
if rotateOverridden then
rotateOverridden = false
if Humanoid_8.Parent then Humanoid_8.AutoRotate = true end
end
end
connect10 = Humanoid_8:GetPropertyChangedSignal("Jump"):Connect(function()
if Humanoid_8.Jump and (v201 or v255.enabled) then
task.defer(function()
local enabled = v255.enabled and f63()
local Position_8 = enabled and enabled.Position
local OsClock_2 = os.clock()
task.wait(0.03)
if enabled and Position_8 and enabled.Parent then
v255.trackBall(enabled, Position_8, os.clock() - OsClock_2)
end
local Facing = v255.enabled and v255.facing()
if not Facing and v201 then
Facing = Vector3.new(
currentCamera2.CFrame.LookVector.X, 0, currentCamera2.CFrame.LookVector.Z
)
end
if Facing and Facing.Magnitude > 0 then
v255.steer = Facing
if v201 or v255.enabled then
HumanoidRootPart_12.CFrame = CFrame.lookAt(HumanoidRootPart_12.Position, HumanoidRootPart_12.Position
+ Facing.Unit)
Humanoid_8.AutoRotate = false
rotateOverridden = true
task.spawn(function()
local t0 = os.clock()
task.wait(0.15)
while Humanoid_8.Parent and os.clock() - t0 < 2 do
local st = Humanoid_8:GetState()
if st ~= Enum.HumanoidStateType.Freefall and st ~= Enum.HumanoidStateType.Jumping then
break
end
task.wait()
end
restoreRotate()
end)
end
end
end)
elseif not (v201 or v255.enabled) then
restoreRotate()
end
end)
end
if localPlayer2.Character then
f116(localPlayer2.Character)
end
f36(localPlayer2.CharacterAdded:Connect(f116))
local function f117()
if not v221 then
return
else
local Character_35 = localPlayer2.Character
if not Character_35 then
return
else
local Humanoid_9 = Character_35:FindFirstChildOfClass("Humanoid")
if not Humanoid_9 then
return
end
if v175 and v175.PlayAnimation then
Humanoid_9.Jump = true
v175:PlayAnimation("SpikeJump")
task.delay(0.28, function() v175:PlayAnimation("Spike") end)
end
return
end
end
end
f36(userInputService.JumpRequest:Connect(function()
if v221 then
f117()
end
end))
end
local function f118()
coroutine.wrap(function()
while v214 do
local Text_3 = localPlayer2.PlayerGui.Interface.Lobby.Abilities.TopPanel.DisplayName.Text
for index86, value98 in ipairs(v216) do
if Text_3 == value98 then
v214 = false
return
end
end
local v538 = { v218 == "Lucky" }
local AbilityService = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.AbilityService
if AbilityService then
local RF_2 = AbilityService:FindFirstChild("RF")
if RF_2 then
local Roll = RF_2:FindFirstChild("Roll")
if Roll then
Roll:InvokeServer(unpack(v538))
end
end
end
task.wait(0)
end
end)()
end
local qualityLevel, savedQualityLevel
local function f119()
for key19, value99 in pairs(v231) do
for key20, value100 in pairs(value99) do
key19[key20] = value100
end
end
v231 = {}
if qualityLevel ~= nil then
settings().Rendering.QualityLevel = qualityLevel
qualityLevel = nil
end
if savedQualityLevel ~= nil then
local UserSettings_2 = UserSettings()
UserSettings_2:GetService("UserGameSettings").SavedQualityLevel = savedQualityLevel
savedQualityLevel = nil
end
end
local function f120()
local function f121(p210, p211)
local v540, v541 = pcall(function() return p210[p211] end)
if v540 then
return v541
end
return nil
end
local function f122(p212, p213, p214)
p212[p213] = p214
end
local function f123(p215, p216)
if not p215 then
return
else
local v542 = v231[p215]
if not v542 then
v542 = {}
v231[p215] = v542
end
if v542[p216] == nil then
local f121_2 = f121(p215, p216)
if f121_2 == nil then
return false
end
v542[p216] = f121_2
return true
end
return true
end
end
local function f124(p217, p218, p219)
if not p217 then
return
end
if not f123(p217, p218) then
return
end
f122(p217, p218, p219)
end
local function f125(p220)
if not p220 then
return true
else
local Character_36 = localPlayer2.Character
if Character_36 and p220:IsDescendantOf(Character_36) then
return true
end
return false
end
end
local function f126(p221)
if f125(p221) then
return
end
if _G.LOCOPANI_PRESERVE_SCORE_EFFECTS then
local ancestor = p221
for _ = 1, 12 do
if not ancestor then break end
local lowerName = string.lower(ancestor.Name)
if string.find(lowerName, "score", 1, true)
or string.find(lowerName, "effect", 1, true)
or string.find(lowerName, "supernova", 1, true)
or string.find(lowerName, "groundhit", 1, true)
or string.find(lowerName, "impact", 1, true)
or string.find(lowerName, "point", 1, true)
or string.find(lowerName, "vfx", 1, true)
or string.find(lowerName, "particle", 1, true)
or string.find(lowerName, "aura", 1, true)
or string.find(lowerName, "burst", 1, true)
or string.find(lowerName, "celebration", 1, true)
or string.find(lowerName, "hitindicator", 1, true)
or string.find(lowerName, "spike", 1, true)
or string.find(lowerName, "shockwave", 1, true)
or string.find(lowerName, "ring", 1, true)
or string.find(lowerName, "glow", 1, true)
or string.find(lowerName, "flash", 1, true)
or string.find(lowerName, "spark", 1, true)
or string.find(lowerName, "explosion", 1, true)
or string.find(lowerName, "nova", 1, true)
or string.find(lowerName, "charge", 1, true)
or string.find(lowerName, "trail", 1, true)
or string.find(lowerName, "beam", 1, true) then
return
end
ancestor = ancestor.Parent
end
end
if p221:IsA("BasePart") then
f124(p221, "Material", Enum.Material.SmoothPlastic)
f124(p221, "Reflectance", 0)
f124(p221, "CastShadow", false)
if p221:IsA("MeshPart") then
f124(p221, "RenderFidelity", Enum.RenderFidelity.Performance)
f124(p221, "TextureID", "")
end
elseif p221:IsA("Decal") or p221:IsA("Texture") then
f124(p221, "Transparency", 1)
elseif p221:IsA("ParticleEmitter") or p221:IsA("Trail") or p221:IsA("Beam")
or p221:IsA("Smoke") or p221:IsA("Fire") or p221:IsA("Sparkles") then
f124(p221, "Enabled", false)
elseif p221:IsA("PointLight") or p221:IsA("SpotLight") or p221:IsA("SurfaceLight") then
f124(p221, "Enabled", false)
elseif p221:IsA("SpecialMesh") then
f124(p221, "TextureId", "")
elseif p221:IsA("SurfaceAppearance") then
f124(p221, "ColorMap", "")
f124(p221, "MetalnessMap", "")
f124(p221, "NormalMap", "")
f124(p221, "RoughnessMap", "")
end
end
local function f127()
f124(lighting, "Technology", Enum.Technology.Compatibility)
f124(lighting, "GlobalShadows", false)
f124(lighting, "FogEnd", 1000000000)
f124(lighting, "ShadowSoftness", 0)
for index87, value101 in ipairs(lighting:GetChildren()) do
if value101:IsA("PostEffect") then
f124(value101, "Enabled", false)
elseif value101:IsA("Atmosphere") then
f124(value101, "Density", 0)
f124(value101, "Haze", 0)
f124(value101, "Glare", 0)
elseif value101:IsA("Sky") then
f124(value101, "CelestialBodiesShown", false)
f124(value101, "StarCount", 0)
end
end
end
local function f128()
local Terrain = workspace:FindFirstChildOfClass("Terrain")
if not Terrain then
return
end
f124(Terrain, "Decoration", false)
f124(Terrain, "WaterWaveSize", 0)
f124(Terrain, "WaterWaveSpeed", 0)
f124(Terrain, "WaterReflectance", 0)
f124(Terrain, "WaterTransparency", 1)
end
local function f129()
local Settings = settings().Rendering
if qualityLevel == nil then
qualityLevel = Settings.QualityLevel
end
Settings.QualityLevel = Enum.QualityLevel.Level01
local UserGameSettings = UserSettings():GetService("UserGameSettings")
if savedQualityLevel == nil then
savedQualityLevel = UserGameSettings.SavedQualityLevel
end
UserGameSettings.SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1
end
f129()
f127()
f128()
for index88, value102 in ipairs(workspace:GetDescendants()) do
f126(value102)
end
workspace.DescendantAdded:Connect(function(descendant6) f126(descendant6) end)
end
local function f130()
coroutine.wrap(function()
while v213 do
local Text_4 = localPlayer2.PlayerGui.Interface.Lobby.Styles.TopPanel.DisplayName.Text
for index89, value103 in ipairs(v215) do
if Text_4 == value103 then
v213 = false
return
end
end
local v544 = { v217 == "Lucky" }
local StyleService = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.StyleService
if StyleService then
local RF_3 = StyleService:FindFirstChild("RF")
if RF_3 then
local Roll_2 = RF_3:FindFirstChild("Roll")
if Roll_2 then
Roll_2:InvokeServer(unpack(v544))
end
end
end
task.wait(0)
end
end)()
end
do
do
local okArgon, errArgon = pcall(function()
LOCOPANI_ARGON = ((type(getgenv) == "function" and getgenv()) or _G).LOCOPANI_LOAD_ARGON()
end)
if not okArgon then
error(errArgon, 0)
end
end
local Argon = LOCOPANI_ARGON
local rawWindow = Argon:CreateWindow({
Name = "🍌 Banana Store",
Subtitle = "🍌 BANANA STORE",
Theme = "Banana",
ToggleUIKeybind = Enum.KeyCode.RightShift,
PlayerList = false,
KeybindList = false,
ConfigurationSaving = { Enabled = false },
GuiName = "LOCOPANIArgonUI",
})
pcall(function() rawWindow:SetSize(Vector2.new(780, 520)) end)
local LOCOPANI_ArgonTab = {}
LOCOPANI_ArgonTab.__index = LOCOPANI_ArgonTab
local LOCOPANI_ARGON_CONTROL_ID = 0
local function LOCOPANI_ArgonId(prefix)
LOCOPANI_ARGON_CONTROL_ID += 1
return "LOCOPANI_" .. tostring(prefix or "Control") .. "_" .. tostring(LOCOPANI_ARGON_CONTROL_ID)
end
local function LOCOPANI_ArgonControlAliases(control)
if control then
if not control.SetText then
control.SetText = function(self, value)
if self.SetContent then return self:SetContent(tostring(value or "")) end
if self.Set then return self:Set(tostring(value or "")) end
if self.SetTitle then return self:SetTitle(tostring(value or "")) end
end
end
if not control.SetDesc then
control.SetDesc = function(self, value)
if self.SetContent then return self:SetContent(tostring(value or "")) end
if self.Set then return self:Set(tostring(value or "")) end
end
end
end
return control
end
function LOCOPANI_ArgonTab:Tab(cfg)
cfg = cfg or {}
return setmetatable({ _tab = self._window:CreateTab(cfg.Title or "Tab", cfg.Icon or "activity") }, LOCOPANI_ArgonTab)
end
function LOCOPANI_ArgonTab:Section(cfg)
local title = type(cfg) == "table" and (cfg.Title or cfg.Name) or tostring(cfg or "")
return self._tab:CreateSection(title)
end
function LOCOPANI_ArgonTab:Paragraph(cfg)
cfg = cfg or {}
return LOCOPANI_ArgonControlAliases(self._tab:CreateParagraph({
Title = cfg.Title or cfg.Name or "Information",
Content = cfg.Desc or cfg.Content or cfg.Description or "",
Icon = cfg.Icon,
}))
end
function LOCOPANI_ArgonTab:Toggle(cfg)
cfg = cfg or {}
return LOCOPANI_ArgonControlAliases(self._tab:CreateToggle({
Flag = cfg.Flag or LOCOPANI_ArgonId(cfg.Title), Name = cfg.Title or cfg.Name or "Toggle",
Description = cfg.Desc or cfg.Description,
CurrentValue = cfg.CurrentValue == true or cfg.Value == true or cfg.Default == true,
Callback = cfg.Callback,
}))
end
function LOCOPANI_ArgonTab:Button(cfg)
cfg = cfg or {}
return LOCOPANI_ArgonControlAliases(self._tab:CreateButton({
Name = cfg.Title or cfg.Name or "Button", Description = cfg.Desc or cfg.Description,
Callback = cfg.Callback or cfg.Func,
}))
end
function LOCOPANI_ArgonTab:Slider(cfg)
cfg = cfg or {}
local value = cfg.Value
local range = cfg.Range
local default = cfg.CurrentValue or (type(value) == "table" and value.Default) or cfg.Default
local minimum = (type(range) == "table" and range[1]) or (type(value) == "table" and value.Min) or cfg.Min
local maximum = (type(range) == "table" and range[2]) or (type(value) == "table" and value.Max) or cfg.Max
local rangeMin, rangeMax = tonumber(minimum) or 0, tonumber(maximum) or 100
local increment = tonumber(cfg.Step or cfg.Increment) or 1
if increment <= 0 then increment = 1 end
return LOCOPANI_ArgonControlAliases(self._tab:CreateSlider({
Flag = cfg.Flag or LOCOPANI_ArgonId(cfg.Title), Name = cfg.Title or cfg.Name or "Slider",
Description = cfg.Desc or cfg.Description, Range = { rangeMin, rangeMax },
Increment = increment, CurrentValue = tonumber(default) or rangeMin, Callback = cfg.Callback,
}))
end
function LOCOPANI_ArgonTab:Dropdown(cfg)
cfg = cfg or {}
local selected = cfg.CurrentOption
if selected == nil then selected = cfg.Value end
if selected == nil then selected = cfg.Default end
local current = selected
if current == nil or current == "" then current = {} end
return LOCOPANI_ArgonControlAliases(self._tab:CreateDropdown({
Flag = cfg.Flag or LOCOPANI_ArgonId(cfg.Title), Name = cfg.Title or cfg.Name or "Dropdown",
Description = cfg.Desc or cfg.Description, Options = cfg.Options or cfg.Values or {},
MultipleOptions = cfg.MultipleOptions == true or cfg.Multi == true,
CurrentOption = current, Callback = cfg.Callback,
}))
end
function LOCOPANI_ArgonTab:Input(cfg)
cfg = cfg or {}
return LOCOPANI_ArgonControlAliases(self._tab:CreateInput({
Flag = cfg.Flag or LOCOPANI_ArgonId(cfg.Title), Name = cfg.Title or cfg.Name or "Input",
Description = cfg.Desc or cfg.Description, CurrentValue = cfg.CurrentValue or cfg.Value or cfg.Default or "",
PlaceholderText = cfg.PlaceholderText or cfg.Placeholder or "Enter value...", Callback = cfg.Callback,
}))
end
function LOCOPANI_ArgonTab:Colorpicker(cfg)
cfg = cfg or {}
return LOCOPANI_ArgonControlAliases(self._tab:CreateColorPicker({
Flag = cfg.Flag or LOCOPANI_ArgonId(cfg.Title), Name = cfg.Title or cfg.Name or "Color",
Description = cfg.Desc or cfg.Description,
CurrentValue = cfg.CurrentValue or cfg.Default or Color3.fromRGB(96, 205, 255), Callback = cfg.Callback,
}))
end
function LOCOPANI_ArgonTab:Keybind(cfg)
cfg = cfg or {}
return LOCOPANI_ArgonControlAliases(self._tab:CreateKeybind({
Flag = cfg.Flag or LOCOPANI_ArgonId(cfg.Title), Name = cfg.Title or cfg.Name or "Keybind",
CurrentKeybind = cfg.CurrentKeybind or cfg.Value or cfg.Default or "RightShift",
Toggle = cfg.Toggle == true or cfg.Mode == "Toggle", Callback = cfg.Callback or cfg.ChangedCallback,
OnPressed = cfg.OnPressed or cfg.Callback, DisplayInKeybindList = false,
}))
end
function LOCOPANI_ArgonTab:Label(cfg)
cfg = cfg or {}
return LOCOPANI_ArgonControlAliases(self._tab:CreateLabel(cfg.Title or cfg.Text or ""))
end
function LOCOPANI_ArgonTab:Divider()
return self._tab:CreateDivider()
end
LOCOPANI_RAY_WINDOW = setmetatable({ _window = rawWindow }, {
__index = function(self, key)
if key == "Tab" then
return function(_, cfg)
cfg = cfg or {}
return setmetatable({ _window = self._window, _tab = self._window:CreateTab(cfg.Title or "Tab", cfg.Icon or "activity") }, LOCOPANI_ArgonTab)
end
end
if key == "Open" then return function() self._window:Open() end end
if key == "Close" then return function() self._window:Close() end end
if key == "Notify" then return function(_, message) Argon:Notify({ Title = "LOCOPANI", Content = tostring(message), Duration = 4 }) end end
return self._window[key]
end
})
v174.KeybindFrame = v174.KeybindFrame or { Visible = false }
v174.Options = v174.Options or {}
v174.Toggles = v174.Toggles or {}
v174.Notify = function(_, message)
pcall(function() Argon:Notify({ Title = "LOCOPANI", Content = tostring(message), Duration = 4 }) end)
end
v174.Unload = function()
local env = (type(getgenv) == "function" and getgenv()) or _G
local session = env.LOCOPANI_SESSION
if type(session) == "table" and type(session.restoreLocalSky) == "function" then
    pcall(session.restoreLocalSky)
end
if type(session) == "table" and type(session.destroyLocalWeather) == "function" then
    pcall(session.destroyLocalWeather)
end
if type(session) == "table" and type(session.destroyCustomMaps) == "function" then
    pcall(session.destroyCustomMaps)
end
if type(session) == "table" and type(session.destroyEnderDragon) == "function" then
    pcall(session.destroyEnderDragon)
end
if type(session) == "table" and type(session.destroyCharacterAura) == "function" then
    pcall(session.destroyCharacterAura)
end
if type(session) == "table" and type(session.destroyAnimeCompanion) == "function" then
    pcall(session.destroyAnimeCompanion)
end
if type(session) == "table" and type(session.destroyRezeReactions) == "function" then
    pcall(session.destroyRezeReactions)
end
if type(session) == "table" and type(session.destroyScoreColor) == "function" then
    pcall(session.destroyScoreColor)
end
if type(session) == "table" and type(session.destroyLocalSounds) == "function" then
    pcall(session.destroyLocalSounds)
end
pcall(function() rawWindow:Close() end)
end
v174.SetDPIScale = function() end
v174.SetNotifySide = function() end
LOCOPANIHUBWindow = setmetatable({}, {
__index = function(_, key)
if key == "SetCornerRadius" then return function() end end
if key == "Notify" then return function(_, message) v174:Notify(message) end end
if key == "Unload" then return function() v174:Unload() end end
return function() end
end
})
_G.LOCOPANI_WINDOW = LOCOPANIHUBWindow
end
local LOCOPANI_RAY_TABS = {
Updates = LOCOPANI_RAY_WINDOW:Tab({ Title = "Updates", Icon = "history" }),
Main = LOCOPANI_RAY_WINDOW:Tab({ Title = "Main", Icon = "house" }),
Graphics = LOCOPANI_RAY_WINDOW:Tab({ Title = "Graphics", Icon = "sliders-horizontal" }),
Character = LOCOPANI_RAY_WINDOW:Tab({ Title = "Character", Icon = "user-round" }),
Visuals = LOCOPANI_RAY_WINDOW:Tab({ Title = "Visuals", Icon = "eye" }),
Sounds = LOCOPANI_RAY_WINDOW:Tab({ Title = "Sounds", Icon = "volume-2" }),
["Inventário Controlado"] = LOCOPANI_RAY_WINDOW:Tab({ Title = "Inventário Controlado", Icon = "package" }),
Misc = LOCOPANI_RAY_WINDOW:Tab({ Title = "Misc", Icon = "settings-2" }),
GameJoin = LOCOPANI_RAY_WINDOW:Tab({ Title = "Game Join", Icon = "gamepad-2" }),
["UI Settings"] = LOCOPANI_RAY_WINDOW:Tab({ Title = "UI Settings", Icon = "palette" }),
}
do
local uiSettingsTab = LOCOPANI_RAY_TABS["UI Settings"]
if uiSettingsTab then
uiSettingsTab:Slider({
Title = "Tamanho da UI",
Flag = "LOCOPANI_UIScale",
Range = { 70, 130 },
Value = 100,
Step = 5,
Callback = function(value)
local scaleObject = LOCOPANI_RAY_WINDOW and LOCOPANI_RAY_WINDOW._window
and LOCOPANI_RAY_WINDOW._window._LOCOPANI_UserScale
if scaleObject and scaleObject.Parent then
scaleObject.Scale = math.clamp((tonumber(value) or 100) / 100, 0.70, 1.30)
end
end,
})
end
end
do
local uiSettingsTab = LOCOPANI_RAY_TABS["UI Settings"]
local win = LOCOPANI_RAY_WINDOW and LOCOPANI_RAY_WINDOW._window
if uiSettingsTab and win and win.SetCharacterVisible then
uiSettingsTab:Toggle({
Title = "Mostrar boneco",
Flag = "LOCOPANI_ShowCharacter",
CurrentValue = win.CharacterVisible ~= false,
Callback = function(value) win:SetCharacterVisible(value) end,
})
end
end
pcall(function()
local env = (type(getgenv) == "function" and getgenv()) or _G
if env.LOCOPANI_ISLAND and type(env.LOCOPANI_ISLAND.Destroy) == "function" then
pcall(env.LOCOPANI_ISLAND.Destroy)
end
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ISLAND = {}
env.LOCOPANI_ISLAND = ISLAND
local COLLAPSED = UDim2.fromOffset(200, 36)
local EXPANDED = UDim2.fromOffset(330, 68)
local START = UDim2.fromOffset(44, 24)
local PURPLE = Color3.fromRGB(150, 70, 255)
local pos = { x = 0, y = 8 }
local gameName = nil
local pingItem = nil
local obj = nil
local function parentGui(gui)
pcall(function()
if syn and syn.protect_gui then syn.protect_gui(gui) end
end)
if type(gethui) == "function" then
local ok, hui = pcall(gethui)
if ok and typeof(hui) == "Instance" and pcall(function() gui.Parent = hui end) then return end
end
if pcall(function() gui.Parent = game:GetService("CoreGui") end) then return end
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end
local function fpsColor(v)
if v >= 50 then return Color3.fromRGB(110, 255, 150) end
if v >= 30 then return Color3.fromRGB(255, 214, 90) end
return Color3.fromRGB(255, 95, 110)
end
local function pingColor(v)
if v < 80 then return Color3.fromRGB(110, 255, 150) end
if v < 150 then return Color3.fromRGB(255, 214, 90) end
return Color3.fromRGB(255, 95, 110)
end
local function getPing()
if not pingItem then
pcall(function()
pingItem = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]
end)
end
if pingItem then
local ok, v = pcall(function() return pingItem:GetValue() end)
if ok and type(v) == "number" then return math.floor(v + 0.5) end
end
local ok2, p = pcall(function() return Players.LocalPlayer:GetNetworkPing() end)
if ok2 and type(p) == "number" then return math.floor(p * 1000 + 0.5) end
return 0
end
local function loadGameName(callback)
if gameName then callback(gameName) return end
task.spawn(function()
local ok, info = pcall(function()
return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
end)
gameName = (ok and type(info) == "table" and info.Name) or game.Name or "Roblox"
callback(gameName)
end)
end
local function clampX(x)
local cam = workspace.CurrentCamera
local half = (cam and cam.ViewportSize.X or 1000) / 2 - 24
return math.clamp(x, -half, half)
end
local function build()
local gui = Instance.new("ScreenGui")
gui.Name = "LOCOPANIIsland"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 900000
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
parentGui(gui)
local me = { gui = gui, conns = {}, expanded = false, touched = false }
obj = me
local holder = Instance.new("Frame")
holder.Name = "Island"
holder.AnchorPoint = Vector2.new(0.5, 0)
holder.Position = UDim2.new(0.5, pos.x, 0, pos.y)
holder.Size = START
holder.BackgroundColor3 = Color3.fromRGB(8, 6, 14)
holder.BorderSizePixel = 0
holder.ClipsDescendants = true
holder.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 22)
corner.Parent = holder
local stroke = Instance.new("UIStroke")
stroke.Color = PURPLE
stroke.Thickness = 1.5
stroke.Transparency = 0.35
stroke.Parent = holder
local compact = Instance.new("TextLabel")
compact.Size = UDim2.fromScale(1, 1)
compact.BackgroundTransparency = 1
compact.Font = Enum.Font.GothamMedium
compact.TextSize = 14
compact.TextColor3 = Color3.fromRGB(235, 225, 255)
compact.RichText = true
compact.Text = "-- FPS  •  -- ms"
compact.TextTransparency = 1
compact.ZIndex = 2
compact.Parent = holder
local icon = Instance.new("ImageLabel")
icon.Position = UDim2.fromOffset(10, 10)
icon.Size = UDim2.fromOffset(48, 48)
icon.BackgroundColor3 = Color3.fromRGB(30, 16, 52)
icon.BorderSizePixel = 0
icon.Image = "rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=150&h=150"
icon.ImageTransparency = 1
icon.BackgroundTransparency = 0
icon.ZIndex = 2
icon.Parent = holder
local iconCorner = Instance.new("UICorner")
iconCorner.CornerRadius = UDim.new(0, 12)
iconCorner.Parent = icon
local nameL = Instance.new("TextLabel")
nameL.Position = UDim2.fromOffset(68, 11)
nameL.Size = UDim2.new(1, -80, 0, 22)
nameL.BackgroundTransparency = 1
nameL.Font = Enum.Font.GothamBold
nameL.TextSize = 15
nameL.TextXAlignment = Enum.TextXAlignment.Left
nameL.TextTruncate = Enum.TextTruncate.AtEnd
nameL.TextColor3 = Color3.fromRGB(255, 255, 255)
nameL.Text = "Carregando..."
nameL.TextTransparency = 1
nameL.ZIndex = 2
nameL.Parent = holder
local statsL = Instance.new("TextLabel")
statsL.Position = UDim2.fromOffset(68, 35)
statsL.Size = UDim2.new(1, -80, 0, 20)
statsL.BackgroundTransparency = 1
statsL.Font = Enum.Font.GothamMedium
statsL.TextSize = 13
statsL.TextXAlignment = Enum.TextXAlignment.Left
statsL.TextColor3 = Color3.fromRGB(190, 170, 230)
statsL.RichText = true
statsL.Text = "-- FPS  •  -- ms"
statsL.TextTransparency = 1
statsL.ZIndex = 2
statsL.Parent = holder
local btn = Instance.new("TextButton")
btn.Size = UDim2.fromScale(1, 1)
btn.BackgroundTransparency = 1
btn.Text = ""
btn.AutoButtonColor = false
btn.ZIndex = 5
btn.Parent = holder
local function setExpanded(v)
me.expanded = v
TweenService:Create(holder,
TweenInfo.new(v and 0.5 or 0.4, v and Enum.EasingStyle.Back or Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
{ Size = v and EXPANDED or COLLAPSED }):Play()
local fi = TweenInfo.new(0.22, Enum.EasingStyle.Quad)
TweenService:Create(icon, fi, { ImageTransparency = v and 0 or 1, BackgroundTransparency = v and 0 or 1 }):Play()
TweenService:Create(nameL, fi, { TextTransparency = v and 0 or 1 }):Play()
TweenService:Create(statsL, fi, { TextTransparency = v and 0 or 1 }):Play()
TweenService:Create(compact, fi, { TextTransparency = v and 1 or 0 }):Play()
end
loadGameName(function(name)
if obj == me and nameL.Parent then nameL.Text = name end
end)
local frames, acc, lastText = 0, 0, ""
table.insert(me.conns, RunService.RenderStepped:Connect(function(dt)
frames = frames + 1
acc = acc + dt
if acc < 0.5 then return end
local fps = math.floor(frames / acc + 0.5)
frames, acc = 0, 0
local ping = getPing()
local text = string.format('<font color="#%s">%d</font> FPS  •  <font color="#%s">%d</font> ms',
fpsColor(fps):ToHex(), fps, pingColor(ping):ToHex(), ping)
if text ~= lastText then
lastText = text
compact.Text = text
statsL.Text = text
end
end))
local dragging, moved = false, false
local dragStart, startX, startY = Vector3.new(), 0, 0
local function isPress(i)
return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
table.insert(me.conns, btn.InputBegan:Connect(function(input)
if isPress(input) then
dragging, moved = true, false
dragStart, startX, startY = input.Position, pos.x, pos.y
end
end))
table.insert(me.conns, UserInputService.InputChanged:Connect(function(input)
if not dragging then return end
if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
local d = input.Position - dragStart
if d.Magnitude > 6 then moved = true end
if moved then
pos.x = clampX(startX + d.X)
pos.y = math.max(0, startY + d.Y)
holder.Position = UDim2.new(0.5, pos.x, 0, pos.y)
end
end
end))
table.insert(me.conns, UserInputService.InputEnded:Connect(function(input)
if dragging and isPress(input) then
dragging = false
if not moved then
me.touched = true
setExpanded(not me.expanded)
end
end
end))
me.holder = holder
task.defer(function()
if obj ~= me then return end
setExpanded(true)
task.delay(3.5, function()
if obj == me and me.expanded and not me.touched then setExpanded(false) end
end)
end)
end
function ISLAND.Enable()
if obj then return end
local ok, err = pcall(build)
if not ok then
ISLAND.Disable()
warn("[LOCOPANI] Dynamic Island falhou: " .. tostring(err))
end
end
function ISLAND.Disable()
local me = obj
obj = nil
if not me then return end
for _, c in ipairs(me.conns) do pcall(function() c:Disconnect() end) end
pcall(function() me.gui:Destroy() end)
end
function ISLAND.ResetPosition()
pos.x, pos.y = 0, 8
if obj and obj.holder then obj.holder.Position = UDim2.new(0.5, 0, 0, 8) end
end
ISLAND.Destroy = ISLAND.Disable
end)
pcall(function()
local env = (type(getgenv) == "function" and getgenv()) or _G
local ISLAND = env.LOCOPANI_ISLAND
local tab = LOCOPANI_RAY_TABS and LOCOPANI_RAY_TABS["UI Settings"]
if not ISLAND or not tab then return end
local wanted = false
local function enableWhenReady()
local L = env.LOCOPANI_LOADER
if L and L.OnReveal then
L.OnReveal(function() if wanted then ISLAND.Enable() end end)
else
ISLAND.Enable()
end
end
pcall(function() tab:Section({ Title = "Dynamic Island" }) end)
pcall(function()
tab:Toggle({
Title = "Dynamic Island",
Flag = "LOCOPANI_DynamicIsland",
Desc = "Ilha flutuante com FPS, ping (ms) e o jogo atual. Clique para expandir, arraste para mover.",
CurrentValue = false,
Callback = function(value)
wanted = value == true
if wanted then enableWhenReady() else ISLAND.Disable() end
end,
})
end)
pcall(function()
tab:Button({
Title = "Resetar posição da ilha",
Callback = function() ISLAND.ResetPosition() end,
})
end)
enableWhenReady()
end)
pcall(function()
local env = (type(getgenv) == "function" and getgenv()) or _G
local tab = LOCOPANI_RAY_TABS and LOCOPANI_RAY_TABS["UI Settings"]
if not tab then return end
if env.LOCOPANI_FONTS and type(env.LOCOPANI_FONTS.Destroy) == "function" then
pcall(env.LOCOPANI_FONTS.Destroy)
end
local FONTS = {}
env.LOCOPANI_FONTS = FONTS
local HttpService = game:GetService("HttpService")
local DEFAULT_NAME = "Padrão (Gotham)"
local FONT_FILE = "locopani_font.dat"
local EXCLUDE = { LOCOPANILoading = true, LOCOPANIFX = true }
local CUSTOM = {
{ name = "Minecraft", file = "locopani_font_minecraft", data = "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" },
{ name = "Tracejado", file = "locopani_font_tracejado", data = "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" },
}
local BUILTIN = {
"Arcade", "Bangers", "Cartoon", "Code", "Creepster", "Fantasy", "FredokaOne",
"Highway", "Jura", "LuckiestGuy", "Michroma", "Nunito", "Oswald",
"PermanentMarker", "SciFi", "SpecialElite", "Ubuntu",
}
local writeFn = env.writefile or writefile
local getAsset = env.getcustomasset or getcustomasset or env.getsynasset or getsynasset
local hasCustom = type(writeFn) == "function" and type(getAsset) == "function"
local B64 = {}
do
local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
for i = 1, #chars do B64[string.byte(chars, i)] = i - 1 end
end
local function b64decode(s)
local out, chunk, n = {}, {}, 0
local buf, bits = 0, 0
for i = 1, #s do
local v = B64[string.byte(s, i)]
if v then
buf = buf * 64 + v
bits = bits + 6
if bits >= 8 then
bits = bits - 8
local p = 2 ^ bits
local byte = math.floor(buf / p)
buf = buf % p
n = n + 1
chunk[n] = string.char(byte)
if n >= 4096 then
out[#out + 1] = table.concat(chunk, "", 1, n)
n = 0
end
end
end
end
if n > 0 then out[#out + 1] = table.concat(chunk, "", 1, n) end
return table.concat(out)
end
local customCache = {}
local function buildCustom(entry)
if customCache[entry.name] then return customCache[entry.name] end
local ttf = entry.file .. ".ttf"
local json = entry.file .. ".json"
writeFn(ttf, b64decode(entry.data))
local family = HttpService:JSONEncode({
name = entry.name,
faces = {
{ name = "Regular", weight = 400, style = "normal", assetId = getAsset(ttf) },
},
})
writeFn(json, family)
local font = Font.new(getAsset(json))
customCache[entry.name] = font
return font
end
local function resolve(name)
if name == DEFAULT_NAME then return nil, true end
for _, c in ipairs(CUSTOM) do
if c.name == name then
if not hasCustom then return nil, false end
local ok, f = pcall(buildCustom, c)
if ok and f then return f, true end
return nil, false
end
end
local ok, f = pcall(function() return Font.fromEnum(Enum.Font[name]) end)
if ok and f then return f, true end
return nil, false
end
local dead = false
local current = nil
local selectedName = DEFAULT_NAME
local originals = setmetatable({}, { __mode = "k" })
local hooked = setmetatable({}, { __mode = "k" })
local conns = {}
local scanId = 0
local needFull = false
local gameFonts = true
local GAME_FILE = "locopani_font_game.dat"
local function sameFont(a, b)
return a.Family == b.Family and a.Weight == b.Weight and a.Style == b.Style
end
local function applyTo(inst)
if not (inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox")) then return end
pcall(function()
if current then
local ff = inst.FontFace
if originals[inst] == nil and not sameFont(ff, current) then originals[inst] = ff end
if not sameFont(ff, current) then inst.FontFace = current end
else
local o = originals[inst]
if o ~= nil then
originals[inst] = nil
inst.FontFace = o
end
end
end)
end
local function getRoots()
local roots = {}
pcall(function()
if type(gethui) == "function" then
local h = gethui()
if typeof(h) == "Instance" then roots[#roots + 1] = h end
end
end)
pcall(function() roots[#roots + 1] = game:GetService("CoreGui") end)
pcall(function()
local pg = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
if pg then roots[#roots + 1] = pg end
end)
return roots
end
local function getPlayerGui()
local pg
pcall(function() pg = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui") end)
return pg
end
local function isMine(g)
return string.sub(g.Name, 1, 8) == "LOCOPANI"
end
local function eachGui(fn)
for _, root in ipairs(getRoots()) do
for _, g in ipairs(root:GetChildren()) do
if g:IsA("ScreenGui") and isMine(g) and not EXCLUDE[g.Name] then
fn(g)
end
end
end
if gameFonts then
local pg = getPlayerGui()
if pg then
for _, g in ipairs(pg:GetChildren()) do
if g:IsA("LayerCollector") and not isMine(g) then fn(g) end
end
end
end
end
local function restoreGame()
local pg = getPlayerGui()
if not pg then return end
local n = 0
for _, g in ipairs(pg:GetChildren()) do
if not isMine(g) then
for _, inst in ipairs(g:GetDescendants()) do
local o = originals[inst]
if o ~= nil then
originals[inst] = nil
pcall(function() inst.FontFace = o end)
end
n = n + 1
if n % 250 == 0 then task.wait() end
end
end
end
end
local function scanAll()
scanId = scanId + 1
local my = scanId
local n = 0
eachGui(function(g)
for _, inst in ipairs(g:GetDescendants()) do
if dead or my ~= scanId then return end
applyTo(inst)
n = n + 1
if n % 250 == 0 then task.wait() end
end
end)
end
local function saveChoice(name)
local w = env.writefile or writefile
if type(w) == "function" then pcall(w, FONT_FILE, name) end
end
local function loadChoice()
local isfileFn = env.isfile or isfile
local readFn = env.readfile or readfile
if type(isfileFn) ~= "function" or type(readFn) ~= "function" then return nil end
local ok, exists = pcall(isfileFn, FONT_FILE)
if not (ok and exists) then return nil end
local ok2, txt = pcall(readFn, FONT_FILE)
if ok2 and type(txt) == "string" then
return (string.gsub(txt, "^%s*(.-)%s*$", "%1"))
end
return nil
end
local function notify(msg)
pcall(function() LOCOPANI_RAY_WINDOW:Notify(msg) end)
end
local options = { DEFAULT_NAME }
if hasCustom then
for _, c in ipairs(CUSTOM) do options[#options + 1] = c.name end
end
for _, n in ipairs(BUILTIN) do
local ok, item = pcall(function() return Enum.Font[n] end)
if ok and item then options[#options + 1] = n end
end
local function isOption(name)
for _, o in ipairs(options) do
if o == name then return true end
end
return false
end
function FONTS.Set(name, silent)
if dead or not isOption(name) then return false end
local font, ok = resolve(name)
if not ok then
notify("Não foi possível carregar essa fonte neste executor.")
return false
end
current = font
selectedName = name
saveChoice(name)
task.spawn(scanAll)
if not silent then notify("Fonte alterada: " .. name) end
return true
end
function FONTS.Destroy()
dead = true
current = nil
for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
conns = {}
eachGui(function(g)
for _, inst in ipairs(g:GetDescendants()) do applyTo(inst) end
end)
pcall(restoreGame)
end
local saved = loadChoice()
if saved and isOption(saved) then selectedName = saved end
pcall(function()
local isfileFn = env.isfile or isfile
local readFn = env.readfile or readfile
if type(isfileFn) == "function" and type(readFn) == "function" and isfileFn(GAME_FILE) then
gameFonts = string.find(readFn(GAME_FILE), "0", 1, true) == nil
end
end)
pcall(function() tab:Section({ Title = "Fonte da UI" }) end)
pcall(function()
local desc = "Troca a fonte do menu e, se a opção abaixo estiver ligada, também dos textos do jogo. O Tracejado não tem números nem alguns símbolos; esses caracteres aparecem na fonte padrão."
if not hasCustom then
desc = "Fontes próprias (Minecraft e Tracejado) não funcionam neste executor. Só as fontes do Roblox estão disponíveis."
end
tab:Dropdown({
Title = "Fonte",
Flag = "LOCOPANI_UIFont",
Desc = desc,
Options = options,
CurrentOption = selectedName,
Callback = function(value)
if type(value) == "table" then value = value[1] end
if type(value) == "string" and value ~= selectedName then
FONTS.Set(value)
end
end,
})
end)
pcall(function()
tab:Toggle({
Title = "Aplicar fonte também no jogo",
Flag = "LOCOPANI_UIFontGame",
Desc = "Troca a fonte dos textos do jogo (placar, menus, botões). Desligue se algum texto ficar estranho.",
CurrentValue = gameFonts,
Callback = function(value)
value = value == true
if value == gameFonts then return end
gameFonts = value
local w = env.writefile or writefile
if type(w) == "function" then pcall(w, GAME_FILE, value and "1" or "0") end
if value then
needFull = true
if current then task.spawn(scanAll) end
else
task.spawn(restoreGame)
end
end,
})
end)
if selectedName ~= DEFAULT_NAME then
FONTS.Set(selectedName, true)
end
task.spawn(function()
local lastFull = os.clock()
while not dead do
pcall(function()
eachGui(function(g)
if not hooked[g] then
hooked[g] = true
local mine = isMine(g)
conns[#conns + 1] = g.DescendantAdded:Connect(function(inst)
if current and (mine or gameFonts) then task.defer(applyTo, inst) end
end)
needFull = true
end
end)
if current and (needFull or os.clock() - lastFull > 5) then
needFull = false
lastFull = os.clock()
scanAll()
end
end)
task.wait(1)
end
end)
end)
do
local history = {
{
date = "20/10/2026",
title = "Update ocorrida",
changes = {
"Bug fixes",
"Level Changer",
},
},
{
date = "20/10/2026",
title = "ScoreEffect Changer",
changes = {
"Corrigido o equipamento visual local dos ScoreEffects.",
"Atualizado o estado local de equipamento para aplicar o efeito visual.",
},
},
{
date = "20/10/2026",
title = "Visual Level",
changes = {
"Corrigida a exibicao do nivel acima do personagem.",
"Melhorada a atualizacao do BillboardGui do personagem.",
},
},
{
date = "18/10/2026",
title = "Linkvertise Key System",
changes = {
"Corrigida a validacao de respostas JSON e texto simples do Linkvertise Anti-Bypass.",
"Respostas JSON validas com status true passaram a ser reconhecidas corretamente.",
},
},
}
pcall(function()
local updatesTab = LOCOPANI_RAY_TABS.Updates
if not updatesTab then return end
updatesTab:Section({ Title = "Historico de atualizacoes", Box = true, Opened = true })
for _, update in ipairs(history) do
updatesTab:Section({ Title = update.date .. " - " .. update.title, Box = true, Opened = true })
for _, change in ipairs(update.changes) do
updatesTab:Paragraph({ Title = "Update ocorrida", Desc = "- " .. change })
end
end
updatesTab:Section({ Title = "Como adicionar uma update", Box = true, Opened = true })
updatesTab:Paragraph({
Title = "Dica",
Desc = "Adicione novas entradas a tabela history neste bloco, com data, titulo e lista de mudancas.",
})
end)
end
local function LOCOPANI_RayControl(kind, tab, name, cfg, callback)
cfg = cfg or {}
local title = cfg.Text or cfg.Name or name or kind
local initial = cfg.Default
local handle = { Value = initial, _control = nil, _callbacks = {}, Values = cfg.Values }
local function onValue(value, ...)
if kind == "Dropdown" and type(value) == "table" and cfg.Multi ~= true then value = value[1] end
handle.Value = value
if callback then callback(value, ...) end
for _, fn in ipairs(handle._callbacks) do task.spawn(fn, value) end
end
local flag = tostring(name or title or kind)
if LOCOPANI_ARGON and LOCOPANI_ARGON.Flags and LOCOPANI_ARGON.Flags[flag] then
flag = flag .. "_" .. tostring(math.floor(os.clock() * 1000000))
end
local common = { Flag = flag, Name = title, Description = cfg.Tooltip or cfg.Description, Callback = onValue }
local h
if kind == "Toggle" then
common.CurrentValue = cfg.Default == true
h = tab:Toggle(common)
elseif kind == "Button" then
common.Callback = callback or cfg.Func or cfg.Callback
h = tab:Button(common)
elseif kind == "Slider" then
common.Range = { cfg.Min or 0, cfg.Max or 100 }
common.Increment = cfg.Increment or (cfg.Rounding and cfg.Rounding > 0 and 10 ^ (-cfg.Rounding)) or 1
common.CurrentValue = cfg.Default or cfg.Min or 0
h = tab:Slider(common)
elseif kind == "Dropdown" then
common.Options = cfg.Values or {}
common.MultipleOptions = cfg.Multi == true
local selected = cfg.Default
if selected == nil or selected == "" then selected = {} end
common.CurrentOption = selected
h = tab:Dropdown(common)
elseif kind == "Input" or kind == "TextBox" then
common.CurrentValue = cfg.Default or ""
common.PlaceholderText = cfg.Placeholder or title
h = tab:Input(common)
elseif kind == "ColorPicker" then
common.CurrentValue = cfg.Default or Color3.fromRGB(96, 205, 255)
h = tab:Colorpicker(common)
elseif kind == "Keybind" then
common.CurrentKeybind = tostring(cfg.Default or "RightShift")
common.Callback = cfg.ChangedCallback
common.OnPressed = callback or cfg.Callback
common.Toggle = cfg.Mode == "Toggle"
h = tab:Keybind(common)
elseif kind == "Label" then
h = tab:Label({ Title = title, Text = title })
elseif kind == "Divider" then
h = tab:Divider()
end
handle._control = h
if h then
handle.Value = h.CurrentValue ~= nil and h.CurrentValue or handle.Value
if kind == "Dropdown" and h.CurrentOption then
handle.Value = cfg.Multi == true and h.CurrentOption or h.CurrentOption[1]
end
end
function handle:SetValue(value, silent)
self.Value = value
local control = self._control
if control then
local ok = false
for _, methodName in ipairs({"Set", "Select", "Update"}) do
local method = control[methodName]
if type(method) == "function" then ok = pcall(method, control, value, silent); if ok then break end end
end
end
if not silent then
local cb = callback or cfg.Callback
if cb then task.spawn(cb, value) end
for _, fn in ipairs(self._callbacks) do task.spawn(fn, value) end
end
end
function handle:Set(value, silent) return self:SetValue(value, silent) end
function handle:GetValue() return self.Value end
function handle:SetValues(values)
self.Values = values or {}
local control = self._control
if not control then return end
for _, methodName in ipairs({"Refresh", "SetOptions", "SetValues", "UpdateOptions"}) do
local method = control[methodName]
if type(method) == "function" then
local ok = pcall(method, control, self.Values, true)
if ok then return true end
end
end
pcall(function() control.Options = self.Values end)
return false
end
function handle:OnChanged(fn) table.insert(self._callbacks, fn); return self end
function handle:SetText(value)
local control = self._control
if control and control.SetContent then pcall(control.SetContent, control, tostring(value))
elseif control and control.SetDesc then pcall(control.SetDesc, control, tostring(value))
elseif control and control.SetTitle then pcall(control.SetTitle, control, tostring(value)) end
end
function handle:AddKeyPicker(keyName, keyCfg)
return LOCOPANI_RayControl("Keybind", tab, keyName, keyCfg, keyCfg and keyCfg.Callback)
end
task.wait()
return handle
end
local LOCOPANI_RayGroup = {}
LOCOPANI_RayGroup.__index = LOCOPANI_RayGroup
function LOCOPANI_RayGroup:AddLeftGroupbox(name)
self._tab:Section({ Title = name, Box = true, Opened = true })
return setmetatable({ _tab = self._tab }, LOCOPANI_RayGroup)
end
function LOCOPANI_RayGroup:AddRightGroupbox(name) return self:AddLeftGroupbox(name) end
function LOCOPANI_RayGroup:AddToggle(name, cfg)
local h = LOCOPANI_RayControl("Toggle", self._tab, name, cfg, cfg and cfg.Callback)
if v174 and v174.Toggles then v174.Toggles[name] = h end
toggles[name] = h
return h
end
function LOCOPANI_RayGroup:AddButton(name, callback)
local cfg = type(name) == "table" and name or { Text = name, Func = callback }
local h = LOCOPANI_RayControl("Button", self._tab, nil, cfg, cfg.Func or cfg.Callback)
return h
end
function LOCOPANI_RayGroup:AddSlider(name, cfg)
local h = LOCOPANI_RayControl("Slider", self._tab, name, cfg, cfg and cfg.Callback)
options[name] = h; v174.Options[name] = h
return h
end
function LOCOPANI_RayGroup:AddColorPicker(name, cfg)
local h = LOCOPANI_RayControl("ColorPicker", self._tab, name, cfg, cfg and cfg.Callback)
options[name] = h; v174.Options[name] = h
return h
end
function LOCOPANI_RayGroup:AddDropdown(name, cfg)
local h = LOCOPANI_RayControl("Dropdown", self._tab, name, cfg, cfg and cfg.Callback)
options[name] = h; v174.Options[name] = h
return h
end
function LOCOPANI_RayGroup:AddInput(name, cfg) return self:AddTextBox(name, cfg) end
function LOCOPANI_RayGroup:AddTextBox(name, cfg)
local h = LOCOPANI_RayControl("TextBox", self._tab, name, cfg, cfg and cfg.Callback)
options[name] = h; v174.Options[name] = h
return h
end
function LOCOPANI_RayGroup:AddLabel(name)
return LOCOPANI_RayControl("Label", self._tab, nil, { Text = name })
end
function LOCOPANI_RayGroup:AddDivider() return LOCOPANI_RayControl("Divider", self._tab, nil, {}) end
function LOCOPANI_RayGroup:AddKeyPicker(name, cfg)
local h = LOCOPANI_RayControl("Keybind", self._tab, name, cfg, cfg and cfg.Callback)
options[name] = h; v174.Options[name] = h
return h
end
v545 = {}
for key, rayTab in pairs(LOCOPANI_RAY_TABS) do
v545[key] = setmetatable({ _tab = rayTab }, LOCOPANI_RayGroup)
end
v546 = {}
v546.LeftGroupBox = v545.Main:AddLeftGroupbox("Spike Settings")
v546.LeftGroupBox:AddToggle("redirectspike", {
Text = "Redirect Spike",
Tooltip = "Redirect spike to camera direction",
Default = false,
Callback = function(value104)
if value104 then
f64()
else
f66()
end
end,
})
v546.LeftGroupBox:AddToggle("autocorner", {
Text = "Auto Corner",
Tooltip = "Aims to the corner sides of the enemy's goal",
Default = false,
Callback = function(value105)
v255.enabled = value105
if value105 then
v255.installAim()
end
end,
})
v546.LeftGroupBox:AddDropdown("autocornerside", {
Values = { "Auto", "Left", "Right" },
Default = "Auto",
Text = "Corner Side",
Callback = function(value106) v255.side = value106 end,
})
v546.LeftGroupBox:AddDropdown("autocornerreach", {
Values = { "All", "Back", "Nearest" },
Default = "All",
Text = "Corner Depth",
Callback = function(value107) v255.reach = value107 end,
})
v546.LeftGroupBox:AddLabel("Auto Corner bind"):AddKeyPicker("autocornerbind", {
Default = "C",
Mode = "Press",
Text = "Auto Corner",
Callback = function()
local autocorner = toggles.autocorner
if autocorner then
autocorner:SetValue(not autocorner.Value)
end
end,
})
v546.LeftGroupBox:AddToggle("newspike", {
Text = "Silent Spike",
Tooltip = "Spike with no animation or sound",
Default = false,
Callback = function(value108)
v188 = value108
if textButton2 then
textButton2.Visible = value108
end
end,
})
v546.LeftGroupBox:AddLabel("Silent Spike bind"):AddKeyPicker("newspikebind", {
Default = "R",
Mode = "Press",
Text = "Silent Spike",
Callback = function() f75() end,
})
v546.LeftGroupBox:AddToggle("sanju", {
Text = "Sanju Tilt",
Tooltip = "Sanju tilt effect",
Default = false,
Callback = function(value109)
if value109 then
f67()
else
f68()
end
end,
})
v546.LeftGroupBox:AddToggle("maxcharge", {
Text = "Max Charge Special",
Tooltip = "Max charge your special",
Default = false,
Callback = function(value110)
if value110 then
f70()
else
f71()
end
end,
})
v546.LeftGroupBox:AddToggle("autofarm", {
Text = "Auto Farm",
Tooltip = "Spike/Block/Jump/TP farm loop with its own GUI",
Default = false,
Callback = function(value111)
if value111 then
v308.start()
else
v308.stop()
end
end,
})
v546.LeftGroupBox:AddToggle("fakespike", {
Text = "Fake Spike",
Tooltip = "Auto fake spike when jumping",
Default = false,
Callback = function(value112) v221 = value112 end,
})
v546.LeftGroupBox:AddToggle("autocounter", {
Text = "Auto Counter",
Tooltip = "Counters an enemy spike when both of you are at the net",
Default = false,
Callback = function(value113) v395.state.enabled = value113 end,
})
v546.LeftGroupBox:AddDropdown("autocountermove", {
Values = { "Auto", "Block", "Spike" },
Default = "Auto",
Text = "Counter Move",
Tooltip = "Auto: block while the ball is still on their half, spike once it crosses",
Callback = function(value114) v395.state.move = value114 end,
})
v546.LeftGroupBox:AddSlider("autocounternetrange", {
Text = "Counter Net Range",
Default = 9,
Min = 3,
Max = 20,
Rounding = 1,
Callback = function(value115) v395.state.netRange = value115 end,
})
v546.LeftGroupBox:AddSlider("autocounterlateral", {
Text = "Counter Width",
Default = 14,
Min = 4,
Max = 30,
Rounding = 1,
Callback = function(value116) v395.state.lateral = value116 end,
})
v546.LeftGroupBox:AddSlider("autocounterdelay", {
Text = "Counter Delay",
Default = 0.05,
Min = 0,
Max = 0.5,
Rounding = 2,
Callback = function(value117) v395.state.delay = value117 end,
})
v546.LeftGroupBox:AddToggle("autocounterjump", {
Text = "Counter Auto Jump",
Tooltip = "Jump before the counter, the block hitbox dies the moment you land",
Default = true,
Callback = function(value118) v395.state.autoJump = value118 end,
})
v546.LeftGroupBox:AddLabel("Auto Counter bind"):AddKeyPicker("autocounterbind", {
Default = "N",
Mode = "Press",
Text = "Auto Counter",
Callback = function()
local autocounter = toggles.autocounter
if autocounter then
autocounter:SetValue(not autocounter.Value)
end
end,
})
v546.AutoSetGroup = v545.Main:AddLeftGroupbox("Auto Set")
v546.AutoSetGroup:AddToggle("autoset", {
Text = "Auto Set",
Tooltip = "Aims and fires a set at the target",
Default = false,
Callback = function(value119)
v323.enabled = value119
if value119 then
v323.start()
else
v323.stop()
end
end,
})
v546.AutoSetGroup:AddDropdown("autosettarget", {
Values = { "Nearest", "Random" },
Default = "Nearest",
Text = "Target Mode",
Callback = function(value120) v323.mode = value120 end,
})
v546.AutoSetGroup:AddLabel("Set keybind"):AddKeyPicker("autosetfirebind", {
Default = "F",
Mode = "Press",
Text = "Set",
NoUI = false,
Callback = function()
if not v323.enabled then
return
end
if v323.fire() then
v174:Notify("Set fired")
else
v174:Notify("No target or no ball")
end
end,
})
v546.AimSetGroup = v545.Main:AddLeftGroupbox("Aim Set")
v546.AimSetGroup:AddToggle("aimset", {
Text = "Aim Set",
Tooltip = "Auto-aims any JumpSet at the target",
Default = false,
Callback = function(value121)
v329.enabled = value121
if value121 then
v329.start()
else
v329.stop()
end
end,
})
v546.AimSetGroup:AddDropdown("aimsettarget", {
Values = { "Nearest", "Random" },
Default = "Nearest",
Text = "Target Mode",
Callback = function(value122) v329.mode = value122 end,
})
v546.HitboxGroup = v545.Main:AddRightGroupbox("Hitbox Settings")
v546.HitboxGroup:AddToggle("hitboxenable", {
Text = "Enable Hitbox",
Tooltip = "Turn Hitbox ON/OFF",
Default = false,
Callback = function(value123)
if value123 then
enableHitbox()
else
disableHitbox()
end
end,
})
v546.HitboxGroup:AddSlider("hitboxsize", {
Text = "Hitbox Size",
Tooltip = "Reach in studs, the server refuses anything past 20",
Default = 5,
Min = 0,
Max = 20,
Rounding = 1,
Callback = function(value124) setHitboxScale(value124) end,
})
v546.HitboxGroup:AddDropdown("hitboxcolor", {
Values = {
"Invisible", "White", "Green", "Blue", "Red", "Yellow", "Purple", "Orange", "Pink",
},
Default = "Blue",
Text = "Hitbox Color",
Callback = function(value125)
local Color3_5 = Color3.fromRGB(255, 255, 255)
local Color3_6 = Color3.fromRGB(255, 255, 255)
local Color3_7 = Color3.fromRGB(0, 255, 0)
local Color3_8 = Color3.fromRGB(0, 0, 255)
local Color3_9 = Color3.fromRGB(255, 0, 0)
local Color3_10 = Color3.fromRGB(255, 255, 0)
local Color3_11 = Color3.fromRGB(128, 0, 128)
local Color3_12 = Color3.fromRGB(255, 165, 0)
local Color3_13 = Color3.fromRGB(255, 105, 180)
local v547 = {
Invisible = 1,
White = 0.3,
Green = 0.3,
Blue = 0.3,
Red = 0.3,
Yellow = 0.3,
Purple = 0.3,
Orange = 0.3,
Pink = 0.3,
}
setHitboxColor(({
Invisible = Color3_5,
White = Color3_6,
Green = Color3_7,
Blue = Color3_8,
Red = Color3_9,
Yellow = Color3_10,
Purple = Color3_11,
Orange = Color3_12,
Pink = Color3_13,
})[value125] or Color3.fromRGB(0, 0, 255))
setHitboxTransparency(v547[value125] or 0.3)
if v178 then
f39(v179)
end
end,
})
v546.HitboxGroup:AddButton({ Text = "Remove Hitboxes", Func = function() f37() end })
v546.HitboxGroup:AddButton({
Text = "Show Stop Ball",
Func = function()
v189 = not v189
if textButton4 then
textButton4.Visible = v189
else
textButton4 = f82()
end
end,
})
v546.HitboxGroup:AddButton({
Text = "Show Aim",
Func = function()
v190 = not v190
if textButton5 then
textButton5.Visible = v190
else
textButton5 = f93()
end
end,
})
do
v546.GraphicsGroup = v545.Graphics:AddLeftGroupbox("Graphics Settings")
v546.GraphicsGroup:AddToggle("antilag", {
Text = "Anti-Lag",
Tooltip = "Reduce graphics for better performance",
Default = false,
Callback = function(value126)
if value126 then
f120()
else
f119()
end
end,
})
v546.GraphicsGroup:AddToggle("scoreeffectvisuals", {
Text = "Preserve Score Effect Visuals (FPS Friendly)",
Tooltip = "Preserves recognizable score-effect particles, lights, beams, trails, glow, and textures from Anti-Lag changes. Does not force Roblox engine graphics to maximum.",
Default = false,
Callback = function(value)
_G.LOCOPANI_PRESERVE_SCORE_EFFECTS = value == true
LOCOPANI_SCORE_QUALITY_ENABLED = false
LOCOPANI_RestoreTemporaryScoreQuality()
if value and v231 then
local restoreList = {}
for instance, savedProperties in pairs(v231) do
local ancestor = instance
local isScoreEffect = false
for _ = 1, 12 do
if not ancestor then break end
local lowerName = string.lower(ancestor.Name)
if string.find(lowerName, "score", 1, true)
or string.find(lowerName, "effect", 1, true)
or string.find(lowerName, "supernova", 1, true)
or string.find(lowerName, "groundhit", 1, true)
or string.find(lowerName, "impact", 1, true)
or string.find(lowerName, "point", 1, true)
or string.find(lowerName, "vfx", 1, true)
or string.find(lowerName, "particle", 1, true)
or string.find(lowerName, "aura", 1, true)
or string.find(lowerName, "burst", 1, true)
or string.find(lowerName, "celebration", 1, true)
or string.find(lowerName, "hitindicator", 1, true)
or string.find(lowerName, "spike", 1, true)
or string.find(lowerName, "shockwave", 1, true)
or string.find(lowerName, "ring", 1, true)
or string.find(lowerName, "glow", 1, true)
or string.find(lowerName, "flash", 1, true)
or string.find(lowerName, "spark", 1, true)
or string.find(lowerName, "explosion", 1, true)
or string.find(lowerName, "nova", 1, true)
or string.find(lowerName, "charge", 1, true)
or string.find(lowerName, "trail", 1, true)
or string.find(lowerName, "beam", 1, true) then
isScoreEffect = true
break
end
ancestor = ancestor.Parent
end
if isScoreEffect then
table.insert(restoreList, {instance = instance, properties = savedProperties})
end
end
for _, entry in ipairs(restoreList) do
for property, originalValue in pairs(entry.properties) do
pcall(function() entry.instance[property] = originalValue end)
end
v231[entry.instance] = nil
end
end
end,
})
do
local LOCOPANI_GRAPHICS_PROFILE = "Balanced Graphics"
local LOCOPANI_GRAPHICS_APPLYING = false
local LOCOPANI_GRAPHICS_ORIGINAL_QUALITY = nil
local LOCOPANI_GRAPHICS_ORIGINAL_SAVED_QUALITY = nil
v546.GraphicsGroup:AddDropdown("graphicsquality", {
Text = "Graphics Optimizer",
Tooltip = "Choose a local graphics profile. Higher quality may reduce FPS on weaker PCs.",
Values = {"Balanced Graphics", "Ultra Graphics", "FPS Boost", "Restore Default"},
Default = "Balanced Graphics",
Callback = function(profile)
if LOCOPANI_GRAPHICS_APPLYING or type(profile) ~= "string" then return end
LOCOPANI_GRAPHICS_APPLYING = true
local ok, err = pcall(function()
if LOCOPANI_GRAPHICS_ORIGINAL_QUALITY == nil then
f119()
local rendering = settings().Rendering
local userGameSettings = UserSettings():GetService("UserGameSettings")
LOCOPANI_GRAPHICS_ORIGINAL_QUALITY = rendering.QualityLevel
pcall(function()
LOCOPANI_GRAPHICS_ORIGINAL_SAVED_QUALITY = userGameSettings.SavedQualityLevel
end)
else
f119()
end
if profile == "FPS Boost" then
f120()
LOCOPANI_GRAPHICS_PROFILE = profile
v174:Notify("Graphics Optimizer: FPS Boost enabled")
elseif profile == "Balanced Graphics" or profile == "Ultra Graphics" then
local rendering = settings().Rendering
local userGameSettings = UserSettings():GetService("UserGameSettings")
local target = profile == "Ultra Graphics" and Enum.QualityLevel.Level10 or Enum.QualityLevel.Level06
rendering.QualityLevel = target
pcall(function()
userGameSettings.SavedQualityLevel = profile == "Ultra Graphics"
and Enum.SavedQualitySetting.QualityLevel10
or Enum.SavedQualitySetting.QualityLevel6
end)
LOCOPANI_GRAPHICS_PROFILE = profile
v174:Notify(profile .. " enabled. FPS depends on your PC and game settings.")
elseif profile == "Restore Default" then
local rendering = settings().Rendering
rendering.QualityLevel = LOCOPANI_GRAPHICS_ORIGINAL_QUALITY
pcall(function()
if LOCOPANI_GRAPHICS_ORIGINAL_SAVED_QUALITY ~= nil then
UserSettings():GetService("UserGameSettings").SavedQualityLevel = LOCOPANI_GRAPHICS_ORIGINAL_SAVED_QUALITY
end
end)
LOCOPANI_GRAPHICS_ORIGINAL_QUALITY = nil
LOCOPANI_GRAPHICS_ORIGINAL_SAVED_QUALITY = nil
LOCOPANI_GRAPHICS_PROFILE = profile
v174:Notify("Graphics quality restored to its original setting")
end
end)
if not ok then
warn("LOCOPANI Graphics Optimizer: " .. tostring(err))
pcall(function() v174:Notify("Graphics profile could not be fully applied") end)
end
LOCOPANI_GRAPHICS_APPLYING = false
end,
})
end
end
do
local skyOk, skyErr = pcall(function()
    local Lighting = game:GetService("Lighting")
    local faces = {"SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp"}
    local presets = {
        ["Nebula"] = {159454299, 159454296, 159454293, 159454286, 159454300, 159454288},
        ["Dark Sky"] = {570555736, 570555964, 570555800, 570555840, 570555882, 570555929},
        ["Vaporwave"] = {1417494030, 1417494146, 1417494253, 1417494402, 1417494499, 1417494643},
        ["Twilight"] = {264908339, 264907909, 264909420, 264909758, 264908886, 264907379},
        ["Clouds"] = {570557514, 570557775, 570557559, 570557620, 570557672, 570557727},
        ["Alien Red"] = {7123385217, 7123387679, 7123390433, 7123394786, 7123402505, 7123412196},
        ["Zero Two"] = {105409495721324,105409495721324,105409495721324,105409495721324,105409495721324,105409495721324},
        ["Reze"] = {90402540714975,90402540714975,90402540714975,90402540714975,90402540714975,90402540714975},
    }
    local original = {}
    local createdSky
    local function restore()
        for sky, properties in pairs(original) do
            if sky.Parent then
                for name, value in pairs(properties) do
                    pcall(function() sky[name] = value end)
                end
            end
        end
        table.clear(original)
        if createdSky then
            -- Remove references recorded by the existing graphics optimizer before destroying our sky.
            if type(v231) == "table" then v231[createdSky] = nil end
            pcall(function() createdSky:Destroy() end)
            createdSky = nil
        end
    end
    local function apply(name)
        if type(name) == "table" then name = name[1] end
        if name == "Original" then
            restore()
            v174:Notify("Skychanger: original sky restored")
            return true
        end
        local preset = presets[name]
        if not preset then return false end
        local ok, err = pcall(function()
            local skies = {}
            for _, child in ipairs(Lighting:GetChildren()) do
                if child:IsA("Sky") then table.insert(skies, child) end
            end
            if #skies == 0 then
                createdSky = Instance.new("Sky")
                createdSky.Name = "LOCOPANI_LocalSky"
                createdSky.Parent = Lighting
                skies[1] = createdSky
            end
            for _, sky in ipairs(skies) do
                if sky ~= createdSky and not original[sky] then
                    local saved = {}
                    for _, face in ipairs(faces) do saved[face] = sky[face] end
                    original[sky] = saved
                end
                for index, face in ipairs(faces) do
                    sky[face] = "rbxassetid://" .. tostring(preset[index])
                end
            end
        end)
        if ok then
            v174:Notify("Skychanger: " .. name)
            return true
        else
            restore()
            warn("LOCOPANI Skychanger: " .. tostring(err))
            v174:Notify("Skychanger: could not apply sky")
            return false
        end
    end
    local env = (type(getgenv) == "function" and getgenv()) or _G
    local session = env.LOCOPANI_SESSION
    if type(session) == "table" then session.restoreLocalSky = restore end
    local group = v545.Graphics:AddLeftGroupbox("Skychanger")
    local standardControl, customControl
    local activeSource
    local function choice(value)
        if type(value)=="table" then return value[1] end
        return value
    end
    standardControl = group:AddDropdown("locopani_skychanger", {
        Text = "Skychanger",
        Tooltip = "Local sky appearance. Select Original to restore the game sky.",
        Values = {"Original", "Nebula", "Dark Sky", "Vaporwave", "Twilight", "Clouds", "Alien Red"},
        Default = "Original",
        Callback = function(value)
            local name=choice(value)
            if name=="Original" then
                if activeSource~="custom" then apply("Original"); activeSource=nil end
                return
            end
            if apply(name) then
                activeSource="standard"
                if customControl then customControl:SetValue("Desativado",true) end
            end
        end,
    })
    customControl = group:AddDropdown("locopani_custom_skybox", {
        Text = "Custom Skybox",
        Tooltip = "Zero Two ou Reze. Desativado restaura o céu original quando o preset personalizado estiver ativo.",
        Values = {"Desativado", "Zero Two", "Reze"},
        Default = "Desativado",
        Callback = function(value)
            local name=choice(value)
            if name=="Desativado" then
                if activeSource=="custom" then apply("Original"); activeSource=nil end
                return
            end
            if (name=="Zero Two" or name=="Reze") and apply(name) then
                activeSource="custom"
                if standardControl then standardControl:SetValue("Original",true) end
            end
        end,
    })
end)
if not skyOk then
    warn("[LOCOPANI] Skychanger UI: " .. tostring(skyErr))
end
end
-- LOCOPANI: local cosmetic weather (no remote assets or server changes).
do
    local weatherOk, weatherErr = pcall(function()
        local world = game:GetService("Workspace")
        local runService = game:GetService("RunService")
        local env = (type(getgenv) == "function" and getgenv()) or _G
        local session = env.LOCOPANI_SESSION
        local weather = { mode = "Off", intensity = "Medium", folder = nil, tiles = {}, emitters = {}, connection = nil }
        -- A 3 x 3 grid covers 240 x 240 studs around the current camera.
        local TILE = 80
        local rates = { Low = 180, Medium = 400, High = 720 }

        local function destroyWeather()
            if weather.connection then
                weather.connection:Disconnect()
                weather.connection = nil
            end
            if type(v231) == "table" then
                for _, emitter in ipairs(weather.emitters) do v231[emitter] = nil end
                for _, tile in ipairs(weather.tiles) do v231[tile.part] = nil end
            end
            if weather.folder then weather.folder:Destroy() end
            weather.folder = nil
            weather.tiles = {}
            weather.emitters = {}
            weather.mode = "Off"
        end

        local function updateRates()
            local count = #weather.emitters
            if count == 0 then return end
            local rate = (rates[weather.intensity] or rates.Medium) / count
            for _, emitter in ipairs(weather.emitters) do emitter.Rate = rate end
        end

        local function makeEmitter(part, isSakura)
            local emitter = Instance.new("ParticleEmitter")
            emitter.Name = isSakura and "LOCOPANI_SakuraParticles" or "LOCOPANI_SnowParticles"
            emitter.Enabled = true
            emitter.Texture = isSakura and "rbxasset://textures/particles/smoke_main.dds"
                or "rbxasset://textures/particles/sparkles_main.dds"
            emitter.Color = isSakura and ColorSequence.new(Color3.fromRGB(255, 200, 222), Color3.fromRGB(255, 128, 181))
                or ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(222, 239, 255))
            emitter.Size = isSakura and NumberSequence.new({NumberSequenceKeypoint.new(0, 0.45, 0.12), NumberSequenceKeypoint.new(1, 0.36, 0.08)})
                or NumberSequence.new({NumberSequenceKeypoint.new(0, 0.32, 0.10), NumberSequenceKeypoint.new(1, 0.24, 0.06)})
            emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.12, 0.05), NumberSequenceKeypoint.new(0.85, 0.15), NumberSequenceKeypoint.new(1, 1)})
            emitter.LightEmission = isSakura and 0.15 or 0.35
            emitter.LightInfluence = 0.15
            emitter.EmissionDirection = Enum.NormalId.Bottom
            emitter.SpreadAngle = Vector2.new(18, 18)
            emitter.Lifetime = NumberRange.new(5, 7)
            emitter.Speed = isSakura and NumberRange.new(5, 8) or NumberRange.new(6, 10)
            emitter.Acceleration = isSakura and Vector3.new(1.2, -0.9, 0.7) or Vector3.new(0.5, -1.2, 0.2)
            emitter.Rotation = NumberRange.new(-180, 180)
            emitter.RotSpeed = isSakura and NumberRange.new(-65, 65) or NumberRange.new(-20, 20)
            emitter.LockedToPart = false
            emitter.Rate = 0
            pcall(function()
                emitter.Shape = Enum.ParticleEmitterShape.Box
                emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
            end)
            if isSakura then
                pcall(function() emitter.Squash = NumberSequence.new(-0.45) end)
            end
            emitter.Parent = part
            table.insert(weather.emitters, emitter)
        end

        local function applyWeather(mode)
            if type(mode) == "table" then mode = mode[1] end
            if mode ~= "Off" and mode ~= "Snow" and mode ~= "Sakura" and mode ~= "Snow + Sakura" then return end
            if weather.mode == mode and weather.folder and weather.folder.Parent then return end
            destroyWeather()
            if mode == "Off" then return end
            local ok, err = pcall(function()
                local folder = Instance.new("Folder")
                folder.Name = "LOCOPANI_WeatherField"
                weather.folder = folder
                local lastCenter
                local function cameraCenter()
                    local cam = world.CurrentCamera
                    if not cam then return nil end
                    local pos = cam.CFrame.Position
                    -- Snap horizontal movement in small steps so particles do not track every frame.
                    return Vector3.new(math.floor(pos.X / 20 + 0.5) * 20,
                        math.floor(pos.Y / 8 + 0.5) * 8 + 22,
                        math.floor(pos.Z / 20 + 0.5) * 20)
                end
                local center = cameraCenter()
                if not center then error("Camera unavailable") end
                for x = -1, 1 do
                    for z = -1, 1 do
                        local part = Instance.new("Part")
                        part.Name = "LOCOPANI_WeatherTile"
                        part.Size = Vector3.new(TILE, 12, TILE)
                        part.Transparency = 1
                        part.Anchored = true
                        part.CanCollide = false
                        part.CanTouch = false
                        part.CanQuery = false
                        part.CastShadow = false
                        local offset = Vector3.new(x * TILE, 0, z * TILE)
                        part.Position = center + offset
                        part.Parent = folder
                        table.insert(weather.tiles, { part = part, offset = offset })
                        if mode == "Snow" or mode == "Snow + Sakura" then makeEmitter(part, false) end
                        if mode == "Sakura" or mode == "Snow + Sakura" then makeEmitter(part, true) end
                    end
                end
                updateRates()
                folder.Parent = world
                weather.mode = mode
                lastCenter = center
                local elapsed = 0
                weather.connection = runService.Heartbeat:Connect(function(dt)
                    elapsed = elapsed + dt
                    if elapsed < 0.25 then return end
                    elapsed = 0
                    if not folder.Parent or (type(session) == "table" and session.active == false) then
                        destroyWeather()
                        return
                    end
                    local target = cameraCenter()
                    if not target or target == lastCenter then return end
                    if (target - lastCenter).Magnitude > TILE * 1.5 then
                        for _, emitter in ipairs(weather.emitters) do emitter:Clear() end
                    end
                    for _, tile in ipairs(weather.tiles) do
                        tile.part.Position = target + tile.offset
                    end
                    lastCenter = target
                end)
            end)
            if not ok then
                destroyWeather()
                warn("[LOCOPANI] Weather: " .. tostring(err))
                pcall(function() v174:Notify("Weather: could not apply particles") end)
            end
        end

        if type(session) == "table" then session.destroyLocalWeather = destroyWeather end
        local group = v545.Graphics:AddRightGroupbox("Weather Effects")
        group:AddDropdown("locopani_weather_mode", {
            Text = "Weather Particles",
            Tooltip = "Wide-area local snow and pink Sakura particles (240 x 240 studs).",
            Values = {"Off", "Snow", "Sakura", "Snow + Sakura"},
            Default = "Off",
            Callback = applyWeather,
        })
        group:AddDropdown("locopani_weather_density", {
            Text = "Particle Amount",
            Tooltip = "Low = less particles, High = more particles. Low is best for FPS.",
            Values = {"Low", "Medium", "High"},
            Default = "Medium",
            Callback = function(value)
                if type(value) == "table" then value = value[1] end
                if rates[value] then weather.intensity = value; updateRates() end
            end,
        })
    end)
    if not weatherOk then warn("[LOCOPANI] Weather UI: " .. tostring(weatherErr)) end
end
-- LOCOPANI: local cosmetic avatar companion with mirrored joint poses.
do
    local companionOk, companionErr = pcall(function()
        local Players = game:GetService("Players")
        local Marketplace = game:GetService("MarketplaceService")
        local Run = game:GetService("RunService")
        local player = Players.LocalPlayer
        local env = (type(getgenv) == "function" and getgenv()) or _G
        local session = env.LOCOPANI_SESSION
        local pet = {enabled = false, generation = 0, model = nil, connection = nil, side = "Right", pose = nil, source = nil, joints = {}, loading = false}
        local assets = {73200524081196, 113404241616560, 79821454369692}
        local referenceUser = "yoko20276"
        local function notify(msg)
            warn("[LOCOPANI Reze] " .. tostring(msg))
            pcall(function() v174:Notify(tostring(msg)) end)
        end
        local function clearModel()
            if pet.model then
                if type(v231) == "table" then
                    for _, object in ipairs(pet.model:GetDescendants()) do v231[object] = nil end
                end
                pet.model:Destroy()
            end
            pet.model, pet.pose, pet.source = nil, nil, nil
            pet.joints = {}
        end
        local function stop()
            pet.enabled = false
            pet.generation = pet.generation + 1
            pet.loading = false
            if pet.connection then pet.connection:Disconnect(); pet.connection = nil end
            clearModel()
        end
        local function description()
            local ok, result = pcall(function()
                local id = Players:GetUserIdFromNameAsync(referenceUser)
                return Players:GetHumanoidDescriptionFromUserIdAsync(id)
            end)
            local desc = ok and result or Instance.new("HumanoidDescription")
            if not ok then
                local skin = Color3.fromRGB(240, 213, 192)
                for _, name in ipairs({"HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor"}) do desc[name] = skin end
                desc.HeightScale, desc.WidthScale, desc.DepthScale = 1, 0.8, 0.85
            end
            local accessories = desc:GetAccessories(true)
            local properties = {Head = "Head", DynamicHead = "Head", Face = "Face", Shirt = "Shirt", Pants = "Pants", TShirt = "GraphicTShirt"}
            local kinds = {HairAccessory = "Hair", Hat = "Hat", FaceAccessory = "Face", NeckAccessory = "Neck", ShoulderAccessory = "Shoulder", FrontAccessory = "Front", BackAccessory = "Back", WaistAccessory = "Waist", TShirtAccessory = "TShirt", ShirtAccessory = "Shirt", PantsAccessory = "Pants", JacketAccessory = "Jacket", SweaterAccessory = "Sweater", ShortsAccessory = "Shorts", DressSkirtAccessory = "DressSkirt", LeftShoeAccessory = "LeftShoe", RightShoeAccessory = "RightShoe"}
            local fallback = {"HairAccessory", "Shirt", "Pants"}
            local rigid = {Hair = true, Hat = true, Face = true, Neck = true, Shoulder = true, Front = true, Back = true, Waist = true}
            local missing = {}
            for i, id in ipairs(assets) do
                local found = false
                for _, property in ipairs({"Head", "Face", "Shirt", "Pants", "GraphicTShirt"}) do
                    if desc[property] == id then found = true end
                end
                for _, item in ipairs(accessories) do if item.AssetId == id then found = true end end
                if not found then
                    local infoOk, info = pcall(function() return Marketplace:GetProductInfo(id, Enum.InfoType.Asset) end)
                    local name
                    if infoOk then
                        for _, enumItem in ipairs(Enum.AssetType:GetEnumItems()) do
                            if enumItem.Value == info.AssetTypeId then name = enumItem.Name; break end
                        end
                    else
                        name = fallback[i]
                    end
                    if name and properties[name] then
                        desc[properties[name]] = id
                    elseif name and kinds[name] then
                        local kind = kinds[name]
                        local kindEnum = Enum.AccessoryType[kind]
                        for j = #accessories, 1, -1 do
                            if accessories[j].AccessoryType == kindEnum then table.remove(accessories, j) end
                        end
                        table.insert(accessories, {AssetId = id, AccessoryType = kindEnum, IsLayered = not rigid[kind], Order = i})
                    else
                        table.insert(missing, tostring(id))
                    end
                end
            end
            desc:SetAccessories(accessories, true)
            if #missing > 0 then notify("Tipo de item nao reconhecido: " .. table.concat(missing, ", ")) end
            return desc
        end
        -- Read the final visible pose, including Motor6D and AnimationConstraint rigs.
        local r6 = {{"HumanoidRootPart", "Torso"}, {"Torso", "Head"},
            {"Torso", "Left Arm"}, {"Torso", "Right Arm"}, {"Torso", "Left Leg"}, {"Torso", "Right Leg"}}
        local r15 = {{"HumanoidRootPart", "LowerTorso"}, {"LowerTorso", "UpperTorso"}, {"UpperTorso", "Head"},
            {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
            {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
            {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
            {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"}}
        local function jointMap(model)
            local map = {}
            for _, joint in ipairs(model:GetDescendants()) do
                local a, b, c0, c1
                if joint:IsA("Motor6D") then
                    a, b, c0, c1 = joint.Part0, joint.Part1, joint.C0, joint.C1
                elseif joint:IsA("AnimationConstraint") then
                    local att0, att1 = joint.Attachment0, joint.Attachment1
                    if att0 and att1 then
                        a, b, c0, c1 = att0.Parent, att1.Parent, att0.CFrame, att1.CFrame
                    end
                end
                if a and b and a:IsA("BasePart") and b:IsA("BasePart") then
                    map[a.Name .. "|" .. b.Name] = {c0, c1, joint}
                    map[b.Name .. "|" .. a.Name] = {c1, c0, joint}
                end
            end
            return map
        end
        local function buildPoseMap(character, model, rig)
            local sourceJoints, targetJoints = jointMap(character), jointMap(model)
            local pairsOut = {}
            for _, names in ipairs(rig == Enum.HumanoidRigType.R6 and r6 or r15) do
                local a, b = character:FindFirstChild(names[1]), character:FindFirstChild(names[2])
                local c, d = model:FindFirstChild(names[1]), model:FindFirstChild(names[2])
                if a and b and c and d and a:IsA("BasePart") and b:IsA("BasePart") and c:IsA("BasePart") and d:IsA("BasePart") then
                    local key = names[1] .. "|" .. names[2]
                    local sj, tj = sourceJoints[key], targetJoints[key]
                    local entry = {a = a, b = b, c = c, d = d, sj = sj, tj = tj,
                        rest = c.CFrame:ToObjectSpace(d.CFrame)}
                    -- Only the cosmetic rig is modified. Its body parts are explicitly posed;
                    -- leave accessory welds intact so clothes and hair follow the avatar.
                    d.Anchored = true
                    if tj then pcall(function() tj[3].Enabled = false end) end
                    table.insert(pairsOut, entry)
                end
            end
            return pairsOut
        end
        local function mirrorPose(entry)
            if not (entry.a.Parent and entry.b.Parent and entry.c.Parent and entry.d.Parent) then return end
            local relative = entry.a.CFrame:ToObjectSpace(entry.b.CFrame)
            local sj, tj = entry.sj, entry.tj
            if sj and tj then
                -- Solve the animation offset from the already evaluated world-space pose.
                local offset = sj[1]:Inverse() * relative * sj[2]
                entry.d.CFrame = entry.c.CFrame * tj[1] * offset * tj[2]:Inverse()
            else
                -- Fallback for custom rigs without conventional joint instances.
                local pos, from, to = relative.Position, entry.a.Size, entry.c.Size
                local scaled = Vector3.new(pos.X * to.X / math.max(from.X, 0.01),
                    pos.Y * to.Y / math.max(from.Y, 0.01), pos.Z * to.Z / math.max(from.Z, 0.01))
                entry.d.CFrame = entry.c.CFrame * CFrame.new(scaled) * relative.Rotation
            end
        end
        local function loadModel(character)
            if pet.loading then return end
            pet.loading = true
            local token = pet.generation
            task.spawn(function()
                local desc
                local model
                local success, failure = pcall(function()
                    desc = description()
                    local sourceHum = character:FindFirstChildOfClass("Humanoid")
                    local rig = sourceHum and sourceHum.RigType or Enum.HumanoidRigType.R15
                    -- Match the local rig where possible. R15 supports layered avatar clothing.
                    local made, result = pcall(function() return Players:CreateHumanoidModelFromDescriptionAsync(desc, rig) end)
                    if not made then
                        result = Players:CreateHumanoidModelFromDescription(desc, rig)
                    end
                    model = result
                    model.Name = "LOCOPANI_RezeCompanion"
                    local root = model:FindFirstChild("HumanoidRootPart")
                    local hum = model:FindFirstChildOfClass("Humanoid")
                    if not root or not hum then error("Avatar sem HumanoidRootPart ou Humanoid") end
                    for _, item in ipairs(model:GetDescendants()) do
                        if item:IsA("BasePart") then
                            item.Anchored = item == root
                            item.CanCollide, item.CanTouch, item.CanQuery = false, false, false
                            item.Massless = true
                            item.CastShadow = false
                        elseif item:IsA("Script") or item:IsA("LocalScript") then
                            item:Destroy()
                        end
                    end
                    hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                    hum.AutoRotate = false
                    hum.EvaluateStateMachine = false
                    model.PrimaryPart = root
                    local joints = buildPoseMap(character, model, rig)
                    if #joints == 0 then error("Nenhuma parte de avatar compativel encontrada") end
                    if not pet.enabled or token ~= pet.generation or character ~= player.Character then return end
                    clearModel()
                    pet.model, pet.source, pet.joints = model, character, joints
                    model = nil
                    notify("Reze carregada (" .. rig.Name .. ", " .. tostring(#joints) .. " articulacoes)")
                end)
                if desc then desc:Destroy() end
                if model then model:Destroy() end
                if token ~= pet.generation then return end
                pet.loading = false
                if not success then
                    stop()
                    notify("Nao foi possivel carregar Reze: " .. tostring(failure))
                    local toggle = toggles and toggles.locopani_companion_enabled
                    if toggle and toggle.SetValue then pcall(function() toggle:SetValue(false) end) end
                end
            end)
        end
        local function update(dt)
            if type(session) == "table" and session.active == false then stop(); return end
            local character = player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local hum = character and character:FindFirstChildOfClass("Humanoid")
            if not root or not hum or hum.Health <= 0 then
                if pet.model then pet.model.Parent = nil end
                pet.pose = nil
                return
            end
            if pet.source ~= character then
                if pet.model then clearModel() end
                loadModel(character)
                return
            end
            local model = pet.model
            if not model then loadModel(character); return end
            local otherHum = model:FindFirstChildOfClass("Humanoid")
            local otherRoot = model.PrimaryPart
            if not otherHum or not otherRoot then clearModel(); return end
            local side = pet.side == "Left" and -1 or 1
            local height = (otherHum.HipHeight + otherRoot.Size.Y/2) - (hum.HipHeight + root.Size.Y/2)
            if hum.RigType == Enum.HumanoidRigType.R6 then
                local a = character:FindFirstChild("Left Leg")
                local b = model:FindFirstChild("Left Leg")
                height = height + (b and b.Size.Y or 0) - (a and a.Size.Y or 0)
            end
            local target = root.CFrame * CFrame.new(side * 3.7, height, 0.7)
            if not pet.pose or (pet.pose.Position - target.Position).Magnitude > 18 then pet.pose = target
            else pet.pose = pet.pose:Lerp(target, 1 - math.exp(-20 * dt)) end
            if not model.Parent then model.Parent = workspace end
            otherRoot.CFrame = pet.pose
            for _, pair in ipairs(pet.joints) do mirrorPose(pair) end
        end
        local function start()
            if pet.enabled then return end
            pet.enabled = true
            pet.generation = pet.generation + 1
            -- Read evaluated limb positions immediately before rendering.
            pet.connection = Run.RenderStepped:Connect(function(dt)
                local ok, err = pcall(update, dt)
                if not ok then stop(); notify("Companion: " .. tostring(err)) end
            end)
        end
        if type(session) == "table" then session.destroyAnimeCompanion = stop end
        local group = v545.Graphics:AddRightGroupbox("Anime Companion")
        group:AddToggle("locopani_companion_enabled", {
            Text = "Reze Companion",
            Tooltip = "Local avatar with mirrored character poses. No gameplay effects.",
            Default = false,
            Callback = function(value) if value == true then start() else stop() end end,
        })
        group:AddDropdown("locopani_companion_side", {
            Text = "Companion Side",
            Values = {"Right", "Left"},
            Default = "Right",
            Callback = function(value)
                if type(value) == "table" then value = value[1] end
                if value == "Right" or value == "Left" then pet.side = value end
            end,
        })
    end)
    if not companionOk then warn("[LOCOPANI] Anime Companion UI: " .. tostring(companionErr)) end
end


-- LOCOPANI: local Reze reaction overlay (read-only events, no gameplay actions).
do
    local ok, err = pcall(function()
        local Players = game:GetService("Players")
        local SoundService = game:GetService("SoundService")
        local ReplicatedStorage = game:GetService("ReplicatedStorage")
        local UIS = game:GetService("UserInputService")
        local player = Players.LocalPlayer
        local env = (type(getgenv) == "function" and getgenv()) or _G
        local session = env.LOCOPANI_SESSION
        local portraits = {Bored = "111729160496813", Happy = "125468087665999", Sad = "114447395353369", Blushing = "70670221370247", Laughing = "95151398691134"}
        local reactions = {
            Score = {"128643793951060", "Happy"},
            Lobby = {"106224770533438", "Bored"},
            Win = {"120021344167738", "Blushing"},
            LostPoint = {"76312052895372", "Sad"},
            Start = {"112029761207492", "Laughing"},
            Lose = {"83315277110972", "Sad"},
            Normal = {"103290826270194", "Bored"},
            AFK = {"119292817008635", "Blushing"},
            MatchPoint = {"89331887144677", "Blushing"},
        }
        local labels = {"Scored point", "Lobby / activation", "Won match", "Lost point", "Match start", "Lost match", "Normal voice", "AFK", "Match point"}
        local keys = {"Score", "Lobby", "Win", "LostPoint", "Start", "Lose", "Normal", "AFK", "MatchPoint"}
        local selected = keys[1]
        local overlay, voice, automatic, periodic = false, false, true, true
        local positionX, positionY, size, volume = 100, 68, 28, 1.0
        local gui, image, sound
        local conns = {}
        local running, generation = false, 0
        local lastInput, lastSpeech, poseUntil = os.clock(), os.clock(), 0
        local afkPlayed = false
        local pose = "Bored"
        local lastEvents = {}
        local function notify(message)
            pcall(function() v174:Notify("Reze: " .. tostring(message)) end)
        end
        local function connect(signal, callback)
            local c = signal:Connect(callback)
            table.insert(conns, c)
            return c
        end
        local function place()
            if not image then return end
            local x, y = positionX / 100, positionY / 100
            -- Matching the anchor to the position keeps the portrait inside its available screen area.
            image.AnchorPoint = Vector2.new(x, y)
            image.Position = UDim2.new(x, 8 * (1 - 2 * x), y, 8 * (1 - 2 * y))
            image.Size = UDim2.fromScale(math.min(0.85, size / 100 * (0.32 / 0.28)), size / 100)
        end
        local function ensureImage()
            if gui and gui.Parent then return end
            local pg = player:FindFirstChildOfClass("PlayerGui")
            if not pg then return end
            gui = Instance.new("ScreenGui")
            gui.Name = "LOCOPANI_RezeOverlay"
            gui.ResetOnSpawn = false
            gui.DisplayOrder = 15
            gui.IgnoreGuiInset = false
            image = Instance.new("ImageLabel")
            image.Name = "Portrait"
            image.BackgroundTransparency = 1
            image.BorderSizePixel = 0
            image.Active = false
            image.Selectable = false
            image.ScaleType = Enum.ScaleType.Fit
            image.Image = "rbxassetid://" .. portraits[pose]
            image.Parent = gui
            place()
            gui.Parent = pg
        end
        local function showPose(mood)
            pose = mood
            if overlay then
                ensureImage()
                if image then image.Image = "rbxassetid://" .. portraits[mood] end
            end
        end
        local function play(key, manual)
            local r = reactions[key]
            if not r then return end
            if not manual and (not running or not automatic) then return end
            local now = os.clock()
            if not manual and now - (lastEvents[key] or -100) < ((key == "Score" or key == "LostPoint") and 3 or 8) then return end
            -- Avoid overlapping speeches; important reactions may interrupt idle speech.
            if not manual and (key == "Normal" or key == "AFK") and sound and sound.IsPlaying then return end
            lastEvents[key] = now
            showPose(r[2])
            poseUntil = now + 6
            lastSpeech = now
            if voice or manual then
                if not sound then
                    sound = Instance.new("Sound")
                    sound.Name = "LOCOPANI_RezeVoice"
                    sound.Looped = false
                    sound.Parent = SoundService
                end
                sound:Stop()
                sound.SoundId = "rbxassetid://" .. r[1]
                sound.Volume = volume
                sound:Play()
                lastSpeech = now
                local expected = sound.SoundId
                local activeSound = sound
                if manual then
                    task.delay(5, function()
                        if sound == activeSound and sound and sound.SoundId == expected and not sound.IsLoaded then
                            notify("Audio nao carregou. Verifique a moderacao e permissao do asset.")
                        end
                    end)
                end
            end
        end
        local function visible(label, pg)
            local p = label
            while p and p ~= pg do
                if p:IsA("GuiObject") and not p.Visible then return false end
                if p:IsA("ScreenGui") and (not p.Enabled or string.find(string.lower(p.Name), "locopani", 1, true)) then return false end
                p = p.Parent
            end
            return p == pg
        end
        -- Only exact, visible game announcements. The source does not establish the live game's match-result schema.
        local notices = {
            ["victory"] = "Win", ["you won!"] = "Win", ["you win!"] = "Win", ["vitória"] = "Win", ["você venceu!"] = "Win", ["vitoria!"] = "Win",
            ["defeat"] = "Lose", ["you lost!"] = "Lose", ["you lose!"] = "Lose", ["derrota"] = "Lose", ["você perdeu!"] = "Lose",
            ["match started"] = "Start", ["match start!"] = "Start", ["partida iniciada"] = "Start", ["partida começou!"] = "Start",
            ["match point"] = "MatchPoint", ["match point!"] = "MatchPoint", ["ponto decisivo"] = "MatchPoint", ["ponto da partida"] = "MatchPoint",
            ["point lost"] = "LostPoint", ["ponto perdido"] = "LostPoint", ["you lost the point"] = "LostPoint",
        }
        local function scan()
            local pg = player:FindFirstChildOfClass("PlayerGui")
            local seen = {}
            local playMenu, inventoryMenu = false, false
            if not pg then return seen, false end
            for _, object in ipairs(pg:GetDescendants()) do
                if (object:IsA("TextLabel") or object:IsA("TextButton")) and visible(object, pg) then
                    local text = string.lower((object.Text or ""):gsub("<[^>]->", ""):gsub("^%s+", ""):gsub("%s+$", ""))
                    local event = notices[text]
                    if event then seen[event] = true end
                    if text == "jogar" or text == "play" then playMenu = true end
                    if text == "inventário" or text == "inventory" then inventoryMenu = true end
                end
            end
            return seen, playMenu and inventoryMenu
        end
        local function stop()
            running = false
            generation = generation + 1
            for _, c in ipairs(conns) do c:Disconnect() end
            table.clear(conns)
            if sound then sound:Destroy(); sound = nil end
            if gui then gui:Destroy(); gui, image = nil, nil end
            pose = "Bored"
        end
        local function start()
            if running then return end
            running = true
            generation = generation + 1
            local token = generation
            lastInput, lastSpeech = os.clock(), os.clock()
            afkPlayed = false
            lastEvents = {}
            local function activity()
                lastInput = os.clock()
                afkPlayed = false
            end
            connect(UIS.InputBegan, activity)
            connect(UIS.InputChanged, activity)
            -- The existing source identifies OnFlashCard payloads with Context.PlacementId = ScoredPoint and Player.
            local success, event = pcall(function()
                return ReplicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.PlayerCardService.RE.OnFlashCard
            end)
            if success and typeof(event) == "Instance" and event:IsA("RemoteEvent") then
                connect(event.OnClientEvent, function(data)
                    if type(data) ~= "table" or type(data.Context) ~= "table" or data.Context.PlacementId ~= "ScoredPoint" then return end
                    local scorer = data.Player
                    if scorer == player then
                        play("Score")
                    elseif typeof(scorer) == "Instance" and scorer:IsA("Player") and player.Team and scorer.Team and player.Team ~= scorer.Team then
                        play("LostPoint")
                    end
                end)
            else
                notify("Evento de pontuacao indisponivel neste servidor.")
            end
            task.spawn(function()
                local initialOK, previous, wasLobby = pcall(scan)
                if not initialOK then previous, wasLobby = {}, false end
                while running and token == generation and (type(session) ~= "table" or session.active ~= false) do
                    task.wait(1)
                    if not running or token ~= generation then break end
                    local now = os.clock()
                    local char = player.Character
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    if hum and hum.MoveDirection.Magnitude > 0.05 then activity() end
                    local scanned, current, lobby = pcall(scan)
                    if scanned then
                        for _, key in ipairs({"Win", "Lose", "Start", "MatchPoint", "LostPoint"}) do
                            if current[key] and not previous[key] then play(key); break end
                        end
                        if lobby and not wasLobby then play("Lobby") end
                        previous, wasLobby = current, lobby
                    end
                    if now >= poseUntil and pose ~= "Bored" then showPose("Bored") end
                    if now - lastInput >= 60 and not afkPlayed then
                        if automatic and (not sound or not sound.IsPlaying) then
                            afkPlayed = true
                            play("AFK")
                        end
                    elseif periodic and not afkPlayed and now - lastSpeech >= 120 then
                        play("Normal")
                        lastSpeech = now
                    end
                end
            end)
        end
        local function refresh()
            if overlay or voice then start() else stop() end
        end
        local group = v545.Graphics:AddRightGroupbox("Reze Reactions")
        group:AddToggle("locopani_reze_overlay", {Text = "Reze on Screen", Default = false, Callback = function(value)
            overlay = value == true
            refresh()
            if overlay then showPose(pose) elseif gui then gui:Destroy(); gui, image = nil, nil end
        end})
        group:AddToggle("locopani_reze_voice", {Text = "Reze Voice", Default = false, Callback = function(value)
            local before = voice
            voice = value == true
            refresh()
            if voice and not before then play("Lobby", true) elseif not voice and sound then sound:Stop() end
        end})
        group:AddToggle("locopani_reze_auto", {Text = "Automatic Reactions", Default = true, Callback = function(value) automatic = value == true end})
        group:AddToggle("locopani_reze_periodic", {Text = "Normal Voice Every 2 Min", Default = true, Callback = function(value) periodic = value == true end})
        local xSlider = group:AddSlider("locopani_reze_overlay_x", {Text = "Horizontal Position (%)", Min = 0, Max = 100, Default = 100, Rounding = 0, Callback = function(value)
            positionX = math.clamp(tonumber(value) or 100, 0, 100)
            place()
        end})
        local ySlider = group:AddSlider("locopani_reze_overlay_y", {Text = "Vertical Position (%)", Min = 0, Max = 100, Default = 68, Rounding = 0, Callback = function(value)
            positionY = math.clamp(tonumber(value) or 68, 0, 100)
            place()
        end})
        group:AddDropdown("locopani_reze_overlay_side", {Text = "Position Preset", Values = {"Right", "Left", "Center"}, Default = "Right", Callback = function(value)
            if type(value) == "table" then value = value[1] end
            local target = ({Left = 0, Center = 50, Right = 100})[value]
            if target ~= nil then
                positionX = target
                if xSlider then xSlider:SetValue(target, true) end
                place()
            end
        end})
        local sizeSlider = group:AddSlider("locopani_reze_overlay_size", {Text = "Portrait Size (%)", Min = 10, Max = 75, Default = 28, Rounding = 0, Callback = function(value)
            size = math.clamp(tonumber(value) or 28, 10, 75)
            place()
        end})
        group:AddButton({Text = "Reset Portrait Layout", Func = function()
            positionX, positionY, size = 100, 68, 28
            if xSlider then xSlider:SetValue(positionX, true) end
            if ySlider then ySlider:SetValue(positionY, true) end
            if sizeSlider then sizeSlider:SetValue(size, true) end
            place()
        end})
        group:AddSlider("locopani_reze_volume", {Text = "Voice Volume (%)", Min = 0, Max = 150, Default = 100, Rounding = 0, Callback = function(value)
            volume = math.clamp((tonumber(value) or 100) / 100, 0, 1.5)
            if sound then sound.Volume = volume end
        end})
        group:AddDropdown("locopani_reze_test_event", {Text = "Test Reaction", Values = labels, Default = labels[1], Callback = function(value)
            if type(value) == "table" then value = value[1] end
            for i, label in ipairs(labels) do if label == value then selected = keys[i]; break end end
        end})
        group:AddButton({Text = "Test Voice / Expression", Func = function() play(selected, true) end})
        group:AddButton({Text = "Stop Voice", Func = function() if sound then sound:Stop() end end})
        if type(session) == "table" then session.destroyRezeReactions = stop end
    end)
    if not ok then warn("[LOCOPANI] Reze Reactions UI: " .. tostring(err)) end
end

-- LOCOPANI: local audio preferences and point notification.
do
    local ok, err = pcall(function()
        local SS = game:GetService("SoundService")
        local RS = game:GetService("ReplicatedStorage")
        local player = game:GetService("Players").LocalPlayer
        local pg = player:WaitForChild("PlayerGui")
        local session = ((type(getgenv)=="function" and getgenv()) or _G).LOCOPANI_SESSION
        local ids = {
            ["Som de magia anime"] = "77916558111960",
            ["Tuturu"] = "126297142437254",
            ["Re-zero"] = "127927190779663",
            ["Reze sound"] = "121813523046729",
        }
        local state = {all=false, effects=false, selected="Desativado", volume=.5, dead=false}
        local roots = {workspace, SS, pg}
        local watchers, muted, tracked = {}, {}, {}
        local pointConnection, customSound
        local names, scoreIds = {}, {}
        local function notify(text)
            pcall(function() v174:Notify("Sounds: " .. text) end)
        end
        local function norm(text)
            return tostring(text or ""):lower():gsub("[^%w]", "")
        end
        local function isAudio(object)
            return object:IsA("Sound") or object:IsA("AudioPlayer")
        end
        local function idOf(sound)
            local ok, asset = pcall(function()
                if sound:IsA("Sound") then return sound.SoundId end
                return sound.Asset
            end)
            if not ok then return nil end
            return tostring(asset or ""):match("rbxassetid://(%d+)") or tostring(asset or ""):match("[?&]id=(%d+)") or tostring(asset or ""):match("^(%d+)$")
        end
        local function ownSound(sound)
            local node = sound
            while node and node ~= game do
                if tostring(node.Name):lower():find("locopani",1,true) then return true end
                node = node.Parent
            end
            return false
        end
        local function registerName(name)
            local key=norm(name)
            if #key < 4 then return end
            names[key]=true
            local short=key:gsub("scoreeffects?$", ""):gsub("vfx$", "")
            if #short>=4 and short~="score" and short~="effect" then names[short]=true end
        end
        local suffixes={"scoreeffect", "scoreeffects", "effect", "effects", "vfx", "sfx", "sound", "sounds", "audio", "clone", "explosion", "impact", "template", "model", "part", "emit", "emitter"}
        local function effectName(key)
            if names[key] or key:find("scoreeffect",1,true) or key:find("scorefx",1,true) then return true end
            local stem=key
            for _=1,5 do
                local before=stem
                stem=stem:gsub("%d+$", "")
                if names[stem] then return true end
                for _, suffix in ipairs(suffixes) do
                    if #stem>#suffix and stem:sub(-#suffix)==suffix then
                        stem=stem:sub(1,#stem-#suffix)
                        if names[stem] then return true end
                        break
                    end
                end
                if before==stem then break end
            end
            return false
        end
        local function effectPath(sound)
            local node=sound
            while node and node~=game do
                if effectName(norm(node.Name)) then return true end
                if node==workspace or node==SS or node==pg or node==RS then break end
                node=node.Parent
            end
            return false
        end
        local function learn(sound)
            if not ownSound(sound) and effectPath(sound) then
                local id=idOf(sound)
                if id and not scoreIds[id] then scoreIds[id]=true; return true end
            end
            return false
        end
        local function refreshNames()
            table.clear(names); table.clear(scoreIds)
            for _, name in ipairs(v205 or {}) do registerName(name) end
            for _, name in ipairs({"ScoreEffect", "ScoreEffects", "ScoreFX", "ScoreEffectSounds", "ScoreEffectAudio", "Supernova", "GroundHit1", "GroundHit2", "BlackHole", "GreenEnergy", "BallPortal", "TimeStopper", "EasterTimeStopper"}) do registerName(name) end
            -- Score effects may be stored under Assets.Effects, audio folders or modules.
            for _, object in ipairs(RS:GetDescendants()) do
                if isAudio(object) then learn(object) end
            end
            for _, root in ipairs(roots) do
                for _, object in ipairs(root:GetDescendants()) do
                    if isAudio(object) then learn(object) end
                end
            end
        end
        local function isEffect(sound)
            local id=idOf(sound)
            return (id~=nil and scoreIds[id]==true) or effectPath(sound)
        end
        local function release(sound)
            local entry=muted[sound]
            if not entry then return end
            muted[sound]=nil
            if entry.conn then entry.conn:Disconnect() end
            pcall(function() sound.Volume=entry.volume end)
        end
        local function shouldMute(sound)
            return not state.dead and not ownSound(sound) and (state.all or (state.effects and isEffect(sound)))
        end
        local function inspect(sound)
            if state.dead or not sound.Parent or not isAudio(sound) then return end
            if not shouldMute(sound) then release(sound); return end
            if muted[sound] then return end
            local entry={volume=sound.Volume}
            muted[sound]=entry
            entry.conn=sound:GetPropertyChangedSignal("Volume"):Connect(function()
                if muted[sound]~=entry then return end
                if not shouldMute(sound) then release(sound); return end
                if sound.Volume~=0 then
                    entry.volume=sound.Volume
                    sound.Volume=0
                end
            end)
            sound.Volume=0
        end
        local function untrack(sound, restore)
            local list=tracked[sound]
            if not list then return end
            tracked[sound]=nil
            for _, c in ipairs(list) do c:Disconnect() end
            if restore then release(sound) else
                local entry=muted[sound]
                muted[sound]=nil
                if entry and entry.conn then entry.conn:Disconnect() end
            end
        end
        local function recheck(sound)
            if state.dead or not tracked[sound] or not sound.Parent then return end
            local learned=state.effects and learn(sound)
            pcall(inspect,sound)
            if learned then
                local id=idOf(sound)
                for other in pairs(tracked) do
                    if other~=sound and idOf(other)==id then pcall(inspect,other) end
                end
            end
        end
        local function track(sound)
            if not isAudio(sound) or ownSound(sound) or tracked[sound] then return end
            local list={}
            tracked[sound]=list
            local function on(signal)
                list[#list+1]=signal:Connect(function() recheck(sound) end)
            end
            on(sound.AncestryChanged)
            on(sound:GetPropertyChangedSignal("Name"))
            if sound:IsA("Sound") then
                on(sound:GetPropertyChangedSignal("SoundId"))
                on(sound.Played)
                on(sound:GetPropertyChangedSignal("Playing"))
                -- Sound instances may also play when removed from the hierarchy.
                on(sound:GetPropertyChangedSignal("PlayOnRemove"))
            else
                on(sound:GetPropertyChangedSignal("Asset"))
                pcall(function() on(sound:GetPropertyChangedSignal("IsPlaying")) end)
            end
            list[#list+1]=sound.Destroying:Connect(function() untrack(sound,false) end)
            recheck(sound)
            task.defer(function() recheck(sound) end)
        end
        local function clearTracking()
            for _, c in ipairs(watchers) do c:Disconnect() end
            table.clear(watchers)
            local objects={}
            for sound in pairs(tracked) do objects[#objects+1]=sound end
            for _,sound in ipairs(objects) do untrack(sound,true) end
        end
        local function refreshMute()
            if state.dead then return end
            clearTracking()
            if not state.all and not state.effects then return end
            if state.effects then
                refreshNames()
                watchers[#watchers+1]=RS.DescendantAdded:Connect(function(object)
                    if not state.effects or state.dead or not isAudio(object) then return end
                    task.defer(function()
                        if state.effects and not state.dead and object.Parent and learn(object) then
                            local id=idOf(object)
                            for other in pairs(tracked) do if idOf(other)==id then pcall(inspect,other) end end
                        end
                    end)
                end)
            end
            for _, root in ipairs(roots) do
                watchers[#watchers+1]=root.DescendantAdded:Connect(function(object)
                    if not state.dead and (state.all or state.effects) and isAudio(object) then pcall(track,object) end
                end)
                watchers[#watchers+1]=root.DescendantRemoving:Connect(function(object)
                    if not tracked[object] then return end
                    task.defer(function()
                        if not tracked[object] then return end
                        for _,candidate in ipairs(roots) do
                            if object:IsDescendantOf(candidate) then return end
                        end
                        untrack(object,true)
                    end)
                end)
                for _, object in ipairs(root:GetDescendants()) do
                    if isAudio(object) then pcall(track,object) end
                end
            end
        end
        local function play(manual)
            if state.dead then return end
            local id=ids[state.selected]
            if not id then if manual then notify("Escolha um som primeiro.") end; return end
            if not customSound then
                customSound=Instance.new("Sound")
                customSound.Name="LOCOPANI_CustomPointSound"
                customSound.Looped=false
                customSound.Parent=SS
            end
            customSound:Stop()
            customSound.SoundId="rbxassetid://"..id
            customSound.Volume=state.volume
            customSound:Play()
            if manual then
                local expected=customSound
                task.delay(5,function()
                    if not state.dead and customSound==expected and expected.SoundId=="rbxassetid://"..id and not expected.IsLoaded then
                        notify("Audio nao carregou. Verifique a permissao do asset.")
                    end
                end)
            end
        end
        local function refreshPoint()
            if pointConnection then pointConnection:Disconnect(); pointConnection=nil end
            if state.dead or not ids[state.selected] then
                if customSound then customSound:Stop() end
                return
            end
            local success,event=pcall(function()
                return RS.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.PlayerCardService.RE.OnFlashCard
            end)
            if not success or typeof(event)~="Instance" or not event:IsA("RemoteEvent") then
                notify("Evento de ponto indisponivel neste servidor. Use Testar som.")
                return
            end
            local last=-math.huge
            pointConnection=event.OnClientEvent:Connect(function(data)
                if state.dead or not ids[state.selected] or type(data)~="table" or type(data.Context)~="table" or data.Context.PlacementId~="ScoredPoint" then return end
                local now=os.clock()
                if now-last<.6 then return end
                last=now
                play(false)
            end)
        end
        local function cleanup()
            if state.dead then return end
            state.dead=true
            clearTracking()
            if pointConnection then pointConnection:Disconnect(); pointConnection=nil end
            local restore={}
            for sound in pairs(muted) do restore[#restore+1]=sound end
            for _,sound in ipairs(restore) do release(sound) end
            if customSound then customSound:Destroy(); customSound=nil end
        end
        if type(session)=="table" then session.destroyLocalSounds=cleanup end
        local group=v545.Sounds:AddLeftGroupbox("Audio do jogo")
        group:AddToggle("locopani_sounds_mute_all",{Text="Remover sons do jogo",Default=false,Callback=function(value)
            if state.dead then return end
            state.all=value==true; refreshMute()
        end})
        group:AddToggle("locopani_sounds_mute_effects",{Text="Remover apenas sons dos Score Effects",Default=false,Callback=function(value)
            if state.dead then return end
            state.effects=value==true; refreshMute()
        end})
        local points=v545.Sounds:AddLeftGroupbox("Som ao fazer ponto")
        points:AddDropdown("locopani_sounds_point",{Text="Som de ponto",Values={"Desativado","Som de magia anime","Tuturu","Re-zero","Reze sound"},Default="Desativado",Callback=function(value)
            if state.dead then return end
            if type(value)=="table" then value=value[1] end
            state.selected=ids[value] and value or "Desativado"
            if customSound then customSound:Stop() end
            refreshPoint()
        end})
        points:AddSlider("locopani_sounds_volume",{Text="Volume do som de ponto (%)",Min=0,Max=100,Default=50,Rounding=0,Callback=function(value)
            state.volume=math.clamp((tonumber(value) or 50)/100,0,1)
            if customSound then customSound.Volume=state.volume end
        end})
        points:AddButton({Text="Testar som",Func=function() play(true) end})
    end)
    if not ok then warn("[LOCOPANI] Sounds: "..tostring(err)) end
end

-- LOCOPANI: reversible client-side map decoration. Court and physics are never modified.
do
    local ok, err = pcall(function()
        local world = game:GetService("Workspace")
        local lighting = game:GetService("Lighting")
        local env = (type(getgenv) == "function" and getgenv()) or _G
        local session = env.LOCOPANI_SESSION
        local state = {enabled = false, theme = "Sakura", folder = nil, grade = nil, map = nil, court = nil, hidden = {}, conns = {}, mapConns = {}, pending = false, dead = false}
        local themes = {Original = true, Sakura = true, Lunar = true, ["Dark Fantasy"] = true, Winter = true}
        local function notify(message)
            pcall(function() v174:Notify("Custom Maps: " .. tostring(message)) end)
        end
        local function disconnect(list)
            for _, c in ipairs(list) do pcall(function() c:Disconnect() end) end
            table.clear(list)
        end
        local function restoreScene()
            disconnect(state.mapConns)
            for part, old in pairs(state.hidden) do
                pcall(function() if part.Parent then part[old.property] = old.value end end)
            end
            table.clear(state.hidden)
            if state.folder then state.folder:Destroy(); state.folder = nil end
            if state.grade then state.grade:Destroy(); state.grade = nil end
            state.map, state.court = nil, nil
        end
        local function getCourt(map)
            if not map then return nil end
            local court = map:FindFirstChild("Court", true)
            if court and court:IsA("BasePart") then return court end
            return nil
        end
        local function normalized(s) return string.lower(s):gsub("[^%w]", "") end
        -- Only the known map subtree is edited; never touch Workspace globally.
        local function protected(part, map, court)
            if part == court or part:IsDescendantOf(court) then return true end
            local node = part
            while node and node ~= map do
                local name = normalized(node.Name)
                if node:IsA("Model") and node:FindFirstChildOfClass("Humanoid") then return true end
                if name == "ballcollideonly" or name == "court" or name == "courtlines"
                    or name == "net" or name == "netpole" or name == "netpost"
                    or name == "ball" or name == "volleyball" or name == "players"
                    or name == "characters" or name == "scoreboard" or name == "spawns"
                    or name:find("hitbox", 1, true) or name:find("boundary", 1, true)
                    or name:find("trigger", 1, true) or name:find("spawn", 1, true)
                    or name:find("netpole", 1, true) or name:find("netpost", 1, true)
                    or name:find("courtline", 1, true) then return true end
                node = node.Parent
            end
            return node ~= map
        end
        local function outsidePlay(part, court)
            local relative = court.CFrame:PointToObjectSpace(part.Position)
            local pcf, ccf, half = part.CFrame, court.CFrame, part.Size * 0.5
            local function projection(axis)
                return math.abs(axis:Dot(pcf.RightVector)) * half.X + math.abs(axis:Dot(pcf.UpVector)) * half.Y + math.abs(axis:Dot(pcf.LookVector)) * half.Z
            end
            local dx = math.abs(relative.X) - projection(ccf.RightVector)
            local dz = math.abs(relative.Z) - projection(ccf.LookVector)
            local bottom = relative.Y - projection(ccf.UpVector)
            local top = relative.Y + projection(ccf.UpVector)
            -- Keep a small horizontal buffer and the entire playable air column.
            return dx > court.Size.X * 0.5 + 5
                or dz > court.Size.Z * 0.5 + 5
                or bottom > court.Size.Y * 0.5 + 42
                or top < -court.Size.Y * 0.5 - 8
        end
        local function canHide(part, map, court)
            if not part:IsA("BasePart") or not part.Anchored or protected(part,map,court) then return false end
            if part.Transparency >= 1 then return false end
            return outsidePlay(part,court)
        end
        local function hide(obj)
            if state.hidden[obj] ~= nil or not state.map or not state.court then return end
            local property, value
            if canHide(obj,state.map,state.court) then
                property, value = "LocalTransparencyModifier", 1
            elseif obj:IsA("Decal") or obj:IsA("Texture") then
                local parent = obj.Parent
                if parent and (state.hidden[parent] or canHide(parent,state.map,state.court)) then
                    property, value = "Transparency", 1
                end
            elseif obj:IsA("ParticleEmitter") or obj:IsA("Beam") or obj:IsA("Trail") or obj:IsA("Light") or obj:IsA("SurfaceGui") or obj:IsA("BillboardGui") then
                local parent = obj:FindFirstAncestorWhichIsA("BasePart")
                if parent and (state.hidden[parent] or canHide(parent,state.map,state.court)) then
                    property, value = "Enabled", false
                end
            end
            if property then
                local ok, previous = pcall(function() return obj[property] end)
                if ok then
                    state.hidden[obj] = {property = property, value = previous}
                    local changed = pcall(function() obj[property] = value end)
                    if not changed then state.hidden[obj] = nil end
                end
            end
        end
        local function buildTheme(court, theme)
            local folder = Instance.new("Folder")
            folder.Name = "LOCOPANI_CustomMapDecoration"
            state.folder = folder
            -- Use the court's orientation, not assumed map coordinates.
            local cf = court.CFrame
            local surface = court.Size.Y * 0.5
            local rx = math.max(court.Size.X * 0.5 + 26, 42)
            local rz = math.max(court.Size.Z * 0.5 + 26, 42)
            local rng = Random.new(114)
            local function shape(name, x, y, z, size, color, material, kind, rotation)
                local part = Instance.new("Part")
                part.Name = name
                part.Anchored = true
                part.CanCollide = false
                part.CanTouch = false
                part.CanQuery = false
                part.CastShadow = false
                part.Size = size
                part.Color = color
                part.Material = material or Enum.Material.SmoothPlastic
                part.Shape = kind or Enum.PartType.Block
                part.TopSurface = Enum.SurfaceType.Smooth
                part.BottomSurface = Enum.SurfaceType.Smooth
                part.CFrame = cf * CFrame.new(x, surface + y, z) * (rotation or CFrame.new())
                part.Parent = folder
                return part
            end
            local function rgb(r,g,b) return Color3.fromRGB(r,g,b) end
            local function ball(name,x,y,z,sx,sy,sz,color,mat)
                return shape(name,x,y,z,Vector3.new(sx,sy,sz),color,mat,Enum.PartType.Ball)
            end
            local function pillar(name,x,y,z,width,height,color,mat)
                return shape(name,x,y,z,Vector3.new(width,height,width),color,mat)
            end
            local function tree(x,z,scale,winter)
                local h = 12 * scale
                pillar("Tree trunk",x,h*0.5,z,1.8*scale,h,rgb(93,65,69),Enum.Material.Wood)
                if winter then
                    for layer = 1, 3 do
                        local width = (12 - layer*2.4)*scale
                        local y = h*(0.40 + layer*0.23)
                        ball("Pine foliage",x,y,z,width,5*scale,width,rgb(61,102,112),Enum.Material.SmoothPlastic)
                        ball("Snow cap",x,y+1.35*scale,z,width*0.88,2.7*scale,width*0.88,rgb(226,244,255),Enum.Material.Snow)
                    end
                else
                    for i = 1,5 do
                        local a = i * math.pi * 2 / 5
                        local c = i%2 == 0 and rgb(244,140,191) or rgb(255,195,218)
                        ball("Sakura blossom",x+math.cos(a)*3.2*scale,h+rng:NextNumber(-1,2)*scale,z+math.sin(a)*3.2*scale,8*scale,6*scale,8*scale,c)
                    end
                    ball("Sakura crown",x,h+3*scale,z,8*scale,6*scale,8*scale,rgb(255,211,231))
                end
            end
            local function crystal(x,z,scale,color)
                for i = 1,3 do
                    local h = rng:NextNumber(6,13)*scale
                    local w = rng:NextNumber(2,3.5)*scale
                    local a = i * 2.1
                    shape("Crystal",x+math.cos(a)*2.2*scale,h*0.45,z+math.sin(a)*2.2*scale,Vector3.new(w,h,w),color,Enum.Material.Glass,Enum.PartType.Block,CFrame.Angles(math.rad(rng:NextNumber(-20,20)),a,math.rad(rng:NextNumber(-20,20))))
                    shape("Crystal core",x+math.cos(a)*2.2*scale,h*0.45,z+math.sin(a)*2.2*scale,Vector3.new(w*0.45,h*0.82,w*0.45),color,Enum.Material.Neon,Enum.PartType.Block,CFrame.Angles(0,a,0))
                end
            end
            local function lantern(x,z,color)
                pillar("Lantern pole",x,3.5,z,0.7,7,rgb(55,45,65),Enum.Material.Wood)
                shape("Lantern",x,7.5,z,Vector3.new(2.1,2.5,2.1),color,Enum.Material.Neon)
                shape("Lantern roof",x,9,z,Vector3.new(3,0.5,3),rgb(54,44,62))
            end
            -- Surrounding terrain is purely decorative. Keep the original playing surface exposed.
            local terrainColors = {Sakura = rgb(115,157,116), Lunar = rgb(70,65,101), ["Dark Fantasy"] = rgb(49,39,65), Winter = rgb(222,238,250)}
            local terrainMat = theme == "Winter" and Enum.Material.Snow or (theme == "Sakura" and Enum.Material.Grass or Enum.Material.Slate)
            local innerX, innerZ = court.Size.X * 0.5 + 5, court.Size.Z * 0.5 + 5
            local outerX, outerZ = rx + 105, rz + 105
            local dx, dz = outerX-innerX, outerZ-innerZ
            local surfaceOffset = -1.3
            for _, sign in ipairs({-1,1}) do
                shape("Theme terrain",sign*(innerX+dx*0.5),surfaceOffset,0,Vector3.new(dx,1,outerZ*2),terrainColors[theme],terrainMat)
                shape("Theme terrain",0,surfaceOffset,sign*(innerZ+dz*0.5),Vector3.new(innerX*2,1,dz),terrainColors[theme],terrainMat)
            end
            local ridgeColor = theme == "Sakura" and rgb(106,131,125) or (theme == "Winter" and rgb(175,207,228) or terrainColors[theme])
            for i = 1,16 do
                local a = (i-1)*2*math.pi/16
                local height = rng:NextNumber(22,53)
                local x,z = math.cos(a)*(rx+85),math.sin(a)*(rz+85)
                ball("Distant landscape",x,height*0.22-4,z,rng:NextNumber(35,63),height,rng:NextNumber(35,63),ridgeColor,terrainMat)
            end
            local count = 20
            for i = 1,count do
                local angle = (i-1)*2*math.pi/count
                -- Place on a rectangular ring; no decorations inside the protected court margin.
                local cx, cz = math.cos(angle), math.sin(angle)
                local m = math.max(math.abs(cx), math.abs(cz))
                local x, z = cx/m*rx, cz/m*rz
                local scale = rng:NextNumber(0.85,1.2)
                if theme == "Sakura" then
                    tree(x,z,scale,false)
                    if i%2 == 0 then lantern(x*1.13,z*1.13,rgb(255,171,211)) end
                elseif theme == "Lunar" then
                    ball("Moon rock",x,3*scale,z,12*scale,7*scale,10*scale,rgb(58,51,89),Enum.Material.Slate)
                    crystal(x*1.13,z*1.13,0.85,rgb(145,125,255))
                elseif theme == "Dark Fantasy" then
                    pillar("Obsidian monument",x,8*scale,z,4*scale,16*scale,rgb(38,30,54),Enum.Material.Slate)
                    crystal(x*1.15,z*1.15,scale,rgb(166,79,255))
                    ball("Purple orb",x,18*scale,z,2,2,2,rgb(167,80,255),Enum.Material.Neon)
                elseif theme == "Winter" then
                    tree(x,z,scale,true)
                    ball("Snowbank",x*1.12,1,z*1.12,15,3,11,rgb(224,240,251),Enum.Material.Snow)
                end
            end
            if theme == "Lunar" then
                ball("Decorative moon",rx*1.45,78,-rz*1.9,27,27,27,rgb(224,220,255),Enum.Material.Neon)
                for i = 1,18 do
                    local a = i*2.39996
                    ball("Decorative star",math.cos(a)*rx*2.7,58+rng:NextNumber(0,50),math.sin(a)*rz*2.7,0.65,0.65,0.65,rgb(223,213,255),Enum.Material.Neon)
                end
            end
            local grade = Instance.new("ColorCorrectionEffect")
            grade.Name = "LOCOPANI_CustomMapColor"
            state.grade = grade
            local tint = {Sakura = rgb(255,238,248), Lunar = rgb(230,226,255), ["Dark Fantasy"] = rgb(231,218,250), Winter = rgb(225,243,255)}
            grade.TintColor = tint[theme]
            grade.Saturation = theme == "Winter" and -0.09 or 0.05
            grade.Contrast = 0.02
            grade.Brightness = 0
            grade.Parent = lighting
            folder.Parent = world
        end
        local rebuild
        local function schedule()
            if state.pending or state.dead or not state.enabled then return end
            state.pending = true
            task.defer(function()
                state.pending = false
                if not state.dead and state.enabled then rebuild() end
            end)
        end
        rebuild = function()
            restoreScene()
            if state.dead or not state.enabled or state.theme == "Original" then return end
            local map = world:FindFirstChild("Map")
            local court = getCourt(map)
            if not court then
                if map then table.insert(state.mapConns, map.DescendantAdded:Connect(function(obj) if obj.Name == "Court" then schedule() end end)) end
                notify("waiting for court; enter a match")
                return
            end
            state.map, state.court = map, court
            local worked, failure = pcall(function()
                buildTheme(court, state.theme)
                for _, obj in ipairs(map:GetDescendants()) do hide(obj) end
                table.insert(state.mapConns, map.DescendantAdded:Connect(function(obj)
                    if obj.Name == "Court" and obj:IsA("BasePart") then schedule(); return end
                    task.defer(function() if state.map == map and obj:IsDescendantOf(map) then pcall(hide,obj) end end)
                end))
                table.insert(state.mapConns, map.DescendantRemoving:Connect(function(obj)
                    if obj == court then schedule() end
                    local previous = state.hidden[obj]
                    if previous ~= nil then
                        pcall(function() obj[previous.property] = previous.value end)
                        state.hidden[obj] = nil
                    end
                end))
                table.insert(state.mapConns, court:GetPropertyChangedSignal("Size"):Connect(schedule))
                table.insert(state.mapConns, court:GetPropertyChangedSignal("CFrame"):Connect(schedule))
            end)
            if not worked then
                restoreScene()
                warn("[LOCOPANI Custom Maps] " .. tostring(failure))
                notify("could not apply theme; original restored")
            else
                local n = 0; for _ in pairs(state.hidden) do n = n + 1 end
                notify(state.theme .. " | " .. tostring(n) .. " scenery objects hidden")
            end
        end
        table.insert(state.conns, world.ChildAdded:Connect(function(obj) if obj.Name == "Map" then schedule() end end))
        table.insert(state.conns, world.ChildRemoved:Connect(function(obj) if obj == state.map or obj.Name == "Map" then schedule() end end))
        local function stop()
            state.dead = true; state.enabled = false
            disconnect(state.conns); restoreScene()
        end
        if type(session) == "table" then session.destroyCustomMaps = stop end
        local group = v545.Graphics:AddRightGroupbox("Custom Maps")
        group:AddToggle("locopani_custom_maps", {Text = "Custom Maps", Default = false, Callback = function(value)
            if state.dead then return end
            state.enabled = value == true
            if state.enabled then rebuild() else restoreScene() end
        end})
        group:AddDropdown("locopani_custom_map_theme", {Text = "Map Theme", Values = {"Original", "Sakura", "Lunar", "Dark Fantasy", "Winter"}, Default = "Sakura", Callback = function(value)
            if type(value) == "table" then value = value[1] end
            if state.dead or not themes[value] then return end
            state.theme = value
            if state.enabled then rebuild() end
        end})
    end)
    if not ok then warn("[LOCOPANI] Custom Maps UI: " .. tostring(err)) end
end

-- Local decorative block-style Ender Dragon. No collisions or gameplay actions.
do
    local ok, err = pcall(function()
        local world = game:GetService("Workspace")
        local run = game:GetService("RunService")
        local players = game:GetService("Players")
        local env = (type(getgenv) == "function" and getgenv()) or _G
        local session = env.LOCOPANI_SESSION
        local state = {enabled=false, dead=false, folder=nil, connection=nil, dragons={}, count=1, scale=1, height=65, radius=85, speed=18, elapsed=0, refresh=0, accumulator=0, center=nil, court=nil, map=nil}
        local black = Color3.fromRGB(25,22,32)
        local edge = Color3.fromRGB(46,39,57)
        local wingColor = Color3.fromRGB(47,34,62)
        local purple = Color3.fromRGB(213,80,255)
        local darkPurple = Color3.fromRGB(91,50,133)
        local function clear()
            if state.connection then state.connection:Disconnect(); state.connection=nil end
            if state.folder then state.folder:Destroy(); state.folder=nil end
            table.clear(state.dragons)
            state.center,state.court,state.map=nil,nil,nil
        end
        local function getCenter()
            local map=world:FindFirstChild("Map")
            local court=map and map:FindFirstChild("Court",true)
            if court and court:IsA("BasePart") then
                state.court,state.map=court,map
                state.center=court.Position
            else
                local char=players.LocalPlayer and players.LocalPlayer.Character
                local root=char and char:FindFirstChild("HumanoidRootPart")
                if root and (not state.center or state.court or (root.Position-state.center).Magnitude>250) then
                    state.center=root.Position
                end
                state.court,state.map=nil,map
            end
        end
        local function createDragon(index)
            local model=Instance.new("Model")
            model.Name="EnderDragon_"..index
            model.Parent=state.folder
            local d={
                pieces={},
                phase=(index-1)*2*math.pi/state.count,
                model=model,
                body=nil, neck=nil, head=nil, jaw=nil,
                wings={}, tails={}, eyes={}, legs={}, feet={}, extras={}
            }
            local function piece(name,size,pose,color,material,role,side,segment,groupSign)
                local p=Instance.new("Part")
                p.Name=name
                p.Size=size*state.scale
                p.Anchored=true
                p.CanCollide=false
                p.CanTouch=false
                p.CanQuery=false
                p.CastShadow=false
                p.Material=material or Enum.Material.SmoothPlastic
                p.Color=color or black
                p.TopSurface=Enum.SurfaceType.Smooth
                p.BottomSurface=Enum.SurfaceType.Smooth
                p.Parent=model
                local meta={part=p,pose=pose,role=role,side=side,segment=segment,groupSign=groupSign}
                table.insert(d.pieces,meta)
                if role=="Body" then d.body=meta
                elseif role=="Neck" then d.neck=meta
                elseif role=="Head" then d.head=meta
                elseif role=="Jaw" then d.jaw=meta
                elseif role=="Wing" then table.insert(d.wings,meta)
                elseif role=="Tail" then table.insert(d.tails,meta)
                elseif role=="Eye" then table.insert(d.eyes,meta)
                elseif role=="Leg" then table.insert(d.legs,meta)
                elseif role=="Foot" then table.insert(d.feet,meta)
                else table.insert(d.extras,meta) end
                return meta
            end
            local function block(name,x,y,z,sx,sy,sz,color,mat,role,side,segment,groupSign)
                return piece(name,Vector3.new(sx,sy,sz),CFrame.new(x,y,z),color or black,mat,role,side,segment,groupSign)
            end
            block("Body",0,0,0,3.5,3.1,6.2,black,nil,"Body")
            block("Neck",0,0.45,-3.25,1.9,1.9,2.35,black,nil,"Neck")
            block("Head",0,0.75,-5.2,3.25,2.65,3.25,black,nil,"Head")
            block("SnoutTop",0,0.20,-7.05,2.70,0.85,1.55,black,nil,"SnoutTop")
            piece("Jaw",Vector3.new(2.55,0.70,1.48),CFrame.new(0,-0.32,-7.00)*CFrame.Angles(math.rad(8),0,0),edge,nil,"Jaw")
            block("Nose ridge",0,0.92,-6.75,0.58,0.32,0.82,edge,nil,"Extra")
            for _,s in ipairs({-1,1}) do
                block("Horn",s*1.05,2.24,-4.7,0.42,1.4,0.48,edge,nil,"Horn",s)
                block("Brow",s*0.84,1.27,-6.62,0.84,0.18,0.18,edge,nil,"Brow",s)
                piece("Eye",Vector3.new(0.66,0.28,0.12),CFrame.new(s*0.83,0.98,-6.92),purple,Enum.Material.Neon,"Eye",s)
                block("Front Leg",s*1.36,-1.92,-1.62,0.92,1.78,1.08,black,nil,"Leg",s,nil,1)
                block("Front Foot",s*1.36,-2.84,-1.95,1.04,0.55,1.62,edge,nil,"Foot",s,nil,1)
                block("Back Leg",s*1.36,-1.92,1.95,0.92,1.78,1.08,black,nil,"Leg",s,nil,-1)
                block("Back Foot",s*1.36,-2.84,1.68,1.04,0.55,1.62,edge,nil,"Foot",s,nil,-1)
                local function wing(name,x,y,z,sx,sy,sz,angle,color)
                    piece(name,Vector3.new(sx,sy,sz),CFrame.new(s*x,y,z)*CFrame.Angles(0,s*angle,0),color or wingColor,nil,"Wing",s)
                end
                wing("Wing leading edge",4.05,0,-1.32,8.15,0.48,0.58,0,black)
                wing("Wing outer spar",9.0,0,-0.25,3.6,0.42,0.55,math.rad(24),edge)
                wing("Membrane inner",2.2,-0.14,1.65,4.35,0.23,5.25,0,wingColor)
                wing("Membrane middle",5.45,-0.14,1.0,2.5,0.23,4.05,0,wingColor)
                wing("Membrane outer",7.55,-0.14,0.4,1.8,0.23,2.75,0,wingColor)
                wing("Wing rib",4.4,0,1.1,0.34,0.32,4.2,0,edge)
                wing("Wing rib",7.1,0,0.52,0.3,0.3,3.0,0,edge)
            end
            for i=1,7 do
                local width=1.95-(i-1)*0.22
                piece("Tail "..i,Vector3.new(width,width,1.95),CFrame.new(0,0.12,3.05+(i-0.5)*1.8),black,nil,"Tail",nil,i)
            end
            for i=1,3 do block("Back ridge",0,1.72,-1.85+(i-1)*1.7,0.65,0.65,0.65,edge,nil,"Extra") end
            block("Tail spike",0,0.18,3.05+7.1*1.8,0.46,0.46,0.85,darkPurple,Enum.Material.Neon,"Extra")
            return d
        end
        local function scaled(cf)
            return CFrame.new(cf.Position*state.scale)*cf.Rotation
        end
        local function update(dt)
            if state.dead or not state.enabled then return end
            state.elapsed=state.elapsed+dt; state.refresh=state.refresh+dt; state.accumulator=state.accumulator+dt
            if state.refresh>=0.8 or not state.center then state.refresh=0; getCenter() end
            if state.accumulator<1/30 or not state.center then return end
            state.accumulator=0
            local radius=state.radius
            if state.court and state.court.Parent then radius=math.max(radius,math.max(state.court.Size.X,state.court.Size.Z)*0.66) end
            for _,d in ipairs(state.dragons) do
                local a=state.elapsed*math.rad(state.speed)+d.phase
                local pos=state.center+Vector3.new(math.cos(a)*radius,state.height+math.sin(a*2)*3,math.sin(a)*radius)
                local tangent=Vector3.new(-math.sin(a),0,math.cos(a))
                local bank=-math.rad(15)+math.sin(state.elapsed*1.15+d.phase)*math.rad(4)
                local bodyBob=math.sin(state.elapsed*3.2+d.phase)*0.18*state.scale
                local root=CFrame.lookAt(pos,pos+tangent)*CFrame.Angles(math.rad(math.sin(state.elapsed*1.8+d.phase)*1.8),0,bank)
                local flap=math.sin(state.elapsed*4.4+d.phase)*math.rad(32)
                local headYaw=math.sin(state.elapsed*0.95+d.phase)*0.20
                local headPitch=math.sin(state.elapsed*1.45+d.phase+0.8)*0.10
                local jawOpen=math.rad(8)+math.max(0,math.sin(state.elapsed*2.6+d.phase))*math.rad(12)
                local eyeX=math.sin(state.elapsed*1.25+d.phase)*0.07*state.scale
                local eyeY=math.cos(state.elapsed*1.53+d.phase)*0.04*state.scale
                local stride=math.sin(state.elapsed*4.6+d.phase)*math.rad(15)
                local bodyRoot=root*CFrame.new(0,bodyBob,0)
                for _,q in ipairs(d.pieces) do
                    local base = scaled(q.pose)
                    if q.role=="Wing" then
                        local s=q.side or 1
                        local spread = CFrame.new(s*1.55*state.scale,0.84*state.scale,-1.02*state.scale)
                        q.part.CFrame = bodyRoot*spread*CFrame.Angles(0,0,s*flap)*base
                    elseif q.role=="Tail" then
                        local seg=q.segment or 1
                        local wave=math.sin(state.elapsed*3.0-seg*0.55+d.phase)
                        local lift=math.cos(state.elapsed*2.25-seg*0.45+d.phase)
                        q.part.CFrame = bodyRoot*CFrame.new(wave*seg*0.12*state.scale,lift*seg*0.03*state.scale,0)*base*CFrame.Angles(lift*0.08,wave*0.28,wave*0.05)
                    elseif q.role=="Eye" then
                        q.part.CFrame = bodyRoot*base*CFrame.new((q.side or 1)*eyeX,eyeY,0)
                    elseif q.role=="Jaw" then
                        q.part.CFrame = bodyRoot*base*CFrame.Angles(-jawOpen,0,0)
                    elseif q.role=="Head" or q.role=="SnoutTop" or q.role=="Horn" or q.role=="Brow" or q.role=="Neck" then
                        q.part.CFrame = bodyRoot*base*CFrame.Angles(headPitch,headYaw,0)
                    elseif q.role=="Leg" then
                        local pair=q.groupSign or 1
                        local swing = stride*pair*(q.side or 1)
                        q.part.CFrame = bodyRoot*base*CFrame.Angles(swing,0,0)
                    elseif q.role=="Foot" then
                        local pair=q.groupSign or 1
                        local footSwing = stride*pair*(q.side or 1)
                        q.part.CFrame = bodyRoot*base*CFrame.Angles(footSwing*0.45,0,0)
                    elseif q.role=="Body" then
                        q.part.CFrame = bodyRoot*base*CFrame.Angles(0,0,math.sin(state.elapsed*2.2+d.phase)*0.03)
                    else
                        q.part.CFrame = bodyRoot*base
                    end
                end
            end
        end
        local function rebuild()
            clear()
            if state.dead or not state.enabled then return end
            state.elapsed,state.refresh,state.accumulator=0,0,0
            state.folder=Instance.new("Folder")
            state.folder.Name="LOCOPANI_LocalEnderDragons"
            state.folder.Parent=world
            local success,failure=pcall(function()
                getCenter()
                for i=1,state.count do table.insert(state.dragons,createDragon(i)) end
                update(1/30)
                state.connection=run.Heartbeat:Connect(update)
            end)
            if not success then clear(); state.enabled=false; warn("[LOCOPANI Ender Dragon] "..tostring(failure)) end
        end
        local function stop() state.dead=true; state.enabled=false; clear() end
        if type(session)=="table" then session.destroyEnderDragon=stop end
        local g=v545.Graphics:AddRightGroupbox("Ender Dragon")
        g:AddToggle("locopani_ender_dragon",{Text="Ender Dragon",Default=false,Callback=function(value) state.enabled=value==true; rebuild() end})
        g:AddSlider("locopani_dragon_count",{Text="Dragon Count",Min=1,Max=3,Default=1,Rounding=0,Callback=function(value) local n=math.clamp(math.floor(tonumber(value) or 1),1,3); if n~=state.count then state.count=n; if state.enabled then rebuild() end end end})
        g:AddSlider("locopani_dragon_size",{Text="Dragon Size (%)",Min=50,Max=200,Default=100,Rounding=0,Callback=function(value) local n=math.clamp((tonumber(value) or 100)/100,.5,2); if n~=state.scale then state.scale=n; if state.enabled then rebuild() end end end})
        g:AddSlider("locopani_dragon_height",{Text="Flight Height",Min=25,Max=150,Default=65,Rounding=0,Callback=function(value) state.height=math.clamp(tonumber(value) or 65,25,150) end})
        g:AddSlider("locopani_dragon_radius",{Text="Flight Radius",Min=40,Max=180,Default=85,Rounding=0,Callback=function(value) state.radius=math.clamp(tonumber(value) or 85,40,180) end})
        g:AddSlider("locopani_dragon_speed",{Text="Flight Speed",Min=5,Max=60,Default=18,Rounding=0,Callback=function(value) state.speed=math.clamp(tonumber(value) or 18,5,60) end})
    end)
    if not ok then warn("[LOCOPANI] Ender Dragon UI: "..tostring(err)) end
end

-- Manual cursor recovery, without overriding the game's camera every frame.
do
    local ok, err=pcall(function()
        local group=v545["UI Settings"]:AddRightGroupbox("Cursor")
        group:AddButton({Text="Release Cursor",Func=function()
            local uis=game:GetService("UserInputService")
            uis.MouseBehavior=Enum.MouseBehavior.Default
            uis.MouseIconEnabled=true
        end})
    end)
    if not ok then warn("[LOCOPANI] Cursor UI: "..tostring(err)) end
end

v546.MoveGroup = v545.Main:AddRightGroupbox("Movement")
v546.MoveGroup:AddToggle("desync", {
Text = "Desync",
Tooltip = "Desync movement",
Default = false,
Callback = function(value127)
if value127 then
f76()
else
f74()
end
end,
})
v546.MoveGroup:AddToggle("autoreceive", {
Text = "Auto Receive",
Tooltip = "Auto receive the ball when grounded and in range",
Default = false,
Callback = function(value128)
v243.enabled = value128
if value128 then
v243.start()
else
v243.stop()
end
end,
})
v546.MoveGroup:AddSlider("autoreceiverange", {
Text = "Receive Range",
Default = 20,
Min = 3,
Max = 50,
Rounding = 1,
Callback = function(value129) v243.setRadius(value129) end,
})
v546.MoveGroup:AddLabel("Auto Receive bind"):AddKeyPicker("autoreceivebind", {
Default = "X",
Mode = "Press",
Text = "Auto Receive",
Callback = function()
local autoreceive = toggles.autoreceive
if autoreceive then
autoreceive:SetValue(not autoreceive.Value)
end
end,
})
v546.MoveGroup:AddToggle("kisukidive", {
Text = "Kisuki Dive",
Tooltip = "Kisuki super dive",
Default = false,
Callback = function(value130)
v440.enabled = value130
if value130 then
v440.install()
end
end,
})
v546.MoveGroup:AddSlider("kisukicharge", {
Text = "Dive Charge",
Tooltip = "Lerps Kimiro's real 19.5-45 power range, past 0.5 the FX go strong",
Default = 1,
Min = 0,
Max = 1,
Rounding = 2,
Callback = function(value131) v440.charge = value131 end,
})
v546.MoveGroup:AddToggle("akaridash", {
Text = "Akari Dash",
Tooltip = "Dash into the ball",
Default = false,
Callback = function(value132)
v191 = value132
if textButton3 then
textButton3.Visible = value132
end
end,
})
v546.MoveGroup:AddLabel("Akari Dash bind"):AddKeyPicker("akaridashbind", {
Default = "F",
Mode = "Press",
Text = "Akari Dash",
Callback = function() f79() end,
})
v546.MoveGroup:AddToggle("leadfeet", {
Text = "Lead Feet",
Tooltip = "Slams you down at the ability's own -10000 acceleration",
Default = false,
Callback = function(value133)
v192 = value133
if textButton6 then
textButton6.Visible = value133
end
end,
})
v546.MoveGroup:AddLabel("Lead Feet bind"):AddKeyPicker("leadfeetbind", {
Default = "G",
Mode = "Press",
Text = "Lead Feet",
Callback = function() f102() end,
})
v546.MaxServeGroup = v545.Main:AddLeftGroupbox("Max Serve")
v546.MaxServeGroup:AddToggle("maxserve", {
Text = "Max Serve",
Tooltip = "Max serve power",
Default = false,
Callback = function(value134)
if value134 then
f101()
else
f100()
end
end,
})
v546.MaxServeGroup:AddToggle("esp", {
Text = "Jump ESP",
Tooltip = "Highlight enemies while they are jumping",
Default = false,
Callback = function(value135)
v193 = value135
if not value135 then
for key21 in pairs(v194) do
f96(key21)
end
end
end,
})
v546.DataGroup = v545.Main:AddRightGroupbox("Data")
v546.DataGroup:AddButton({
Text = "Data Rollback",
Func = function()
replicatedStorage:WaitForChild("Packages"):WaitForChild("_Index"):WaitForChild("sleitnick_knit@1.7.0"):WaitForChild("knit"):WaitForChild("Services"):WaitForChild("SettingsService"):WaitForChild("RF"):WaitForChild("UpdateKeybind"):InvokeServer(
"MouseButton1", true, "Spike​\143"
)
teleportService:Teleport(game.PlaceId)
end,
})
-- LOCOPANI: cosmetic character auras, independent from avatar and gameplay physics.
do
    local ok, err = pcall(function()
        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local World = game:GetService("Workspace")
        local player = Players.LocalPlayer
        local env = (type(getgenv) == "function" and getgenv()) or _G
        local session = env.LOCOPANI_SESSION
        local rgb = Color3.fromRGB
        local V = Vector3.new
        local CF = CFrame.new
        local tau = math.pi * 2
        local themes = {"Angel", "Demon", "Hacker", "Galaxy", "Sakura", "Dragon", "Super Saiyan", "Ice Guardian", "Void Crystal"}
        local palettes = {
            Angel={rgb(255,222,125),rgb(255,250,237)},
            Demon={rgb(255,45,70),rgb(32,12,32)},
            Hacker={rgb(45,255,112),rgb(9,24,13)},
            Galaxy={rgb(148,100,255),rgb(60,205,255)},
            Sakura={rgb(255,113,179),rgb(255,224,242)},
            Dragon={rgb(170,68,255),rgb(37,23,52)},
            ["Super Saiyan"]={rgb(255,198,26),rgb(255,250,175)},
            ["Ice Guardian"]={rgb(92,221,255),rgb(231,251,255)},
            ["Void Crystal"]={rgb(149,66,255),rgb(40,14,75)},
        }
        local colors={White=rgb(255,255,255),Gold=rgb(255,204,58),Red=rgb(255,48,75),Purple=rgb(168,77,255),Blue=rgb(56,142,255),Cyan=rgb(64,235,255),Green=rgb(53,255,119),Pink=rgb(255,128,201),Black=rgb(26,23,35)}
        local st={enabled=false,dead=false,theme="Angel",color="Theme Default",custom=rgb(168,77,255),supreme=false,wings=true,halo=true,particles=true,symbols=true,size=1,intensity=1,brightness=1,folder=nil,parts={},emitters={},conn=nil,spawnConn=nil,removeConn=nil,character=nil,clock=0,acc=0,serial=0}
        local function palette()
            local p=palettes[st.theme] or palettes.Angel
            local a=st.color=="Custom" and st.custom or colors[st.color]
            if not a then return p[1],p[2] end
            return a, a:Lerp(p[2],0.40)
        end
        local function wipe()
            if st.conn then st.conn:Disconnect(); st.conn=nil end
            if st.folder then st.folder:Destroy(); st.folder=nil end
            table.clear(st.parts); table.clear(st.emitters)
            st.character=nil
        end
        local function part(name,sz,pose,col,role,side,index,material,shape,alpha)
            local p=Instance.new("Part")
            p.Name=name; p.Size=sz*st.size; p.Anchored=true
            p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false
            p.Material=material or Enum.Material.Neon; p.Color=col
            p.Transparency=alpha or 0; p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
            if shape then p.Shape=shape end
            p.Parent=st.folder
            local item={p=p,pose=pose,role=role or "body",side=side or 0,index=index or 0,sz=sz,alpha=alpha or 0}
            table.insert(st.parts,item)
            return item
        end
        local function line(name,a,b,width,col,role,side,index,mat,alpha)
            local delta=b-a
            if delta.Magnitude<0.001 then return end
            return part(name,V(width,width,delta.Magnitude+width*.25),CFrame.lookAt((a+b)/2,b),col,role,side,index,mat,nil,alpha)
        end
        local function ring(name,r,y,width,col,role,n,tilt)
            n=n or 24; tilt=tilt or 0
            local rot=CFrame.Angles(tilt,0,0)
            for i=0,n-1 do
                local a,b=tau*i/n,tau*(i+1)/n
                local va=rot:VectorToWorldSpace(V(math.cos(a)*r,0,math.sin(a)*r))+V(0,y,0)
                local vb=rot:VectorToWorldSpace(V(math.cos(b)*r,0,math.sin(b)*r))+V(0,y,0)
                line(name,va,vb,width,col,role,0,i)
            end
        end
        local function glyph(txt,col,pose,role,index,w,h)
            local a=part("AuraGlyphAnchor",V(.1,.1,.1),pose,col,role,0,index,nil,nil,1)
            local gui=Instance.new("BillboardGui")
            gui.Name="AuraGlyph"; gui.Adornee=a.p; gui.Size=UDim2.fromScale(w or 2,h or 3)
            gui.AlwaysOnTop=false; gui.LightInfluence=0; gui.MaxDistance=80; gui.Parent=a.p
            local label=Instance.new("TextLabel")
            label.BackgroundTransparency=1; label.Size=UDim2.fromScale(1,1); label.Text=txt
            label.Font=Enum.Font.Code; label.TextScaled=true; label.TextColor3=col
            label.TextStrokeColor3=rgb(3,7,5); label.TextStrokeTransparency=.12
            label.Parent=gui; a.label=label
            return a
        end
        local function featherWings(a,b)
            for _,side in ipairs({-1,1}) do
                for i=1,7 do
                    local x=side*(.65+i*.42); local y=1.25-i*.15
                    local length=2.45-i*.12
                    local ang=side*math.rad(18+i*6)
                    part("Angel Feather",V(.43,length,.19),CF(x,y,0.15+i*.06)*CFrame.Angles(0,0,ang),i%3==0 and a or b,"wing",side,i,Enum.Material.SmoothPlastic,nil,.06)
                    if i<6 then
                        part("Feather Light",V(.12,length*.68,.12),CF(x,y+.12,.02+i*.06)*CFrame.Angles(0,0,ang),a,"wing",side,i,nil,nil,.12)
                    end
                end
                line("Wing Spine",V(side*.12,.4,0),V(side*3.25,1.36,.42),.13,a,"wing",side,0)
            end
        end
        local function batWings(a,b,dragon)
            for _,side in ipairs({-1,1}) do
                local points={V(0,0,0),V(side*1.4,1.45,.25),V(side*3.65,1.15,.48),V(side*3.1,-.25,.35),V(side*2.4,-.72,.15),V(side*1.4,-.95,.06)}
                for i=1,#points-1 do line("Wing Edge",points[i],points[i+1],dragon and .23 or .15,a,"wing",side,i,Enum.Material.SmoothPlastic) end
                for i=3,#points do line("Wing Rib",points[2],points[i],.12,a,"wing",side,i) end
                for i=1,8 do
                    local x=side*(.6+i*.31)
                    local height=math.max(.36,2.0-math.abs(i-4)*.32)
                    part("Wing Membrane",V(.39,height,.13),CF(x,.30-i*.035,.2+i*.028)*CFrame.Angles(0,0,side*math.rad(14)),b,"wing",side,i,Enum.Material.SmoothPlastic,nil,.18)
                end
            end
        end
        local function horns(a,b,dragon)
            for _,side in ipairs({-1,1}) do
                local last=V(side*.63,.1,.05)
                for i=1,4 do
                    local nextP=V(side*(.63+i*.085),.1+i*.23,.05+i*.065)
                    line("Horn",last,nextP,.30-i*.045,i==4 and a or b,"head",side,i,Enum.Material.SmoothPlastic)
                    last=nextP
                end
                if dragon then part("Horn tip",V(.12,.18,.12),CF(last),a,"head",side,5) end
            end
        end
        local function particles(a,b)
            if not st.particles then return end
            local anchor=part("AuraParticles",V(.15,.15,.15),CF(0,-.85,0),a,"body",0,0,nil,nil,1).p
            local e=Instance.new("ParticleEmitter")
            e.Name="AuraSparks"; e.Color=ColorSequence.new(a,b); e.LightEmission=.7
            e.Rate=math.floor((st.supreme and 64 or 20)*st.intensity)
            e.Lifetime=NumberRange.new(.65,1.45); e.Speed=NumberRange.new(1.5*st.size,4*st.size)
            e.SpreadAngle=Vector2.new(170,170); e.Acceleration=V(0,st.theme=="Sakura" and -1.2 or 2.8,0)
            e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.14*st.size),NumberSequenceKeypoint.new(.45,.26*st.size),NumberSequenceKeypoint.new(1,0)})
            e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.12),NumberSequenceKeypoint.new(.65,.3),NumberSequenceKeypoint.new(1,1)})
            e.RotSpeed=NumberRange.new(-55,55); e.Parent=anchor; table.insert(st.emitters,e)
            if st.supreme then
                local e2=e:Clone(); e2.Name="SupremeGlow"; e2.Rate=math.floor(32*st.intensity); e2.Speed=NumberRange.new(2,6); e2.Lifetime=NumberRange.new(.6,1.15); e2.Parent=anchor; table.insert(st.emitters,e2)
            end
            local light=Instance.new("PointLight"); light.Color=a; light.Brightness=(st.supreme and 1.6 or .65)*st.brightness; light.Range=math.min(12,7*st.size); light.Shadows=false; light.Parent=anchor
        end
        local function scaled(cf)
            return CF(cf.Position*st.size)*cf.Rotation
        end
        local function frame(dt)
            if st.dead or not st.enabled or not st.folder then return end
            st.clock=st.clock+dt; st.acc=st.acc+dt
            if st.acc<1/30 then return end
            st.acc=st.acc%(1/30)
            local ch=st.character
            local root=ch and ch:FindFirstChild("HumanoidRootPart")
            local torso=ch and (ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso") or root)
            local head=ch and ch:FindFirstChild("Head")
            if not root or not torso or not root.Parent then return end
            local t=st.clock
            local body=root.CFrame
            local headFrame=head and head.CFrame or body*CF(0,2*st.size,0)
            for _,q in ipairs(st.parts) do
                local p=q.p
                if p.Parent then
                    local role=q.role; local pose=scaled(q.pose)
                    if role=="wing" then
                        local flap=math.sin(t*2.2)*.19
                        p.CFrame=torso.CFrame*CF(q.side*.80*st.size,.45*st.size,.53*st.size)*CFrame.Angles(0,q.side*flap,q.side*math.sin(t*2.2)*.10)*pose
                    elseif role=="head" then p.CFrame=headFrame*pose
                    elseif role=="halo" then p.CFrame=headFrame*CF(0,(.08*math.sin(t*2))*st.size,0)*CFrame.Angles(0,t*.36,0)*pose
                    elseif role=="orbit" then p.CFrame=body*CFrame.Angles(0,t*.72,0)*pose
                    elseif role=="orbit2" then p.CFrame=body*CFrame.Angles(0,-t*.92,0)*pose
                    elseif role=="binary" then
                        local y=3.4-((t*1.9+q.index*.78)%6.2)
                        p.CFrame=body*CF(0,y*st.size,0)*pose
                        local n=math.floor(t*5+q.index)
                        if q.label and q.last~=n then
                            q.last=n; q.label.Text=(n%2==0 and "0101\n1010\n0100" or "1010\n0101\n1101")
                        end
                    elseif role=="petal" then
                        local a=t*.65+q.index*2.39996
                        local y=3.0-((t*.8+q.index*.57)%5.1)
                        p.CFrame=body*CF(math.cos(a)*2.5*st.size,y*st.size,math.sin(a)*2.5*st.size)*CFrame.Angles(t+q.index,t*.7,math.sin(t+q.index))
                    elseif role=="flame" then
                        local pulse=.84+.16*math.sin(t*6+q.index*1.3)
                        p.Size=V(q.sz.X,q.sz.Y*pulse,q.sz.Z)*st.size
                        p.CFrame=body*CFrame.Angles(0,.22*math.sin(t*1.6),0)*pose
                    elseif role=="symbol" then p.CFrame=torso.CFrame*pose
                    else p.CFrame=body*pose end
                end
            end
        end
        local function rebuild()
            wipe()
            if st.dead or not st.enabled then return end
            local ch=player.Character; local root=ch and ch:FindFirstChild("HumanoidRootPart")
            if not root then return end
            st.character=ch; st.clock=0; st.acc=0
            st.folder=Instance.new("Folder"); st.folder.Name="LOCOPANI_LocalCharacterAuras"; st.folder.Parent=World
            local a,b=palette(); local theme=st.theme
            local good,failure=pcall(function()
                if theme=="Angel" then
                    if st.wings then featherWings(a,b) end
                    if st.halo then ring("Golden Halo",.9,.92,.12,a,"halo",24) end
                    if st.symbols then ring("Angel Circle",2.15,-2.65,.07,b,"orbit",20) end
                elseif theme=="Demon" or theme=="Dragon" then
                    if st.wings then batWings(a,b,theme=="Dragon") end
                    if st.symbols then
                        horns(a,b,theme=="Dragon")
                        ring("Ember Circle",2.35,-2.55,.09,a,"orbit",20)
                    end
                    if st.halo then ring("Dark Halo",.98,1.12,.09,a,"halo",18) end
                elseif theme=="Hacker" then
                    if st.symbols then
                        for i=1,(st.supreme and 12 or 7) do
                            local angle=i*tau/(st.supreme and 12 or 7)
                            glyph("0101\n1010\n0100",a,CF(math.cos(angle)*2.55,0,math.sin(angle)*2.55),"binary",i,.65,2.05)
                        end
                    end
                    if st.halo then ring("Code Halo",1,.94,.08,a,"halo",20) end
                    ring("Data Ring",2.3,-1.9,.08,a,"orbit",20)
                    if st.symbols then
                        for i=1,4 do
                            local angle=i*tau/4
                            part("Data Tile",V(.36,.36,.15),CF(math.cos(angle)*2.3,-1.9,math.sin(angle)*2.3),b,"orbit",0,i,Enum.Material.SmoothPlastic)
                        end
                    end
                elseif theme=="Galaxy" then
                    if st.halo then ring("Star Halo",1.07,1.03,.11,a,"halo",24) end
                    ring("Orbit Ring",2.6,.05,.085,a,"orbit",24,.23)
                    if st.symbols then
                        for i=1,7 do
                            local angle=i*tau/7
                            part("Orbit Star",V(.18,.18,.18),CF(math.cos(angle)*2.6,.3,math.sin(angle)*2.6),i%2==0 and b or a,"orbit",0,i,nil,Enum.PartType.Ball)
                        end
                    end
                    if st.supreme then ring("Second Orbit",2.95,.1,.06,b,"orbit2",18,-.48) end
                elseif theme=="Sakura" then
                    if st.halo then ring("Petal Halo",.9,.95,.08,a,"halo",20) end
                    if st.symbols then glyph("桜",a,CF(0,.6,1.75),"symbol",0,2.4,2.4) end
                    if st.particles then
                        for i=1,(st.supreme and 16 or 8) do part("Sakura Petal",V(.21,.11,.055),CF(),i%2==0 and b or a,"petal",0,i,Enum.Material.SmoothPlastic,nil,.06) end
                    end
                elseif theme=="Super Saiyan" then
                    for i=1,(st.supreme and 18 or 10) do
                        local angle=i*tau/(st.supreme and 18 or 10)
                        local height=2.4+(i%4)*.43
                        part("Energy Flame",V(.18,height,.20),CF(math.cos(angle)*2.15,-.2,math.sin(angle)*2.15)*CFrame.Angles(0,-angle,.18),i%3==0 and b or a,"flame",0,i,nil,nil,.23)
                    end
                    if st.halo then ring("Energy Halo",1.0,1.06,.07,a,"halo",20) end
                    if st.symbols then ring("Power Ring",2.35,-2.6,.10,a,"orbit",22) end
                elseif theme=="Ice Guardian" or theme=="Void Crystal" then
                    if st.halo then ring("Crystal Halo",1.05,1.02,.1,a,"halo",24) end
                    ring("Crystal Ring",2.5,-.75,.08,b,"orbit",24,.35)
                    if st.symbols then
                        for i=1,(st.supreme and 10 or 6) do
                            local angle=i*tau/(st.supreme and 10 or 6)
                            part("Floating Crystal",V(.30,.87,.30),CF(math.cos(angle)*2.65,.15+math.sin(angle)*.6,math.sin(angle)*2.65)*CFrame.Angles(.35,angle,.35),i%2==0 and a or b,"orbit2",0,i,Enum.Material.Glass,nil,.13)
                        end
                    end
                    if st.wings and theme=="Ice Guardian" then featherWings(a,b) end
                end
                if st.supreme and theme~="Galaxy" then ring("Supreme Ring",2.85,-1.45,.065,b,"orbit2",18,.38) end
                particles(a,b)
                frame(1/30)
                st.conn=RunService.Heartbeat:Connect(frame)
            end)
            if not good then wipe(); warn("[LOCOPANI Aura] "..tostring(failure)); pcall(function() v174:Notify("Aura: erro ao criar efeito") end) end
        end
        local function change()
            st.serial=st.serial+1
            local id=st.serial
            if not st.enabled or st.dead then wipe(); return end
            task.delay(.12,function() if id==st.serial and st.enabled and not st.dead then rebuild() end end)
        end
        local function stop()
            st.dead=true; st.enabled=false; st.serial=st.serial+1; wipe()
            if st.spawnConn then st.spawnConn:Disconnect(); st.spawnConn=nil end
            if st.removeConn then st.removeConn:Disconnect(); st.removeConn=nil end
        end
        if type(session)=="table" then session.destroyCharacterAura=stop end
        st.spawnConn=player.CharacterAdded:Connect(function(ch)
            task.spawn(function()
                ch:WaitForChild("HumanoidRootPart",8)
                if st.enabled and not st.dead and player.Character==ch then change() end
            end)
        end)
        st.removeConn=player.CharacterRemoving:Connect(function() st.serial=st.serial+1; wipe() end)
        local g=v545.Character:AddRightGroupbox("Auras")
        g:AddToggle("locopani_character_aura",{Text="Character Aura",Default=false,Callback=function(v) st.enabled=v==true; change() end})
        g:AddDropdown("locopani_aura_theme",{Text="Aura Style",Values=themes,Default="Angel",Callback=function(v) if type(v)=="table" then v=v[1] end; if palettes[v] then st.theme=v; change() end end})
        g:AddDropdown("locopani_aura_colors",{Text="Aura Color",Values={"Theme Default","White","Gold","Red","Purple","Blue","Cyan","Green","Pink","Black","Custom"},Default="Theme Default",Callback=function(v) if type(v)=="table" then v=v[1] end; if v=="Theme Default" or v=="Custom" or colors[v] then st.color=v; change() end end})
        g:AddColorPicker("locopani_aura_custom_color",{Text="Custom Color (select Custom above)",Default=st.custom,Callback=function(v) if typeof(v)=="Color3" then st.custom=v; if st.color=="Custom" then change() end end end})
        g:AddToggle("locopani_aura_supreme",{Text="Modo Aura Suprema",Tooltip="More particles and decorative effects. Can reduce FPS.",Default=false,Callback=function(v) st.supreme=v==true; change() end})
        g:AddSlider("locopani_aura_size",{Text="Aura Size (%)",Min=60,Max=180,Default=100,Rounding=0,Callback=function(v) st.size=math.clamp((tonumber(v) or 100)/100,.6,1.8); change() end})
        g:AddSlider("locopani_aura_intensity",{Text="Particle Intensity (%)",Min=25,Max=150,Default=100,Rounding=0,Callback=function(v) st.intensity=math.clamp((tonumber(v) or 100)/100,.25,1.5); change() end})
        g:AddSlider("locopani_aura_brightness",{Text="Light Brightness (%)",Min=0,Max=150,Default=100,Rounding=0,Callback=function(v) st.brightness=math.clamp((tonumber(v) or 100)/100,0,1.5); change() end})
        g:AddToggle("locopani_aura_wings",{Text="Wings (supported styles)",Default=true,Callback=function(v) st.wings=v==true; change() end})
        g:AddToggle("locopani_aura_halo",{Text="Halo",Default=true,Callback=function(v) st.halo=v==true; change() end})
        g:AddToggle("locopani_aura_particles",{Text="Particles",Default=true,Callback=function(v) st.particles=v==true; change() end})
        g:AddToggle("locopani_aura_symbols",{Text="Symbols / Details",Default=true,Callback=function(v) st.symbols=v==true; change() end})
    end)
    if not ok then warn("[LOCOPANI] Aura UI: "..tostring(err)) end
end

v546.CharAttrGroup = v545.Character:AddLeftGroupbox("Attributes")
v546.CharAttrGroup:AddInput("divespeed", {
Default = "",
Numeric = true,
Finished = true,
Text = "Dive Speed",
Placeholder = "0.95",
Callback = function(value136)
local ToNumber_2 = tonumber(value136)
if ToNumber_2 then
localPlayer2:SetAttribute("Multiplier_DiveSpeed", ToNumber_2)
end
end,
})
v546.CharAttrGroup:AddInput("jumppower", {
Default = "",
Numeric = true,
Finished = true,
Text = "Jump Power",
Placeholder = "1.1",
Callback = function(value137)
local ToNumber_3 = tonumber(value137)
if ToNumber_3 then
localPlayer2:SetAttribute("Multiplier_JumpPower", ToNumber_3)
end
end,
})
v546.CharAttrGroup:AddInput("speed", {
Default = "",
Numeric = true,
Finished = true,
Text = "Speed",
Placeholder = "0.85",
Callback = function(value138)
local ToNumber_4 = tonumber(value138)
if ToNumber_4 then
localPlayer2:SetAttribute("Multiplier_Speed", ToNumber_4)
end
end,
})
v546.BallESPGroup = v545.Character:AddLeftGroupbox("Ball ESP")
v546.BallESPGroup:AddToggle("ballesp", {
Text = "Ball ESP",
Tooltip = "Highlights the player who last touched the ball",
Default = false,
Callback = function(value139)
v242.enabled = value139
if value139 then
v242.start()
else
v242.stop()
end
end,
})
v546.BallESPGroup:AddDropdown("ballespcolor", {
Values = { "Red", "Green", "Blue", "Yellow", "Purple", "Orange", "Pink", "Cyan", "White" },
Default = "Red",
Text = "ESP Color",
Callback = function(value140)
local v551 = ({
Red = Color3.fromRGB(255, 0, 0),
Green = Color3.fromRGB(0, 255, 0),
Blue = Color3.fromRGB(0, 0, 255),
Yellow = Color3.fromRGB(255, 255, 0),
Purple = Color3.fromRGB(128, 0, 128),
Orange = Color3.fromRGB(255, 165, 0),
Pink = Color3.fromRGB(255, 105, 180),
Cyan = Color3.fromRGB(0, 255, 255),
White = Color3.fromRGB(255, 255, 255),
})[value140]
v242.setColor(v551 or Color3.fromRGB(255, 0, 0))
end,
})
v546.CharMoveGroup = v545.Character:AddRightGroupbox("Movement")
v546.CharMoveGroup:AddToggle("airmove", {
Text = "Air Movement",
Tooltip = "Move in the air",
Default = false,
Callback = function(value141)
local v552 = not value141
v199 = value141
if v552 and bodyVelocity then
bodyVelocity:Destroy()
bodyVelocity = nil
end
end,
})
v546.CharMoveGroup:AddSlider("airspeed", {
Text = "Air Movement Speed",
Default = 16,
Min = 0,
Max = 100,
Rounding = 0,
Callback = function(value142) v200 = value142 end,
})
v546.CharMoveGroup:AddToggle("autoshiftlock", {
Text = "Auto Shift Lock",
Tooltip = "Auto rotate to camera when jumping",
Default = false,
Callback = function(value143) f112(value143) end,
})
v546.CharMoveGroup:AddLabel("Auto Shift Lock bind"):AddKeyPicker("autoshiftlockbind", {
Default = "V",
Mode = "Press",
Text = "Auto Shift Lock",
Callback = function()
local autoshiftlock = toggles.autoshiftlock
if autoshiftlock then
autoshiftlock:SetValue(not autoshiftlock.Value)
end
end,
})
do
local CS = {}
CS.group = v545.Character:AddLeftGroupbox("Copy Skin")
CS.original = nil
CS.copied = nil
function CS.skinLog(message)
warn("[LOCOPANI Copy Skin] " .. tostring(message))
end
function CS.getMyHumanoid()
local character = localPlayer2 and localPlayer2.Character
return character and character:FindFirstChildOfClass("Humanoid")
end
function CS.fetchUserId(name)
local lowered = string.lower(name)
for _, plr in ipairs(players:GetPlayers()) do
if string.lower(plr.Name) == lowered or string.lower(plr.DisplayName) == lowered then
return plr.UserId
end
end
local okId, id = pcall(function() return players:GetUserIdFromNameAsync(name) end)
if okId and id then
return id
end
CS.skinLog("GetUserIdFromNameAsync falhou: " .. tostring(id))
local req = request or http_request
if type(req) ~= "function" then
local env = _G
if type(getgenv) == "function" then
local envOK, executorEnv = pcall(getgenv)
if envOK and type(executorEnv) == "table" then env = executorEnv end
end
req = env.request or env.http_request
or (type(env.syn) == "table" and env.syn.request)
or (type(env.http) == "table" and env.http.request)
or (type(env.fluxus) == "table" and env.fluxus.request)
end
if req then
local okReq, res = pcall(function()
return req({
Url = "https://users.roblox.com/v1/usernames/users",
Method = "POST",
Headers = { ["Content-Type"] = "application/json" },
Body = game:GetService("HttpService"):JSONEncode({ usernames = { name }, excludeBannedUsers = false }),
})
end)
if okReq and res and res.Body then
local okJson, data = pcall(function() return game:GetService("HttpService"):JSONDecode(res.Body) end)
if okJson and data and data.data and data.data[1] and data.data[1].id then
return data.data[1].id
end
else
CS.skinLog("request falhou: " .. tostring(res))
end
end
return nil
end
function CS.loadAsset(assetId)
local ok, objects = pcall(function()
return game:GetObjects("rbxassetid://" .. tostring(assetId))
end)
if ok and type(objects) == "table" and objects[1] then
return objects[1]
end
local reason = ok and "asset vazio" or tostring(objects)
CS.lastError = reason
CS.skinLog("GetObjects falhou para " .. tostring(assetId) .. ": " .. reason)
return nil
end
function CS.collectAccessoryIds(description)
local ids = {}
local seen = {}
local function add(id)
id = tonumber(id)
if id and id > 0 and not seen[id] then
seen[id] = true
table.insert(ids, id)
end
end
local okAcc, accessories = pcall(function() return description:GetAccessories(true) end)
if okAcc and type(accessories) == "table" then
for _, info in ipairs(accessories) do add(info.AssetId) end
end
if #ids == 0 then
for _, field in ipairs({
"HatAccessory", "HairAccessory", "FaceAccessory", "NeckAccessory",
"ShouldersAccessory", "FrontAccessory", "BackAccessory", "WaistAccessory",
}) do
local okField, value = pcall(function() return description[field] end)
if okField and type(value) == "string" then
for id in string.gmatch(value, "%d+") do add(id) end
end
end
end
return ids
end
function CS.attachAccessory(character, humanoid, accessory)
pcall(function() humanoid:AddAccessory(accessory) end)
if accessory.Parent ~= character then
accessory.Parent = character
end
local handle = accessory:FindFirstChild("Handle")
if not handle then
return accessory.Parent == character
end
local welded = false
for _, child in ipairs(handle:GetChildren()) do
if child:IsA("JointInstance") or child:IsA("WeldConstraint") then
welded = true
break
end
end
if not welded then
local handleAttachment = handle:FindFirstChildOfClass("Attachment")
local characterAttachment = nil
if handleAttachment then
for _, part in ipairs(character:GetChildren()) do
if part:IsA("BasePart") then
local found = part:FindFirstChild(handleAttachment.Name)
if found and found:IsA("Attachment") then
characterAttachment = found
break
end
end
end
end
local weld = Instance.new("Weld")
weld.Name = "AccessoryWeld"
if handleAttachment and characterAttachment then
weld.Part0 = characterAttachment.Parent
weld.C0 = characterAttachment.CFrame
weld.C1 = handleAttachment.CFrame
else
local head = character:FindFirstChild("Head")
if not head then
return false
end
weld.Part0 = head
weld.C0 = CFrame.new(0, head.Size.Y / 2, 0)
weld.C1 = accessory.AttachmentPoint
end
weld.Part1 = handle
weld.Parent = handle
end
pcall(function()
handle.Anchored = false
handle.CanCollide = false
handle.Massless = true
end)
return true
end
function CS.attachAccessories(character, humanoid, description)
local ids = CS.collectAccessoryIds(description)
if #ids == 0 then
for _, child in ipairs(character:GetChildren()) do
if child:IsA("Accessory") then child:Destroy() end
end
return 0, 0
end
local loaded = {}
for _, id in ipairs(ids) do
local obj = CS.loadAsset(id)
local accessory = nil
if obj then
accessory = obj:IsA("Accessory") and obj or obj:FindFirstChildWhichIsA("Accessory", true)
if not accessory then
CS.lastError = "asset " .. tostring(id) .. " não é um Accessory"
CS.skinLog(CS.lastError)
end
end
if accessory then
table.insert(loaded, accessory)
end
end
if #loaded == 0 then
return 0, #ids
end
for _, child in ipairs(character:GetChildren()) do
if child:IsA("Accessory") then child:Destroy() end
end
local attached = 0
for _, accessory in ipairs(loaded) do
local okAttach, result = pcall(CS.attachAccessory, character, humanoid, accessory)
if okAttach and result then
attached = attached + 1
else
CS.lastError = tostring(result)
CS.skinLog("não encaixou o acessório: " .. tostring(result))
end
end
return attached, #ids
end
function CS.manualApply(character, humanoid, description)
local bodyColors = character:FindFirstChildOfClass("BodyColors")
if bodyColors then
pcall(function()
bodyColors.HeadColor3 = description.HeadColor
bodyColors.TorsoColor3 = description.TorsoColor
bodyColors.LeftArmColor3 = description.LeftArmColor
bodyColors.RightArmColor3 = description.RightArmColor
bodyColors.LeftLegColor3 = description.LeftLegColor
bodyColors.RightLegColor3 = description.RightLegColor
end)
end
local function setClothing(className, assetId)
for _, child in ipairs(character:GetChildren()) do
if child:IsA(className) then child:Destroy() end
end
if assetId and assetId ~= 0 then
local obj = CS.loadAsset(assetId)
if obj and obj:IsA(className) then obj.Parent = character end
end
end
setClothing("Shirt", description.Shirt)
setClothing("Pants", description.Pants)
setClothing("ShirtGraphic", description.GraphicTShirt)
local head = character:FindFirstChild("Head")
if head and description.Face and description.Face ~= 0 then
local face = CS.loadAsset(description.Face)
if face and face:IsA("Decal") then
local oldFace = head:FindFirstChildOfClass("Decal")
if oldFace then oldFace:Destroy() end
face.Parent = head
end
end
end
function CS.applyDescription(description)
local humanoid = CS.getMyHumanoid()
if not humanoid or not description then
return false, "personagem não carregado"
end
local character = humanoid.Parent
CS.lastError = nil
local before = {}
for _, child in ipairs(character:GetChildren()) do
if child:IsA("Accessory") then before[child] = true end
end
local ok, err = pcall(function() humanoid:ApplyDescription(description) end)
if not ok then
CS.skinLog("ApplyDescription falhou: " .. tostring(err))
local ok2, err2 = pcall(CS.manualApply, character, humanoid, description)
if not ok2 then
CS.skinLog("Aplicação manual falhou: " .. tostring(err2))
return false, tostring(err)
end
end
task.wait(0.5)
local total = #CS.collectAccessoryIds(description)
local fresh = 0
for _, child in ipairs(character:GetChildren()) do
if child:IsA("Accessory") and not before[child] then fresh = fresh + 1 end
end
if total > 0 and fresh >= total then
return true, nil, fresh, total
end
local okAcc, attached, total2 = pcall(CS.attachAccessories, character, humanoid, description)
if okAcc then
return true, nil, attached, total2
end
CS.lastError = tostring(attached)
CS.skinLog("acessórios falharam: " .. tostring(attached))
return true, nil, 0, total
end
CS.group:AddInput("copyskinname", {
Default = "",
Text = "Roblox Username",
Placeholder = "Nome do jogador",
Callback = function() end,
})
CS.group:AddButton({
Text = "Copy Skin",
Func = function()
local name = ""
pcall(function() name = tostring(options.copyskinname.Value or "") end)
name = name:gsub("^%s+", ""):gsub("%s+$", "")
if name == "" then
v174:Notify("Digite o nome de um jogador primeiro")
return
end
task.spawn(function()
local userId = CS.fetchUserId(name)
if not userId then
v174:Notify("Não achei o jogador: " .. name)
return
end
local humanoid = CS.getMyHumanoid()
if not humanoid then
v174:Notify("Seu personagem ainda não carregou")
return
end
if not CS.original then
local okOrig, orig = pcall(function() return humanoid:GetAppliedDescription() end)
if okOrig and orig then
CS.original = orig
else
pcall(function()
CS.original = players:GetHumanoidDescriptionFromUserId(localPlayer2.UserId)
end)
end
end
local okDesc, description = pcall(function()
return players:GetHumanoidDescriptionFromUserId(userId)
end)
if not okDesc or not description then
CS.skinLog("GetHumanoidDescriptionFromUserId falhou: " .. tostring(description))
v174:Notify("Não consegui carregar a skin de " .. name .. ": " .. tostring(description))
return
end
local applied, reason, attached, total = CS.applyDescription(description)
if applied then
CS.copied = description
local note = "Skin copiada: " .. name .. " (acessórios " .. tostring(attached or 0) .. "/" .. tostring(total or 0) .. ")"
if (attached or 0) < (total or 0) and CS.lastError then
note = note .. " - " .. tostring(CS.lastError)
end
v174:Notify(note)
else
v174:Notify("Falhou ao aplicar: " .. tostring(reason))
end
end)
end,
})
CS.group:AddButton({
Text = "Restore My Skin",
Func = function()
CS.copied = nil
task.spawn(function()
if CS.original and CS.applyDescription(CS.original) then
v174:Notify("Skin original restaurada")
else
v174:Notify("Nada para restaurar")
end
end)
end,
})
if localPlayer2 then
localPlayer2.CharacterAdded:Connect(function(character)
if not CS.copied then
return
end
local humanoid = character:WaitForChild("Humanoid", 10)
if humanoid then
task.wait(1)
if CS.copied then
CS.applyDescription(CS.copied)
end
end
end)
end
end
do
local LOCOPANI_CharacterLines = {
Enabled = false,
Distance = 50,
Thickness = 0.09,
EnemyColor = Color3.fromRGB(255, 70, 70),
TeamColor = Color3.fromRGB(70, 170, 255),
Connection = nil,
}
local function LOCOPANI_RemoveCharacterLine(player)
local record = v229[player]
if record then
if record.Beam then pcall(function() record.Beam:Destroy() end) end
if record.Start then pcall(function() record.Start:Destroy() end) end
if record.Finish then pcall(function() record.Finish:Destroy() end) end
v229[player] = nil
end
end
local function LOCOPANI_UpdateCharacterLine(player)
if player == localPlayer2 or not LOCOPANI_CharacterLines.Enabled then
LOCOPANI_RemoveCharacterLine(player)
return
end
local character = player.Character
local root = character and character:FindFirstChild("HumanoidRootPart")
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
if not root or not humanoid or humanoid.Health <= 0 then
LOCOPANI_RemoveCharacterLine(player)
return
end
local localTeam = localPlayer2.Team
local otherTeam = player.Team
local lineColor
if localTeam and otherTeam then
lineColor = (localTeam == otherTeam)
and LOCOPANI_CharacterLines.TeamColor
or LOCOPANI_CharacterLines.EnemyColor
else
lineColor = LOCOPANI_CharacterLines.EnemyColor
end
local record = v229[player]
if not record or record.Root ~= root or not record.Beam or not record.Beam.Parent then
LOCOPANI_RemoveCharacterLine(player)
local startAttachment = Instance.new("Attachment")
startAttachment.Name = "LOCOPANI_CharacterLineStart"
startAttachment.Position = Vector3.new(0, 0, 0)
startAttachment.Parent = root
local endAttachment = Instance.new("Attachment")
endAttachment.Name = "LOCOPANI_CharacterLineEnd"
endAttachment.Position = Vector3.new(0, 0, -LOCOPANI_CharacterLines.Distance)
endAttachment.Parent = root
local beam = Instance.new("Beam")
beam.Name = "LOCOPANI_CharacterAimLine"
beam.Attachment0 = startAttachment
beam.Attachment1 = endAttachment
beam.FaceCamera = true
beam.Width0 = LOCOPANI_CharacterLines.Thickness
beam.Width1 = LOCOPANI_CharacterLines.Thickness * 0.5
beam.LightEmission = 0.7
beam.Transparency = NumberSequence.new(0.12)
beam.Color = ColorSequence.new(lineColor)
beam.Parent = root
record = { Root = root, Start = startAttachment, Finish = endAttachment, Beam = beam }
v229[player] = record
end
record.Finish.Position = Vector3.new(0, 0, -LOCOPANI_CharacterLines.Distance)
record.Beam.Width0 = LOCOPANI_CharacterLines.Thickness
record.Beam.Width1 = LOCOPANI_CharacterLines.Thickness * 0.5
record.Beam.Color = ColorSequence.new(lineColor)
end
local function LOCOPANI_SetCharacterLines(enabled)
LOCOPANI_CharacterLines.Enabled = enabled and true or false
if LOCOPANI_CharacterLines.Connection then
LOCOPANI_CharacterLines.Connection:Disconnect()
LOCOPANI_CharacterLines.Connection = nil
end
if not LOCOPANI_CharacterLines.Enabled then
for player in pairs(v229) do
LOCOPANI_RemoveCharacterLine(player)
end
return
end
for _, player in ipairs(players:GetPlayers()) do
LOCOPANI_UpdateCharacterLine(player)
end
LOCOPANI_CharacterLines.Connection = runService.Heartbeat:Connect(function()
for _, player in ipairs(players:GetPlayers()) do
LOCOPANI_UpdateCharacterLine(player)
end
for player in pairs(v229) do
if not player.Parent then LOCOPANI_RemoveCharacterLine(player) end
end
end)
end
v546.CharMoveGroup:AddToggle("characterlines", {
Text = "Character Enemy/Team Line",
Tooltip = "Show colored beams to enemies",
Default = false,
Callback = function(value144)
LOCOPANI_SetCharacterLines(value144)
end,
})
v546.CharMoveGroup:AddSlider("linethickness", {
Text = "Line Thickness",
Default = 0.09,
Min = 0.01,
Max = 0.5,
Rounding = 2,
Callback = function(value145)
LOCOPANI_CharacterLines.Thickness = tonumber(value145) or 0.09
if LOCOPANI_CharacterLines.Enabled then
for _, player in ipairs(players:GetPlayers()) do
LOCOPANI_UpdateCharacterLine(player)
end
end
end,
})
v546.CharMoveGroup:AddColorPicker("lineenemycolor", {
Text = "Enemy Line Color",
Default = Color3.fromRGB(255, 70, 70),
Callback = function(color, alpha)
if typeof(color) == "Color3" then
LOCOPANI_CharacterLines.EnemyColor = color
if LOCOPANI_CharacterLines.Enabled then
for _, player in ipairs(players:GetPlayers()) do LOCOPANI_UpdateCharacterLine(player) end
end
end
end,
})
v546.CharMoveGroup:AddColorPicker("lineteamcolor", {
Text = "Team Line Color",
Default = Color3.fromRGB(70, 170, 255),
Callback = function(color, alpha)
if typeof(color) == "Color3" then
LOCOPANI_CharacterLines.TeamColor = color
if LOCOPANI_CharacterLines.Enabled then
for _, player in ipairs(players:GetPlayers()) do LOCOPANI_UpdateCharacterLine(player) end
end
end
end,
})
v546.CharMoveGroup:AddSlider("linedistance", {
Text = "Line Distance",
Default = 50,
Min = 10,
Max = 200,
Rounding = 1,
Callback = function(value146)
LOCOPANI_CharacterLines.Distance = tonumber(value146) or 50
if LOCOPANI_CharacterLines.Enabled then
for _, player in ipairs(players:GetPlayers()) do
LOCOPANI_UpdateCharacterLine(player)
end
end
end,
})
end
v545.Visuals:AddRightGroupbox("Ball Prediction"):AddToggle("ballmarker", {
Text = "Landing Marker",
Tooltip = "Predict where the ball land and say if it's out or not",
Default = false,
Callback = function(value146)
v495.enabled = value146
if not value146 then
v495.clear()
end
end,
})
LOCOPANI_VisualLevel = {
Enabled = false,
Value = "1000",
Records = {},
AddedConn = nil,
CharacterConn = nil,
CharacterAddedConn = nil,
}
function LOCOPANI_VisualLevel:IsLevelLabel(label)
if not label or not (label:IsA("TextLabel") or label:IsA("TextButton")) then
return false
end
local name = string.lower(tostring(label.Name or ""))
local currentText = tostring(label.Text or "")
local lowerText = string.lower(currentText)
if string.find(name, "streak", 1, true) or string.find(name, "win", 1, true) and string.find(name, "streak", 1, true) or
string.find(lowerText, "streak", 1, true) then
return false
end
local namedAsLevel = string.find(name, "level", 1, true) or string.find(name, "lvl", 1, true)
local textHasLevel = string.find(lowerText, "level", 1, true) or
string.find(lowerText, "lvl", 1, true) or
string.find(lowerText, "lv.", 1, true) or
string.match(lowerText, "^%s*lv%s*%d+")
local isJustNumber = string.match(currentText, "^%s*%d+%s*$") ~= nil
local ancestor = label.Parent
local ancestorHintsLevel = false
while ancestor do
local ancestorName = string.lower(tostring(ancestor.Name or ""))
if string.find(ancestorName, "streak", 1, true) then
return false
end
if string.find(ancestorName, "level", 1, true) or string.find(ancestorName, "lvl", 1, true) then
ancestorHintsLevel = true
end
ancestor = ancestor.Parent
end
return namedAsLevel ~= nil or textHasLevel ~= nil or
(isJustNumber and string.find(name, "exp", 1, true) ~= nil)
end
function LOCOPANI_VisualLevel:MakeSpoofedText(label, sourceText)
local desired = tostring(math.max(0, math.floor(tonumber(self.Value) or 1000)))
local original = tostring(sourceText or "")
local lower = string.lower(original)
if string.match(original, "^%s*%d+%s*$") and
(string.find(string.lower(label.Name), "level", 1, true) or string.find(string.lower(label.Name), "lvl", 1, true)) then
return string.gsub(original, "%d+", desired, 1)
end
if string.find(lower, "level", 1, true) or string.find(lower, "lvl", 1, true) or string.find(lower, "lv.", 1, true) or string.match(lower, "^%s*lv%s*%d+") then
local replaced, count = string.gsub(original, "%d+", desired, 1)
if count > 0 then return replaced end
end
return nil
end
function LOCOPANI_VisualLevel:Watch(label)
if not self.Enabled or not self:IsLevelLabel(label) then return end
if self.Records[label] then
local record = self.Records[label]
if record.busy then return end
local nowText = tostring(label.Text or "")
if nowText ~= record.spoofed then
record.original = nowText
local spoofed = self:MakeSpoofedText(label, record.original)
if spoofed then
record.spoofed = spoofed
record.busy = true
label.Text = spoofed
record.busy = false
end
end
return
end
local original = tostring(label.Text or "")
local spoofed = self:MakeSpoofedText(label, original)
if not spoofed then return end
local record = { original = original, spoofed = spoofed, busy = true, connection = nil }
self.Records[label] = record
label.Text = spoofed
record.busy = false
record.connection = label:GetPropertyChangedSignal("Text"):Connect(function()
if not self.Enabled or record.busy or not label.Parent then return end
local current = tostring(label.Text or "")
if current == record.spoofed then return end
record.original = current
local updated = self:MakeSpoofedText(label, record.original)
if updated then
record.spoofed = updated
record.busy = true
label.Text = updated
record.busy = false
end
end)
end
function LOCOPANI_VisualLevel:WatchContainer(container)
if not container then return end
for _, item in ipairs(container:GetDescendants()) do
if item:IsA("TextLabel") or item:IsA("TextButton") then
self:Watch(item)
end
end
if container:IsA("Model") and container:FindFirstChildOfClass("Humanoid") then
for _, item in ipairs(container:GetDescendants()) do
if item:IsA("BillboardGui") then
for _, guiItem in ipairs(item:GetDescendants()) do
if guiItem:IsA("TextLabel") or guiItem:IsA("TextButton") then
self:Watch(guiItem)
end
end
end
end
end
end
function LOCOPANI_VisualLevel:Apply()
if not self.Enabled then return end
local player = localPlayer2 or game:GetService("Players").LocalPlayer
if not player then return end
local playerGui = player:FindFirstChildOfClass("PlayerGui")
if playerGui then
self:WatchContainer(playerGui)
if not self.AddedConn then
self.AddedConn = playerGui.DescendantAdded:Connect(function(item)
if self.Enabled and (item:IsA("TextLabel") or item:IsA("TextButton")) then
task.defer(function() self:Watch(item) end)
end
end)
end
end
local function bindCharacter(character)
if not self.Enabled or not character then return end
if self.CharacterConn then
self.CharacterConn:Disconnect()
self.CharacterConn = nil
end
self:WatchContainer(character)
self.CharacterConn = character.DescendantAdded:Connect(function(item)
if self.Enabled and (item:IsA("TextLabel") or item:IsA("TextButton")) then
task.defer(function() self:Watch(item) end)
elseif self.Enabled and item:IsA("BillboardGui") then
task.defer(function() self:WatchContainer(item) end)
end
end)
end
if player.Character then bindCharacter(player.Character) end
if not self.CharacterAddedConn then
self.CharacterAddedConn = player.CharacterAdded:Connect(function(character)
task.defer(function() bindCharacter(character) end)
end)
end
end
function LOCOPANI_VisualLevel:SetEnabled(enabled)
self.Enabled = enabled == true
if self.Enabled then
self:Apply()
return
end
if self.AddedConn then
self.AddedConn:Disconnect()
self.AddedConn = nil
end
if self.CharacterConn then
self.CharacterConn:Disconnect()
self.CharacterConn = nil
end
if self.CharacterAddedConn then
self.CharacterAddedConn:Disconnect()
self.CharacterAddedConn = nil
end
for label, record in pairs(self.Records) do
if record.connection then record.connection:Disconnect() end
if label and label.Parent then
record.busy = true
label.Text = record.original
record.busy = false
end
self.Records[label] = nil
end
end
LOCOPANI_VisualStreak = {
Enabled = false,
Value = "0",
Records = {},
AddedConn = nil,
CharacterConn = nil,
CharacterAddedConn = nil,
}
function LOCOPANI_VisualStreak:IsStreakLabel(label)
if not label or not (label:IsA("TextLabel") or label:IsA("TextButton")) then
return false
end
local name = string.lower(tostring(label.Name or ""))
local currentText = tostring(label.Text or "")
local lowerText = string.lower(currentText)
local namedAsStreak = string.find(name, "streak", 1, true) or string.find(name, "win", 1, true) and string.find(name, "series", 1, true)
local textHasStreak = string.find(lowerText, "streak", 1, true) or
string.find(lowerText, "win streak", 1, true) or
string.match(lowerText, "^%s*st%s*[:%.%-]?%s*%d+")
local hasFireIcon = string.find(currentText, "🔥", 1, true) ~= nil
local isJustNumber = string.match(currentText, "^%s*%d+%s*$") ~= nil
local ancestor = label.Parent
local ancestorHintsStreak = false
local insideBillboard = false
local insideCharacterModel = false
local player = localPlayer2 or game:GetService("Players").LocalPlayer
while ancestor do
local ancestorName = string.lower(tostring(ancestor.Name or ""))
if string.find(ancestorName, "streak", 1, true) or string.find(ancestorName, "winstreak", 1, true) then
ancestorHintsStreak = true
end
if ancestor:IsA("BillboardGui") then
insideBillboard = true
end
if ancestor:IsA("Model") and ancestor:FindFirstChildOfClass("Humanoid") then
insideCharacterModel = true
break
end
ancestor = ancestor.Parent
end
local isLocalCharacter = player and player.Character and label:IsDescendantOf(player.Character)
local numericOverheadStreak = isJustNumber and insideBillboard and insideCharacterModel and isLocalCharacter
return namedAsStreak ~= nil or textHasStreak ~= nil or ancestorHintsStreak or hasFireIcon or numericOverheadStreak
end
function LOCOPANI_VisualStreak:MakeSpoofedText(label, sourceText)
local desired = tostring(math.max(0, math.floor(tonumber(self.Value) or 1000)))
local original = tostring(sourceText or "")
local lower = string.lower(original)
if string.match(original, "^%s*%d+%s*$") then
return string.gsub(original, "%d+", desired, 1)
end
if string.find(lower, "streak", 1, true) or string.find(lower, "win streak", 1, true) or
string.match(lower, "^%s*st%s*[:%.%-]?%s*%d+") or string.find(original, "🔥", 1, true) then
local replaced, count = string.gsub(original, "%d+", desired, 1)
if count > 0 then return replaced end
end
return nil
end
function LOCOPANI_VisualStreak:Watch(label)
if not self.Enabled or not self:IsStreakLabel(label) then return end
if self.Records[label] then
local record = self.Records[label]
if record.busy then return end
local nowText = tostring(label.Text or "")
if nowText ~= record.spoofed then
record.original = nowText
local spoofed = self:MakeSpoofedText(label, record.original)
if spoofed then
record.spoofed = spoofed
record.busy = true
label.Text = spoofed
record.busy = false
end
end
return
end
local original = tostring(label.Text or "")
local spoofed = self:MakeSpoofedText(label, original)
if not spoofed then return end
local record = { original = original, spoofed = spoofed, busy = true, connection = nil }
self.Records[label] = record
label.Text = spoofed
record.busy = false
record.connection = label:GetPropertyChangedSignal("Text"):Connect(function()
if not self.Enabled or record.busy or not label.Parent then return end
local current = tostring(label.Text or "")
if current == record.spoofed then return end
record.original = current
local updated = self:MakeSpoofedText(label, record.original)
if updated then
record.spoofed = updated
record.busy = true
label.Text = updated
record.busy = false
end
end)
end
function LOCOPANI_VisualStreak:WatchContainer(container)
if not container then return end
for _, item in ipairs(container:GetDescendants()) do
if item:IsA("TextLabel") or item:IsA("TextButton") then
self:Watch(item)
end
end
if container:IsA("Model") and container:FindFirstChildOfClass("Humanoid") then
for _, item in ipairs(container:GetDescendants()) do
if item:IsA("BillboardGui") then
for _, guiItem in ipairs(item:GetDescendants()) do
if guiItem:IsA("TextLabel") or guiItem:IsA("TextButton") then
self:Watch(guiItem)
end
end
end
end
end
end
function LOCOPANI_VisualStreak:Apply()
if not self.Enabled then return end
local player = localPlayer2 or game:GetService("Players").LocalPlayer
if not player then return end
local playerGui = player:FindFirstChildOfClass("PlayerGui")
if playerGui then
self:WatchContainer(playerGui)
if not self.AddedConn then
self.AddedConn = playerGui.DescendantAdded:Connect(function(item)
if self.Enabled and (item:IsA("TextLabel") or item:IsA("TextButton")) then
task.defer(function() self:Watch(item) end)
end
end)
end
end
local function bindCharacter(character)
if not self.Enabled or not character then return end
if self.CharacterConn then
self.CharacterConn:Disconnect()
self.CharacterConn = nil
end
self:WatchContainer(character)
self.CharacterConn = character.DescendantAdded:Connect(function(item)
if self.Enabled and (item:IsA("TextLabel") or item:IsA("TextButton")) then
task.defer(function() self:Watch(item) end)
elseif self.Enabled and item:IsA("BillboardGui") then
task.defer(function() self:WatchContainer(item) end)
end
end)
end
if player.Character then bindCharacter(player.Character) end
if not self.CharacterAddedConn then
self.CharacterAddedConn = player.CharacterAdded:Connect(function(character)
task.defer(function() bindCharacter(character) end)
end)
end
end
function LOCOPANI_VisualStreak:SetEnabled(enabled)
self.Enabled = enabled == true
if self.Enabled then
self:Apply()
return
end
if self.AddedConn then
self.AddedConn:Disconnect()
self.AddedConn = nil
end
if self.CharacterConn then
self.CharacterConn:Disconnect()
self.CharacterConn = nil
end
if self.CharacterAddedConn then
self.CharacterAddedConn:Disconnect()
self.CharacterAddedConn = nil
end
for label, record in pairs(self.Records) do
if record.connection then record.connection:Disconnect() end
if label and label.Parent then
record.busy = true
label.Text = record.original
record.busy = false
end
self.Records[label] = nil
end
end
v451.SetupControlledInventory = function()
local inventoryControlGroup = v545["Inventário Controlado"]:AddLeftGroupbox("Controle do Inventário")
v451.titleNames = {}
do
local content = replicatedStorage:FindFirstChild("Content")
local itemFolder = content and content:FindFirstChild("Item")
local entities = itemFolder and itemFolder:FindFirstChild("Entities")
local seenTitles = {}
if entities then
for _, module in ipairs(entities:GetChildren()) do
if module:IsA("ModuleScript") then
local okItem, itemData = pcall(require, module)
if okItem and type(itemData) == "table" and itemData.Type == "Title" and not seenTitles[module.Name] then
seenTitles[module.Name] = true
table.insert(v451.titleNames, module.Name)
end
end
end
end
table.sort(v451.titleNames)
end
v451.jerseyNames = {}
do
local seenJerseys = {}
for _, name in ipairs(v211 or {}) do
if type(name) == "string" and not seenJerseys[name] then
seenJerseys[name] = true
table.insert(v451.jerseyNames, name)
end
end
table.sort(v451.jerseyNames)
end
v451.controlSelections = v451.controlSelections or {
Cards = {},
Balls = {},
ScoreEffects = {},
Titles = {},
Jerseys = {},
}
v451.controlSelections.Jerseys = v451.controlSelections.Jerseys or {}
local function rebuildSelectedItems()
v451.selectedItems = {}
for _, category in pairs(v451.controlSelections) do
for itemName, enabled in pairs(category) do
if enabled then v451.selectedItems[itemName] = true end
end
end
end
local function applySelection(categoryName, selected, validNames)
local current = v451.controlSelections[categoryName] or {}
local valid = {}
for _, itemName in ipairs(validNames or {}) do valid[itemName] = true end
if type(selected) == "table" then
local nextSelection = {}
for key, value in pairs(selected) do
if type(key) == "number" and type(value) == "string" then
if valid[value] then nextSelection[value] = true end
elseif type(key) == "string" and value == true and valid[key] then
nextSelection[key] = true
elseif type(key) == "string" and value == false then
end
end
v451.controlSelections[categoryName] = nextSelection
elseif type(selected) == "string" and valid[selected] then
current[selected] = not current[selected] or nil
v451.controlSelections[categoryName] = current
end
rebuildSelectedItems()
v451.mark("ControlledInventorySelection", false)
end
inventoryControlGroup:AddToggle("controlledinventoryenabled", {
Text = "Ativar inventário controlado",
Tooltip = "Escolha os itens nos dropdowns; ativa um filtro local para Cards, Balls, Score Effects, Titles e Jerseys.",
Default = false,
Callback = function(enabled)
v451.controlEnabled = enabled == true
local ok, errorMessage = pcall(v451.mark, "ControlledInventory", enabled == true)
if not ok then v451.status("erro ao ativar: " .. tostring(errorMessage), true, true) end
end,
})
inventoryControlGroup:AddButton({
Text = "Verificar funcionamento do inventário",
Func = function()
local ok, success, reason = pcall(v451.mark, "ControlledInventoryCheck", false)
if not ok then
v451.status("falha interna: " .. tostring(success), true, true)
elseif not success then
v451.status(tostring(reason or "falha desconhecida"), true, true)
else
local chosen = 0
for _, selected in pairs(v451.selectedItems or {}) do
if selected then chosen = chosen + 1 end
end
v451.status("verificado: " .. tostring(chosen) .. " selecionados, "
.. tostring(v451.lastAppliedCount or "?") .. " itens locais (leitura: "
.. tostring(v451.inventoryReadMethod or "indisponível") .. ")", false, true)
end
end,
})
local storeGroupCard = v545["Inventário Controlado"]:AddLeftGroupbox("Card Changer")
storeGroupCard:AddDropdown("storescamcards", {
Values = v210,
Default = {},
Multi = true,
Text = "Cards que aparecem no inventário",
Callback = function(selected)
applySelection("Cards", selected, v210)
end,
})
local storeGroupBall = v545["Inventário Controlado"]:AddRightGroupbox("Ball Changer")
storeGroupBall:AddDropdown("storescamballs", {
Values = v212,
Default = {},
Multi = true,
Text = "Bolas que aparecem no inventário",
Callback = function(selected)
applySelection("Balls", selected, v212)
end,
})
local storeGroupScore = v545["Inventário Controlado"]:AddLeftGroupbox("Score Effect Changer")
storeGroupScore:AddDropdown("storescamscoreeffects", {
Values = v205,
Default = {},
Multi = true,
Text = "Score Effects que aparecem no inventário",
Callback = function(selected)
applySelection("ScoreEffects", selected, v205)
end,
})
local storeGroupTitle = v545["Inventário Controlado"]:AddRightGroupbox("Title Changer")
storeGroupTitle:AddDropdown("storescamtitles", {
Values = v451.titleNames,
Default = {},
Multi = true,
Text = "Titles que aparecem no inventário",
Callback = function(selected)
applySelection("Titles", selected, v451.titleNames)
end,
})
local storeGroupJersey = v545["Inventário Controlado"]:AddRightGroupbox("Jersey Changer")
storeGroupJersey:AddDropdown("storescamjerseys", {
Values = v451.jerseyNames,
Default = {},
Multi = true,
Text = "Jerseys visíveis (não equipa)",
Callback = function(selected)
applySelection("Jerseys", selected, v451.jerseyNames)
end,
})
end
v451.SetupControlledInventory()
local function LOCOPANI_CreateEffectProtections()
local P = { pull = false, sources = {}, sourceConn = nil,
running = false, forceScanAt = 0, lastMatchedPull = nil,
lastRoot = nil, lastRootPosition = nil, lastRootTime = nil,
pullCorrections = 0, scoreConn = nil,
scoreUntil = 0, pullUntil = 0, lastBindAttempt = 0,
lastScoreAt = nil, lastMoveDirection = nil, lastMoveChange = 0,
lastScoredEffect = "não identificado" }
local pullNames = { "supernova", "blackhole", "greenenergy", "greenenergyscore",
"greenpower", "energyportal", "ballportal", "portalball", "ballgateway" }
local forceNames = { "pull", "attract", "magnet", "vacuum", "supernova",
"blackhole", "portal", "greenenergy", "timegravity" }
local function normalize(name)
return string.lower(tostring(name or "")):gsub("[^%w]", "")
end
local function matches(name, names)
local n = normalize(name)
for _, target in ipairs(names) do
if string.find(n, target, 1, true) then return true end
end
return false
end
local function positionOf(object)
local current = object
for _ = 1, 5 do
if not current then break end
if current:IsA("BasePart") then return current.Position end
if current:IsA("Attachment") then return current.WorldPosition end
if current:IsA("Model") then
local ok, pivot = pcall(current.GetPivot, current)
if ok then return pivot.Position end
end
current = current.Parent
end
return nil
end
function P:track(object, isNew)
if object and object.Parent and matches(object.Name, pullNames) then
self.sources[object] = "pull"
if isNew then
self.pullUntil = math.max(self.pullUntil, os.clock() + 6)
end
end
end
function P:bindScore()
if self.scoreConn or os.clock() - self.lastBindAttempt < 1 then return end
self.lastBindAttempt = os.clock()
local ok, event = pcall(function()
return replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit
.Services.BallService.RE.HitGround
end)
if not ok or not event or not event.OnClientEvent then return end
self.scoreConn = event.OnClientEvent:Connect(function(...)
local now = os.clock()
self.lastScoreAt = now
local hasPull = false
for _, value in ipairs({ ... }) do
local name = type(value) == "string" and value
or (typeof(value) == "Instance" and value.Name or "")
if matches(name, pullNames) then
hasPull = true
self.lastScoredEffect = name
end
end
self.scoreUntil = math.max(self.scoreUntil, now + 4.5)
if hasPull then self.pullUntil = math.max(self.pullUntil, now + 6) end
end)
f36(self.scoreConn)
end
function P:nearPull(root)
self.lastMatchedPull = nil
for object, kind in pairs(self.sources) do
if not object.Parent then
self.sources[object] = nil
elseif kind == "pull" then
local pos = positionOf(object)
if pos and (pos - root.Position).Magnitude <= 115 then
self.lastMatchedPull = object.Name
return true
end
end
end
return false
end
function P:step()
self:bindScore()
local character = localPlayer2 and localPlayer2.Character
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
local root = character and character:FindFirstChild("HumanoidRootPart")
if not humanoid or not root or humanoid.Health <= 0 then return end
local movementState = humanoid:GetState()
local grounded = humanoid.FloorMaterial ~= Enum.Material.Air and not root.Anchored
and not humanoid.Sit and movementState ~= Enum.HumanoidStateType.Jumping
and movementState ~= Enum.HumanoidStateType.Freefall
local now = os.clock()
local scoreActive = now < self.scoreUntil
if self.pull then
local nearby = self:nearPull(root)
local pullActive = now < self.pullUntil or scoreActive or nearby
local namedPull = now < self.pullUntil or nearby
local direction = humanoid.MoveDirection
if not self.lastMoveDirection
or (direction - self.lastMoveDirection).Magnitude > 0.28 then
self.lastMoveChange = now
end
self.lastMoveDirection = direction
local stableTilt = now - self.lastMoveChange > 0.32
if now >= self.forceScanAt then
self.forceScanAt = now + 0.12
for _, mover in ipairs(character:GetDescendants()) do
if mover:IsA("BodyPosition") or mover:IsA("BodyVelocity")
or mover:IsA("BodyForce") or mover:IsA("VectorForce")
or mover:IsA("LinearVelocity") or mover:IsA("AlignPosition") then
local knownPull = matches(mover.Name, forceNames)
if knownPull or (namedPull and mover:IsDescendantOf(root)) then
if pcall(function() mover:Destroy() end) then
self.pullCorrections = self.pullCorrections + 1
end
end
end
end
end
local velocity = root.AssemblyLinearVelocity
local planar = Vector3.new(velocity.X, 0, velocity.Z)
if grounded or (namedPull and stableTilt) then
if direction.Magnitude < 0.05 and planar.Magnitude > 9
and (namedPull or (grounded and planar.Magnitude < 65)) then
if pcall(function()
root.AssemblyLinearVelocity = Vector3.new(0, velocity.Y, 0)
end) then self.pullCorrections = self.pullCorrections + 1 end
elseif direction.Magnitude > 0.05 then
local forward = planar:Dot(direction.Unit)
local sideways = planar - direction.Unit * forward
local backwardsLimit = grounded and -3 or -14
local sidewaysLimit = grounded and 12 or 26
if (stableTilt or namedPull) and (forward < backwardsLimit
or (sideways.Magnitude > sidewaysLimit and planar.Magnitude < 65)) then
local desired = direction.Unit * math.max(forward, 0)
if pcall(function()
root.AssemblyLinearVelocity = Vector3.new(desired.X, velocity.Y, desired.Z)
end) then self.pullCorrections = self.pullCorrections + 1 end
end
end
end
if self.lastRoot == root and self.lastRootPosition and self.lastRootTime then
local dt = now - self.lastRootTime
if dt >= 0.015 and dt <= 0.12 and (grounded or (namedPull and stableTilt)) then
local change = root.Position - self.lastRootPosition
local drift = Vector3.new(change.X, 0, change.Z)
local unwanted
if direction.Magnitude < 0.05 and planar.Magnitude < 8
and drift.Magnitude > 0.55 and drift.Magnitude < 6 then
if pullActive then unwanted = drift end
elseif direction.Magnitude > 0.05 and stableTilt
and drift.Magnitude < 6 then
local forwardTravel = drift:Dot(direction.Unit)
local lateral = drift - direction.Unit * forwardTravel
if forwardTravel < -0.3 or lateral.Magnitude > 0.8 then
unwanted = lateral + direction.Unit * math.min(forwardTravel, 0)
end
end
if unwanted and unwanted.Magnitude > 0.25 then
if pcall(function() root.CFrame = root.CFrame - unwanted end) then
self.pullCorrections = self.pullCorrections + 1
end
end
end
end
self.lastRoot = root
self.lastRootPosition = root.Position
self.lastRootTime = now
else
self.lastRoot = nil
self.lastRootPosition = nil
self.lastRootTime = nil
self.lastMoveDirection = nil
end
end
function P:refresh()
if not self.pull then
if self.sourceConn then self.sourceConn:Disconnect(); self.sourceConn = nil end
self.sources = {}
if self.scoreConn then self.scoreConn:Disconnect(); self.scoreConn = nil end
self.scoreUntil = 0
self.pullUntil = 0
self.lastRoot = nil
self.lastRootPosition = nil
self.lastRootTime = nil
self.lastMoveDirection = nil
return
end
if not self.sourceConn then
for _, object in ipairs(workspaceService:GetDescendants()) do self:track(object) end
self.sourceConn = workspaceService.DescendantAdded:Connect(function(object)
self:track(object, true)
end)
f36(self.sourceConn)
end
if self.running then return end
self.running = true
task.spawn(function()
while self.pull do
local ok, err = pcall(function() self:step() end)
if not ok then warn("[LOCOPANI] Proteção de efeitos: " .. tostring(err)) end
task.wait(0.035)
end
self.running = false
end)
end
return P
end
local LOCOPANI_EffectProtections = LOCOPANI_CreateEffectProtections()
do
local env = type(getgenv) == "function" and getgenv() or _G
if type(env.LOCOPANI_SESSION) == "table" then
env.LOCOPANI_SESSION.effectProtections = LOCOPANI_EffectProtections
end
end
v546.VisualScoreGroup = v545.Visuals:AddLeftGroupbox("Score Effect")
v546.VisualScoreGroup:AddDropdown("effectselect", {
Values = v205,
Default = v205[1] or "SupernovaScoreEffect",
Text = "Select Score Effect",
Callback = function(value147)
if value147 then
scoreEffect = value147
v174:Notify("Selected Effect: " .. value147)
end
end,
})
v546.VisualScoreGroup:AddToggle("scoreeffect", {
Text = "ScoreEffect Changer",
Tooltip = "Change score effect",
Default = false,
Callback = function(value148)
v202 = value148
if value148 then
f113()
else
f115()
end
v451.mark("ScoreEffect", value148)
end,
})
v546.VisualScoreGroup:AddToggle("antipullscoreeffects", {
Text = "Anti-Pull",
Tooltip = "Bloqueia forças e reposicionamentos locais de puxão. Pode afetar movimentos automáticos; não impede correções do servidor.",
Default = false,
Callback = function(enabled)
LOCOPANI_EffectProtections.pull = enabled == true
LOCOPANI_EffectProtections:refresh()
v174:Notify(enabled and "Anti-Pull ativado" or "Anti-Pull desativado")
end,
})
v546.VisualScoreGroup:AddToggle("randomeffect", {
Text = "Random Effect",
Tooltip = "Sorteia um dos efeitos favoritos a cada pontuação. Sem favoritos, usa todos.",
Default = false,
Callback = function(value149)
v238.EffectEnabled = value149
if value149 and not v202 then
v202 = true
f113()
elseif not value149 then
local changerOn = false
pcall(function() changerOn = toggles.scoreeffect.Value == true end)
if not changerOn and v202 then
v202 = false
f115()
end
end
end,
})
v546.VisualScoreGroup:AddDropdown("randomeffectpool", {
Values = v205,
Default = {},
Multi = true,
Text = "Favoritos do sorteio (vazio = todos os efeitos)",
Callback = function(selected)
local pool = {}
if type(selected) == "table" then
for key, value in pairs(selected) do
if type(key) == "string" and value == true then pool[key] = true
elseif type(key) == "number" and type(value) == "string" then pool[value] = true end
end
end
LOCOPANI_RandomPool.ScoreEffect = pool
end,
})
-- Local score effect tint: only VFX under identifiable score-effect trees.
do
    local ok, err = pcall(function()
        local state = {enabled=false, color=Color3.fromRGB(176,96,255), conn=nil, dead=false}
        local originals = setmetatable({}, {__mode="k"})
        local names = {}
        local function norm(value) return tostring(value or ""):lower():gsub("[^%w]", "") end
        for _, name in ipairs(v205 or {}) do
            local key = norm(name)
            if #key >= 4 then
                names[key] = true
                local short = key:gsub("scoreeffect$", ""):gsub("vfx$", "")
                if #short >= 4 and short ~= "effect" and short ~= "score" then names[short] = true end
            end
        end
        names.supernova = true; names.supernovascoreeffect = true
        names.groundhit1 = true; names.groundhit2 = true
        names.blackhole = true; names.greenenergy = true; names.ballportal = true
        names.timestopper = true; names.eastertimestopper = true
        local matchCache={}
        local function matches(node)
            local key = norm(node.Name)
            if matchCache[key]~=nil then return matchCache[key] end
            if names[key] or names[key:gsub("scoreeffect$", "")] or names[key:gsub("vfx$", "")] then matchCache[key]=true; return true end
            -- Recognize common cloned effect names with numeric/visual suffixes.
            for stem in pairs(names) do
                if #stem>=6 and key:sub(1,#stem)==stem then
                    local suffix=key:sub(#stem+1)
                    if suffix:match("^%d+$") or suffix:match("^vfx%d*$") or suffix:match("^effect%d*$") or suffix:match("^clone%d*$") or suffix:match("^explosion%d*$") then matchCache[key]=true; return true end
                end
            end
            matchCache[key]=false; return false
        end
        local function belongs(inst)
            local n = inst
            local found = false
            for _ = 1,24 do
                if not n or n == workspace then break end
                if norm(n.Name) == "hitindicator" or n:IsA("Tool") then return false end
                if n:IsA("Model") and n:FindFirstChildOfClass("Humanoid") then return false end
                if matches(n) then found = true end
                n = n.Parent
            end
            return found
        end
        local function properties(inst)
            if inst:IsA("ParticleEmitter") or inst:IsA("Beam") or inst:IsA("Trail") then return {"Color"} end
            if inst:IsA("Light") or inst:IsA("Smoke") then return {"Color"} end
            if inst:IsA("Fire") then return {"Color","SecondaryColor"} end
            if inst:IsA("Sparkles") then return {"SparkleColor"} end
            if inst:IsA("Highlight") then return {"FillColor","OutlineColor"} end
            if inst:IsA("BasePart") and not inst.CanCollide then return {"Color"} end
            if inst:IsA("Decal") or inst:IsA("Texture") then return {"Color3"} end
            if inst:IsA("SpecialMesh") then return {"VertexColor"} end
            if inst:IsA("SurfaceAppearance") then return {"Color"} end
            if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then return {"ImageColor3"} end
            if inst:IsA("UIGradient") then return {"Color"} end
            return nil
        end
        local function tint(inst)
            if state.dead or not state.enabled or not inst.Parent then return end
            local props = properties(inst)
            if not props or not belongs(inst) then return end
            local saved=originals[inst]
            if not saved then saved={}; originals[inst]=saved end
            for _, prop in ipairs(props) do
                pcall(function()
                    if saved[prop] == nil then saved[prop] = inst[prop] end
                    local old=saved[prop]
                    if typeof(old)=="ColorSequence" then
                        -- Preserve the gradient's brightness differences while changing hue.
                        local keys={}
                        for _, point in ipairs(old.Keypoints) do
                            local brightness=math.max(point.Value.R,point.Value.G,point.Value.B)
                            local col=state.color:Lerp(Color3.new(0,0,0),1-brightness)
                            keys[#keys+1]=ColorSequenceKeypoint.new(point.Time,col)
                        end
                        inst[prop]=ColorSequence.new(keys)
                    elseif typeof(old)=="Color3" then inst[prop]=state.color
                    elseif typeof(old)=="Vector3" and prop=="VertexColor" then inst[prop]=Vector3.new(state.color.R,state.color.G,state.color.B) end
                end)
            end
        end
        local function restore()
            if state.conn then state.conn:Disconnect(); state.conn=nil end
            for inst, saved in pairs(originals) do
                if inst.Parent then for prop,value in pairs(saved) do pcall(function() inst[prop]=value end) end end
            end
            originals=setmetatable({}, {__mode="k"})
        end
        local function enable(value)
            if state.dead then return end
            state.enabled=value==true
            restore()
            if not state.enabled then return end
            state.conn=workspace.DescendantAdded:Connect(function(inst)
                if properties(inst) then
                    task.defer(function()
                        if not state.enabled or state.dead or not inst.Parent or not belongs(inst) then return end
                        tint(inst)
                        task.delay(.12,function() if state.enabled and not state.dead and inst.Parent then tint(inst) end end)
                    end)
                end
            end)
            for _, inst in ipairs(workspace:GetDescendants()) do if properties(inst) then tint(inst) end end
        end
        local session=((type(getgenv)=="function" and getgenv()) or _G).LOCOPANI_SESSION
        if type(session)=="table" then session.destroyScoreColor=function() state.dead=true; state.enabled=false; restore() end end
        local group=v545.Visuals:AddLeftGroupbox("Score Effect Color")
        group:AddToggle("locopani_scorecolor_enabled",{Text="Custom Score Effect Color",Default=false,Callback=enable})
        group:AddColorPicker("locopani_scorecolor_color",{Text="Score Effect Color",Default=state.color,Callback=function(value)
            if typeof(value)~="Color3" then return end
            state.color=value
            if state.enabled then for inst in pairs(originals) do tint(inst) end end
        end})
    end)
    if not ok then warn("[LOCOPANI] Score Effect Color: "..tostring(err)) end
end
v546.VisualProtectGroup = v545.Visuals:AddRightGroupbox("Protection")
v546.VisualProtectGroup:AddToggle("protect", {
Text = "Protect",
Tooltip = "Enable/Disable all protection features",
Default = true,
Callback = function(value150) f49(value150) end,
})
v546.VisualProtectGroup:AddToggle("tshanimation", {
Text = "TSH Animation",
Tooltip = "PowerSpike + SpecialChargeSpikeVFX on spike",
Default = false,
Callback = function(value151) v222 = value151 end,
})
v546.VisualProtectGroup:AddToggle("hidarianimation", {
Text = "Hidari Animation",
Tooltip = "PowerSpike + HidariSpikeVFX on spike",
Default = false,
Callback = function(value152) v223 = value152 end,
})
v546.VisualProtectGroup:AddToggle("kazanabluejump", {
Text = "Kazana Blue Jump",
Tooltip = "Fires KazanaBlue on jump",
Default = false,
Callback = function(value153) v224 = value153 end,
})
v546.VisualProtectGroup:AddToggle("kazanawhitejump", {
Text = "Kazana White Jump",
Tooltip = "Fires KazanaWhite on jump",
Default = false,
Callback = function(value154) v225 = value154 end,
})
do
local chatTitleGroup = v545.Visuals:AddLeftGroupbox("Custom Chat Title")
local chatTitleState = _G.LOCOPANI_CustomChatTitle
chatTitleGroup:AddToggle("customchattitleenabled", {
Text = "Custom Title Changer",
Tooltip = "Personaliza o título exibido quando você fala no chat.",
Default = chatTitleState.Enabled,
Callback = function(enabled)
chatTitleState.Enabled = enabled and true or false
_G.LOCOPANI_ApplyUserTitle()
end,
})
chatTitleGroup:AddInput("customchattitletext", {
Default = chatTitleState.Text,
Text = "Título do chat",
Placeholder = "Digite o título que deseja",
Callback = function(value)
chatTitleState.Text = tostring(value or "")
if chatTitleState.Enabled then _G.LOCOPANI_ApplyUserTitle() end
end,
})
chatTitleGroup:AddColorPicker("customchattitlecolor", {
Text = "Cor do título",
Default = chatTitleState.Color,
Callback = function(color, alpha)
if typeof(color) == "Color3" then
chatTitleState.Color = color
if chatTitleState.Enabled then _G.LOCOPANI_ApplyUserTitle() end
end
end,
})
chatTitleGroup:AddButton({
Text = "Aplicar título do chat",
Func = function()
_G.LOCOPANI_ApplyUserTitle()
if v174 and v174.Notify then v174:Notify("Título do chat aplicado") end
end,
})
end
v546.CustomProtectGroup = v545.Visuals:AddLeftGroupbox("Custom Protect")
v546.CustomProtectGroup:AddToggle("customprotect", {
Text = "Custom Protect",
Tooltip = "Independent protect with your own name and title",
Default = false,
Callback = function(value155) v235.toggle(value155) end,
})
v546.CustomProtectGroup:AddInput("customprotectname", {
Default = "CUSTOM NAME",
Text = "Name",
Placeholder = "CUSTOM NAME",
Callback = function(value156) v235.setName(value156) end,
})
v546.CustomProtectGroup:AddInput("customprotecttitle", {
Default = "<font color='#00FF00'><b>Custom</b></font>",
Text = "Title (rich text OK)",
Placeholder = "<font color='#00FF00'><b>Custom</b></font>",
Callback = function(value157) v235.setTitle(value157) end,
})
v546.CustomProtectGroup:AddButton({
Text = "Apply now",
Func = function()
v235.setName(options.customprotectname.Value)
v235.setTitle(options.customprotecttitle.Value)
if v235.Enabled then
v235.updateNametag()
v235.updateTitle()
v235.protectPlayerCard()
if v235.refreshLeaderboardMask then
v235.refreshLeaderboardMask()
end
v174:Notify("Custom Protect applied")
else
v174:Notify("Turn the toggle on first")
end
end,
})
v546.PlayerCardGroup = v545.Visuals:AddLeftGroupbox("Player Card")
task.spawn(function()
local LOCOPANI_CUSTOM_CARD_IMAGES = {
["Roxo"] = "rbxassetid://0",
["Fogo"] = "rbxassetid://0",
["Gelo"] = "rbxassetid://0",
}
local LOCOPANI_CustomCardEnabled = false
local LOCOPANI_CustomCardSelection = "Roxo"
local LOCOPANI_CustomCardConnections = {}
local LOCOPANI_CustomCardOriginalImages = setmetatable({}, { __mode = "k" })
local function LOCOPANI_GetCustomCardImage(asset)
if type(asset) ~= "string" then return nil end
local digits = asset:match("rbxassetid://(%d+)") or asset:match("(%d+)")
if not digits or digits == "0" then return nil end
return "rbxassetid://" .. digits
end
local function LOCOPANI_FindCardArtwork(frame)
local best, bestScore = nil, -1
for _, obj in ipairs(frame:GetDescendants()) do
if (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) and obj.Visible then
local size = obj.AbsoluteSize
local area = (size and size.X or 0) * (size and size.Y or 0)
local name = string.lower(obj.Name or "")
local bonus = 0
if string.find(name, "card", 1, true) then bonus = bonus + 10000 end
if string.find(name, "background", 1, true) or string.find(name, "art", 1, true)
or string.find(name, "image", 1, true) then bonus = bonus + 5000 end
local score = area + bonus
if score > bestScore then
best, bestScore = obj, score
end
end
end
return best
end
local function LOCOPANI_ApplyCustomCardToFrame(frame)
if not LOCOPANI_CustomCardEnabled or not frame or not frame.Parent then return end
if frame.Name ~= "FlashPlayerCardFrame" then return end
local image = LOCOPANI_GetCustomCardImage(LOCOPANI_CUSTOM_CARD_IMAGES[LOCOPANI_CustomCardSelection])
if not image then return end
task.delay(0.12, function()
if not LOCOPANI_CustomCardEnabled or not frame.Parent then return end
local artwork = LOCOPANI_FindCardArtwork(frame)
if not artwork then return end
if LOCOPANI_CustomCardOriginalImages[artwork] == nil then
LOCOPANI_CustomCardOriginalImages[artwork] = artwork.Image
end
artwork.Image = image
artwork.ImageTransparency = 0
end)
end
local function LOCOPANI_RestoreCustomCardImages()
for object, originalImage in pairs(LOCOPANI_CustomCardOriginalImages) do
pcall(function()
if object and object.Parent then object.Image = originalImage end
end)
LOCOPANI_CustomCardOriginalImages[object] = nil
end
end
local function LOCOPANI_StopCustomCardWatcher()
for _, connection in ipairs(LOCOPANI_CustomCardConnections) do
pcall(function() connection:Disconnect() end)
end
table.clear(LOCOPANI_CustomCardConnections)
end
local function LOCOPANI_StartCustomCardWatcher()
LOCOPANI_StopCustomCardWatcher()
local playerGui = localPlayer2:FindFirstChildOfClass("PlayerGui")
if not playerGui then return end
local function attachPersistent(persistent)
if not persistent then return end
for _, child in ipairs(persistent:GetChildren()) do
if child.Name == "FlashPlayerCardFrame" then
LOCOPANI_ApplyCustomCardToFrame(child)
end
end
table.insert(LOCOPANI_CustomCardConnections, persistent.ChildAdded:Connect(function(child)
if child.Name == "FlashPlayerCardFrame" then
LOCOPANI_ApplyCustomCardToFrame(child)
end
end))
end
local function watchInterface(interface)
if not interface then return end
local persistent = interface:FindFirstChild("Persistent")
if persistent then attachPersistent(persistent) end
table.insert(LOCOPANI_CustomCardConnections, interface.ChildAdded:Connect(function(child)
if child.Name == "Persistent" then attachPersistent(child) end
end))
end
local interface = playerGui:FindFirstChild("Interface")
if interface then watchInterface(interface) end
table.insert(LOCOPANI_CustomCardConnections, playerGui.ChildAdded:Connect(function(child)
if child.Name == "Interface" then
task.delay(0.2, function()
if LOCOPANI_CustomCardEnabled and child.Parent then watchInterface(child) end
end)
end
end))
end
v546.PlayerCardGroup:AddToggle("customcardimageenabled", {
Text = "Card Personalizado",
Tooltip = "Troca a arte do card apenas na sua tela.",
Default = false,
Callback = function(enabled)
LOCOPANI_CustomCardEnabled = enabled == true
if LOCOPANI_CustomCardEnabled then
LOCOPANI_StartCustomCardWatcher()
local interface = localPlayer2:FindFirstChildOfClass("PlayerGui")
interface = interface and interface:FindFirstChild("Interface")
local persistent = interface and interface:FindFirstChild("Persistent")
if persistent then
for _, frame in ipairs(persistent:GetChildren()) do
LOCOPANI_ApplyCustomCardToFrame(frame)
end
end
local image = LOCOPANI_GetCustomCardImage(LOCOPANI_CUSTOM_CARD_IMAGES[LOCOPANI_CustomCardSelection])
if not image then
v174:Notify("Edite o ID da imagem no bloco LOCOPANI_CUSTOM_CARD_IMAGES do script.")
end
else
LOCOPANI_StopCustomCardWatcher()
LOCOPANI_RestoreCustomCardImages()
end
end,
})
local LOCOPANI_CustomCardNames = {}
for name in pairs(LOCOPANI_CUSTOM_CARD_IMAGES) do
table.insert(LOCOPANI_CustomCardNames, name)
end
table.sort(LOCOPANI_CustomCardNames)
v546.PlayerCardGroup:AddDropdown("customcardimageselect", {
Values = LOCOPANI_CustomCardNames,
Default = LOCOPANI_CustomCardSelection,
Text = "Imagem do Card",
Callback = function(value)
if value and LOCOPANI_CUSTOM_CARD_IMAGES[value] then
LOCOPANI_CustomCardSelection = value
if LOCOPANI_CustomCardEnabled then
local playerGui = localPlayer2:FindFirstChildOfClass("PlayerGui")
local interface = playerGui and playerGui:FindFirstChild("Interface")
local persistent = interface and interface:FindFirstChild("Persistent")
if persistent then
for _, frame in ipairs(persistent:GetChildren()) do
LOCOPANI_ApplyCustomCardToFrame(frame)
end
end
end
end
end,
})
end)
v546.PlayerCardGroup:AddDropdown("cardselect", {
Values = v210,
Default = v210[1] or "UltimateChampionPlayerCard",
Text = "Select Player Card",
Callback = function(value158)
if value158 then
v207 = value158
_G.PlayerCard.Apply(value158)
v174:Notify("Selected Card: " .. value158)
end
end,
})
v546.PlayerCardGroup:AddToggle("playercard", {
Text = "PlayerCard Changer",
Tooltip = "Change player card",
Default = false,
Callback = function(value159)
v206 = value159
pcall(function()
if v451 and v451.mark then
v451.mark("PlayerCard", value159)
end
end)
if value159 then
f58()
elseif not v238.CardEnabled then
f57()
end
end,
})
do
local function updateCardPool(selected)
local requested, pool = {}, {}
if type(selected) == "string" then
requested[selected] = true
elseif type(selected) == "table" then
for key, value in pairs(selected) do
if type(key) == "string" and value == true then requested[key] = true
elseif type(key) == "number" and type(value) == "string" then requested[value] = true end
end
end
local count = 0
for _, name in ipairs(v210 or {}) do
if requested[name] and not pool[name] then
pool[name] = true
count = count + 1
end
end
LOCOPANI_RandomPool.PlayerCard = pool
return count
end
local function refreshRandomCard()
local chosen = f50("PlayerCard")
if chosen then
v207 = chosen
v174:Notify("Random Card: " .. chosen)
end
end
v546.PlayerCardGroup:AddToggle("randomcard", {
Text = "Random Card",
Tooltip = "Sorteia um dos cards favoritos quando o card for aplicado. Sem favoritos, usa todos.",
Default = false,
Callback = function(value160)
v238.CardEnabled = value160 == true
if v238.CardEnabled then
local dropdown = options and options.randomcardpool
if dropdown then updateCardPool(dropdown.Value) end
refreshRandomCard()
f58()
elseif not v206 then
f57()
end
end,
})
v546.PlayerCardGroup:AddDropdown("randomcardpool", {
Values = v210,
Default = {},
Multi = true,
Text = "Cards favoritos para sorteio (vazio = todos)",
Callback = function(selected)
local count = updateCardPool(selected)
if v238.CardEnabled then
refreshRandomCard()
f58()
end
v174:Notify(count > 0 and ("Random Card: " .. tostring(count) .. " favorito(s)") or "Random Card: todos os cards")
end,
})
end
v545.Visuals:AddRightGroupbox("Title Changer"):AddToggle("titleunlock", {
Text = "Title Changer",
Tooltip = "Change title",
Default = false,
Callback = function(value161) v451.mark("Title", value161) end,
})
v546.BallSkinGroup = v545.Visuals:AddLeftGroupbox("Ball Changer")
v546.BallSkinGroup:AddDropdown("ballskinselect", {
Values = v212,
Default = v212[1] or "ClassicBall",
Text = "Select Ball Skin",
Callback = function(value162)
if value162 then
ball = value162
v174:Notify("Selected Ball Skin: " .. value162)
end
end,
})
v546.BallSkinGroup:AddToggle("autoapplyball", {
Text = "Auto Apply Ball",
Tooltip = "Automatically apply selected ball skin",
Default = false,
Callback = function(value163)
v220 = value163
f108()
v451.mark("Ball", value163)
end,
})
v546.BallSkinGroup:AddToggle("randomball", {
Text = "Random Ball",
Tooltip = "Pick random ball when ball spawns",
Default = false,
Callback = function(value164) v238.BallEnabled = value164 end,
})
v546.BallSkinGroup:AddDropdown("randomballpool", {
Values = v212,
Default = {},
Multi = true,
Text = "Random Ball: bolas sorteadas (vazio = todas)",
Callback = function(selected)
local pool = {}
if type(selected) == "table" then
for key, value in pairs(selected) do
if type(key) == "string" and value == true then pool[key] = true
elseif type(key) == "number" and type(value) == "string" then pool[value] = true end
end
end
LOCOPANI_RandomPool.Ball = pool
end,
})
v546.VisualLevelGroup = v545.Visuals:AddRightGroupbox("Visual Level")
v546.VisualLevelGroup:AddInput("visuallevelvalue", {
Default = "1000",
Text = "Displayed Level",
Placeholder = "1000",
Callback = function(value167)
local numeric = tonumber(value167)
if numeric and numeric >= 0 then
LOCOPANI_VisualLevel.Value = tostring(math.floor(numeric))
if LOCOPANI_VisualLevel.Enabled then
LOCOPANI_VisualLevel:SetEnabled(false)
LOCOPANI_VisualLevel:SetEnabled(true)
end
end
end,
})
v546.VisualLevelGroup:AddToggle("visuallevel", {
Text = "Change Level (Visual Only)",
Tooltip = "Changes level text locally in your interface only; it does not change the real account level.",
Default = false,
Callback = function(value168)
LOCOPANI_VisualLevel:SetEnabled(value168)
v174:Notify(value168 and ("Visual level set to " .. LOCOPANI_VisualLevel.Value) or "Visual level disabled")
end,
})
v546.VisualLevelGroup:AddButton({
Text = "Apply Visual Level",
Func = function()
if LOCOPANI_VisualLevel.Enabled then
LOCOPANI_VisualLevel:SetEnabled(false)
LOCOPANI_VisualLevel:SetEnabled(true)
v174:Notify("Visual level applied: " .. LOCOPANI_VisualLevel.Value)
else
v174:Notify("Enable Change Level (Visual Only) first")
end
end,
})
v546.VisualLevelGroup:AddInput("visualstreakvalue", {
Default = "0",
Text = "Displayed Streak",
Placeholder = "0",
Callback = function(value)
local numeric = tonumber(value)
if numeric and numeric >= 0 then
LOCOPANI_VisualStreak.Value = tostring(math.floor(numeric))
if LOCOPANI_VisualStreak.Enabled then
LOCOPANI_VisualStreak:SetEnabled(false)
LOCOPANI_VisualStreak:SetEnabled(true)
end
end
end,
})
v546.VisualLevelGroup:AddToggle("visualstreak", {
Text = "Streak Change (Visual Only)",
Tooltip = "Changes streak text locally only; it does not change real wins or level.",
Default = false,
Callback = function(value)
LOCOPANI_VisualStreak:SetEnabled(value)
v174:Notify(value and ("Visual streak set to " .. LOCOPANI_VisualStreak.Value) or "Visual streak disabled")
end,
})
v546.VisualLevelGroup:AddButton({
Text = "Apply Visual Streak",
Func = function()
if LOCOPANI_VisualStreak.Enabled then
LOCOPANI_VisualStreak:SetEnabled(false)
LOCOPANI_VisualStreak:SetEnabled(true)
v174:Notify("Visual streak applied: " .. LOCOPANI_VisualStreak.Value)
else
v174:Notify("Enable Streak Change (Visual Only) first")
end
end,
})
v546.JerseyGroup = v545.Visuals:AddRightGroupbox("Jersey Changer")
v546.JerseyGroup:AddDropdown("jerseyselect", {
Values = v211,
Default = v211[1] or "DragonTuxedoJersey",
Text = "Select Jersey",
Callback = function(value165)
if value165 then
jersey = value165
v418 = nil
v174:Notify("Selected Jersey: " .. value165)
end
end,
})
v546.JerseyGroup:AddToggle("unlockalljerseysinventory", {
Text = "Unlock All Jerseys in Inventory",
Tooltip = "Shows all jerseys in the local Misc inventory view only. Does not equip them or grant server ownership.",
Default = false,
Callback = function(enabled)
v451.unlockAllJerseys = enabled == true
pcall(function()
if v451 and v451.mark then
v451.mark("Jersey", enabled == true)
end
end)
end,
})
v546.JerseyGroup:AddToggle("autoapplyjersey", {
Text = "Auto Apply Jersey",
Tooltip = "Automatically apply the selected jersey to your character (visual only).",
Default = false,
Callback = function(value166)
v219 = value166
f105(jersey)
end,
})
do
local jerseyNumberValue = "10"
local jerseyNumberEnabled = false
local jerseyNumberRespawnConnection
local function removeJerseyNumber(character)
character = character or (localPlayer2 and localPlayer2.Character)
local roots = {}
if character then table.insert(roots, character) end
local playerGui = localPlayer2 and localPlayer2:FindFirstChildOfClass("PlayerGui")
if playerGui then table.insert(roots, playerGui) end
for _, root in ipairs(roots) do
for _, guiName in ipairs({"LOCOPANI_JerseyNumberFront", "LOCOPANI_JerseyNumberBack"}) do
local gui = root:FindFirstChild(guiName, true)
while gui do
gui:Destroy()
gui = root:FindFirstChild(guiName, true)
end
end
end
end
local function applyJerseyNumber()
local character = localPlayer2 and localPlayer2.Character
if not character then
v174:Notify("Personagem ainda não carregou.")
return false
end
local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
if not torso or not torso:IsA("BasePart") then
v174:Notify("Não foi possível encontrar o torso do personagem.")
return false
end
local number = tostring(jerseyNumberValue or ""):gsub("%s+", "")
if number == "" or not number:match("^%d%d?%d?$") then
v174:Notify("Digite um número de camisa de 0 a 999.")
return false
end
removeJerseyNumber(character)
local function createNumberGui(guiName, face)
local surface = Instance.new("SurfaceGui")
surface.Name = guiName
surface.Adornee = torso
surface.Face = face
surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
surface.PixelsPerStud = 100
surface.AlwaysOnTop = true
surface.LightInfluence = 0
local label = Instance.new("TextLabel")
label.Name = "Number"
label.BackgroundTransparency = 1
label.Size = UDim2.new(0.72, 0, 0.42, 0)
label.Position = UDim2.new(0.14, 0, 0.31, 0)
label.Font = Enum.Font.GothamBlack
label.Text = number
label.TextScaled = true
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.TextStrokeColor3 = Color3.fromRGB(20, 20, 20)
label.TextStrokeTransparency = 0.15
label.Parent = surface
local playerGui = localPlayer2:FindFirstChildOfClass("PlayerGui")
surface.Parent = playerGui or character
end
createNumberGui("LOCOPANI_JerseyNumberFront", Enum.NormalId.Front)
createNumberGui("LOCOPANI_JerseyNumberBack", Enum.NormalId.Back)
v174:Notify("Número de camisa aplicado: " .. number)
return true
end
v546.JerseyNumberGroup = v545.Visuals:AddRightGroupbox("Jersey Number")
v546.JerseyNumberGroup:AddInput("jerseynumbervalue", {
Text = "Número da camisa",
Default = "10",
Placeholder = "0 a 999",
Numeric = true,
Finished = true,
Callback = function(value)
jerseyNumberValue = tostring(value or "")
end,
})
v546.JerseyNumberGroup:AddToggle("jerseynumberenabled", {
Text = "Ativar número personalizado",
Tooltip = "Mostra o número na frente e nas costas do seu personagem (visual local).",
Default = false,
Callback = function(enabled)
jerseyNumberEnabled = enabled == true
if jerseyNumberEnabled then
applyJerseyNumber()
else
removeJerseyNumber()
end
end,
})
v546.JerseyNumberGroup:AddButton({
Text = "Aplicar número",
Func = function()
local toggle = toggles.jerseynumberenabled
if toggle and toggle.SetValue then
if not toggle.Value then
toggle:SetValue(true)
else
jerseyNumberEnabled = true
applyJerseyNumber()
end
else
jerseyNumberEnabled = true
applyJerseyNumber()
end
end,
})
v546.JerseyNumberGroup:AddButton({
Text = "Restaurar camisa",
Func = function()
jerseyNumberEnabled = false
removeJerseyNumber()
local toggle = toggles.jerseynumberenabled
if toggle and toggle.SetValue and toggle.Value then
toggle:SetValue(false)
end
v174:Notify("Número personalizado removido.")
end,
})
if jerseyNumberRespawnConnection then
pcall(function() jerseyNumberRespawnConnection:Disconnect() end)
end
jerseyNumberRespawnConnection = localPlayer2.CharacterAdded:Connect(function(character)
task.wait(1)
if jerseyNumberEnabled and character and character.Parent then
pcall(applyJerseyNumber)
end
end)
end
v546.MiscFFlagsGroup = v545.Misc:AddLeftGroupbox("FFlags Applier")
v546.MiscFFlagsGroup:AddTextBox("fflagsbox", {
Text = "Fflags JSON (risky)",
Placeholder = '{ "DFIntTaskSchedulerTargetFps": "9999" }',
Height = 170,
Default = "",
})
v546.MiscFFlagsGroup:AddButton({
Text = "Apply FFlags",
Func = function()
local GetValue = options.fflagsbox:GetValue()
if GetValue == "" then
v174:Notify("Paste some JSON first")
return
end
v336.apply(GetValue)
end,
})
v546.MiscFFlagsGroup:AddButton({
Text = "Load Example",
Func = function()
options.fflagsbox:SetValue(v336.example())
v174:Notify("Example loaded")
end,
})
v546.MiscFFlagsGroup:AddButton({
Text = "Clear",
Func = function() options.fflagsbox:SetValue("") end,
})
v546.MiscStyleGroup = v545.Misc:AddLeftGroupbox("Auto Style Spin")
v546.MiscStyleGroup:AddToggle("autostyle", {
Text = "Auto Style Spin",
Tooltip = "Auto spin until target style obtained",
Default = false,
Callback = function(value167)
v213 = value167
if value167 then
f130()
end
end,
})
v546.MiscStyleGroup:AddDropdown("spintype", {
Values = { "Normal", "Lucky" },
Default = "Normal",
Text = "Spin Type",
Callback = function(value168) v217 = value168 end,
})
v546.MiscStyleGroup:AddInput("targetstyle", {
Default = "",
Text = "Target Style (Type manually)",
Placeholder = "Sanju",
Callback = function(value169) v215 = { value169 } end,
})
v546.MiscStyleGroup:AddDropdown("stylelist", {
Values = {
"Ronin", "Hidari", "Jinko", "Timeskip Hinto", "Timeskip Kyamo", "Akuto", "Taichou", "Sanju",
"Mikage", "Kazana", "Timeskip Okazu", "Kisuki", "Bakuri", "Kyamo", "Okazu", "Hirakumi",
"Kozai", "Azmei", "Uchikai", "Yokai", "Yogan", "Sazuroku", "Kyoshin", "Yomosuke", "Oyatsu",
"Tsuchiro", "Imaezi", "Tonkura", "Ninyoku", "Hinto", "Hakochi", "Yakisukai", "Sagumi",
"Koshoti",
},
Default = "Ronin",
Text = "Style List (Select to auto-fill)",
Callback = function(value170)
options.targetstyle:SetValue(value170)
v215 = { value170 }
end,
})
v546.MiscAbilityGroup = v545.Misc:AddRightGroupbox("Auto Ability Spin")
v546.MiscAbilityGroup:AddToggle("autoabilityspin", {
Text = "Auto Ability Spin",
Tooltip = "Auto spin until target ability obtained",
Default = false,
Callback = function(value171)
v214 = value171
if value171 then
f118()
end
end,
})
v546.MiscAbilityGroup:AddDropdown("abilityspintype", {
Values = { "Normal", "Lucky" },
Default = "Normal",
Text = "Ability Spin Type",
Callback = function(value172) v218 = value172 end,
})
v546.MiscAbilityGroup:AddInput("targetability", {
Default = "",
Text = "Target Ability (Type manually)",
Placeholder = "Shield Breaker",
Callback = function(value173) v216 = { value173 } end,
})
v546.MiscAbilityGroup:AddDropdown("abilitylist", {
Values = {
"Shield Breaker", "Magnetic Pull", "Lead Feet", "Extra Touch", "Godly", "Redirection Jump",
"Curve Spike", "Divine Strength", "Legendary", "Steel Block", "Zero Gravity Set", "Rare",
"Boom Jump", "Moonball", "Common", "Super Sprint", "Team Spirit", "Rolling Thunder",
},
Default = "Shield Breaker",
Text = "Ability List (Select to auto-fill)",
Callback = function(value174)
options.targetability:SetValue(value174)
v216 = { value174 }
end,
})
v546.MiscShopGroup = v545.Misc:AddRightGroupbox("Shop")
v546.MiscShopGroup:AddButton({
Text = "Buy Emote",
Func = function()
local RF_4 = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.PackService.RF
if RF_4 then
local Open = RF_4:FindFirstChild("Open")
if Open then
Open:InvokeServer("Emote1")
end
end
end,
})
v546.MiscShopGroup:AddButton({
Text = "Buy Effect",
Func = function()
local RF_5 = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.PackService.RF
if RF_5 then
local Open_2 = RF_5:FindFirstChild("Open")
if Open_2 then
Open_2:InvokeServer("ScoreEffect1")
end
end
end,
})
v546.MiscShopGroup:AddButton({
Text = "Buy Extreme Ball",
Func = function()
local RF_6 = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.PackService.RF
if RF_6 then
local Open_3 = RF_6:FindFirstChild("Open")
if Open_3 then
Open_3:InvokeServer("Extreme")
end
end
end,
})
v546.MiscShopGroup:AddButton({
Text = "Buy Medium Ball",
Func = function()
local RF_7 = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.PackService.RF
if RF_7 then
local Open_4 = RF_7:FindFirstChild("Open")
if Open_4 then
Open_4:InvokeServer("Medium")
end
end
end,
})
v546.MiscShopGroup:AddButton({
Text = "Buy Basic Ball",
Func = function()
local RF_8 = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.PackService.RF
if RF_8 then
local Open_5 = RF_8:FindFirstChild("Open")
if Open_5 then
Open_5:InvokeServer("Basic")
end
end
end,
})
v546.MiscClaimGroup = v545.Misc:AddRightGroupbox("Claim Rewards")
v546.MiscClaimGroup:AddButton({
Text = "Claim Level Rewards",
Func = function()
local LevelService = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.LevelService
if LevelService then
local RF_9 = LevelService:FindFirstChild("RF")
if RF_9 then
local ClaimLevelRewards = RF_9:FindFirstChild("ClaimLevelRewards")
if ClaimLevelRewards then
ClaimLevelRewards:InvokeServer()
end
end
end
end,
})
v546.MiscClaimGroup:AddButton({
Text = "Claim Quest Rewards",
Func = function()
local QuestService = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.QuestService
if QuestService then
local RF_10 = QuestService:FindFirstChild("RF")
if RF_10 then
local ClaimAll = RF_10:FindFirstChild("ClaimAll")
if ClaimAll then
ClaimAll:InvokeServer(true)
end
end
end
end,
})
do
v546.MiscClaimGroup:AddButton({
Text = "Redeem All Codes",
Func = function()
local function f131()
local v553, v554 = pcall(function()
return httpGet("https://beebom.com/haikyuu-legends-codes/")
end)
if not v553 or not v554 then
return {}
else
local v555 = {}
local v556 = {}
for match in string.gmatch(v554, [[
[^
]+]]) do
if string.find(match, "(NEW)") then
local StringMatch_2 = string.match(match, "(%u+[%u%d_]+)")
if StringMatch_2 and not v556[StringMatch_2] then
v556[StringMatch_2] = true
table.insert(v555, StringMatch_2)
end
end
if #v555 >= 3 then
break
end
end
return v555
end
end
local f131_2 = f131()
if #f131_2 > 0 then
for key23, value175 in pairs(f131_2) do
local CodeService = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.CodeService
if CodeService then
local RF_11 = CodeService:FindFirstChild("RF")
if RF_11 then
local Redeem = RF_11:FindFirstChild("Redeem")
if Redeem then
Redeem:InvokeServer(value175)
end
end
end
task.wait(0.01)
end
end
end,
})
v546.GameJoinGroup = v545.GameJoin:AddLeftGroupbox("Game Modes")
for index90, value176 in ipairs({
{ "Chaos Mode", "ChaosMode" }, { "1v1 Mini Map", "OnesMini" }, { "2v2 Ranked", "Twos" },
{ "3v3 Ranked", "Threes" }, { "4v4 Ranked", "Fours" }, { "6v6 Ranked", "Sixes" },
{ "Training", "Training" },
}) do
local Value176 = value176
v546.GameJoinGroup:AddButton({
Text = Value176[1],
Func = function()
v174:Notify("Joining " .. Value176[1] .. "...")
local RF_12 = replicatedStorage.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.PartyService.RF
local requestTeleport
if RF_12 then
requestTeleport = RF_12:FindFirstChild("RequestTeleport")
if requestTeleport then
pcall(function()
requestTeleport:InvokeServer(Value176[2])
v174:Notify("Joined " .. Value176[1] .. "!")
end)
end
end
end,
})
end
local AddLeftGroupbox = v545["UI Settings"]:AddLeftGroupbox("Menu")
do
local I18N = ((type(getgenv) == "function" and getgenv()) or _G).LOCOPANI_I18N
if I18N then
AddLeftGroupbox:AddDropdown("LOCOPANILanguage", {
Values = I18N.GetDisplayNames(),
Default = I18N.GetDisplayName(I18N.Lang),
Text = I18N.T("Idioma"),
Callback = function(value)
local code = I18N.CodeFromDisplay(value)
if code and code ~= I18N.Lang then
I18N.SetLanguage(code)
pcall(function() v174:Notify(I18N.T("Idioma alterado.")) end)
end
end,
})
AddLeftGroupbox:AddDivider()
end
end
AddLeftGroupbox:AddToggle("KeybindMenuOpen", {
Default = v174.KeybindFrame.Visible,
Text = "Open Keybind Menu",
Callback = function(value177) v174.KeybindFrame.Visible = value177 end,
})
AddLeftGroupbox:AddDropdown("NotificationSide", {
Values = { "Left", "Right" },
Default = "Right",
Text = "Notification Side",
Callback = function(value178) v174:SetNotifySide(value178) end,
})
AddLeftGroupbox:AddDropdown("DPIDropdown", {
Values = { "50%", "75%", "100%", "125%", "150%", "175%", "200%" },
Default = "100%",
Text = "DPI Scale",
Callback = function(value179) v174:SetDPIScale((tonumber((value179:gsub("%%", ""))))) end,
})
AddLeftGroupbox:AddSlider("UICornerSlider", {
Text = "Corner Radius",
Default = v174.CornerRadius,
Min = 0,
Max = 20,
Rounding = 0,
Callback = function(value180) LOCOPANIHUBWindow:SetCornerRadius(value180) end,
})
AddLeftGroupbox:AddDivider()
AddLeftGroupbox:AddLabel("Menu bind"):AddKeyPicker("MenuKeybind", {
Default = "RightShift",
NoUI = true,
Text = "Menu keybind",
})
AddLeftGroupbox:AddButton("Unload", function() v174:Unload() end)
v174.ToggleKeybind = options.MenuKeybind
end
LOCOPANI_BuildConfigUI(v174, LOCOPANI_RAY_WINDOW, LOCOPANI_RayControl, LOCOPANI_ARGON)
do
v174:SetConfigFolder("LOCOPANI")
pcall(function() v174:LoadAutoloadConfig() end)
v174:Notify("BANANA STORE Loaded Successfully! UPDATE V2.3")
pcall(function() LOCOPANI_ARGON:Notify({ Title = "BANANA STORE", Content = "BANANA STORE carregado com sucesso! UPDATE V2.3", Duration = 3 }) end)
end
do
local window = LOCOPANI_RAY_WINDOW and LOCOPANI_RAY_WINDOW._window
if window and window.Sidebar and window.Tabs then
local searchBox
for _, item in ipairs(window.Sidebar:GetDescendants()) do
if item:IsA("TextBox") and item.PlaceholderText == "Search this tab" then
searchBox = item
break
end
end
if searchBox then
searchBox.PlaceholderText = "Buscar em todas as categorias"
local sidebar = window.Sidebar
local resultPanel = Instance.new("Frame")
resultPanel.Name = "LOCOPANI_GlobalSearchResults"
resultPanel.BackgroundColor3 = Color3.fromRGB(17, 12, 27)
resultPanel.BackgroundTransparency = 0.06
resultPanel.BorderSizePixel = 0
resultPanel.Position = UDim2.fromOffset(12, 114)
resultPanel.Size = UDim2.new(1, -24, 1, -174)
resultPanel.Visible = false
resultPanel.ZIndex = 40
resultPanel.ClipsDescendants = true
resultPanel.Parent = sidebar
local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 10)
panelCorner.Parent = resultPanel
local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(147, 92, 255)
panelStroke.Transparency = 0.45
panelStroke.Thickness = 1
panelStroke.Parent = resultPanel
local resultsScroll = Instance.new("ScrollingFrame")
resultsScroll.Name = "Results"
resultsScroll.Active = true
resultsScroll.BackgroundTransparency = 1
resultsScroll.BorderSizePixel = 0
resultsScroll.Position = UDim2.fromOffset(5, 5)
resultsScroll.Size = UDim2.new(1, -10, 1, -10)
resultsScroll.CanvasSize = UDim2.fromOffset(0, 0)
resultsScroll.ScrollBarThickness = 2
resultsScroll.ScrollBarImageColor3 = Color3.fromRGB(165, 110, 255)
resultsScroll.ZIndex = 41
resultsScroll.Parent = resultPanel
local resultLayout = Instance.new("UIListLayout")
resultLayout.Padding = UDim.new(0, 5)
resultLayout.SortOrder = Enum.SortOrder.LayoutOrder
resultLayout.Parent = resultsScroll
resultLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
resultsScroll.CanvasSize = UDim2.fromOffset(0, resultLayout.AbsoluteContentSize.Y + 8)
end)
window._LOCOPANI_ClearSearchResults = function()
for _, child in ipairs(resultsScroll:GetChildren()) do
if child:IsA("TextButton") or child:IsA("TextLabel") then child:Destroy() end
end
end
window._LOCOPANI_MakeSearchResultLabel = function(textValue, order)
local label = Instance.new("TextLabel")
label.BackgroundTransparency = 1
label.LayoutOrder = order
label.Size = UDim2.new(1, -8, 0, 38)
label.Font = Enum.Font.Gotham
label.Text = textValue
label.TextColor3 = Color3.fromRGB(175, 164, 197)
label.TextSize = 11
label.TextWrapped = true
label.ZIndex = 42
label.Parent = resultsScroll
end
window._LOCOPANI_RebuildSearchResults = function(query)
window._LOCOPANI_ClearSearchResults()
query = tostring(query or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
resultPanel.Visible = query ~= ""
if query == "" then return end
local count = 0
for _, tab in ipairs(window.Tabs) do
for _, section in ipairs(tab._sections or {}) do
for _, element in ipairs(section.Elements or {}) do
local name = tostring(element.Name or "Option")
local sectionName = tostring(section.Name or "")
local tabName = tostring(tab.Name or "")
local searchable = (name .. " " .. sectionName .. " " .. tabName):lower()
if searchable:find(query, 1, true) then
count += 1
if count <= 35 then
local button = Instance.new("TextButton")
button.Name = "LOCOPANI_SearchResult"
button.AutoButtonColor = false
button.BackgroundColor3 = Color3.fromRGB(35, 25, 51)
button.BackgroundTransparency = 0.12
button.BorderSizePixel = 0
button.LayoutOrder = count
button.Size = UDim2.new(1, -4, 0, 43)
button.Text = ""
button.ZIndex = 43
button.Parent = resultsScroll
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 7)
corner.Parent = button
local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(8, 3)
title.Size = UDim2.new(1, -16, 0, 19)
title.Font = Enum.Font.GothamMedium
title.Text = name
title.TextColor3 = Color3.fromRGB(245, 240, 255)
title.TextSize = 11
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextTruncate = Enum.TextTruncate.AtEnd
title.ZIndex = 44
title.Parent = button
local detail = Instance.new("TextLabel")
detail.BackgroundTransparency = 1
detail.Position = UDim2.fromOffset(8, 21)
detail.Size = UDim2.new(1, -16, 0, 16)
detail.Font = Enum.Font.Gotham
detail.Text = tabName .. "  /  " .. sectionName
detail.TextColor3 = Color3.fromRGB(170, 148, 206)
detail.TextSize = 9
detail.TextXAlignment = Enum.TextXAlignment.Left
detail.TextTruncate = Enum.TextTruncate.AtEnd
detail.ZIndex = 44
detail.Parent = button
button.MouseEnter:Connect(function() button.BackgroundTransparency = 0 end)
button.MouseLeave:Connect(function() button.BackgroundTransparency = 0.12 end)
button.MouseButton1Click:Connect(function()
resultPanel.Visible = false
searchBox.Text = ""
for _, otherTab in ipairs(window.Tabs) do
pcall(function() otherTab:_filter("") end)
end
window:_select(tab)
task.delay(0.28, function()
if element.Root and element.Root.Parent and tab.Page then
local y = element.Root.AbsolutePosition.Y - tab.Page.AbsolutePosition.Y + tab.Page.CanvasPosition.Y - 12
tab.Page.CanvasPosition = Vector2.new(0, math.max(0, y))
end
end)
end)
end
end
end
end
end
if count == 0 then
window._LOCOPANI_MakeSearchResultLabel("Nenhuma opção encontrada.", 1)
elseif count > 35 then
window._LOCOPANI_MakeSearchResultLabel("Mostrando 35 de " .. tostring(count) .. " resultados.", 36)
end
end
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
window._LOCOPANI_RebuildSearchResults(searchBox.Text)
end)
searchBox.FocusLost:Connect(function()
if searchBox.Text == "" then resultPanel.Visible = false end
end)
end
end
end
-- Cursor lock is managed by the native Roblox camera.
