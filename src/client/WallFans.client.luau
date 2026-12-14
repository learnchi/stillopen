-- StarterPlayerScriptsのLocalScript「WallFans」に配置します。
local RunService = game:GetService("RunService")
local mall = workspace:WaitForChild("Mall")
local TURNS_PER_SECOND = 1
local TAU = 2 * math.pi
local rotors = {}

local function register(joint)
	if not joint:IsA("Motor6D") or not joint:GetAttribute("WallFanRotor") or rotors[joint] then return end
	local unit = joint.Parent
	while unit and unit.Parent ~= mall do unit = unit.Parent end
	if not unit then return end
	rotors[joint] = {
		unit = unit,
		angle = 0,
		speed = unit:GetAttribute("LightsOn") == true and 1 or 0,
		up = joint:GetAttribute("SpinUpSeconds"),
		down = joint:GetAttribute("SpinDownSeconds"),
	}
end

mall.DescendantAdded:Connect(register)
mall.DescendantRemoving:Connect(function(object) rotors[object] = nil end)
for _, object in mall:GetDescendants() do register(object) end

RunService.PreSimulation:Connect(function(dt)
	for joint, rotor in rotors do
		local on = rotor.unit:GetAttribute("LightsOn") == true
		local before = rotor.speed
		local duration = on and rotor.up or rotor.down
		if duration <= 0 then
			rotor.speed = on and 1 or 0
		else
			rotor.speed = math.clamp(before + (on and dt or -dt) / duration, 0, 1)
		end
		-- 停止しても角度を保ち、途中で操作した場合は現在の速度から再開します。
		local average = (before + rotor.speed) / 2
		rotor.angle = (rotor.angle + TAU * TURNS_PER_SECOND * average * dt) % TAU
		-- 元のFan Spin Loopと同じく、JointのローカルY軸を使います。
		joint.Transform = CFrame.Angles(0, rotor.angle, 0)
	end
end)
