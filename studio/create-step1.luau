-- Studioの編集モードで実行します。手作業で作ったUnitを原型として使います。
assert(not game:GetService("RunService"):IsRunning(), "プレイを停止してから実行してください")

local unit = workspace:FindFirstChild("Unit_Cross")
assert(unit and unit:IsA("Model"), "Workspaceに原型となるUnit_Crossモデルが必要です")
local floor = unit:FindFirstChild("Floor")
assert(floor and floor:IsA("BasePart"), "Unit内にFloorが必要です")

local pillars = {}
for _, child in unit:GetChildren() do
	if child.Name == "Pillar" and child:IsA("BasePart") then
		table.insert(pillars, child)
	end
end
assert(#pillars == 4, "Unit内に四隅のPillarが4個必要です")
local spawn = workspace:FindFirstChild("SpawnLocation")
assert(spawn and spawn:IsA("SpawnLocation"), "WorkspaceにSpawnLocationが必要です")

-- 床と柱の寸法・配置・見た目、モデルの基準点はStudioでの編集を維持します。
floor.Anchored = true
for _, pillar in pillars do
	pillar.Anchored = true
end

-- 開始地点は原型の外に置き、床の上面中央に合わせます。
spawn.CFrame = floor.CFrame * CFrame.new(0, floor.Size.Y / 2 + spawn.Size.Y / 2, 0)
spawn.Anchored = true
spawn.CanCollide = false
spawn.Transparency = 1
spawn.Neutral = true
spawn.Enabled = true
spawn.Duration = 0
for _, decoration in spawn:GetChildren() do
	if decoration:IsA("Decal") or decoration:IsA("Texture") then
		decoration.Transparency = 1
	end
end

print("Step 1: Unit", floor.Size, "anchored pillars", #pillars)
