-- StarterPlayerScriptsのLocalScript「UnitSounds」に配置します。
local RunService = game:GetService("RunService")
local mall = workspace:WaitForChild("Mall")
local cleanup = {}
local MIN_SPEED = 0.15

local function register(sound)
	if not sound:IsA("Sound") or cleanup[sound] then return end
	local volume = sound:GetAttribute("UnitSoundVolume")
	if not volume or volume <= 0 then return end
	local unit = sound.Parent
	while unit and unit.Parent ~= mall do unit = unit.Parent end
	if not unit then return end

	local on = unit:GetAttribute("LightsOn") == true
	local level = on and 1 or 0
	local effect, heartbeat
	local function finish()
		if heartbeat then heartbeat:Disconnect(); heartbeat = nil end
		if effect then effect:Destroy(); effect = nil end
	end
	local function settle()
		finish()
		level = on and 1 or 0
		sound.Volume = volume * level
	end
	settle()

	local function change()
		local target = unit:GetAttribute("LightsOn") == true
		if on == target then return end
		on = target
		local duration = sound:GetAttribute(on and "SpinUpSeconds" or "SpinDownSeconds")
		if not duration or duration <= 0 or not sound.IsLoaded or not sound.IsPlaying then
			settle()
			return
		end
		-- 操作が重なったら同じ複製を使い、その時点の速度から反転します。
		if heartbeat then heartbeat:Disconnect() end
		local speed = sound.PlaybackSpeed
		if not effect then
			effect = sound:Clone()
			if not effect then settle(); return end
			effect.Name = "SpinEffect"
			effect:SetAttribute("UnitSoundVolume", nil)
			effect.PlayOnRemove = false
			effect:Stop()
			effect.PlaybackSpeed = speed * (MIN_SPEED + (1 - MIN_SPEED) * level)
			effect.Parent = sound.Parent
			-- 加速中に遅れる秒数だけ先から始め、等速に戻る頃に元の音と合わせます。
			local position = sound.TimePosition
			if on and sound.Looped and sound.TimeLength > 0 then
				position = (position + speed * (1 - MIN_SPEED) * duration / 2) % sound.TimeLength
			end
			effect.TimePosition = position
			effect:Play()
		end
		sound.Volume = 0
		effect.Volume = volume * math.sqrt(level)
		heartbeat = RunService.Heartbeat:Connect(function(dt)
			level = math.clamp(level + (on and dt or -dt) / duration, 0, 1)
			if level == (on and 1 or 0) then
				settle()
				return
			end
			effect.PlaybackSpeed = speed * (MIN_SPEED + (1 - MIN_SPEED) * level)
			-- 加速の最後の15%で、通常速度のまま進んでいた音へ戻します。
			local mix = on and math.clamp((level - 0.85) / 0.15, 0, 1) or 0
			effect.Volume = volume * math.sqrt(level) * (1 - mix)
			sound.Volume = volume * mix
		end)
	end
	local changed = unit:GetAttributeChangedSignal("LightsOn"):Connect(change)
	cleanup[sound] = function()
		changed:Disconnect()
		finish()
	end
end

mall.DescendantAdded:Connect(register)
mall.DescendantRemoving:Connect(function(sound)
	local disconnect = cleanup[sound]
	if disconnect then
		cleanup[sound] = nil
		disconnect()
	end
end)
for _, object in mall:GetDescendants() do register(object) end
