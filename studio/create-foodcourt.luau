-- Unit_TJunction_foodcourt の編集モード用。床の上を高さ0とする。
local unit=workspace.Unit_TJunction_foodcourt
local old=unit:FindFirstChild("軽食コーナー")
assert(not old or old:GetAttribute("Builder")=="SnackBar")
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local floor=unit.Floor.CFrame*C(0,.75,0)
local frame=floor
local rng=Random.new(1975)
local mat=Enum.Material
local steel,wood,glow,plastic=mat.Metal,mat.Wood,mat.Neon,mat.SmoothPlastic
local ivory,red,trim,chrome,dark,green="e2d4ac","aa3424","877658","b2b0a1","35312b","315e55"
local function group(parent,name)
	local m=Instance.new("Model")
	m.Name=name
	m.Parent=parent
	return m
end
local root=group(nil,"軽食コーナー")
root:SetAttribute("Builder","SnackBar")
local lights=group(root,"ControlledLighting")
local function part(m,n,x,y,z,w,h,d,col,mt,solid,rot,shape)
	local p=Instance.new("Part")
	p.Name=n
	p.Shape=shape or Enum.PartType.Block
	p.Size=V(w,h,d)
	p.CFrame=frame*C(x,y,z)*(rot or C())
	p.Anchored=true
	p.CanCollide=solid==true
	p.CanTouch=false
	p.CanQuery=p.CanCollide
	p.CastShadow=p.CanCollide
	p.Color=Color3.fromHex(col)
	p.Material=mt or plastic
	p.Parent=m
	return p
end
local function cyl(m,n,x,y,z,h,d,col,axis,mt,solid)
	local rot=if axis=="x" then C() elseif axis=="z" then R(0,pi/2,0) else R(0,0,pi/2)
	return part(m,n,x,y,z,h,d,d,col,mt or steel,solid,rot,Enum.PartType.Cylinder)
end
local function ball(m,n,pos,d,col,mt)
	return part(m,n,pos.X,pos.Y,pos.Z,d,d,d,col,mt,false,nil,Enum.PartType.Ball)
end
local function bar(m,n,a,b,d,col,mt)
	local pos=(a+b)/2
	local axis=(b-a).Unit
	local up=if math.abs(axis.Y)>.95 then V(0,0,1) else V(0,1,0)
	local rot=CFrame.fromMatrix(Vector3.zero,axis,up:Cross(axis).Unit)
	return part(m,n,pos.X,pos.Y,pos.Z,(b-a).Magnitude,d,d,col,mt or steel,false,rot,Enum.PartType.Cylinder)
end
local function printFace(p,id,side,fade,tint)
	local d=Instance.new("Decal")
	d.Texture="rbxassetid://"..id
	d.Face=Enum.NormalId[side or "Back"]
	d.Transparency=fade or 0
	d.Color3=Color3.fromHex(tint or "ffffff")
	d.Parent=p
	return d
end
local function wear(p,side,fade)
	return printFace(p,"127637967312446",side,fade,"b0804d")
end
local function light(p,power,range,wide)
	local l=Instance.new(wide and "SurfaceLight" or "PointLight")
	if wide then l.Face=Enum.NormalId.Bottom l.Angle=137 end
	l.Range=range
	l.Brightness=power
	l.Color=Color3.fromRGB(255,226,175)
	l.Parent=p
end
local facade=group(root,"店構え")
local counter=group(root,"受け渡しカウンター")
local kitchen=group(root,"厨房")
local menu=group(root,"手書きの短冊")
local seating=group(root,"客席")
-- 深い軒と電飾看板
part(facade,"下がり壁",0,20.6,-28.6,82,8.8,3.6,ivory,mat.Concrete,true)
part(facade,"軒天",0,16.27,-29,83,.68,9.4,"c3a776",wood,true)
part(facade,"朱色の鼻隠し",0,16.47,-24.26,83,1.25,.42,red,steel,true)
part(facade,"金縁",0,15.87,-24,83,.105,.12,"b79453",steel)
for _,k in {-1,1} do
	part(facade,"袖壁",40.8*k,12.5,-37.2,1.18,25,25.4,"caba94",mat.Concrete,true)
	part(facade,"見切り",40.8*k,7.92,-24.49,1.23,15.84,.29,red,steel)
	for j=0,2 do
		part(facade,"飾り帯",k*28.2,19.55+j*.44,-26.76,24.4,.23,.12,({red,"d68131","c29d49"})[j+1])
	end
end
part(facade,"看板枠",0,20.74,-26.08,31.1,7.86,1.68,trim,steel,true)
local sign=part(lights,"軽食コーナー",0,20.74,-25.19,30.52,7.35,.17,"fff0c0",glow)
printFace(sign,"122232807729401","Back",.045,"f2e8cc")
for x=-36,36,9 do
	cyl(facade,"埋込枠",x,15.88,-25.57,.18,1.48,trim)
	cyl(lights,"ダウンライト",x,15.75,-25.57,.15,1.13,"ffdf99",nil,glow)
end
for _,x in {-28,0,28} do
	local tube=part(lights,"蛍光灯",x,15.8,-30.8,12,.22,1.1,"fff1cd",glow)
	light(tube,1.45,23,true)
end
local names={"ラーメン","かけそば","かけうどん","焼きそば","たこ焼き（6個）","カレーライス","ソフトクリーム","クリームソーダ","ジュース","コーヒー","ホットドッグ"}
local prices={200,180,180,180,100,250,100,200,120,150,150}
-- menu-11.png の短冊ごとの境界。隣の札の印刷を除くため両端を4pxずつ空ける。
local edges={0,197,382,566,745,915,1088,1259,1432,1610,1787,1961}
-- 同じ短冊画像のソフトクリームとホットドッグから赤い数字だけを流用。
local function priceStrip(paper,i)
	local source=({[5]=7,[10]=11})[i]
	if not source then return end
	local h=paper.Size.Y
	local strip=Instance.new("Part")
	strip.Name="価格表示"
	strip.Anchored,strip.CanCollide,strip.CanTouch,strip.CanQuery=true,false,false,false
	strip.CastShadow=false
	strip.Size=V(paper.Size.X,h*.142,.012)
	strip.CFrame=paper.CFrame*C(0,-h*.405,paper.Size.Z/2+.006)
	strip.Color=paper.Color
	local d=printFace(strip,"91798394096937")
	d.UVScale=Vector2.new((edges[source+1]-edges[source]-8)/1961,.142)
	d.UVOffset=Vector2.new((edges[source]+4)/1961,.834)
	strip.Parent=paper
end
cyl(menu,"吊り棒",0,15.39,-25,35,.11,trim,"x")
for _,x in {-17,17} do cyl(menu,"吊り金具",x,15.68,-25,.61,.1,trim) end
for i,name in names do
	local x=(i-6)*3.14
	local h=rng:NextNumber(7.22,7.74)*.8
	frame=floor*C(x,15.13,-25)*R(0,rng:NextNumber(-.09,.09),rng:NextNumber(-.044,.044))
	local paper=part(menu,name,0,-h/2,0,1.88,h,.045,"f7eaca")
	paper:SetAttribute("PriceYen",prices[i])
	local d=printFace(paper,"91798394096937")
	d.UVScale=Vector2.new((edges[i+1]-edges[i]-8)/1961,.99)
	d.UVOffset=Vector2.new((edges[i]+4)/1961,.005)
	priceStrip(paper,i)
	part(menu,"クリップ",0,.095,.04,.34,.43,.125,trim,steel)
	frame=floor
end
-- 曲線模様は一枚の型から複製
part(counter,"台輪",0,.35,-29,71.8,.7,5.18,dark,steel,true)
part(counter,"化粧板",0,2.22,-29,72,3.68,5.6,"d6b785",nil,true)
part(counter,"ステンレス天板",0,4.15,-29,72.6,.31,6.1,chrome,steel,true).Reflectance=.13
part(counter,"前縁",0,4.04,-25.92,72.6,.24,.14,trim,steel)
local panel=part(nil,"赤い曲線",0,2.22,-26.14,5.91,3.51,.09,red)
local cutter=cyl(nil,"型",2.97,-2.1,-26.14,1,12.4,red,"z")
local curve=game:GetService("GeometryService"):SubtractAsync(panel,{cutter},{SplitApart=false})[1]
local offset=panel.CFrame:ToObjectSpace(curve.CFrame)
panel:Destroy()
cutter:Destroy()
for i=0,11 do
	local x=-33+i*6
	local p=curve:Clone()
	p.Name="赤い曲線"
	p.CFrame=floor*C(x,2.22,-26.14)*offset
	p.UsePartColor=true
	p.Color=Color3.fromHex(red)
	p.Anchored=true
	p.CanCollide=false
	p.CanTouch=false
	p.CanQuery=false
	p.Parent=counter
	part(counter,"見切り",x-2.97,2.22,-26.075,.09,3.56,.12,trim,steel)
end
curve:Destroy()
-- 調理台と壁面の白タイル
local back=part(kitchen,"タイル壁",0,12.5,-49.76,80.4,25,.38,"dbd5b9",nil,true)
wear(back,"Back",.85)
for i=-19,19 do part(kitchen,"目地",i*2,8,-49.55,.043,16,.04,"999378") end
for i=1,8 do part(kitchen,"目地",0,i*2,-49.54,80,.044,.04,"999378") end
for _,x in {-28,-10,9,28} do
	part(kitchen,"照明器具",x,23.7,-41,13,.5,1.9,chrome,steel)
	for _,k in {-1,1} do cyl(kitchen,"吊り金具",x+k*4,24.44,-41,1.1,.1,trim) end
	light(part(lights,"厨房灯",x,23.38,-41,12,.26,1.47,"fff4dc",glow),1.55,27,true)
end
local bench=group(kitchen,"作業台")
part(bench,"流し台",1,2.1,-46,56,4.2,6.7,"87877c",steel,true)
part(bench,"調理面",1,4.24,-46,56.4,.22,7,chrome,steel,true)
for i=0,11 do
	local x=-24.6+i*4.65
	part(bench,"戸",x,2.24,-42.59,4.57,3.6,.14,"9b9c8f",steel)
	part(bench,"引手",x,3.59,-42.45,1.36,.155,.24,dark,steel)
end
local hood=group(kitchen,"排気フード")
for _,x in {-16,3} do
	part(hood,"ダクト",x,20,-46.5,7.2,10,5.7,"827f6e",steel,true)
	local p=part(hood,"ステンレスフード",x,14.65,-45,18.96,4.55,8.78,"aaa99a",steel,true)
	wear(p,"Back",.73)
	part(hood,"油受け",x,12.34,-45,19,.34,9.13,trim,steel)
	for j=-5,5 do part(hood,"吸込口",x+j*1.5,12.14,-44,1.24,.08,5.8,dark,steel) end
end
for _,x in {-21,-15,-9} do
	cyl(bench,"五徳",x,4.52,-45.8,.36,4.3,dark)
	cyl(bench,"寸胴鍋",x,6,-45.8,2.72,3.9,chrome)
	cyl(bench,"鍋蓋",x,7.41,-45.8,.19,4.2,"d1c9b4")
	cyl(bench,"つまみ",x,7.68,-45.8,.41,.67,dark)
	for _,k in {-1,1} do part(bench,"把手",x+k*2.16,6.87,-45.8,.65,.24,1.03,trim,steel) end
end
part(bench,"焼きそば鉄板",.55,4.56,-45.72,10,.46,5.45,dark,steel)
for _,x in {-1,1} do
	part(bench,"へら",x,4.82,-44.6,1.12,.05,1.27,chrome,steel)
	part(bench,"柄",x,4.9,-43.37,.38,.18,1.37,"6e4125",wood)
end
part(bench,"たこ焼き器",9.64,4.67,-45.44,6.64,.74,4.3,"4b3931",steel)
for i=-3,3 do for j=-2,2 do
	cyl(bench,"焼き穴",9.64+i*.88,5.05,-45.44+j*.8,.044,.68,"211c16")
end end
local function stack(m,x,y,z,count)
	for i=1,count do
		cyl(m,"丼",x,y+.27+(i-1)*.22,z,.45,1.79,"ede3bf",nil,plastic)
		cyl(m,"藍線",x,y+.47+(i-1)*.22,z,.065,1.84,"395b6e",nil,plastic)
	end
end
for _,x in {16,20,24,28} do
	stack(bench,x,4.36,-45,6)
	stack(bench,x,9.05,-48,4)
end
part(bench,"吊り棚",22,8.89,-48,17,.3,3,chrome,steel,true)
for _,x in {15,29} do bar(bench,"棚受",V(x,7.04,-49.54),V(x,8.8,-46.75),.15,trim) end
local fridge=group(kitchen,"業務用冷蔵庫")
part(fridge,"本体",-34,7,-45,10.5,14,8,trim,steel,true)
for _,k in {-1,1} do
	local x=-34+k*2.56
	wear(part(fridge,"扉",x,6.52,-40.85,5.04,12.53,.43,"c0bba5",steel,true),"Back",.83)
	cyl(fridge,"取手",-34+k*.61,7,-40.43,4,.29,chrome)
end
for i=1,4 do part(fridge,"排熱口",-34,12.9+i*.23,-40.97,9.6,.1,.1,dark) end
local machine=group(kitchen,"ソフトクリームサーバー")
part(machine,"本体",34.6,6,-45,8,12,7,ivory,steel,true)
part(machine,"前板",34.6,8.87,-41.33,7.58,5.2,.47,chrome,steel)
part(machine,"受皿",34.6,4.4,-40.54,7.8,.38,2.47,trim,steel)
for i=-1,1 do
	local x=34.6+i*1.65
	cyl(machine,"口金",x,6.86,-40.8,1.36,.52,trim)
	cyl(machine,"軸",x,7.5,-40.94,.91,.71,chrome,"z")
	bar(machine,"レバー",V(x,7.5,-40.5),V(x,9.16,-39.92),.2,dark)
	ball(machine,"握り",V(x,9.16,-39.92),.6,red)
end
-- レジ、トレー、保温ポット、調味料
local register=group(counter,"機械式レジ")
part(register,"引き出し",-19,4.89,-28.6,5.76,1.15,4.24,"75644f",steel,true)
part(register,"レジ",-19,6.11,-28.41,5.27,1.69,3.47,"c3b895",nil,true)
part(register,"表示枠",-19,7.37,-27.85,4.83,1.08,1.88,ivory,nil,true)
part(register,"表示窓",-19,7.41,-26.88,4.1,.72,.13,"262f29")
for i=0,3 do part(register,"数字車",-20.32+i*.86,7.42,-26.8,.46,.47,.04,"585449") end
for i=0,6 do for j=0,2 do
	part(register,"キー",-21+i*.62,7.02,-30.12+j*.47,.46,.27,.34,i==6 and red or dark)
end end
cyl(register,"レジロール",-22.69,5.19,-28.6,1.72,1.09,"f1e6c9",nil,plastic)
for i=0,7 do part(counter,"返却トレー",-30,4.4+i*.13,-29.5,6.2,.16,4.18,i%2==0 and "843b24" or "693220") end
for _,x in {-8,3,17} do
	cyl(counter,"割り箸入れ",x,5.09,-27,1.61,1.29,"883821",nil,plastic)
	for i=1,10 do
		local angle=i*2.4
		cyl(counter,"割り箸",x+.45*math.cos(angle),6.21,-27+.45*math.sin(angle),rng:NextNumber(1.52,2.07),.117,"e8c590",nil,wood)
	end
end
for _,x in {9,11} do
	cyl(counter,"卓上ポット",x,5.86,-29.5,3.1,1.85,ivory,nil,plastic)
	cyl(counter,"蓋",x,7.45,-29.5,.25,1.94,green)
	cyl(counter,"注ぎ口",x,6.97,-28.33,.83,.33,trim,"z")
end
for i=0,2 do
	local x=23+i*3.54
	part(counter,"ドリンク台",x,4.99,-29,3.38,1.32,3.29,ivory,steel,true)
	cyl(counter,"ジュース",x,7.38,-29,3.65,3.12,({"df8521","be4634","8ea341"})[i+1],nil,plastic)
	cyl(counter,"透明タンク",x,7.63,-29,4.27,3.25,"ebe6cc",nil,plastic).Transparency=.78
	cyl(counter,"ふた",x,9.86,-29,.29,3.32,ivory)
	cyl(counter,"コック",x,6.13,-27.29,.85,.45,trim,"z")
	part(counter,"レバー",x,6.42,-26.93,.2,.84,.17,dark)
end
-- 通路から見える入口脇の樹脂製ソフトクリーム灯
local ice=group(root,"ソフトクリーム行灯")
local lit=group(ice,"ControlledLighting")
frame=floor*C(35,0,-20.6)
cyl(ice,"ゴム脚",0,.17,0,.34,5.92,dark,nil,nil,true)
local foot=cyl(ice,"鉄台",0,.73,0,.98,5.63,"a83721",nil,steel,true)
for _,face in {"Back","Front","Top","Bottom"} do wear(foot,face,.24) end
cyl(ice,"台座",0,1.26,0,.12,5.74,trim)
cyl(ice,"支柱",0,2.96,0,3.43,1.1,"938269",nil,steel,true)
cyl(ice,"当たり判定",0,6.2,0,10.6,4.55,dark,nil,nil,true).Transparency=1
for i=0,22 do
	local p=cyl(ice,"ワッフル",0,2.17+i*.222,0,.253,1.37+i*.159,"ce873a",nil,plastic)
	if i%4==0 then wear(p,"Back",.61) end
end
local function conePoint(i,k,j)
	local a=i*pi/5+k*j*.167
	local r=.79+j*.433
	return V(r*math.cos(a),2.28+j*1.201,r*math.sin(a))
end
for i=0,9 do for _,k in {-1,1} do
	for j=0,3 do bar(ice,"格子",conePoint(i,k,j),conePoint(i,k,j+1),.097,"9f5b26",plastic) end
end end
for _,y in {6.8,7.29} do
	local band=cyl(ice,"コーンの縁",0,y,0,.43,5.47,"e4a04d",nil,plastic)
	for _,side in {"Front","Back","Top","Bottom"} do wear(band,side,.39) end
end
local core=cyl(lit,"電球",0,8.52,0,2.68,4.19,"ffe2a0",nil,glow)
light(core,.89,13,false)
local prev
for i=0,68 do
	local t=i/68
	local a=t*7.7*pi
	local radius=2.06*(1-t^1.53)
	local pos=V(radius*math.cos(a)+.83*t^13,7.67+t*6.08+1.01*t^15,radius*math.sin(a))
	local d=2.1-.44*t-1.55*t^10
	local col=if t<.24 then "f2d394" elseif t<.53 then "ffe2a4" else "fff0c2"
	if prev then bar(lit,"クリーム",prev,pos,d,col,glow) end
	local scoop=ball(lit,"渦巻き",pos,d,col,glow)
	if i%2==0 then
		wear(scoop,"Back",.46)
		wear(scoop,"Front",.51)
	end
	-- 巻きの表面に樹脂の変色と小さな茶色い斑点
	if i<53 and i%3==0 then
		for j=1,3 do
			local q=a+rng:NextNumber(-.29,.29)
			local dy=rng:NextNumber(-.4,.22)
			local patch=pos+V(math.cos(q),dy,math.sin(q)).Unit*(d*.487)
			ball(ice,"茶染み",patch,rng:NextNumber(.075,.205),"885a2e",plastic).Transparency=.32
		end
	end
	prev=pos
end
frame=floor
-- 成形プラスチックの椅子と金属製の脚
local function chair(parent,base,index,color)
	local m=group(parent,"椅子")
	frame=base*R(0,index*pi/2,0)*C(0,0,-5.77-rng:NextNumber(-.29,.56))*R(0,rng:NextNumber(-.12,.12),0)
	for _,k in {-1,1} do
		for _,j in {-1,1} do
			local foot=V(1.48*k,.12,1.47*j)
			bar(m,"脚",foot,V(1.16*k,2.17,1.13*j),.166,chrome)
			cyl(m,"脚ゴム",foot.X,.098,foot.Z,.193,.237,dark)
		end
		bar(m,"背支柱",V(1.28*k,1.99,-1.18),V(1.31*k,4.83,-1.89),.165,chrome)
	end
	part(m,"座面",0,2.32,0,3.69,.43,3.35,color,nil,true)
	cyl(m,"丸縁",0,2.32,1.64,3.69,.43,color,"x",plastic)
	local backrest=part(m,"背もたれ",0,4.36,-1.64,3.67,2.09,.37,color,nil,true,R(-.205,0,0))
	printFace(backrest,"11254907942","Front",.84,"bb996b")
	cyl(m,"丸縁",0,5.36,-1.85,3.65,.37,color,"x",plastic)
	for _,k in {-1,1} do cyl(m,"ビス",k*1.29,4.45,-1.44,.086,.178,chrome,"z") end
end
local function tableSet(x,z,idx)
	local base=floor*C(x,0,z)
	frame=base
	local m=group(seating,"テーブル席"..idx)
	cyl(m,"台座",0,.16,0,.32,4.65,"625a4b",nil,steel,true)
	cyl(m,"脚",0,1.86,0,3.19,.83,chrome,nil,steel,true)
	cyl(m,"巻き縁",0,3.52,0,.41,8.12,"795035",nil,plastic,true)
	local top=cyl(m,"メラミン天板",0,3.745,0,.15,8.02,"ded3ae",nil,plastic,true)
	printFace(top,"11254907942","Right",.83,"ae8456")
	part(m,"紙ナプキン入れ",.77,4.41,.35,1.23,1.17,.68,chrome,steel)
	part(m,"ナプキン",.77,5.12,.35,1.07,.31,.29,"fff3d5")
	for j=0,1 do
		cyl(m,"調味料",-.44-j*.63,4.25,.39,.88,.57,j==0 and "9c3a20" or "e1c891",nil,plastic)
		cyl(m,"キャップ",-.44-j*.63,4.76,.39,.16,.47,chrome)
	end
	if idx==2 or idx==6 then
		part(m,"残された盆",0,3.91,-1.96,4.35,.17,2.54,"973824")
		cyl(m,"紙コップ",1.22,4.6,-1.98,1.24,.91,"f6e6c4",nil,plastic)
		cyl(m,"飲み残し",1.22,5.227,-1.98,.037,.78,"472913")
		for j=0,1 do cyl(m,"割り箸",-.7,4.05,-1.7-j*.17,2.39,.091,"dec08e","x",wood) end
	end
	local palette={"be502b","c78427","7a8e65"}
	for i=0,3 do chair(m,base,i,palette[1+(idx+i%2)%3]) end
	frame=base
	local pendant=group(m,"ControlledLighting")
	cyl(m,"吊りコード",0,20,0,10,.09,dark)
	cyl(m,"ソケット",0,15.41,0,.88,.75,trim)
	for j=0,4 do cyl(m,"傘",0,15.07-.18*j,0,.22,1.32+.69*j,red) end
	cyl(m,"傘の縁",0,14.27,0,.11,4.18,ivory)
	local bulb=ball(pendant,"電球",V(0,14,0),1.22,"ffe3ad",glow)
	light(bulb,.88,18,false)
	frame=floor
end
for i,k in {-1,1} do
	tableSet(25*k,25,3*i-2)
	tableSet(44*k,25,3*i-1)
	tableSet(25*k,44,3*i)
end
-- 座面の左右の縁だけを不規則に欠く。中央と前の丸縁、脚は残す。
local chips={
	{1,"Z",-1,1,.65,.32},
	{2,"X",1,-1,-.43,.23},
	{4,"X",-1,1,.19,.28},
	{6,"Z",1,-1,.91,.36},
}
local replacements={}
for _,spec in chips do
	local idx,axis,direction,k,z,depth=table.unpack(spec)
	local t=seating["テーブル席"..idx]
	local seat
	for _,item in t:GetChildren() do
		if item.Name=="椅子" then
			local offset=floor:VectorToObjectSpace(item["座面"].Position-t["メラミン天板"].Position)
			if offset[axis]*direction>4 then seat=item["座面"] end
		end
	end
	assert(seat and seat:IsA("Part"))
	local function cutter(x,y,d,w,h,l,a)
		local p=Instance.new("Part")
		p.Size=V(w,h,l)
		p.CFrame=seat.CFrame*C(k*(seat.Size.X/2+x),y,z+d)*R(0,k*a,k*.18)
		return p
	end
	local tools={cutter(.085,.05,0,depth*1.85,1,.52,.61),
		cutter(.038,.18,.29,depth*1.1,.36,.34,-.37)}
	local pieces=game:GetService("GeometryService"):SubtractAsync(seat,tools,{SplitApart=false})
	for _,v in tools do v:Destroy() end
	assert(#pieces==1)
	local p=pieces[1]
	p.Name=seat.Name
	p.Color=seat.Color
	p.Material=seat.Material
	p.UsePartColor=true
	p.Anchored=true
	p.CanCollide=seat.CanCollide
	p.CanTouch=seat.CanTouch
	p.CanQuery=seat.CanQuery
	p:SetAttribute("Chipped",true)
	replacements[seat]=p
end
for seat,p in replacements do
	p.Parent=seat.Parent
	seat:Destroy()
end

-- 休憩所の灰皿と同じ色と反射率。細い金具は色と光沢だけで仕上げる。
local steelFaces={
	["紙ナプキン入れ"]={"Front","Back","Left","Right","Top"},
	["ステンレス天板"]={"Top","Back"},["調理面"]={"Top"},
	["寸胴鍋"]={"Back","Front","Top","Bottom"},["前板"]={"Back"},
	["吊り棚"]={"Top","Back"},
}
for _,p in root:GetDescendants() do
	if not p:IsA("BasePart") or p.Material~=steel or p.Color~=Color3.fromHex(chrome) then continue end
	if p.Name=="照明器具" then continue end
	p.Color=Color3.fromHex("a4a59f")
	p.Reflectance=.18
	local faces=steelFaces[p.Name]
	if p.Name=="脚" and p.Parent.Parent==seating then
		faces={"Front","Back","Top","Bottom"}
	end
	for _,face in faces or {} do
		printFace(p,"11254907942",face,.865,"a4a199").Name="擦れ"
	end
end
-- 客席や既設の行灯を動かさずに、カウンター側だけを飾る。
local decor=group(root,"のぼりと赤提灯")
local flags=group(decor,"のぼり")
local lanterns=group(decor,"赤提灯")
local dishes={"うどん","そば","ラーメン","たこ焼"}
local function panelPrint(p,id,face,u,w)
	local d=printFace(p,id,face)
	d.UVOffset=Vector2.new(u,.003)
	d.UVScale=Vector2.new(w,.994)
end
-- 布を少したわませる。裏面でも文字を読めるように絵柄の順序を反転。
for _,spec in {{-44,-14.4,32,2},{-35.8,-18.3,12,1},{24.4,-15.4,-18,3},{43.8,-17.4,-38,4}} do
	local x,z,angle,index=table.unpack(spec)
	local m=group(flags,dishes[index])
	local base=floor*C(x,0,z)*R(0,math.rad(angle),0)
	frame=base
	local post=-2.12
	cyl(m,"注水台",post,.32,0,.64,2.54,"ada48c",nil,plastic,true)
	cyl(m,"台の肩",post,.68,0,.18,2.15,"c6bea6",nil,plastic)
	cyl(m,"支柱受け",post,1,0,.54,.55,trim)
	cyl(m,"竿",post,7.67,0,13.46,.146,"ded9c3",nil,plastic)
	cyl(m,"継ぎ輪",post,7.03,0,.32,.19,green)
	ball(m,"竿頭",V(post,14.43,0),.3,green)
	cyl(m,"横棒",-.07,14.09,0,4.73,.116,ivory,"x")
	for i=0,5 do
		part(m,"横の乳",post+.16,2.34+i*2.26,0,.51,.29,.1,ivory,mat.Fabric)
	end
	for i=0,3 do
		part(m,"上の乳",-1.65+i*1.1,13.99,0,.34,.34,.14,ivory,mat.Fabric)
	end
	local folds={0,.05,.14,.08,-.07,-.14,-.04,.12,.16}
	for i=1,8 do
		local dz=folds[i+1]-folds[i]
		frame=base*C((i-4.5)*.48,8.09,(folds[i]+folds[i+1])/2)*R(0,-math.atan(dz/.48),0)
		local cloth=part(m,"染め布",0,0,0,math.sqrt(.48^2+dz^2)+.004,11.52,.026,({red,"202e49","ffd446",red})[index],mat.Fabric)
		for _,face in {"Back","Front"} do
			local strip=face=="Back" and i-1 or 8-i
			panelPrint(cloth,"82908005080937",face,(index-1)*.25+.001+strip*.031,.031)
		end
	end
end

-- 中央の短冊を避けて軒の両端に吊るす。発光部分をブレーカーに連動。
for _,side in {-1,1} do
	frame=floor
	local rail=group(lanterns,side<0 and "左の軒" or "右の軒")
	cyl(rail,"吊り竿",side*29,16.18,-22.72,21,.13,dark,"x")
	for _,x in {19,29,39} do
		bar(rail,"持ち出し金具",V(x*side,16.18,-24.24),V(x*side,16.18,-22.72),.14,dark)
		bar(rail,"斜材",V(x*side,16.94,-24.23),V(x*side,16.18,-22.78),.086,trim)
	end
	for i=1,4 do
		local index=side<0 and ({2,1,2,1})[i] or ({3,4,3,4})[i]
		local m=group(rail,dishes[index].."提灯"..i)
		local lit=group(m,"ControlledLighting")
		local y=i%2==1 and 12.66 or 12.21
		local x=side*(20.3+(i-1)*5.8)
		frame=floor*C(x,y,-22.72)*R(0,-side*(i-1)*.083,0)
		cyl(m,"電線",0,(16.18-y+2.48)/2,0,16.18-y-2.48,.066,dark)
		for _,s in {-1,1} do
			bar(m,"吊り金",V(0,2.66,0),V(.53*s,2.31,0),.05,chrome)
			cyl(m,"黒塗りの口輪",0,s*2.25,0,.31,1.47,"271d19")
			cyl(m,"口輪の縁",0,s*2.14,0,.078,1.64,"44261a")
			for j,d in {2.36,2.18,1.88} do
				cyl(lit,"蛇腹",0,s*(1.68+j*.132),0,.138,d,"e54b28",nil,glow)
			end
		end
		local core=cyl(lit,"赤い和紙",0,0,0,3.5,2.4,"e74322",nil,glow)
		for k=-7,7 do
			cyl(m,"竹ひご",0,k*.222,0,.025,2.413,"aa321b",nil,mat.Fabric)
		end
		-- 円周に沿って刷り文字を巻き付ける。
		local home=frame
		local step=1.82/9
		for j=0,8 do
			frame=home*R(0,(j-4)*step,0)
			local skin=part(lit,"刷り文字",0,0,1.214,2*1.227*math.tan(step/2)+.002,3.49,.025,"ed4823",glow)
			panelPrint(skin,"136020048859052","Back",(4-index)*.25+.001+j*.248/9,.248/9)
		end
		frame=home
		if i%2==0 then
			light(core,.68,11,false)
			core.PointLight.Color=Color3.fromRGB(255,139,77)
		end
	end
end
frame=floor

-- 既存の店舗や設備を変更する前に配置範囲と照明を検査
local count,lamps=0,0
for _,p in root:GetDescendants() do
	if p:IsA("Light") or (p:IsA("BasePart") and p.Material==glow) then
		assert(p:FindFirstAncestor("ControlledLighting"),p:GetFullName())
		if p:IsA("Light") then lamps+=1 end
	end
	if not p:IsA("BasePart") then continue end
	local cf=floor:ToObjectSpace(p.ExtentsCFrame)
	local h=p.ExtentsSize/2
	local e=cf.RightVector:Abs()*h.X+cf.UpVector:Abs()*h.Y+cf.LookVector:Abs()*h.Z
	local a,b=cf.Position-e,cf.Position+e
	assert(a.X>=-54.003 and b.X<=54.003 and a.Z>=-54.003 and b.Z<=54.003
		and a.Y>=-.003 and b.Y<=25.003,p:GetFullName().." "..tostring(a).." "..tostring(b))
	if p:IsDescendantOf(flags) then
		assert(b.Z<=-11 and (a.X>=19 or b.X<=-19),p:GetFullName().." のぼり")
	else
		assert(b.Z<=-16 or (a.Z>=16 and (a.X>=16 or b.X<=-16)),p:GetFullName().." 通路")
	end
	assert(not ((b.X>42.001 or a.X< -42.001) and (a.Z< -42.001 or b.Z>42.001)),p:GetFullName().." 柱")
	count+=1
end
if old then old:Destroy() end
root.Parent=unit
return {count,lamps}
