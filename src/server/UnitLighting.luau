-- ServerScriptServiceのModuleScript「UnitLighting」に配置します。
local UnitLighting = {}
local DISTANCE = 12
local localizationTable
-- 照明と連動する常時再生音。機器を増やすときはここに名前を追加します。
local soundContainers = {
	Speaker = { down = 1.2, up = 0.8 },
	CeilingVent = { down = 4, up = 2 },
	wallFan = { down = 4, up = 2 },
}

local function isContainer(object)
	return object:IsA("BasePart") or object:IsA("Model")
end

local function soundTiming(sound, unit)
	local ancestor = sound.Parent
	while ancestor and ancestor ~= unit do
		if soundContainers[ancestor.Name] and isContainer(ancestor) then return soundContainers[ancestor.Name] end
		ancestor = ancestor.Parent
	end
	return nil
end

function UnitLighting.Inspect(unit)
	local panels, containers, lights, neon = {}, {}, {}, {}
	local sounds, fans = {}, {}
	for _, object in unit:GetDescendants() do
		if object.Name == "wallFan" and object:IsA("Model") then table.insert(fans, object) end
		if object.Name == "BreakerPanel" and object:IsA("Model") then table.insert(panels, object) end
		if object.Name == "ControlledLighting" and isContainer(object) then table.insert(containers, object) end
	end
	assert(#panels <= 1, unit.Name .. ": BreakerPanelが複数あります。1個にしてください")
	local function controlled(object)
		local ancestor = object
		while ancestor and ancestor ~= unit do
			if ancestor.Name == "ControlledLighting" and isContainer(ancestor) then return true end
			ancestor = ancestor.Parent
		end
		return false
	end
	for _, object in unit:GetDescendants() do
		if object:IsA("Sound") then
			sounds[object] = soundTiming(object, unit)
		end
		if controlled(object) then
			if object:IsA("Light") then table.insert(lights, object) end
			if object:IsA("BasePart") and object.Material == Enum.Material.Neon then table.insert(neon, object) end
		end
	end
	assert(type(unit:GetAttribute("LightsOn")) == "boolean", unit.Name .. ": Boolean属性LightsOnが必要です")
	local panel = panels[1]
	local green, red, frame
	if panel then
		assert(#containers > 0, unit.Name .. ": BreakerPanelがありますがControlledLightingがありません")
		assert(#lights > 0, unit.Name .. ": ControlledLighting内に光源がありません")
		assert(not controlled(panel), unit.Name .. ": BreakerPanelはControlledLightingの外に配置してください")
		green = panel:FindFirstChild("GreenNeon", true)
		red = panel:FindFirstChild("RedNeon", true)
		frame = panel:FindFirstChild("frame")
		assert(green and green:IsA("BasePart") and red and red:IsA("BasePart"),
			unit.Name .. ": BreakerPanelにGreenNeonとRedNeonが必要です")
		assert(frame and frame:IsA("BasePart"), unit.Name .. ": BreakerPanelにframeが必要です")
	end
	return { panel = panel, lights = lights, neon = neon, green = green, red = red, frame = frame, sounds = sounds, fans = fans }
end

local function prepareFan(fan)
	local root = fan:FindFirstChild("HumanoidRootPart")
	local blade = fan:FindFirstChild("Model_Gent_Vent_Fan_1")
	local joint = blade and blade:FindFirstChild("Joint")
	if not (root and root:IsA("BasePart") and blade and blade:IsA("BasePart")
		and joint and joint:IsA("Motor6D") and joint.Part0 == root and joint.Part1 == blade) then
		warn(fan:GetFullName() .. ": wallFanの羽根とJointの接続を確認してください")
		return
	end
	-- GenerateMallが全パーツを固定した後、軸に接続済みの羽根だけを動かします。
	root.Anchored = true
	joint.Enabled = true
	blade.CanCollide = false
	blade.CanTouch = false
	blade.Anchored = false
	joint:SetAttribute("SpinDownSeconds", soundContainers.wallFan.down)
	joint:SetAttribute("SpinUpSeconds", soundContainers.wallFan.up)
	joint:SetAttribute("WallFanRotor", true)
end

local function translations()
	if not localizationTable then
		localizationTable = Instance.new("LocalizationTable")
		localizationTable.Name = "BreakerTranslations"
		localizationTable.SourceLocaleId = "en-us"
		localizationTable:SetEntries({
			{ Key = "Breaker", Source = "Breaker", Values = { ja = "ブレーカー" } },
			{ Key = "LightsOff", Source = "Turn off lights", Values = { ja = "消灯する" } },
			{ Key = "LightsOn", Source = "Turn on lights", Values = { ja = "点灯する" } },
		})
		localizationTable.Parent = game:GetService("ReplicatedStorage")
	end
	return localizationTable
end

function UnitLighting.Initialize(unit)
	local info = UnitLighting.Inspect(unit)
	local locked = false
	for _, fan in info.fans do prepareFan(fan) end
	-- 音量は各クライアントのUnitSoundsだけが操作し、再生位置は進め続けます。
	for sound, timing in info.sounds do
		sound:SetAttribute("UnitSoundVolume", sound.Volume)
		sound:SetAttribute("SpinDownSeconds", timing.down)
		sound:SetAttribute("SpinUpSeconds", timing.up)
		sound.Volume = 0
	end
	-- 原型は変更せず、生成する複製側だけを補正します。
	if not info.panel then
		if unit:GetAttribute("LightsOn") then warn(unit.Name .. ": BreakerPanelがないため消灯します") end
		unit:SetAttribute("LightsOn", false)
	end
	local appearances = {}
	local function remember(part)
		appearances[part] = { color = part.Color, material = part.Material }
	end
	for _, part in info.neon do remember(part) end
	if info.panel then remember(info.green); remember(info.red) end
	local function appearance(part, on)
		local original = appearances[part]
		part.Material = on and original.material or Enum.Material.SmoothPlastic
		part.Color = on and original.color or original.color:Lerp(Color3.new(0, 0, 0), 0.8)
	end
	local function lamp(part, on)
		appearance(part, on)
		for _, light in part:GetDescendants() do
			if light:IsA("Light") then light.Enabled = on end
		end
	end
	local prompt, attachment
	if info.panel then
		attachment = Instance.new("Attachment")
		attachment.Name = "BreakerInteraction"
		local midpoint = (info.green.Position + info.red.Position) / 2
		local outward = midpoint - info.frame.Position
		outward = Vector3.new(outward.X, 0, outward.Z)
		if outward.Magnitude > 0.001 then midpoint += outward.Unit * 0.3 end
		attachment.Position = info.frame.CFrame:PointToObjectSpace(midpoint)
		attachment.Parent = info.frame
		prompt = Instance.new("ProximityPrompt")
		prompt.Name = "ToggleLights"
		prompt.ObjectText = "Breaker"
		prompt.RootLocalizationTable = translations()
		prompt.AutoLocalize = true
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
		prompt.HoldDuration = 0.3
		prompt.MaxActivationDistance = DISTANCE
		prompt.RequiresLineOfSight = true
		prompt.ClickablePrompt = true
		prompt.Parent = attachment
	end
	local function apply()
		local on = not locked and unit:GetAttribute("LightsOn") == true and info.panel ~= nil
		for _, light in info.lights do light.Enabled = on end
		for _, part in info.neon do appearance(part, on) end
		if info.panel then
			info.panel:SetAttribute("IsOn", on)
			lamp(info.green, on)
			lamp(info.red, not on)
			prompt.ActionText = on and "Turn off lights" or "Turn on lights"
		end
	end
	local controller = {}
	function controller.SetOn(on)
		assert(type(on) == "boolean", "点灯状態はBooleanで指定してください")
		if locked then return end
		unit:SetAttribute("LightsOn", on and info.panel ~= nil)
		apply()
	end
	function controller.LockOff()
		locked = true
		if prompt then prompt.Enabled = false end
		unit:SetAttribute("BreakerLocked", true)
		unit:SetAttribute("LightsOn", false)
		apply()
	end
	controller.HasControlledLights = #info.lights > 0
	local changed = unit:GetAttributeChangedSignal("LightsOn"):Connect(function()
		if (locked or not info.panel) and unit:GetAttribute("LightsOn") ~= false then unit:SetAttribute("LightsOn", false) end
		apply()
	end)
	local triggered
	if prompt then
		local lastToggle = -math.huge
		triggered = prompt.Triggered:Connect(function(player)
			if locked or player:GetAttribute("EscapeCompleted") then return end
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if not root or not humanoid or humanoid.Health <= 0 then return end
			if not unit:IsDescendantOf(workspace) or not prompt.Enabled then return end
			local offset = attachment.WorldPosition - root.Position
			if offset.Magnitude > DISTANCE then return end
			local ray = RaycastParams.new()
			ray.FilterType = Enum.RaycastFilterType.Exclude
			ray.FilterDescendantsInstances = { character, info.panel }
			if workspace:Raycast(root.Position, offset, ray) then return end
			if os.clock() - lastToggle < 0.5 then return end
			lastToggle = os.clock()
			controller.SetOn(not unit:GetAttribute("LightsOn"))
		end)
	end
	unit.Destroying:Connect(function()
		changed:Disconnect()
		if triggered then triggered:Disconnect() end
	end)
	apply()
	return controller
end

return UnitLighting
