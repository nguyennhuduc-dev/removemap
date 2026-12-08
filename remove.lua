
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local function IsCharacterOrNPC(part)
    local current = part.Parent

    while current and current ~= Workspace do
        if current:IsA("Model") and current:FindFirstChildOfClass("Humanoid") then
            return true
        end

        current = current.Parent
    end

    return false
end

local function RemoveMap(instance)
    if instance:IsA("BasePart") then
        if not IsCharacterOrNPC(instance) then
            instance.LocalTransparencyModifier = 1
        end
    end
end

-- Xử lý bản đồ hiện tại
for _, object in ipairs(Workspace:GetDescendants()) do
    RemoveMap(object)
end

-- Xử lý các vật thể mới xuất hiện
Workspace.DescendantAdded:Connect(function(object)
    task.wait(0.1)
    RemoveMap(object)
end)

print("Remove Map: ON")
