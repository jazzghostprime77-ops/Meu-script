local function getCurrentUserId()
    return game:GetService("Players").LocalPlayer or game:GetService("Players").PlayerAdded:Wait()
end

local AllowedUsers = {
    [5268682986] = true,
    [8074179932] = true,
    [5861815382] = true,
}

local player = getCurrentUserId()
local userId = player.UserId

if not AllowedUsers[userId] then
    error("kkkkkkk achou que ia usar meu script sem permissão?")
    return
end

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "Noobzin Kokusen Vip",
    LoadingTitle = "Carregando...",
    LoadingSubtitle = "By Noobzin",
    ConfigurationSaving = { Enabled = false }
})

local Tab = Window:CreateTab("Principal", 4483362458)

local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local lp = Players.LocalPlayer
local cam = workspace.CurrentCamera

local isExecuting = false
local CFloop = nil
local selectedTargetName = ""

local function getPlayers()
    local p = {}
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= lp then 
            table.insert(p, v.Name) 
        end
    end
    return p
end

local function doBlackFlash()
    if isExecuting or not lp.Character then return end
    
    local char = lp.Character
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head")
    local hum = char:FindFirstChildOfClass('Humanoid')
    if not hrp or not head or not hum then return end

    local targetPlayer = Players:FindFirstChild(selectedTargetName)
    local targetHrp = targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart")
    local originalPos = hrp.CFrame

    isExecuting = true
    hum.PlatformStand = true
    head.Anchored = true

    local moveset = char:FindFirstChild("Moveset")
    local move = moveset and moveset:FindFirstChild("Resolute Slash")

    if move then
        pcall(function() 
            if replicatesignal then
                replicatesignal(lp.Kill) 
            end
        end)
        task.wait(0.1)
        
        local target = nil
        pcall(function()
            local Knit = require(ReplicatedStorage.Knit.Knit)
            target = Knit.GetController("ToolController"):GetTarget()
        end)
        
        local skillTarget = (target and target.Parent) and target or char
        
        local remote = ReplicatedStorage:FindFirstChild("Knit")
        if remote then
            remote.Knit.Services.ResoluteSlashService.RE.Activated:FireServer(move, skillTarget)
        end
    end

    if CFloop then CFloop:Disconnect() end
    CFloop = RunService.Heartbeat:Connect(function(deltaTime)
        if not isExecuting or not head or not head.Parent then return end
        
        local camLook = cam.CFrame.LookVector
        local flatLook = Vector3.new(camLook.X, 0, camLook.Z).Unit
        
        if targetHrp and targetHrp.Parent then
            head.CFrame = CFrame.lookAt(targetHrp.Position + Vector3.new(0, 1.5, 1), targetHrp.Position + flatLook)
        else
            local moveDir = hum.MoveDirection
            if moveDir.Magnitude > 0 then
                moveDir = Vector3.new(moveDir.X, 0, moveDir.Z).Unit
                local newPos = head.Position + (moveDir * 28 * deltaTime)
                head.CFrame = CFrame.lookAt(newPos, newPos + flatLook)
            else
                head.CFrame = CFrame.lookAt(head.Position, head.Position + flatLook)
            end
        end
    end)

    task.delay(4, function()
        if CFloop then CFloop:Disconnect() CFloop = nil end
        
        isExecuting = false
        
        if head then head.Anchored = false end
        if hum then hum.PlatformStand = false end
        
        task.wait(0.1)
        
        if hrp then 
            hrp.CFrame = originalPos 
        end
    end)
end

local Dropdown = Tab:CreateDropdown({
    Name = "Choose Target",
    Options = getPlayers(),
    CurrentOption = "",
    MultipleOptions = false,
    Callback = function(Option)
        selectedTargetName = Option[1]
    end,
})

Tab:CreateButton({
    Name = "Update List",
    Callback = function()
        Dropdown:Refresh(getPlayers(), true)
    end,
})

Tab:CreateButton({
    Name = "Execute Kokusen",
    Callback = function()
        doBlackFlash()
    end,
})
