-- StarterPlayer/StarterPlayerScriptsのLocalScript「DeveloperMap」に配置します。
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then return end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
-- 108studのユニットを64ピクセルで表示します。
local MAP_SCALE = 64 / 108
local MAP_PADDING = 24
local gui = Instance.new("ScreenGui")
gui.Name = "DeveloperMap"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function create(class, properties, parent)
	local object = Instance.new(class)
	for key, value in properties do object[key] = value end
	object.Parent = parent
	return object
end
local ink = Color3.fromRGB(235, 239, 244)
local onColor = Color3.fromRGB(255, 220, 70)
local offColor = Color3.fromRGB(95, 105, 120)
local entranceColor = Color3.fromRGB(45, 85, 125)
local exitColor = Color3.fromRGB(125, 75, 40)
local toggle = create("TextButton", {
	Name = "MapButton", Text = "map", TextSize = 18, TextColor3 = ink,
	BackgroundColor3 = Color3.fromRGB(35, 43, 56), BorderSizePixel = 0,
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
	Size = UDim2.fromOffset(64, 40),
}, gui)
local panel = create("Frame", {
	Name = "MapPanel", Visible = false, AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0.86, 0, 0.9, 0),
	BackgroundColor3 = Color3.fromRGB(21, 26, 35), BorderSizePixel = 0,
}, gui)
create("TextLabel", {
	Text = "開発用マップ  |  上がモールの前方向", TextSize = 16,
	TextColor3 = ink, BackgroundTransparency = 1,
	Position = UDim2.fromOffset(12, 4), Size = UDim2.new(1, -90, 0, 32),
	TextXAlignment = Enum.TextXAlignment.Left,
}, panel)
local close = create("TextButton", {
	Text = "閉じる", TextSize = 14, TextColor3 = ink,
	BackgroundColor3 = Color3.fromRGB(55, 65, 80), BorderSizePixel = 0,
	Position = UDim2.new(1, -74, 0, 6), Size = UDim2.fromOffset(66, 28),
}, panel)
local bulkOff = create("TextButton", {
	Name = "OffExceptServiceExit", Text = "通用口以外をすべてOFF", TextSize = 14, TextColor3 = ink,
	BackgroundColor3 = Color3.fromRGB(55, 65, 80), BorderSizePixel = 0,
	Position = UDim2.fromOffset(16, 42), Size = UDim2.new(0.4, -20, 0, 30), TextWrapped = true,
}, panel)
local exitOff = create("TextButton", {
	Name = "OffServiceExit", Text = "通用口をOFF", TextSize = 14, TextColor3 = ink,
	BackgroundColor3 = exitColor, BorderSizePixel = 0,
	Position = UDim2.new(0.4, 4, 0, 42), Size = UDim2.new(0.26, -8, 0, 30), TextWrapped = true,
}, panel)
local teleport = create("TextButton", {
	Name = "TeleportToServiceExit", Text = "通用口へ瞬間移動", TextSize = 14, TextColor3 = ink,
	BackgroundColor3 = Color3.fromRGB(55, 65, 80), BorderSizePixel = 0,
	Position = UDim2.new(0.66, 4, 0, 42), Size = UDim2.new(0.34, -20, 0, 30), TextWrapped = true,
}, panel)
local status = create("TextLabel", {
	Text = "迷路の生成を待っています", TextSize = 14, TextColor3 = ink,
	BackgroundTransparency = 1, Position = UDim2.new(0, 8, 1, -52),
	Size = UDim2.new(1, -16, 0, 48), TextWrapped = true,
}, panel)
local area = create("ScrollingFrame", {
	Name = "MapScroll", Active = true, ClipsDescendants = true,
	BorderSizePixel = 0, ScrollingDirection = Enum.ScrollingDirection.XY,
	ScrollBarThickness = 12, ScrollBarImageColor3 = ink,
	CanvasSize = UDim2.fromOffset(0, 0),
	BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 80),
	Size = UDim2.new(1, -32, 1, -140),
}, panel)
local canvas = create("Frame", {
	Position = UDim2.fromOffset(MAP_PADDING, MAP_PADDING),
	BackgroundColor3 = Color3.fromRGB(43, 50, 61), BorderSizePixel = 0,
}, area)

local markers = {}
local pending = false
local function requestOff(action, unit, button)
	if pending then return end
	local remote = ReplicatedStorage:FindFirstChild("DeveloperMap")
	if not remote then return end
	pending = true
	local label = button and button.Text
	if button then button.Text = "消灯中…" end
	local ok, result = pcall(function() return remote:InvokeServer(action, unit) end)
	pending = false
	if button then button.Text = label end
	if not ok or result ~= true then status.Text = "消灯できませんでした。もう一度操作してください" end
end
local function turnOff(unit)
	requestOff("off", unit)
end
bulkOff.Activated:Connect(function() requestOff("offExceptServiceExit", nil, bulkOff) end)
exitOff.Activated:Connect(function()
	local unit = exitOff:GetAttribute("Unit")
	if not unit then
		status.Text = "通用口のブレーカーが見つかりません。マップの更新を待ってください"
		return
	end
	requestOff("off", unit, exitOff)
end)
teleport.Activated:Connect(function()
	if pending then return end
	local remote = ReplicatedStorage:FindFirstChild("DeveloperMap")
	if not remote then return end
	pending = true
	teleport.Text = "移動しています…"
	local ok, result = pcall(function() return remote:InvokeServer("teleportToServiceExit") end)
	pending = false
	teleport.Text = "通用口へ瞬間移動"
	if ok and result == true then
		panel.Visible = false
	else
		status.Text = "移動できませんでした。もう一度操作してください"
	end
end)

-- 実物の位置に近い場所からユニットの中央へ寄せ、壁との重なりを避けます。
local function breakerPosition(breaker, walls)
	local cell = breaker.cell
	if not cell then return breaker end
	local inset = 18 / MAP_SCALE
	local halfWidth = math.max(0, cell.width / 2 - inset)
	local halfDepth = math.max(0, cell.depth / 2 - inset)
	local x = math.clamp(breaker.x, cell.x - halfWidth, cell.x + halfWidth)
	local z = math.clamp(breaker.z, cell.z - halfDepth, cell.z + halfDepth)
	for step = 0, 20 do
		local fraction = step / 20
		local candidate = { x = x + (cell.x - x) * fraction, z = z + (cell.z - z) * fraction, unit = breaker.unit }
		local overlaps = false
		for _, wall in walls do
			local angle = math.rad(wall.angle)
			local c, s = math.cos(angle), math.sin(angle)
			local dx, dz = candidate.x - wall.x, candidate.z - wall.z
			-- 16pxのボタンの半幅を壁の座標軸へ投影し、3pxの隙間を足します。
			local padding = (8 * (math.abs(c) + math.abs(s)) + 3) / MAP_SCALE
			if math.abs(dx * c + dz * s) < wall.width / 2 + padding
				and math.abs(-dx * s + dz * c) < wall.depth / 2 + padding then
				overlaps = true
				break
			end
		end
		if not overlaps then return candidate end
	end
	return { x = cell.x, z = cell.z, unit = breaker.unit }
end

local function draw(data)
	local scale = MAP_SCALE
	canvas.Size = UDim2.fromOffset(data.width * scale, data.depth * scale)
	-- 更新時にCanvasPositionを変更せず、見ている位置を保ちます。
	area.CanvasSize = UDim2.fromOffset(
		data.width * scale + MAP_PADDING * 2,
		data.depth * scale + MAP_PADDING * 2
	)
	local used = 0
	local function marker(class, item, size, color, text, rotation, layer)
		used += 1
		local object = markers[used]
		if object and object.ClassName ~= class then object:Destroy(); object = nil end
		if not object then
			object = create(class, { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0 }, canvas)
			markers[used] = object
			if class == "TextButton" then
				object.Activated:Connect(function() turnOff(object:GetAttribute("Unit")) end)
			end
		end
		object.Position = UDim2.fromOffset((item.x + data.width / 2) * scale, (item.z + data.depth / 2) * scale)
		object.Size = size
		object.BackgroundColor3 = color
		object.Rotation = rotation or 0
		object.ZIndex = layer or (class == "Frame" and 2 or (class == "TextButton" and 4 or 3))
		if class ~= "Frame" then
			object.Text = text
			object.TextColor3 = Color3.new(0, 0, 0)
			object.TextSize = 10
		end
		if class == "TextButton" then object:SetAttribute("Unit", item.unit) end
	end
	for _, cell in data.units or {} do
		local color = cell.role == "Entrance" and entranceColor or (cell.role == "ServiceExit" and exitColor)
		if color then
			marker("Frame", cell, UDim2.fromOffset(cell.width * scale, cell.depth * scale), color, nil, 0, 1)
		end
	end
	for _, wall in data.walls do
		marker("Frame", wall, UDim2.fromOffset(math.max(2, wall.width * scale), math.max(2, wall.depth * scale)), ink, nil, wall.angle)
	end
	for _, light in data.lights do
		marker("TextLabel", light, UDim2.fromOffset(8, 8), light.on and onColor or offColor, light.on and "+" or "-")
	end
	local exitUnit
	for _, breaker in data.breakers do
		if breaker.cell and breaker.cell.role == "ServiceExit" then exitUnit = breaker.unit end
		marker("TextButton", breakerPosition(breaker, data.walls), UDim2.fromOffset(16, 16), breaker.on and Color3.fromRGB(85, 215, 150) or offColor, breaker.on and "B" or "×")
	end
	exitOff:SetAttribute("Unit", exitUnit)
	for i = #markers, used + 1, -1 do markers[i]:Destroy(); markers[i] = nil end
	status.Text = "白線：壁　黄＋：点灯　灰－：消灯　B：押してOFF　×：OFF済み\n青：エントランス　茶：通用口　右と下のスクロールバーで移動"
end
toggle.Activated:Connect(function() panel.Visible = not panel.Visible end)
close.Activated:Connect(function() panel.Visible = false end)

-- 閉じている間は取得を止めます。サーバーから取得するのでStreamingEnabledにも対応します。
task.spawn(function()
	while gui.Parent do
		if panel.Visible and not pending then
			local remote = ReplicatedStorage:FindFirstChild("DeveloperMap")
			if remote then
				local ok, data = pcall(function() return remote:InvokeServer("snapshot") end)
				if ok and data then
					draw(data)
				else
					exitOff:SetAttribute("Unit", nil)
					canvas:ClearAllChildren()
					markers = {}
					status.Text = ok and "迷路の生成を待っています" or "マップを取得できませんでした"
				end
			else
				status.Text = "ServerScriptServiceにDeveloperMapを配置してください"
			end
		end
		task.wait(0.5)
	end
end)
