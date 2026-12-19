-- Studioで作ったモデルの属性とWallから、接続情報を読み取ります。
local MazeLayout = require(script.Parent.MazeLayout)
local UnitTemplates = {}
local wallDirections = { Wall_Front = 1, Wall_Right = 2, Wall_Back = 3, Wall_Left = 4 }

function UnitTemplates.IsWall(part)
	return part:IsA("BasePart") and (wallDirections[part.Name] ~= nil or part.Name:lower() == "wall")
end

local function attribute(object, name, default)
	local value = object:GetAttribute(name)
	if value == nil then return default end
	assert(type(value) == type(default), object:GetFullName() .. ": " .. name .. "の型が違います")
	return value
end

local function usageLimit(model)
	local value = attribute(model, "MaxUses", 99)
	assert(value % 1 == 0 and value >= 0 and value <= 99, model.Name .. ": MaxUsesは0〜99の整数です")
	return value
end

function UnitTemplates.Read(model)
	local weight = attribute(model, "Weight", 100)
	local spacing = attribute(model, "MinSpacing", 0)
	assert(weight > 0 and weight < math.huge, model.Name .. ": Weightは正の数です。除外する場合はMaxUsesを0にしてください")
	assert(spacing >= 0 and spacing % 1 == 0, model.Name .. ": MinSpacingは0以上の整数です")
	local floor = model:FindFirstChild("Floor")
	assert(floor and floor:IsA("BasePart"), model.Name .. ": Floorが必要です")
	local open = { true, true, true, true }
	local exterior = {}
	for _, part in model:GetDescendants() do
		if UnitTemplates.IsWall(part) then
			local position = floor.CFrame:PointToObjectSpace(part.Position)
			local x, z = position.X / (floor.Size.X / 2), position.Z / (floor.Size.Z / 2)
			assert(math.max(math.abs(x), math.abs(z)) > 0.8, model.Name .. ": Wallは床の端に置いてください")
			local side = math.abs(x) > math.abs(z) and (x > 0 and 2 or 4) or (z > 0 and 3 or 1)
			-- 旧名のWallだけは位置から方向を決める。
			local direction = wallDirections[part.Name] or side
			assert(direction == side, part:GetFullName() .. ": 壁の名前とFloorから見た位置が一致しません")
			open[direction] = false
			if attribute(part, "ExteriorOnly", false) then
				assert(not exterior[MazeLayout.Opposite(direction)], model.Name .. ": 向かい合う壁を両方とも外周に指定できません")
				exterior[direction] = true
			end
		end
	end
	local pattern = model:GetAttribute("Pattern")
	local role = model:GetAttribute("Role")
	assert(pattern == MazeLayout.Pattern(open), model.Name .. ": Pattern属性とWallの配置が一致しません")
	assert(role == "Normal" or role == "Entrance" or role == "ServiceExit", model.Name .. ": Role属性が不正です")
	if role ~= "Normal" then assert(pattern == "TJunction", model.Name .. ": 特別ユニットは三叉路にしてください") end
	return { model = model, floor = floor, open = open, pattern = pattern, role = role,
		maxUses = usageLimit(model), weight = weight, group = attribute(model, "Group", ""),
		minSpacing = spacing, exterior = exterior,
		floorToPivot = floor.CFrame:ToObjectSpace(model:GetPivot()) }
end

function UnitTemplates.Collect(container)
	local templates, groups = {}, { Normal = {}, Entrance = {}, ServiceExit = {} }
	local originals = {}
	for _, model in container:GetChildren() do
		if model:IsA("Model") and model:GetAttribute("Pattern") then
			table.insert(originals, model)
			if usageLimit(model) == 0 then continue end
			local info = UnitTemplates.Read(model)
			table.insert(templates, info)
			local key = info.role == "Normal" and info.pattern or info.role
			groups[info.role][key] = groups[info.role][key] or {}
			table.insert(groups[info.role][key], info)
		end
	end
	for _, pattern in { "Cross", "Straight", "Corner", "TJunction", "DeadEnd" } do
		assert(groups.Normal[pattern], pattern .. "の通常ユニットが必要です。MaxUsesを確認してください")
	end
	assert(groups.Entrance.Entrance and groups.ServiceExit.ServiceExit, "エントランスと通用口が必要です")
	table.sort(templates, function(a, b) return a.model.Name < b.model.Name end)
	return templates, groups, originals
end

local function rotation(info, cell, layout)
	-- 直進は同じ開口でも180度回すと外壁が反対側になります。
	for turns = 0, 3 do
		local matches = true
		for direction = 1, 4 do
			local side = (direction - 1 + turns) % 4 + 1
			if info.open[direction] ~= cell.open[side] then
				matches = false
				break
			end
			if info.exterior[direction] then
				local delta = MazeLayout.Directions[side]
				local x, z = cell.x + delta.x, cell.z + delta.z
				if x >= 1 and x <= layout.columns and z >= 1 and z <= layout.rows then
					matches = false
					break
				end
			end
		end
		if matches then return turns end
	end
	return nil
end

local function fits(info, cell, used, nearby)
	if info.maxUses ~= 99 and (used[info] or 0) >= info.maxUses then return false end
	if info.group == "" and info.minSpacing == 0 then return true end
	for _, other in nearby do
		local distance = math.abs(cell.x - other.cell.x) + math.abs(cell.z - other.cell.z)
		if distance <= math.max(info.minSpacing, other.info.minSpacing) then return false end
	end
	return true
end

local function takeWeighted(options, random)
	local total = 0
	for _, option in options do total += option.info.weight end
	local ticket = random:NextNumber() * total
	for i, option in options do
		ticket -= option.info.weight
		if ticket < 0 or i == #options then return table.remove(options, i) end
	end
end

-- 複製前に全マスの原型と回転を確定します。使用回数は原型ごと、間隔は同じGroup内で共有します。
function UnitTemplates.Plan(layout, groups, random)
	local slots, placed, used, plan = {}, {}, {}, {}
	for id, cell in layout.cells do
		local key = cell.role == "Normal" and cell.pattern or cell.role
		local options = {}
		for _, info in groups[cell.role][key] do
			local turns = rotation(info, cell, layout)
			if turns == nil then continue end
			local group = info.group ~= "" and info.group or info
			placed[group] = placed[group] or {}
			table.insert(options, { info = info, turns = turns, cell = cell, group = group })
		end
		assert(#options > 0, string.format("%s (%d,%d) に置ける原型がありません。ExteriorOnlyを確認してください", key, cell.x, cell.z))
		table.insert(slots, { id = id, options = options, order = random:NextNumber() })
	end
	-- 選択肢の少ない場所から決め、同数ならランダムにして配置の偏りを避けます。
	table.sort(slots, function(a, b)
		if #a.options == #b.options then return a.order < b.order end
		return #a.options < #b.options
	end)
	local index, retries = 1, 0
	while index <= #slots do
		local slot = slots[index]
		if not slot.remaining then
			slot.remaining = {}
			for _, option in slot.options do
				if fits(option.info, option.cell, used, placed[option.group]) then
					table.insert(slot.remaining, option)
				end
			end
		end
		if #slot.remaining > 0 then
			local choice = takeWeighted(slot.remaining, random)
			plan[slot.id] = choice
			used[choice.info] = (used[choice.info] or 0) + 1
			table.insert(placed[choice.group], choice)
			index += 1
		else
			-- 制約が厳しすぎる場合も探索を打ち切り、Studioが固まるのを防ぎます。
			retries += 1
			if index == 1 or retries > 5000 then
				local cell = layout.cells[slot.id]
				error(string.format("配置を完了できませんでした。%s (%d,%d) 付近のMaxUses、Group、MinSpacing、ExteriorOnlyを確認してください",
					cell.pattern, cell.x, cell.z))
			end
			slot.remaining = nil
			index -= 1
			local previous = plan[slots[index].id]
			used[previous.info] -= 1
			table.remove(placed[previous.group])
		end
	end
	return plan
end

return UnitTemplates
