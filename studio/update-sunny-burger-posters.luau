-- Studio編集用。客席ポスターの切り抜き範囲と額の位置は維持する。
local shop = workspace.Unit_DeadEnd_burgershop.SunnyBurger
local sheets = {
	Sunny_home = { original = "93160570101614", faded = "78507626911398" },
	Sunny_coast = { original = "121426452809123", faded = "114026976164749" },
	Sunny_specials = { original = "134062193781382", faded = "114214332699070" },
}
local changes = {}
local originalCount = 0
for _, poster in shop:GetDescendants() do
	local sheet = sheets[poster.Name]
	if sheet and poster:IsA("Decal") and poster.Parent:IsA("BasePart") then
		local uv = poster.UVOffset
		-- Drive Inとアップルパイだけは元の印刷を使用。
		local original = (poster.Name == "Sunny_coast" and uv.X < .1)
			or (poster.Name == "Sunny_specials" and uv.X > .5 and uv.Y > .5)
		if original then originalCount += 1 end
		table.insert(changes, {poster, original and sheet.original or sheet.faded})
	end
end
assert(#changes == 10 and originalCount == 2, "客席のポスター構成を確認してください")
for _, change in changes do
	local poster, id = change[1], change[2]
	poster.Parent.Color = Color3.fromRGB(246, 242, 231)
	poster.Color3 = Color3.new(1, 1, 1)
	poster.Transparency = 0
	poster.Texture = "rbxassetid://" .. id
	-- 紙の縁だけに染みを重ねる。原色の2枚には付けない。
	local edge = poster.Parent:FindFirstChild("SunnyPaperEdges")
	if id == sheets[poster.Name].faded then
		local uv = poster.UVOffset
		local index = math.round(uv.X * 6) + math.round(uv.Y * 4)
		edge = edge or Instance.new("Decal")
		edge.Name = "SunnyPaperEdges"
		edge.Texture = "rbxassetid://137071901570638"
		edge.Face = poster.Face
		edge.ZIndex = poster.ZIndex + 1
		edge.Color3 = Color3.fromRGB(196, 161, 130)
		edge.Rotation = 90 * ((index + (poster.Name == "Sunny_home" and 1 or 0)) % 4)
		edge.Transparency = (poster.Name == "Sunny_home" and .59 or .38) + (index % 3) * .045
		edge.Parent = poster.Parent
	elseif edge then
		edge:Destroy()
	end
end
return #changes
