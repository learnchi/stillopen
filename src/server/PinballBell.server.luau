-- ServerScriptService の Script「PinballBell」に配置する。
local mall = workspace:WaitForChild("Mall")
local random = Random.new()
local MIN_PAUSE, MAX_PAUSE = 25, 65

local function ringOccasionally(machine, bell)
	while machine:IsDescendantOf(mall) and bell:IsDescendantOf(machine) do
		task.wait(random:NextNumber(MIN_PAUSE, MAX_PAUSE))
		if not machine:IsDescendantOf(mall) or not bell:IsDescendantOf(machine) or mall:GetAttribute("BlackoutComplete") then
			return
		end
		machine:SetAttribute("BellStrikeTime", workspace:GetServerTimeNow())
		bell:Play()
	end
end

-- 生成されたゲームコーナーごとに「深海」の中央バンパーだけを鳴らす。
for _, unit in mall:GetChildren() do
	local games = unit:FindFirstChild("ゲームコーナー")
	if not games then continue end
	for _, machine in games:GetChildren() do
		if machine:GetAttribute("MachineId") ~= "Table04" then continue end
		local bell = machine:FindFirstChild("PinballBell", true)
		if bell and bell:IsA("Sound") then
			task.spawn(ringOccasionally, machine, bell)
		end
	end
end
