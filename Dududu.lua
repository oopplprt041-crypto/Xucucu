-- ==========================================
-- [[ ตัวแปรและฟังก์ชันระบบหลัก ]]
-- ==========================================
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService") 
local localPlayer = Players.LocalPlayer

local SelectedPlayer = nil
local NoclipLoop = nil
local ESP_Enabled = false
local ESP_Storage = {}
local ESP_AddConnection = nil
local ESP_RemoveConnection = nil

local SpeedEnabled = false
local SpeedValue = 16
local BrightEnabled = false
local BrightValue = 2

local DefaultBrightness = Lighting.Brightness
local DefaultClockTime = Lighting.ClockTime
local DefaultGlobalShadows = Lighting.GlobalShadows

local function GetPlayerList()
    local list = {}
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= Players.LocalPlayer then
            table.insert(list, p.DisplayName .. " (@" .. p.Name .. ")")
        end
    end
    return list
end

local function CreateESP(plr)
    if ESP_Storage[plr] then return end 

    local Billboard = Instance.new("BillboardGui")
    local TextLabel = Instance.new("TextLabel")
    Billboard.Name = "BOSS69_ESP"
    Billboard.Size = UDim2.new(0, 100, 0, 30)
    Billboard.AlwaysOnTop = true
    Billboard.ExtentsOffset = Vector3.new(0, 3, 0)
    Billboard.Parent = CoreGui
    
    TextLabel.Parent = Billboard
    TextLabel.BackgroundTransparency = 1
    TextLabel.Size = UDim2.new(1, 0, 1, 0)
    TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    TextLabel.TextSize = 11
    TextLabel.Font = Enum.Font.GothamBold
    
    ESP_Storage[plr] = Billboard
    
    local Connection
    Connection = RunService.Heartbeat:Connect(function()
        if ESP_Enabled and plr.Character and plr.Character:FindFirstChild("Head") and plr.Parent then
            local head = plr.Character.Head
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            local lpChar = Players.LocalPlayer.Character
            local dist = 0
            if lpChar and lpChar:FindFirstChild("Head") then
                dist = math.floor((head.Position - lpChar.Head.Position).Magnitude)
            end
            
            Billboard.Adornee = head
            Billboard.Enabled = true
            TextLabel.Text = string.format("%s\nHP: %d | Dist: %d", plr.DisplayName, (hum and hum.Health or 0), dist)
        else
            Billboard.Enabled = false
            if not plr.Parent then
                if Billboard then Billboard:Destroy() end
                if Connection then Connection:Disconnect() end
                ESP_Storage[plr] = nil
            end
        end
    end)
end

local function LoadUltraFlyGUI()
    if game.CoreGui:FindFirstChild("UltraFlyCustomDrag") then
        game.CoreGui.UltraFlyCustomDrag.Enabled = true
        return
    end
    local lp = Players.LocalPlayer
    local flying = false
    local flySpeed = 50
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "UltraFlyCustomDrag"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = CoreGui
    screenGui.DisplayOrder = 2147483647

    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 80, 0, 35)
    mainFrame.Position = UDim2.new(0.5, -40, 0.2, 0)
    mainFrame.BackgroundTransparency = 1
    mainFrame.Active = true
    mainFrame.Parent = screenGui

    local function applyStyle(obj, radius, strokeColor)
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, radius)
        corner.Parent = obj
        if strokeColor then
            local stroke = Instance.new("UIStroke")
            stroke.Color = strokeColor
            stroke.Thickness = 1.5
            stroke.Transparency = 0.2
            stroke.Parent = obj
        end
    end

    local flyBtn = Instance.new("TextButton")
    flyBtn.Size = UDim2.new(1, 0, 1, 0)
    flyBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    flyBtn.BorderSizePixel = 0
    flyBtn.Text = "FLY (F)" 
    flyBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
    flyBtn.Font = Enum.Font.GothamBold
    flyBtn.TextSize = 14
    flyBtn.Parent = mainFrame
    applyStyle(flyBtn, 8, Color3.fromRGB(255, 80, 80))

    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0, 18, 0, 18)
    toggleBtn.Position = UDim2.new(1, 5, 0, 0)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    toggleBtn.BorderSizePixel = 0
    toggleBtn.Text = "+"
    toggleBtn.TextColor3 = Color3.new(1, 1, 1)
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.Parent = mainFrame
    applyStyle(toggleBtn, 5, Color3.fromRGB(100, 100, 100))

    local speedInput = Instance.new("TextBox")
    speedInput.Size = UDim2.new(1, 0, 0, 25)
    speedInput.Position = UDim2.new(0, 0, 1, 8)
    speedInput.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    speedInput.BorderSizePixel = 0
    speedInput.Text = "50"
    speedInput.PlaceholderText = "SPEED"
    speedInput.TextColor3 = Color3.new(1, 1, 1)
    speedInput.Font = Enum.Font.GothamSemibold
    speedInput.Visible = false
    speedInput.ClearTextOnFocus = false
    speedInput.Parent = mainFrame
    applyStyle(speedInput, 6, Color3.fromRGB(80, 80, 80))

    local dragging, dragInput, dragStart, startPos
    local function update(input)
        local delta = input.Position - dragStart
        local viewportSize = workspace.CurrentCamera.ViewportSize
        local frameSize = mainFrame.AbsoluteSize
        local newX = math.clamp(startPos.X + delta.X, 0, viewportSize.X - frameSize.X)
        local newY = math.clamp(startPos.Y + delta.Y, 0, viewportSize.Y - frameSize.Y)
        mainFrame.Position = UDim2.new(0, newX, 0, newY)
    end
    flyBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.AbsolutePosition
            input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    flyBtn.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then update(input) end
    end)

    local function startFly()
        local char = lp.Character or lp.CharacterAdded:Wait()
        local hrp = char:WaitForChild("HumanoidRootPart")
        local hum = char:WaitForChild("Humanoid")
        local camera = workspace.CurrentCamera
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.Velocity = Vector3.new(0,0,0)
        bv.Parent = hrp
        local bg = Instance.new("BodyGyro")
        bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
        bg.P = 15000
        bg.Parent = hrp
        hum.PlatformStand = true
        task.spawn(function()
            while flying and char.Parent and hrp.Parent do
                local md = hum.MoveDirection
                bg.CFrame = camera.CFrame
                if md.Magnitude > 0 then
                    local direction = (camera.CFrame.LookVector * (camera.CFrame:VectorToObjectSpace(md).Z * -1)) + (camera.CFrame.RightVector * camera.CFrame:VectorToObjectSpace(md).X)
                    bv.Velocity = direction.Unit * flySpeed
                else
                    bv.Velocity = Vector3.new(0, 0, 0)
                end
                RunService.RenderStepped:Wait()
            end
            if bv then bv:Destroy() end
            if bg then bg:Destroy() end
            if hum then hum.PlatformStand = false end
        end)
    end

    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == Enum.KeyCode.F then
            flying = not flying
            if flying then
                flyBtn.TextColor3 = Color3.fromRGB(0, 255, 150)
                flyBtn.UIStroke.Color = Color3.fromRGB(0, 255, 150)
                startFly()
            else
                flyBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
                flyBtn.UIStroke.Color = Color3.fromRGB(255, 80, 80)
            end
        end
    end)
    flyBtn.MouseButton1Click:Connect(function()
        flying = not flying
        if flying then
            flyBtn.TextColor3 = Color3.fromRGB(0, 255, 150)
            flyBtn.UIStroke.Color = Color3.fromRGB(0, 255, 150)
            startFly()
        else
            flyBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
            flyBtn.UIStroke.Color = Color3.fromRGB(255, 80, 80)
        end
    end)
    toggleBtn.MouseButton1Click:Connect(function()
        speedInput.Visible = not speedInput.Visible
        toggleBtn.Text = speedInput.Visible and "-" or "+"
        toggleBtn.TextColor3 = speedInput.Visible and Color3.fromRGB(255, 100, 100) or Color3.new(1,1,1)
    end)
    speedInput.FocusLost:Connect(function()
        local val = tonumber(speedInput.Text)
        if val then flySpeed = val else speedInput.Text = tostring(flySpeed) end
    end)
end

-- ==========================================
-- ฟังก์ชันช่วยสำหรับกันหลุดจอ (Clamping)
-- ==========================================
local function MakeDraggableAndClamped(Frame)
    local dragging, dragInput, dragStart, startPos
    Frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = Frame.AbsolutePosition
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    Frame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            local viewportSize = workspace.CurrentCamera.ViewportSize
            local frameSize = Frame.AbsoluteSize
            local newX = math.clamp(startPos.X + delta.X, 0, viewportSize.X - frameSize.X)
            local newY = math.clamp(startPos.Y + delta.Y, 0, viewportSize.Y - frameSize.Y)
            Frame.Position = UDim2.new(0, newX, 0, newY)
        end
    end)
end


-- ==========================================
-- [[ 1. โค้ดเดิม: ระบบตามติดชีวิตวาน (Follow System) ]]
-- ==========================================
local FollowScreenGui = Instance.new("ScreenGui")
FollowScreenGui.Name = "FollowSystemGui"
FollowScreenGui.ResetOnSpawn = false
FollowScreenGui.Enabled = false -- ปิดไว้แต่แรก รอเปิดจากแผงหลัก
FollowScreenGui.Parent = CoreGui -- ย้ายมาใส่ CoreGui เพื่อความปลอดภัย

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 320, 0, 200)
frame.Position = UDim2.new(0.5, -160, 0.5, -100)
frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
frame.BackgroundTransparency = 0.1
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = FollowScreenGui

MakeDraggableAndClamped(frame)

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 30, 0, 30)
toggleBtn.Position = UDim2.new(1, -35, 0, 5)
toggleBtn.Text = "🖕"
toggleBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 20
toggleBtn.Parent = frame

local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, -20, 1, -50)
contentFrame.Position = UDim2.new(0, 10, 0, 40)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = frame

local padding = Instance.new("UIPadding")
padding.PaddingLeft = UDim.new(0, 5)
padding.PaddingRight = UDim.new(0, 5)
padding.PaddingTop = UDim.new(0, 5)
padding.PaddingBottom = UDim.new(0, 5)
padding.Parent = contentFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 8)
listLayout.FillDirection = Enum.FillDirection.Vertical
listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
listLayout.VerticalAlignment = Enum.VerticalAlignment.Top
listLayout.Parent = contentFrame

-- ปุ่ม Dropdown เลือกผู้เล่น
local dropdownBtn = Instance.new("TextButton")
dropdownBtn.Size = UDim2.new(0.95, 0, 0, 35)
dropdownBtn.Text = "  เลือกผัวลิต   ▼"
dropdownBtn.TextXAlignment = Enum.TextXAlignment.Left
dropdownBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
dropdownBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
dropdownBtn.Font = Enum.Font.GothamBold
dropdownBtn.TextSize = 14
dropdownBtn.Parent = contentFrame

local playerListFrame = Instance.new("ScrollingFrame")
playerListFrame.Size = UDim2.new(0.95, 0, 0, 120)
playerListFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
playerListFrame.Visible = false
playerListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
playerListFrame.ScrollBarThickness = 6
playerListFrame.Parent = contentFrame

local posMode = "behind"

-- ปุ่ม Dropdown เลือกตำแหน่ง
local modeDropdown = Instance.new("TextButton")
modeDropdown.Size = UDim2.new(0.95, 0, 0, 35)
modeDropdown.Text = "  ตอนนี้ ข้างหลังเอาวาน👉👌   ▼"
modeDropdown.TextXAlignment = Enum.TextXAlignment.Left
modeDropdown.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
modeDropdown.TextColor3 = Color3.fromRGB(255, 255, 255)
modeDropdown.Font = Enum.Font.GothamBold
modeDropdown.TextSize = 14
modeDropdown.Parent = contentFrame

local modeListFrame = Instance.new("Frame")
modeListFrame.Size = UDim2.new(0.95, 0, 0, 70)
modeListFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
modeListFrame.Visible = false
modeListFrame.Parent = contentFrame

local listLayout2 = Instance.new("UIListLayout")
listLayout2.Parent = modeListFrame
listLayout2.SortOrder = Enum.SortOrder.LayoutOrder

local function createModeButton(name, label)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = label
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    btn.Parent = modeListFrame
    btn.MouseButton1Click:Connect(function()
        posMode = name
        modeDropdown.Text = "  เลือกส่วนของวานลิต: " .. label .. "   ▼"
        modeListFrame.Visible = false
    end)
end

createModeButton("behind", "ข้างหลังเอาวาน👉👌")
createModeButton("top", "บนหัว👉👌")
createModeButton("front", "ข้างหน้า👉👌")

modeDropdown.MouseButton1Click:Connect(function()
    modeListFrame.Visible = not modeListFrame.Visible
end)

local uiList = Instance.new("UIListLayout")
uiList.Parent = playerListFrame
uiList.SortOrder = Enum.SortOrder.LayoutOrder

local quickPanelBtn = Instance.new("TextButton")
quickPanelBtn.Size = UDim2.new(0.95, 0, 0, 35)
quickPanelBtn.Text = "เปิดทางลัดของวานลิต"
quickPanelBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 120)
quickPanelBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
quickPanelBtn.Font = Enum.Font.GothamBold
quickPanelBtn.TextSize = 16
quickPanelBtn.Parent = contentFrame

local following = false
local followTarget = nil
local heartbeatConn
local selectedPlayer = nil
local isCollapsed = false

local function startFollow(player)
    followTarget = player
    following = true
    if heartbeatConn then heartbeatConn:Disconnect() end
    heartbeatConn = RunService.Heartbeat:Connect(function()
        if following and followTarget and followTarget.Character and followTarget.Character:FindFirstChild("HumanoidRootPart") then
            local targetHRP = followTarget.Character.HumanoidRootPart
            local myChar = localPlayer.Character or localPlayer.CharacterAdded:Wait()
            local myHRP = myChar:FindFirstChild("HumanoidRootPart")
            if myHRP then
                if posMode == "behind" then
                    myHRP.CFrame = targetHRP.CFrame * CFrame.new(0, 0, 1)
                elseif posMode == "top" then
                    myHRP.CFrame = targetHRP.CFrame * CFrame.new(0, 5, 0)
                elseif posMode == "front" then
                    myHRP.CFrame = (targetHRP.CFrame * CFrame.new(0, 3, -1)) * CFrame.Angles(0, math.rad(180), 0)
                    local humanoid = myChar:FindFirstChildOfClass("Humanoid")
                    if humanoid then
                        local anim = Instance.new("Animation")
                        anim.AnimationId = "rbxassetid://148840371"
                        local track = humanoid:LoadAnimation(anim)
                        track:Play()
                    end
                end
            end
        end
    end)
end

local function stopFollow()
    following = false
    followTarget = nil
    if heartbeatConn then heartbeatConn:Disconnect() end
    local humanoid = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        for _, track in pairs(humanoid:GetPlayingAnimationTracks()) do
            track:Stop()
        end
    end
end

local function updatePlayerList()
    for _, child in pairs(playerListFrame:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= localPlayer then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, 0, 0, 30)
            btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.TextWrapped = true
            btn.Text = "  " .. player.DisplayName .. " (@" .. player.Name .. ")"
            btn.TextXAlignment = Enum.TextXAlignment.Left
            btn.Parent = playerListFrame
            btn.MouseButton1Click:Connect(function()
                selectedPlayer = player
                dropdownBtn.Text = "  เลือกไอควายนี้: " .. player.DisplayName .. "   ▼"
                playerListFrame.Visible = false
            end)
        end
    end
    playerListFrame.CanvasSize = UDim2.new(0, 0, 0, #Players:GetPlayers() * 32)
end

dropdownBtn.MouseButton1Click:Connect(function()
    playerListFrame.Visible = not playerListFrame.Visible
    if playerListFrame.Visible then updatePlayerList() end
end)

toggleBtn.MouseButton1Click:Connect(function()
    isCollapsed = not isCollapsed
    if isCollapsed then
        contentFrame.Visible = false
        frame.Size = UDim2.new(0, 320, 0, 40)
        toggleBtn.Text = "👉"
    else
        contentFrame.Visible = true
        frame.Size = UDim2.new(0, 320, 0, 200)
        toggleBtn.Text = "👌"
    end
end)

Players.PlayerAdded:Connect(updatePlayerList)
Players.PlayerRemoving:Connect(updatePlayerList)
updatePlayerList()

local quickFrame = Instance.new("Frame")
quickFrame.Size = UDim2.new(0, 90, 0, 60)
quickFrame.Position = UDim2.new(1, -100, 0.5, -30)
quickFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
quickFrame.Visible = false
quickFrame.Active = true
quickFrame.Parent = FollowScreenGui

MakeDraggableAndClamped(quickFrame)

local quickCorner = Instance.new("UICorner")
quickCorner.CornerRadius = UDim.new(0, 8)
quickCorner.Parent = quickFrame

local qFollow = Instance.new("TextButton")
qFollow.Size = UDim2.new(1, -8, 0, 22)
qFollow.Position = UDim2.new(0, 4, 0, 4)
qFollow.Text = "ติดวานมัน🖕"
qFollow.BackgroundColor3 = Color3.fromRGB(0, 140, 0)
qFollow.TextColor3 = Color3.fromRGB(255,255,255)
qFollow.Font = Enum.Font.GothamBold
qFollow.TextSize = 12
qFollow.Parent = quickFrame

local qCancel = Instance.new("TextButton")
qCancel.Size = UDim2.new(1, -8, 0, 22)
qCancel.Position = UDim2.new(0, 4, 0, 32)
qCancel.Text = "ยกเลิกติดวานมัน🖕"
qCancel.BackgroundColor3 = Color3.fromRGB(160,0,0)
qCancel.TextColor3 = Color3.fromRGB(255,255,255)
qCancel.Font = Enum.Font.GothamBold
qCancel.TextSize = 12
qCancel.Parent = quickFrame

quickPanelBtn.MouseButton1Click:Connect(function()
    quickFrame.Visible = not quickFrame.Visible
end)
qFollow.MouseButton1Click:Connect(function() if selectedPlayer then startFollow(selectedPlayer) end end)
qCancel.MouseButton1Click:Connect(function() stopFollow() end)


-- ==========================================
-- [[ 2. โค้ดเดิม: ระบบบันทึกพิกัด (TP Manager) ]]
-- ==========================================
local TeleportScreenGui = Instance.new("ScreenGui")
TeleportScreenGui.Name = "TeleportSystem"
TeleportScreenGui.ResetOnSpawn = false
TeleportScreenGui.Enabled = false -- ปิดไว้แต่แรก รอเปิดจากแผงหลัก
TeleportScreenGui.Parent = CoreGui

local TPMainFrame = Instance.new("Frame")
local TPTitleLabel = Instance.new("TextLabel")
local SaveBtn = Instance.new("TextButton")
local ListBtn = Instance.new("TextButton")
local ListFrame = Instance.new("Frame")
local ScrollFrame = Instance.new("ScrollingFrame")
local UIListLayout = Instance.new("UIListLayout")
local MinimizeBtn = Instance.new("TextButton") 

local function Modernize(obj, radius, strokeColor)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = radius or UDim.new(0, 8)
    corner.Parent = obj
    if strokeColor then
        local stroke = Instance.new("UIStroke")
        stroke.Color = strokeColor
        stroke.Thickness = 1.5
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Parent = obj
    end
end

TPMainFrame.Name = "MainFrame"
TPMainFrame.Parent = TeleportScreenGui
TPMainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
TPMainFrame.Position = UDim2.new(0.1, 0, 0.1, 0)
TPMainFrame.Size = UDim2.new(0, 200, 0, 150)
TPMainFrame.Active = true
TPMainFrame.ClipsDescendants = true 
Modernize(TPMainFrame, UDim.new(0, 10), Color3.fromRGB(60, 60, 60))

MakeDraggableAndClamped(TPMainFrame)

TPTitleLabel.Name = "Title"
TPTitleLabel.Parent = TPMainFrame
TPTitleLabel.Size = UDim2.new(1, 0, 0, 35)
TPTitleLabel.Text = "TP MANAGER"
TPTitleLabel.Font = Enum.Font.GothamBold
TPTitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TPTitleLabel.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
Modernize(TPTitleLabel, UDim.new(0, 10))

MinimizeBtn.Name = "MinimizeBtn"
MinimizeBtn.Parent = TPMainFrame
MinimizeBtn.Size = UDim2.new(0, 25, 0, 25)
MinimizeBtn.Position = UDim2.new(1, -30, 0, 5)
MinimizeBtn.Text = "-"
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.TextSize = 20
MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
MinimizeBtn.ZIndex = 2
Modernize(MinimizeBtn, UDim.new(0, 5))

SaveBtn.Name = "SaveBtn"
SaveBtn.Parent = TPMainFrame
SaveBtn.Position = UDim2.new(0.1, 0, 0.35, 0)
SaveBtn.Size = UDim2.new(0.8, 0, 0, 30)
SaveBtn.Text = "SAVE POSITION"
SaveBtn.Font = Enum.Font.GothamMedium
SaveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SaveBtn.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
Modernize(SaveBtn, UDim.new(0, 6))

ListBtn.Name = "ListBtn"
ListBtn.Parent = TPMainFrame
ListBtn.Position = UDim2.new(0.1, 0, 0.65, 0)
ListBtn.Size = UDim2.new(0.8, 0, 0, 30)
ListBtn.Text = "OPEN LIST"
ListBtn.Font = Enum.Font.GothamMedium
ListBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ListBtn.BackgroundColor3 = Color3.fromRGB(52, 152, 219)
Modernize(ListBtn, UDim.new(0, 6))

ListFrame.Name = "ListFrame"
ListFrame.Parent = TeleportScreenGui
ListFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
ListFrame.Position = UDim2.new(0.3, 0, 0.1, 0)
ListFrame.Size = UDim2.new(0, 300, 0, 400)
ListFrame.Visible = false
ListFrame.Active = true
Modernize(ListFrame, UDim.new(0, 10), Color3.fromRGB(80, 80, 80))

MakeDraggableAndClamped(ListFrame)

ScrollFrame.Name = "ScrollFrame"
ScrollFrame.Parent = ListFrame
ScrollFrame.Size = UDim2.new(1, -15, 1, -50)
ScrollFrame.Position = UDim2.new(0, 7, 0, 40)
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollFrame.ScrollBarThickness = 4
ScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)

UIListLayout.Parent = ScrollFrame
UIListLayout.Padding = UDim.new(0, 8)

local isMinimized = false
MinimizeBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        TPMainFrame:TweenSize(UDim2.new(0, 200, 0, 35), "Out", "Quad", 0.3, true)
        MinimizeBtn.Text = "+"
        SaveBtn.Visible = false
        ListBtn.Visible = false
    else
        TPMainFrame:TweenSize(UDim2.new(0, 200, 0, 150), "Out", "Quad", 0.3, true)
        MinimizeBtn.Text = "-"
        SaveBtn.Visible = true
        ListBtn.Visible = true
    end
end)

local savedLocations = {}
local MAX_LOCS = 20000

local function createEntry(pos, index)
    local EntryFrame = Instance.new("Frame")
    EntryFrame.Size = UDim2.new(1, -10, 0, 50)
    EntryFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    EntryFrame.Parent = ScrollFrame
    Modernize(EntryFrame, UDim.new(0, 6))

    local PosLabel = Instance.new("TextLabel")
    PosLabel.Size = UDim2.new(0.6, 0, 1, 0)
    PosLabel.Position = UDim2.new(0.02, 0, 0, 0)
    PosLabel.Text = string.format("ID: %d\n%.1f, %.1f, %.1f", index, pos.X, pos.Y, pos.Z)
    PosLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    PosLabel.Font = Enum.Font.Code
    PosLabel.TextXAlignment = Enum.TextXAlignment.Left
    PosLabel.BackgroundTransparency = 1
    PosLabel.Parent = EntryFrame

    local GoBtn = Instance.new("TextButton")
    GoBtn.Size = UDim2.new(0.15, 0, 0.7, 0)
    GoBtn.Position = UDim2.new(0.65, 0, 0.15, 0)
    GoBtn.Text = "TP"
    GoBtn.Font = Enum.Font.GothamBold
    GoBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    GoBtn.BackgroundColor3 = Color3.fromRGB(39, 174, 96)
    GoBtn.Parent = EntryFrame
    Modernize(GoBtn, UDim.new(0, 4))

    local DelBtn = Instance.new("TextButton")
    DelBtn.Size = UDim2.new(0.15, 0, 0.7, 0)
    DelBtn.Position = UDim2.new(0.82, 0, 0.15, 0)
    DelBtn.Text = "X"
    DelBtn.Font = Enum.Font.GothamBold
    DelBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    DelBtn.BackgroundColor3 = Color3.fromRGB(192, 57, 43)
    DelBtn.Parent = EntryFrame
    Modernize(DelBtn, UDim.new(0, 4))

    GoBtn.MouseButton1Click:Connect(function()
        game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(pos)
    end)
    DelBtn.MouseButton1Click:Connect(function()
        table.remove(savedLocations, index)
        refreshList()
    end)
end

function refreshList()
    for _, child in pairs(ScrollFrame:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    for i, pos in ipairs(savedLocations) do
        createEntry(pos, i)
    end
    ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, #savedLocations * 58)
end

SaveBtn.MouseButton1Click:Connect(function()
    if #savedLocations < MAX_LOCS then
        local currentPos = game.Players.LocalPlayer.Character.HumanoidRootPart.Position
        table.insert(savedLocations, currentPos)
        refreshList()
    end
end)

ListBtn.MouseButton1Click:Connect(function()
    ListFrame.Visible = not ListFrame.Visible
end)


-- ==========================================
-- [[ Custom UI Library (Premium Upgrade) ]]
-- ==========================================
local CustomUI = {}
CustomUI.__index = CustomUI

if CoreGui:FindFirstChild("BOSS69_CustomUI") then
    CoreGui:FindFirstChild("BOSS69_CustomUI"):Destroy()
end
local MasterScreenGui = Instance.new("ScreenGui")
MasterScreenGui.Name = "BOSS69_CustomUI"
MasterScreenGui.ResetOnSpawn = false
MasterScreenGui.DisplayOrder = 2147483647
MasterScreenGui.Parent = CoreGui

function CustomUI:Window(options)
    local title = options.Title or "UI"
    local size = options.Size or UDim2.new(0, 520, 0, 420)
    
    local MainFrame = Instance.new("Frame")
    MainFrame.Size = size
    MainFrame.Position = UDim2.new(0.5, -size.X.Offset/2, 0.5, -size.Y.Offset/2)
    MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 18) 
    MainFrame.BorderSizePixel = 0
    MainFrame.ClipsDescendants = true 
    MainFrame.Parent = MasterScreenGui
    
    local MainCorner = Instance.new("UICorner")
    MainCorner.CornerRadius = UDim.new(0, 10)
    MainCorner.Parent = MainFrame

    local MainStroke = Instance.new("UIStroke")
    MainStroke.Color = Color3.fromRGB(0, 200, 100)
    MainStroke.Thickness = 1.5
    MainStroke.Transparency = 0.3
    MainStroke.Parent = MainFrame

    MakeDraggableAndClamped(MainFrame)

    local FloatingBtn = Instance.new("TextButton")
    FloatingBtn.Size = UDim2.new(0, 50, 0, 50)
    FloatingBtn.Position = UDim2.new(1, -70, 0, 20)
    FloatingBtn.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
    FloatingBtn.Text = "B" 
    FloatingBtn.TextColor3 = Color3.fromRGB(0, 255, 130)
    FloatingBtn.Font = Enum.Font.GothamBlack
    FloatingBtn.TextSize = 26
    FloatingBtn.Parent = MasterScreenGui

    local FloatCorner = Instance.new("UICorner")
    FloatCorner.CornerRadius = UDim.new(1, 0)
    FloatCorner.Parent = FloatingBtn

    local FloatStroke = Instance.new("UIStroke")
    FloatStroke.Color = Color3.fromRGB(0, 255, 130)
    FloatStroke.Thickness = 2.5
    FloatStroke.Transparency = 0.1
    FloatStroke.Parent = FloatingBtn

    MakeDraggableAndClamped(FloatingBtn)

    local isPanelOpen = true
    local function TogglePanel()
        isPanelOpen = not isPanelOpen
        if isPanelOpen then
            MainFrame.Visible = true
            TweenService:Create(MainFrame, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = size}):Play()
            TweenService:Create(FloatStroke, TweenInfo.new(0.3), {Color = Color3.fromRGB(0, 255, 130)}):Play()
        else
            local tween = TweenService:Create(MainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = UDim2.new(0, 0, 0, 0)})
            tween:Play()
            TweenService:Create(FloatStroke, TweenInfo.new(0.3), {Color = Color3.fromRGB(150, 150, 150)}):Play()
            tween.Completed:Connect(function()
                if not isPanelOpen then MainFrame.Visible = false end
            end)
        end
    end
    FloatingBtn.MouseButton1Click:Connect(TogglePanel)

    local TopBar = Instance.new("Frame")
    TopBar.Size = UDim2.new(1, 0, 0, 40)
    TopBar.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    TopBar.BorderSizePixel = 0
    TopBar.Parent = MainFrame
    
    local TopBarLine = Instance.new("Frame")
    TopBarLine.Size = UDim2.new(1, 0, 0, 1)
    TopBarLine.Position = UDim2.new(0, 0, 1, -1)
    TopBarLine.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    TopBarLine.BorderSizePixel = 0
    TopBarLine.Parent = TopBar

    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Size = UDim2.new(1, -50, 1, 0)
    TitleLabel.Position = UDim2.new(0, 15, 0, 0)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Text = title
    TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    TitleLabel.Font = Enum.Font.GothamBlack
    TitleLabel.TextSize = 15
    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    TitleLabel.Parent = TopBar

    local MinimizeBtn = Instance.new("TextButton")
    MinimizeBtn.Size = UDim2.new(0, 30, 0, 30)
    MinimizeBtn.Position = UDim2.new(1, -35, 0, 5)
    MinimizeBtn.BackgroundTransparency = 1
    MinimizeBtn.Text = "-"
    MinimizeBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    MinimizeBtn.Font = Enum.Font.GothamBlack
    MinimizeBtn.TextSize = 24
    MinimizeBtn.Parent = TopBar

    MinimizeBtn.MouseButton1Click:Connect(function() if isPanelOpen then TogglePanel() end end)
    MinimizeBtn.MouseEnter:Connect(function() TweenService:Create(MinimizeBtn, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(255, 255, 255)}):Play() end)
    MinimizeBtn.MouseLeave:Connect(function() TweenService:Create(MinimizeBtn, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(200, 200, 200)}):Play() end)

    if options.Config and options.Config.Keybind then
        UserInputService.InputBegan:Connect(function(input, gp)
            if not gp and input.KeyCode == options.Config.Keybind then
                MasterScreenGui.Enabled = not MasterScreenGui.Enabled
            end
        end)
    end

    local TabContainer = Instance.new("Frame")
    TabContainer.Size = UDim2.new(0, 130, 1, -40)
    TabContainer.Position = UDim2.new(0, 0, 0, 40)
    TabContainer.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    TabContainer.BorderSizePixel = 0
    TabContainer.Parent = MainFrame
    
    local TabListLayout = Instance.new("UIListLayout")
    TabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    TabListLayout.Padding = UDim.new(0, 6)
    TabListLayout.Parent = TabContainer

    local TabPadding = Instance.new("UIPadding")
    TabPadding.PaddingTop = UDim.new(0, 12)
    TabPadding.PaddingLeft = UDim.new(0, 8)
    TabPadding.PaddingRight = UDim.new(0, 8)
    TabPadding.Parent = TabContainer

    local ContentContainer = Instance.new("Frame")
    ContentContainer.Size = UDim2.new(1, -130, 1, -40)
    ContentContainer.Position = UDim2.new(0, 130, 0, 40)
    ContentContainer.BackgroundTransparency = 1
    ContentContainer.Parent = MainFrame

    local windowObj = {
        MainFrame = MainFrame,
        TabContainer = TabContainer,
        ContentContainer = ContentContainer,
        Tabs = {},
        FirstTab = true
    }
    
    function windowObj:Tab(tabOptions)
        local tabTitle = tabOptions.Title or "Tab"
        
        local TabBtn = Instance.new("TextButton")
        TabBtn.Size = UDim2.new(1, 0, 0, 32)
        TabBtn.BackgroundColor3 = self.FirstTab and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(30, 30, 35)
        TabBtn.Text = tabTitle
        TabBtn.TextColor3 = self.FirstTab and Color3.fromRGB(20, 20, 20) or Color3.fromRGB(200, 200, 200)
        TabBtn.Font = Enum.Font.GothamBold
        TabBtn.TextSize = 13
        TabBtn.Parent = self.TabContainer
        Instance.new("UICorner", TabBtn).CornerRadius = UDim.new(0, 6)

        local ScrollContent = Instance.new("ScrollingFrame")
        ScrollContent.Size = UDim2.new(1, 0, 1, 0)
        ScrollContent.BackgroundTransparency = 1
        ScrollContent.ScrollBarThickness = 3
        ScrollContent.ScrollBarImageColor3 = Color3.fromRGB(0, 200, 100)
        ScrollContent.Visible = self.FirstTab
        ScrollContent.Parent = self.ContentContainer
        
        local ScrollLayout = Instance.new("UIListLayout")
        ScrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
        ScrollLayout.Padding = UDim.new(0, 10)
        ScrollLayout.Parent = ScrollContent
        
        local ScrollPadding = Instance.new("UIPadding")
        ScrollPadding.PaddingTop = UDim.new(0, 15)
        ScrollPadding.PaddingLeft = UDim.new(0, 15)
        ScrollPadding.PaddingRight = UDim.new(0, 15)
        ScrollPadding.PaddingBottom = UDim.new(0, 15)
        ScrollPadding.Parent = ScrollContent

        table.insert(self.Tabs, {Btn = TabBtn, Content = ScrollContent})

        TabBtn.MouseButton1Click:Connect(function()
            for _, t in pairs(self.Tabs) do
                TweenService:Create(t.Btn, TweenInfo.new(0.2), {
                    BackgroundColor3 = Color3.fromRGB(30, 30, 35),
                    TextColor3 = Color3.fromRGB(200, 200, 200)
                }):Play()
                t.Content.Visible = false
            end
            TweenService:Create(TabBtn, TweenInfo.new(0.2), {
                BackgroundColor3 = Color3.fromRGB(0, 200, 100),
                TextColor3 = Color3.fromRGB(20, 20, 20)
            }):Play()
            ScrollContent.Visible = true
        end)

        ScrollLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            ScrollContent.CanvasSize = UDim2.new(0, 0, 0, ScrollLayout.AbsoluteContentSize.Y + 30)
        end)

        self.FirstTab = false
        local tabElements = {}

        function tabElements:Section(secOptions)
            local secLabel = Instance.new("TextLabel")
            secLabel.Size = UDim2.new(1, 0, 0, 24)
            secLabel.BackgroundTransparency = 1
            secLabel.Text = secOptions.Title or "Section"
            secLabel.TextColor3 = Color3.fromRGB(0, 255, 150)
            secLabel.Font = Enum.Font.GothamBlack
            secLabel.TextSize = 14
            secLabel.TextXAlignment = Enum.TextXAlignment.Left
            secLabel.Parent = ScrollContent
        end

        -- ==========================================
        -- ฟังก์ชัน Toggle ที่อัปเดตสถานะได้จากภายนอก
        -- ==========================================
        function tabElements:Toggle(togOptions)
            local state = togOptions.Value or false
            local cb = togOptions.Callback or function() end

            local TogFrame = Instance.new("Frame")
            TogFrame.Size = UDim2.new(1, 0, 0, 40)
            TogFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
            TogFrame.Parent = ScrollContent
            Instance.new("UICorner", TogFrame).CornerRadius = UDim.new(0, 6)
            
            local TogStroke = Instance.new("UIStroke")
            TogStroke.Color = Color3.fromRGB(40, 40, 50)
            TogStroke.Parent = TogFrame

            local TogLabel = Instance.new("TextLabel")
            TogLabel.Size = UDim2.new(1, -60, 1, 0)
            TogLabel.Position = UDim2.new(0, 12, 0, 0)
            TogLabel.BackgroundTransparency = 1
            TogLabel.Text = togOptions.Title or "Toggle"
            TogLabel.TextColor3 = Color3.fromRGB(230, 230, 230)
            TogLabel.Font = Enum.Font.GothamSemibold
            TogLabel.TextSize = 13
            TogLabel.TextXAlignment = Enum.TextXAlignment.Left
            TogLabel.Parent = TogFrame

            local SwitchBg = Instance.new("Frame")
            SwitchBg.Size = UDim2.new(0, 44, 0, 22)
            SwitchBg.Position = UDim2.new(1, -55, 0.5, -11)
            SwitchBg.BackgroundColor3 = state and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(40, 40, 45)
            SwitchBg.Parent = TogFrame
            Instance.new("UICorner", SwitchBg).CornerRadius = UDim.new(1, 0)

            local SwitchKnob = Instance.new("Frame")
            SwitchKnob.Size = UDim2.new(0, 18, 0, 18)
            SwitchKnob.Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
            SwitchKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            SwitchKnob.Parent = SwitchBg
            Instance.new("UICorner", SwitchKnob).CornerRadius = UDim.new(1, 0)

            local clickOverlay = Instance.new("TextButton")
            clickOverlay.Size = UDim2.new(1, 0, 1, 0)
            clickOverlay.BackgroundTransparency = 1
            clickOverlay.Text = ""
            clickOverlay.Parent = TogFrame

            local function fire()
                state = not state
                cb(state)
                local goalBgColor = state and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(40, 40, 45)
                local goalKnobPos = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
                local goalStroke = state and Color3.fromRGB(0, 150, 80) or Color3.fromRGB(40, 40, 50)
                TweenService:Create(SwitchBg, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = goalBgColor}):Play()
                TweenService:Create(SwitchKnob, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = goalKnobPos}):Play()
                TweenService:Create(TogStroke, TweenInfo.new(0.25), {Color = goalStroke}):Play()
            end
            
            clickOverlay.MouseButton1Click:Connect(fire)
            return { 
                Set = function(newState) 
                    if state ~= newState then fire() end 
                end 
            }
        end

        function tabElements:Button(btnOptions)
            local cb = btnOptions.Callback or function() end

            local BtnFrame = Instance.new("TextButton")
            BtnFrame.Size = UDim2.new(1, 0, 0, 36)
            BtnFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
            BtnFrame.Text = btnOptions.Title or "Button"
            BtnFrame.TextColor3 = Color3.fromRGB(255, 255, 255)
            BtnFrame.Font = Enum.Font.GothamBold
            BtnFrame.TextSize = 13
            BtnFrame.Parent = ScrollContent
            Instance.new("UICorner", BtnFrame).CornerRadius = UDim.new(0, 6)
            
            local BtnStroke = Instance.new("UIStroke")
            BtnStroke.Color = Color3.fromRGB(50, 50, 60)
            BtnStroke.Parent = BtnFrame

            BtnFrame.MouseButton1Down:Connect(function() TweenService:Create(BtnFrame, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(0, 180, 90)}):Play() end)
            BtnFrame.MouseButton1Up:Connect(function() TweenService:Create(BtnFrame, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(35, 35, 40)}):Play() cb() end)
            BtnFrame.MouseEnter:Connect(function() TweenService:Create(BtnFrame, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(35, 35, 40)}):Play() end)
            BtnFrame.MouseLeave:Connect(function() TweenService:Create(BtnFrame, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(30, 30, 35)}):Play() end)
        end

        function tabElements:Slider(sldOptions)
            local min = sldOptions.Min or 0
            local max = sldOptions.Max or 100
            local val = sldOptions.Value or min
            local cb = sldOptions.Callback or function() end

            local SldFrame = Instance.new("Frame")
            SldFrame.Size = UDim2.new(1, 0, 0, 50)
            SldFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
            SldFrame.Parent = ScrollContent
            Instance.new("UICorner", SldFrame).CornerRadius = UDim.new(0, 6)
            Instance.new("UIStroke", SldFrame).Color = Color3.fromRGB(40, 40, 50)

            local SldLabel = Instance.new("TextLabel")
            SldLabel.Size = UDim2.new(1, -20, 0, 20)
            SldLabel.Position = UDim2.new(0, 12, 0, 6)
            SldLabel.BackgroundTransparency = 1
            SldLabel.Text = sldOptions.Title .. " : " .. tostring(val)
            SldLabel.TextColor3 = Color3.fromRGB(230, 230, 230)
            SldLabel.Font = Enum.Font.GothamSemibold
            SldLabel.TextSize = 13
            SldLabel.TextXAlignment = Enum.TextXAlignment.Left
            SldLabel.Parent = SldFrame

            local Track = Instance.new("Frame")
            Track.Size = UDim2.new(1, -24, 0, 6)
            Track.Position = UDim2.new(0, 12, 0, 35)
            Track.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
            Track.Parent = SldFrame
            Instance.new("UICorner", Track).CornerRadius = UDim.new(1, 0)

            local Fill = Instance.new("Frame")
            local percent = (val - min) / (max - min)
            Fill.Size = UDim2.new(percent, 0, 1, 0)
            Fill.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
            Fill.Parent = Track
            Instance.new("UICorner", Fill).CornerRadius = UDim.new(1, 0)

            local sldBtn = Instance.new("TextButton")
            sldBtn.Size = UDim2.new(1, 0, 1, 20)
            sldBtn.Position = UDim2.new(0, 0, 0, -10)
            sldBtn.BackgroundTransparency = 1
            sldBtn.Text = ""
            sldBtn.Parent = Track

            local sldDrag = false
            sldBtn.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then sldDrag = true end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then sldDrag = false end
            end)
            UserInputService.InputChanged:Connect(function(input)
                if sldDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    local mathClamp = math.clamp((input.Position.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
                    local finalVal = math.floor(min + ((max - min) * mathClamp))
                    Fill.Size = UDim2.new(mathClamp, 0, 1, 0)
                    SldLabel.Text = sldOptions.Title .. " : " .. tostring(finalVal)
                    cb(finalVal)
                end
            end)
        end

        function tabElements:Textbox(txtOptions)
            local cb = txtOptions.Callback or function() end

            local TxtFrame = Instance.new("Frame")
            TxtFrame.Size = UDim2.new(1, 0, 0, 42)
            TxtFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
            TxtFrame.Parent = ScrollContent
            Instance.new("UICorner", TxtFrame).CornerRadius = UDim.new(0, 6)
            Instance.new("UIStroke", TxtFrame).Color = Color3.fromRGB(40, 40, 50)

            local TxtLabel = Instance.new("TextLabel")
            TxtLabel.Size = UDim2.new(0.5, 0, 1, 0)
            TxtLabel.Position = UDim2.new(0, 12, 0, 0)
            TxtLabel.BackgroundTransparency = 1
            TxtLabel.Text = txtOptions.Title or "Textbox"
            TxtLabel.TextColor3 = Color3.fromRGB(230, 230, 230)
            TxtLabel.Font = Enum.Font.GothamSemibold
            TxtLabel.TextSize = 13
            TxtLabel.TextXAlignment = Enum.TextXAlignment.Left
            TxtLabel.Parent = TxtFrame

            local Box = Instance.new("TextBox")
            Box.Size = UDim2.new(0.4, 0, 0, 28)
            Box.Position = UDim2.new(0.6, -12, 0.5, -14)
            Box.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
            Box.Text = txtOptions.Value or ""
            Box.PlaceholderText = txtOptions.Placeholder or ""
            Box.TextColor3 = Color3.fromRGB(0, 200, 100)
            Box.Font = Enum.Font.GothamBold
            Box.TextSize = 12
            Box.ClearTextOnFocus = txtOptions.ClearTextOnFocus or false
            Box.Parent = TxtFrame
            Instance.new("UICorner", Box).CornerRadius = UDim.new(0, 4)
            Instance.new("UIStroke", Box).Color = Color3.fromRGB(50, 50, 60)

            Box.FocusLost:Connect(function() cb(Box.Text) end)
        end

        return tabElements
    end

    function windowObj:Notify(notifOptions)
        print("[BOSS69 NOTIFY]:", notifOptions.Title, "-", notifOptions.Desc)
    end

    return windowObj
end


-- ==========================================
-- [[ การสร้าง UI แผงหลักด้วย Library ]]
-- ==========================================
local Window = CustomUI:Window({
    Title = " [ BOSS69 ] - Premium Build",
    Config = {
        Keybind = Enum.KeyCode.LeftControl,
        Size = UDim2.new(0, 520, 0, 420)
    }
})

-- ===================================
-- [[ TAB 1: ฟังก์ชันหลัก ]]
-- ===================================
local Tab1 = Window:Tab({Title = "ฟังก์ชันหลัก"})

Tab1:Section({Title = "เปิด/ปิด แผง UI ภายนอก"})

-- ปุ่มเปิด/ปิด Follow UI
Tab1:Toggle({
    Title = "เปิดแผง ตามติดชีวิตวาน (Follow UI)",
    Value = false,
    Callback = function(v)
        if CoreGui:FindFirstChild("FollowSystemGui") then
            CoreGui.FollowSystemGui.Enabled = v
        end
    end
})

-- ปุ่มเปิด/ปิด TP Manager UI
Tab1:Toggle({
    Title = "เปิดแผง ระบบบันทึกพิกัด (TP Manager)",
    Value = false,
    Callback = function(v)
        if CoreGui:FindFirstChild("TeleportSystem") then
            CoreGui.TeleportSystem.Enabled = v
        end
    end
})

Tab1:Section({Title = "ระบบทั่วไป"})

local InstantTakeConnection = nil
Tab1:Toggle({
    Title = "Instant Take (เก็บของทันที)",
    Value = false,
    Callback = function(v)
        if v then
            local function modifyPrompt(obj) if obj:IsA("ProximityPrompt") then obj.HoldDuration = 0 end end
            for _, obj in pairs(workspace:GetDescendants()) do modifyPrompt(obj) end
            InstantTakeConnection = workspace.DescendantAdded:Connect(modifyPrompt)
        else
            if InstantTakeConnection then InstantTakeConnection:Disconnect() InstantTakeConnection = nil end
            for _, obj in pairs(workspace:GetDescendants()) do if obj:IsA("ProximityPrompt") then obj.HoldDuration = 1 end end
        end
    end
})

-- เก็บตัวแปร Toggle ของ FLY เอาไว้เรียกใช้ตอนท้ายสคริปต์
local flyToggle = Tab1:Toggle({
    Title = "เปิดใช้งานเมนูบิน (Fly GUI)",
    Value = false,
    Callback = function(v)
        if v then LoadUltraFlyGUI() else
            if CoreGui:FindFirstChild("UltraFlyCustomDrag") then CoreGui.UltraFlyCustomDrag.Enabled = false end
        end
    end
})

Tab1:Toggle({
    Title = "เดินทะลุกำแพง (Noclip)",
    Value = false,
    Callback = function(v)
        if v then
            NoclipLoop = RunService.Stepped:Connect(function()
                if localPlayer.Character then
                    for _, part in pairs(localPlayer.Character:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end
                end
            end)
        else
            if NoclipLoop then NoclipLoop:Disconnect() NoclipLoop = nil end
            if localPlayer.Character then
                for _, part in pairs(localPlayer.Character:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = true end end
            end
        end
    end
})

Tab1:Toggle({
    Title = "มองผู้เล่น (ESP)",
    Value = false,
    Callback = function(v)
        ESP_Enabled = v
        if v then
            for _, plr in pairs(Players:GetPlayers()) do if plr ~= localPlayer then CreateESP(plr) end end
            ESP_AddConnection = Players.PlayerAdded:Connect(function(plr)
                if ESP_Enabled then plr.CharacterAdded:Wait() task.wait(1) CreateESP(plr) end
            end)
            ESP_RemoveConnection = Players.PlayerRemoving:Connect(function(plr)
                if ESP_Storage[plr] then ESP_Storage[plr]:Destroy() ESP_Storage[plr] = nil end
            end)
        else
            for _, bbg in pairs(ESP_Storage) do bbg:Destroy() end
            ESP_Storage = {}
            if ESP_AddConnection then ESP_AddConnection:Disconnect() ESP_AddConnection = nil end
            if ESP_RemoveConnection then ESP_RemoveConnection:Disconnect() ESP_RemoveConnection = nil end
        end
    end
})

Tab1:Section({Title = "ความเร็วและการมองเห็น"})

Tab1:Toggle({
    Title = "เปิดใช้งาน วิ่งไว",
    Value = false,
    Callback = function(v)
        SpeedEnabled = v
        if not v and localPlayer.Character then localPlayer.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = 16 end
    end
})
Tab1:Slider({
    Title = "ปรับความเร็ว", 
    Min = 16, 
    Max = 500, 
    Value = 16, 
    Callback = function(v) SpeedValue = v end
})
Tab1:Textbox({
    Title = "พิมพ์ตัวเลขความเร็ว",
    Placeholder = "ใส่เลข...",
    Value = "16",
    ClearTextOnFocus = false,
    Callback = function(v)
        local num = tonumber(v)
        if num then SpeedValue = num end
    end
})

Tab1:Toggle({
    Title = "เปิดใช้งาน แมพสว่าง",
    Value = false,
    Callback = function(v)
        BrightEnabled = v
        if not v then
            Lighting.Brightness = DefaultBrightness
            Lighting.ClockTime = DefaultClockTime
            Lighting.GlobalShadows = DefaultGlobalShadows
        else Lighting.GlobalShadows = false end
    end
})
Tab1:Slider({
    Title = "แถบปรับความสว่าง",
    Min = 0, 
    Max = 50, 
    Value = 2,
    Callback = function(v) BrightValue = v end
})
Tab1:Textbox({
    Title = "พิมพ์ตัวเลขความสว่าง",
    Placeholder = "ใส่เลข...",
    Value = "2",
    ClearTextOnFocus = false,
    Callback = function(v)
        local num = tonumber(v)
        if num then BrightValue = num end
    end
})

-- ===================================
-- [[ TAB 2: สคริปต์ภายนอก & แก้บัค ]]
-- ===================================
local Tab2 = Window:Tab({Title = "ควย"})

Tab2:Section({Title = "โหลดสคริปต์เสริม"})
Tab2:Button({Title = "รันสคริปต์บิน (Nameless Admin)", Callback = function() loadstring(game:HttpGet("https://rawscripts.net/raw/Universal-Script-nameless-admin-15646"))() end})
Tab2:Button({
    Title = "ปลดล็อกมุมกล้อง",
    Callback = function()
        local lp = game.Players.LocalPlayer
        lp.CameraMaxZoomDistance = 100000
        lp.CameraMinZoomDistance = 0.5
        lp.CameraMode = Enum.CameraMode.Classic
        workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
    end
})
Tab2:Button({Title = "โหลดสคริปต์เสริม 1", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/oopplprt041-crypto/Sjejjwueuruurrururururruru/refs/heads/main/Yyyyyyyyyyyyyy.lua"))() end})

Tab2:Section({Title = "แก้บัคตัวละคร"})
Tab2:Button({
    Title = "💀 รีเซ็ตตัวละคร (ตาย)",
    Callback = function()
        if localPlayer.Character and localPlayer.Character:FindFirstChild("Humanoid") then
            localPlayer.Character.Humanoid.Health = 0
        end
    end
})

-- ==========================================
-- [[ ลูปทำงานเบื้องหลังภาพรวม ]]
-- ==========================================
RunService.Heartbeat:Connect(function()
    if SpeedEnabled and localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid") then
        localPlayer.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = SpeedValue
    end
    if BrightEnabled then 
        Lighting.Brightness = BrightValue 
        Lighting.ClockTime = 14 
    end
end)

Window:Notify({
    Title = "BOSS69",
    Desc = "ระบบ UI Premium รันเสร็จสิ้น!"
})

-- ==========================================
-- [[ ระบบออโต้รัน FLY (Auto Start) ]]
-- ==========================================
-- สั่งให้เปิด FLY อัตโนมัติทันทีเมื่อรันสคริปต์เสร็จ และเปลี่ยนสีปุ่มในแผงเป็นสีเขียว
flyToggle.Set(true)
