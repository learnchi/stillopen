-- プレイ停止中にStudioのコマンドバーで実行します。
local service = game:GetService("ServerScriptService")
local Maze = require(service.MazeLayout)
local Templates = require(service.UnitTemplates)
local templates, groups = Templates.Collect(workspace)
local function verify(layout)
	local columns, rows = layout.columns, layout.rows
	assert(#layout.cells == columns * rows)
	local counts = { Entrance = 0, ServiceExit = 0, Normal = 0 }
	for id, cell in layout.cells do
		counts[cell.role] += 1
		local count = 0
		for direction, delta in Maze.Directions do
			local x, z = cell.x + delta.x, cell.z + delta.z
			if x < 1 or x > columns or z < 1 or z > rows then
				assert(not cell.open[direction], "外周に開口があります")
			else
				local other = layout.cells[(z - 1) * columns + x]
				assert(cell.open[direction] == other.open[Maze.Opposite(direction)], "隣接面が不一致です")
			end
			if cell.open[direction] then count += 1 end
		end
		assert(count >= 1 and count <= 4)
		assert(cell.pattern == Maze.Pattern(cell.open))
		if cell.role ~= "Normal" then
			assert(count == 3 and not cell.open[cell.outside])
		end
		local key = cell.role == "Normal" and cell.pattern or cell.role
		for _, info in groups[cell.role][key] do
			local turns = Maze.Rotation(info.open, cell.open)
			local rotation = CFrame.Angles(0, -turns * math.pi / 2, 0)
			-- 回転行列で実際に開口方向を変換し、配列の回転と一致するか確認します。
			for direction, delta in Maze.Directions do
				local vector = rotation:VectorToWorldSpace(Vector3.new(delta.x, 0, delta.z))
				local actual = Maze.SunSide(vector)
				assert(info.open[direction] == cell.open[actual], "モデルの回転方向が逆です")
			end
		end
	end
	assert(counts.Entrance == 1 and counts.ServiceExit == 1)
	assert(layout.entrance ~= layout.serviceExit)
	local exit = layout.cells[layout.serviceExit]
	assert((layout.exitSide == 1 and exit.z == 1)
		or (layout.exitSide == 2 and exit.x == columns)
		or (layout.exitSide == 3 and exit.z == rows)
		or (layout.exitSide == 4 and exit.x == 1), "通用口が太陽側ではありません")
	local queue, seen, head = { layout.entrance }, { [layout.entrance] = true }, 1
	while head <= #queue do
		local cell = layout.cells[queue[head]]
		head += 1
		for direction, delta in Maze.Directions do
			if cell.open[direction] then
				local id = (cell.z + delta.z - 1) * columns + cell.x + delta.x
				if not seen[id] then seen[id] = true; table.insert(queue, id) end
			end
		end
	end
	assert(#queue == #layout.cells and seen[layout.serviceExit], "到達できないユニットがあります")
end

local cases = 0
for _, dimensions in { { 3, 3 }, { 10, 10 }, { 12, 7 }, { 20, 20 } } do
	for side = 1, 4 do
		for seed = 1, 50 do
			verify(Maze.Generate(dimensions[1], dimensions[2], side, seed))
			cases += 1
		end
	end
end
for side, direction in Maze.Directions do
	assert(Maze.SunSide(Vector3.new(direction.x, 0.1, direction.z)) == side)
end
local function signature(seed)
	local values = {}
	for _, cell in Maze.Generate(10, 10, 4, seed).cells do
		for direction = 1, 4 do table.insert(values, cell.open[direction] and "1" or "0") end
	end
	return table.concat(values)
end
assert(signature(1) == signature(1), "同じseedを再現できません")
assert(signature(1) ~= signature(2), "seedを変えても迷路が同じです")
assert(not pcall(Maze.Generate, 2, 10, 4, 1))
assert(not pcall(Maze.Generate, 10.5, 10, 4, 1))
print("MAZE_TEST_PASSED", cases, "layouts; connectivity, reciprocal openings, boundary, roles, model rotations, seeds")
