-- ServerScriptServiceのModuleScript「MazeLayout」。方向は前・右・後・左です。
local MazeLayout = {}
MazeLayout.Directions = {
	{ x = 0, z = -1, name = "North" },
	{ x = 1, z = 0, name = "East" },
	{ x = 0, z = 1, name = "South" },
	{ x = -1, z = 0, name = "West" },
}

function MazeLayout.Opposite(direction)
	return (direction + 1) % 4 + 1
end

function MazeLayout.Pattern(open)
	local count = 0
	for direction = 1, 4 do
		if open[direction] then count += 1 end
	end
	if count == 4 then return "Cross" end
	if count == 3 then return "TJunction" end
	if count == 1 then return "DeadEnd" end
	assert(count == 2, "接続数は1〜4にしてください")
	return ((open[1] and open[3]) or (open[2] and open[4])) and "Straight" or "Corner"
end

function MazeLayout.SunSide(localSun)
	local best, score = 1, -math.huge
	for index, direction in MazeLayout.Directions do
		local dot = direction.x * localSun.X + direction.z * localSun.Z
		if dot > score then best, score = index, dot end
	end
	return best
end

function MazeLayout.Rotation(sourceOpen, targetOpen)
	for turns = 0, 3 do
		local matches = true
		for direction = 1, 4 do
			if sourceOpen[direction] ~= targetOpen[(direction - 1 + turns) % 4 + 1] then
				matches = false
				break
			end
		end
		if matches then return turns end
	end
	error("原型のWall配置と必要な接続方向が一致しません")
end

function MazeLayout.Generate(columns, rows, exitSide, seed)
	assert(columns >= 3 and columns % 1 == 0 and rows >= 3 and rows % 1 == 0,
		"三叉路の入口・通用口を配置するため、縦横は3以上の整数にしてください")
	assert(exitSide >= 1 and exitSide <= 4 and exitSide % 1 == 0)
	local random = Random.new(seed)
	local cells, parents = {}, {}
	local function index(x, z) return (z - 1) * columns + x end
	for z = 1, rows do
		for x = 1, columns do
			local id = index(x, z)
			cells[id] = { x = x, z = z, open = { false, false, false, false }, role = "Normal" }
			parents[id] = id
		end
	end
	local function root(id)
		while parents[id] ~= id do
			parents[id] = parents[parents[id]]
			id = parents[id]
		end
		return id
	end
	local function neighbor(id, direction)
		local cell, delta = cells[id], MazeLayout.Directions[direction]
		local x, z = cell.x + delta.x, cell.z + delta.z
		if x < 1 or x > columns or z < 1 or z > rows then return nil end
		return index(x, z)
	end
	local function connect(a, b, direction)
		cells[a].open[direction] = true
		cells[b].open[MazeLayout.Opposite(direction)] = true
		parents[root(a)] = root(b)
	end
	local function boundaryCell(side)
		if side == 1 then return index(random:NextInteger(2, columns - 1), 1) end
		if side == 2 then return index(columns, random:NextInteger(2, rows - 1)) end
		if side == 3 then return index(random:NextInteger(2, columns - 1), rows) end
		return index(1, random:NextInteger(2, rows - 1))
	end
	-- 角は内部の隣接面が2つしかないため、三叉路の特別ユニットには使いません。
	local entranceSide = exitSide == 1 and 3 or 1
	local entrance = boundaryCell(entranceSide)
	local serviceExit = boundaryCell(exitSide)
	cells[entrance].role = "Entrance"
	cells[entrance].outside = entranceSide
	cells[serviceExit].role = "ServiceExit"
	cells[serviceExit].outside = exitSide
	for _, id in { entrance, serviceExit } do
		for direction = 1, 4 do
			local other = neighbor(id, direction)
			if other then connect(id, other, direction) end
		end
	end

	-- 辺を無作為な順番でつなぎ、全セルが同じ連結成分になるまで通路を作ります。
	local edges = {}
	for id = 1, #cells do
		for _, direction in { 2, 3 } do
			local other = neighbor(id, direction)
			if other then table.insert(edges, { id, other, direction }) end
		end
	end
	for i = #edges, 2, -1 do
		local j = random:NextInteger(1, i)
		edges[i], edges[j] = edges[j], edges[i]
	end
	for _, edge in edges do
		if root(edge[1]) ~= root(edge[2]) then connect(edge[1], edge[2], edge[3]) end
	end
	for _, cell in cells do cell.pattern = MazeLayout.Pattern(cell.open) end
	return { cells = cells, columns = columns, rows = rows, entrance = entrance,
		serviceExit = serviceExit, exitSide = exitSide, seed = seed }
end

return MazeLayout
