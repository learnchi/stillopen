-- プレイ停止中にStudioのコマンドバーで実行します。原型は変更しません。
local service = game:GetService("ServerScriptService")
local Templates = require(service.UnitTemplates)
local Maze = require(service.MazeLayout)
local templates, groups = Templates.Collect(workspace)

local copy = workspace.Unit_TJunction:Clone()
local wall = copy:FindFirstChild("Wall_Front", true) or copy:FindFirstChild("Wall", true)
wall.Name = "Wall"
assert(not Templates.Read(copy).open[1])
wall.Name = "Wall_Back"
assert(not pcall(Templates.Read, copy))
wall.CFrame = copy.Floor.CFrame * CFrame.new(0, 0, copy.Floor.Size.Z / 2)
wall:SetAttribute("ExteriorOnly", true)
local back = Templates.Read(copy)
assert(back.open[1] and not back.open[3] and back.exterior[3])
copy:Destroy()

local function straight(x, z)
	return { role = "Normal", pattern = "Straight", x = x, z = z, open = { true, false, true, false } }
end
local function sample()
	return { open = straight(1, 1).open, exterior = {}, maxUses = 99, weight = 100, group = "", minSpacing = 0 }
end
local function place(cells, options, seed)
	return Templates.Plan({ cells = cells, columns = 5, rows = 5 }, { Normal = { Straight = options } }, Random.new(seed))
end

local window = sample()
window.exterior[2] = true
local edges = place({ straight(1, 3), straight(5, 3) }, { window }, 1)
assert(edges[1].turns == 2 and edges[2].turns == 0)
assert(not pcall(place, { straight(3, 3) }, { window }, 1))
local corner = sample()
corner.open = { false, true, true, false }
corner.exterior = { [1] = true, [4] = true }
local cell = { role = "Normal", pattern = "Corner", x = 5, z = 5, open = { true, false, false, true } }
local function cornerPlan()
	return Templates.Plan({ cells = { cell }, columns = 5, rows = 5 }, { Normal = { Corner = { corner } } }, Random.new(2))
end
assert(cornerPlan()[1].turns == 2)
cell.z = 3
assert(not pcall(cornerPlan))

local a, b = sample(), sample()
local adjacent = { straight(2, 2), straight(3, 2) }
a.maxUses, b.maxUses = 1, 1
assert(not pcall(place, adjacent, { a }, 1))
local pair = place(adjacent, { a, b }, 1)
assert(pair[1].info ~= pair[2].info)
a.group, b.group, a.minSpacing = "Store", "Store", 1
assert(not pcall(place, adjacent, { a, b }, 1))
assert(#place({ straight(2, 2), straight(3, 3) }, { a, b }, 1) == 2)
local repeated = sample()
repeated.minSpacing = 1
assert(not pcall(place, adjacent, { repeated }, 2))

-- 中央に間隔制限のある原型を先に置くと両端が埋まらないため、選び直しが必要です。
local single = sample()
single.maxUses = 1
local draws = { 0.1, 0.2, 0.3, 0, 0, 0, 0, 0 }
local forced = { NextNumber = function() return table.remove(draws, 1) end }
local row = { columns = 5, rows = 5, cells = { straight(3, 2), straight(2, 2), straight(4, 2) } }
local revised = Templates.Plan(row, { Normal = { Straight = { repeated, single } } }, forced)
assert(revised[1].info == single and revised[2].info == repeated and revised[3].info == repeated)

local rare, common = sample(), sample()
rare.weight, common.weight = 1, 9
local hits = 0
for seed = 1, 1000 do
	if place({ straight(2, 2) }, { rare, common }, seed)[1].info == rare then hits += 1 end
end
assert(hits > 50 and hits < 150, "Weightの抽選比率を確認してください")
local unlimited = sample()
local many = {}
for i = 1, 120 do many[i] = straight(2, i) end
assert(#Templates.Plan({ columns = 3, rows = 122, cells = many }, { Normal = { Straight = { unlimited } } }, Random.new(3)) == 120)

-- 制作中の原型はFloorがなくても検査を通過し、退避対象には残ります。
local draft = Instance.new("Model")
draft:SetAttribute("Pattern", "Corner")
draft:SetAttribute("MaxUses", 0)
local models = { draft }
for _, info in templates do table.insert(models, info.model) end
local enabled, _, originals = Templates.Collect({ GetChildren = function() return models end })
assert(#enabled == #templates and #originals == #templates + 1)
draft:Destroy()

for side = 1, 4 do
	for seed = 1, 25 do
		local layout = Maze.Generate(10, 10, side, seed)
		local plan = Templates.Plan(layout, groups, Random.new(seed))
		local counts = {}
		for id, target in layout.cells do
			local choice = plan[id]
			local info = choice.info
			counts[info] = (counts[info] or 0) + 1
			assert(info.maxUses == 99 or counts[info] <= info.maxUses)
			assert(info.role == target.role and info.pattern == target.pattern)
			for direction = 1, 4 do
				local rotated = (direction - 1 + choice.turns) % 4 + 1
				assert(info.open[direction] == target.open[rotated])
				if info.exterior[direction] then
					local delta = Maze.Directions[rotated]
					local x, z = target.x + delta.x, target.z + delta.z
					assert(x < 1 or x > layout.columns or z < 1 or z > layout.rows)
				end
			end
		end
	end
end
print("UNIT_PLACEMENT_TEST_PASSED", hits, "rare draws / 1000")
