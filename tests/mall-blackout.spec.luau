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
assert(Messages.GetCurrent("AllLightsOff", 1.99) == "AllLightsOff")
assert(Messages.GetText("AllLightsOff", "ja-jp") == "全館消灯を確認しました。")
assert(Messages.AllLightsOff.duration == 2 and Messages.AllLightsOff.fadeDuration == 1)
assert(Messages.GetCurrent("AllLightsOff", 2.99) == "AllLightsOff")
local second, elapsed = Messages.GetCurrent("AllLightsOff", 3)
assert(second == "ServiceExitUnlocked" and elapsed == 0)
assert(Messages.GetText(second, "ja-jp") == "通用口の錠が解除されました。")
assert(Messages.GetText(second, "en-us") == Messages.GetText(second, "fr-fr"))
assert(Messages.GetText("AllLightsOff", "en-us") == Messages.GetText("AllLightsOff", "fr-fr"))
for _, id in { "AllLightsOff", second } do
	for _, locale in { "ja-jp", "en-us", "fr-fr", "ko-kr" } do
		local source, auto = Messages.GetText(id, locale)
		assert(auto == (locale == "fr-fr" or locale == "ko-kr"))
		if auto then assert(source == Messages[id].translations.en) end
	end
end
print("MALL_BLACKOUT_TEST_PASSED: completion, exclusion, lock, single notification, translations")
