-- ServerScriptService の Script「RestroomDoorCreak」に配置します。
local RunService = game:GetService("RunService")
local mall = workspace:WaitForChild("Mall")
local random = Random.new()
local MIN_PAUSE, MAX_PAUSE = 4, 8
local MIN_DEGREES, MAX_DEGREES = 20, 35

local function run(leaf)
	local door = leaf:FindFirstChild("Door")
	local pivot = door and door:FindFirstChild("蝶番")
	if not (pivot and pivot:IsA("Attachment")) then return end
	local wood = pivot:FindFirstChild("WoodGroan")
	local metal = pivot:FindFirstChild("MetalSqueak")
	if not (wood and wood:IsA("Sound") and metal and metal:IsA("Sound")) then
		warn(leaf:GetFullName() .. " の蝶番にきしみ音が揃っていません")
		return
	end

	-- 原型の開き角は約78度。毎回、生成直後の位置を基準にしてずれを防ぐ。
	local center = CFrame.new(pivot.WorldPosition)
	local open = leaf:GetPivot()
	local offset = center:ToObjectSpace(open)
	local angle = 0

	while leaf:IsDescendantOf(mall) do
		task.wait(random:NextNumber(MIN_PAUSE, MAX_PAUSE))
		if not leaf:IsDescendantOf(mall) then return end

		local target = angle == 0 and math.rad(random:NextNumber(MIN_DEGREES, MAX_DEGREES)) or 0
		local duration = random:NextNumber(1.95, 2.25)
		wood:Play()
		local elapsed = 0
		local squeaked = false
		while elapsed < duration do
			elapsed += RunService.Heartbeat:Wait()
			if not leaf:IsDescendantOf(mall) then return end
			local t = math.min(elapsed / duration, 1)
			if not squeaked and t >= 0.16 then
				squeaked = true
				metal:Play()
			end
			local progress = t * t * (3 - 2 * t)
			local yaw = angle + (target - angle) * progress
			leaf:PivotTo(center * CFrame.Angles(0, yaw, 0) * offset)
		end
		angle = target
		if angle == 0 then leaf:PivotTo(open) end
	end
end

-- GenerateMall が配置を終えた男子トイレだけを対象にする。
for _, unit in mall:GetChildren() do
	local restroom = unit:FindFirstChild("Restroom")
	local men = restroom and restroom:FindFirstChild("Men")
	local row = men and men:FindFirstChild("Cubicles")
	local leaf = row and row:FindFirstChild("CreakingDoor", true)
	if leaf and leaf:IsA("Model") then task.spawn(run, leaf) end
end
