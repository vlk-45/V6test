-- ESP CONTROL PANEL V11
-- Roblox Studio uniquement - LocalScript à placer dans StarterPlayerScripts
-- Onglets : Aimbot, Wall Hack, FOV caméra, Settings

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- Verrou : cette version est destinée aux tests dans TON expérience Roblox Studio.
if not RunService:IsStudio() then
    warn("[ESP V11] Cette version de test fonctionne uniquement dans Roblox Studio.")
    return
end

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera
local OriginalCameraFOV = Camera and Camera.FieldOfView or 70

local Config = {
    ESP = true,
    BoxESP = true,
    NameESP = true,
    HealthESP = true,
    DistanceESP = true,
    Wallhack = true,
    MaxDistance = 2000,
    CameraFOV = math.clamp(OriginalCameraFOV, 50, 120)
}

local Objects = {}
local Closed = false

-- Nettoie une ancienne copie du panel si le script est relancé.
local previousGui = PlayerGui:FindFirstChild("ESPControlPanel")
if previousGui then
    previousGui:Destroy()
end

-- ============================================================================
-- GUI PRINCIPALE
-- ============================================================================

local gui = Instance.new("ScreenGui")
gui.Name = "ESPControlPanel"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999
gui.Parent = PlayerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(470, 390)
main.Position = UDim2.new(0, 30, 0.3, 0)
main.BackgroundColor3 = Color3.fromRGB(20, 22, 29)
main.BorderSizePixel = 0
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = main

local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundColor3 = Color3.fromRGB(26, 29, 38)
header.BorderSizePixel = 0
header.Parent = main

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 10)
headerCorner.Parent = header

local headerCover = Instance.new("Frame")
headerCover.Size = UDim2.new(1, 0, 0, 10)
headerCover.Position = UDim2.new(0, 0, 1, -10)
headerCover.BackgroundColor3 = header.BackgroundColor3
headerCover.BorderSizePixel = 0
headerCover.Parent = header

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, -100, 1, 0)
title.Position = UDim2.fromOffset(16, 0)
title.BackgroundTransparency = 1
title.Text = "ESP CONTROL PANEL"
title.TextColor3 = Color3.fromRGB(245, 247, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local minimize = Instance.new("TextButton")
minimize.Name = "Minimize"
minimize.Size = UDim2.fromOffset(30, 30)
minimize.Position = UDim2.new(1, -70, 0, 9)
minimize.BackgroundColor3 = Color3.fromRGB(48, 52, 65)
minimize.BorderSizePixel = 0
minimize.Text = "−"
minimize.TextColor3 = Color3.new(1, 1, 1)
minimize.Font = Enum.Font.GothamBold
minimize.TextSize = 18
minimize.AutoButtonColor = true
minimize.Parent = header

local minimizeCorner = Instance.new("UICorner")
minimizeCorner.CornerRadius = UDim.new(0, 6)
minimizeCorner.Parent = minimize

local close = Instance.new("TextButton")
close.Name = "Close"
close.Size = UDim2.fromOffset(30, 30)
close.Position = UDim2.new(1, -35, 0, 9)
close.BackgroundColor3 = Color3.fromRGB(135, 45, 55)
close.BorderSizePixel = 0
close.Text = "×"
close.TextColor3 = Color3.new(1, 1, 1)
close.Font = Enum.Font.GothamBold
close.TextSize = 18
close.AutoButtonColor = true
close.Parent = header

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
closeCorner.Parent = close

-- Barre latérale des onglets
local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0, 118, 1, -62)
sidebar.Position = UDim2.fromOffset(10, 55)
sidebar.BackgroundColor3 = Color3.fromRGB(25, 28, 37)
sidebar.BorderSizePixel = 0
sidebar.Parent = main

local sidebarCorner = Instance.new("UICorner")
sidebarCorner.CornerRadius = UDim.new(0, 8)
sidebarCorner.Parent = sidebar

local sidebarPadding = Instance.new("UIPadding")
sidebarPadding.PaddingTop = UDim.new(0, 10)
sidebarPadding.PaddingLeft = UDim.new(0, 8)
sidebarPadding.PaddingRight = UDim.new(0, 8)
sidebarPadding.Parent = sidebar

local sidebarLayout = Instance.new("UIListLayout")
sidebarLayout.Padding = UDim.new(0, 8)
sidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
sidebarLayout.Parent = sidebar

-- Zone de contenu des pages
local content = Instance.new("Frame")
content.Name = "Content"
content.Size = UDim2.new(1, -148, 1, -62)
content.Position = UDim2.fromOffset(138, 55)
content.BackgroundColor3 = Color3.fromRGB(25, 28, 37)
content.BorderSizePixel = 0
content.Parent = main

local contentCorner = Instance.new("UICorner")
contentCorner.CornerRadius = UDim.new(0, 8)
contentCorner.Parent = content

-- ============================================================================
-- OUTILS UI
-- ============================================================================

local function addCorner(instance, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 6)
    corner.Parent = instance
    return corner
end

local function createPage(pageName)
    local page = Instance.new("Frame")
    page.Name = pageName .. "Page"
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = content

    local pageTitle = Instance.new("TextLabel")
    pageTitle.Name = "PageTitle"
    pageTitle.Size = UDim2.new(1, -24, 0, 34)
    pageTitle.Position = UDim2.fromOffset(12, 8)
    pageTitle.BackgroundTransparency = 1
    pageTitle.Text = string.upper(pageName)
    pageTitle.TextColor3 = Color3.fromRGB(240, 243, 250)
    pageTitle.Font = Enum.Font.GothamBold
    pageTitle.TextSize = 14
    pageTitle.TextXAlignment = Enum.TextXAlignment.Left
    pageTitle.Parent = page

    local options = Instance.new("Frame")
    options.Name = "Options"
    options.Size = UDim2.new(1, -24, 1, -52)
    options.Position = UDim2.fromOffset(12, 44)
    options.BackgroundTransparency = 1
    options.Parent = page

    local optionsLayout = Instance.new("UIListLayout")
    optionsLayout.Padding = UDim.new(0, 7)
    optionsLayout.SortOrder = Enum.SortOrder.LayoutOrder
    optionsLayout.Parent = options

    return page, options
end

local function createOptionButton(parent, text, isPlaceholder)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 36)
    button.BackgroundColor3 = isPlaceholder
        and Color3.fromRGB(43, 46, 57)
        or Color3.fromRGB(35, 39, 50)
    button.BorderSizePixel = 0
    button.AutoButtonColor = not isPlaceholder
    button.Text = text
    button.TextColor3 = isPlaceholder
        and Color3.fromRGB(155, 160, 173)
        or Color3.fromRGB(235, 238, 246)
    button.Font = Enum.Font.Gotham
    button.TextSize = 12
    button.Parent = parent
    addCorner(button, 6)

    if isPlaceholder then
        local badge = Instance.new("TextLabel")
        badge.Size = UDim2.fromOffset(68, 18)
        badge.Position = UDim2.new(1, -76, 0.5, -9)
        badge.BackgroundColor3 = Color3.fromRGB(65, 68, 80)
        badge.BorderSizePixel = 0
        badge.Text = "À VENIR"
        badge.TextColor3 = Color3.fromRGB(205, 209, 220)
        badge.Font = Enum.Font.GothamBold
        badge.TextSize = 8
        badge.Parent = button
        addCorner(badge, 4)
    end

    return button
end

-- ============================================================================
-- PAGES / ONGLETS
-- ============================================================================

local wallPage, wallOptions = createPage("Wall Hack")
local aimbotPage, aimbotOptions = createPage("Aimbot")
local fovPage, fovOptions = createPage("FOV")
local settingsPage, settingsOptions = createPage("Settings")

local pages = {
    ["Aimbot"] = aimbotPage,
    ["Wall Hack"] = wallPage,
    ["FOV"] = fovPage,
    ["Settings"] = settingsPage
}

local tabButtons = {}
local activeTab = "Wall Hack"

local function showPage(tabName)
    activeTab = tabName

    for name, page in pairs(pages) do
        page.Visible = (name == tabName)
    end

    for name, button in pairs(tabButtons) do
        button.BackgroundColor3 = name == tabName
            and Color3.fromRGB(47, 105, 83)
            or Color3.fromRGB(35, 39, 50)

        button.TextColor3 = name == tabName
            and Color3.fromRGB(255, 255, 255)
            or Color3.fromRGB(190, 195, 207)
    end
end

local function createTab(tabName, order)
    local button = Instance.new("TextButton")
    button.Name = tabName:gsub("%s+", "") .. "Tab"
    button.LayoutOrder = order
    button.Size = UDim2.new(1, 0, 0, 42)
    button.BackgroundColor3 = Color3.fromRGB(35, 39, 50)
    button.BorderSizePixel = 0
    button.Text = tabName
    button.TextColor3 = Color3.fromRGB(190, 195, 207)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 11
    button.AutoButtonColor = true
    button.Parent = sidebar
    addCorner(button, 6)

    tabButtons[tabName] = button

    button.Activated:Connect(function()
        showPage(tabName)
    end)
end

createTab("Aimbot", 1)
createTab("Wall Hack", 2)
createTab("FOV", 3)
createTab("Settings", 4)

-- ============================================================================
-- COULEUR DE VIE DYNAMIQUE : VERT -> ORANGE -> ROUGE
-- ============================================================================

local function getHealthColor(health, maxHealth)
    local ratio = math.clamp(health / math.max(maxHealth, 1), 0, 1)

    local red = Color3.fromRGB(255, 45, 45)
    local orange = Color3.fromRGB(255, 165, 0)
    local green = Color3.fromRGB(50, 255, 90)

    local color
    if ratio <= 0.5 then
        color = red:Lerp(orange, ratio * 2)
    else
        color = orange:Lerp(green, (ratio - 0.5) * 2)
    end

    return string.format(
        "rgb(%d,%d,%d)",
        math.floor(color.R * 255),
        math.floor(color.G * 255),
        math.floor(color.B * 255)
    )
end

-- ============================================================================
-- BOX ESP 2D
-- ============================================================================

local function createBox()
    local box = Instance.new("Frame")
    box.Name = "PlayerBox"
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.Visible = false
    box.ZIndex = 20
    box.Parent = gui

    local lines = {}
    for i = 1, 4 do
        local line = Instance.new("Frame")
        line.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
        line.BorderSizePixel = 0
        line.ZIndex = 21
        line.Parent = box
        table.insert(lines, line)
    end

    -- Haut, bas, gauche, droite
    lines[1].Position = UDim2.fromOffset(0, 0)
    lines[1].Size = UDim2.new(1, 0, 0, 2)
    lines[2].Position = UDim2.new(0, 0, 1, -2)
    lines[2].Size = UDim2.new(1, 0, 0, 2)
    lines[3].Position = UDim2.fromOffset(0, 0)
    lines[3].Size = UDim2.new(0, 2, 1, 0)
    lines[4].Position = UDim2.new(1, -2, 0, 0)
    lines[4].Size = UDim2.new(0, 2, 1, 0)

    return box
end

-- ============================================================================
-- ESP PLAYERS
-- ============================================================================

local function createESP(player)
    if player == LocalPlayer or Objects[player] then
        return
    end

    local highlight = Instance.new("Highlight")
    highlight.Name = "TestESP"
    highlight.FillColor = Color3.fromRGB(255, 50, 50)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.75
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Enabled = false
    highlight.Parent = gui

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "TestESPInfo"
    billboard.Size = UDim2.fromOffset(170, 65)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Enabled = false
    billboard.Parent = gui

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextStrokeTransparency = 0
    label.Font = Enum.Font.GothamBold
    label.TextSize = 12
    label.RichText = true
    label.Parent = billboard

    local box = createBox()

    Objects[player] = {
        Highlight = highlight,
        Billboard = billboard,
        Label = label,
        Box = box,
        CharacterConnection = nil
    }

    local function attach(character)
        if not Objects[player] then
            return
        end

        highlight.Adornee = character

        local head = character:FindFirstChild("Head")
            or character:WaitForChild("Head", 5)

        if Objects[player] and head then
            billboard.Adornee = head
        end
    end

    if player.Character then
        task.spawn(attach, player.Character)
    end

    Objects[player].CharacterConnection = player.CharacterAdded:Connect(attach)
end

local function removeESP(player)
    local object = Objects[player]
    if not object then
        return
    end

    if object.CharacterConnection then
        object.CharacterConnection:Disconnect()
    end

    object.Highlight:Destroy()
    object.Billboard:Destroy()
    object.Box:Destroy()
    Objects[player] = nil
end

local function updateBox(object, character)
    Camera = workspace.CurrentCamera
    if not Camera then
        object.Box.Visible = false
        return
    end

    local success, cf, size = pcall(function()
        return character:GetBoundingBox()
    end)

    if not success then
        object.Box.Visible = false
        return
    end

    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge
    local visiblePoints = 0

    for _, x in ipairs({-1, 1}) do
        for _, y in ipairs({-1, 1}) do
            for _, z in ipairs({-1, 1}) do
                local worldCorner = cf:PointToWorldSpace(Vector3.new(
                    size.X * x / 2,
                    size.Y * y / 2,
                    size.Z * z / 2
                ))

                local screen = Camera:WorldToViewportPoint(worldCorner)
                if screen.Z > 0 then
                    visiblePoints += 1
                    minX = math.min(minX, screen.X)
                    minY = math.min(minY, screen.Y)
                    maxX = math.max(maxX, screen.X)
                    maxY = math.max(maxY, screen.Y)
                end
            end
        end
    end

    if visiblePoints < 2 then
        object.Box.Visible = false
        return
    end

    local viewport = Camera.ViewportSize
    minX = math.clamp(minX, 0, viewport.X)
    minY = math.clamp(minY, 0, viewport.Y)
    maxX = math.clamp(maxX, 0, viewport.X)
    maxY = math.clamp(maxY, 0, viewport.Y)

    local width = maxX - minX
    local height = maxY - minY

    if width < 2 or height < 2 then
        object.Box.Visible = false
        return
    end

    object.Box.Position = UDim2.fromOffset(minX, minY)
    object.Box.Size = UDim2.fromOffset(width, height)
    object.Box.Visible = true
end

-- Initialise les joueurs présents puis écoute les arrivées/départs.
for _, player in ipairs(Players:GetPlayers()) do
    createESP(player)
end

local addedConnection = Players.PlayerAdded:Connect(createESP)
local removingConnection = Players.PlayerRemoving:Connect(removeESP)

-- ============================================================================
-- OPTIONS WALL HACK : mêmes options et mêmes fonctions que la V5
-- ============================================================================

local function createWallToggle(name)
    local button = createOptionButton(wallOptions, "", false)

    local function refresh()
        button.Text = name .. "     " .. (Config[name] and "ON" or "OFF")
        button.BackgroundColor3 = Config[name]
            and Color3.fromRGB(35, 105, 75)
            or Color3.fromRGB(55, 58, 68)
    end

    button.Activated:Connect(function()
        Config[name] = not Config[name]
        refresh()
    end)

    refresh()
end

for _, name in ipairs({
    "ESP",
    "BoxESP",
    "NameESP",
    "HealthESP",
    "DistanceESP",
    "Wallhack"
}) do
    createWallToggle(name)
end

-- ============================================================================
-- AIM ASSIST : PERSONNAGES JOUEURS DE TON EXPERIENCE, EN TEST STUDIO

local AimConfig = {
    Enabled = false,
    TargetPart = "Head",       -- Head / Body / Random
    Activation = "Right Click", -- Always / Right Click
    VisibilityCheck = true,
    Smoothness = 12,           -- 1 = rapide, 100 = lent
    AimFOV = 180,              -- rayon en pixels
}

local aimSliderConnections = {}
local rightMouseHeld = false
local currentAimModel = nil
local currentRandomPart = nil

local aimFOVCircle = Instance.new("Frame")
aimFOVCircle.Name = "AimFOVCircle"
aimFOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
aimFOVCircle.Size = UDim2.fromOffset(AimConfig.AimFOV * 2, AimConfig.AimFOV * 2)
aimFOVCircle.BackgroundTransparency = 1
aimFOVCircle.BorderSizePixel = 0
aimFOVCircle.Visible = false
aimFOVCircle.ZIndex = 5
aimFOVCircle.Parent = gui
local aimCircleCorner = Instance.new("UICorner")
aimCircleCorner.CornerRadius = UDim.new(1, 0)
aimCircleCorner.Parent = aimFOVCircle
local aimCircleStroke = Instance.new("UIStroke")
aimCircleStroke.Color = Color3.fromRGB(55, 190, 130)
aimCircleStroke.Thickness = 1.5
aimCircleStroke.Transparency = 0.15
aimCircleStroke.Parent = aimFOVCircle

local function makeAimButton(label, callback)
    local button = createOptionButton(aimbotOptions, label, false)
    button.Activated:Connect(callback)
    return button
end

local function makeAimSlider(titleText, minValue, maxValue, initialValue, onChanged)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 58)
    row.BackgroundColor3 = Color3.fromRGB(35, 39, 50)
    row.BorderSizePixel = 0
    row.Parent = aimbotOptions
    addCorner(row, 6)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 0, 20)
    label.Position = UDim2.fromOffset(10, 5)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(235, 238, 246)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 10
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -24, 0, 6)
    track.Position = UDim2.fromOffset(12, 39)
    track.BackgroundColor3 = Color3.fromRGB(65, 70, 84)
    track.BorderSizePixel = 0
    track.Active = true
    track.Parent = row
    addCorner(track, 3)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(55, 190, 130)
    fill.BorderSizePixel = 0
    fill.Parent = track
    addCorner(fill, 3)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(14, 14)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new(0, 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.fromRGB(245, 247, 255)
    knob.BorderSizePixel = 0
    knob.Active = true
    knob.Parent = track
    addCorner(knob, 7)

    local value = initialValue
    local draggingSlider = false

    local function refresh()
        local alpha = math.clamp((value - minValue) / (maxValue - minValue), 0, 1)
        label.Text = titleText .. "  |  " .. tostring(value)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, 0.5, 0)
    end

    local function setFromX(x)
        local width = track.AbsoluteSize.X
        if width <= 0 then return end
        local alpha = math.clamp((x - track.AbsolutePosition.X) / width, 0, 1)
        value = math.floor(minValue + alpha * (maxValue - minValue) + 0.5)
        refresh()
        onChanged(value)
    end

    local function beginDrag(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = true
            setFromX(input.Position.X)
        end
    end

    track.InputBegan:Connect(beginDrag)
    knob.InputBegan:Connect(beginDrag)

    table.insert(aimSliderConnections, UserInputService.InputChanged:Connect(function(input)
        if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end))

    table.insert(aimSliderConnections, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = false
        end
    end))

    refresh()
end

local enableAimButton
local targetPartButton
local activationButton
local visibilityButton

local function refreshAimButtons()
    enableAimButton.Text = "Aim Assist  |  " .. (AimConfig.Enabled and "ON" or "OFF")
    enableAimButton.BackgroundColor3 = AimConfig.Enabled
        and Color3.fromRGB(35, 105, 75) or Color3.fromRGB(55, 58, 68)
    targetPartButton.Text = "Target Part  |  " .. AimConfig.TargetPart
    activationButton.Text = "Activation  |  " .. AimConfig.Activation
    visibilityButton.Text = "Visibility Check  |  " .. (AimConfig.VisibilityCheck and "ON" or "OFF")
    visibilityButton.BackgroundColor3 = AimConfig.VisibilityCheck
        and Color3.fromRGB(35, 105, 75) or Color3.fromRGB(55, 58, 68)
end

enableAimButton = makeAimButton("Aim Assist  |  OFF", function()
    AimConfig.Enabled = not AimConfig.Enabled
    if not AimConfig.Enabled then
        currentAimModel, currentRandomPart = nil, nil
    end
    refreshAimButtons()
end)

targetPartButton = makeAimButton("Target Part  |  Head", function()
    local choices = {"Head", "Body", "Random"}
    local index = table.find(choices, AimConfig.TargetPart) or 1
    AimConfig.TargetPart = choices[index % #choices + 1]
    currentRandomPart = nil
    refreshAimButtons()
end)

activationButton = makeAimButton("Activation  |  Right Click", function()
    AimConfig.Activation = AimConfig.Activation == "Right Click" and "Always" or "Right Click"
    refreshAimButtons()
end)

visibilityButton = makeAimButton("Visibility Check  |  ON", function()
    AimConfig.VisibilityCheck = not AimConfig.VisibilityCheck
    refreshAimButtons()
end)

makeAimSlider("Smoothness", 1, 100, AimConfig.Smoothness, function(value)
    AimConfig.Smoothness = value
end)

makeAimSlider("Aim FOV (px)", 50, 500, AimConfig.AimFOV, function(value)
    AimConfig.AimFOV = value
    aimFOVCircle.Size = UDim2.fromOffset(value * 2, value * 2)
end)

local aimbotNote = Instance.new("TextLabel")
aimbotNote.Size = UDim2.new(1, 0, 0, 24)
aimbotNote.BackgroundTransparency = 1
aimbotNote.Text = "Test Studio : vise les personnages des autres joueurs de ton experience."
aimbotNote.TextColor3 = Color3.fromRGB(145, 152, 168)
aimbotNote.Font = Enum.Font.Gotham
aimbotNote.TextSize = 9
aimbotNote.TextWrapped = true
aimbotNote.Parent = aimbotOptions
refreshAimButtons()

local aimInputBeganConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.UserInputType == Enum.UserInputType.MouseButton2 and not gameProcessed then
        rightMouseHeld = true
    end
end)

local aimInputEndedConnection = UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        rightMouseHeld = false
    end
end)

local function getAimPart(model)
    if not model or not model:IsA("Model") then return nil end
    local humanoid = model:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return nil end

    local head = model:FindFirstChild("Head")
    local body = model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("UpperTorso")
        or model:FindFirstChild("Torso")

    if AimConfig.TargetPart == "Head" then return head or body end
    if AimConfig.TargetPart == "Body" then return body or head end

    if currentAimModel ~= model or not currentRandomPart or not currentRandomPart.Parent then
        local choices = {}
        if head and head:IsA("BasePart") then table.insert(choices, head) end
        if body and body:IsA("BasePart") then table.insert(choices, body) end
        currentRandomPart = #choices > 0 and choices[math.random(1, #choices)] or nil
    end
    return currentRandomPart
end

local function isAimTargetVisible(model, part)
    if not AimConfig.VisibilityCheck then return true end
    Camera = workspace.CurrentCamera
    if not Camera then return false end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = LocalPlayer.Character and {LocalPlayer.Character} or {}
    params.IgnoreWater = true

    local origin = Camera.CFrame.Position
    local result = workspace:Raycast(origin, part.Position - origin, params)
    return result ~= nil and result.Instance:IsDescendantOf(model)
end

local function findBestAimTarget()
    Camera = workspace.CurrentCamera
    if not Camera then return nil, nil end

    local viewport = Camera.ViewportSize
    local center = Vector2.new(viewport.X / 2, viewport.Y / 2)
    local bestDistance = AimConfig.AimFOV
    local bestModel, bestPart = nil, nil

    -- Cible les personnages des autres joueurs connectes au serveur de test Studio.
    -- Si les equipes sont configurees, les allies sont ignores.
    for _, targetPlayer in ipairs(Players:GetPlayers()) do
        if targetPlayer ~= LocalPlayer then
            local sameTeam = LocalPlayer.Team ~= nil and targetPlayer.Team == LocalPlayer.Team
            local model = targetPlayer.Character
            if not sameTeam and model and model:IsDescendantOf(workspace) then
                local part = getAimPart(model)
                if part and part:IsA("BasePart") then
                    local point, onScreen = Camera:WorldToViewportPoint(part.Position)
                    if onScreen and point.Z > 0 then
                        local distance = (Vector2.new(point.X, point.Y) - center).Magnitude
                        if distance <= bestDistance and isAimTargetVisible(model, part) then
                            bestDistance, bestModel, bestPart = distance, model, part
                        end
                    end
                end
            end
        end
    end
    return bestModel, bestPart
end

local aimRenderConnection = RunService.RenderStepped:Connect(function()
    Camera = workspace.CurrentCamera
    if not Camera then return end

    local viewport = Camera.ViewportSize
    aimFOVCircle.Position = UDim2.fromOffset(viewport.X / 2, viewport.Y / 2)
    aimFOVCircle.Size = UDim2.fromOffset(AimConfig.AimFOV * 2, AimConfig.AimFOV * 2)
    aimFOVCircle.Visible = AimConfig.Enabled and activeTab == "Aimbot"
        and main.Visible

    local active = AimConfig.Enabled
        and (AimConfig.Activation == "Always" or rightMouseHeld)
    if not active then
        currentAimModel, currentRandomPart = nil, nil
        return
    end

    local model, part = findBestAimTarget()
    if not model or not part then
        currentAimModel, currentRandomPart = nil, nil
        return
    end

    if currentAimModel ~= model then
        currentAimModel, currentRandomPart = model, nil
        part = getAimPart(model)
        if not part then return end
    end

    local desired = CFrame.lookAt(Camera.CFrame.Position, part.Position)
    local alpha = math.clamp(1 - (AimConfig.Smoothness / 100), 0.02, 0.9)
    Camera.CFrame = Camera.CFrame:Lerp(desired, alpha)
end)

-- FOV : CHAMP DE VISION DE LA CAMÉRA DU JEU
-- ============================================================================

local fovRow = Instance.new("Frame")
fovRow.Name = "CameraFOVSetting"
fovRow.Size = UDim2.new(1, 0, 0, 64)
fovRow.BackgroundColor3 = Color3.fromRGB(35, 39, 50)
fovRow.BorderSizePixel = 0
fovRow.Parent = fovOptions
addCorner(fovRow, 6)

local fovTitle = Instance.new("TextLabel")
fovTitle.Size = UDim2.new(1, -24, 0, 22)
fovTitle.Position = UDim2.fromOffset(10, 5)
fovTitle.BackgroundTransparency = 1
fovTitle.Text = "Camera Field of View  |  " .. Config.CameraFOV .. "°"
fovTitle.TextColor3 = Color3.fromRGB(235, 238, 246)
fovTitle.Font = Enum.Font.GothamBold
fovTitle.TextSize = 11
fovTitle.TextXAlignment = Enum.TextXAlignment.Left
fovTitle.Parent = fovRow

local fovDescription = Instance.new("TextLabel")
fovDescription.Size = UDim2.new(1, -20, 0, 14)
fovDescription.Position = UDim2.fromOffset(10, 25)
fovDescription.BackgroundTransparency = 1
fovDescription.Text = "Modifie l'angle de vision du jeu (50° à 120°)."
fovDescription.TextColor3 = Color3.fromRGB(145, 152, 168)
fovDescription.Font = Enum.Font.Gotham
fovDescription.TextSize = 9
fovDescription.TextXAlignment = Enum.TextXAlignment.Left
fovDescription.Parent = fovRow

local fovTrack = Instance.new("Frame")
fovTrack.Name = "Track"
fovTrack.Size = UDim2.new(1, -24, 0, 6)
fovTrack.Position = UDim2.fromOffset(12, 49)
fovTrack.BackgroundColor3 = Color3.fromRGB(65, 70, 84)
fovTrack.BorderSizePixel = 0
fovTrack.Active = true
fovTrack.Parent = fovRow
addCorner(fovTrack, 3)

local fovFill = Instance.new("Frame")
fovFill.Name = "Fill"
fovFill.Size = UDim2.new(0, 0, 1, 0)
fovFill.BackgroundColor3 = Color3.fromRGB(55, 190, 130)
fovFill.BorderSizePixel = 0
fovFill.Parent = fovTrack
addCorner(fovFill, 3)

local fovKnob = Instance.new("Frame")
fovKnob.Name = "Knob"
fovKnob.Size = UDim2.fromOffset(14, 14)
fovKnob.AnchorPoint = Vector2.new(0.5, 0.5)
fovKnob.Position = UDim2.new(0, 0, 0.5, 0)
fovKnob.BackgroundColor3 = Color3.fromRGB(245, 247, 255)
fovKnob.BorderSizePixel = 0
fovKnob.Active = true
fovKnob.Parent = fovTrack
addCorner(fovKnob, 7)

local FOV_MIN = 50
local FOV_MAX = 120
local fovDragging = false

local function applyCameraFOV()
    Camera = workspace.CurrentCamera
    if Camera then
        Camera.FieldOfView = Config.CameraFOV
    end
end

local function refreshFOV()
    local alpha = (Config.CameraFOV - FOV_MIN) / (FOV_MAX - FOV_MIN)
    alpha = math.clamp(alpha, 0, 1)

    fovTitle.Text = "Camera Field of View  |  " .. Config.CameraFOV .. "°"
    fovFill.Size = UDim2.new(alpha, 0, 1, 0)
    fovKnob.Position = UDim2.new(alpha, 0, 0.5, 0)
    applyCameraFOV()
end

local function setFOVFromPointer(screenX)
    local trackWidth = fovTrack.AbsoluteSize.X
    if trackWidth <= 0 then
        return
    end

    local alpha = math.clamp(
        (screenX - fovTrack.AbsolutePosition.X) / trackWidth,
        0,
        1
    )

    local value = FOV_MIN + alpha * (FOV_MAX - FOV_MIN)
    Config.CameraFOV = math.clamp(
        math.floor(value + 0.5),
        FOV_MIN,
        FOV_MAX
    )

    refreshFOV()
end

local function beginFOVDrag(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        fovDragging = true
        setFOVFromPointer(input.Position.X)
    end
end

fovTrack.InputBegan:Connect(beginFOVDrag)
fovKnob.InputBegan:Connect(beginFOVDrag)
refreshFOV()

local cameraChangedConnection = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Camera = workspace.CurrentCamera
    applyCameraFOV()
end)

local fovInputChangedConnection = UserInputService.InputChanged:Connect(function(input)
    if fovDragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        setFOVFromPointer(input.Position.X)
    end
end)

local fovInputEndedConnection = UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        fovDragging = false
    end
end)

-- ============================================================================
-- SETTINGS : AUTRES PARAMÈTRES
-- ============================================================================

createOptionButton(settingsOptions, "Max Distance  |  2000 studs", true)
createOptionButton(settingsOptions, "Box Color  |  Green", true)
createOptionButton(settingsOptions, "ESP Color  |  Red", true)

-- Raccourci clavier personnalisable pour masquer / réafficher le panel.
local panelToggleKey = Enum.KeyCode.RightShift
local waitingForPanelKey = false

local keybindButton = createOptionButton(
    settingsOptions,
    "Toggle Panel Key  |  " .. panelToggleKey.Name,
    false
)

local function refreshKeybindButton()
    if waitingForPanelKey then
        keybindButton.Text = "Appuie sur une touche...  (Échap pour annuler)"
        keybindButton.BackgroundColor3 = Color3.fromRGB(47, 105, 83)
    else
        keybindButton.Text = "Toggle Panel Key  |  " .. panelToggleKey.Name
        keybindButton.BackgroundColor3 = Color3.fromRGB(35, 39, 50)
    end
end

keybindButton.Activated:Connect(function()
    waitingForPanelKey = true
    refreshKeybindButton()
end)

createOptionButton(settingsOptions, "Reset Settings", true)

-- Affiche Wall Hack par défaut.
showPage("Wall Hack")

-- ============================================================================
-- UPDATE LOOP ESP
-- ============================================================================

local renderConnection = RunService.RenderStepped:Connect(function()
    Camera = workspace.CurrentCamera
    if not Camera then
        return
    end

    for player, object in pairs(Objects) do
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")

        local valid = false
        if Config.ESP and character and character.Parent and root and humanoid and humanoid.Health > 0 then
            local distance = (Camera.CFrame.Position - root.Position).Magnitude
            valid = distance <= Config.MaxDistance
        end

        -- Wallhack (Highlight) reste séparé du rectangle Box ESP.
        object.Highlight.Enabled = valid and Config.Wallhack
        object.Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop

        -- Box ESP 2D.
        if valid and Config.BoxESP then
            updateBox(object, character)
        else
            object.Box.Visible = false
        end

        -- Nom, distance et vie.
        if valid then
            local head = character:FindFirstChild("Head")
            object.Billboard.Adornee = head

            local distance = math.floor((Camera.CFrame.Position - root.Position).Magnitude)
            local lines = {}

            if Config.NameESP then
                table.insert(lines, player.DisplayName)
            end

            if Config.DistanceESP then
                table.insert(lines, distance .. " studs")
            end

            if Config.HealthESP then
                local health = math.floor(humanoid.Health)
                local maxHealth = math.floor(humanoid.MaxHealth)
                local color = getHealthColor(humanoid.Health, humanoid.MaxHealth)

                table.insert(lines,
                    '<font color="' .. color .. '">HP: '
                    .. health .. '/' .. maxHealth .. '</font>'
                )
            end

            object.Label.Text = table.concat(lines, "\n")
            object.Billboard.Enabled = head ~= nil and #lines > 0
        else
            object.Billboard.Enabled = false
        end
    end
end)

-- ============================================================================
-- MINIMISER / FERMETURE / DÉPLACEMENT DU PANEL
-- ============================================================================

local minimized = false

minimize.Activated:Connect(function()
    minimized = not minimized
    sidebar.Visible = not minimized
    content.Visible = not minimized
    main.Size = minimized
        and UDim2.fromOffset(470, 48)
        or UDim2.fromOffset(470, 390)
end)

-- Raccourci clavier : la touche choisie masque / réaffiche le panel.
-- Le branchement reste actif même lorsque le panel est masqué.
local keyInputConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.UserInputType ~= Enum.UserInputType.Keyboard then
        return
    end

    if waitingForPanelKey then
        if input.KeyCode == Enum.KeyCode.Escape then
            waitingForPanelKey = false
            refreshKeybindButton()
            return
        end

        if input.KeyCode ~= Enum.KeyCode.Unknown then
            panelToggleKey = input.KeyCode
            waitingForPanelKey = false
            refreshKeybindButton()
        end
        return
    end

    if gameProcessed then
        return
    end

    if input.KeyCode == panelToggleKey then
        main.Visible = not main.Visible
    end
end)

-- Déplacement du panel en faisant glisser l'en-tête.
local dragging = false
local dragStart
local startPosition

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local function cleanup()
    if Closed then
        return
    end
    Closed = true

    renderConnection:Disconnect()
    addedConnection:Disconnect()
    removingConnection:Disconnect()
    keyInputConnection:Disconnect()
    fovInputChangedConnection:Disconnect()
    fovInputEndedConnection:Disconnect()
    cameraChangedConnection:Disconnect()
    aimInputBeganConnection:Disconnect()
    aimInputEndedConnection:Disconnect()
    aimRenderConnection:Disconnect()
    for _, connection in ipairs(aimSliderConnections) do connection:Disconnect() end

    Camera = workspace.CurrentCamera
    if Camera then
        Camera.FieldOfView = OriginalCameraFOV
    end

    for player in pairs(Objects) do
        removeESP(player)
    end

    gui:Destroy()
end

close.Activated:Connect(cleanup)

print("[ESP V11] Panel de test Studio avec Aim Assist joueurs, Wall Hack et FOV caméra chargé")
