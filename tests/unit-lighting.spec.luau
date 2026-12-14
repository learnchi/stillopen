-- Studioの「実行」（F8）中、サーバー側コマンドバーで実行します。
local Lighting = require(game:GetService("ServerScriptService").UnitLighting)
local storage = game:GetService("ServerStorage")
local template = storage:FindFirstChild("Unit_Cross")
assert(template, "迷路生成後に実行してください")

local function fails(unit, message)
	local ok, err = pcall(Lighting.Inspect, unit)
	assert(not ok and tostring(err):find(message, 1, true), tostring(err))
end

local duplicate = template:Clone()
duplicate.BreakerPanel:Clone().Parent = duplicate
fails(duplicate, "BreakerPanelが複数")

local missing = template:Clone()
for _, object in missing:GetDescendants() do
	if object.Name == "ControlledLighting" then object.Name = "Uncontrolled" end
end
fails(missing, "ControlledLightingがありません")

local empty = template:Clone()
for _, object in empty:GetDescendants() do
	if object:IsA("Light") and not object:IsDescendantOf(empty.BreakerPanel) then object.Parent = nil end
end
fails(empty, "ControlledLighting内に光源がありません")

for _, initial in { true, false } do
	local unit = template:Clone()
	unit:SetAttribute("LightsOn", initial)
	local outside = Instance.new("PointLight")
	outside.Enabled = true
	outside.Parent = unit.Floor
	local nested = Instance.new("Model")
	nested.Name = "ControlledLighting"
	nested.Parent = unit
	local emitter = Instance.new("Part")
	emitter.Name = "ControlledLighting"
	emitter.Material = Enum.Material.Neon
	emitter.Color = Color3.fromRGB(210, 180, 120)
	emitter.Parent = nested
	local light = Instance.new("PointLight")
	light.Brightness = 3
	light.Range = 17
	light.Parent = emitter
	local speaker = Instance.new("Model")
	speaker.Name = "Speaker"
	speaker.Parent = unit
	local mount = Instance.new("Part")
	mount.Parent = speaker
	local vent = Instance.new("Part")
	vent.Name = "CeilingVent"
	vent.Parent = unit
	local function addSound(parent, volume)
		local sound = Instance.new("Sound")
		sound.Volume = volume
		sound.Parent = parent
		return sound
	end
	local music = addSound(mount, 0.75)
	local fan = addSound(vent, 0.25)
	local independent = addSound(unit.Floor, 0.5)
	local originalColor = emitter.Color
	local controller = Lighting.Initialize(unit)
	local info = Lighting.Inspect(unit)
	local function check(on)
		assert(unit:GetAttribute("LightsOn") == on and info.panel:GetAttribute("IsOn") == on)
		for _, source in info.lights do assert(source.Enabled == on) end
		for _, source in info.green:GetDescendants() do
			if source:IsA("Light") then assert(source.Enabled == on) end
		end
		for _, source in info.red:GetDescendants() do
			if source:IsA("Light") then assert(source.Enabled == not on) end
		end
		assert(outside.Enabled and light.Brightness == 3 and light.Range == 17)
		assert(music.Volume == 0 and music:GetAttribute("UnitSoundVolume") == 0.75)
		assert(fan.Volume == 0 and fan:GetAttribute("UnitSoundVolume") == 0.25)
		assert(music:GetAttribute("SpinDownSeconds") == 1.2 and music:GetAttribute("SpinUpSeconds") == 0.8)
		assert(fan:GetAttribute("SpinDownSeconds") == 4 and fan:GetAttribute("SpinUpSeconds") == 2)
		assert(independent.Volume == 0.5 and independent:GetAttribute("UnitSoundVolume") == nil)
		assert(emitter.Material == (on and Enum.Material.Neon or Enum.Material.SmoothPlastic))
		if on then assert(emitter.Color == originalColor) end
	end
	check(initial)
	controller.SetOn(not initial)
	check(not initial)
	controller.SetOn(initial)
	check(initial)
	controller.LockOff()
	controller.SetOn(true)
	check(false)
	unit:Destroy()
end

local noPanel = template:Clone()
noPanel.BreakerPanel.Parent = nil
noPanel:SetAttribute("LightsOn", true)
Lighting.Initialize(noPanel)
assert(noPanel:GetAttribute("LightsOn") == false)
for _, light in Lighting.Inspect(noPanel).lights do assert(not light.Enabled) end
assert(template:GetAttribute("LightsOn") == true, "原型が変更されています")

local count, panelCount = 0, 0
for _, unit in workspace.Mall:GetChildren() do
	count += 1
	local info = Lighting.Inspect(unit)
	local on = unit:GetAttribute("LightsOn")
	for _, light in info.lights do assert(light.Enabled == on) end
	if info.panel then
		panelCount += 1
		assert(info.panel:GetAttribute("IsOn") == on)
		assert(info.frame:FindFirstChild("BreakerInteraction"):FindFirstChild("ToggleLights"))
	end
end
assert(count == 100 and panelCount == 99)
print("UNIT_LIGHTING_TEST_PASSED", count, panelCount, "validation, initial states, toggling, lamps, nested lights, independent lights")
