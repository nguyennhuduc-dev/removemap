local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

--------------------------------------------------
-- PHẦN 1: NHÂN VẬT (xám + xóa đồ avatar)
--------------------------------------------------
do
    local LocalPlayer = Players.LocalPlayer

    local ONLY_ME = false
    local REMOVE_FACE = true
    local GRAY = Color3.fromRGB(128, 128, 128)

    local KEEP_ACCESSORIES = {
        -- ["Black Cape"] = true,
    }

    local function isGameAccessory(acc)
        if KEEP_ACCESSORIES[acc.Name] then return true end
        return acc.AccessoryType == Enum.AccessoryType.Unknown
    end

    local function setGray(char)
        local bc = char:FindFirstChildOfClass("BodyColors")
        if not bc then
            bc = Instance.new("BodyColors")
            bc.Parent = char
        end
        bc.HeadColor3 = GRAY
        bc.TorsoColor3 = GRAY
        bc.LeftArmColor3 = GRAY
        bc.RightArmColor3 = GRAY
        bc.LeftLegColor3 = GRAY
        bc.RightLegColor3 = GRAY
    end

    local function processChar(obj)
        if obj:IsA("Tool") then return end

        if obj:IsA("Shirt") or obj:IsA("Pants") or obj:IsA("ShirtGraphic")
            or obj:IsA("CharacterMesh") then
            obj:Destroy()
        elseif obj:IsA("Accessory") then
            if not isGameAccessory(obj) then
                obj:Destroy()
            end
        elseif obj:IsA("BodyColors") then
            setGray(obj.Parent)
        elseif obj:IsA("BasePart") then
            obj.Color = GRAY
            obj.Material = Enum.Material.SmoothPlastic
        end
    end

    local function cleanCharacter(char)
        task.wait(0.5)

        setGray(char)
        for _, child in ipairs(char:GetChildren()) do
            pcall(processChar, child)
        end

        if REMOVE_FACE then
            local head = char:FindFirstChild("Head")
            if head then
                for _, d in ipairs(head:GetChildren()) do
                    if d:IsA("Decal") then d:Destroy() end
                end
            end
        end

        char.ChildAdded:Connect(function(child)
            task.wait()
            pcall(processChar, child)
        end)
    end

    local function setupPlayer(plr)
        if ONLY_ME and plr ~= LocalPlayer then return end
        if plr.Character then
            task.spawn(cleanCharacter, plr.Character)
        end
        plr.CharacterAdded:Connect(cleanCharacter)
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        setupPlayer(plr)
    end
    Players.PlayerAdded:Connect(setupPlayer)
end

--------------------------------------------------
-- PHẦN 2: XÓA MAP (giữ lại biển)
--------------------------------------------------
do
    local map = Workspace:WaitForChild("Map")

    -- true: xóa hẳn | false: chỉ ẩn (vẫn đứng được trên đảo)
    local DESTROY = false

    local function isWater(obj)
        return obj.Name:lower():find("water") ~= nil
    end

    local function hide(obj)
        if obj:IsA("BasePart") then
            obj.Transparency = 1
            obj.CastShadow = false
        elseif obj:IsA("Decal") or obj:IsA("Texture") then
            obj:Destroy()
        elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail")
            or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
            obj.Enabled = false
        end
    end

    local function processMap(obj)
        if isWater(obj) then return end
        if DESTROY then
            obj:Destroy()
        else
            hide(obj)
            for _, d in ipairs(obj:GetDescendants()) do
                pcall(hide, d)
            end
        end
    end

    for _, child in ipairs(map:GetChildren()) do
        pcall(processMap, child)
    end

    map.ChildAdded:Connect(function(child)
        task.wait()
        pcall(processMap, child)
    end)
end
