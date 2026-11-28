-- ESP CONTROL PANEL V9
-- Roblox Studio - LocalScript
-- Onglets : Aimbot, Wall Hack, FOV caméra, Settings

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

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
gui.DisplayOrder = 10000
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
