local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")

getgenv().LeviHub = getgenv().LeviHub or {}
local Config = getgenv().LeviHub
Config.AutoFarm = Config.AutoFarm or false
Config.AutoLoot = Config.AutoLoot or false
Config.AutoRevive = Config.AutoRevive or false
Config.AutoHeal = Config.AutoHeal or false
Config.UseESP = Config.UseESP or false
Config.Speed = Config.Speed or 30
Config.JumpPower = Config.JumpPower or 70
Config.TargetName = Config.TargetName or "Leviathan"
Config.TeleportDistance = Config.TeleportDistance or 8

local function notify(title, text)
    if not game:GetService("StarterGui"):FindFirstChild("SetCore") then return end
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = title;
            Text = text;
            Duration = 4;
        })
    end)
end

local function getCharacter(player)
    return player.Character or player.CharacterAdded:Wait()
end

local function getLeviTargets()
    local targets = {}
    for _, instance in pairs(workspace:GetDescendants()) do
        if instance:IsA("Model") and instance.Name:lower():find(Config.TargetName:lower()) then
            local root = instance:FindFirstChild("HumanoidRootPart") or instance:FindFirstChildWhichIsA("BasePart")
            if root and instance:FindFirstChildOfClass("Humanoid") then
                table.insert(targets, {model = instance, root = root})
            end
        end
    end
    return targets
end

local function getClosestLevi()
    local best
    local bestDistance = math.huge
    for _, data in ipairs(getLeviTargets()) do
        local distance = (RootPart.Position - data.root.Position).Magnitude
        if distance < bestDistance then
            bestDistance = distance
            best = data
        end
    end
    return best
end

local function teleportTo(position)
    if RootPart and typeof(position) == "Vector3" then
        RootPart.CFrame = CFrame.new(position + Vector3.new(0, Config.TeleportDistance, 0))
    end
end

local function safeTween(position)
    if RootPart then
        local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
        local tween = TweenService:Create(RootPart, tweenInfo, {CFrame = CFrame.new(position + Vector3.new(0, Config.TeleportDistance, 0))})
        tween:Play()
    end
end

local function attackLevi(target)
    if not target or not target.model then return end
    local root = target.root
    if RootPart and root then
        local finalPos = root.Position + Vector3.new(0, 5, 0)
        safeTween(finalPos)
        wait(0.15)
        local tool = Character:FindFirstChildOfClass("Tool")
        if tool and tool:FindFirstChild("Activate") then
            tool:Activate()
        elseif tool and tool:FindFirstChild("Handle") then
            pcall(function() tool:Activate() end)
        end
    end
end

local function collectLoot()
    for _, item in pairs(workspace:GetDescendants()) do
        if item:IsA("BasePart") and item.Name:lower():find("drop") or item.Name:lower():find("loot") or item.Name:lower():find("feather") then
            if (item.Position - RootPart.Position).Magnitude < 50 then
                local success, err = pcall(function()
                    RootPart.CFrame = CFrame.new(item.Position + Vector3.new(0, 3, 0))
                end)
                if success then
                    wait(0.1)
                end
            end
        end
    end
end

local function healPlayer()
    if Config.AutoHeal then
        pcall(function()
            local humanoid = Character:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Health < humanoid.MaxHealth then
                humanoid.Health = humanoid.MaxHealth
            end
        end)
    end
end

local function revivePlayer()
    if Config.AutoRevive and Humanoid.Health <= 0 then
        local spawn = workspace:FindFirstChild("SpawnLocation") or workspace:FindFirstChildOfClass("SpawnLocation")
        if spawn then
            RootPart.CFrame = spawn.CFrame + Vector3.new(0, 5, 0)
        end
    end
end

local function createESP(target)
    if not target or not target.model then return end
    if target.model:FindFirstChild("LeviHubESP") then return end
    local highlight = Instance.new("Highlight")
    highlight.Name = "LeviHubESP"
    highlight.Adornee = target.model
    highlight.FillColor = Color3.fromRGB(0, 140, 255)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.7
    highlight.OutlineTransparency = 0.4
    highlight.Parent = target.model
end

local function removeAllESP()
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Highlight") and obj.Name == "LeviHubESP" then
            obj:Destroy()
        end
    end
end

local function updateESP()
    if Config.UseESP then
        for _, data in ipairs(getLeviTargets()) do
            createESP(data)
        end
    else
        removeAllESP()
    end
end

local function initCharacter(character)
    Character = character
    Humanoid = character:WaitForChild("Humanoid")
    RootPart = character:WaitForChild("HumanoidRootPart")
    Humanoid.WalkSpeed = Config.Speed
    Humanoid.JumpPower = Config.JumpPower
end

if LocalPlayer.Character then
    initCharacter(LocalPlayer.Character)
end
LocalPlayer.CharacterAdded:Connect(initCharacter)

spawn(function()
    while task.wait(0.25) do
        if Config.AutoFarm then
            local target = getClosestLevi()
            if target then
                attackLevi(target)
            end
        end
        if Config.AutoLoot then
            collectLoot()
        end
        if Config.AutoHeal then
            healPlayer()
        end
        if Config.AutoRevive then
            revivePlayer()
        end
        updateESP()
        if Humanoid then
            Humanoid.WalkSpeed = Config.Speed
            Humanoid.JumpPower = Config.JumpPower
        end
    end
end)

-- Giao diện cơ bản điều khiển script
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LeviHubUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local function createButton(text, position, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 180, 0, 32)
    btn.Position = position
    btn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    btn.BorderSizePixel = 0
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Code
    btn.Text = text
    btn.TextSize = 14
    btn.Parent = screenGui
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local function createToggle(text, position, settingKey)
    local enabled = Config[settingKey]
    local btn = createButton(text .. (enabled and " ON" or " OFF"), position, function()
        Config[settingKey] = not Config[settingKey]
        btn.Text = text .. (Config[settingKey] and " ON" or " OFF")
        if settingKey == "UseESP" and not Config[settingKey] then
            removeAllESP()
        end
    end)
    return btn
end

createToggle("AutoFarm", UDim2.new(0, 0, 0, 20), "AutoFarm")
createToggle("AutoLoot", UDim2.new(0, 0, 0, 60), "AutoLoot")
createToggle("AutoHeal", UDim2.new(0, 0, 0, 100), "AutoHeal")
createToggle("AutoRevive", UDim2.new(0, 0, 0, 140), "AutoRevive")
createToggle("ESP", UDim2.new(0, 0, 0, 180), "UseESP")

local speedButton = createButton("Speed: " .. Config.Speed, UDim2.new(0, 0, 0, 220), function()
    Config.Speed = math.clamp(Config.Speed + 5, 16, 250)
    speedButton.Text = "Speed: " .. Config.Speed
end)

local jumpButton = createButton("Jump: " .. Config.JumpPower, UDim2.new(0, 0, 0, 260), function()
    Config.JumpPower = math.clamp(Config.JumpPower + 5, 50, 200)
    jumpButton.Text = "Jump: " .. Config.JumpPower
end)

local teleportButton = createButton("Teleport Levi", UDim2.new(0, 0, 0, 300), function()
    local target = getClosestLevi()
    if target then
        teleportTo(target.root.Position)
    else
        notify("LeviHub", "Không tìm thấy Levi nào.")
    end
end)

local infoLabel = Instance.new("TextLabel")
infoLabel.Size = UDim2.new(0, 220, 0, 80)
infoLabel.Position = UDim2.new(0, 0, 0, 340)
infoLabel.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
infoLabel.BorderSizePixel = 0
infoLabel.TextColor3 = Color3.fromRGB(215, 215, 215)
infoLabel.Font = Enum.Font.Code
infoLabel.TextSize = 13
infoLabel.TextWrapped = true
infoLabel.Text = "LeviHub: Di chuyển đến Levi, farm tự động, thu loot và ESP."
infoLabel.Parent = screenGui

notify("LeviHub", "Script đã kích hoạt. Bật AutoFarm và ESP để săn Levi.")

