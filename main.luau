-- Broken Bones IV Hack (Clean Version - No Money)
local Rayfield = loadstring(game:HttpGet('https://raw.githubusercontent.com/shlexware/Rayfield/main/source'))()

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local root = character:WaitForChild("HumanoidRootPart")
local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local flyEnabled = false
local godMode = false
local autoFarm = false
local noclipEnabled = false
local currentSpeed = 50

local bodyVelocity, bodyGyro, flyConnection, farmConnection, noclipConnection = nil, nil, nil, nil, nil

-- ==================== FUNCTIONS ====================

local function toggleFly(state)
    flyEnabled = state
    if flyEnabled then
        bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.MaxForce = Vector3.new(1,1,1) * 1000000
        bodyVelocity.Parent = torso

        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.MaxTorque = Vector3.new(1,1,1) * 1000000
        bodyGyro.Parent = torso

        humanoid.PlatformStand = true

        flyConnection = RunService.RenderStepped:Connect(function()
            local move = Vector3.new()
            if UserInputService:IsKeyPressed(Enum.KeyCode.W) then move += torso.CFrame.LookVector end
            if UserInputService:IsKeyPressed(Enum.KeyCode.S) then move -= torso.CFrame.LookVector end
            if UserInputService:IsKeyPressed(Enum.KeyCode.A) then move -= torso.CFrame.RightVector end
            if UserInputService:IsKeyPressed(Enum.KeyCode.D) then move += torso.CFrame.RightVector end
            if UserInputService:IsKeyPressed(Enum.KeyCode.Space) then move += Vector3.new(0,1,0) end
            if UserInputService:IsKeyPressed(Enum.KeyCode.LeftShift) then move -= Vector3.new(0,1,0) end

            bodyVelocity.Velocity = move.Magnitude > 0 and move.Unit * currentSpeed or Vector3.new()
            bodyGyro.CFrame = torso.CFrame
        end)

        Rayfield:Notify({Title = "Fly", Content = "Fly ON - WASD + Space/Shift", Duration = 2})
    else
        if bodyVelocity then bodyVelocity:Destroy() end
        if bodyGyro then bodyGyro:Destroy() end
        if flyConnection then flyConnection:Disconnect() end
        humanoid.PlatformStand = false
        Rayfield:Notify({Title = "Fly", Content = "Fly OFF", Duration = 2})
    end
end

local function toggleGodMode(state)
    godMode = state
    if godMode then
        humanoid.MaxHealth = math.huge
        humanoid.Health = math.huge
        Rayfield:Notify({Title = "God Mode", Content = "God Mode ON", Duration = 2})
    else
        Rayfield:Notify({Title = "God Mode", Content = "God Mode OFF", Duration = 2})
    end
end

local function setSpeed(speed)
    currentSpeed = speed
    humanoid.WalkSpeed = speed
end

local function toggleNoclip(state)
    noclipEnabled = state
    if noclipEnabled then
        noclipConnection = RunService.Stepped:Connect(function()
            if noclipEnabled and character then
                for _, part in pairs(character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
        Rayfield:Notify({Title = "Noclip", Content = "Noclip ON", Duration = 2})
    else
        if noclipConnection then noclipConnection:Disconnect() end
        -- Reset collision
        if character then
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = true end
            end
        end
        Rayfield:Notify({Title = "Noclip", Content = "Noclip OFF", Duration = 2})
    end
end

local function toggleAutoFarm(state)
    autoFarm = state
    if autoFarm then
        farmConnection = RunService.Stepped:Connect(function()
            local nearest = nil
            local minDist = math.huge
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj.Name:lower():find("bone") or obj.Name:lower():find("pickup") then
                    local dist = (obj.Position - root.Position).Magnitude
                    if dist < minDist and dist < 100 then
                        minDist = dist
                        nearest = obj
                    end
                end
            end
            if nearest then
                root.CFrame = nearest.CFrame
            end
        end)
        Rayfield:Notify({Title = "Auto Farm", Content = "Auto Farm ON", Duration = 2})
    else
        if farmConnection then farmConnection:Disconnect() end
        Rayfield:Notify({Title = "Auto Farm", Content = "Auto Farm OFF", Duration = 2})
    end
end

-- ==================== GUI ====================

local Window = Rayfield:CreateWindow({
    Name = "Broken Bones IV Hack",
    LoadingTitle = "Loading...",
    LoadingSubtitle = "Clean Version",
    ConfigurationSaving = {Enabled = true, FolderName = "BBIVHack", FileName = "Settings"}
})

local Main = Window:CreateTab("Main")
local Move = Window:CreateTab("Movement")
local Farm = Window:CreateTab("Farm")
local Misc = Window:CreateTab("Misc")

Main:CreateToggle({Name = "God Mode", Callback = toggleGodMode})
Main:CreateToggle({Name = "Fly", Callback = toggleFly})
Main:CreateSlider({Name = "Fly Speed", Range = {20, 300}, Increment = 10, CurrentValue = 50, Callback = function(v) currentSpeed = v end})

Move:CreateSlider({Name = "Walk Speed", Range = {16, 250}, Increment = 5, CurrentValue = 16, Callback = setSpeed})
Move:CreateToggle({Name = "Noclip", Callback = toggleNoclip})
Move:CreateButton({Name = "Teleport to Mouse", Callback = function()
    local mouse = player:GetMouse()
    root.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 5, 0))
end})

Farm:CreateToggle({Name = "Auto Farm Bones", Callback = toggleAutoFarm})

Misc:CreateButton({Name = "Infinite Jump", Callback = function()
    UserInputService.JumpRequest:Connect(function() humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end)
end})
Misc:CreateButton({Name = "Respawn", Callback = function() player:LoadCharacter() end})

Rayfield:Notify({Title = "Success", Content = "Script Loaded Cleanly!", Duration = 3})
