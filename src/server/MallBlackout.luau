-- ServerScriptServiceのModuleScript「MallBlackout」に配置します。
local MallBlackout = {}

-- 全ユニットの生成・照明初期化が済んでから一度だけ呼びます。
function MallBlackout.Initialize(mall, controllers, onComplete)
	local completed = false
	local watched, connections = {}, {}
	for unit, controller in controllers do
		if controller.HasControlledLights then table.insert(watched, unit) end
	end
	mall:SetAttribute("BlackoutComplete", false)
	local function check()
		if completed or #watched == 0 then return end
		for _, unit in watched do
			if unit:GetAttribute("LightsOn") ~= false then return end
		end
		-- 通知や属性変更より先に確定し、同時操作による二重実行を防ぎます。
		completed = true
		for _, controller in controllers do controller.LockOff() end
		mall:SetAttribute("BlackoutComplete", true)
		onComplete()
	end
	for _, unit in watched do
		table.insert(connections, unit:GetAttributeChangedSignal("LightsOn"):Connect(check))
	end
	mall.Destroying:Connect(function()
		for _, connection in connections do connection:Disconnect() end
	end)
	check()
end

return MallBlackout
