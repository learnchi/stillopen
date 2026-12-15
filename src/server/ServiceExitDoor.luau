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
	local main = door:FindFirstChild("Main Part")
	local openingSound = main and main:FindFirstChild("OpeningSound")
	if not (openingSound and openingSound:IsA("Sound") and openingSound.SoundId ~= "") then
		warn(unit.Name .. ": Main PartのOpeningSoundが未設定のため、通用口は無音で開きます")
		openingSound = nil
	else
		openingSound.Looped = false
		openingSound:Stop()
	end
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
			local elapsed = workspace:GetServerTimeNow() - startsAt
			if elapsed < 0 then return end
			-- 字幕と同じ開始時刻まで待ち、扉が動き始めるフレームで一度だけ鳴らします。
			if openingSound then
				if elapsed < OPEN_DURATION then openingSound:Play() end
				openingSound = nil
			end
			local progress = math.min(elapsed / OPEN_DURATION, 1)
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
