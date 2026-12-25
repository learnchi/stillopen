-- Studioの編集モードで実行。既存の柱とブレーカーを残して四隅に空き店舗を作る。
local unit = assert(workspace:FindFirstChild("Unit_Cross_vacant"))
local floor = unit.Floor.CFrame
local panel = assert(unit:FindFirstChild("BreakerPanel", true))
local pos = floor:PointToObjectSpace(panel:GetBoundingBox().Position)
assert(pos.X > 40 and pos.X < 51 and pos.Z > 28 and pos.Z < 42)
local gap = 6.2
local C, M = Color3.fromRGB, Enum.Material
local steel, dark, brass = C(118,111,96), C(56,51,45), C(164,133,81)
local plaster, wood = C(190,179,152), C(94,65,49)
local shops = {
	{"空き店舗_半開き", C(48,91,85), C(170,174,157), "raised"},
	{"空き店舗_アコーディオン", C(126,61,45), C(172,144,110), "fold"},
	{"空き店舗_巻上げ", C(151,110,49), C(157,157,150), "closed"},
	{"空き店舗_鉄柵", C(58,74,91), C(78,77,68), "bars"},
}
local function model(parent, name)
	local obj = Instance.new("Model")
	obj.Name, obj.Parent = name, parent
	return obj
end

-- 直進ユニットの端面を流用し、店内側の仕上げと柱の間に納める。
local straight = workspace.Unit_Straight_vacant
local template = straight.Vacant_East.ReturnBack
local function makeReturns(base)
	local returns = model(nil,"外周シャッター")
	local scale = Vector3.new(24/24.42,24.96/25,.39)
	local source = straight.Floor.CFrame*CFrame.new(29.75,.75,52.5)
	for side=1,2 do
		local dest = side==1 and base*CFrame.new(29.95,0,53.54)
			or base*CFrame.new(53.54,0,29.95)*CFrame.Angles(0,math.pi/2,0)
		local face = template:Clone()
		face.Name = side==1 and "奥側" or "横側"
		face.Parent = returns
		for _,p in face:GetDescendants() do
			if not p:IsA("BasePart") then continue end
			local c = source:ToObjectSpace(p.CFrame)
			p.Size *= c:VectorToObjectSpace(scale):Abs()
			p.CFrame = dest*CFrame.new(c.Position*scale)*c.Rotation
			p.Anchored = true
			local cf = base:ToObjectSpace(p.CFrame)
			local h = p.Size/2
			local e = cf.RightVector:Abs()*h.X+cf.UpVector:Abs()*h.Y+cf.LookVector:Abs()*h.Z
			local a,b = cf.Position-e,cf.Position+e
			assert(b.X<=54 and b.Z<=54 and a.Y>=-.001 and b.Y<=25 and math.min(b.X,b.Z)<=42,p.Name)
		end
	end
	return returns
end
local function fitBacking(shell)
	-- 室内側の面を53の位置に保ち、外側の余白をシャッターの金具に使う。
	for _,name in {"奥壁","側壁"} do
		local p = shell[name]
		local axis = name=="奥壁" and Vector3.zAxis or Vector3.xAxis
		p.Size -= axis*.8
		p.CFrame *= CFrame.new(axis*-.4)
	end
end

local built = {}
local count = 0
for i, spec in shops do
	local name, trim, finish, kind = table.unpack(spec)
	local old = unit:FindFirstChild(name)
	assert(not old or old:GetAttribute("VacantBuild"), name)
	local shop = model(nil, name)
	shop:SetAttribute("VacantBuild", true)
	table.insert(built, shop)
	local base = floor * CFrame.new(0, .75, 0) * CFrame.Angles(0, (i-1)*math.pi/2, 0)
	local frame = base
	local function part(parent, label, x,y,z, w,h,d, color, material, solid, angle)
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanCollide = label, true, solid == true
		p.CanTouch = false
		p.Size = Vector3.new(w,h,d)
		p.CFrame = frame * CFrame.new(x,y,z) * CFrame.Angles(0,0,angle or 0)
		p.Color, p.Material = color, material or M.Metal
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = parent
		count += 1
		return p
	end

	-- 外周の柱は42〜54を占める。柱の両側まで壁を延ばす。
	local shell = model(shop, "内装")
	part(shell,"奥壁",29.5,12.48,53.45, 25,24.96,.9, plaster,M.Plaster,true)
	part(shell,"側壁",53.45,12.48,29.5, .9,24.96,25, plaster,M.Plaster,true)
	fitBacking(shell)
	local returns = makeReturns(base)
	returns.Parent = shop
	for _,p in returns:GetDescendants() do
		if p:IsA("BasePart") then count += 1 end
	end
	part(shell,"巾木",29.5,.52,52.9, 25,1.04,.18, wood,M.Wood)
	part(shell,"巾木",52.9,.52,29.5, .18,1.04,25, wood,M.Wood)
	part(shell,"下がり天井",35,19.8,29.45, 35.9,.5,24.9, plaster,M.Plaster,true)
	part(shell,"下がり天井",29.45,19.8,47.45, 24.9,.5,11.1, plaster,M.Plaster,true)
	if kind == "bars" or kind == "raised" then
		for _,y in {6,10,14} do
			part(shell,"棚板の跡",29.5,y,52.96, 19,.36,.04,C(213,203,180),M.Plaster)
		end
		for _,x in {22,29.5,37} do
			part(shell,"棚柱",x,9,52.86, .2,13,.14,steel)
		end
		local light = model(shop,"ControlledLighting")
		part(shell,"吊り線",34,17.95,34, .09,3.2,.09,dark)
		part(shell,"ソケット",34,16.25,34, .44,.48,.44,wood)
		local bulb = part(light,"裸電球",34,15.72,34, .73,.73,.73,C(255,221,154),M.Neon)
		bulb.Shape = Enum.PartType.Ball
		local glow = Instance.new("PointLight")
		glow.Color, glow.Range, glow.Brightness, glow.Shadows = bulb.Color, 23, .65, true
		glow.Parent = bulb
	end

	local function sign(parent, side)
		local s = model(parent,"店名を削った看板")
		local rng = Random.new(231*i + side)
		local width = side == 1 and 29 or 21
		part(s,"縁金",0,16.9,-.58, width,4.65,.52,brass)
		part(s,"塗装面",0,16.9,-.86, width-.3,4.34,.08,trim,M.SmoothPlastic)
		local faded = trim:Lerp(plaster,.51)
		for k=1, (side == 1 and 5 or 4) do
			local x = (k-(side == 1 and 3 or 2.5))*4.1
			local y = 16.9+rng:NextNumber(-.18,.18)
			for j=1,4 do
				local tint = faded:Lerp(trim,rng:NextNumber(.02,.64))
				part(s,"削り跡",x+rng:NextNumber(-.54,.54),y+(j-2.5)*.51,-.91-j*.007,
					rng:NextNumber(1.2,3.55),rng:NextNumber(.14,.68),.022,tint,M.Concrete,false,rng:NextNumber(-.36,.36))
			end
			for _,dir in {-1,1} do
				part(s,"取付穴",x+dir*.83,y+dir*.94,-.96, .15,.15,.05,dark)
			end
		end
	end

	local function shutter(parent, x, open)
		local bottom = open and gap or 0
		local height = 14-bottom
		part(parent,"巻上げ戸",x,bottom+height/2,0, 16.6,height,.26,finish,M.Metal,true)
		for j=1,math.floor((height-.41)/.55) do
			part(parent,"スラット",x,14-j*.55,-.16, 16.6,.085,.09,finish:Lerp(dark,.44))
		end
		part(parent,"座板",x,bottom+.2,0, 16.65,.4,.5,steel,M.Metal,true)
		part(parent,"引き手",x,bottom+.83,-.22, 1.45,.35,.18,dark)
		part(parent,"引き手の縁",x,bottom+.98,-.33, 1.6,.09,.1,brass)
	end

	local function accordion(parent, x)
		for j=1,16 do
			local a = j%2 == 0 and .56 or -.56
			local p = part(parent,"折戸",x+(j-8.5)*1.03,7,0, 1.22,14,.1,finish,M.Metal,true)
			p.CFrame *= CFrame.Angles(0,a,0)
			if j%2 == 1 then
				part(parent,"蝶番",x+(j-8)*1.03,7,-.33, .12,14,.12,steel)
			end
		end
		part(parent,"召合せ",x,7,-.39,.32,14,.19,dark)
		for _,dx in {-.36,.36} do
			part(parent,"取手",x+dx,4.7,-.52, .18,1.8,.24,brass)
		end
	end

	local function bars(parent,x)
		for j=-7,7 do
			part(parent,"鉄格子",x+j*1.09,7,0, .18,14,.22,finish,M.Metal,true)
		end
		for _,y in {.38,3.75,11.6,13.64} do
			part(parent,"横桟",x,y,0,16.6,.28,.32,dark,M.Metal,true)
		end
		for j=-3,3 do
			part(parent,"菱飾り",x+j*2.18,12.62,-.15, .84,.84,.13,brass,M.Metal,false,math.pi/4)
		end
		part(parent,"錠箱",x,4.39,-.16,.85,1,.4,dark)
		part(parent,"鍵穴",x,4.4,-.4,.26,.32,.1,brass)
	end

	for side=1,2 do
		frame = side == 1 and base*CFrame.new(35,0,17.25)
			or base*CFrame.new(17.25,0,35)*CFrame.Angles(0,math.pi/2,0)
		local offset = side == 1 and .3 or -.3
		local front = model(shop,side == 1 and "正面" or "側面")
		part(front,"垂れ壁",offset,19.48,0, 34.9,10.96,.72,plaster,M.Plaster,true)
		part(front,"戸袋",offset,14.14,-.08, 34.9,.6,1.2,wood,M.Wood,true)
		part(front,"帯",offset,20.11,-.39,34.9,.7,.14,trim)
		part(front,"見切り",offset,20.58,-.39,34.9,.12,.15,brass)
		for _,x in (side == 1 and {-17.75,0,17.75} or {0,-17.75}) do
			part(front,"方立",x,12.48,0,1.2,24.96,1.2,wood,M.Wood,true)
			part(front,"飾り金物",x,7,-.63,.28,14,.09,brass)
			part(front,"根巻き",x,.75,0,1.28,1.5,1.28,steel)
		end
		sign(front,side)
		for _,x in {-8.875,8.875} do
			if kind == "bars" then
				bars(front,x)
			elseif kind == "fold" then
				accordion(front,x)
			else
				shutter(front,x,kind == "raised" and side == 1 and x > 0)
			end
		end
	end
end

for _,shop in built do
	for _,p in shop:GetDescendants() do
		if p:IsA("BasePart") then
			local cf = floor:ToObjectSpace(p.CFrame)
			for _,x in {-1,1} do
				for _,y in {-1,1} do
					for _,z in {-1,1} do
						local v = cf * (p.Size * Vector3.new(x,y,z)*.5)
						assert(math.abs(v.X) <= 54 and math.abs(v.Z) <= 54 and v.Y >= .749 and v.Y <= 25.75, p.Name)
					end
				end
			end
		end
	end
end
for _,shop in built do
	local old = unit:FindFirstChild(shop.Name)
	if old then old:Destroy() end
	shop.Parent = unit
end
return {shops=#built, parts=count, opening=gap}
