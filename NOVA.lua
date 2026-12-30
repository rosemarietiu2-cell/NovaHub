--[[
    NOVA UI
    Version: 1.4
    Theme: Minimal Dark / Purple
    Animation: Fluid
]]

--==================================================
-- 01. SERVICES
--==================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Mouse = LocalPlayer:GetMouse()

--==================================================
-- 02. CONFIGURATION
--==================================================

local GUI_NAME = "NOVA_UI"

local Theme = {
    Background = Color3.fromRGB(13, 13, 17),
    Sidebar = Color3.fromRGB(17, 17, 23),
    Surface = Color3.fromRGB(23, 23, 31),
    SurfaceHover = Color3.fromRGB(35, 31, 48),
    Accent = Color3.fromRGB(151, 105, 255),
    Text = Color3.fromRGB(240, 238, 248),
    Muted = Color3.fromRGB(135, 132, 148),
    Border = Color3.fromRGB(43, 40, 54),
    Success = Color3.fromRGB(65, 220, 130)
}

local Fluid = TweenInfo.new(
    0.35,
    Enum.EasingStyle.Quint,
    Enum.EasingDirection.Out
)

local Config = {
    WalkSpeed = 16,
    JumpPower = 50,
    MaxWalkSpeed = 100,
    MaxJumpPower = 150
}

--==================================================
-- 03. UTILITIES
--==================================================

local Connections = {}
local Running = true

local function Create(className, properties, parent)
    local object = Instance.new(className)

    for property, value in pairs(properties or {}) do
        object[property] = value
    end

    object.Parent = parent
    return object
end

local function Tween(object, properties)
    local animation = TweenService:Create(
        object,
        Fluid,
        properties
    )

    animation:Play()
    return animation
end

local function Corner(parent, radius)
    return Create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, parent)
end

local function Stroke(parent, color)
    return Create("UIStroke", {
        Color = color or Theme.Border,
        Thickness = 1
    }, parent)
end

local function MakeLabel(parent, text, position, size, fontSize, color, font)
    return Create("TextLabel", {
        Position = position,
        Size = size,
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or Theme.Text,
        Font = font or Enum.Font.Gotham,
        TextSize = fontSize or 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, parent)
end

local function Connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(Connections, connection)
    return connection
end

local function FormatTime(seconds)
    seconds = math.max(0, math.floor(seconds))

    return string.format(
        "%02d:%02d:%02d",
        math.floor(seconds / 3600),
        math.floor((seconds % 3600) / 60),
        seconds % 60
    )
end

--==================================================
-- 04. CLEANUP EXISTING UI
--==================================================

local Existing = PlayerGui:FindFirstChild(GUI_NAME)

if Existing then
    Existing:Destroy()
end

--==================================================
-- 05. MAIN WINDOW
--==================================================

local ScreenGui = Create("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

local Main = Create("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(760, 480),
    Position = UDim2.new(0.5, -380, 0.5, -240),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, ScreenGui)

Corner(Main, 12)
Stroke(Main)

--==================================================
-- 06. SIDEBAR
--==================================================

local Sidebar = Create("Frame", {
    Name = "Sidebar",
    Size = UDim2.new(0, 180, 1, 0),
    BackgroundColor3 = Theme.Sidebar,
    BorderSizePixel = 0
}, Main)

Corner(Sidebar, 12)

Create("Frame", {
    Size = UDim2.new(0, 12, 1, 0),
    Position = UDim2.new(1, -12, 0, 0),
    BackgroundColor3 = Theme.Sidebar,
    BorderSizePixel = 0
}, Sidebar)

MakeLabel(
    Sidebar,
    "NOVA",
    UDim2.fromOffset(20, 20),
    UDim2.new(1, -40, 0, 35),
    23,
    Theme.Accent,
    Enum.Font.GothamBold
)

MakeLabel(
    Sidebar,
    "INTERFACE / 1.4",
    UDim2.fromOffset(21, 52),
    UDim2.new(1, -40, 0, 18),
    9,
    Theme.Muted
)

local Navigation = Create("Frame", {
    Name = "Navigation",
    Position = UDim2.fromOffset(12, 105),
    Size = UDim2.new(1, -24, 0, 190),
    BackgroundTransparency = 1
}, Sidebar)

Create("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Navigation)

--==================================================
-- 07. CONTENT
--==================================================

local Content = Create("Frame", {
    Name = "Content",
    Position = UDim2.fromOffset(200, 0),
    Size = UDim2.new(1, -200, 1, 0),
    BackgroundTransparency = 1
}, Main)

local Header = Create("Frame", {
    Name = "Header",
    Position = UDim2.fromOffset(20, 18),
    Size = UDim2.new(1, -40, 0, 55),
    BackgroundTransparency = 1
}, Content)

local PageTitle = MakeLabel(
    Header,
    "Dashboard",
    UDim2.fromOffset(0, 0),
    UDim2.new(0.7, 0, 0, 28),
    21,
    Theme.Text,
    Enum.Font.GothamBold
)

local PageSubtitle = MakeLabel(
    Header,
    "NOVA / DASHBOARD",
    UDim2.fromOffset(0, 29),
    UDim2.new(1, 0, 0, 18),
    11,
    Theme.Muted
)

local PageContainer = Create("Frame", {
    Name = "PageContainer",
    Position = UDim2.fromOffset(20, 90),
    Size = UDim2.new(1, -40, 1, -110),
    BackgroundTransparency = 1,
    ClipsDescendants = true
}, Content)

--==================================================
-- 08. PAGE MANAGEMENT
--==================================================

local Pages = {}
local CurrentPage = nil

local function CreatePage(name)
    local page = Create("Frame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        Visible = false
    }, PageContainer)

    Pages[name] = page
    return page
end

local HomePage = CreatePage("Home")
local PlayersPage = CreatePage("Players")
local SettingsPage = CreatePage("Settings")

local function ShowPage(name)
    if CurrentPage == name then
        return
    end

    local targetPage = Pages[name]

    if not targetPage then
        return
    end

    for _, page in pairs(Pages) do
        page.Visible = false
    end

    targetPage.Visible = true

    for _, button in ipairs(Navigation:GetChildren()) do
        if button:IsA("TextButton") then
            local selected = button.Name == name

            Tween(button, {
                BackgroundTransparency = selected and 0 or 1,
                BackgroundColor3 = selected
                    and Theme.SurfaceHover
                    or Theme.Sidebar,
                TextColor3 = selected
                    and Theme.Accent
                    or Theme.Muted
            })
        end
    end

    PageTitle.Text = name == "Home"
        and "Dashboard"
        or name

    PageSubtitle.Text = "NOVA / " ..
        (name == "Home" and "DASHBOARD" or string.upper(name))

    CurrentPage = name
end

--==================================================
-- 09. HOME DASHBOARD
--==================================================

local Hour = tonumber(os.date("%H"))
local Greeting = "Good evening"

if Hour >= 5 and Hour < 12 then
    Greeting = "Good morning"
elseif Hour >= 12 and Hour < 18 then
    Greeting = "Good afternoon"
end

MakeLabel(
    HomePage,
    Greeting .. ", " .. LocalPlayer.DisplayName .. ".",
    UDim2.fromOffset(0, 0),
    UDim2.new(1, -5, 0, 29),
    19,
    Theme.Text,
    Enum.Font.GothamBold
)

MakeLabel(
    HomePage,
    os.date("%A, %B %d") .. " / NOVA WORKSPACE",
    UDim2.fromOffset(0, 31),
    UDim2.new(1, -5, 0, 17),
    9,
    Theme.Muted
)

-- Profile card
local ProfileCard = Create("Frame", {
    Name = "ProfileCard",
    Position = UDim2.fromOffset(0, 58),
    Size = UDim2.new(1, 0, 0, 142),
    BackgroundColor3 = Theme.Surface,
    BorderSizePixel = 0
}, HomePage)

Corner(ProfileCard, 12)
Stroke(ProfileCard)

Create("Frame", {
    Size = UDim2.new(0, 3, 1, -30),
    Position = UDim2.fromOffset(0, 15),
    BackgroundColor3 = Theme.Accent,
    BorderSizePixel = 0
}, ProfileCard)

local AvatarBox = Create("Frame", {
    Position = UDim2.fromOffset(17, 17),
    Size = UDim2.fromOffset(82, 82),
    BackgroundColor3 = Theme.SurfaceHover,
    BorderSizePixel = 0
}, ProfileCard)

Corner(AvatarBox, 12)

local ProfileAvatar = Create("ImageLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    ScaleType = Enum.ScaleType.Crop
}, AvatarBox)

Corner(ProfileAvatar, 12)

local ActiveDot = Create("Frame", {
    Position = UDim2.new(1, -15, 1, -15),
    Size = UDim2.fromOffset(13, 13),
    BackgroundColor3 = Theme.Success,
    BorderSizePixel = 0,
    ZIndex = 3
}, AvatarBox)

Corner(ActiveDot, 20)
Stroke(ActiveDot, Theme.Surface)

MakeLabel(
    ProfileCard,
    "● ACTIVE NOW",
    UDim2.fromOffset(115, 18),
    UDim2.new(1, -130, 0, 17),
    9,
    Theme.Success,
    Enum.Font.GothamSemibold
)

MakeLabel(
    ProfileCard,
    LocalPlayer.DisplayName,
    UDim2.fromOffset(115, 39),
    UDim2.new(1, -130, 0, 25),
    16,
    Theme.Text,
    Enum.Font.GothamBold
)

MakeLabel(
    ProfileCard,
    "@" .. LocalPlayer.Name,
    UDim2.fromOffset(115, 65),
    UDim2.new(1, -130, 0, 18),
    11,
    Theme.Muted
)

Create("Frame", {
    Position = UDim2.fromOffset(17, 108),
    Size = UDim2.new(1, -34, 0, 1),
    BackgroundColor3 = Theme.Border,
    BorderSizePixel = 0
}, ProfileCard)

MakeLabel(
    ProfileCard,
    os.date("%A, %B %d"),
    UDim2.fromOffset(17, 115),
    UDim2.new(1, -34, 0, 17),
    10,
    Theme.Muted
)

--==================================================
-- 10. STAT CARDS
--==================================================

local StatContainer = Create("Frame", {
    Name = "Stats",
    Position = UDim2.fromOffset(0, 212),
    Size = UDim2.new(1, 0, 0, 88),
    BackgroundTransparency = 1
}, HomePage)

local function CreateStatCard(name, title, value, description, x)
    local card = Create("Frame", {
        Name = name,
        Position = UDim2.new(x, 0, 0, 0),
        Size = UDim2.new(0.5, -5, 1, 0),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0
    }, StatContainer)

    Corner(card, 10)
    Stroke(card)

    MakeLabel(
        card, title,
        UDim2.fromOffset(12, 9),
        UDim2.new(1, -24, 0, 16),
        9, Theme.Muted
    )

    local valueLabel = MakeLabel(
        card, value,
        UDim2.fromOffset(12, 28),
        UDim2.new(1, -24, 0, 25),
        19, Theme.Text,
        Enum.Font.GothamBold
    )

    MakeLabel(
        card, description,
        UDim2.fromOffset(12, 59),
        UDim2.new(1, -24, 0, 15),
        8, Theme.Muted
    )

    return valueLabel
end

local PlayerCountLabel = CreateStatCard(
    "PlayerCount",
    "SERVER PLAYERS",
    "0",
    "Players in this server",
    0
)

local PlayerServerTimeLabel = CreateStatCard(
    "PlayerServerTime",
    "PLAYER-SERVER TIME",
    "00:00:00",
    "Current session uptime",
    0.5
)

local function UpdatePlayerCount()
    PlayerCountLabel.Text = tostring(#Players:GetPlayers())
end

Connect(Players.PlayerAdded, UpdatePlayerCount)

Connect(Players.PlayerRemoving, function()
    task.defer(function()
        if Running then
            UpdatePlayerCount()
        end
    end)
end)

UpdatePlayerCount()

local SessionStart = time()

task.spawn(function()
    while Running and ScreenGui.Parent do

        local elapsed = time() - SessionStart
        PlayerServerTimeLabel.Text = FormatTime(elapsed)

        task.wait(1)
    end
end)

--==================================================
-- 11. INFORMATION CARD
--==================================================

local InfoCard = Create("Frame", {
    Name = "QuickInfo",
    Position = UDim2.fromOffset(0, 310),
    Size = UDim2.new(1, 0, 0, 65),
    BackgroundColor3 = Theme.Surface,
    BorderSizePixel = 0
}, HomePage)

Corner(InfoCard, 10)
Stroke(InfoCard)

MakeLabel(
    InfoCard,
    "NOVA INFORMATION",
    UDim2.fromOffset(14, 5),
    UDim2.new(1, -28, 0, 19),
    10,
    Theme.Accent,
    Enum.Font.GothamBold
)

MakeLabel(
    InfoCard,
    "Scripter: Akii (Arthur @DidYouHeardme223)",
    UDim2.fromOffset(14, 27),
    UDim2.new(1, -28, 0, 25),
    12,
    Theme.Text,
    Enum.Font.GothamSemibold
)

task.spawn(function()
    local success, image = pcall(function()
        return Players:GetUserThumbnailAsync(
            LocalPlayer.UserId,
            Enum.ThumbnailType.HeadShot,
            Enum.ThumbnailSize.Size150x150
        )
    end)

    if success and Running and ProfileAvatar.Parent then
        ProfileAvatar.Image = image
    end
end)

--==================================================
-- 12. PLAYERS PAGE
--==================================================

local SelectedPlayer = nil
local PlayerEntries = {}

local PlayerList = Create("ScrollingFrame", {
    Name = "PlayerList",
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.fromOffset(0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, PlayersPage)

Create("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.Name
}, PlayerList)

local function UpdateSelection()
    for player, data in pairs(PlayerEntries) do
        local selected = player == SelectedPlayer

        Tween(data.Frame, {
            Size = UDim2.new(
                1,
                -8,
                0,
                selected and 104 or 58
            )
        })

        data.TeleportButton.Visible = selected
    end
end

local function AddPlayer(player)
    if player == LocalPlayer or PlayerEntries[player] then
        return
    end

    local entry = Create("Frame", {
        Name = player.Name,
        Size = UDim2.new(1, -8, 0, 58),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
        ClipsDescendants = true
    }, PlayerList)

    Corner(entry, 10)
    Stroke(entry)

    local avatar = Create("ImageLabel", {
        Position = UDim2.fromOffset(9, 8),
        Size = UDim2.fromOffset(42, 42),
        BackgroundColor3 = Theme.Border,
        BorderSizePixel = 0,
        ScaleType = Enum.ScaleType.Crop
    }, entry)

    Corner(avatar, 100)

    MakeLabel(
        entry,
        player.DisplayName,
        UDim2.fromOffset(62, 8),
        UDim2.new(1, -75, 0, 22),
        12,
        Theme.Text,
        Enum.Font.GothamBold
    )

    MakeLabel(
        entry,
        "@" .. player.Name,
        UDim2.fromOffset(62, 29),
        UDim2.new(1, -75, 0, 17),
        10,
        Theme.Muted
    )

    local teleportButton = Create("TextButton", {
        Name = "Teleport",
        Position = UDim2.fromOffset(62, 58),
        Size = UDim2.new(1, -75, 0, 34),
        BackgroundColor3 = Theme.Accent,
        Text = "Teleport",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Visible = false,
        ZIndex = 6
    }, entry)

    Corner(teleportButton, 7)

    local clickArea = Create("TextButton", {
        Name = "Select",
        Size = UDim2.new(1, 0, 0, 58),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 5
    }, entry)

    PlayerEntries[player] = {
        Frame = entry,
        TeleportButton = teleportButton
    }

    Connect(clickArea.MouseButton1Click, function()
        if SelectedPlayer == player then
            SelectedPlayer = nil
        else
            SelectedPlayer = player
        end

        UpdateSelection()
    end)

    -- Teleport beside selected player
    Connect(teleportButton.MouseButton1Click, function()
        if player.Parent ~= Players then
            return
        end

        local character = LocalPlayer.Character
        local targetCharacter = player.Character

        if not character or not targetCharacter then
            return
        end

        local targetRoot = targetCharacter:FindFirstChild("HumanoidRootPart")

        if not targetRoot then
            return
        end

        local destination = targetRoot.CFrame * CFrame.new(3, 0, 0)
        character:PivotTo(destination)

        print("[NOVA] Teleported to:", player.Name)
    end)

    task.spawn(function()
        local success, image = pcall(function()
            return Players:GetUserThumbnailAsync(
                player.UserId,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size100x100
            )
        end)

        if success and Running and avatar.Parent then
            avatar.Image = image
        end
    end)
end

local function RemovePlayer(player)
    local data = PlayerEntries[player]

    if not data then
        return
    end

    if SelectedPlayer == player then
        SelectedPlayer = nil
    end

    data.Frame:Destroy()
    PlayerEntries[player] = nil
end

for _, player in ipairs(Players:GetPlayers()) do
    AddPlayer(player)
end

Connect(Players.PlayerAdded, AddPlayer)
Connect(Players.PlayerRemoving, RemovePlayer)

--==================================================
-- 13. SETTINGS PAGE
--==================================================

local SettingsContainer = Create("ScrollingFrame", {
    Name = "SettingsContainer",
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.fromOffset(0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, SettingsPage)

Create("UIListLayout", {
    Padding = UDim.new(0, 10),
    SortOrder = Enum.SortOrder.LayoutOrder
}, SettingsContainer)

local function SettingsLabel(text, order)
    return Create("TextLabel", {
        Size = UDim2.new(1, -6, 0, 24),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Theme.Muted,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = order
    }, SettingsContainer)
end

local function SettingsButton(text, order, callback)
    local button = Create("TextButton", {
        Name = text,
        Size = UDim2.new(1, -6, 0, 42),
        BackgroundColor3 = Theme.Surface,
        Text = text,
        TextColor3 = Theme.Text,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        LayoutOrder = order
    }, SettingsContainer)

    Corner(button, 9)
    Stroke(button)

    Connect(button.MouseEnter, function()
        Tween(button, {
            BackgroundColor3 = Theme.SurfaceHover
        })
    end)

    Connect(button.MouseLeave, function()
        Tween(button, {
            BackgroundColor3 = Theme.Surface
        })
    end)

    Connect(button.MouseButton1Click, callback)

    return button
end

local Unload

SettingsButton("Unload NOVA", 1, function()
    Unload()
end)

--==================================================
-- 14. SERVER HOP
--==================================================

local HopBusy = false
local HopButton

HopButton = SettingsButton("Server Hop", 2, function()
    if HopBusy then
        return
    end

    HopBusy = true
    HopButton.Text = "Joining another server..."

    local success, err = pcall(function()
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end)

    if not success then
        warn("[NOVA] Server Hop failed:", err)
        HopButton.Text = "Server Hop Failed"
    end

    task.delay(5, function()
        if Running and HopButton.Parent then
            HopButton.Text = "Server Hop"
            HopBusy = false
        end
    end)
end)

--==================================================
-- 15. TP CLICK
--==================================================

local TpClickEnabled = false
local TpClickButton

TpClickButton = SettingsButton("TP Click: OFF", 3, function()
    TpClickEnabled = not TpClickEnabled

    TpClickButton.Text = TpClickEnabled
        and "TP Click: ON"
        or "TP Click: OFF"

    TpClickButton.TextColor3 = TpClickEnabled
        and Theme.Accent
        or Theme.Text
end)

Connect(UserInputService.InputBegan, function(input, gameProcessed)
    if gameProcessed or not TpClickEnabled then
        return
    end

    if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
        return
    end

    local ctrlPressed =
        UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
        or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)

    if not ctrlPressed then
        return
    end

    local character = LocalPlayer.Character

    if not character or not Mouse.Target then
        return
    end

    local destination = Mouse.Hit.Position + Vector3.new(0, 3, 0)

    character:PivotTo(CFrame.new(destination))
end)

--==================================================
-- AIMBOT SETTINGS
--==================================================

local AimbotEnabled = false
local Aiming = false
local AimbotKey = Enum.KeyCode.LeftShift
local WaitingForKey = false

local FovRadius = 50

local Camera = workspace.CurrentCamera

-- FOV Circle
local FovCircle = Drawing.new("Circle")

FovCircle.Radius = FovRadius
FovCircle.Color = Color3.fromRGB(255, 255, 0)
FovCircle.Thickness = 1
FovCircle.Transparency = 0.6
FovCircle.Filled = false
FovCircle.Visible = false

-- Find closest target
local function GetClosestTarget()
    local closest = nil
    local shortest = math.huge

    local myCharacter = LocalPlayer.Character
    local myHead = myCharacter
        and myCharacter:FindFirstChild("Head")

    if not myHead then
        return nil
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local character = player.Character

            if character then
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                local head = character:FindFirstChild("Head")

                if humanoid and humanoid.Health > 0 and head then
                    local screenPosition, onScreen =
                        Camera:WorldToViewportPoint(head.Position)

                    if onScreen then
                        local screenPoint = Vector2.new(
                            screenPosition.X,
                            screenPosition.Y
                        )

                        local distanceFromCenter =
                            (screenPoint - FovCircle.Position).Magnitude

                        local distance3D =
                            (head.Position - myHead.Position).Magnitude

                        if distanceFromCenter <= FovRadius
                            and distance3D < shortest then

                            shortest = distance3D
                            closest = head
                        end
                    end
                end
            end
        end
    end

    return closest
end

-- Toggle button
local AimbotButton

AimbotButton = SettingsButton("Aimbot: OFF", 7, function()
    AimbotEnabled = not AimbotEnabled

    AimbotButton.Text = AimbotEnabled
        and "Aimbot: ON"
        or "Aimbot: OFF"

    AimbotButton.TextColor3 = AimbotEnabled
        and Theme.Accent
        or Theme.Text

    FovCircle.Visible = AimbotEnabled

    if not AimbotEnabled then
        Aiming = false
    end
end)

-- Keybind button
local KeybindButton

KeybindButton = SettingsButton(
    "Aimbot Keybind: LeftShift",
    8,
    function()
        WaitingForKey = true
        KeybindButton.Text = "Press any key..."
    end
)

-- Key input
Connect(UserInputService.InputBegan, function(input, gameProcessed)

    if WaitingForKey then
        if input.UserInputType == Enum.UserInputType.Keyboard
            and input.KeyCode ~= Enum.KeyCode.Unknown then

            AimbotKey = input.KeyCode
            WaitingForKey = false

            KeybindButton.Text =
                "Aimbot Keybind: " .. AimbotKey.Name
        end

        return
    end

    if gameProcessed or not AimbotEnabled then
        return
    end

    if input.KeyCode == AimbotKey then
        Aiming = true
    end
end)

Connect(UserInputService.InputEnded, function(input)
    if input.KeyCode == AimbotKey then
        Aiming = false
    end
end)

-- Main aiming loop
Connect(RunService.RenderStepped, function()
    if not Running then
        return
    end

    Camera = workspace.CurrentCamera

    if not Camera then
        return
    end

    FovCircle.Position = Vector2.new(
        Camera.ViewportSize.X / 2,
        Camera.ViewportSize.Y / 2
    )

    if AimbotEnabled and Aiming then
        local target = GetClosestTarget()

        if target then
            Camera.CFrame = CFrame.new(
                Camera.CFrame.Position,
                target.Position
            )
        end
    end
end)

--==================================================
-- 16. MOVEMENT SETTINGS
--==================================================

SettingsLabel("MOVEMENT", 4)

local function SettingsInput(
    name,
    defaultValue,
    maximum,
    order,
    apply
)
    local box = Create("TextBox", {
        Name = name,
        Size = UDim2.new(1, -6, 0, 42),
        BackgroundColor3 = Theme.Surface,
        Text = tostring(defaultValue),
        PlaceholderText = name,
        TextColor3 = Theme.Text,
        PlaceholderColor3 = Theme.Muted,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        LayoutOrder = order
    }, SettingsContainer)

    Corner(box, 9)
    Stroke(box)

    Connect(box.FocusLost, function()
        local value = tonumber(box.Text)

        if not value or value ~= value
            or value == math.huge
            or value == -math.huge then
            box.Text = tostring(defaultValue)
            return
        end

        value = math.clamp(value, 0, maximum)
        box.Text = tostring(value)

        local character = LocalPlayer.Character
        local humanoid = character
            and character:FindFirstChildOfClass("Humanoid")

        if humanoid then
            apply(humanoid, value)
        end
    end)

    return box
end

SettingsInput(
    "WalkSpeed",
    Config.WalkSpeed,
    Config.MaxWalkSpeed,
    5,
    function(humanoid, value)
        humanoid.WalkSpeed = value
    end
)

SettingsInput(
    "JumpPower",
    Config.JumpPower,
    Config.MaxJumpPower,
    6,
    function(humanoid, value)
        humanoid.UseJumpPower = true
        humanoid.JumpPower = value
    end
)

--==================================================
-- 17. NAVIGATION
--==================================================

local function CreateNavButton(name, order)
    local button = Create("TextButton", {
        Name = name,
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = Theme.Sidebar,
        BackgroundTransparency = 1,
        Text = "   " .. name,
        TextColor3 = Theme.Muted,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        LayoutOrder = order
    }, Navigation)

    Corner(button, 7)

    Connect(button.MouseEnter, function()
        if CurrentPage ~= name then
            Tween(button, {
                BackgroundTransparency = 0,
                BackgroundColor3 = Theme.SurfaceHover
            })
        end
    end)

    Connect(button.MouseLeave, function()
        if CurrentPage ~= name then
            Tween(button, {
                BackgroundTransparency = 1,
                TextColor3 = Theme.Muted
            })
        end
    end)

    Connect(button.MouseButton1Click, function()
        ShowPage(name)
    end)

    return button
end

CreateNavButton("Home", 1)
CreateNavButton("Players", 2)
CreateNavButton("Settings", 3)

--==================================================
-- 18. WINDOW CONTROLS
--==================================================

local CloseButton = Create("TextButton", {
    Name = "Close",
    Position = UDim2.new(1, -36, 0, 18),
    Size = UDim2.fromOffset(24, 24),
    BackgroundColor3 = Theme.Surface,
    Text = "×",
    TextColor3 = Theme.Muted,
    Font = Enum.Font.Gotham,
    TextSize = 18,
    BorderSizePixel = 0,
    AutoButtonColor = false
}, Header)

Corner(CloseButton, 6)

local MinimizeButton = Create("TextButton", {
    Name = "Minimize",
    Position = UDim2.new(1, -68, 0, 18),
    Size = UDim2.fromOffset(24, 24),
    BackgroundColor3 = Theme.Surface,
    Text = "−",
    TextColor3 = Theme.Muted,
    Font = Enum.Font.Gotham,
    TextSize = 17,
    BorderSizePixel = 0,
    AutoButtonColor = false
}, Header)

Corner(MinimizeButton, 6)

local MiniButton = Create("TextButton", {
    Name = "MiniLogo",
    Size = UDim2.fromOffset(64, 64),
    Position = UDim2.fromOffset(0, 0),
    BackgroundColor3 = Theme.Background,
    Text = "N",
    TextColor3 = Theme.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 32,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Visible = false
}, Main)

Corner(MiniButton, 14)
Stroke(MiniButton, Theme.Accent)

local Minimized = false

local function SetMinimized(state)
    if Minimized == state then
        return
    end

    Minimized = state

    if state then
        Sidebar.Visible = false
        Content.Visible = false
        MiniButton.Visible = true

        Tween(Main, {
            Size = UDim2.fromOffset(64, 64)
        })
    else
        MiniButton.Visible = false
        Sidebar.Visible = true
        Content.Visible = true

        Tween(Main, {
            Size = UDim2.fromOffset(760, 480)
        })
    end
end

--==================================================
-- 19. UNLOAD
--==================================================

Unload = function()
    if not Running then
        return
    end

    Running = false

    for _, connection in ipairs(Connections) do
        if connection.Connected then
            connection:Disconnect()
        end
    end


    if FovCircle then
    FovCircle:Remove()
    FovCircle = nil
end
    
    table.clear(Connections)
    ScreenGui:Destroy()

    print("[NOVA] Interface unloaded.")
end

Connect(CloseButton.MouseButton1Click, Unload)

Connect(MinimizeButton.MouseButton1Click, function()
    SetMinimized(true)
end)

--==================================================
-- 20. DRAGGING
--==================================================

local Dragging = false
local DragStart = nil
local StartPosition = nil
local WasDragged = false

local function StartDrag(input)
    Dragging = true
    DragStart = input.Position
    StartPosition = Main.Position
    WasDragged = false
end

Connect(Header.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        StartDrag(input)
    end
end)

Connect(MiniButton.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        StartDrag(input)
    end
end)

Connect(UserInputService.InputChanged, function(input)
    if not Dragging then
        return
    end

    if input.UserInputType ~= Enum.UserInputType.MouseMovement then
        return
    end

    local delta = input.Position - DragStart

    if delta.Magnitude > 5 then
        WasDragged = true
    end

    Main.Position = UDim2.new(
        StartPosition.X.Scale,
        StartPosition.X.Offset + delta.X,
        StartPosition.Y.Scale,
        StartPosition.Y.Offset + delta.Y
    )
end)

Connect(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        Dragging = false
    end
end)

Connect(MiniButton.MouseButton1Click, function()
    if not WasDragged then
        SetMinimized(false)
    end

    task.defer(function()
        WasDragged = false
    end)
end)

--==================================================
-- 21. INITIALIZATION
--==================================================

ShowPage("Home")

print("[NOVA] Interface v1.4 initialized successfully.")
