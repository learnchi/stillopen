-- ServerScriptServiceのModuleScript「MallEscape」に配置します。
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local PhysicsService = game:GetService("PhysicsService")
local Settings = require(ReplicatedStorage:WaitForChild("EscapeSettings"))
local MallEscape = {}
local escaped = {}
local event = Instance.new("RemoteEvent")
event.Name = "MallEscape"
local ESCAPED_GROUP = "MallEscaped"
if not PhysicsService:IsCollisionGroupRegistered(ESCAPED_GROUP) then
	PhysicsService:RegisterCollisionGroup(ESCAPED_GROUP)
end
PhysicsService:CollisionGroupSetCollidable(ESCAPED_GROUP, "Default", false)
PhysicsService:CollisionGroupSetCollidable(ESCAPED_GROUP, ESCAPED_GROUP, false)

local function disconnect(player, record)
	if escaped[player] ~= record or player.Parent ~= Players then return end
	player:Kick(Settings.GetText(record.locale).message)
end

local function freezeCharacter(player, character)
	if not character then return end
	local root = character:WaitForChild("HumanoidRootPart", 5)
	local humanoid = character:WaitForChild("Humanoid", 5)
	if not escaped[player] or player.Character ~= character or not character.Parent then return end
	if root and root:IsA("BasePart") then
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		root.Anchored = true
	end
	if humanoid and humanoid:IsA("Humanoid") then
		humanoid.WalkSpeed = 0
		humanoid.JumpPower = 0
		humanoid.JumpHeight = 0
		humanoid.AutoRotate = false
		humanoid:UnequipTools()
	end
	-- HumanoidがCanCollideを戻しても、後から通る人をふさがないようにします。
	local function disableCollision(part)
		if part:IsA("BasePart") then
			part.CanCollide = false
			part.CollisionGroup = ESCAPED_GROUP
		end
	end
	for _, part in character:GetDescendants() do disableCollision(part) end
	table.insert(escaped[player].connections, character.DescendantAdded:Connect(disableCollision))
end

local function complete(player)
	if escaped[player] then return end
	local record = { sunDirection = Lighting:GetSunDirection(), started = false, connections = {}, locale = "en" }
	escaped[player] = record
	player:SetAttribute("EscapeCompleted", true)
	table.insert(record.connections, player.CharacterAdded:Connect(function(character)
		task.spawn(freezeCharacter, player, character)
	end))
	task.spawn(freezeCharacter, player, player.Character)
	event:FireClient(player, record.sunDirection)
	print("Mall escape: " .. player.Name)
	-- クライアントの演出開始を待ち、読み込みが遅い人の表示時間も確保します。
	task.delay(Settings.ClientStartTimeout, function()
		if escaped[player] == record and not record.started then
			warn("MallEscape: 演出を開始できなかったため退出します: " .. player.Name)
			disconnect(player, record)
		end
	end)
end

event.OnServerEvent:Connect(function(player, action, locale)
	local record = escaped[player]
	-- クライアントからクリアの申告は受け付けません。
	if not record then return end
	if action == "Ready" and not record.started then
		event:FireClient(player, record.sunDirection)
	elseif action == "Started" and not record.started then
		record.started = true
		-- 言語だけを受け取り、表示文はサーバー側の定義から選びます。
		if type(locale) == "string" and #locale <= 16 then record.locale = locale end
		-- 退出時刻はサーバーが決めます。早すぎる完了通知では短縮できません。
		task.delay(Settings.GetDuration() + Settings.DisconnectGrace, function()
			disconnect(player, record)
		end)
	end
end)
Players.PlayerRemoving:Connect(function(player)
	local record = escaped[player]
	if record then
		for _, connection in record.connections do connection:Disconnect() end
	end
	escaped[player] = nil
end)
event.Parent = ReplicatedStorage

function MallEscape.Inspect(unit)
	local trigger = unit:FindFirstChild("ExitTrigger")
	assert(trigger and trigger:IsA("Part") and trigger.Shape == Enum.PartType.Block,
		unit.Name .. ": モデル直下にBlock型PartのExitTriggerが必要です")
	local door = unit:FindFirstChild("ServiceExitDoor", true)
	assert(door and door:IsA("Model"), unit.Name .. ": ServiceExitDoorが必要です")
	return trigger, door
end

function MallEscape.Initialize(unit)
	local trigger, door = MallEscape.Inspect(unit)
	-- 原型の位置・大きさを使い、生成したモールの判定領域だけを不可視にします。
	trigger.Anchored = true
	trigger.CanCollide = false
	trigger.CanTouch = true
	trigger.CanQuery = false
	trigger.CastShadow = false
	trigger.Transparency = 1
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Include
	local stopped = false
	local function scan()
		if stopped or not unit:IsDescendantOf(workspace) or door:GetAttribute("DoorState") ~= "Open" then return end
		local characters = {}
		for _, player in Players:GetPlayers() do
			if not escaped[player] and player.Character then table.insert(characters, player.Character) end
		end
		if #characters == 0 then return end
		overlap.FilterDescendantsInstances = characters
		-- 接触通知だけを信用せず、サーバー上で実際の重なりを確認します。
		for _, part in workspace:GetPartsInPart(trigger, overlap) do
			local character = part.Parent
			if not character or not character:IsA("Model") then continue end
			local player = Players:GetPlayerFromCharacter(character)
			if not player or escaped[player] then continue end
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			local root = character:FindFirstChild("HumanoidRootPart")
			if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then complete(player) end
		end
	end
	local touched = trigger.Touched:Connect(function(part)
		local character = part.Parent
		if character and character:IsA("Model") and Players:GetPlayerFromCharacter(character) then scan() end
	end)
	local opened = door:GetAttributeChangedSignal("DoorState"):Connect(scan)
	-- 開く前から領域内にいる場合や、接触通知が発生しない移動も拾います。
	local elapsed = 0
	local heartbeat = RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.1 then return end
		elapsed = 0
		scan()
	end)
	unit.Destroying:Connect(function()
		stopped = true
		touched:Disconnect()
		opened:Disconnect()
		heartbeat:Disconnect()
	end)
end

return MallEscape
