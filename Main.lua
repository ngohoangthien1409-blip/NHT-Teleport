
-- NHT TELEPORT SUPER GOD V9
-- ONE LOCALSCRIPT
-- Place in StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local config = {
    Mode = "Smooth",
    Speed = 120,
    RainbowSpeed = 0.7,
    AutoExecute = true
}

local defaults = table.clone(config)
local slots = {}
local selected = 1
local busy = false
local cooldown = false
local hue = 0

local function character()
    local c = player.Character
    if not c then return end
    local h = c:FindFirstChildOfClass("Humanoid")
    local r = c:FindFirstChild("HumanoidRootPart")
    if not h or not r or h.Health <= 0 then return end
    return c,h,r
end

local gui = Instance.new("ScreenGui")
gui.Name = "NHT_Teleport_V9"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(o,n)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0,n or 9)
    c.Parent = o
end

local function outline(o)
    local s = Instance.new("UIStroke")
    s.Thickness = 2
    s.Parent = o
    return s
end

local function label(parent,text,size,pos,ts)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Size = size
    l.Position = pos
    l.Text = text
    l.TextColor3 = Color3.new(1,1,1)
    l.TextStrokeTransparency = 0.5
    l.Font = Enum.Font.GothamBold
    l.TextSize = ts or 12
    l.Parent = parent
    return l
end

local function button(parent,text,size,pos)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = pos
    b.BackgroundColor3 = Color3.fromRGB(37,39,52)
    b.TextColor3 = Color3.new(1,1,1)
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.Parent = parent
    corner(b,8)
    outline(b)
    return b
end

local function textbox(parent,text,size,pos)
    local t = Instance.new("TextBox")
    t.Size = size
    t.Position = pos
    t.BackgroundColor3 = Color3.fromRGB(37,39,52)
    t.TextColor3 = Color3.new(1,1,1)
    t.Text = text
    t.ClearTextOnFocus = false
    t.Font = Enum.Font.GothamBold
    t.TextSize = 12
    t.Parent = parent
    corner(t,8)
    return t
end

-- ICON
local icon = button(gui,"⚡",UDim2.fromOffset(48,48),
    UDim2.new(0,15,0.4,0))
icon.TextSize = 25
local iconStroke = icon:FindFirstChildOfClass("UIStroke")

-- MAIN
local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(310,390)
panel.Position = UDim2.new(0,75,0.25,0)
panel.BackgroundColor3 = Color3.fromRGB(18,20,29)
panel.Parent = gui
corner(panel,13)
local panelStroke = outline(panel)

local top = Instance.new("Frame")
top.Size = UDim2.new(1,0,0,42)
top.BackgroundColor3 = Color3.fromRGB(29,31,43)
top.Parent = panel
corner(top,12)

label(top,"NHT TELEPORT V9",
    UDim2.new(1,-75,1,0),UDim2.fromOffset(10,0),14)

local minimize = button(top,"—",UDim2.fromOffset(28,27),
    UDim2.new(1,-64,0,7))
local close = button(top,"×",UDim2.fromOffset(28,27),
    UDim2.new(1,-32,0,7))

local body = Instance.new("Frame")
body.BackgroundTransparency = 1
body.Position = UDim2.fromOffset(10,49)
body.Size = UDim2.new(1,-20,1,-58)
body.Parent = panel

label(body,"CHỌN SLOT VỊ TRÍ",
    UDim2.new(1,0,0,20),UDim2.fromOffset(0,0),11)

local slotButtons = {}

local function refreshSlots()
    for i,b in ipairs(slotButtons) do
        local saved = slots[i] ~= nil
        b.Text = (selected == i and "▶ " or "") ..
            "SLOT "..i.."  •  "..(saved and "ĐÃ LƯU" or "TRỐNG")
        b.BackgroundColor3 = selected == i
            and Color3.fromRGB(75,45,120)
            or Color3.fromRGB(37,39,52)
    end
end

for i=1,3 do
    local b = button(body,"SLOT "..i,
        UDim2.new(1,0,0,30),
        UDim2.fromOffset(0,22+(i-1)*36))
    slotButtons[i] = b

    b.MouseButton1Click:Connect(function()
        selected = i
        refreshSlots()
    end)
end

local savePosition = button(body,"SAVE POSITION",
    UDim2.new(0.49,0,0,31),UDim2.fromOffset(0,133))

local tpButton = button(body,"TELEPORT",
    UDim2.new(0.49,0,0,31),UDim2.new(0.51,0,0,133))
tpButton.BackgroundColor3 = Color3.fromRGB(83,45,135)

label(body,"CHẾ ĐỘ",
    UDim2.new(0.4,0,0,25),UDim2.fromOffset(0,172),11)

local modeButton = button(body,"SMOOTH",
    UDim2.new(0.55,0,0,28),UDim2.new(0.45,0,0,170))

label(body,"TỐC ĐỘ TELEPORT (20 - 1000)",
    UDim2.new(1,0,0,20),UDim2.fromOffset(0,205),11)

local speedBox = textbox(body,"120",
    UDim2.new(1,0,0,29),UDim2.fromOffset(0,226))

local settingsButton = button(body,"⚙ SETTINGS",
    UDim2.new(1,0,0,29),UDim2.fromOffset(0,263))

local status = label(body,"Sẵn sàng.",
    UDim2.new(1,0,0,25),UDim2.fromOffset(0,298),10)

local function message(t)
    status.Text = t
end

-- SETTINGS
local settingsFrame = Instance.new("Frame")
settingsFrame.Size = UDim2.new(1,-20,0,205)
settingsFrame.Position = UDim2.new(0,10,1,-210)
settingsFrame.BackgroundColor3 = Color3.fromRGB(25,27,38)
settingsFrame.Visible = false
settingsFrame.Parent = panel
corner(settingsFrame,10)
outline(settingsFrame)

label(settingsFrame,"NHT SETTINGS",
    UDim2.new(1,0,0,25),UDim.fromOffset(0,3),13)

local autoButton = button(settingsFrame,
    "AUTO EXECUTE: ON",
    UDim2.new(1,-16,0,27),UDim.fromOffset(8,31))

label(settingsFrame,"RAINBOW SPEED",
    UDim2.new(0.5,0,0,25),UDim.fromOffset(8,62),10)

local rainbowBox = textbox(settingsFrame,"0.7",
    UDim2.new(0.42,0,0,25),UDim.new(0.55,0,0,62))

local saveConfig = button(settingsFrame,"SAVE CONFIG",
    UDim2.new(0.48,0,0,28),UDim.fromOffset(8,94))

local loadConfig = button(settingsFrame,"LOAD CONFIG",
    UDim2.new(0.48,0,0,28),UDim.new(0.52,0,0,94))

local resetConfig = button(settingsFrame,"RESET CONFIG",
    UDim2.new(1,-16,0,27),UDim2.fromOffset(8,127))

local closeSettings = button(settingsFrame,"CLOSE",
    UDim2.new(1,-16,0,25),UDim2.fromOffset(8,159))

-- SAVE POSITION
savePosition.MouseButton1Click:Connect(function()
    local c,h,r = character()
    if not r then
        message("Nhân vật chưa sẵn sàng!")
        return
    end

    slots[selected] = c:GetPivot()
    refreshSlots()
    message("Đã lưu SLOT "..selected)
end)

-- MODE
modeButton.MouseButton1Click:Connect(function()
    config.Mode = config.Mode == "Smooth"
        and "Instant" or "Smooth"
    modeButton.Text = string.upper(config.Mode)
end)

-- SPEED
speedBox.FocusLost:Connect(function()
    config.Speed = math.clamp(
        math.floor(tonumber(speedBox.Text) or 120),
        20,1000)
    speedBox.Text = tostring(config.Speed)
end)

-- TELEPORT
local function teleport(target)
    if busy or cooldown then return end

    if not target then
        message("Hãy lưu vị trí trước!")
        return
    end

    local c,h,r = character()
    if not c then
        message("Không tìm thấy nhân vật!")
        return
    end

    busy = true
    tpButton.Active = false
    tpButton.Text = "ĐANG TELEPORT..."

    local success = false

    local ok,err = pcall(function()
        if config.Mode == "Instant" then
            c:PivotTo(target)
            success = true
        else
            local start = c:GetPivot()
            local distance = (r.Position-target.Position).Magnitude
            local duration = math.clamp(
                distance/config.Speed,0.08,8)
            local started = os.clock()

            while os.clock()-started < duration do
                if player.Character ~= c or not r.Parent then
                    return
                end

                local alpha = math.clamp(
                    (os.clock()-started)/duration,0,1)

                c:PivotTo(start:Lerp(target,alpha))
                RunService.Heartbeat:Wait()
            end

            if player.Character == c and r.Parent then
                c:PivotTo(target)
                success = true
            end
        end
    end)

    if not ok then
        warn("[NHT V9]",err)
    end

    busy = false

    if success then
        cooldown = true
        for i=10,1,-1 do
            tpButton.Text = string.format("WAIT %.1fs",i/10)
            task.wait(0.1)
        end
        cooldown = false
        message("Teleport hoàn tất!")
    else
        message("Teleport chưa hoàn tất!")
    end

    tpButton.Text = "TELEPORT"
    tpButton.Active = true
end

tpButton.MouseButton1Click:Connect(function()
    teleport(slots[selected])
end)

-- CONFIG: session-only
local savedConfig

settingsButton.MouseButton1Click:Connect(function()
    settingsFrame.Visible = not settingsFrame.Visible
end)

closeSettings.MouseButton1Click:Connect(function()
    settingsFrame.Visible = false
end)

autoButton.MouseButton1Click:Connect(function()
    config.AutoExecute = not config.AutoExecute
    autoButton.Text = "AUTO EXECUTE: " ..
        (config.AutoExecute and "ON" or "OFF")
end)

rainbowBox.FocusLost:Connect(function()
    config.RainbowSpeed = math.clamp(
        tonumber(rainbowBox.Text) or 0.7,0.1,3)
    rainbowBox.Text = tostring(config.RainbowSpeed)
end)

saveConfig.MouseButton1Click:Connect(function()
    savedConfig = table.clone(config)
    message("Đã lưu cấu hình phiên này.")
end)

loadConfig.MouseButton1Click:Connect(function()
    if not savedConfig then
        message("Chưa có cấu hình!")
        return
    end

    config = table.clone(savedConfig)
    modeButton.Text = string.upper(config.Mode)
    speedBox.Text = tostring(config.Speed)
    rainbowBox.Text = tostring(config.RainbowSpeed)
    autoButton.Text = "AUTO EXECUTE: " ..
        (config.AutoExecute and "ON" or "OFF")
    message("Đã tải cấu hình.")
end)

resetConfig.MouseButton1Click:Connect(function()
    config = table.clone(defaults)
    savedConfig = nil

    modeButton.Text = "SMOOTH"
    speedBox.Text = "120"
    rainbowBox.Text = "0.7"
    autoButton.Text = "AUTO EXECUTE: ON"

    message("Đã đặt lại cấu hình.")
end)

-- MINIMIZE / REOPEN
minimize.MouseButton1Click:Connect(function()
    local minimized = body.Visible
    body.Visible = not minimized
    settingsFrame.Visible = false
    panel.Size = minimized
        and UDim2.fromOffset(310,42)
        or UDim2.fromOffset(310,390)
end)

close.MouseButton1Click:Connect(function()
    panel.Visible = false
end)

icon.MouseButton1Click:Connect(function()
    panel.Visible = not panel.Visible
end)

-- DRAG
local function draggable(handle,obj)
    local dragging = false
    local startPos,objectPos

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startPos = input.Position
            objectPos = obj.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            local delta = input.Position-startPos
            obj.Position = UDim2.new(
                objectPos.X.Scale,objectPos.X.Offset+delta.X,
                objectPos.Y.Scale,objectPos.Y.Offset+delta.Y)
        end
    end)
end

draggable(icon,icon)
draggable(top,panel)

-- RESPONSIVE
local function resize()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local v = camera.ViewportSize
    local scale = math.clamp(math.min(v.X/390,v.Y/500),0.72,1)

    local s = panel:FindFirstChildOfClass("UIScale")
        or Instance.new("UIScale")
    s.Scale = scale
    s.Parent = panel
end

resize()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
end

-- RAINBOW
RunService.RenderStepped:Connect(function(dt)
    hue = (hue+dt*config.RainbowSpeed*0.18)%1
    panelStroke.Color = Color3.fromHSV(hue,0.95,1)
    iconStroke.Color = Color3.fromHSV((hue+0.25)%1,0.95,1)
end)

-- AUTO EXECUTE
panel.Visible = config.AutoExecute

refreshSlots()
