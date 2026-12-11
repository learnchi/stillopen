-- Studioのプレイ中、サーバー側コマンドバーで実行します。
local Door = require(game.ServerScriptService.ServiceExitDoor)
local template = game.ServerStorage.Unit_ServiceExit
for turns = 0, 3 do
	local unit = template:Clone()
	unit:PivotTo(CFrame.new(300, 0, 300) * CFrame.Angles(0, turns * math.pi / 2, 0) * unit:GetPivot())
	local floor, door = unit.Floor, unit.ServiceExitDoor
	local pattern = unit:GetAttribute("Pattern")
	local main = door:FindFirstChild("Main Part")
	assert(main, "実物の扉のMain Partが必要です")
	local center = floor.CFrame:PointToObjectSpace(main.Position)
	-- 現在の扉はMain PartのZ軸が幅方向。上下の違いは垂直な回転軸に影響しません。
	local hinge = floor.CFrame * CFrame.new(center.X + main.Size.Z / 2, center.Y, center.Z)
	local before = {}
	for _, part in door:GetDescendants() do
		if part:IsA("BasePart") then before[part] = part.CFrame end
	end
	local closedPivot = door:GetPivot()
	local localHinge = closedPivot:ToObjectSpace(hinge)
	local controller = Door.Initialize(unit)
	assert(door:GetAttribute("DoorState") == "Closed")
	assert((door:GetPivot().Position - closedPivot.Position).Magnitude < 0.001)
	controller.Open(workspace:GetServerTimeNow() - 10)
	assert(door:GetAttribute("DoorState") == "Open")
	assert(unit:GetAttribute("Pattern") == pattern)
	assert(((door:GetPivot() * localHinge).Position - hinge.Position).Magnitude < 0.001, "右側の軸が動いています")
	for part, frame in before do
		local expected = hinge * CFrame.Angles(0, -math.pi / 2, 0) * hinge:ToObjectSpace(frame)
		assert((part.Position - expected.Position).Magnitude < 0.002, "扉のパーツが追従していません")
		assert(part.CFrame.RightVector:Dot(expected.RightVector) > 0.9999)
	end
	local opened = floor.CFrame:PointToObjectSpace(main.Position)
	assert(opened.Z < center.Z - 3.9, "外側に開いていません")
	local openPivot = door:GetPivot()
	controller.Open()
	assert((door:GetPivot().Position - openPivot.Position).Magnitude < 0.001)
	unit:Destroy()
end
print("SERVICE_EXIT_DOOR_TEST_PASSED: four rotations, right hinge, outward swing, all parts, Pattern unchanged, no replay")
