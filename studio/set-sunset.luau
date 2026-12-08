-- Studioの編集モードで実行し、夕刻の設定をプレースに保存します。
assert(not game:GetService("RunService"):IsRunning(), "プレイを停止してから実行してください")
local lighting = game:GetService("Lighting")
lighting.ClockTime = 17.6
lighting.GeographicLatitude = 35
-- 空や影の色を維持し、太陽からの直接光を強めます。
lighting.Brightness = 8
lighting.ExposureCompensation = -0.1
lighting.GlobalShadows = true
lighting.Ambient = Color3.fromRGB(70, 60, 80)
lighting.OutdoorAmbient = Color3.fromRGB(120, 100, 100)
lighting.ColorShift_Top = Color3.fromRGB(255, 190, 130)

local atmosphere = lighting:FindFirstChildOfClass("Atmosphere")
if not atmosphere then
	atmosphere = Instance.new("Atmosphere")
	atmosphere.Parent = lighting
end
atmosphere.Density = 0.32
atmosphere.Offset = 0.1
atmosphere.Color = Color3.fromRGB(255, 210, 165)
atmosphere.Decay = Color3.fromRGB(120, 85, 110)
atmosphere.Haze = 2
atmosphere.Glare = 0.3

local tone = lighting:FindFirstChild("SunsetTone")
if not tone then
	tone = Instance.new("ColorCorrectionEffect")
	tone.Name = "SunsetTone"
	tone.Parent = lighting
end
tone.Enabled = true
tone.Brightness = 0
tone.Contrast = 0.08
tone.Saturation = -0.05
tone.TintColor = Color3.fromRGB(255, 235, 215)

print("Sunset configured:", lighting.TimeOfDay)
