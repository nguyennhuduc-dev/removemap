local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

--------------------------------------------------
-- PHẦN 1: NHÂN VẬT (xám + xóa đồ avatar)
--------------------------------------------------
do
    local LocalPlayer = Players.LocalPlayer

    local ONLY_ME = false
    local REMOVE_FACE = true
    local INTERVAL = 0.5
    local GRAY = Color3.fromRGB(128, 128, 128)

    local KEEP_ACCESSORIES = {
        -- ["Black Cape"] = true,
    }

    local function isGameAccessory(acc)
        if KEEP_ACCESSORIES[acc.Name] then return true end
        return acc.AccessoryType == Enum.AccessoryType.Unknown
    end

    local function grayChar(char)
        -- BodyColors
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

        for _, child in ipairs(char:GetChildren()) do
            if child:IsA("Tool") then
                -- giữ nguyên vũ khí, trái ác quỷ
            elseif child:IsA("Shirt") or child:IsA("Pants")
                or child:IsA("ShirtGraphic") or child:IsA("CharacterMesh") then
                child:Destroy()
            elseif child:IsA("Accessory") then
                if not isGameAccessory(child) then
                    child:Destroy()
                end
            elseif child:IsA("BasePart") then
                if child.Color ~= GRAY then child.Color = GRAY end
                if child.Material ~= Enum.Material.SmoothPlastic then
                    child.Material = Enum.Material.SmoothPlastic
                end
                if child:IsA("MeshPart") and child.TextureID ~= "" then
                    child.TextureID = ""
                end
                for _, d in ipairs(child:GetChildren()) do
                    if d:IsA("SurfaceAppearance") or d:IsA("Texture") then
                        d:Destroy()
                    elseif REMOVE_FACE and child.Name == "Head" and d:IsA("Decal") then
                        d:Destroy()
                    end
                end
            end
        end
    end

    local function watch(char)
        task.wait(0.5)
        while char and char.Parent do
            local ok, err = pcall(grayChar, char)
            if not ok then warn("[Gray] " .. tostring(err)) end
            task.wait(INTERVAL)
        end
    end

    local function setupPlayer(plr)
        if ONLY_ME and plr ~= LocalPlayer then return end
        if plr.Character then
            task.spawn(watch, plr.Character)
        end
        plr.CharacterAdded:Connect(function(char)
            task.spawn(watch, char)
        end)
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
