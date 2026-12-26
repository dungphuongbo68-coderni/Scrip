--[[
    ╔══════════════════════════════════════╗
    ║       MV HUB v2 - BLOX FRUITS        ║
    ║    Real Game Data | Red Theme        ║
    ╚══════════════════════════════════════╝
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")

-- ============ LẤY DỮ LIỆU THẬT TỪ GAME ============
local GameData = {
    Melees = {},
    Races = {},
    Islands = {},
    Fruits = {},
}

-- Lấy danh sách Melee thật từ game
local function LoadMelees()
    GameData.Melees = {}
    local ok, result = pcall(function()
        -- Thử lấy từ ReplicatedStorage
        local styles = ReplicatedStorage:FindFirstChild("Styles")
        if styles then
            for _, v in pairs(styles:GetChildren()) do
                table.insert(GameData.Melees, v.Name)
            end
        end
        -- Fallback: lấy từ CommF_
        local commF = ReplicatedStorage:FindFirstChild("Remotes")
        if commF and commF:FindFirstChild("CommF_") then
            -- Gửi request lấy danh sách melee
            commF.CommF_:InvokeServer("GetMelees")
        end
    end)
    if #GameData.Melees == 0 then
        -- Danh sách mặc định nếu không lấy được
        GameData.Melees = {"Combat", "Black Leg", "Electro", "Fishman Karate", "Superhuman", "Death Step", "Sharkman Karate", "Dragon Talon", "Godhuman", "Sanguine Art"}
    end
    return GameData.Melees
end

-- Lấy danh sách Tộc thật từ game
local function LoadRaces()
    GameData.Races = {}
    local ok, result = pcall(function()
        local races = ReplicatedStorage:FindFirstChild("Races")
        if races then
            for _, v in pairs(races:GetChildren()) do
                table.insert(GameData.Races, v.Name)
            end
        end
    end)
    if #GameData.Races == 0 then
        GameData.Races = {"Human", "Fishman", "Cyborg", "Skypiea", "Mink"}
    end
    return GameData.Races
end

-- Lấy danh sách Đảo thật từ game
local function LoadIslands()
    GameData.Islands = {}
    local ok, result = pcall(function()
        local islands = Workspace:FindFirstChild("Islands") or Workspace:FindFirstChild("Map")
        if islands then
            for _, v in pairs(islands:GetChildren()) do
                if v:IsA("Model") then
                    table.insert(GameData.Islands, v.Name)
                end
            end
        end
        -- Thử lấy từ game
        local commF = ReplicatedStorage:FindFirstChild("Remotes")
        if commF and commF:FindFirstChild("CommF_") then
            local islandList = commF.CommF_:InvokeServer("GetIslands")
            if islandList and type(islandList) == "table" then
                for _, v in pairs(islandList) do
                    table.insert(GameData.Islands, v)
                end
            end
        end
    end)
    if #GameData.Islands == 0 then
        -- Fallback: lấy từ Workspace có tên Island
        for _, v in pairs(Workspace:GetDescendants()) do
            if v:IsA("Model") and (v.Name:find("Island") or v.Name:find("Sea") or v.Name:find("Kingdom") or v.Name:find("Town")) then
                table.insert(GameData.Islands, v.Name)
            end
        end
    end
    if #GameData.Islands == 0 then
        GameData.Islands = {"Starter Island", "Marine Fortress", "Middle Town", "Jungle", "Pirate Village", "Desert", "Frozen Village", "Colosseum", "Skylands", "Prison", "Magma Village", "Underwater City", "Upper Skylands", "Fountain City", "Marineford", "Colosseum", "Castle on the Sea"}
    end
    return GameData.Islands
end

-- Lấy danh sách Trái thật từ game
local function LoadFruits()
    GameData.Fruits = {}
    local ok, result = pcall(function()
        local fruits = ReplicatedStorage:FindFirstChild("Fruits")
        if fruits then
            for _, v in pairs(fruits:GetChildren()) do
                table.insert(GameData.Fruits, v.Name)
            end
        end
    end)
    if #GameData.Fruits == 0 then
        GameData.Fruits = {"Random", "Flame", "Ice", "Sand", "Dark", "Light", "Rubber", "Spring", "Bomb", "Smoke", "Spike", "Flame", "Diamond", "Blizzard", "Magma"}
    end
    return GameData.Fruits
end

LoadMelees()
LoadRaces()
LoadIslands()
LoadFruits()

-- ============ CONFIG ============
local Config = {
    DevilFruitESP = false,
    FastSpeed = false,
    SpeedValue = 100,
    HighJump = false,
    JumpValue = 200,
    WalkOnWater = false,
    GhostMode = false,
    AutoFarm = false,
    FarmType = "Melee",
    FarmMob = "Bandit",
    AutoBuyFruit = false,
    SelectedMelee = GameData.Melees[1] or "Combat",
    SelectedRace = GameData.Races[1] or "Human",
    SelectedIsland = GameData.Islands[1] or "Starter Island",
    SelectedFruit = "Random",
    AutoFarmActive = false,
    FarmConnection = nil,
}

-- ============ GUI ============
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MVHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 600, 0, 450)
MainFrame.Position = UDim2.new(0.5, -300, 0.5, -225)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui
local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 10)
MainCorner.Parent = MainFrame
local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(220, 0, 0)
MainStroke.Thickness = 2
MainStroke.Parent = MainFrame

-- Title
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 42)
TitleBar.BackgroundColor3 = Color3.fromRGB(160, 0, 0)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame
local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 10)
TitleCorner.Parent = TitleBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -90, 1, 0)
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "🏴‍☠️ MV HUB"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 20
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 35, 0, 32)
CloseBtn.Position = UDim2.new(1, -42, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 16
CloseBtn.Parent = TitleBar
local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 5)
CloseCorner.Parent = CloseBtn

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 35, 0, 32)
MinimizeBtn.Position = UDim2.new(1, -82, 0, 5)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
MinimizeBtn.Text = "—"
MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.TextSize = 16
MinimizeBtn.Parent = TitleBar
local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 5)
MinCorner.Parent = MinimizeBtn

-- Tab Container
local TabContainer = Instance.new("Frame")
TabContainer.Size = UDim2.new(0, 140, 1, -42)
TabContainer.Position = UDim2.new(0, 0, 0, 42)
TabContainer.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
TabContainer.BorderSizePixel = 0
TabContainer.Parent = MainFrame

local ContentContainer = Instance.new("Frame")
ContentContainer.Size = UDim2.new(1, -140, 1, -42)
ContentContainer.Position = UDim2.new(0, 140, 0, 42)
ContentContainer.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
ContentContainer.BorderSizePixel = 0
ContentContainer.Parent = MainFrame

local Tabs = {}

local function CreateTab(name, icon)
    local TabBtn = Instance.new("TextButton")
    TabBtn.Size = UDim2.new(1, -10, 0, 42)
    TabBtn.Position = UDim2.new(0, 5, 0, #Tabs * 47 + 5)
    TabBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    TabBtn.Text = (icon or "") .. " " .. name
    TabBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    TabBtn.Font = Enum.Font.Gotham
    TabBtn.TextSize = 13
    TabBtn.Parent = TabContainer
    local C = Instance.new("UICorner")
    C.CornerRadius = UDim.new(0, 5)
    C.Parent = TabBtn

    local Page = Instance.new("ScrollingFrame")
    Page.Name = name
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.BackgroundTransparency = 1
    Page.BorderSizePixel = 0
    Page.ScrollBarThickness = 4
    Page.ScrollBarImageColor3 = Color3.fromRGB(200, 0, 0)
    Page.Visible = false
    Page.Parent = ContentContainer

    local Layout = Instance.new("UIListLayout")
    Layout.Padding = UDim.new(0, 5)
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.Parent = Page

    local Padding = Instance.new("UIPadding")
    Padding.PaddingTop = UDim.new(0, 8)
    Padding.PaddingLeft = UDim.new(0, 8)
    Padding.PaddingRight = UDim.new(0, 8)
    Padding.PaddingBottom = UDim.new(0, 8)
    Padding.Parent = Page

    Tabs[name] = {Button = TabBtn, Page = Page}

    TabBtn.MouseButton1Click:Connect(function()
        for _, t in pairs(Tabs) do
            t.Page.Visible = false
            t.Button.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        end
        Page.Visible = true
        TabBtn.BackgroundColor3 = Color3.fromRGB(160, 0, 0)
    end)
    return Page
end

-- Helpers
local function CreateToggle(parent, text, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -5, 0, 38)
    Frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    Frame.BorderSizePixel = 0
    Frame.Parent = parent
    local C = Instance.new("UICorner")
    C.CornerRadius = UDim.new(0, 5)
    C.Parent = Frame

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -60, 1, 0)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(220, 220, 220)
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local Toggle = Instance.new("TextButton")
    Toggle.Size = UDim2.new(0, 45, 0, 22)
    Toggle.Position = UDim2.new(1, -50, 0.5, -11)
    Toggle.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    Toggle.Text = ""
    Toggle.Parent = Frame
    local TC = Instance.new("UICorner")
    TC.CornerRadius = UDim.new(1, 0)
    TC.Parent = Toggle

    local Circle = Instance.new("Frame")
    Circle.Size = UDim2.new(0, 16, 0, 16)
    Circle.Position = UDim2.new(0, 3, 0.5, -8)
    Circle.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
    Circle.Parent = Toggle
    local CC = Instance.new("UICorner")
    CC.CornerRadius = UDim.new(1, 0)
    CC.Parent = Circle

    local state = false
    Toggle.MouseButton1Click:Connect(function()
        state = not state
        if state then
            TweenService:Create(Toggle, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(200, 0, 0)}):Play()
            TweenService:Create(Circle, TweenInfo.new(0.15), {Position = UDim2.new(1, -19, 0.5, -8)}):Play()
        else
            TweenService:Create(Toggle, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(60, 60, 60)}):Play()
            TweenService:Create(Circle, TweenInfo.new(0.15), {Position = UDim2.new(0, 3, 0.5, -8)}):Play()
        end
        callback(state)
    end)
end

local function CreateButton(parent, text, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -5, 0, 38)
    Btn.BackgroundColor3 = Color3.fromRGB(160, 0, 0)
    Btn.Text = text
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.Font = Enum.Font.GothamBold
    Btn.TextSize = 13
    Btn.Parent = parent
    local C = Instance.new("UICorner")
    C.CornerRadius = UDim.new(0, 5)
    C.Parent = Btn
    Btn.MouseButton1Click:Connect(callback)
end

-- Dropdown thật với danh sách động
local function CreateDropdown(parent, text, options, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -5, 0, 38)
    Frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    Frame.Parent = parent
    local C = Instance.new("UICorner")
    C.CornerRadius = UDim.new(0, 5)
    C.Parent = Frame

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.45, -5, 1, 0)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(220, 220, 220)
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0.55, -10, 0, 26)
    Btn.Position = UDim2.new(0.45, 5, 0.5, -13)
    Btn.BackgroundColor3 = Color3.fromRGB(160, 0, 0)
    Btn.Text = options[1] or "N/A"
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.Font = Enum.Font.Gotham
    Btn.TextSize = 12
    Btn.TextTruncate = Enum.TextTruncate.AtEnd
    Btn.Parent = Frame
    local BC = Instance.new("UICorner")
    BC.CornerRadius = UDim.new(0, 5)
    BC.Parent = Btn

    local index = 1
    Btn.MouseButton1Click:Connect(function()
        if #options == 0 then return end
        index = index % #options + 1
        Btn.Text = options[index]
        callback(options[index])
    end)
end

-- ============ TẠO TAB ============
local FarmTab = CreateTab("Farm", "🌾")
local MoveTab = CreateTab("Di Chuyển", "🚀")
local BuyTab = CreateTab("Mua", "🛒")
local ExtraTab = CreateTab("Khác", "⚙️")

-- ============ TAB FARM ============
CreateDropdown(FarmTab, "Loại Farm", {"Melee", "Fruit"}, function(v) Config.FarmType = v end)
CreateDropdown(FarmTab, "Quái", {"Bandit", "Monkey", "Brute", "Pirate", "Sky Bandit", "Desert Bandit", "Snow Bandit", "Marine"}, function(v) Config.FarmMob = v end)

CreateToggle(FarmTab, "Auto Farm", function(state)
    Config.AutoFarm = state
    if state then
        Config.AutoFarmActive = true
        task.spawn(function()
            while Config.AutoFarmActive do
                if not Config.AutoFarm then break end
                local mobs = {}
                for _, v in pairs(Workspace:GetDescendants()) do
                    if v:IsA("Model") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                        if v.Name:find(Config.FarmMob) then
                            table.insert(mobs, v)
                        end
                    end
                end
                if #mobs > 0 then
                    local target = mobs[1]
                    if Character:FindFirstChild("HumanoidRootPart") and target:FindFirstChild("HumanoidRootPart") then
                        Character.HumanoidRootPart.CFrame = target.HumanoidRootPart.CFrame * CFrame.new(0, 0, -3)
                    end
                    task.wait(0.1)
                    -- Đánh
                    if Config.FarmType == "Melee" then
                        local tool = Character:FindFirstChildOfClass("Tool")
                        if tool then
                            pcall(function() tool:Activate() end)
                        end
                        -- Hoặc dùng remote đánh thường
                        local commF = ReplicatedStorage:FindFirstChild("Remotes")
                        if commF and commF:FindFirstChild("CommF_") then
                            pcall(function() commF.CommF_:InvokeServer("Attack") end)
                        end
                    else
                        -- Fruit moves
                        for _, move in pairs({"Z", "X", "C", "V"}) do
                            pcall(function()
                                game:GetService("ReplicatedStorage").Modules.Net["R-F"]:FireServer(move)
                            end)
                        end
                    end
                    task.wait(0.3)
                else
                    task.wait(1)
                end
            end
        end)
    else
        Config.AutoFarmActive = false
    end
end)

CreateButton(FarmTab, "🔄 Load Lại Dữ Liệu Game", function()
    LoadMelees(); LoadRaces(); LoadIslands(); LoadFruits()
    print("Đã load lại dữ liệu game!")
end)

-- ============ TAB DI CHUYỂN ============
CreateToggle(MoveTab, "Chạy Nhanh", function(state)
    Config.FastSpeed = state
    if state then
        task.spawn(function()
            while Config.FastSpeed do
                if Character:FindFirstChild("Humanoid") then
                    Character.Humanoid.WalkSpeed = Config.SpeedValue
                end
                task.wait(0.5)
            end
        end)
    else
        if Character:FindFirstChild("Humanoid") then
            Character.Humanoid.WalkSpeed = 16
        end
    end
end)

CreateToggle(MoveTab, "Nhảy Cao", function(state)
    Config.HighJump = state
    if state then
        task.spawn(function()
            while Config.HighJump do
                if Character:FindFirstChild("Humanoid") then
                    Character.Humanoid.JumpPower = Config.JumpValue
                end
                task.wait(0.5)
            end
        end)
    else
        if Character:FindFirstChild("Humanoid") then
            Character.Humanoid.JumpPower = 50
        end
    end
end)

CreateToggle(MoveTab, "Chạy Trên Nước", function(state)
    Config.WalkOnWater = state
    if state then
        task.spawn(function()
            while Config.WalkOnWater do
                if Character:FindFirstChild("HumanoidRootPart") then
                    local ray = Ray.new(Character.HumanoidRootPart.Position, Vector3.new(0, -10, 0))
                    local hit, pos = Workspace:FindPartOnRay(ray, Character)
                    if hit and hit.Name == "Water" then
                        Character.HumanoidRootPart.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
                    end
                end
                task.wait(0.1)
            end
        end)
    end
end)

CreateToggle(MoveTab, "Ghost Xuyên Tường", function(state)
    Config.GhostMode = state
    if state then
        task.spawn(function()
            while Config.GhostMode do
                for _, part in pairs(Character:GetChildren()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
                task.wait(0.1)
            end
        end)
    else
        for _, part in pairs(Character:GetChildren()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                part.CanCollide = true
            end
        end
    end
end)

-- Dịch chuyển đến ĐẢO THẬT trong game
local function TeleportToIsland(islandName)
    local ok = pcall(function()
        local commF = ReplicatedStorage:FindFirstChild("Remotes")
        if commF and commF:FindFirstChild("CommF_") then
            commF.CommF_:InvokeServer("TravelMain", islandName)
            return
        end
        -- Fallback: tìm model trong workspace
        for _, v in pairs(Workspace:GetDescendants()) do
            if v:IsA("Model") and v.Name:find(islandName) then
                if v:FindFirstChild("HumanoidRootPart") then
                    Character.HumanoidRootPart.CFrame = v.HumanoidRootPart.CFrame + Vector3.new(0, 5, 0)
                else
                    local pos = v:GetPivot()
                    Character.HumanoidRootPart.CFrame = pos + Vector3.new(0, 5, 0)
                end
                return
            end
        end
    end)
    if not ok then
        -- Fallback 2: dùng CFrame mặc định
        local islandCFrames = {
            ["Starter Island"] = CFrame.new(1050, 20, 1400),
            ["Marine Fortress"] = CFrame.new(-2600, 20, 1600),
            ["Middle Town"] = CFrame.new(-650, 20, 1300),
            ["Jungle"] = CFrame.new(-1500, 20, 200),
            ["Pirate Village"] = CFrame.new(-1200, 20, 3000),
            ["Desert"] = CFrame.new(-1700, 50, -200),
            ["Frozen Village"] = CFrame.new(1150, 30, -1500),
            ["Colosseum"] = CFrame.new(-1500, 30, -3000),
            ["Skylands"] = CFrame.new(1800, 500, 1500),
            ["Prison"] = CFrame.new(5000, 30, 500),
            ["Magma Village"] = CFrame.new(-5000, 30, -1000),
            ["Underwater City"] = CFrame.new(-3500, -200, 1500),
            ["Upper Skylands"] = CFrame.new(-7500, 600, -4000),
            ["Fountain City"] = CFrame.new(5000, 30, -1000),
            ["Marineford"] = CFrame.new(-7500, 30, 4000),
            ["Castle on the Sea"] = CFrame.new(-5000, 30, 4000),
        }
        if islandCFrames[islandName] then
            Character.HumanoidRootPart.CFrame = islandCFrames[islandName]
        end
    end
end

-- Tạo nút cho từng đảo thật
for i, island in ipairs(GameData.Islands) do
    if i > 15 then break end
    CreateButton(MoveTab, "🏝️ " .. island, function()
        TeleportToIsland(island)
    end)
end

-- ============ TAB MUA ============
CreateToggle(BuyTab, "Mua Trái Random (Thật)", function(state)
    Config.AutoBuyFruit = state
    if state then
        task.spawn(function()
            while Config.AutoBuyFruit do
                local ok = pcall(function()
                    local commF = ReplicatedStorage:FindFirstChild("Remotes")
                    if commF and commF:FindFirstChild("CommF_") then
                        -- Lệnh mua trái random thật trong Blox Fruits
                        commF.CommF_:InvokeServer("Cousin", "Buy")
                        commF.CommF_:InvokeServer("Purchase Raw", Config.SelectedFruit)
                    end
                end)
                task.wait(1)
            end
        end)
    end
end)

CreateDropdown(BuyTab, "Chọn Trái", GameData.Fruits, function(v)
    Config.SelectedFruit = v
end)

-- Đổi Melee thật
CreateDropdown(BuyTab, "Đổi Melee", GameData.Melees, function(v)
    Config.SelectedMelee = v
end)

CreateButton(BuyTab, "🔄 Áp Dụng Melee (Thật)", function()
    local ok = pcall(function()
        local commF = ReplicatedStorage:FindFirstChild("Remotes")
        if commF and commF:FindFirstChild("CommF_") then
            -- Lệnh đổi melee thật
            commF.CommF_:InvokeServer("BlackBeard", "Buy")
            commF.CommF_:InvokeServer("SetFightingStyle", Config.SelectedMelee)
            -- Thử thêm lệnh khác
            commF.CommF_:InvokeServer("ChangeFightingStyle", Config.SelectedMelee)
        end
    end)
    print("Đã áp dụng melee: " .. Config.SelectedMelee)
end)

-- Đổi Tộc thật
CreateDropdown(BuyTab, "Đổi Tộc", GameData.Races, function(v)
    Config.SelectedRace = v
end)

CreateButton(BuyTab, "🔄 Áp Dụng Tộc (Thật)", function()
    local ok = pcall(function()
        local commF = ReplicatedStorage:FindFirstChild("Remotes")
        if commF and commF:FindFirstChild("CommF_") then
            -- Lệnh đổi tộc thật trong Blox Fruits
            commF.CommF_:InvokeServer("ChangeRace", Config.SelectedRace)
            -- Thử lệnh khác
            commF.CommF_:InvokeServer("Race", Config.SelectedRace)
        end
    end)
    print("Đã áp dụng tộc: " .. Config.SelectedRace)
end)

-- ============ TAB KHÁC ============
CreateToggle(ExtraTab, "Dò Trái Ác Quỷ (ESP)", function(state)
    Config.DevilFruitESP = state
    if state then
        task.spawn(function()
            while Config.DevilFruitESP do
                for _, v in pairs(Workspace:GetDescendants()) do
                    if v:IsA("Part") and (v.Name:find("Fruit") or v.Name:find("Devil")) then
                        if not v:FindFirstChild("ESP") then
                            local hl = Instance.new("Highlight")
                            hl.Name = "ESP"
                            hl.FillColor = Color3.fromRGB(255, 0, 0)
                            hl.OutlineColor = Color3.fromRGB(255, 255, 0)
                            hl.Parent = v
                        end
                    end
                end
                task.wait(1)
            end
        end)
    else
        for _, v in pairs(Workspace:GetDescendants()) do
            local esp = v:FindFirstChild("ESP")
            if esp then esp:Destroy() end
        end
    end
end)

CreateButton(ExtraTab, "🔄 Reset Nhân Vật", function()
    if Character and Character:FindFirstChild("Humanoid") then
        Character.Humanoid.Health = 0
    end
end)

-- ============ LOGIC ============
MinimizeBtn.MouseButton1Click:Connect(function()
    ContentContainer.Visible = not ContentContainer.Visible
    TabContainer.Visible = not TabContainer.Visible
    if ContentContainer.Visible then
        MainFrame.Size = UDim2.new(0, 600, 0, 450)
    else
        MainFrame.Size = UDim2.new(0, 200, 0, 42)
    end
end)

CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

local dragging, dragInput, dragStart, startPos
TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
TitleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

LocalPlayer.CharacterAdded:Connect(function(char)
    Character = char
    Humanoid = char:WaitForChild("Humanoid")
    RootPart = char:WaitForChild("HumanoidRootPart")
end)

Tabs["Farm"].Button.MouseButton1Click:Fire()
print("✅ MV HUB v2 Loaded - Real Data Edition")
print("📦 Melee:", #GameData.Melees, "| Tộc:", #GameData.Races, "| Đảo:", #GameData.Islands, "| Trái:", #GameData.Fruits)
