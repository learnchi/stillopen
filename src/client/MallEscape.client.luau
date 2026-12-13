-- StarterPlayer/StarterPlayerScriptsのLocalScript「MallEscape」に配置します。
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalizationService = game:GetService("LocalizationService")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local StarterGui = game:GetService("StarterGui")
local GuiService = game:GetService("GuiService")
local Settings = require(ReplicatedStorage:WaitForChild("EscapeSettings"))
local event = ReplicatedStorage:WaitForChild("MallEscape")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
while not workspace.CurrentCamera do workspace:GetPropertyChangedSignal("CurrentCamera"):Wait() end
local started = false

local function locale()
	local override = script:GetAttribute("LocaleOverride")
	if type(override) == "string" and override ~= "" then return override end
	return LocalizationService.RobloxLocaleId
end

local function create(className, properties, parent)
	local object = Instance.new(className)
	for key, value in properties do object[key] = value end
	object.Parent = parent
	return object
end

local function begin(sunDirection)
	if started or typeof(sunDirection) ~= "Vector3" or sunDirection.Magnitude < 0.01 then return end
	local camera = workspace.CurrentCamera
	if not camera then return end
	started = true
	sunDirection = sunDirection.Unit
	local view = camera.CFrame
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = view
	ProximityPromptService.Enabled = false
	GuiService.SelectedObject = nil
	local function block() return Enum.ContextActionResult.Sink end
	ContextActionService:BindActionAtPriority("EscapeMovement", block, false, 3000,
		table.unpack(Enum.PlayerActions:GetEnumItems()))
	ContextActionService:BindActionAtPriority("EscapeInteraction", block, false, 3000,
		Enum.KeyCode.E, Enum.KeyCode.Q, Enum.KeyCode.ButtonX, Enum.KeyCode.ButtonB)
	pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
	pcall(function() StarterGui:SetCore("ResetButtonCallback", false) end)

	local gui = create("ScreenGui", {
		Name = "MallEscape", ResetOnSpawn = false, DisplayOrder = 1000,
		ScreenInsets = Enum.ScreenInsets.None, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		AutoLocalize = false,
	}, playerGui)
	-- 透明な間も、マップや張り紙へのクリックを遮ります。
	local surface = create("TextButton", {
		Name = "InputBlocker", Size = UDim2.fromScale(1, 1), Text = "",
		BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = false,
		Active = true, Selectable = false, Modal = true, ClipsDescendants = true,
	}, gui)
	local rings = {}
	for i = 1, 16 do
		local ring = create("Frame", {
			Name = "SunGlow", AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 172, 83):Lerp(Color3.new(1, 1, 1), i / 16),
			BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1,
		}, surface)
		create("UICorner", { CornerRadius = UDim.new(0.5, 0) }, ring)
		table.insert(rings, ring)
	end
	local white = create("Frame", {
		Name = "Whiteout", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2,
	}, surface)
	local textProperties = {
		AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1,
		TextColor3 = Color3.fromRGB(65, 55, 48), TextTransparency = 1,
		TextScaled = true, TextWrapped = true, Font = Enum.Font.Gotham,
		AutoLocalize = false, ZIndex = 3, Text = "",
	}
	local title = create("TextLabel", textProperties, surface)
	title.Position, title.Size = UDim2.fromScale(0.5, 0.46), UDim2.fromScale(0.85, 0.12)
	create("UITextSizeConstraint", { MinTextSize = 16, MaxTextSize = 36 }, title)
	local message = create("TextLabel", textProperties, surface)
	message.Position, message.Size = UDim2.fromScale(0.5, 0.57), UDim2.fromScale(0.85, 0.1)
	create("UITextSizeConstraint", { MinTextSize = 12, MaxTextSize = 22 }, message)
	-- ローカルで作るため、ほかのプレーヤーには複製されません。
	local function effects(target)
		local bloom = create("BloomEffect", { Name = "EscapeBloom", Intensity = 0, Size = 56, Threshold = 0.7 }, target)
		local color = create("ColorCorrectionEffect", { Name = "EscapeColor" }, target)
		return bloom, color
	end
	local bloom, color = effects(camera)
	local beganAt = os.clock()
	local connection
	connection = RunService.RenderStepped:Connect(function()
		local current = workspace.CurrentCamera
		if current then
			if current ~= camera then
				bloom:Destroy()
				color:Destroy()
				bloom, color = effects(current)
			end
			camera = current
			camera.CameraType = Enum.CameraType.Scriptable
			camera.CFrame = view
		end
		local elapsed = os.clock() - beganAt
		local glow = math.clamp(elapsed / math.max(0.001, Settings.GlowDuration), 0, 1)
		local fade = math.clamp((elapsed - Settings.GlowDuration) / math.max(0.001, Settings.WhiteoutDuration), 0, 1)
		local size = surface.AbsoluteSize
		local point = camera:WorldToViewportPoint(view.Position + sunDirection * 10000)
		local x, y = point.X, point.Y
		if point.Z <= 0 then
			-- 夕日が背後にあるときは、その方向に近い画面端から光を広げます。
			local direction = view:VectorToObjectSpace(sunDirection)
			x, y = direction.X >= 0 and size.X or 0, size.Y * 0.5
		end
		x, y = math.clamp(x, 0, size.X), math.clamp(y, 0, size.Y)
		local diameter = size.Magnitude * (0.08 + 2.4 * glow * glow + fade)
		for i, ring in rings do
			ring.Position = UDim2.fromOffset(x, y)
			local width = diameter * (1 - (i - 1) / 20)
			ring.Size = UDim2.fromOffset(width, width)
			ring.BackgroundTransparency = 1 - (0.03 + i * 0.007) * glow
		end
		bloom.Intensity = glow * 2
		color.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(255, 216, 170), glow * (1 - fade))
		color.Brightness = glow * 0.2 + fade * 0.8
		white.BackgroundTransparency = 1 - fade
		local textAt = Settings.GlowDuration + Settings.WhiteoutDuration + Settings.TextDelay
		local textAlpha = math.clamp((elapsed - textAt) / math.max(0.001, Settings.TextFadeDuration), 0, 1)
		local text = Settings.GetText(locale())
		title.Text, message.Text = text.title, text.message
		title.TextTransparency, message.TextTransparency = 1 - textAlpha, 1 - textAlpha
		if elapsed >= Settings.GetDuration() then
			-- サーバーから切断されるまで、白画面と文字をそのまま残します。
			white.BackgroundTransparency = 0
			title.TextTransparency, message.TextTransparency = 0, 0
			connection:Disconnect()
			bloom:Destroy()
			color:Destroy()
		end
	end)
	event:FireServer("Started", locale())
end

event.OnClientEvent:Connect(begin)
-- サーバーからの通知より遅く起動した場合にも、本人の演出を受け取ります。
event:FireServer("Ready")
