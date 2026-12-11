-- ServerScriptServiceのScript「DeveloperMap」に配置します。
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then return end

local remote = Instance.new("RemoteFunction")
remote.Name = "DeveloperMap"

local function snapshot(mall)
	local origin = mall:GetAttribute("Origin")
	if typeof(origin) ~= "CFrame" then return nil end
	local data = {
		width = mall:GetAttribute("Columns") * mall:GetAttribute("CellWidth"),
		depth = mall:GetAttribute("Rows") * mall:GetAttribute("CellDepth"),
		walls = {}, lights = {}, breakers = {}, units = {},
	}
	local function position(world)
		local p = origin:PointToObjectSpace(world)
		return { x = p.X, z = p.Z }
	end
	for _, unit in mall:GetChildren() do
		if not unit:IsA("Model") then continue end
		local cellWidth, cellDepth = mall:GetAttribute("CellWidth"), mall:GetAttribute("CellDepth")
		local cell = {
			x = (unit:GetAttribute("Column") - (mall:GetAttribute("Columns") + 1) / 2) * cellWidth,
			z = (unit:GetAttribute("Row") - (mall:GetAttribute("Rows") + 1) / 2) * cellDepth,
			width = cellWidth, depth = cellDepth, role = unit:GetAttribute("Role"),
		}
		table.insert(data.units, cell)
		local panel = unit:FindFirstChild("BreakerPanel", true)
		local frame = panel and panel:FindFirstChild("frame")
		if frame and frame:IsA("BasePart") then
			local marker = position(frame.Position)
			marker.unit = unit.Name
			marker.on = unit:GetAttribute("LightsOn") == true
			marker.cell = cell
			table.insert(data.breakers, marker)
		end
		for _, object in unit:GetDescendants() do
			if object:IsA("BasePart") and object.Name == "Wall" then
				local wall = position(object.Position)
				local right = origin:VectorToObjectSpace(object.CFrame.RightVector)
				wall.width, wall.depth = object.Size.X, object.Size.Z
				wall.angle = math.deg(math.atan2(right.Z, right.X))
				table.insert(data.walls, wall)
			elseif object:IsA("Light") and not (panel and object:IsDescendantOf(panel)) then
				local parent = object.Parent
				local world
				if parent:IsA("Attachment") then world = parent.WorldPosition
				elseif parent:IsA("BasePart") then world = parent.Position end
				if world then
					local marker = position(world)
					marker.on = object.Enabled
					table.insert(data.lights, marker)
				end
			end
		end
	end
	return data
end

remote.OnServerInvoke = function(_player, action, unitName)
	if not RunService:IsStudio() then return nil end
	local mall = workspace:FindFirstChild("Mall")
	if not mall then return nil end
	if action == "snapshot" then return snapshot(mall) end
	if action == "offExceptServiceExit" then
		for _, unit in mall:GetChildren() do
			if not unit:IsA("Model") or unit:GetAttribute("Role") == "ServiceExit" then continue end
			local panel = unit:FindFirstChild("BreakerPanel", true)
			if panel and panel:IsA("Model") then unit:SetAttribute("LightsOn", false) end
		end
		return true
	end
	if action ~= "off" or type(unitName) ~= "string" then return false end
	local unit = mall:FindFirstChild(unitName)
	if not unit or not unit:IsA("Model") then return false end
	local panel = unit:FindFirstChild("BreakerPanel", true)
	if not panel or not panel:IsA("Model") then return false end
	-- UnitLightingの変更通知を通して、光源と盤面を全プレーヤーに反映します。
	unit:SetAttribute("LightsOn", false)
	return true
end
remote.Parent = game:GetService("ReplicatedStorage")
