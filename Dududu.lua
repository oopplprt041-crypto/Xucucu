-- ==========================================
-- [[ ตัวแปรและฟังก์ชันระบบหลัก ]]
-- ==========================================
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService") 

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
    TextLabel.TextSize = 10
    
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
            stroke.Transparency = 0.5
            stroke.Parent = obj
        end
    end

    local flyBtn = Instance.new("TextButton")
    flyBtn.Size = UDim2.new(1, 0, 1, 0)
    flyBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    flyBtn.BorderSizePixel = 0
    flyBtn.Text = "FLY (F)" 
    flyBtn.TextColor3 = Color3.fromRGB(255, 60, 60)
    flyBtn.Font = Enum.Font.GothamBold
    flyBtn.TextSize = 14
    flyBtn.Parent = mainFrame
    applyStyle(flyBtn, 8, Color3.fromRGB(255, 60, 60))

    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0, 18, 0, 18)
    toggleBtn.Position = UDim2.new(1, 5, 0, 0)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    toggleBtn.BorderSizePixel = 0
    toggleBtn.Text = "+"
    toggleBtn.TextColor3 = Color3.new(1, 1, 1)
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.Parent = mainFrame
    applyStyle(toggleBtn, 5, Color3.fromRGB(100, 100, 100))

    local speedInput = Instance.new("TextBox")
    speedInput.Size = UDim2.new(1, 0, 0, 25)
    speedInput.Position = UDim2.new(0, 0, 1, 8)
    speedInput.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    speedInput.BorderSizePixel = 0
    speedInput.Text = "50"
    speedInput.PlaceholderText = "BOSS"
    speedInput.TextColor3 = Color3.new(1, 1, 1)
    speedInput.Font = Enum.Font.GothamSemibold
    speedInput.Visible = false
    speedInput.ClearTextOnFocus = false
    speedInput.Parent = mainFrame
    applyStyle(speedInput, 6, Color3.fromRGB(80, 80, 80))

    local dragging, dragInput, dragStart, startPos
    local function update(input)
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end

    flyBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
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
                flyBtn.TextColor3 = Color3.fromRGB(255, 60, 60)
                flyBtn.UIStroke.Color = Color3.fromRGB(255, 60, 60)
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
            flyBtn.TextColor3 = Color3.fromRGB(255, 60, 60)
            flyBtn.UIStroke.Color = Color3.fromRGB(255, 60, 60)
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
-- [[ Custom UI Library (สร้างเองทั้งหมด) ]]
-- ==========================================
local CustomUI = {}
CustomUI.__index = CustomUI

function CustomUI:Window(options)
    local title = options.Title or "UI"
    local size = options.Size or UDim2.new(0, 500, 0, 400)
    
    -- ลบอันเก่าถ้ามี
    if CoreGui:FindFirstChild("BOSS69_CustomUI") then
        CoreGui:FindFirstChild("BOSS69_CustomUI"):Destroy()
    end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "BOSS69_CustomUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.DisplayOrder = 2147483647
    ScreenGui.Parent = CoreGui

    local MainFrame = Instance.new("Frame")
    MainFrame.Size = size
    MainFrame.Position = UDim2.new(0.5, -size.X.Offset/2, 0.5, -size.Y.Offset/2)
    MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    MainFrame.BorderSizePixel = 0
    MainFrame.ClipsDescendants = true 
    MainFrame.Parent = ScreenGui
    
    local MainCorner = Instance.new("UICorner")
    MainCorner.CornerRadius = UDim.new(0, 8)
    MainCorner.Parent = MainFrame

    -- Dragging Logic (MainFrame)
    local dragging, dragInput, dragStart, startPos
    MainFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    MainFrame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- ==========================================
    -- [[ ปุ่มลอย (Floating Icon) อยู่ตลอดเวลา ]]
    -- ==========================================
    local FloatingBtn = Instance.new("TextButton")
    FloatingBtn.Size = UDim2.new(0, 45, 0, 45)
    FloatingBtn.Position = UDim2.new(1, -60, 0, 20) -- มุมขวาบนของหน้าจอ
    FloatingBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    FloatingBtn.Text = "B" -- โลโก้ B (Boss)
    FloatingBtn.TextColor3 = Color3.fromRGB(0, 200, 100)
    FloatingBtn.Font = Enum.Font.GothamBold
    FloatingBtn.TextSize = 22
    FloatingBtn.Visible = true -- โชว์ตลอดเวลาตั้งแต่รันสคริปต์
    FloatingBtn.Parent = ScreenGui

    local FloatCorner = Instance.new("UICorner")
    FloatCorner.CornerRadius = UDim.new(1, 0) -- วงกลม 100%
    FloatCorner.Parent = FloatingBtn

    local FloatStroke = Instance.new("UIStroke")
    FloatStroke.Color = Color3.fromRGB(0, 200, 100)
    FloatStroke.Thickness = 2
    FloatStroke.Parent = FloatingBtn

    -- ลากปุ่มลอยได้
    local floatDragging, floatDragInput, floatDragStart, floatStartPos
    FloatingBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            floatDragging = true
            floatDragStart = input.Position
            floatStartPos = FloatingBtn.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then floatDragging = false end
            end)
        end
    end)
    FloatingBtn.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then floatDragInput = input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == floatDragInput and floatDragging then
            local delta = input.Position - floatDragStart
            FloatingBtn.Position = UDim2.new(floatStartPos.X.Scale, floatStartPos.X.Offset + delta.X, floatStartPos.Y.Scale, floatStartPos.Y.Offset + delta.Y)
        end
    end)

    -- สถานะของแผงหลัก (เริ่มมาเปิดอยู่)
    local isPanelOpen = true

    -- ฟังก์ชันเปิด/ปิด แผงหลัก
    local function TogglePanel()
        isPanelOpen = not isPanelOpen
        if isPanelOpen then
            MainFrame.Visible = true
            TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = size}):Play()
        else
            local tween = TweenService:Create(MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = UDim2.new(0, 0, 0, 0)})
            tween:Play()
            tween.Completed:Connect(function()
                if not isPanelOpen then
                    MainFrame.Visible = false
                end
            end)
        end
    end

    -- กดปุ่มลอยเพื่อ เปิด/ปิด แผงหลัก
    FloatingBtn.MouseButton1Click:Connect(TogglePanel)

    -- Topbar
    local TopBar = Instance.new("Frame")
    TopBar.Size = UDim2.new(1, 0, 0, 35)
    TopBar.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    TopBar.Parent = MainFrame
    local TopCorner = Instance.new("UICorner")
    TopCorner.CornerRadius = UDim.new(0, 8)
    TopCorner.Parent = TopBar
    
    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Size = UDim2.new(1, -80, 1, 0)
    TitleLabel.Position = UDim2.new(0, 10, 0, 0)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Text = title
    TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.TextSize = 14
    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    TitleLabel.Parent = TopBar

    -- ปุ่มปิดเมนูกากบาท (X) ลบ UI ทิ้งทั้งหมด
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 30, 0, 30)
    CloseBtn.Position = UDim2.new(1, -35, 0, 2)
    CloseBtn.BackgroundTransparency = 1
    CloseBtn.Text = "X"
    CloseBtn.TextColor3 = Color3.fromRGB(255, 60, 60)
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.TextSize = 16
    CloseBtn.Parent = TopBar
    CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

    -- ปุ่มพับเก็บหน้าต่างบน TopBar (-)
    local MinimizeBtn = Instance.new("TextButton")
    MinimizeBtn.Size = UDim2.new(0, 30, 0, 30)
    MinimizeBtn.Position = UDim2.new(1, -70, 0, 2)
    MinimizeBtn.BackgroundTransparency = 1
    MinimizeBtn.Text = "-"
    MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    MinimizeBtn.Font = Enum.Font.GothamBold
    MinimizeBtn.TextSize = 22
    MinimizeBtn.Parent = TopBar

    -- กดแล้วย่อเก็บ (ใช้ฟังก์ชัน TogglePanel เหมือนกัน)
    MinimizeBtn.MouseButton1Click:Connect(function()
        if isPanelOpen then TogglePanel() end
    end)

    -- Toggle UI visibility with Keybind (ซ่อนทั้งหมด)
    if options.Config and options.Config.Keybind then
        UserInputService.InputBegan:Connect(function(input, gp)
            if not gp and input.KeyCode == options.Config.Keybind then
                ScreenGui.Enabled = not ScreenGui.Enabled
            end
        end)
    end

    -- Tab Container
    local TabContainer = Instance.new("Frame")
    TabContainer.Size = UDim2.new(0, 120, 1, -35)
    TabContainer.Position = UDim2.new(0, 0, 0, 35)
    TabContainer.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    TabContainer.Parent = MainFrame
    
    local TabListLayout = Instance.new("UIListLayout")
    TabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    TabListLayout.Padding = UDim.new(0, 5)
    TabListLayout.Parent = TabContainer

    local TabPadding = Instance.new("UIPadding")
    TabPadding.PaddingTop = UDim.new(0, 10)
    TabPadding.PaddingLeft = UDim.new(0, 5)
    TabPadding.PaddingRight = UDim.new(0, 5)
    TabPadding.Parent = TabContainer

    -- Content Container
    local ContentContainer = Instance.new("Frame")
    ContentContainer.Size = UDim2.new(1, -120, 1, -35)
    ContentContainer.Position = UDim2.new(0, 120, 0, 35)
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
        TabBtn.Size = UDim2.new(1, 0, 0, 30)
        TabBtn.BackgroundColor3 = self.FirstTab and Color3.fromRGB(50, 50, 60) or Color3.fromRGB(40, 40, 45)
        TabBtn.Text = tabTitle
        TabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        TabBtn.Font = Enum.Font.GothamSemibold
        TabBtn.TextSize = 12
        TabBtn.Parent = self.TabContainer
        Instance.new("UICorner", TabBtn).CornerRadius = UDim.new(0, 6)

        local ScrollContent = Instance.new("ScrollingFrame")
        ScrollContent.Size = UDim2.new(1, 0, 1, 0)
        ScrollContent.BackgroundTransparency = 1
        ScrollContent.ScrollBarThickness = 4
        ScrollContent.Visible = self.FirstTab
        ScrollContent.Parent = self.ContentContainer
        
        local ScrollLayout = Instance.new("UIListLayout")
        ScrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
        ScrollLayout.Padding = UDim.new(0, 8)
        ScrollLayout.Parent = ScrollContent
        
        local ScrollPadding = Instance.new("UIPadding")
        ScrollPadding.PaddingTop = UDim.new(0, 10)
        ScrollPadding.PaddingLeft = UDim.new(0, 10)
        ScrollPadding.PaddingRight = UDim.new(0, 10)
        ScrollPadding.PaddingBottom = UDim.new(0, 10)
        ScrollPadding.Parent = ScrollContent

        table.insert(self.Tabs, {Btn = TabBtn, Content = ScrollContent})

        TabBtn.MouseButton1Click:Connect(function()
            for _, t in pairs(self.Tabs) do
                t.Btn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
                t.Content.Visible = false
            end
            TabBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
            ScrollContent.Visible = true
        end)

        ScrollLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            ScrollContent.CanvasSize = UDim2.new(0, 0, 0, ScrollLayout.AbsoluteContentSize.Y + 20)
        end)

        self.FirstTab = false

        local tabElements = {}

        function tabElements:Section(secOptions)
            local secLabel = Instance.new("TextLabel")
            secLabel.Size = UDim2.new(1, 0, 0, 20)
            secLabel.BackgroundTransparency = 1
            secLabel.Text = secOptions.Title or "Section"
            secLabel.TextColor3 = Color3.fromRGB(150, 150, 255)
            secLabel.Font = Enum.Font.GothamBold
            secLabel.TextSize = 14
            secLabel.TextXAlignment = Enum.TextXAlignment.Left
            secLabel.Parent = ScrollContent
        end

        function tabElements:Toggle(togOptions)
            local state = togOptions.Value or false
            local cb = togOptions.Callback or function() end

            local TogFrame = Instance.new("Frame")
            TogFrame.Size = UDim2.new(1, 0, 0, 35)
            TogFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
            TogFrame.Parent = ScrollContent
            Instance.new("UICorner", TogFrame).CornerRadius = UDim.new(0, 6)

            local TogLabel = Instance.new("TextLabel")
            TogLabel.Size = UDim2.new(1, -60, 1, 0)
            TogLabel.Position = UDim2.new(0, 10, 0, 0)
            TogLabel.BackgroundTransparency = 1
            TogLabel.Text = togOptions.Title or "Toggle"
            TogLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            TogLabel.Font = Enum.Font.GothamSemibold
            TogLabel.TextSize = 13
            TogLabel.TextXAlignment = Enum.TextXAlignment.Left
            TogLabel.Parent = TogFrame

            local SwitchBg = Instance.new("Frame")
            SwitchBg.Size = UDim2.new(0, 40, 0, 20)
            SwitchBg.Position = UDim2.new(1, -50, 0.5, -10)
            SwitchBg.BackgroundColor3 = state and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(60, 60, 65)
            SwitchBg.Parent = TogFrame
            Instance.new("UICorner", SwitchBg).CornerRadius = UDim.new(1, 0)

            local SwitchKnob = Instance.new("Frame")
            SwitchKnob.Size = UDim2.new(0, 16, 0, 16)
            SwitchKnob.Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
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
                
                local goalBgColor = state and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(60, 60, 65)
                local goalKnobPos = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
                
                TweenService:Create(SwitchBg, TweenInfo.new(0.2), {BackgroundColor3 = goalBgColor}):Play()
                TweenService:Create(SwitchKnob, TweenInfo.new(0.2), {Position = goalKnobPos}):Play()
            end
            
            clickOverlay.MouseButton1Click:Connect(fire)
        end

        function tabElements:Button(btnOptions)
            local cb = btnOptions.Callback or function() end

            local BtnFrame = Instance.new("TextButton")
            BtnFrame.Size = UDim2.new(1, 0, 0, 35)
            BtnFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
            BtnFrame.Text = btnOptions.Title or "Button"
            BtnFrame.TextColor3 = Color3.fromRGB(255, 255, 255)
            BtnFrame.Font = Enum.Font.GothamSemibold
            BtnFrame.TextSize = 13
            BtnFrame.Parent = ScrollContent
            Instance.new("UICorner", BtnFrame).CornerRadius = UDim.new(0, 6)

            BtnFrame.MouseButton1Click:Connect(cb)
        end

        function tabElements:Slider(sldOptions)
            local min = sldOptions.Min or 0
            local max = sldOptions.Max or 100
            local val = sldOptions.Value or min
            local cb = sldOptions.Callback or function() end

            local SldFrame = Instance.new("Frame")
            SldFrame.Size = UDim2.new(1, 0, 0, 50)
            SldFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
            SldFrame.Parent = ScrollContent
            Instance.new("UICorner", SldFrame).CornerRadius = UDim.new(0, 6)

            local SldLabel = Instance.new("TextLabel")
            SldLabel.Size = UDim2.new(1, -20, 0, 20)
            SldLabel.Position = UDim2.new(0, 10, 0, 5)
            SldLabel.BackgroundTransparency = 1
            SldLabel.Text = sldOptions.Title .. " : " .. tostring(val)
            SldLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            SldLabel.Font = Enum.Font.GothamSemibold
            SldLabel.TextSize = 13
            SldLabel.TextXAlignment = Enum.TextXAlignment.Left
            SldLabel.Parent = SldFrame

            local Track = Instance.new("Frame")
            Track.Size = UDim2.new(1, -20, 0, 6)
            Track.Position = UDim2.new(0, 10, 0, 35)
            Track.BackgroundColor3 = Color3.fromRGB(60, 60, 65)
            Track.Parent = SldFrame
            Instance.new("UICorner", Track).CornerRadius = UDim.new(1, 0)

            local Fill = Instance.new("Frame")
            local percent = (val - min) / (max - min)
            Fill.Size = UDim2.new(percent, 0, 1, 0)
            Fill.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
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
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    sldDrag = true
                end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    sldDrag = false
                end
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
            TxtFrame.Size = UDim2.new(1, 0, 0, 40)
            TxtFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
            TxtFrame.Parent = ScrollContent
            Instance.new("UICorner", TxtFrame).CornerRadius = UDim.new(0, 6)

            local TxtLabel = Instance.new("TextLabel")
            TxtLabel.Size = UDim2.new(0.5, 0, 1, 0)
            TxtLabel.Position = UDim2.new(0, 10, 0, 0)
            TxtLabel.BackgroundTransparency = 1
            TxtLabel.Text = txtOptions.Title or "Textbox"
            TxtLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            TxtLabel.Font = Enum.Font.GothamSemibold
            TxtLabel.TextSize = 13
            TxtLabel.TextXAlignment = Enum.TextXAlignment.Left
            TxtLabel.Parent = TxtFrame

            local Box = Instance.new("TextBox")
            Box.Size = UDim2.new(0.4, 0, 0, 26)
            Box.Position = UDim2.new(0.6, -10, 0.5, -13)
            Box.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
            Box.Text = txtOptions.Value or ""
            Box.PlaceholderText = txtOptions.Placeholder or ""
            Box.TextColor3 = Color3.fromRGB(255, 255, 255)
            Box.Font = Enum.Font.Gotham
            Box.TextSize = 12
            Box.ClearTextOnFocus = txtOptions.ClearTextOnFocus or false
            Box.Parent = TxtFrame
            Instance.new("UICorner", Box).CornerRadius = UDim.new(0, 4)

            Box.FocusLost:Connect(function()
                cb(Box.Text)
            end)
        end

        function tabElements:Dropdown(dropOptions)
            local list = dropOptions.List or {}
            local cb = dropOptions.Callback or function() end

            local DropFrame = Instance.new("Frame")
            DropFrame.Size = UDim2.new(1, 0, 0, 40)
            DropFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
            DropFrame.Parent = ScrollContent
            Instance.new("UICorner", DropFrame).CornerRadius = UDim.new(0, 6)

            local DropBtn = Instance.new("TextButton")
            DropBtn.Size = UDim2.new(1, 0, 1, 0)
            DropBtn.BackgroundTransparency = 1
            DropBtn.Text = "  " .. (dropOptions.Title or "Dropdown") .. "  ▼"
            DropBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            DropBtn.Font = Enum.Font.GothamSemibold
            DropBtn.TextSize = 13
            DropBtn.TextXAlignment = Enum.TextXAlignment.Left
            DropBtn.Parent = DropFrame

            local ListFrame = Instance.new("ScrollingFrame")
            ListFrame.Size = UDim2.new(1, 0, 0, 100)
            ListFrame.Position = UDim2.new(0, 0, 1, 0)
            ListFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
            ListFrame.ZIndex = 10
            ListFrame.Visible = false
            ListFrame.ScrollBarThickness = 3
            ListFrame.Parent = DropFrame
            Instance.new("UICorner", ListFrame).CornerRadius = UDim.new(0, 6)
            
            local ListLayout = Instance.new("UIListLayout")
            ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
            ListLayout.Parent = ListFrame

            local isDropped = false
            DropBtn.MouseButton1Click:Connect(function()
                isDropped = not isDropped
                ListFrame.Visible = isDropped
                DropFrame.Size = isDropped and UDim2.new(1, 0, 0, 140) or UDim2.new(1, 0, 0, 40)
                DropBtn.Text = "  " .. (dropOptions.Title or "Dropdown") .. (isDropped and "  ▲" or "  ▼")
                ScrollContent.CanvasSize = UDim2.new(0, 0, 0, ScrollLayout.AbsoluteContentSize.Y + 20)
            end)

            local dropObj = {}
            function dropObj:Refresh(newList)
                for _, child in pairs(ListFrame:GetChildren()) do
                    if child:IsA("TextButton") then child:Destroy() end
                end
                
                for _, item in pairs(newList) do
                    local ItemBtn = Instance.new("TextButton")
                    ItemBtn.Size = UDim2.new(1, 0, 0, 25)
                    ItemBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
                    ItemBtn.BorderSizePixel = 0
                    ItemBtn.Text = "  " .. item
                    ItemBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
                    ItemBtn.Font = Enum.Font.Gotham
                    ItemBtn.TextSize = 12
                    ItemBtn.TextXAlignment = Enum.TextXAlignment.Left
                    ItemBtn.ZIndex = 11
                    ItemBtn.Parent = ListFrame
                    
                    ItemBtn.MouseButton1Click:Connect(function()
                        DropBtn.Text = "  " .. (dropOptions.Title or "Dropdown") .. " : " .. item .. "  ▼"
                        isDropped = false
                        ListFrame.Visible = false
                        DropFrame.Size = UDim2.new(1, 0, 0, 40)
                        ScrollContent.CanvasSize = UDim2.new(0, 0, 0, ScrollLayout.AbsoluteContentSize.Y + 20)
                        cb(item)
                    end)
                end
                ListFrame.CanvasSize = UDim2.new(0, 0, 0, ListLayout.AbsoluteContentSize.Y)
            end
            
            dropObj:Refresh(list)
            return dropObj
        end

        return tabElements
    end

    function windowObj:Notify(notifOptions)
        print("[BOSS69 NOTIFY]:", notifOptions.Title, "-", notifOptions.Desc)
    end

    return windowObj
end

-- ==========================================
-- [[ การใช้งาน UI เริ่มต้นตรงนี้ ]]
-- ==========================================

local Window = CustomUI:Window({
    Title = " [ BOSS69 ] - Custom Build",
    Config = {
        Keybind = Enum.KeyCode.LeftControl,
        Size = UDim2.new(0, 500, 0, 400)
    }
})

-- [[ แท็บหลัก ]]
local Tab = Window:Tab({Title = "ฟังก์ชันหลัก"})

Tab:Section({Title = "ระบบหลัก"})

local InstantTakeConnection = nil
Tab:Toggle({
    Title = "Instant Take (เก็บของทันที)",
    Value = false,
    Callback = function(v)
        if v then
            local function modifyPrompt(obj)
                if obj:IsA("ProximityPrompt") then obj.HoldDuration = 0 end
            end
            for _, obj in pairs(workspace:GetDescendants()) do modifyPrompt(obj) end
            InstantTakeConnection = workspace.DescendantAdded:Connect(modifyPrompt)
        else
            if InstantTakeConnection then 
                InstantTakeConnection:Disconnect() 
                InstantTakeConnection = nil
            end
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") then obj.HoldDuration = 1 end
            end
        end
    end
})

Tab:Toggle({
    Title = "เปิดใช้งานเมนูบิน (Fly GUI)",
    Value = false,
    Callback = function(v)
        if v then LoadUltraFlyGUI() else
            if game.CoreGui:FindFirstChild("UltraFlyCustomDrag") then
                game.CoreGui.UltraFlyCustomDrag.Enabled = false
            end
        end
    end
})

Tab:Toggle({
    Title = "เดินทะลุกำแพง (Noclip)",
    Value = false,
    Callback = function(v)
        if v then
            NoclipLoop = game:GetService("RunService").Stepped:Connect(function()
                if game.Players.LocalPlayer.Character then
                    for _, part in pairs(game.Players.LocalPlayer.Character:GetDescendants()) do
                        if part:IsA("BasePart") then part.CanCollide = false end
                    end
                end
            end)
        else
            if NoclipLoop then NoclipLoop:Disconnect() NoclipLoop = nil end
            if game.Players.LocalPlayer.Character then
                for _, part in pairs(game.Players.LocalPlayer.Character:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = true end
                end
            end
        end
    end
})

Tab:Toggle({
    Title = "มองผู้เล่น (ESP)",
    Value = false,
    Callback = function(v)
        ESP_Enabled = v
        if v then
            for _, plr in pairs(game.Players:GetPlayers()) do
                if plr ~= game.Players.LocalPlayer then CreateESP(plr) end
            end
            ESP_AddConnection = game.Players.PlayerAdded:Connect(function(plr)
                if ESP_Enabled then
                    plr.CharacterAdded:Wait()
                    task.wait(1) 
                    CreateESP(plr)
                end
            end)
            ESP_RemoveConnection = game.Players.PlayerRemoving:Connect(function(plr)
                if ESP_Storage[plr] then
                    ESP_Storage[plr]:Destroy()
                    ESP_Storage[plr] = nil
                end
            end)
        else
            for _, bbg in pairs(ESP_Storage) do bbg:Destroy() end
            ESP_Storage = {}
            if ESP_AddConnection then ESP_AddConnection:Disconnect() ESP_AddConnection = nil end
            if ESP_RemoveConnection then ESP_RemoveConnection:Disconnect() ESP_RemoveConnection = nil end
        end
    end
})

Tab:Section({Title = "ความเร็วและการมองเห็น"})

Tab:Toggle({
    Title = "เปิดใช้งาน วิ่งไว",
    Value = false,
    Callback = function(v)
        SpeedEnabled = v
        if not v and game.Players.LocalPlayer.Character then
            game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = 16
        end
    end
})

Tab:Slider({
    Title = "แถบปรับความเร็ว",
    Min = 16, Max = 500, Value = 16,
    Callback = function(v) SpeedValue = v end
})

Tab:Textbox({
    Title = "พิมพ์ตัวเลขความเร็ว",
    Placeholder = "ใส่เลข...",
    Value = "16",
    ClearTextOnFocus = false,
    Callback = function(v)
        local num = tonumber(v)
        if num then SpeedValue = num end
    end
})

Tab:Toggle({
    Title = "เปิดใช้งาน แมพสว่าง",
    Value = false,
    Callback = function(v)
        BrightEnabled = v
        if not v then
            Lighting.Brightness = DefaultBrightness
            Lighting.ClockTime = DefaultClockTime
            Lighting.GlobalShadows = DefaultGlobalShadows
        else
            Lighting.GlobalShadows = false
        end
    end
})

Tab:Slider({
    Title = "แถบปรับความสว่าง",
    Min = 0, Max = 50, Value = 2,
    Callback = function(v) BrightValue = v end
})

Tab:Textbox({
    Title = "พิมพ์ตัวเลขความสว่าง",
    Placeholder = "ใส่เลข...",
    Value = "2",
    ClearTextOnFocus = false,
    Callback = function(v)
        local num = tonumber(v)
        if num then BrightValue = num end
    end
})

Tab:Section({Title = "ระบบวาร์ป (Teleport)"})

local PlayerDrop = Tab:Dropdown({
    Title = "เลือกผู้เล่นที่ต้องการวาร์ปไปหา",
    List = GetPlayerList(),
    Callback = function(choice)
        if not choice then return end
        for _, p in pairs(game:GetService("Players"):GetPlayers()) do
            if choice:find("@" .. p.Name) then SelectedPlayer = p break end
        end
    end
})

local function UpdatePlayerDropdown(searchQuery)
    local allPlayers = GetPlayerList()
    local newList = {}
    
    if not searchQuery or searchQuery == "" then
        newList = allPlayers
    else
        searchQuery = searchQuery:lower()
        for _, pName in pairs(allPlayers) do
            if pName:lower():find(searchQuery) then table.insert(newList, pName) end
        end
    end
    if PlayerDrop.Refresh then PlayerDrop:Refresh(newList) end
end

Tab:Textbox({
    Title = "🔍 ค้นหาชื่อผู้เล่น",
    Placeholder = "พิมพ์ชื่อตรงนี้...",
    Value = "",
    ClearTextOnFocus = false,
    Callback = function(v) UpdatePlayerDropdown(v) end
})

game.Players.PlayerAdded:Connect(function()
    task.wait(1) UpdatePlayerDropdown()
end)
game.Players.PlayerRemoving:Connect(function() UpdatePlayerDropdown() end)

local TPLoop
Tab:Toggle({
    Title = "วาร์ปติดตัวผู้เล่น (TP Loop)",
    Value = false,
    Callback = function(v)
        if v then
            TPLoop = RunService.Heartbeat:Connect(function()
                if SelectedPlayer and SelectedPlayer.Character and SelectedPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    game.Players.LocalPlayer.Character:SetPrimaryPartCFrame(SelectedPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3))
                end
            end)
        else
            if TPLoop then TPLoop:Disconnect() TPLoop = nil end
        end
    end
})

Tab:Section({Title = "สคริปต์ภายนอก"})

Tab:Button({
    Title = "รันสคริปต์บิน (Nameless Admin)",
    Callback = function() loadstring(game:HttpGet("https://rawscripts.net/raw/Universal-Script-nameless-admin-15646"))() end
})

Tab:Button({
    Title = "ปลดล็อกมุมกล้อง",
    Callback = function()
        local lp = game.Players.LocalPlayer
        lp.CameraMaxZoomDistance = 100000
        lp.CameraMinZoomDistance = 0.5
        lp.CameraMode = Enum.CameraMode.Classic
        workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
    end
})

Tab:Button({
    Title = "โหลดสคริปต์เสริม 1",
    Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/oopplprt041-crypto/Sjejjwueuruurrururururruru/refs/heads/main/Yyyyyyyyyyyyyy.lua"))() end
})

Tab:Button({
    Title = "โหลดสคริปต์เสริม 2",
    Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/oopplprt041-crypto/Sisdudududdu/refs/heads/main/Djddifimssm.lua"))() end
})

Tab:Button({
    Title = "โหลดตัวจัดการวาร์ป (GUI)",
    Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/oopplprt041-crypto/Sususuddu/refs/heads/main/Sjsjdjdj.lua"))() end
})

Tab:Button({
    Title = "โหลดสคริปต์ภายนอก (Rdfffffr)",
    Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/oopplprt041-crypto/Sddddf/refs/heads/main/Rdfffffr.lua"))() end
})

-- [[ แท็บจัดการตัวละคร ]]
local Tab2 = Window:Tab({Title = "จัดการตัวละคร"}) 
Tab2:Section({Title = "แก้บัคตัวละคร"})

Tab2:Button({
    Title = "💀 รีเซ็ตตัวละคร (ตาย)",
    Callback = function()
        local lp = game.Players.LocalPlayer
        if lp.Character and lp.Character:FindFirstChild("Humanoid") then
            lp.Character.Humanoid.Health = 0
        end
    end
})

-- [[ ลูปทำงานเบื้องหลัง ]]
RunService.Heartbeat:Connect(function()
    if SpeedEnabled and game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
        game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = SpeedValue
    end
    if BrightEnabled then 
        Lighting.Brightness = BrightValue 
        Lighting.ClockTime = 14 
    end
end)

Window:Notify({
    Title = "BOSS69",
    Desc = "ระบบ UI รันเสร็จสิ้น เขียนเองทั้งหมด 100%!"
})
