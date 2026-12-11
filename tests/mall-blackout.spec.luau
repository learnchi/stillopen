-- Studioのプレイ中、サーバー側のコマンドバーで実行します。
local services = game:GetService("ServerScriptService")
local Lighting = require(services.UnitLighting)
local Blackout = require(services.MallBlackout)
local Messages = require(game:GetService("ReplicatedStorage").AnnouncementMessages)
local template = game:GetService("ServerStorage").Unit_Cross
local folder = Instance.new("Folder")
local controllers, units = {}, {}
for index = 1, 2 do
	local unit = template:Clone()
	unit:SetAttribute("LightsOn", true)
	unit.Parent = folder
	controllers[unit] = Lighting.Initialize(unit)
	units[index] = unit
end
local ignored = Instance.new("Model")
ignored:SetAttribute("LightsOn", true)
ignored.Parent = folder
local ignoredLocked = false
controllers[ignored] = { HasControlledLights = false, LockOff = function() ignoredLocked = true end }
local count = 0
Blackout.Initialize(folder, controllers, function() count += 1 end)
assert(not folder:GetAttribute("BlackoutComplete") and count == 0)
controllers[units[1]].SetOn(false)
task.wait()
assert(count == 0, "点灯中のユニットが残っています")
controllers[units[1]].SetOn(true)
controllers[units[2]].SetOn(false)
task.wait()
assert(count == 0)
controllers[units[1]].SetOn(false)
task.wait()
assert(count == 1 and folder:GetAttribute("BlackoutComplete") and ignoredLocked)
for _, unit in units do
	controllers[unit].SetOn(true)
	unit:SetAttribute("LightsOn", true)
	task.wait()
	assert(unit:GetAttribute("LightsOn") == false and unit:GetAttribute("BreakerLocked"))
	local info = Lighting.Inspect(unit)
	for _, light in info.lights do assert(not light.Enabled) end
	assert(not info.frame.BreakerInteraction.ToggleLights.Enabled)
end
assert(count == 1, "字幕を二重配信しています")
folder:Destroy()
local empty = Instance.new("Folder")
Blackout.Initialize(empty, {}, function() error("対象光源なしで完了しました") end)
assert(not empty:GetAttribute("BlackoutComplete"))
empty:Destroy()
assert(Messages.GetText("AllLightsOff", "ja-jp") == "全館消灯しました")
assert(Messages.GetText("AllLightsOff", "en-us") == Messages.GetText("AllLightsOff", "fr-fr"))
print("MALL_BLACKOUT_TEST_PASSED: completion, exclusion, lock, single notification, translations")
