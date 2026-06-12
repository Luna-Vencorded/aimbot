local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

-- 設定ファイルの保存名
local SAVE_FILE_NAME = "LunaHubV2_Settings.json"

-- ==========================================
-- 1. 右下の通知機能 (Luna hub)
-- ==========================================
local NotificationGui = Instance.new("ScreenGui")
NotificationGui.Name = "LunaHubNotification"
NotificationGui.ResetOnSpawn = false

-- Byfron対策: CoreGuiへの挿入を安全にハンドリング
local successNotification = pcall(function() NotificationGui.Parent = CoreGui end)
if not successNotification then 
    pcall(function() NotificationGui.Parent = player:WaitForChild("PlayerGui", 5) end) 
end

local notifyFrame = Instance.new("Frame")
notifyFrame.Size = UDim2.new(0, 250, 0, 80)
notifyFrame.Position = UDim2.new(1, 300, 1, -100)
notifyFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
notifyFrame.BackgroundTransparency = 0.2
notifyFrame.BorderSizePixel = 0
notifyFrame.Parent = NotificationGui

local notifyCorner = Instance.new("UICorner")
notifyCorner.CornerRadius = UDim.new(0, 8)
notifyCorner.Parent = notifyFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -20, 0, 25)
titleLabel.Position = UDim2.new(0, 10, 0, 5)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Luna hub"
titleLabel.TextColor3 = Color3.fromRGB(150, 150, 255)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 16
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = notifyFrame

local msgLabel = Instance.new("TextLabel")
msgLabel.Size = UDim2.new(1, -20, 0, 20)
msgLabel.Position = UDim2.new(0, 10, 0, 30)
msgLabel.BackgroundTransparency = 1
msgLabel.Text = "Universal Enhanced"
msgLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
msgLabel.Font = Enum.Font.Gotham
msgLabel.TextSize = 14
msgLabel.TextXAlignment = Enum.TextXAlignment.Left
msgLabel.Parent = notifyFrame

local discordLabel = Instance.new("TextLabel")
discordLabel.Size = UDim2.new(1, -20, 0, 20)
discordLabel.Position = UDim2.new(0, 10, 0, 50)
discordLabel.BackgroundTransparency = 1
discordLabel.Text = "join  :  https://discord.gg/RkpPF6RqEt"
discordLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
discordLabel.Font = Enum.Font.SourceSans
discordLabel.TextSize = 12
discordLabel.TextXAlignment = Enum.TextXAlignment.Left
discordLabel.Parent = notifyFrame

task.spawn(function()
    local tweenIn = TweenService:Create(notifyFrame, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Position = UDim2.new(1, -260, 1, -100)})
    tweenIn:Play()
    tweenIn.Completed:Wait()
    task.wait(3.5)
    local tweenOut = TweenService:Create(notifyFrame, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {Position = UDim2.new(1, 300, 1, -100)})
    tweenOut:Play()
    tweenOut.Completed:Wait()
    pcall(function() NotificationGui:Destroy() end)
end)


-- ==========================================
-- 2. メインGUI & 各種機能コントロール
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "UniversalFlyHubV2"
ScreenGui.ResetOnSpawn = false

-- Byfron対策: CoreGuiへの挿入を安全にハンドリング
local successMain = pcall(function() ScreenGui.Parent = CoreGui end)
if not successMain then 
    pcall(function() ScreenGui.Parent = player:WaitForChild("PlayerGui", 5) end) 
end

local MainContentHolder = Instance.new("Frame")
MainContentHolder.Name = "MainContentHolder"
MainContentHolder.Size = UDim2.new(1, 0, 1, 0)
MainContentHolder.BackgroundTransparency = 1
MainContentHolder.Parent = ScreenGui

local hubTitle = Instance.new("TextLabel")
hubTitle.Name = "HubTitle"
hubTitle.Text = "  LUNA HUB --V2"
hubTitle.Size = UDim2.new(0, 210, 0, 30)
hubTitle.Position = UDim2.new(1, -220, 0, 10)
hubTitle.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
hubTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
hubTitle.Font = Enum.Font.GothamBold
hubTitle.TextSize = 13
hubTitle.TextXAlignment = Enum.TextXAlignment.Left
hubTitle.BackgroundTransparency = 0.3
hubTitle.Parent = ScreenGui

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 4)
titleCorner.Parent = hubTitle

local toggleMinBtn = Instance.new("TextButton")
toggleMinBtn.Name = "ToggleMinBtn"
toggleMinBtn.Text = "ー"
toggleMinBtn.Size = UDim2.new(0, 25, 0, 22)
toggleMinBtn.Position = UDim2.new(1, -30, 0, 4)
toggleMinBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
toggleMinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleMinBtn.Font = Enum.Font.GothamBold
toggleMinBtn.TextSize = 12
toggleMinBtn.Parent = hubTitle

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 4)
minCorner.Parent = toggleMinBtn

local isMinimized = false
toggleMinBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        MainContentHolder.Visible = false
        toggleMinBtn.Text = "＋"
    else
        MainContentHolder.Visible = true
        toggleMinBtn.Text = "ー"
    end
end)

local function createFlyRow(name, yOffset, defaultSpeed)
    local btn = Instance.new("TextButton")
    btn.Name = name .. "Btn"
    btn.Text = name
    btn.Size = UDim2.new(0, 140, 0, 40)
    btn.Position = UDim2.new(1, -220, 0, yOffset)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.BackgroundTransparency = 0.2
    btn.Parent = MainContentHolder

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 4)
    btnCorner.Parent = btn

    local speedBox = Instance.new("TextBox")
    speedBox.Name = name .. "SpeedBox"
    speedBox.Text = tostring(defaultSpeed)
    speedBox.Size = UDim2.new(0, 65, 0, 40)
    speedBox.Position = UDim2.new(1, -75, 0, yOffset)
    speedBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    speedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    speedBox.Font = Enum.Font.GothamBold
    speedBox.TextSize = 14
    speedBox.BackgroundTransparency = 0.2
    speedBox.Parent = MainContentHolder

    local boxCorner = Instance.new("UICorner")
    boxCorner.CornerRadius = UDim.new(0, 4)
    boxCorner.Parent = speedBox

    local currentSpeed = defaultSpeed
    speedBox.FocusLost:Connect(function()
        local num = tonumber(speedBox.Text)
        if num and num > 0 then currentSpeed = num else speedBox.Text = tostring(currentSpeed) end
    end)

    return btn, speedBox, function() return currentSpeed end
end

local r15Btn, r15Box, getR15Speed = createFlyRow("R15 SuperMan-Fly", 45, 100)
local r6Btn, r6Box, getR6Speed = createFlyRow("R6 SuperMan-Fly", 90, 70)

-- Speed Hack スライダー (5〜1000)
local speedSliderContainer = Instance.new("Frame")
speedSliderContainer.Name = "SpeedSliderContainer"
speedSliderContainer.Size = UDim2.new(0, 210, 0, 40)
speedSliderContainer.Position = UDim2.new(1, -220, 0, 135)
speedSliderContainer.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
speedSliderContainer.BackgroundTransparency = 0.2
speedSliderContainer.Parent = MainContentHolder
local sc1 = Instance.new("UICorner") sc1.CornerRadius = UDim.new(0, 4) sc1.Parent = speedSliderContainer

local sliderTitle = Instance.new("TextLabel")
sliderTitle.Size = UDim2.new(1, 0, 0, 15)
sliderTitle.Position = UDim2.new(0, 8, 0, 2)
sliderTitle.BackgroundTransparency = 1
sliderTitle.Text = "Speed Hack: 16"
sliderTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
sliderTitle.Font = Enum.Font.GothamBold
sliderTitle.TextSize = 10
sliderTitle.TextXAlignment = Enum.TextXAlignment.Left
sliderTitle.Parent = speedSliderContainer

local sliderTrack = Instance.new("Frame")
sliderTrack.Size = UDim2.new(1, -20, 0, 6)
sliderTrack.Position = UDim2.new(0, 10, 0, 24)
sliderTrack.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
sliderTrack.BorderSizePixel = 0
sliderTrack.Parent = speedSliderContainer
local sc2 = Instance.new("UICorner") sc2.CornerRadius = UDim.new(1, 0) sc2.Parent = sliderTrack

local sliderFill = Instance.new("Frame")
sliderFill.Size = UDim2.new(0, 0, 1, 0)
sliderFill.BackgroundColor3 = Color3.fromRGB(150, 150, 255)
sliderFill.BorderSizePixel = 0
sliderFill.Parent = sliderTrack
local sc3 = Instance.new("UICorner") sc3.CornerRadius = UDim.new(1, 0) sc3.Parent = sliderFill

local sliderBtn = Instance.new("TextButton")
sliderBtn.Size = UDim2.new(0, 14, 0, 14)
sliderBtn.Position = UDim2.new(0, -7, 0, -4)
sliderBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sliderBtn.Text = ""
sliderBtn.Parent = sliderTrack
local sc4 = Instance.new("UICorner") sc4.CornerRadius = UDim.new(1, 0) sc4.Parent = sliderBtn

local targetWalkSpeed = 16
local isDraggingSlider = false

local function setWalkSpeedSliderValue(value)
    targetWalkSpeed = math.clamp(value, 5, 1000)
    local percentage = (targetWalkSpeed - 5) / (1000 - 5)
    sliderFill.Size = UDim2.new(percentage, 0, 1, 0)
    sliderBtn.Position = UDim2.new(percentage, -7, 0, -4)
    sliderTitle.Text = "Speed Hack: " .. targetWalkSpeed
end

local function updateSlider(input)
    local trackWidth = sliderTrack.AbsoluteSize.X
    local relativeX = math.clamp(input.Position.X - sliderTrack.AbsolutePosition.X, 0, trackWidth)
    local percentage = relativeX / trackWidth
    local computedValue = math.round(5 + (percentage * (1000 - 5)))
    setWalkSpeedSliderValue(computedValue)
end

sliderBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isDraggingSlider = true
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isDraggingSlider = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if isDraggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        updateSlider(input)
    end
end)

task.spawn(function()
    while true do
        pcall(function()
            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.WalkSpeed ~= targetWalkSpeed then
                hum.WalkSpeed = targetWalkSpeed
            end
        end)
        task.wait(0.1)
    end
end)


-- Noclip ボタン (y:180)
local isNoclip = false
local noclipBtn = Instance.new("TextButton")
noclipBtn.Name = "NoclipBtn"
noclipBtn.Text = "Noclip : OFF"
noclipBtn.Size = UDim2.new(0, 210, 0, 35)
noclipBtn.Position = UDim2.new(1, -220, 0, 180)
noclipBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
noclipBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
noclipBtn.Font = Enum.Font.GothamBold
noclipBtn.TextSize = 12
noclipBtn.BackgroundTransparency = 0.2
noclipBtn.Parent = MainContentHolder
local noclipCorner = Instance.new("UICorner") noclipCorner.CornerRadius = UDim.new(0, 4) noclipCorner.Parent = noclipBtn


-- Aimbot ボタン (Noclipの下: y:220)
local aimbotEnabled = false
local aimbotBtn = Instance.new("TextButton")
aimbotBtn.Name = "AimbotBtn"
aimbotBtn.Text = "Aimbot : OFF"
aimbotBtn.Size = UDim2.new(0, 210, 0, 35)
aimbotBtn.Position = UDim2.new(1, -220, 0, 220)
aimbotBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
aimbotBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
aimbotBtn.Font = Enum.Font.GothamBold
aimbotBtn.TextSize = 12
aimbotBtn.BackgroundTransparency = 0.2
aimbotBtn.Parent = MainContentHolder
local aimbotCorner = Instance.new("UICorner") aimbotCorner.CornerRadius = UDim.new(0, 4) aimbotCorner.Parent = aimbotBtn

local function setAimbotState(state)
    aimbotEnabled = state
    if aimbotEnabled then
        aimbotBtn.Text = "Aimbot : ON"
        aimbotBtn.BackgroundColor3 = Color3.fromRGB(30, 150, 30)
    else
        aimbotBtn.Text = "Aimbot : OFF"
        aimbotBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    end
end

aimbotBtn.MouseButton1Click:Connect(function()
    setAimbotState(not aimbotEnabled)
end)


-- Silent Aim ボタン (Aimbotの下: y:260)
local silentAimEnabled = false
local silentAimBtn = Instance.new("TextButton")
silentAimBtn.Name = "SilentAimBtn"
silentAimBtn.Text = "Silent Aim : OFF"
silentAimBtn.Size = UDim2.new(0, 210, 0, 35)
silentAimBtn.Position = UDim2.new(1, -220, 0, 260)
silentAimBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
silentAimBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
silentAimBtn.Font = Enum.Font.GothamBold
silentAimBtn.TextSize = 12
silentAimBtn.BackgroundTransparency = 0.2
silentAimBtn.Parent = MainContentHolder
local silentAimCorner = Instance.new("UICorner") silentAimCorner.CornerRadius = UDim.new(0, 4) silentAimCorner.Parent = silentAimBtn

local function setSilentAimState(state)
    silentAimEnabled = state
    if silentAimEnabled then
        silentAimBtn.Text = "Silent Aim : ON"
        silentAimBtn.BackgroundColor3 = Color3.fromRGB(30, 150, 30)
    else
        silentAimBtn.Text = "Silent Aim : OFF"
        silentAimBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    end
end

silentAimBtn.MouseButton1Click:Connect(function()
    setSilentAimState(not silentAimEnabled)
end)


-- FOV 設定スライダーContainer (Silent Aimの下: y:300)
local targetAimFov = 500

local fovSliderContainer = Instance.new("Frame")
fovSliderContainer.Name = "FovSliderContainer"
fovSliderContainer.Size = UDim2.new(0, 210, 0, 40)
fovSliderContainer.Position = UDim2.new(1, -220, 0, 300)
fovSliderContainer.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
fovSliderContainer.BackgroundTransparency = 0.2
fovSliderContainer.Parent = MainContentHolder
local fsc = Instance.new("UICorner") fsc.CornerRadius = UDim.new(0, 4) fsc.Parent = fovSliderContainer

local fovTitle = Instance.new("TextLabel")
fovTitle.Size = UDim2.new(1, 0, 0, 15)
fovTitle.Position = UDim2.new(0, 8, 0, 2)
fovTitle.BackgroundTransparency = 1
fovTitle.Text = "Aimbot FOV: 500"
fovTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
fovTitle.Font = Enum.Font.GothamBold
fovTitle.TextSize = 10
fovTitle.TextXAlignment = Enum.TextXAlignment.Left
fovTitle.Parent = fovSliderContainer

local fovTrack = Instance.new("Frame")
fovTrack.Size = UDim2.new(1, -20, 0, 6)
fovTrack.Position = UDim2.new(0, 10, 0, 24)
fovTrack.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
fovTrack.BorderSizePixel = 0
fovTrack.Parent = fovSliderContainer
local fsc2 = Instance.new("UICorner") fsc2.CornerRadius = UDim.new(1, 0) fsc2.Parent = fovTrack

local fovFill = Instance.new("Frame")
fovFill.Size = UDim2.new(0.473, 0, 1, 0)
fovFill.BackgroundColor3 = Color3.fromRGB(255, 150, 150)
fovFill.BorderSizePixel = 0
fovFill.Parent = fovTrack
local fsc3 = Instance.new("UICorner") fsc3.CornerRadius = UDim.new(1, 0) fsc3.Parent = fovFill

local fovBtn = Instance.new("TextButton")
fovBtn.Size = UDim2.new(0, 14, 0, 14)
fovBtn.Position = UDim2.new(0.473, -7, 0, -4)
fovBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
fovBtn.Text = ""
fovBtn.Parent = fovTrack
local fsc4 = Instance.new("UICorner") fsc4.CornerRadius = UDim.new(1, 0) fsc4.Parent = fovBtn

local isDraggingFov = false

local function setFovSliderValue(value)
    targetAimFov = math.clamp(value, 50, 1000)
    local percentage = (targetAimFov - 50) / (1000 - 50)
    fovFill.Size = UDim2.new(percentage, 0, 1, 0)
    fovBtn.Position = UDim2.new(percentage, -7, 0, -4)
    fovTitle.Text = "Aimbot FOV: " .. targetAimFov
end

local function updateFovSlider(input)
    local trackWidth = fovTrack.AbsoluteSize.X
    local relativeX = math.clamp(input.Position.X - fovTrack.AbsolutePosition.X, 0, trackWidth)
    local percentage = relativeX / trackWidth
    local computedValue = math.round(50 + (percentage * (1000 - 50)))
    setFovSliderValue(computedValue)
end

fovBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isDraggingFov = true
    end
end)

fovBtn.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isDraggingFov = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if isDraggingFov and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        updateFovSlider(input)
    end
end)


-- ESP Cheats Menu コンテナ (スライド移動: y:345)
local espContainer = Instance.new("Frame")
espContainer.Name = "EspCheatsMenu"
espContainer.Size = UDim2.new(0, 210, 0, 95)
espContainer.Position = UDim2.new(1, -220, 0, 345)
espContainer.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
espContainer.BackgroundTransparency = 0.2
espContainer.Parent = MainContentHolder
local esc = Instance.new("UICorner") esc.CornerRadius = UDim.new(0, 4) esc.Parent = espContainer

local espColorBtn = Instance.new("TextButton")
espColorBtn.Size = UDim2.new(1, -16, 0, 25)
espColorBtn.Position = UDim2.new(0, 8, 0, 8)
espColorBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
espColorBtn.Text = "ESP Color : Red"
espColorBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
espColorBtn.Font = Enum.Font.GothamBold
espColorBtn.TextSize = 11
espColorBtn.Parent = espContainer
local ecc = Instance.new("UICorner") ecc.CornerRadius = UDim.new(0, 4) ecc.Parent = espColorBtn

local espColors = {"Red", "White", "Blue", "Green", "Rainbow"}
local espColorIdx = 1
local espConfig = { Name = false, HP = false, ID = false }

local function updateEspColorUI()
    local currentTextMode = espColors[espColorIdx]
    espColorBtn.Text = "ESP Color : " .. currentTextMode
    if currentTextMode == "Red" then espColorBtn.TextColor3 = Color3.fromRGB(255,100,100)
    elseif currentTextMode == "White" then espColorBtn.TextColor3 = Color3.fromRGB(255,255,255)
    elseif currentTextMode == "Blue" then espColorBtn.TextColor3 = Color3.fromRGB(100,100,255)
    elseif currentTextMode == "Green" then espColorBtn.TextColor3 = Color3.fromRGB(100,255,100)
    elseif currentTextMode == "Rainbow" then espColorBtn.TextColor3 = Color3.fromRGB(255,200,255) end
end

espColorBtn.MouseButton1Click:Connect(function()
    espColorIdx = (espColorIdx % #espColors) + 1
    updateEspColorUI()
end)

local checkboxButtons = {}
local function createCheckbox(text, xPos, configKey)
    local cbBtn = Instance.new("TextButton")
    cbBtn.Size = UDim2.new(0, 60, 0, 22)
    cbBtn.Position = UDim2.new(0, xPos, 0, 40)
    cbBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    cbBtn.Text = text .. " [X]"
    cbBtn.TextColor3 = Color3.fromRGB(180, 180, 180)
    cbBtn.Font = Enum.Font.GothamBold
    cbBtn.TextSize = 10
    cbBtn.Parent = espContainer
    local cbc = Instance.new("UICorner") cbc.CornerRadius = UDim.new(0, 4) cbc.Parent = cbBtn

    local function refreshCheckboxUI()
        if espConfig[configKey] then
            cbBtn.Text = text .. " [O]"
            cbBtn.TextColor3 = Color3.fromRGB(100, 255, 100)
            cbBtn.BackgroundColor3 = Color3.fromRGB(30, 60, 30)
        else
            cbBtn.Text = text .. " [X]"
            cbBtn.TextColor3 = Color3.fromRGB(180, 180, 180)
            cbBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        end
    end

    cbBtn.MouseButton1Click:Connect(function()
        espConfig[configKey] = not espConfig[configKey]
        refreshCheckboxUI()
    end)

    checkboxButtons[configKey] = refreshCheckboxUI
end

createCheckbox("Name", 8, "Name")
createCheckbox("HP Status", 74, "HP")
createCheckbox("User ID", 140, "ID")

local espStatusLabel = Instance.new("TextLabel")
espStatusLabel.Size = UDim2.new(1, 0, 0, 20)
espStatusLabel.Position = UDim2.new(0, 0, 0, 70)
espStatusLabel.BackgroundTransparency = 1
espStatusLabel.Text = "Bot Auto-Detection Mode: Orange"
espStatusLabel.TextColor3 = Color3.fromRGB(255, 150, 50)
espStatusLabel.Font = Enum.Font.Gotham
espStatusLabel.TextSize = 9
espStatusLabel.Parent = espContainer


-- User TP Menuボタン (スライド移動: y:445)
local userTpBtn = Instance.new("TextButton")
userTpBtn.Name = "UserTpBtn"
userTpBtn.Text = "User TP Menu"
userTpBtn.Size = UDim2.new(0, 210, 0, 35)
userTpBtn.Position = UDim2.new(1, -220, 0, 445)
userTpBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
userTpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
userTpBtn.Font = Enum.Font.GothamBold
userTpBtn.TextSize = 12
userTpBtn.BackgroundTransparency = 0.2
userTpBtn.Parent = MainContentHolder
local tpCorner = Instance.new("UICorner") tpCorner.CornerRadius = UDim.new(0, 4) tpCorner.Parent = userTpBtn


-- ==========================================
-- 3. USER TP & FOLLOW ウィンドウ GUI
-- ==========================================
local TpWindow = Instance.new("Frame")
TpWindow.Name = "TpWindow"
TpWindow.Size = UDim2.new(0, 320, 0, 430)
TpWindow.Position = UDim2.new(1, -550, 0, 10)
TpWindow.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
TpWindow.BackgroundTransparency = 0.1
TpWindow.Visible = false
TpWindow.Parent = ScreenGui

local winCorner = Instance.new("UICorner")
winCorner.CornerRadius = UDim.new(0, 6)
winCorner.Parent = TpWindow

local winTitle = Instance.new("TextLabel")
winTitle.Size = UDim2.new(1, 0, 0, 30)
winTitle.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
winTitle.Text = "  Select Target User"
winTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
winTitle.Font = Enum.Font.GothamBold
winTitle.TextSize = 13
winTitle.TextXAlignment = Enum.TextXAlignment.Left
winTitle.Parent = TpWindow

local winTitleCorner = Instance.new("UICorner")
winTitleCorner.CornerRadius = UDim.new(0, 6)
winTitleCorner.Parent = winTitle

local searchBox = Instance.new("TextBox")
searchBox.Name = "UserSearchBox"
searchBox.Size = UDim2.new(1, -10, 0, 30)
searchBox.Position = UDim2.new(0, 5, 0, 35)
searchBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
searchBox.BackgroundTransparency = 0.2
searchBox.Text = ""
searchBox.PlaceholderText = "Search User (Name / DisplayName)..."
searchBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
searchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.Parent = TpWindow
local searchCorner = Instance.new("UICorner") searchCorner.CornerRadius = UDim.new(0, 4) searchCorner.Parent = searchBox

local scrollList = Instance.new("ScrollingFrame")
scrollList.Size = UDim2.new(1, -10, 0, 215)
scrollList.Position = UDim2.new(0, 5, 0, 70)
scrollList.BackgroundTransparency = 1
scrollList.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollList.ScrollBarThickness = 4
scrollList.Parent = TpWindow

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 4)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scrollList

local posPanel = Instance.new("Frame")
posPanel.Size = UDim2.new(1, -10, 0, 80)
posPanel.Position = UDim2.new(0, 5, 0, 295)
posPanel.BackgroundTransparency = 1
posPanel.Parent = TpWindow

local gridLayout = Instance.new("UIGridLayout")
gridLayout.CellSize = UDim2.new(0, 96, 0, 35)
gridLayout.CellPadding = UDim2.new(0, 6, 0, 6)
gridLayout.Parent = posPanel

local function createPosBtn(text)
    local b = Instance.new("TextButton")
    b.Text = text
    b.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.Parent = posPanel
    local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 4) c.Parent = b
    return b
end

local btnFront = createPosBtn("前 (Front)")
local btnBack = createPosBtn("後 (Back)")
local btnHead = createPosBtn("頭上 (Head)")
local btnRight = createPosBtn("右横 (Right)")
local btnLeft = createPosBtn("左横 (Left)")

local followBtn = Instance.new("TextButton")
followBtn.Size = UDim2.new(1, -10, 0, 35)
followBtn.Position = UDim2.new(0, 5, 1, -45)
followBtn.BackgroundColor3 = Color3.fromRGB(50, 40, 40)
followBtn.Text = "Follow User : OFF"
followBtn.TextColor3 = Color3.fromRGB(255, 200, 200)
followBtn.Font = Enum.Font.GothamBold
followBtn.TextSize = 13
followBtn.Parent = TpWindow
local folCorner = Instance.new("UICorner") folCorner.CornerRadius = UDim.new(0, 4) folCorner.Parent = followBtn


-- ==========================================
-- 4. 設定の保存・読み込み (JSON自動セーブ機能・TP Menuの下)
-- ==========================================
local saveSettingsBtn = Instance.new("TextButton")
saveSettingsBtn.Name = "SaveSettingsBtn"
saveSettingsBtn.Text = "💾 Save Settings"
saveSettingsBtn.Size = UDim2.new(0, 210, 0, 35)
saveSettingsBtn.Position = UDim2.new(1, -220, 0, 485)
saveSettingsBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
saveSettingsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
saveSettingsBtn.Font = Enum.Font.GothamBold
saveSettingsBtn.TextSize = 12
saveSettingsBtn.BackgroundTransparency = 0.2
saveSettingsBtn.Parent = MainContentHolder
local saveCorner = Instance.new("UICorner") saveCorner.CornerRadius = UDim.new(0, 4) saveCorner.Parent = saveSettingsBtn

local function saveSettings()
    if delfile and isfile and isfile(SAVE_FILE_NAME) then
        pcall(function() delfile(SAVE_FILE_NAME) end)
    end

    local config = {
        WalkSpeed = targetWalkSpeed,
        Aimbot = aimbotEnabled,
        SilentAim = silentAimEnabled,
        Fov = targetAimFov,
        EspColorIndex = espColorIdx,
        EspConfig = espConfig
    }
    
    pcall(function()
        if writefile then
            writefile(SAVE_FILE_NAME, HttpService:JSONEncode(config))
            saveSettingsBtn.Text = "Settings Saved!"
            saveSettingsBtn.BackgroundColor3 = Color3.fromRGB(30, 150, 30)
            task.wait(1.5)
            saveSettingsBtn.Text = "Save Settings"
            saveSettingsBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
        end
    end)
end

local function loadSettings()
    pcall(function()
        if isfile and isfile(SAVE_FILE_NAME) and readfile then
            local raw = readfile(SAVE_FILE_NAME)
            local data = HttpService:JSONDecode(raw)
            if data then
                if data.WalkSpeed then setWalkSpeedSliderValue(data.WalkSpeed) end
                if data.Aimbot ~= nil then setAimbotState(data.Aimbot) end
                if data.SilentAim ~= nil then setSilentAimState(data.SilentAim) end
                if data.Fov then setFovSliderValue(data.Fov) end
                if data.EspColorIndex then 
                    espColorIdx = data.EspColorIndex
                    updateEspColorUI()
                end
                if data.EspConfig then
                    for k, v in pairs(data.EspConfig) do
                        espConfig[k] = v
                        if checkboxButtons[k] then pcall(checkboxButtons[k]) end
                    end
                end
            end
        end
    end)
end

saveSettingsBtn.MouseButton1Click:Connect(function()
    task.spawn(saveSettings)
end)


-- ==========================================
-- 5. 飛行コアロジック
-- ==========================================
local isFlying = false
local currentMode = nil
local flyConnection = nil
local bodyVel = nil
local bodyGyro = nil
local tracks = {}
local noclipConnection = nil

local selectedPlayer = nil
local isFollowing = false
local followConnection = nil

local forwardHold = 0
local inputFlags = { forward = false, back = false, left = false, right = false, up = false, down = false }
local inputBeganConn, inputEndedConn

local function stopAllTracks()
    for _, track in pairs(tracks) do pcall(function() track:Stop() end) end
end

local function cleanupFly()
    isFlying = false
    currentMode = nil
    r15Btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    r6Btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    
    if flyConnection then pcall(function() flyConnection:Disconnect() end) flyConnection = nil end
    if inputBeganConn then pcall(function() inputBeganConn:Disconnect() end) inputBeganConn = nil end
    if inputEndedConn then pcall(function() inputEndedConn:Disconnect() end) inputEndedConn = nil end
    if bodyVel then pcall(function() bodyVel:Destroy() end) bodyVel = nil end
    if bodyGyro then pcall(function() bodyGyro:Destroy() end) bodyGyro = nil end
    
    stopAllTracks()
    tracks = {}
    forwardHold = 0
    inputFlags = { forward = false, back = false, left = false, right = false, up = false, down = false }

    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum.PlatformStand = false end) end
end

local function startFly(mode, targetButton)
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp or not hum or hum.Health <= 0 then return end

    isFlying = true
    currentMode = mode
    targetButton.BackgroundColor3 = Color3.fromRGB(30, 150, 30)

    local animator = hum:FindFirstChildOfClass("Animator") or hum

    if mode == "R15" then
        local idleAnim = Instance.new("Animation") idleAnim.AnimationId = "rbxassetid://77529400769588"
        local moveAnim = Instance.new("Animation") moveAnim.AnimationId = "rbxassetid://132105268936736"
        
        pcall(function()
            tracks.idle = animator:LoadAnimation(idleAnim)
            tracks.move = animator:LoadAnimation(moveAnim)
        end)

        bodyVel = Instance.new("BodyVelocity")
        bodyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bodyVel.Parent = hrp

        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        bodyGyro.P = 10000
        bodyGyro.Parent = hrp

        pcall(function() hum.PlatformStand = true end)
        if tracks.idle then pcall(function() tracks.idle:Play() end) end

        flyConnection = RunService.RenderStepped:Connect(function()
            if not player.Character or hum.Health <= 0 then cleanupFly() return end
            local speed = getR15Speed()
            local moveVector = Vector3.zero
            pcall(function()
                moveVector = require(player.PlayerScripts.PlayerModule):GetControls():GetMoveVector()
            end)

            if moveVector.Magnitude > 0.01 then
                if tracks.move and not tracks.move.IsPlaying then
                    if tracks.idle then pcall(function() tracks.idle:Stop() end) end
                    pcall(function() tracks.move:Play() end)
                end
                local flyDir = (camera.CFrame.RightVector * moveVector.X) + (camera.CFrame.LookVector * -moveVector.Z)
                bodyVel.Velocity = flyDir * speed
                bodyGyro.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flyDir)
            else
                if tracks.idle and not tracks.idle.IsPlaying then
                    if tracks.move then pcall(function() tracks.move:Stop() end) end
                    pcall(function() tracks.idle:Play() end)
                end
                bodyVel.Velocity = Vector3.zero
                bodyGyro.CFrame = camera.CFrame
            end
        end)

    elseif mode == "R6" then
        local function newAnim(id)
            local a = Instance.new("Animation") a.AnimationId = "rbxassetid://" .. id return a
        end
        local animIds = {
            forward = newAnim(90872539), up = newAnim(90872539),
            right1 = newAnim(136801964), right2 = newAnim(142495255),
            left1 = newAnim(136801964), left2 = newAnim(142495255),
            flyLow1 = newAnim(97169019), flyLow2 = newAnim(282574440),
            flyFast = newAnim(282574440),
            back1 = newAnim(136801964), back2 = newAnim(106772613),
            back3 = newAnim(42070810), back4 = newAnim(214744412),
            down = newAnim(233322916), idle1 = newAnim(97171309)
        }
        for n, anim in pairs(animIds) do pcall(function() tracks[n] = animator:LoadAnimation(anim) end) end

        bodyVel = Instance.new("BodyVelocity")
        bodyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bodyVel.Parent = hrp

        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        bodyGyro.Parent = hrp

        pcall(function() hum.PlatformStand = true end)

        -- ==========================================================
-- キー入力によるFly切り替えトリガー（R6: Pキー / R15: Oキー）
-- ==========================================================
inputBeganConn = UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    
    -- キャラクターのHumanoidのRigTypeを判定してFlyを切り替える
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        if hum.RigType == Enum.HumanoidRigType.R6 then
            if input.KeyCode == Enum.KeyCode.P then
                if isFlying then cleanupFly() else startFly("R6", r6Btn) end
                return
            end
        elseif hum.RigType == Enum.HumanoidRigType.R15 then
            if input.KeyCode == Enum.KeyCode.O then
                if isFlying then cleanupFly() else startFly("R15", r15Btn) end
                return
            end
        end
    end

    -- W, S, A, D, E, Q などの飛行移動用キーのフラグ処理 (ここからは元のロジックを維持)
    if input.KeyCode == Enum.KeyCode.W then inputFlags.forward = true end
    if input.KeyCode == Enum.KeyCode.S then inputFlags.back = true end
    if input.KeyCode == Enum.KeyCode.A then inputFlags.left = true end
    if input.KeyCode == Enum.KeyCode.D then inputFlags.right = true end
    if input.KeyCode == Enum.KeyCode.E then inputFlags.up = true end
    if input.KeyCode == Enum.KeyCode.Q then inputFlags.down = true end
end)

inputEndedConn = UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.W then inputFlags.forward = false end
    if input.KeyCode == Enum.KeyCode.S then inputFlags.back = false end
    if input.KeyCode == Enum.KeyCode.A then inputFlags.left = false end
    if input.KeyCode == Enum.KeyCode.D then inputFlags.right = false end
    if input.KeyCode == Enum.KeyCode.E then inputFlags.up = false end
    if input.KeyCode == Enum.KeyCode.Q then inputFlags.down = false end
end)

        flyConnection = RunService.RenderStepped:Connect(function(dt)
            local baseSpeed = getR6Speed()
            local flySpeed = baseSpeed

            if not inputFlags.forward then forwardHold = 0 end
            local dir = Vector3.zero
            local camCF = camera.CFrame

            if inputFlags.forward then dir += camCF.LookVector end
            if inputFlags.back then dir -= camCF.LookVector end
            if inputFlags.left then dir -= camCF.RightVector end
            if inputFlags.right then dir += camCF.RightVector end
            if inputFlags.up then dir += Vector3.yAxis end
            if inputFlags.down then dir -= Vector3.yAxis end

            if dir.Magnitude > 0 then dir = dir.Unit end

            bodyVel.Velocity = dir * flySpeed
            bodyGyro.CFrame = camCF

            if inputFlags.up then
                if tracks.up and not tracks.up.IsPlaying then stopAllTracks(); pcall(function() tracks.up:Play() end) end
            elseif inputFlags.down then
                if tracks.down and not tracks.down.IsPlaying then stopAllTracks(); pcall(function() tracks.down:Play() end) end
            elseif inputFlags.left then
                if tracks.left1 and not tracks.left1.IsPlaying then
                    stopAllTracks()
                    pcall(function()
                        tracks.left1:Play(); tracks.left1.TimePosition = 2.0; tracks.left1:AdjustSpeed(0)
                        tracks.left2:Play(); tracks.left2.TimePosition = 0.5; tracks.left2:AdjustSpeed(0)
                    end)
                end
            elseif inputFlags.right then
                if tracks.right1 and not tracks.right1.IsPlaying then
                    stopAllTracks()
                    pcall(function()
                        tracks.right1:Play(); tracks.right1.TimePosition = 1.1; tracks.right1:AdjustSpeed(0)
                        tracks.right2:Play(); tracks.right2.TimePosition = 0.5; tracks.right2:AdjustSpeed(0)
                    end)
                end
            elseif inputFlags.back then
                if tracks.back1 and not tracks.back1.IsPlaying then
                    stopAllTracks()
                    pcall(function()
                        tracks.back1:Play(); tracks.back1.TimePosition = 5.3; tracks.back1:AdjustSpeed(0)
                        tracks.back2:Play(); tracks.back2:AdjustSpeed(0)
                        tracks.back3:Play(); tracks.back3.TimePosition = 0.8; tracks.back3:AdjustSpeed(0)
                        tracks.back4:Play(); tracks.back4.TimePosition = 1; tracks.back4:AdjustSpeed(0)
                    end)
                end
            elseif inputFlags.forward then
                forwardHold += dt
                if forwardHold >= 3 then
                    if tracks.flyFast and not tracks.flyFast.IsPlaying then
                        stopAllTracks()
                        flySpeed = baseSpeed * 1.3
                        pcall(function() tracks.flyFast:Play(); tracks.flyFast:AdjustSpeed(0.05) end)
                    else
                        flySpeed = baseSpeed * 1.3
                    end
                else
                    if tracks.flyLow1 and not tracks.flyLow1.IsPlaying then
                        stopAllTracks()
                        flySpeed = baseSpeed
                        pcall(function() tracks.flyLow1:Play(); tracks.flyLow2:Play() end)
                    end
                end
            else
                if tracks.idle1 and not tracks.idle1.IsPlaying then
                    stopAllTracks()
                    pcall(function() tracks.idle1:Play(); tracks.idle1:AdjustSpeed(0) end)
                end
            end
        end)
    end
end

r15Btn.MouseButton1Click:Connect(function()
    if isFlying then local old = currentMode cleanupFly() if old == "R6" then startFly("R15", r15Btn) end else startFly("R15", r15Btn) end
end)
r6Btn.MouseButton1Click:Connect(function()
    if isFlying then local old = currentMode cleanupFly() if old == "R15" then startFly("R6", r6Btn) end else startFly("R6", r6Btn) end
end)

noclipBtn.MouseButton1Click:Connect(function()
    isNoclip = not isNoclip
    if isNoclip then
        noclipBtn.Text = "Noclip : ON"
        noclipBtn.BackgroundColor3 = Color3.fromRGB(30, 150, 30)
        noclipConnection = RunService.Stepped:Connect(function()
            if player.Character then
                for _, part in pairs(player.Character:GetDescendants()) do
                    if part:IsA("BasePart") then pcall(function() part.CanCollide = false end) end
                end
            end
        end)
    else
        noclipBtn.Text = "Noclip : OFF"
        noclipBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        if noclipConnection then pcall(function() noclipConnection:Disconnect() end) noclipConnection = nil end
    end
end)

userTpBtn.MouseButton1Click:Connect(function() TpWindow.Visible = not TpWindow.Visible end)


-- ==========================================
-- 6. USER LIST 生成 & 検索
-- ==========================================
local activeFrames = {}

local function updatePlayerList()
    for _, child in pairs(scrollList:GetChildren()) do
        if child:IsA("Frame") then pcall(function() child:Destroy() end) end
    end
    activeFrames = {}

    local searchText = string.lower(searchBox.Text)
    local count = 0
    
    for _, p in pairs(Players:GetPlayers()) do
        if p == player then continue end
        
        if searchText ~= "" then
            local dispMatch = string.find(string.lower(p.DisplayName), searchText, 1, true)
            local nameMatch = string.find(string.lower(p.Name), searchText, 1, true)
            if not dispMatch and not nameMatch then continue end
        end

        count += 1

        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, -8, 0, 50)
        frame.BackgroundColor3 = (selectedPlayer == p) and Color3.fromRGB(60, 60, 80) or Color3.fromRGB(35, 35, 35)
        frame.BorderSizePixel = 0
        frame.Parent = scrollList
        local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 4) c.Parent = frame

        local img = Instance.new("ImageLabel")
        img.Size = UDim2.new(0, 42, 0, 42)
        img.Position = UDim2.new(0, 4, 0, 4)
        img.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
        pcall(function()
            img.Image = Players:GetUserThumbnailAsync(p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
        end)
        img.Parent = frame
        local ic = Instance.new("UICorner") ic.CornerRadius = UDim.new(1, 0) ic.Parent = img

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, -55, 0, 16)
        nameLabel.Position = UDim2.new(0, 52, 0, 4)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = p.DisplayName .. " (@" .. p.Name .. ")"
        nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 11
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.Parent = frame

        local statusLabel = Instance.new("TextLabel")
        statusLabel.Size = UDim2.new(1, -55, 0, 14)
        statusLabel.Position = UDim2.new(0, 52, 0, 22)
        statusLabel.BackgroundTransparency = 1
        statusLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
        statusLabel.Font = Enum.Font.Gotham
        statusLabel.TextSize = 10
        statusLabel.TextXAlignment = Enum.TextXAlignment.Left
        statusLabel.Parent = frame

        activeFrames[p] = { frame = frame, label = statusLabel }

        local selBtn = Instance.new("TextButton")
        selBtn.Size = UDim2.new(1, 0, 1, 0)
        selBtn.BackgroundTransparency = 1
        selBtn.Text = ""
        selBtn.Parent = frame

        selBtn.MouseButton1Click:Connect(function()
            selectedPlayer = p
            updatePlayerList()
        end)
    end
    scrollList.CanvasSize = UDim2.new(0, 0, 0, count * 54)
end

searchBox:GetPropertyChangedSignal("Text"):Connect(updatePlayerList)

task.spawn(function()
    while true do
        if TpWindow.Visible then
            local myChar = player.Character
            local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
            
            for targetPlayer, data in pairs(activeFrames) do
                if data.frame and data.frame.Parent and data.label then
                    local hp = 0
                    local rawDist = 999999
                    local distText = "Unknown"
                    local tChar = targetPlayer.Character
           
                    if tChar and tChar:FindFirstChildOfClass("Humanoid") then
                        hp = math.round(tChar:FindFirstChildOfClass("Humanoid").Health)
                    end
                    if tChar and tChar:FindFirstChild("HumanoidRootPart") and myHrp then
                        rawDist = (myHrp.Position - tChar.HumanoidRootPart.Position).Magnitude
                        distText = math.round(rawDist) .. "m"
                    end
                   
                    data.label.Text = "HP: " .. hp .. "  | Dist: " .. distText
                    
                    local safeOrder = math.clamp(math.round(rawDist), 1, 1e7)
                    data.frame.LayoutOrder = safeOrder
                end
            end
        end
        task.wait(0.6)
    end
end)

Players.PlayerRemoving:Connect(function() if TpWindow.Visible then updatePlayerList() end end)
Players.PlayerAdded:Connect(function() if TpWindow.Visible then updatePlayerList() end end)
TpWindow:GetPropertyChangedSignal("Visible"):Connect(function() if TpWindow.Visible then searchBox.Text = "" updatePlayerList() end end)


-- ==========================================
-- 7. テレポート＆常時追跡
-- ==========================================
local function tpToTarget(offsetCFrame)
    if not selectedPlayer or not selectedPlayer.Character or not selectedPlayer.Character:FindFirstChild("HumanoidRootPart") then return end
    local myHrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if myHrp then
        pcall(function()
            myHrp.CFrame = selectedPlayer.Character.HumanoidRootPart.CFrame * offsetCFrame
        end)
    end
end

btnFront.MouseButton1Click:Connect(function() tpToTarget(CFrame.new(0, 0, -4)) end)
btnBack.MouseButton1Click:Connect(function() tpToTarget(CFrame.new(0, 0, 4)) end)
btnHead.MouseButton1Click:Connect(function() tpToTarget(CFrame.new(0, 5, 0)) end)
btnRight.MouseButton1Click:Connect(function() tpToTarget(CFrame.new(4, 0, 0)) end)
btnLeft.MouseButton1Click:Connect(function() tpToTarget(CFrame.new(-4, 0, 0)) end)

followBtn.MouseButton1Click:Connect(function()
    isFollowing = not isFollowing
    if isFollowing then
        followBtn.Text = "Follow User : ON"
        followBtn.BackgroundColor3 = Color3.fromRGB(30, 150, 30)
        followBtn.TextColor3 = Color3.fromRGB(200, 255, 200)

        followConnection = RunService.Heartbeat:Connect(function()
            if isFollowing and selectedPlayer and selectedPlayer.Character and selectedPlayer.Character:FindFirstChild("HumanoidRootPart") then
                tpToTarget(CFrame.new(0, 0, 3.5))
            end
        end)
    else
        followBtn.Text = "Follow User : OFF"
        followBtn.BackgroundColor3 = Color3.fromRGB(50, 40, 40)
        followBtn.TextColor3 = Color3.fromRGB(255, 200, 200)
        if followConnection then pcall(function() followConnection:Disconnect() end) followConnection = nil end
    end
end)


-- ==========================================
-- 8. 超軽量 ESP 2D Text ＆ Chams 一体型 Core Engine
-- ==========================================
local espStorage = {}
local fovCircle = nil

pcall(function()
    if Drawing and Drawing.new then
        fovCircle = Drawing.new("Circle")
        fovCircle.Thickness = 1.5
        fovCircle.NumSides = 64
        fovCircle.Filled = false
        fovCircle.Transparency = 0.8
    end
end)

local function getESPColor(targetObj)
    local isPlayer = Players:GetPlayerFromCharacter(targetObj)
    if not isPlayer then
        return Color3.fromRGB(255, 140, 0)
    end
    
    local mode = espColors[espColorIdx]
    if mode == "Red" then return Color3.fromRGB(255, 50, 50)
    elseif mode == "White" then return Color3.fromRGB(255, 255, 255)
    elseif mode == "Blue" then return Color3.fromRGB(50, 150, 255)
    elseif mode == "Green" then return Color3.fromRGB(50, 255, 50)
    elseif mode == "Rainbow" then
        return Color3.fromHSV(tick() % 5 / 5, 1, 1)
    end
    return Color3.fromRGB(255, 255, 255)
end

local function createESPForCharacter(char)
    if espStorage[char] then return end
    
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "UniversalESPContainer"
    billboard.Size = UDim2.new(0, 180, 0, 60)
    billboard.AlwaysOnTop = true
    billboard.ExtentsOffset = Vector3.new(0, 3, 0)
    
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.Font = Enum.Font.GothamBold
    textLabel.TextSize = 12
    textLabel.TextStrokeTransparency = 0.2
    textLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    textLabel.Parent = billboard

    espStorage[char] = { gui = billboard, label = textLabel }
end

local function removeESP(char)
    if espStorage[char] then
        pcall(function() espStorage[char].gui:Destroy() end)
        local hl = char:FindFirstChild("Chams_ESP")
        if hl then pcall(function() hl:Destroy() end) end
        espStorage[char] = nil
    end
end

Workspace.DescendantRemoving:Connect(function(desc) removeESP(desc) end)


-- ==========================================
-- 9. ターゲット走査 (1.5秒キャッシュ型NPC対応)
-- ==========================================
local aimTargets = {}

local function refreshAimTargets()
    local list = {}
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player and p.Character then
            table.insert(list, p.Character)
        end
    end
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj ~= player.Character and obj:FindFirstChildOfClass("Humanoid") then
            if not table.find(list, obj) then
                table.insert(list, obj)
            end
        end
    end
    aimTargets = list
end

task.spawn(function()
    while true do
        pcall(refreshAimTargets)
        task.wait(1.5)
    end
end)


RunService.RenderStepped:Connect(function()
    local textEspEnabled = (espConfig.Name or espConfig.HP or espConfig.ID)
    
    -- ESP更新
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player and p.Character then createESPForCharacter(p.Character) end
    end

    for char, item in pairs(espStorage) do
        if not char.Parent or not char:FindFirstChild("HumanoidRootPart") then
            pcall(function() item.gui.Parent = nil end)
            local hl = char:FindFirstChild("Chams_ESP")
            if hl then pcall(function() hl:Destroy() end) end
            continue
        end
        
        local hum = char:FindFirstChildOfClass("Humanoid")
        local hrp = char.HumanoidRootPart
        local targetPlayer = Players:GetPlayerFromCharacter(char)
        local currentColor = getESPColor(char)
        
        if textEspEnabled then
            local successAdornee = pcall(function()
                item.gui.Adornee = hrp
                item.gui.Parent = CoreGui
            end)
            if not successAdornee then
                pcall(function() item.gui.Parent = player:WaitForChild("PlayerGui", 5) end)
            end

            local textPieces = {}
            if espConfig.Name then
                local displayName = targetPlayer and targetPlayer.DisplayName or char.Name
                table.insert(textPieces, displayName)
            end
            if espConfig.HP and hum then
                table.insert(textPieces, "HP: " .. math.round(hum.Health) .. "/" .. math.round(hum.MaxHealth))
            end
            if espConfig.ID then
                local userIdText = targetPlayer and tostring(targetPlayer.UserId) or "NPC"
                table.insert(textPieces, "ID: " .. userIdText)
            end
            
            item.label.Text = table.concat(textPieces, "\n")
            item.label.TextColor3 = currentColor
        else
            pcall(function() item.gui.Parent = nil end)
        end

        if textEspEnabled then
            local highlight = char:FindFirstChild("Chams_ESP")
            if not highlight then
                pcall(function()
                    highlight = Instance.new("Highlight")
                    highlight.Name = "Chams_ESP"
                    highlight.FillTransparency = 0.5
                    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                    highlight.OutlineTransparency = 0
                    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    highlight.Parent = char
                end)
            end
            if highlight then pcall(function() highlight.FillColor = currentColor end) end
        else
            local highlight = char:FindFirstChild("Chams_ESP")
            if highlight then pcall(function() highlight:Destroy() end) end
        end
    end

    -- --- FOV サークルの表示更新 (Byfron例外エラー対策) ---
    local anyAimEnabled = (aimbotEnabled or silentAimEnabled)
    if anyAimEnabled and fovCircle then
        pcall(function()
            local screenCenter = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
            fovCircle.Position = screenCenter
            fovCircle.Radius = targetAimFov
            fovCircle.Color = getESPColor(player.Character)
            fovCircle.Visible = true
        end)
    elseif fovCircle then
        pcall(function() fovCircle.Visible = false end)
    end

    -- --- Aimbot & Silent Aim 常時判定処理 ＆ 体(銃)の回転制御 ---
    local isAimbotFiring = aimbotEnabled and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    local isSilentAimFiring = silentAimEnabled

    if isAimbotFiring or isSilentAimFiring then
        local closestPart = nil
        local closestDistance = targetAimFov
        local screenCenter = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)

        for _, character in pairs(aimTargets) do
            if character.Parent then
                local targetPart = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
                local humanoid = character:FindFirstChildOfClass("Humanoid")

                if targetPart and humanoid and humanoid.Health > 0 then
                    local screenPos, visible = camera:WorldToViewportPoint(targetPart.Position)

                    if visible then
                        local distance = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                        if distance < closestDistance then
                            closestDistance = distance
                            closestPart = targetPart
                        end
                    end
                end
            end
        end

        if closestPart then
            -- 1. 視点（カメラ）をターゲットに向ける
            pcall(function()
                camera.CFrame = CFrame.new(camera.CFrame.Position, closestPart.Position)
            end)
            
            -- 2. 体（銃）ごとターゲットの方を向かせる処理 (チートバレ防止)
            pcall(function()
                local myChar = player.Character
                local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
                if myHrp and not isFlying then -- 飛行中は干渉を防ぐためオフ
                    -- ターゲットへの方向ベクトルを算出（高低差 Y は無視して水平回転のみにするのが自然）
                    local targetPos = closestPart.Position
                    local lookAtPos = Vector3.new(targetPos.X, myHrp.Position.Y, targetPos.Z)
                    
                    if (myHrp.Position - lookAtPos).Magnitude > 0.1 then
                        myHrp.CFrame = CFrame.lookAt(myHrp.Position, lookAtPos)
                    end
                end
            end)
        end
    end
end)

-- Byfron対策: 初期起動時のファイル読み込みラグを非同期遅延実行
task.defer(function()
    task.wait(0.2)
    loadSettings()
end)

player.CharacterRemoving:Connect(cleanupFly)
