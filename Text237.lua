-- ===== SERVICES =====
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ===== TOGGLE =====
if _G.AUTO_CAM_CONN then
    _G.AUTO_CAM_CONN:Disconnect()
    _G.AUTO_CAM_CONN = nil
    return
end

-- ===== CONFIG =====
local SMOOTHNESS = 0.2  -- 0 = instantáneo, 1 = muy lento

-- ===== FUNCIONES =====
local function getClosestTarget()
    local closest = nil
    local shortestDistance = math.huge
    local cameraPos = Camera.CFrame.Position

    -- Buscar jugadores vivos, ignorando al LocalPlayer
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local humanoid = plr.Character:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Health > 0 then
                local dist = (plr.Character.HumanoidRootPart.Position - cameraPos).Magnitude
                if dist < shortestDistance then
                    shortestDistance = dist
                    closest = plr.Character.HumanoidRootPart
                end
            end
        end
    end

    -- Buscar NPCs vivos en todo Workspace
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChild("Humanoid") and obj:FindFirstChild("HumanoidRootPart") then
            if obj ~= LocalPlayer.Character then
                local humanoid = obj.Humanoid
                if humanoid.Health > 0 then
                    local root = obj.HumanoidRootPart
                    local dist = (root.Position - cameraPos).Magnitude
                    if dist < shortestDistance then
                        shortestDistance = dist
                        closest = root
                    end
                end
            end
        end
    end

    return closest
end

-- ===== LOOP PRINCIPAL =====
_G.AUTO_CAM_CONN = RunService.RenderStepped:Connect(function()
    local target = getClosestTarget()
    if target then
        local camPos = Camera.CFrame.Position
        local desiredCFrame = CFrame.new(camPos, target.Position)
        Camera.CFrame = Camera.CFrame:Lerp(desiredCFrame, SMOOTHNESS)
    end
end)
