-- Roblox Brookhaven Mod Menu
-- A comprehensive mod menu for enhanced gameplay with interactive UI

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local userInputService = game:GetService("UserInputService")
local runService = game:GetService("RunService")

-- Configuration Table
local config = {
    walkSpeed = 60,
    jumpPower = 120,
    noclipEnabled = false,
    infiniteJumpEnabled = false,
    speedBoostEnabled = false,
    speedBoostMultiplier = 2,
    flyEnabled = false,
    flySpeed = 50
}

-- UI Setup
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ModMenu"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

-- Main Frame
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 300, 0, 400)
mainFrame.Position = UDim2.new(0, 20, 0, 20)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

-- Title Label
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, 0, 0, 40)
titleLabel.Position = UDim2.new(0, 0, 0, 0)
titleLabel.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
titleLabel.BorderSizePixel = 0
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 18
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Text = "🎮 MOD MENU"
titleLabel.Parent = mainFrame

-- ScrollingFrame for buttons
local scrollingFrame = Instance.new("ScrollingFrame")
scrollingFrame.Name = "ScrollingFrame"
scrollingFrame.Size = UDim2.new(1, -10, 1, -50)
scrollingFrame.Position = UDim2.new(0, 5, 0, 45)
scrollingFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
scrollingFrame.BorderSizePixel = 0
scrollingFrame.ScrollBarThickness = 8
scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollingFrame.Parent = mainFrame

-- Toggle Button Template
local function createToggleButton(name, configKey, callback)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.new(1, -10, 0, 40)
    button.Position = UDim2.new(0, 5, 0, (#scrollingFrame:GetChildren()) * 45)
    button.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    button.BorderSizePixel = 0
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 14
    button.Font = Enum.Font.Gotham
    button.Parent = scrollingFrame
    
    local function updateText()
        button.Text = name .. ": " .. (config[configKey] and "✓ ON" or "✗ OFF")
    end
    
    updateText()
    
    button.MouseButton1Click:Connect(function()
        config[configKey] = not config[configKey]
        updateText()
        if callback then
            callback(config[configKey])
        end
    end)
    
    scrollingFrame.CanvasSize = scrollingFrame.CanvasSize + UDim2.new(0, 0, 0, 45)
    
    return button
end

-- Slider Template
local function createSlider(name, configKey, minVal, maxVal)
    local container = Instance.new("Frame")
    container.Name = name .. "Container"
    container.Size = UDim2.new(1, -10, 0, 60)
    container.Position = UDim2.new(0, 5, 0, (#scrollingFrame:GetChildren()) * 45)
    container.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    container.BorderSizePixel = 0
    container.Parent = scrollingFrame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 20)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextSize = 12
    label.Font = Enum.Font.Gotham
    label.Text = name .. ": " .. config[configKey]
    label.Parent = container
    
    local slider = Instance.new("TextButton")
    slider.Name = "Slider"
    slider.Size = UDim2.new(1, -10, 0, 20)
    slider.Position = UDim2.new(0, 5, 0, 25)
    slider.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    slider.BorderSizePixel = 0
    slider.Text = ""
    slider.Parent = container
    
    local sliderFill = Instance.new("Frame")
    sliderFill.Name = "Fill"
    sliderFill.Size = UDim2.new((config[configKey] - minVal) / (maxVal - minVal), 0, 1, 0)
    sliderFill.BackgroundColor3 = Color3.fromRGB(0, 150, 215)
    sliderFill.BorderSizePixel = 0
    sliderFill.Parent = slider
    
    slider.MouseButton1Down:Connect(function()
        local connection
        connection = runService.Heartbeat:Connect(function()
            if userInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                local relativeX = userInputService:GetMouseLocation().X - slider.AbsolutePosition.X
                local percentage = math.clamp(relativeX / slider.AbsoluteSize.X, 0, 1)
                local newValue = math.floor(minVal + percentage * (maxVal - minVal))
                config[configKey] = newValue
                sliderFill.Size = UDim2.new(percentage, 0, 1, 0)
                label.Text = name .. ": " .. newValue
            else
                connection:Disconnect()
            end
        end)
    end)
    
    scrollingFrame.CanvasSize = scrollingFrame.CanvasSize + UDim2.new(0, 0, 0, 65)
end

-- Apply Physics
local function applyPhysics()
    humanoid.WalkSpeed = config.walkSpeed
    humanoid.JumpPower = config.jumpPower
    humanoid.UseJumpPower = true
end

-- Noclip Functionality
runService.Stepped:Connect(function()
    if config.noclipEnabled then
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

-- Infinite Jump
userInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Space and config.infiniteJumpEnabled then
        humanoid:Jump()
    end
end)

-- Fly Functionality
local flyConnection
local function startFlying()
    if flyConnection then return end
    
    local rootPart = character:WaitForChild("HumanoidRootPart")
    local velocity = Instance.new("BodyVelocity")
    velocity.Parent = rootPart
    velocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    
    local direction = Vector3.new(0, 0, 0)
    
    local inputConnection = userInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        
        if input.KeyCode == Enum.KeyCode.W then
            direction = direction + rootPart.CFrame.LookVector
        elseif input.KeyCode == Enum.KeyCode.S then
            direction = direction - rootPart.CFrame.LookVector
        elseif input.KeyCode == Enum.KeyCode.A then
            direction = direction - rootPart.CFrame.RightVector
        elseif input.KeyCode == Enum.KeyCode.D then
            direction = direction + rootPart.CFrame.RightVector
        end
    end)
    
    flyConnection = runService.Heartbeat:Connect(function()
        if config.flyEnabled then
            velocity.Velocity = direction.Unit * config.flySpeed
            direction = Vector3.new(0, 0, 0)
        else
            velocity:Destroy()
            inputConnection:Disconnect()
            flyConnection:Disconnect()
            flyConnection = nil
        end
    end)
end

-- UI Buttons
createToggleButton("Walk Speed Increase", "speedBoostEnabled", function(enabled)
    if enabled then
        applyPhysics()
        humanoid.WalkSpeed = config.walkSpeed * config.speedBoostMultiplier
    else
        applyPhysics()
    end
end)

createToggleButton("Infinite Jump", "infiniteJumpEnabled")
createToggleButton("Noclip", "noclipEnabled")
createToggleButton("Fly Mode", "flyEnabled", function(enabled)
    if enabled then
        startFlying()
    elseif flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end
end)

createSlider("Walk Speed", "walkSpeed", 16, 200)
createSlider("Jump Power", "jumpPower", 20, 300)
createSlider("Fly Speed", "flySpeed", 10, 200)

-- Persistence through respawn
player.CharacterAdded:Connect(function(newCharacter)
    character = newCharacter
    humanoid = newCharacter:WaitForChild("Humanoid")
    applyPhysics()
end)

-- Initial execution
applyPhysics()

-- Toggle Menu with Insert Key
userInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.KeyCode == Enum.KeyCode.Insert then
        mainFrame.Visible = not mainFrame.Visible
    end
end)

print("✓ Mod Menu loaded! Press INSERT to toggle menu.")