-- ServerScriptServiceのGenerateMallに配置します。
local COLUMNS = 10
local ROWS = 10

local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")

assert(COLUMNS >= 1 and COLUMNS % 1 == 0, "COLUMNSは1以上の整数にしてください")
assert(ROWS >= 1 and ROWS % 1 == 0, "ROWSは1以上の整数にしてください")

local template = workspace:FindFirstChild("Unit_Cross")
assert(template and template:IsA("Model"), "Workspaceに原型のUnit_Crossモデルが必要です")
local floor = template:FindFirstChild("Floor")
assert(floor and floor:IsA("BasePart"), "Unit内にFloorが必要です")
local spawn = workspace:FindFirstChild("SpawnLocation")
assert(spawn and spawn:IsA("SpawnLocation"), "WorkspaceにSpawnLocationが必要です")
assert(not workspace:FindFirstChild("Mall"), "Mallが既に存在します")

-- 原型の床を基準に並べるため、柱の高さやモデルの基準点に依存しません。
local origin = floor.CFrame
local floorToPivot = floor.CFrame:ToObjectSpace(template:GetPivot())
local cellWidth = floor.Size.X
local cellDepth = floor.Size.Z
local startColumn = math.ceil(COLUMNS / 2)
local startFloorFrame

local mall = Instance.new("Folder")
mall.Name = "Mall"
mall:SetAttribute("Columns", COLUMNS)
mall:SetAttribute("Rows", ROWS)
mall:SetAttribute("CellWidth", cellWidth)
mall:SetAttribute("CellDepth", cellDepth)

for row = 1, ROWS do
	for column = 1, COLUMNS do
		local unit = template:Clone()
		unit.Name = string.format("Unit_%02d_%02d", column, row)
		unit:SetAttribute("Column", column)
		unit:SetAttribute("Row", row)
		local floorFrame = origin * CFrame.new(
			(column - (COLUMNS + 1) / 2) * cellWidth,
			0,
			(row - (ROWS + 1) / 2) * cellDepth
		)
		unit:PivotTo(floorFrame * floorToPivot)
		for _, part in unit:GetDescendants() do
			if part:IsA("BasePart") then
				part.Anchored = true
			end
		end
		if row == 1 and column == startColumn then
			startFloorFrame = floorFrame
			unit:SetAttribute("IsStart", true)
		end
		unit.Parent = mall
	end
end

-- 編集用に並べた全パターンをプレイ中だけ退避し、生成した床との重複を防ぎます。
for _, model in workspace:GetChildren() do
	if model:IsA("Model") and model.Name:match("^Unit_") and model:GetAttribute("Pattern") then
		model.Parent = ServerStorage
	end
end
mall.Parent = workspace

-- 最前列の中央寄りのユニットから、隣のユニットがない-Z方向を向いて開始します。
local startSurface = startFloorFrame * CFrame.new(0, floor.Size.Y / 2, 0)
spawn.CFrame = startSurface * CFrame.new(0, spawn.Size.Y / 2, 0)
spawn.Anchored = true
spawn.CanCollide = false
spawn.Transparency = 1
spawn.Neutral = true
spawn.Enabled = true
spawn.Duration = 0

local function placeCharacter(character)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not root or not humanoid or not character.Parent then
		return
	end
	-- R6とR15の足元を床より少し上にそろえ、再出現時も外向きにします。
	local leg = character:FindFirstChild("Left Leg")
	local height = humanoid.HipHeight + root.Size.Y / 2
	if humanoid.RigType == Enum.HumanoidRigType.R6 and leg then
		height += leg.Size.Y
	end
	local rootToPivot = root.CFrame:ToObjectSpace(character:GetPivot())
	character:PivotTo(startSurface * CFrame.new(0, height + 0.5, 0) * rootToPivot)
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
end

local function setupPlayer(player)
	player.RespawnLocation = spawn
	player.CharacterAdded:Connect(placeCharacter)
	if player.Character then
		task.spawn(placeCharacter, player.Character)
	end
end

Players.PlayerAdded:Connect(setupPlayer)
for _, player in Players:GetPlayers() do
	setupPlayer(player)
end

print(string.format("Mall generated: %d x %d = %d units", COLUMNS, ROWS, COLUMNS * ROWS))
