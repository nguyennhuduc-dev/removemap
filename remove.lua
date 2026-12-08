local Workspace = game:GetService("Workspace")
local map = Workspace:WaitForChild("Map")

-- true: xóa hẳn | false: chỉ ẩn (vẫn giữ va chạm, đứng được trên đảo)
local DESTROY = true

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

local function process(obj)
    if isWater(obj) then return end -- giữ lại biển
    if DESTROY then
        obj:Destroy()
    else
        hide(obj)
        for _, d in ipairs(obj:GetDescendants()) do
            pcall(hide, d)
        end
    end
end

-- Xử lý map hiện có
for _, child in ipairs(map:GetChildren()) do
    pcall(process, child)
end

-- Xử lý các phần map được load thêm khi di chuyển giữa các đảo
map.ChildAdded:Connect(function(child)
    task.wait()
    pcall(process, child)
end)
