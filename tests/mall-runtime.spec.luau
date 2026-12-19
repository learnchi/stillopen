-- プレイ開始後、移動する前にStudioのクライアント側コマンドバーで実行します。
local mall = workspace:WaitForChild("Mall")
local origin = mall:GetAttribute("Origin")
local columns, rows = mall:GetAttribute("Columns"), mall:GetAttribute("Rows")
local width, depth = mall:GetAttribute("CellWidth"), mall:GetAttribute("CellDepth")
local directions = {
	{ 0, -1, "North" }, { 1, 0, "East" }, { 0, 1, "South" }, { -1, 0, "West" },
}
local cells, entrance, serviceExit = {}, nil, nil
local counts = {}
local wallNames = { "Wall_Front", "Wall_Right", "Wall_Back", "Wall_Left" }
assert(#mall:GetChildren() == columns * rows)
for _, model in mall:GetChildren() do
	local x, z = model:GetAttribute("Column"), model:GetAttribute("Row")
	local id = (z - 1) * columns + x
	assert(not cells[id], "同じマスにモデルが重複しています")
	local floor = model.Floor
	local actualCenter = origin:PointToObjectSpace(floor.Position)
	local expected = Vector3.new((x - (columns + 1) / 2) * width, 0, (z - (rows + 1) / 2) * depth)
	assert((actualCenter - expected).Magnitude < 0.01, "床の配置がずれています")
	local open = { true, true, true, true }
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			if part.Name == "Model_Gent_Vent_Fan_1" and part.Parent.Name == "wallFan" then
				local joint = part:FindFirstChild("Joint")
				assert(joint and joint:IsA("Motor6D") and joint.Enabled and joint:GetAttribute("WallFanRotor"))
				assert(joint.Part0 == part.Parent.HumanoidRootPart and joint.Part0.Anchored and joint.Part1 == part)
				assert(not part.Anchored and not part.CanCollide and not part.CanTouch)
			else
				assert(part.Anchored)
			end
			if part.Name:lower() == "wall" or table.find(wallNames, part.Name) then
				local v = floor.CFrame:PointToObjectSpace(part.Position)
				local localSide = math.abs(v.X / floor.Size.X) > math.abs(v.Z / floor.Size.Z)
					and (v.X > 0 and 2 or 4) or (v.Z > 0 and 3 or 1)
				assert(part.Name:lower() == "wall" or part.Name == wallNames[localSide], part:GetFullName())
				local offset = origin:VectorToObjectSpace(part.Position - floor.Position)
				local side = math.abs(offset.X) > math.abs(offset.Z)
					and (offset.X > 0 and 2 or 4) or (offset.Z > 0 and 3 or 1)
				open[side] = false
			end
		end
	end
	for side, direction in directions do
		assert(open[side] == model:GetAttribute("Open" .. direction[3]), "Wallの実配置と接続属性が違います")
	end
	local role = model:GetAttribute("Role")
	if role == "Entrance" then assert(not entrance); entrance = id end
	if role == "ServiceExit" then assert(not serviceExit); serviceExit = id end
	local pattern = model:GetAttribute("Pattern")
	counts[pattern] = (counts[pattern] or 0) + 1
	cells[id] = { model = model, x = x, z = z, open = open }
end
assert(entrance and serviceExit)
local queue, seen, head = { entrance }, { [entrance] = true }, 1
while head <= #queue do
	local cell = cells[queue[head]]
	head += 1
	for side, delta in directions do
		local x, z = cell.x + delta[1], cell.z + delta[2]
		if x < 1 or x > columns or z < 1 or z > rows then
			assert(not cell.open[side])
		else
			local id = (z - 1) * columns + x
			assert(cell.open[side] == cells[id].open[(side + 1) % 4 + 1])
			if cell.open[side] and not seen[id] then
				seen[id] = true
				table.insert(queue, id)
			end
		end
	end
end
assert(#queue == columns * rows and seen[serviceExit])
local sun = origin:VectorToObjectSpace(game:GetService("Lighting"):GetSunDirection())
local best, score = 1, -math.huge
for side, direction in directions do
	local dot = sun.X * direction[1] + sun.Z * direction[2]
	if dot > score then best, score = side, dot end
end
assert(cells[serviceExit].model:GetAttribute("Outside") == directions[best][3])
local exitCell = cells[serviceExit]
assert((best == 1 and exitCell.z == 1) or (best == 2 and exitCell.x == columns)
	or (best == 3 and exitCell.z == rows) or (best == 4 and exitCell.x == 1))
local player = game:GetService("Players").LocalPlayer
local character = player.Character
local root = character and character:FindFirstChild("HumanoidRootPart")
assert(root, "プレーヤーの出現後に実行してください")
local start = cells[entrance].model.Floor
local offset = start.CFrame:PointToObjectSpace(root.Position)
assert(math.abs(offset.X) < width / 2 and math.abs(offset.Z) < depth / 2)
for _, direction in directions do
	if direction[3] == cells[entrance].model:GetAttribute("Outside") then
		local outward = origin:VectorToWorldSpace(Vector3.new(direction[1], 0, direction[2]))
		assert(root.CFrame.LookVector:Dot(outward) > 0.99, "開始時の向きが外側ではありません")
	end
end
for pattern, count in counts do print("MAZE_PATTERN", pattern, count) end
print("MALL_RUNTIME_PASSED", #queue, "reachable models; real walls, placement, sun-side exit, spawn; seed", mall:GetAttribute("Seed"))
