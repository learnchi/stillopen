-- Studio編集用。空き店舗の東側を花屋の向かいへ複製する。
local source = workspace.Unit_Straight_vacant
local unit = workspace.Unit_Straight_florist
local original = source.Vacant_East
local floor = unit.Floor.CFrame
local panel = assert(unit:FindFirstChild("BreakerPanel", true))
local vent = assert(unit:FindFirstChild("CeilingVent", true))
local previous = unit:FindFirstChild("HikariCamera")
assert(not previous or previous:GetAttribute("Template") == "Vacant_East")
local shop = original:Clone()
shop.Name = "HikariCamera"
shop:SetAttribute("Template", "Vacant_East")
shop:PivotTo(floor * source.Floor.CFrame:ToObjectSpace(original:GetPivot()))

-- 店枠は紺のホーロー、看板は日焼けした象牙色。帯に古い金色を残す。
local paint = {
	["517a76"]="495970", ["305455"]="2e394f", dfd6b7="ebd19e",
	["99978a"]="98948a", b6ad93="bcb099", ["55554d"]="504e49",
	["726456"]="615345", ["776550"]="71583e",
}
local accents = {Pinstripe="9f733f", Stripe="a58048", OldStripe="414d64", ShutterPanel="535963"}
local sign = shop.Front.Fascia.RemovedLettering.FormerShopSign.LetterScars
sign.Texture = "rbxassetid://117834896891705"
sign.UVScale = Vector2.new(1,.65)
sign.UVOffset = Vector2.new(0,.165)

local function bounds(p)
	local cf = floor:ToObjectSpace(p.CFrame)
	local h = p.Size / 2
	local e = cf.RightVector:Abs()*h.X + cf.UpVector:Abs()*h.Y + cf.LookVector:Abs()*h.Z
	return cf.Position-e, cf.Position+e
end
local count = 0
for _,p in shop:GetDescendants() do
	if not p:IsA("BasePart") then continue end
	local a,b = bounds(p)
	assert(a.X>=16-.002 and b.X<=54.002 and a.Z>=-54.002 and b.Z<=54.002
		and a.Y>=.748 and b.Y<=25.752, p:GetFullName().." "..tostring(a).." "..tostring(b))
	local hex = accents[p.Name] or paint[p.Color:ToHex():lower()]
	if hex then p.Color = Color3.fromHex(hex) end
	p.Anchored = true
	count += 1
end
-- 既存の配管の下に盤がある場合は動かさない。
local panelCF = floor:ToObjectSpace(panel:GetPivot())
local target = source.Floor.CFrame:ToObjectSpace(source:FindFirstChild("BreakerPanel", true):GetPivot())
local ventCF = floor:ToObjectSpace(vent.CFrame)
if ventCF.X>13.01 then
	vent.CFrame = floor * (ventCF + Vector3.new(13-ventCF.X,0,0))
end
if (panelCF.Position-target.Position).Magnitude>.01 then
	panel:PivotTo(floor * target)
end
if previous then previous:Destroy() end
shop.Parent = unit
return {count, sign.Texture, tostring(floor:PointToObjectSpace(panel:GetPivot().Position))}
