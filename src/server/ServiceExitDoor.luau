-- ServerScriptServiceのModuleScript「ServiceExitDoor」に配置します。
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ServiceExitDoor = {}
local OPEN_DURATION = 3.5
local OPEN_ANGLE = math.rad(-90)

function ServiceExitDoor.Initialize(unit)
	local floor = unit:FindFirstChild("Floor")
	local door = unit:FindFirstChild("ServiceExitDoor", true)
	assert(floor and floor:IsA("BasePart"), unit.Name .. ": Floorが必要です")
	assert(door and door:IsA("Model"), unit.Name .. ": ServiceExitDoorモデルが必要です")
	-- Floorのローカル-Zが外側、+Xが室内から見た右側です。
	-- モデルの既存ピボットや各パーツのローカル軸には依存しません。
	local minimum = Vector3.new(math.huge, math.huge, math.huge)
	local maximum = Vector3.new(-math.huge, -math.huge, -math.huge)
	local count = 0
	for _, part in door:GetDescendants() do
		if not part:IsA("BasePart") then continue end
		count += 1
		local frame = floor.CFrame:ToObjectSpace(part.CFrame)
		for _, x in { -1, 1 } do
			for _, y in { -1, 1 } do
				for _, z in { -1, 1 } do
					local point = frame * (part.Size * Vector3.new(x, y, z) / 2)
					minimum = minimum:Min(point)
					maximum = maximum:Max(point)
				end
			end
		end
	end
	assert(count > 0, unit.Name .. ": ServiceExitDoor内にパーツがありません")
	local center = (minimum + maximum) / 2
	local hinge = floor.CFrame * CFrame.new(maximum.X, center.Y, center.Z)
	local closedPivot = door:GetPivot()
	local relativePivot = hinge:ToObjectSpace(closedPivot)
	local started = false
	local connection
	local destroyed = false
	door:SetAttribute("DoorState", "Closed")
	door.Destroying:Connect(function()
		destroyed = true
		if connection then connection:Disconnect(); connection = nil end
	end)
	local controller = {}
	function controller.Open(startsAt)
		if started or destroyed then return end
		started = true
		startsAt = startsAt or workspace:GetServerTimeNow()
		door:SetAttribute("DoorState", "Opening")
		local function update()
			local progress = math.clamp((workspace:GetServerTimeNow() - startsAt) / OPEN_DURATION, 0, 1)
			local eased = TweenService:GetValue(progress, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			door:PivotTo(hinge * CFrame.Angles(0, OPEN_ANGLE * eased, 0) * relativePivot)
			if progress >= 1 then
				door:SetAttribute("DoorState", "Open")
				if connection then connection:Disconnect(); connection = nil end
			end
		end
		connection = RunService.Heartbeat:Connect(update)
		update()
	end
	return controller
end

return ServiceExitDoor
