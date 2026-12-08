-- Studioで作ったモデルの属性とWallから、接続情報を読み取ります。
local MazeLayout = require(script.Parent.MazeLayout)
local UnitTemplates = {}

function UnitTemplates.Read(model)
	local floor = model:FindFirstChild("Floor")
	assert(floor and floor:IsA("BasePart"), model.Name .. ": Floorが必要です")
	local open = { true, true, true, true }
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Name:lower() == "wall" then
			local position = floor.CFrame:PointToObjectSpace(part.Position)
			local x, z = position.X / (floor.Size.X / 2), position.Z / (floor.Size.Z / 2)
			assert(math.max(math.abs(x), math.abs(z)) > 0.8, model.Name .. ": Wallは床の端に置いてください")
			local direction
			if math.abs(x) > math.abs(z) then direction = x > 0 and 2 or 4
			else direction = z > 0 and 3 or 1 end
			open[direction] = false
		end
	end
	local pattern = model:GetAttribute("Pattern")
	local role = model:GetAttribute("Role")
	assert(pattern == MazeLayout.Pattern(open), model.Name .. ": Pattern属性とWallの配置が一致しません")
	assert(role == "Normal" or role == "Entrance" or role == "ServiceExit", model.Name .. ": Role属性が不正です")
	if role ~= "Normal" then assert(pattern == "TJunction", model.Name .. ": 特別ユニットは三叉路にしてください") end
	return { model = model, floor = floor, open = open, pattern = pattern, role = role,
		floorToPivot = floor.CFrame:ToObjectSpace(model:GetPivot()) }
end

function UnitTemplates.Collect(container)
	local templates, groups = {}, { Normal = {}, Entrance = {}, ServiceExit = {} }
	for _, model in container:GetChildren() do
		if model:IsA("Model") and model:GetAttribute("Pattern") then
			local info = UnitTemplates.Read(model)
			table.insert(templates, info)
			local key = info.role == "Normal" and info.pattern or info.role
			groups[info.role][key] = groups[info.role][key] or {}
			table.insert(groups[info.role][key], info)
		end
	end
	for _, pattern in { "Cross", "Straight", "Corner", "TJunction", "DeadEnd" } do
		assert(groups.Normal[pattern], pattern .. "の通常ユニットが必要です")
	end
	assert(groups.Entrance.Entrance and groups.ServiceExit.ServiceExit, "エントランスと通用口が必要です")
	table.sort(templates, function(a, b) return a.model.Name < b.model.Name end)
	return templates, groups
end

return UnitTemplates
