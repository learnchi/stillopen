-- StarterPlayerScripts の LocalScript「ArcadeLights」に配置する。
local RunService = game:GetService("RunService")
local mall = workspace:WaitForChild("Mall")

-- 各コマの数字は同時に点灯する球の番号。盤面は奥から左右、中央、手前の左右。
local patterns = {
	Table01 = { step = .49, frames = {"14", "12", "25", "45", "34", "13"} },
	Table02 = { step = .56, frames = {"14", "134", "3", "25", "235", "3"} },
	Table03 = { step = .43, frames = {"12", "3", "45", "12", "3", "45", ""} },
	-- 深海は手前左の4番が球切れ。
	Table04 = { step = .61, frames = {"2", "25", "5", "", "13", "1", "12", "2", "", "35", "3", "15", "1"} },
	Gallery01 = { step = .52, frames = {
		"123456789", "123456789", "123456789", "12345678", "1234567", "123456",
		"12345", "1234", "123", "12", "1", "", "", "",
	} },
}
local FADE = .13
local BELL_PERIOD, BELL_COUNT = .5, 3
local lamps = {}

local function register(part)
	if not part:IsA("BasePart") or lamps[part] then return end
	local index = part:GetAttribute("ArcadeLampIndex")
	if not index then return end
	local container = part.Parent
	if not container or container.Name ~= "ControlledLighting" then return end
	local machine = container.Parent
	local id = machine and machine:GetAttribute("MachineId")
	local pattern = patterns[id]
	if not pattern then return end
	local unit = machine
	while unit and unit.Parent ~= mall do unit = unit.Parent end
	if not unit then return end

	-- 消灯した状態で読み込まれても元の発光色を復元できるようにする。
	local color = part:GetAttribute("ArcadeLampColor")
	if typeof(color) ~= "Color3" then return end
	local row = unit:GetAttribute("Row") or 0
	local column = unit:GetAttribute("Column") or 0
	lamps[part] = {
		unit = unit, pattern = pattern, key = tostring(index),
		bellMachine = id == "Table04" and machine or nil,
		phase = row * 1.37 + column * 2.31,
		on = color, off = color:Lerp(Color3.new(), .8),
	}
end

mall.DescendantAdded:Connect(register)
mall.DescendantRemoving:Connect(function(part) lamps[part] = nil end)
for _, part in mall:GetDescendants() do register(part) end

local function intensity(lamp, now)
	-- ベルの余韻の間だけ、普段は球切れの4番も含めて一斉に明滅する。
	local strike = lamp.bellMachine and lamp.bellMachine:GetAttribute("BellStrikeTime")
	if strike then
		local age = now - strike
		if age >= 0 and age < BELL_PERIOD * BELL_COUNT then
			return age % BELL_PERIOD < BELL_PERIOD / 2 and 1 or 0
		end
	end
	local pattern = lamp.pattern
	local elapsed = (now + lamp.phase) / pattern.step
	local tickIndex = math.floor(elapsed)
	local frames = pattern.frames
	local current = frames[tickIndex % #frames + 1]
	if current:find(lamp.key, 1, true) then return 1 end
	local age = (elapsed - tickIndex) * pattern.step
	if age < FADE and frames[(tickIndex - 1) % #frames + 1]:find(lamp.key, 1, true) then
		return (1 - age / FADE) ^ 2
	end
	return 0
end

-- 明滅は各端末で描画する。ブレーカーを切ったときは余韻を残さない。
local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 1/30 or not next(lamps) then return end
	elapsed = 0
	local now = workspace:GetServerTimeNow()
	local blackout = mall:GetAttribute("BlackoutComplete")
	for part, lamp in lamps do
		local powered = not blackout and lamp.unit:GetAttribute("LightsOn") == true
		local level = powered and intensity(lamp, now) or 0
		local material = level > 0 and Enum.Material.Neon or Enum.Material.SmoothPlastic
		local color = level == 1 and lamp.on or level == 0 and lamp.off or lamp.off:Lerp(lamp.on, level)
		if part.Material ~= material then part.Material = material end
		if part.Color ~= color then part.Color = color end
	end
end)
