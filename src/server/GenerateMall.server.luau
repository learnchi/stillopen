-- ServerScriptServiceのGenerateMallに配置します。
local COLUMNS = 10
local ROWS = 10

local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local Lighting = game:GetService("Lighting")
local MazeLayout = require(script.Parent.MazeLayout)
local UnitTemplates = require(script.Parent.UnitTemplates)
local UnitLighting = require(script.Parent.UnitLighting)
local MallBlackout = require(script.Parent.MallBlackout)
local Announcements = require(script.Parent.Announcements)
local ServiceExitDoor = require(script.Parent.ServiceExitDoor)
local MallEscape = require(script.Parent.MallEscape)
local controllers = {}
local exitDoor
local exitUnit

local templates, groups = UnitTemplates.Collect(workspace)
-- 使用されない原型も含め、複製や退避を始める前に構成を検証します。
for _, info in templates do
	UnitLighting.Inspect(info.model)
	if info.model:GetAttribute("Role") == "ServiceExit" then MallEscape.Inspect(info.model) end
end
local floor = groups.Entrance.Entrance[1].floor
local spawn = workspace:FindFirstChild("SpawnLocation")
assert(spawn and spawn:IsA("SpawnLocation"), "WorkspaceにSpawnLocationが必要です")
assert(not workspace:FindFirstChild("Mall"), "Mallが既に存在します")

-- 原型の床を基準に並べるため、柱の高さやモデルの基準点に依存しません。
local origin = floor.CFrame
local cellWidth = floor.Size.X
local cellDepth = floor.Size.Z
assert(math.abs(cellWidth - cellDepth) < 0.001, "回転配置する床は正方形にしてください")
for _, info in templates do
	assert((info.floor.Size - floor.Size).Magnitude < 0.001, "全原型の床寸法をそろえてください")
end
local seed = Random.new():NextInteger(1, 2147483646)
local random = Random.new(seed)
local exitSide = MazeLayout.SunSide(origin:VectorToObjectSpace(Lighting:GetSunDirection()))
local layout = MazeLayout.Generate(COLUMNS, ROWS, exitSide, seed)
local startFloorFrame

local mall = Instance.new("Folder")
mall.Name = "Mall"
mall:SetAttribute("Columns", COLUMNS)
mall:SetAttribute("Rows", ROWS)
mall:SetAttribute("CellWidth", cellWidth)
mall:SetAttribute("CellDepth", cellDepth)
mall:SetAttribute("Seed", seed)
mall:SetAttribute("ExitSide", MazeLayout.Directions[exitSide].name)
mall:SetAttribute("Origin", origin)

for _, cell in layout.cells do
		local column, row = cell.x, cell.z
		local key = cell.role == "Normal" and cell.pattern or cell.role
		local candidates = groups[cell.role][key]
		local info = candidates[random:NextInteger(1, #candidates)]
		local turns = MazeLayout.Rotation(info.open, cell.open)
		local unit = info.model:Clone()
		unit.Name = string.format("%s_%02d_%02d", info.model.Name, column, row)
		unit:SetAttribute("Column", column)
		unit:SetAttribute("Row", row)
		unit:SetAttribute("QuarterTurns", turns)
		for direction, delta in MazeLayout.Directions do
			unit:SetAttribute("Open" .. delta.name, cell.open[direction])
		end
		if cell.outside then unit:SetAttribute("Outside", MazeLayout.Directions[cell.outside].name) end
		local floorFrame = origin * CFrame.new(
			(column - (COLUMNS + 1) / 2) * cellWidth,
			0,
			(row - (ROWS + 1) / 2) * cellDepth
		)
		local rotatedFloor = floorFrame * CFrame.Angles(0, -turns * math.pi / 2, 0)
		unit:PivotTo(rotatedFloor * info.floorToPivot)
		for _, part in unit:GetDescendants() do
			if part:IsA("BasePart") then
				part.Anchored = true
			end
		end
		if cell.role == "Entrance" then
			startFloorFrame = floorFrame * CFrame.Angles(0, -(cell.outside - 1) * math.pi / 2, 0)
			unit:SetAttribute("IsStart", true)
		end
		controllers[unit] = UnitLighting.Initialize(unit)
		if cell.role == "ServiceExit" then
			exitDoor = ServiceExitDoor.Initialize(unit)
			exitUnit = unit
		end
		unit.Parent = mall
end

-- 編集用に並べた全パターンをプレイ中だけ退避し、生成した床との重複を防ぎます。
for _, info in templates do
	info.model.Parent = ServerStorage
end
mall.Parent = workspace
MallEscape.Initialize(exitUnit)
MallBlackout.Initialize(mall, controllers, function()
	local announcement = Announcements.Broadcast("AllLightsOff")
	exitDoor.Open(announcement.startsAt)
end)

-- エントランスの閉じた外側の面を向いて開始します。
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
	local player = Players:GetPlayerFromCharacter(character)
	if player and player:GetAttribute("EscapeCompleted") then return end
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

print(string.format("Maze generated: %d x %d = %d units; seed=%d; exit=%s",
	COLUMNS, ROWS, #layout.cells, seed, MazeLayout.Directions[exitSide].name))
