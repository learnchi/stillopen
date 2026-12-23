-- ServerScriptService の Script「CarouselCreak」に配置します。
local RunService = game:GetService("RunService")
local mall = workspace:WaitForChild("Mall")
local random = Random.new()
local MIN_PAUSE, MAX_PAUSE = 10, 20
local MIN_DEGREES, MAX_DEGREES = 3, 5

local function run(unit)
	local playland = unit:FindFirstChild("Playland")
	local carousel = playland and playland:FindFirstChild("回転木馬")
	local axle = carousel and carousel:FindFirstChild("回転軸")
	if not (axle and axle:IsA("BasePart")) then return end

	-- 生成時のユニットの向きにかかわらず、軸の中心を通る鉛直線の周りに回す。
	local center = CFrame.new(axle.Position)
	local offset = center:ToObjectSpace(carousel:GetPivot())
	-- 音量や再生速度は回転軸の「軸受」にある各Soundで調整します。
	local emitter = axle:FindFirstChild("軸受")
	local wood = emitter and emitter:FindFirstChild("WoodGroan")
	local metal = emitter and emitter:FindFirstChild("MetalSqueak")
	if not (wood and wood:IsA("Sound") and metal and metal:IsA("Sound")) then
		warn(carousel:GetFullName() .. " の軸受にきしみ音が揃っていません")
		return
	end
	local angle = 0

	while carousel:IsDescendantOf(mall) do
		task.wait(random:NextNumber(MIN_PAUSE, MAX_PAUSE))
		if not carousel:IsDescendantOf(mall) then return end

		local step = math.rad(random:NextNumber(MIN_DEGREES, MAX_DEGREES))
		local duration = random:NextNumber(1.95, 2.25)
		wood:Play()
		local elapsed = 0
		local squeaked = false
		while elapsed < duration do
			elapsed += RunService.Heartbeat:Wait()
			if not carousel:IsDescendantOf(mall) then return end
			local t = math.min(elapsed / duration, 1)
			if not squeaked and t >= 0.16 then
				squeaked = true
				metal:Play()
			end
			-- 動き出しと止まり際を緩やかにし、止まった角度を次回に引き継ぐ。
			local progress = t * t * (3 - 2 * t)
			carousel:PivotTo(center * CFrame.Angles(0, angle + step * progress, 0) * offset)
		end
		angle = (angle + step) % (2 * math.pi)
	end
end

-- GenerateMall が全ユニットを配置してから Mall を Workspace に移す。
for _, unit in mall:GetChildren() do
	if unit:IsA("Model") and unit:FindFirstChild("Playland") then
		task.spawn(run, unit)
	end
end
