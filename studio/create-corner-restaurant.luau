-- Studio編集用。Floorの+Z側と+X側を入口にする。
local unit = workspace.Unit_Corner_restaurant
local old = unit:FindFirstChild("ファミリー食堂")
assert(not old or old:GetAttribute("Builder")=="FamilyDining")
local C,R,V = CFrame.new,CFrame.Angles,Vector3.new
local pi,M = math.pi,Enum.Material
local floor = unit.Floor.CFrame*C(0,.75,0)
local base = floor*C(0,.105,0)
local frame = base
local wood,metal,plastic,neon = M.Wood,M.Metal,M.SmoothPlastic,M.Neon
local dark,nut,gold,ivory,mint,teal = "41251f","77402d","b58d50","f1dfb5","58b4a5","29746f"
local function group(parent,name)
	local m=Instance.new("Model")
	m.Name,m.Parent=name,parent
	return m
end
local root=group(nil,"ファミリー食堂")
root:SetAttribute("Builder","FamilyDining")
local room=group(root,"内装")
local seats=group(root,"客席")
local function part(m,n,x,y,z,w,h,d,color,material,solid,rot)
	local p=Instance.new("Part")
	p.Name,p.Anchored,p.CanCollide,p.CanTouch=n,true,solid==true,false
	p.Size=V(w,h,d)
	p.CFrame=frame*C(x,y,z)*(rot or C())
	p.Material,p.Color=material or plastic,Color3.fromHex(color)
	p.CastShadow=solid==true
	p.Parent=m
	return p
end
local function round(m,n,x,y,z,h,d,color,material,axis)
	local rot=axis=="z" and R(0,pi/2,0) or axis=="x" and C() or R(0,0,pi/2)
	local p=part(m,n,x,y,z,h,d,d,color,material,false,rot)
	p.Shape=Enum.PartType.Cylinder
	return p
end
local function printFace(p,id)
	local d=Instance.new("Decal")
	d.Face,d.Texture,d.Parent=Enum.NormalId.Back,"rbxassetid://"..id,p
	return d
end
local function light(p,b,r)
	local l=Instance.new("PointLight")
	l.Color,l.Range,l.Brightness=Color3.fromRGB(255,217,164),r,b
	l.Parent=p
end
local function glass(m,x,y,z,w,h,d,solid)
	local g=part(m,"ガラス",x,y,z,w,h,d,"b2d7d1",M.Glass,solid)
	g.Transparency=.84
	return g
end

-- 石象嵌の上に薄く敷き、柱の四隅を避ける。
frame=floor
for _,v in {{0,0,84,84},{0,-46,84,8},{-46,0,8,84},{0,48,84,12},{48,0,12,84}} do
	local p=part(room,"赤絨毯",v[1],.065,v[2],v[3],.08,v[4],"91202b",M.Fabric,true)
	local t=Instance.new("Texture")
	t.Face,t.Texture=Enum.NormalId.Top,"rbxassetid://98793865989682"
	t.StudsPerTileU,t.StudsPerTileV=16,16
	t.OffsetStudsU,t.OffsetStudsV=v[1]-v[3]/2,v[2]-v[4]/2
	t.Parent=p
end
local dishes={"お子様セット","カレーライス","オムライス","ハンバーグ","ナポリタン","プリンとクリームソーダ"}
local yen={300,240,320,450,320}
local function sample(parent,i)
	local m=group(parent,dishes[i])
	local home=frame
	if i==6 then
		-- 銀の盆に二品を並べる。切り抜きはグラスと高杯の位置で分ける。
		part(m,"銀盆",0,.07,.1,4.94,.14,2.8,"a69a81",metal)
		for j,data in {{-.997,.055,.497,.63},{1.35,.552,.37,-.04}} do
			local x,u,w,z=table.unpack(data)
			local p=part(m,j==1 and "プリン" or "クリームソーダ",x,1.81,z,5.44*w,3.42,.018,ivory)
			p.Transparency=1
			local decal=printFace(p,"100852535274512")
			decal.UVOffset=Vector2.new(u,0)
			decal.UVScale=Vector2.new(w,1)
			round(m,"高台",x,.18,z-.19,.08,j==1 and 1.46 or 1.22,"c3bca9",metal)
		end
		return
	end
	m:SetAttribute("PriceYen",yen[i])
	-- 皿立てと金縁の磁器。上段は立て気味、下段は見下ろす角度に合わせる。
	local upper=i==1 or i==5
	local tilt=upper and -.65 or -.81
	local size=upper and 3.96 or 4.18
	part(m,"皿立て",0,.09,-.61,2.46,.18,2.82,dark,wood)
	for _,s in {-1,1} do
		part(m,"支え",s*.87,1.08,-1.38,.095,2.36,.11,gold,metal,false,R(-.21,0,0))
	end
	local dish=home*C(0,1.87,-.23)*R(tilt,0,0)
	frame=dish
	round(m,"糸底",0,0,-.21,.25,size*.65,"dbcead",plastic,"z")
	round(m,"白磁",0,0,-.05,.18,size*.965,"f5eddb",plastic,"z")
	round(m,"金縁",0,0,.052,.05,size*.984,gold,metal,"z")
	round(m,"見込み",0,0,.088,.035,size*.963,"fff4df",plastic,"z")
	-- 表面を帯に分けて中央にふくらみをつける。UVは元の一皿から連続して取る。
	local function rise(t)
		return .123+({.36,.21,.42,.33,.41})[i]*math.cos(t*pi)^2
	end
	for j=0,9 do
		local a,b=j/10-.5,(j+1)/10-.5
		local slope=(rise(b)-rise(a))/(size*.1)
		local p=part(m,"盛り付け",0,(a+b)*size/2,(rise(a)+rise(b))/2,
			size,size*.1*math.sqrt(1+slope*slope)+.002,.012,ivory,plastic,false,R(math.atan(slope),0,0))
		p.Transparency=1
		local d=printFace(p,i==5 and "133713442083688" or "130555172596119")
		local scale=i==5 and 1 or .5
		local u=i==5 and 0 or (i-1)%2*.5
		local v=i==5 and 0 or math.floor((i-1)/2)*.5
		d.UVScale=Vector2.new(scale-.002,scale*.1)
		d.UVOffset=Vector2.new(u+.001,v+(.5-b)*scale)
	end
	frame=home
	part(m,"札立て",1.12,.065,2.1,2.24,.13,.56,gold,metal)
	local card=part(m,"値札",1.12,.57,2.12,2.16,1.04,.055,ivory,plastic,false,R(-.23,0,0))
	if i==5 then
		printFace(card,"117356550690759")
	else
		local decal=printFace(card,"137359088094312")
		decal.UVScale=Vector2.new(.496,.329)
		decal.UVOffset=Vector2.new((i-1)%2*.5+.002,math.floor((i-1)/2)/3+.002)
	end
end

local function showcase(entrance,origin)
	local m=group(entrance,"食品サンプル")
	local lights=group(m,"ControlledLighting")
	frame=origin
	part(m,"台輪",0,1.06,0,17.2,2.12,5.9,nut,wood,true)
	part(m,"金帯",0,1.74,0,17.3,.16,6,gold,metal)
	part(m,"背板",0,6.27,-2.86,17.16,8.32,.22,dark,wood,true)
	part(m,"天蓋",0,10.55,0,17.5,.48,6.04,dark,wood,true)
	for _,s in {-1,1} do
		glass(m,8.5*s,6.22,0,.08,8.25,5.67,true)
		for _,t in {-1,1} do
			part(m,"真鍮枠",8.48*s,6.22,2.84*t,.17,8.25,.2,gold,metal)
		end
	end
	-- 透明な食品の絵柄がガラスの奥で消えないようにする。
	glass(m,0,6.22,2.88,16.85,8.25,.085,true).Material=plastic
	for row=0,1 do
		frame=origin
		local y=2.2+row*4.13
		part(m,"棚板",0,y,0,17,.18,5.73,ivory)
		part(m,"棚縁",0,y,2.96,17,.14,.095,gold,metal)
		local tube=part(lights,"蛍光管",0,y+3.85,1.55,16,.12,.26,"ffeabb",neon)
		light(tube,.77,10)
		for j=1,3 do
			frame=origin*C((j-2)*5.51,y+.095,-.15)
			sample(m,({2,3,4,5,1,6})[j+row*3])
		end
	end
end
for i=1,2 do
	local m=group(root,i==1 and "後側入口" or "右側入口")
	local lights=group(m,"ControlledLighting")
	local inset=i==2 and .42 or 0
	local door=base*R(0,(i-1)*pi/2,0)*C(0,0,49.5+inset)
	frame=door
	part(m,"欄間",0,19.34,0,84,10.98,.91,nut,wood,true)
	part(m,"鴨居",0,13.93,0,84,.68,1.34,dark,wood,true)
	for _,y in {14.49,23.98} do part(m,"金帯",0,y,.48,84,.15,.15,gold,metal) end
	part(m,"看板枠",0,19.25,.78,30.8,8.54,.88,gold,metal)
	printFace(part(lights,"ファミリー食堂",0,19.25,1.28,30.26,8.07,.19,"ffecca",neon),"74473487621794")
	for _,s in {-1,1} do
		for _,x in {8.5,19,30,41.5} do
			local behind = s==(i==1 and -1 or 1) and x==19
			part(m,"方立",s*x,behind and 12.28 or 6.87,0,.84,behind and 3.02 or 13.74,1.1,dark,wood,true)
		end
		local display=s==(i==1 and -1 or 1)
		local start=display and 26.4 or 8.5
		local center=s*(42+start)/2
		part(m,"腰板",center,1.6,0,42-start,3.2,.82,nut,wood,true)
		glass(m,center,8.37,0,42-start,10.34,.13,true)
		part(m,"下桟",center,3.2,0,42-start,.32,.78,dark,wood)
		part(m,"上桟",s*25.25,11.42,0,33.5,.32,.78,dark,wood)
		if display then
			glass(m,s*17.8,12.18,0,17.2,2.8,.13,true)
			part(m,"戸当り",s*9,5.39,0,.42,10.78,.78,dark,wood,true)
		end
		part(m,"引手",s*8.45,5,.67,.18,2.63,.32,gold,metal)
	end
	part(m,"沓摺",0,.034,0,16.2,.065,.72,gold,metal)
	-- ショーケースを開口の脇に置き、背面も木で仕上げる。
	showcase(m,door*C(i==1 and -17.8 or 17.8,0,1.38-inset))
end

-- 奥の二面。食堂から厨房へ続く扉は閉じたまま。
for i=1,2 do
	frame=base*R(0,(i-1)*pi/2,0)
	part(room,"腰壁",0,3.25,-49.63,84,6.5,.62,nut,wood,true)
	part(room,"織物壁紙",0,15.68,-49.8,84,18.3,.31,"d7c59f",M.Fabric)
	part(room,"笠木",0,6.57,-49.44,84,.31,.87,dark,wood)
	for j=-4,4 do
		part(room,"付け柱",j*10,12.4,-49.28,.57,24.8,.59,dark,wood)
		if j~=0 then
			part(room,"飾り金具",j*10,11.9,-48.9,.81,3.64,.33,gold,metal)
			local lamp=group(room,"ControlledLighting")
			round(lamp,"乳白ガラス",j*10,12,-48.4,2.78,1.14,"ffdca4",neon)
		end
	end
end
local kitchen=group(root,"厨房扉")
frame=base*C(0,0,-48.6)
part(kitchen,"額縁",0,6,0,11.6,12,.58,dark,wood,true)
local geo=game:GetService("GeometryService")
for _,s in {-1,1} do
	local x=s*2.67
	-- 扉と真鍮の環を同じ抜き型でくり抜く。裏板は額縁よりも客席側に置く。
	local cutter=round(nil,"窓の抜き型",x,8.24,.42,1,2.43,ivory,plastic,"z")
	local function bore(p)
		local cut=geo:SubtractAsync(p,{cutter},{SplitApart=false,CollisionFidelity=Enum.CollisionFidelity.Box})[1]
		cut.CFrame=p.CFrame
		cut.Name,cut.Anchored,cut.CanCollide,cut.CanTouch=p.Name,true,p.CanCollide,false
		cut.UsePartColor,cut.Color,cut.Material=true,p.Color,p.Material
		cut.Parent=kitchen
		p:Destroy()
		return cut
	end
	bore(part(nil,"自在扉",x,5.74,.36,5.27,11.43,.23,"84533b",wood,true))
	local rim=bore(round(nil,"丸窓枠",x,8.24,.491,.112,2.81,gold,metal,"z"))
	rim.Reflectance=.12
	cutter:Destroy()
	round(kitchen,"黒い裏板",x,8.24,.32,.045,2.433,"080909",plastic,"z")
	local pane=round(kitchen,"黒ガラス",x,8.24,.371,.05,2.427,"131a1b",M.Glass,"z")
	pane.Transparency=.27
	pane.Reflectance=.32
	for j=0,7 do
		local a=pi*j/4
		round(kitchen,"鋲",x+1.313*math.cos(a),8.24+1.313*math.sin(a),.55,.028,.065,"76542c",metal,"z")
	end
	part(kitchen,"蹴板",x,1.05,.51,5.12,1.94,.09,"968975",metal)
	part(kitchen,"押板",s*.91,4.92,.51,.8,2.55,.1,gold,metal)
end

-- ついたての両脇を通れるよう、脚も幅の内側に納める。
local screen=group(root,"厨房前のついたて")
frame=base*C(0,0,-39.5)
local function panel(name,x,y,z,w,h,d,col,solid)
	local p=part(screen,name,x,y,z,w,h,d,col,wood,solid)
	for _,face in {Enum.NormalId.Back,Enum.NormalId.Front} do
		local t=Instance.new("Texture")
		t.Texture,t.Face="rbxassetid://128678855047870",face
		t.StudsPerTileU,t.StudsPerTileV=8,6
		t.Transparency=.39
		t.Parent=p
	end
end
for _,s in {-1,1} do
	panel("脚",s*6.35,.18,0,.62,.36,3.12,dark,true)
	panel("柱",s*6.35,5.06,0,.5,9.52,.57,dark,true)
	part(screen,"根巻き",s*6.35,.68,0,.54,.66,.61,gold,metal)
end
panel("腰板",0,1.94,0,12.3,2.32,.34,nut,true)
panel("笠木",0,9.86,0,13.48,.33,.78,dark,true)
for _,y in {.85,3,7.61} do
	panel("横框",0,y,0,12.4,.33,.52,dark,true)
end
for j=-1,1 do
	local cloth=part(screen,"からし色の織布",j*4.06,5.3,0,4.06,4.4,.24,"c7a267",M.Fabric,true)
	if game:GetService("MaterialService"):FindFirstChild("WeatheredLinen") then cloth.MaterialVariant="WeatheredLinen" end
end
for _,x in {-2.03,2.03} do panel("中框",x,5.3,0,.21,4.45,.41,nut) end
for j=-10,10 do panel("縦格子",j*.57,8.73,0,.16,1.97,.26,dark) end
for _,s in {-1,1} do
	part(screen,"象嵌",0,2.69,s*.18,12.18,.075,.04,gold,metal)
	part(screen,"飾り帯",0,2.41,s*.18,12.18,.27,.04,teal)
end
frame=base

-- 食卓と青緑の合皮張りの椅子。長椅子の席と一人掛けの席を交ぜる。
-- 円柱のローカルXがカップの高さ方向。底を0.09stud残す。
local function hollowCup(blank)
	local cutter=blank:Clone()
	cutter.Size=V(.90,.866,.866)
	cutter.CFrame=blank.CFrame*C(.14,0,0)
	local cup=geo:SubtractAsync(blank,{cutter},{SplitApart=false,CollisionFidelity=Enum.CollisionFidelity.Box})[1]
	cup.Name,cup.CFrame=blank.Name,blank.CFrame
	cup.Anchored,cup.CanCollide,cup.CanTouch=true,false,false
	cup.UsePartColor,cup.Color,cup.Material=true,blank.Color,blank.Material
	cutter:Destroy()
	return cup
end
local cupTemplate
local function tableSet(index,x,z,booth)
	local m=group(seats,"テーブル席"..index)
	local origin=base*C(x,0,z)
	frame=origin
	for _,s in {-1,1} do
		part(m,"台脚",s*2.81,1.78,0,.74,3.56,.77,dark,wood,true)
		part(m,"足元",s*2.81,.18,0,1.21,.36,4.65,dark,wood,true)
	end
	part(m,"縁木",0,3.62,0,9.54,.46,5.87,dark,wood,true)
	part(m,"メラミン天板",0,3.88,0,9.31,.08,5.64,"e1d7ba")
	part(m,"ナプキン入れ",3.61,4.41,0,.76,.98,1.48,"aaa79b",metal)
	part(m,"紙ナプキン",3.61,5,0,.47,.31,1.26,"fff9ec")
	for j=-1,1,2 do
		round(m,"調味料",2.76,4.31,j*.42,.78,.55,j==1 and "74391f" or ivory)
		round(m,"蓋",2.76,4.77,j*.42,.14,.58,"aba496",metal)
	end
	if index%3==1 then
		round(m,"ソーサー",-2,3.98,1,.12,1.68,ivory)
		local blank=round(nil,"カップ",-2,4.42,1,.8,1,ivory)
		cupTemplate=cupTemplate or hollowCup(blank)
		local cup=cupTemplate:Clone()
		cup.CFrame,cup.Parent=blank.CFrame,m
		blank:Destroy()
		round(m,"飲み残し",-2,4.125,1,.03,.862,"49291d")
		round(m,"持ち手",-2.71,4.48,1,.13,.51,ivory,plastic,"z")
	end
	for _,s in {-1,1} do
		for j=1,booth and 1 or 2 do
			local w=booth and 10 or 3.96
			frame=origin*C(booth and 0 or (j-1.5)*4.67,0,s*(booth and 4.76 or 5.1))*R(0,s<0 and pi or 0,0)
			local chair=group(m,booth and "長椅子" or "椅子")
			if booth then
				part(chair,"台輪",0,.97,0,w,1.94,3.86,dark,wood,true)
			else
				for _,a in {-1,1} do
					for _,b in {-1,1} do part(chair,"脚",a*1.58,1,b*1.46,.31,2,.32,nut,wood,true) end
				end
			end
			part(chair,"座枠",0,1.97,0,w,.31,3.91,dark,wood,true)
			part(chair,"座面",0,2.31,0,w,.51,3.82,teal,plastic,true)
			part(chair,"背板",0,4.08,1.82,w,3.72,.43,nut,wood,true)
			part(chair,"背もたれ",0,4.27,1.5,w-.15,3.54,.51,mint,plastic,true)
			round(chair,"丸縁",0,6.01,1.5,w-.15,.51,mint,plastic,"x")
			local n=booth and 10 or 4
			for k=1,n-1 do part(chair,"縫い目",w*(k/n-.5),4.29,1.232,.046,3.49,.044,teal) end
		end
	end
	frame=origin
	local lights=group(m,"ControlledLighting")
	round(m,"吊り線",0,19.09,0,11.54,.081,dark)
	round(m,"口金",0,13.37,0,.62,.84,gold)
	round(m,"布笠",0,12.38,0,1.62,3.13,"be542d",M.Fabric)
	for _,y in {11.56,13.2} do round(m,"縁",0,y,0,.09,3.19,gold) end
	light(round(lights,"乳白カバー",0,11.47,0,.16,2.98,"ffe1a3",neon),1.1,20)
end
local index=0
for _,x in {-35,-18,18,35} do
	for _,z in {-35,-16.25,16.25,34} do
		index+=1
		tableSet(index,x,z,math.abs(x)>30)
	end
end

-- 合皮と布は既存のMaterialVariantを共用。擦れる場所を席ごとに変える。
local function ageFurniture(section)
	local variants=game:GetService("MaterialService")
	local function patch(p,name,cf,w,h,id,alpha)
		local mark=part(p,name,0,0,0,w,h,.01,ivory)
		mark.CFrame=p.CFrame*cf
		mark.Transparency=1
		mark.CanQuery=false
		local d=printFace(mark,id)
		d.Transparency=alpha
	end
	local function grain(p,face)
		local t=Instance.new("Texture")
		t.Name="古いニスの木目"
		t.Texture="rbxassetid://128678855047870"
		t.Face=Enum.NormalId[face]
		t.StudsPerTileU,t.StudsPerTileV=8.7,6.4
		t.OffsetStudsU=math.abs(p.Position.X+p.Position.Z)%8
		t.Transparency=.24
		t.Parent=p
	end
	for i=1,16 do
		local m=section["テーブル席"..i]
		local rng=Random.new(1975+i)
		for _,p in m:GetDescendants() do
			if not p:IsA("BasePart") then continue end
			local w=p.Size.X
			if p.Name=="座面" or p.Name=="背もたれ" or p.Name=="丸縁" then
				if variants:FindFirstChild("WornVinyl") then p.MaterialVariant="WornVinyl" end
				p.Color=p.Color:Lerp(Color3.fromHex("baa77a"),rng:NextNumber(.035,.18))
				local dx=rng:NextNumber(-.25,.25)*w
				if p.Name=="座面" then
					patch(p,"座面の擦れ",C(dx*.56,.266,-.56)*R(-pi/2,0,0),math.min(4.4,w*.89),2.4,"79571179437687",rng:NextNumber(.42,.69))
					if rng:NextNumber()<.48 then
						patch(p,"縁の破れ",C(dx,0,-1.918)*R(0,pi,0),rng:NextNumber(1.1,2.3),.47,"138980310773239",.11)
					end
				elseif p.Name=="背もたれ" then
					patch(p,"背の擦れ",C(dx*.6,rng:NextNumber(-.65,.55),-.268)*R(0,pi,0),math.min(w*.88,4.1),1.83,"79571179437687",.65)
					if rng:NextNumber()<.31 then
						patch(p,"合皮の裂け",C(dx,1.39,-.275)*R(0,pi,rng:NextNumber(-.2,.2)),1.58,.52,"138980310773239",.14)
					end
				end
			elseif p.Name=="布笠" then
				if variants:FindFirstChild("WeatheredLinen") then p.MaterialVariant="WeatheredLinen" end
				p.Color=Color3.fromHex(({"b95a35","af5839","c1663a"})[i%3+1])
				for _,face in {"Front","Back","Top","Bottom"} do
					local d=printFace(p,"11254907942")
					d.Face=Enum.NormalId[face]
					d.Name="布の擦れ"
					d.Transparency=rng:NextNumber(.61,.81)
				end
			elseif p.Material==wood then
				for _,face in {"Front","Back","Left","Right"} do grain(p,face) end
				if p.Name=="背板" or p.Name=="縁木" then grain(p,"Top") end
			end
		end
	end
end
ageFurniture(seats)
-- 合皮の傷を半数の席に絞り、残りは軽い色あせと張り替え直後の席に分ける。
local chairs={}
for i=1,16 do
	local row={}
	for _,m in seats["テーブル席"..i]:GetChildren() do
		if m:IsA("Model") and m:FindFirstChild("座面") then table.insert(row,m) end
	end
	local function key(m)
		local v=unit.Floor.CFrame:PointToObjectSpace(m["座面"].Position)
		return math.round(v.Z*10)*10000+math.round(v.X*10)
	end
	table.sort(row,function(a,b) return key(a)<key(b) end)
	for _,m in row do table.insert(chairs,m) end
end
local order=table.clone(chairs)
local random=Random.new(1999)
for i=#order,2,-1 do
	local j=random:NextInteger(1,i)
	order[i],order[j]=order[j],order[i]
end
local marks={["座面の擦れ"]=true,["背の擦れ"]=true,["縁の破れ"]=true,["合皮の裂け"]=true}
for i,m in order do
	local worn=i<=#order/2
	local fresh=i>#order-6
	for _,p in m:GetDescendants() do
		if not p:IsA("BasePart") then continue end
		if marks[p.Name] then
			if worn then
				local d=p:FindFirstChildOfClass("Decal")
				d.Transparency=(1+d.Transparency)/2
			else
				p:Destroy()
			end
		elseif p.Name=="座面" or p.Name=="背もたれ" or p.Name=="丸縁" then
			local original=Color3.fromHex(p.Name=="座面" and teal or mint)
			p.Color=original:Lerp(p.Color,fresh and 0 or (worn and .5 or .32))
			if not worn then p.MaterialVariant="" end
		end
	end
end

-- 入口から中央へ幅16studのL字通路を確保。両側の天井器具とブレーカーの占有範囲を除外する。
local function bounds(p)
	local cf=floor:ToObjectSpace(p.ExtentsCFrame)
	local h=p.ExtentsSize*.5
	local e=cf.RightVector:Abs()*h.X+cf.UpVector:Abs()*h.Y+cf.LookVector:Abs()*h.Z
	return cf.Position-e,cf.Position+e
end
local function overlaps(a,b,c,d)
	return a.X<d.X and b.X>c.X and a.Z<d.Z and b.Z>c.Z and a.Y<d.Y and b.Y>c.Y
end
local blocked={}
for _,p in unit:GetDescendants() do
	if p:IsA("BasePart") and (not old or not p:IsDescendantOf(old)) and
		(p:FindFirstAncestor("BreakerPanel") or p:FindFirstAncestor("Speaker") or p.Name=="CeilingVent" or p.Name=="ControlledLighting") then
		local a,b=bounds(p)
		table.insert(blocked,{a,b,p.Name})
	end
end
local count=0
for _,p in root:GetDescendants() do
	if p:IsA("Light") or (p:IsA("BasePart") and p.Material==neon) then assert(p:FindFirstAncestor("ControlledLighting")) end
	if not p:IsA("BasePart") then continue end
	local a,b=bounds(p)
	local id=p:GetFullName()
	assert(a.X>=-50.001 and a.Z>=-50.001 and b.X<=54.001 and b.Z<=54.001 and a.Y>=0 and b.Y<=25.001,id.." "..tostring(a).." "..tostring(b))
	assert(not ((a.X< -42.001 or b.X>42.001) and (a.Z< -42.001 or b.Z>42.001)),id.." 柱")
	if p.CanCollide and b.Y>.2 and a.Y<10 then
		assert(not overlaps(a,b,V(-8,0,-8),V(8,10,54)) and not overlaps(a,b,V(-8,0,-8),V(54,10,8)),id.." 通路")
	end
	if p.Name~="赤絨毯" then
		for _,v in blocked do assert(not overlaps(a,b,v[1],v[2]),id.." "..v[3]) end
	end
	count+=1
end
if old then old:Destroy() end
root.Parent=unit
return {tables=index,parts=count,shop=root:GetFullName()}
