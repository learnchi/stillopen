-- Studio編集用。テーブル席1・2を移動した後の軽食コーナーに1台だけ追加する。
local unit = workspace.Unit_TJunction_foodcourt
local shop = unit["軽食コーナー"]
local floor = unit.Floor.CFrame * CFrame.new(0,.75,0)
local frame = floor * CFrame.new(-50.8,0,25) * CFrame.Angles(0,math.pi/2,0)
local function group(parent,name)
	local m = Instance.new("Model")
	m.Name,m.Parent = name,parent
	return m
end
local vm = group(nil,"うどん・そば自販機")
local old = shop:FindFirstChild(vm.Name)
assert(not old or old:GetAttribute("MachineId")=="Noodle01")
vm:SetAttribute("MachineId","Noodle01")
local shell = group(vm,"筐体")
local lit = group(vm,"ControlledLighting")
local payment = group(vm,"Payment")
local pickup = group(vm,"Pickup")
local M = Enum.Material
local cream,white,steel,black = "cfc6ab","e7e4d6","aaa99e","211f1c"
local function box(parent,name,x,y,z,w,h,d,color,material,solid)
	local p = Instance.new("Part")
	p.Name,p.Anchored,p.CanCollide,p.CanTouch = name,true,solid==true,false
	p.Size = Vector3.new(w,h,d)
	p.CFrame = frame*CFrame.new(x,y,z)
	p.Color,p.Material = Color3.fromHex(color),material or M.Metal
	p.Parent = parent
	return p
end
local function round(parent,name,x,y,z,length,diameter,color,vertical)
	local p = box(parent,name,x,y,z,length,diameter,diameter,color)
	p.Shape = Enum.PartType.Cylinder
	p.CFrame *= vertical and CFrame.Angles(0,0,math.pi/2) or CFrame.Angles(0,math.pi/2,0)
	return p
end
local function printLabel(p,id,u,v,w,h)
	local d = Instance.new("Decal")
	d.Texture,d.Face = "rbxassetid://"..id,Enum.NormalId.Back
	d.UVOffset,d.UVScale = Vector2.new(u,v),Vector2.new(w,h)
	d.Parent = p
	return d
end
local function marker(p,name,z)
	local a = Instance.new("Attachment")
	a.Name,a.Position,a.Parent = name,Vector3.new(0,0,z),p
end
local labels = "84482193899550"
for _,s in {-1,1} do
	for _,t in {-1,1} do
		round(shell,"脚",s*2.16,.27,t*1.25,.52,.22,"675846",true)
		round(shell,"脚ゴム",s*2.16,.05,t*1.25,.1,.29,black,true)
	end
end
local body = box(shell,"Body",0,4,-.25,5,7.08,2.9,cream,M.Metal,true)
vm.PrimaryPart = body
box(shell,"天板",0,7.55,0,5.06,.1,3.48,steel)
box(shell,"扉の左側",-.83,4,1.46,3.34,7.06,.52,white,nil,true)
box(shell,"化粧帯",-2.12,4.48,1.73,.63,4.96,.04,cream)
box(shell,"上帯",-.83,7.25,1.74,3.28,.47,.05,cream)
-- 取出口の奥行きを残し、右扉を上下に分ける。
box(shell,"右扉上",1.67,5.48,1.46,1.66,4.08,.52,cream,nil,true)
box(shell,"右扉下",1.67,1.56,1.46,1.66,2.18,.52,cream,nil,true)
for _,x in {1.015,2.325} do box(shell,"取出口脇",x,3.045,1.46,.35,.79,.52,cream) end
for _,x in {-2.46,.84,2.46} do
	box(shell,"アルミ縁",x,4,1.78,.075,7.13,.13,steel).Reflectance=.23
end
for _,y in {.52,2,6.99,7.53} do
	box(shell,"見切り",0,y,1.766,4.96,.046,.068,steel)
end
for _,s in {-1,1} do
	for j=0,7 do
		box(shell,"放熱スリット",s*2.508,.9+j*.11,-.53,.026,.047,1.54,"60564a")
	end
end
local screen = group(vm,"行灯")
box(screen,"銀縁",-.59,5.14,1.77,1.96,3.12,.12,steel)
box(screen,"黒枠",-.59,5.14,1.84,1.84,3.01,.06,black)
local sign = box(lit,"うどんそば",-.59,5.31,1.888,1.71,2.49,.052,"ffdf9e",M.Neon)
printLabel(sign,"89212021292142",0,0,1,1)
local lamp = Instance.new("SurfaceLight")
lamp.Face,lamp.Color,lamp.Angle = Enum.NormalId.Back,Color3.fromRGB(255,207,126),120
lamp.Range,lamp.Parent = 8,sign
-- 絵柄越しに乳白板の光を見せ、消灯時は印刷だけを残す。
sign:FindFirstChildOfClass("Decal").Transparency=.18
lamp.Brightness=1.15
local diffuser=Instance.new("Part")
diffuser.Name="行灯の拡散光"
diffuser.Size=Vector3.new(sign.Size.X*.94,sign.Size.Y*.96,.03)
diffuser.CFrame=sign.CFrame*CFrame.new(0,0,.68)
diffuser.Anchored,diffuser.Transparency,diffuser.CastShadow=true,1,false
diffuser.CanCollide,diffuser.CanTouch,diffuser.CanQuery=false,false,false
local fill=Instance.new("SurfaceLight")
fill.Face,fill.Angle=Enum.NormalId.Front,95
fill.Color,fill.Range,fill.Brightness=Color3.fromRGB(255,232,183),1.8,1.45
fill.Enabled,fill.Parent=lamp.Enabled,diffuser
diffuser.Parent=sign
box(screen,"ステンレス帯",-.59,3.91,1.89,1.81,.036,.04,steel)
box(screen,"銘板",-.55,3.79,1.89,.58,.11,.04,steel)
for j=1,2 do box(screen,"注意札",.087,3.62+j*.19,1.918,.31,.15,.04,cream) end

-- 選択ボタンは別々の対象。操作の登録や課金は行わない。
box(payment,"選択枠",1.36,5.43,1.76,.86,1.33,.08,steel)
box(payment,"選択盤",1.36,5.43,1.815,.8,1.26,.055,black)
box(payment,"残り時間窓",1.36,5.83,1.86,.64,.24,.05,"15252a",M.SmoothPlastic)
for i,key in {"Udon","Soba"} do
	local x=1.36+(i-1.5)*.385
	local button=box(lit,key.."Button",x,5.35,1.9,.35,.26,.14,"ffad40",M.Neon)
	button:SetAttribute("ItemId",key)
	button:SetAttribute("PriceYen",150)
	marker(button,"InteractionPoint",.13)
	printLabel(button,labels,(i-1)*.5+.008,.004,.484,.264)
	local price=box(payment,key.."Price",x,5.08,1.87,.35,.185,.065,white)
	printLabel(price,labels,(i-1)*.5+.008,.282,.484,.235)
	round(payment,"ランプ枠",x,5.575,1.86,.045,.09,steel)
end
box(payment,"硬貨枠",2.106,5.49,1.77,.54,2.08,.13,steel)
box(payment,"硬貨盤",2.106,5.49,1.849,.47,2,.06,black)
box(payment,"金額窓",2.106,6.25,1.89,.32,.155,.049,"154147",M.SmoothPlastic)
local slot=box(payment,"CoinSlot",2.106,5.66,1.895,.32,.12,.06,steel)
box(payment,"投入口",2.106,5.66,1.932,.24,.041,.021,black)
marker(slot,"CoinInput",.09)
round(payment,"返却レバー",2.106,5.36,1.96,.2,.18,steel)
for j=0,2 do box(payment,"使用硬貨",2.106,4.68+j*.17,1.89,.39,.123,.04,"345049") end
round(payment,"鍵穴",1.02,3.88,1.79,.18,.115,steel)
box(payment,"釣銭口",2.09,2.34,1.77,.48,.42,.13,black)
box(payment,"返却蓋",2.09,2.34,1.85,.38,.28,.04,steel)
box(pickup,"箸入れ枠",-.42,3.05,1.76,1.45,.58,.12,steel)
printLabel(box(pickup,"Chopsticks",-.42,3.05,1.84,1.37,.49,.05,black),labels,0,.53,1,.227)
box(pickup,"庫内",1.67,3.045,1.219,.96,.79,.038,black)
local tray=box(pickup,"Tray",1.67,2.67,1.54,1.04,.065,.68,steel)
marker(tray,"BowlSpawn",0)
tray.BowlSpawn.Position=Vector3.new(0,.04,0)
for _,x in {1.18,2.16} do box(pickup,"口枠",x,3.045,1.75,.06,.81,.14,"754431") end
local flap=box(pickup,"Flap",1.67,3.17,1.74,.93,.54,.07,"351e13")
printLabel(flap,labels,0,.77,1,.225)
marker(flap,"PickupPoint",.18)

-- 脚と放熱口は床側に残し、下扉の途中で筐体を延長する。
local extension = 2
local stretch = {Body=true, ["扉の左側"]=true, ["右扉下"]=true, ["アルミ縁"]=true}
local up = floor.UpVector * extension
for _,p in vm:GetDescendants() do
	if not p:IsA("BasePart") then continue end
	if p.Parent==shell and stretch[p.Name] then
		p.Size += Vector3.new(0,extension,0)
		p.CFrame += up*.5
	elseif floor:PointToObjectSpace(p.Position).Y > 1.85 then
		p.CFrame += up
	end
end
vm:SetAttribute("LowerExtension",extension)

local maxX=-54
for _,p in vm:GetDescendants() do
	if not p:IsA("BasePart") then continue end
	local c=floor:ToObjectSpace(p.ExtentsCFrame)
	local h=p.ExtentsSize/2
	local e=c.RightVector:Abs()*h.X+c.UpVector:Abs()*h.Y+c.LookVector:Abs()*h.Z
	local a,b=c.Position-e,c.Position+e
	assert(a.X>=-54 and b.X<=-16 and a.Z>=16 and b.Z<=42 and a.Y>=-.001 and b.Y<=25,p.Name)
	maxX=math.max(maxX,b.X)
end
for i=1,2 do
	for _,p in shop["客席"]["テーブル席"..i]:GetDescendants() do
		if not p:IsA("BasePart") then continue end
		local c=floor:ToObjectSpace(p.ExtentsCFrame)
		local h=p.ExtentsSize/2
		local e=c.RightVector:Abs()*h.X+c.UpVector:Abs()*h.Y+c.LookVector:Abs()*h.Z
		assert(c.Y-e.Y>8+extension or c.X-e.X>maxX+4,"先にテーブル席1・2を移動してください")
	end
end
if old then old:Destroy() end
vm.Parent=shop
return {vm:GetFullName(),tostring(vm:GetExtentsSize()),maxX}
