
local Workspace = game:GetService("Workspace")

local function IsCharacterOrNPC(object)
    local current = object

    while current and current ~= Workspace do
        if current:IsA("Model")
            and current:FindFirstChildOfClass("Humanoid") then
            return true
        end

        current = current.Parent
    end

    return false
end

local EffectClasses = {
    ParticleEmitter = true,
    Trail = true,
    Beam = true,
    Fire = true,
    Smoke = true,
    Sparkles = true,
    Highlight = true,
    PointLight = true,
    SpotLight = true,
    SurfaceLight = true,
    Explosion = true,
    BloomEffect = true,
    BlurEffect = true,
    ColorCorrectionEffect = true,
    DepthOfFieldEffect = true,
    SunRaysEffect = true,
}

local function RemoveEffect(object)
    if IsCharacterOrNPC(object) then
        return
    end

    if EffectClasses[object.ClassName] then
        if object:IsA("PostEffect") then
            object.Enabled = false
        elseif object:IsA("Explosion") then
            object.Visible = false
        else
            object.Enabled = false
        end
    end
end

local function RemoveMap(object)
    if IsCharacterOrNPC(object) then
        return
    end

    if object:IsA("BasePart") then
        object.LocalTransparencyModifier = 1
    end

    RemoveEffect(object)
end

for _, object in ipairs(Workspace:GetDescendants()) do
    RemoveMap(object)
end

Workspace.DescendantAdded:Connect(function(object)
    task.defer(RemoveMap, object)
end)

print("FULL REMOVE MAP + EFFECTS: ON")
