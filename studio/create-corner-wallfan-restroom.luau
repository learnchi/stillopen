-- Studioの編集モードで実行。床のローカル座標で配置する。
local unit = workspace.Unit_Corner_wallfan_restroom
local floor = unit.Floor.CFrame
local panel = assert(unit:FindFirstChild("BreakerPanel", true))
local old = unit:FindFirstChild("Restroom")
assert(not old or old:GetAttribute("Builder") == "CornerRestroom")
local V,C,R = Vector3.new,CFrame.new,CFrame.Angles
local pi = math.pi
local function group(parent,name)
	local m=Instance.new("Model")
	m.Name=name
	m.Parent=parent
	return m
end
local root=group(nil,"Restroom")
root:SetAttribute("Builder","CornerRestroom")
local mat=Enum.Material
local steel,stone,glow,plastic=mat.Metal,mat.Concrete,mat.Neon,mat.SmoothPlastic
local chrome,dark,china,ivory,trim="aaa99c","373b39","eee7ce","d5cdb0","726f60"
local frame=floor
local function part(parent,name,x,y,z,w,h,d,color,material,solid,rot,shape)
	local p=Instance.new("Part")
	p.Name=name
	p.Anchored=true
	p.CanCollide=solid==true
	p.CanTouch=false
	p.CanQuery=p.CanCollide
	p.CastShadow=p.CanCollide
	p.Material=material or plastic
	p.Color=Color3.fromHex(color)
	p.Shape=shape or Enum.PartType.Block
	p.Size=V(w,h,d)
	p.CFrame=frame*C(x,y,z)*(rot or C())
	p.Parent=parent
	return p
end
local function oval(m,n,x,y,z,w,h,d,col,mt)
	return part(m,n,x,y,z,w,h,d,col,mt,false,nil,Enum.PartType.Ball)
end
local function rod(m,n,x,y,z,len,diam,col,axis,mt)
	local rot=if axis=="x" then C() elseif axis=="z" then R(0,pi/2,0) else R(0,0,pi/2)
	return part(m,n,x,y,z,len,diam,diam,col,mt or steel,false,rot,Enum.PartType.Cylinder)
end
local function tube(m,n,a,b,d,col,mt)
	local s=(a+b)/2
	local dir=(b-a).Unit
	local up=if math.abs(dir.Y)>.95 then Vector3.zAxis else Vector3.yAxis
	return part(m,n,s.X,s.Y,s.Z,(a-b).Magnitude,d,d,col,mt or steel,false,CFrame.fromMatrix(Vector3.zero,dir,up:Cross(dir).Unit),Enum.PartType.Cylinder)
end
local function lamp(m,x,y,z,w,d)
	local l=group(m,"ControlledLighting")
	part(l,"EnamelShade",x,y+.23,z,w+.5,.4,d+.45,ivory,steel)
	local p=part(l,"Opal",x,y,z,w,.24,d,"fff4cf",glow)
	local light=Instance.new("SurfaceLight")
	light.Face=Enum.NormalId.Bottom
	light.Angle=145
	light.Brightness=1.25
	light.Range=26
	light.Color=Color3.fromRGB(255,244,218)
	light.Shadows=true
	light.Parent=p
end
-- プレイランドの看板、価格札、経年表現を共用する。
local art={
	orange="107938142689304", price="77503642816933",
	oxide="127637967312446", flaked="79571179437687",
	wear="11254907942", run="9245668258",
}
local function decal(p,key,side,fade,tint,layer)
	local d=Instance.new("Decal")
	d.Name=key
	d.Texture="rbxassetid://"..art[key]
	d.Face=Enum.NormalId[side]
	d.Transparency=fade
	d.Color3=Color3.fromHex(tint or "ffffff")
	d.ZIndex=layer or 1
	d.Parent=p
end
local function wall(m,x,z,w,d)
	local p=part(m,"CastConcrete",x,13.25,z,w,25,d,"b6b19f",stone,true)
	if game.MaterialService:FindFirstChild("Concrete_Tie_Holes_A") then p.MaterialVariant="Concrete_Tie_Holes_A" end
	for _,side in (w>d and {"Back","Front"} or {"Left","Right"}) do
		decal(p,"wear",side,.84,"ad8151")
		decal(p,"oxide",side,.89,"b18c67",2)
	end
	part(m,"Skirting",x,2.05,z,w+(w<2 and .06 or 0),1.1,d+(d<2 and .06 or 0),"595c52",stone)
end
local geometry=game:GetService("GeometryService")
local function cut(base,tools,join)
	local options={SplitApart=false}
	local result=if join then geometry:UnionAsync(base,tools,options) else geometry:SubtractAsync(base,tools,options)
	assert(#result==1,"陶器または床の成形に失敗")
	local p=result[1]
	p.Name,p.Material,p.Color=base.Name,base.Material,base.Color
	p.UsePartColor=true
	p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery=true,base.CanCollide,false,base.CanCollide
	p.Parent=base.Parent
	base:Destroy()
	for _,v in tools do v:Destroy() end
	return p
end
-- 直線部の両端を半円で閉じた形で、床・陶器・内側を同じ軸にそろえる。
local function capsule(x,y,z,r,h)
	return {
		part(nil,"Pan",x,y,z,2*r,h,4.1,china),
		rod(nil,"End",x,y,z-2.05,h,2*r,china,nil,plastic),
		rod(nil,"End",x,y,z+2.05,h,2*r,china,nil,plastic)
	}
end
local pan,panOffset,throat,throatOffset,step,stepOffset
local urinal,urinalOffset
local function porcelain(s)
	if not pan then
		-- 個室の奥だけを一段上げ、元の床の上に排水部まで収める。
		step=cut(part(nil,"TiledStep",0,-.31,5.5,9.66,.62,11,"aaa18c",mat.Marble,true),
			capsule(0,-.3,6,1.37,1.6))
		stepOffset=frame:ToObjectSpace(step.CFrame)
		local outer=capsule(0,-.455,6,1.46,1.35)
		local base=table.remove(outer,1)
		-- 丸い金隠しの前端を斜めに落とし、内側を手前からくり抜く。
		local hood=rod(nil,"Hood",0,0,3.68,2.22,2.88,china,"z",plastic)
		hood=cut(hood,{
			part(nil,"Bottom",0,-1.51,4,5,2,6,china),
			part(nil,"Slope",0,1.16,5.38,5,4,2.5,china,nil,false,R(-.46,0,0))
		})
		table.insert(outer,hood)
		pan=cut(base,outer,true)
		local void=capsule(0,-.34,6,1.065,1.26)
		table.insert(void,rod(nil,"Arch",0,.045,4.98,3.35,2.12,china,"z",plastic))
		local arch=table.remove(void)
		arch=cut(arch,{part(nil,"Limit",0,-1.48,5,4,2,5,china)})
		table.insert(void,arch)
		table.insert(void,rod(nil,"WasteCut",0,-1.03,4.15,1.03,1.63,dark))
		pan=cut(pan,void)
		throat=cut(rod(nil,"DarkWastePipe",0,-1.137,4.15,.41,1.68,"17130f",nil,plastic),
			{rod(nil,"Hollow",0,-1.015,4.15,.568,1.58,dark)})
		throatOffset=frame:ToObjectSpace(throat.CFrame)
		pan.Reflectance=.084
		panOffset=frame:ToObjectSpace(pan.CFrame)
	end
	local p=pan:Clone()
	p.CFrame=frame*panOffset
	p.Parent=s
	local pipe=throat:Clone()
	pipe.CFrame=frame*throatOffset
	pipe.Parent=s
	local tile=step:Clone()
	tile.CFrame=frame*stepOffset
	tile.Parent=s
	part(s,"DrainShadow",0,-1.306,4.15,1.57,.022,1.57,"030201",plastic)
	for i=-4,4 do
		local gap=math.abs(i)<2 and 2.05+math.sqrt(1.46^2-i*i) or 0
		if gap==0 then
			part(s,"JointLine",i,.006,5.5,.045,.016,11,trim)
		else
			part(s,"JointLine",i,.006,(6-gap)/2,.045,.016,6-gap,trim)
			part(s,"JointLine",i,.006,(17+gap)/2,.045,.016,5-gap,trim)
		end
	end
	for i=1,10 do
		local gap=math.abs(i-6)<=3 and math.sqrt(1.46^2-math.max(0,math.abs(i-6)-2.05)^2) or 0
		for _,k in {-1,1} do
			part(s,"JointLine",k*(4.83+gap)/2,.006,i,4.83-gap,.016,.045,trim)
		end
	end
	rod(s,"FlushCollar",0,.64,2.55,.43,.57,chrome,"z")
	rod(s,"Gasket",0,.64,2.33,.13,.45,dark,"z")
end
local function tiles(m,a,b,tint,start,n)
	local w=b-a
	local bed=part(m,"RaisedTileBed",(a+b)/2,1.125,-33,w,.75,34,tint,mat.Marble,true)
	local tools={}
	local function line(x,y,z,width,depth)
		part(m,"Grout",x,y,z,width,.02,depth,"77786b",stone)
	end
	for i=1,n do
		local cx=start+10*i-5
		for _,v in capsule(cx,1.2,-44,1.37,2) do table.insert(tools,v) end
	end
	cut(bed,tools)
	for x=a+1,b-1 do
		local dx=math.abs((x-start)%10-5)
		if x>start and x<start+10*n and dx<1.46 then
			local edge=2.05+math.sqrt(1.46^2-dx^2)
			line(x,1.502,-47-edge/2,.048,6-edge)
			line(x,1.502,-30+edge/2,.048,28-edge)
		else line(x,1.502,-33,.048,34) end
	end
	for z=-49,-17 do
		local left=a
		if math.abs(z+44)<=3 then
			local edge=math.sqrt(1.46^2-math.max(0,math.abs(z+44)-2.05)^2)
			for i=1,n do
				local cx=start+10*i-5
				line((left+cx-edge)/2,1.503,z,cx-edge-left,.048)
				left=cx+edge
			end
		end
		line((left+b)/2,1.503,z,b-left,.048)
	end
end
local function symbol(m,x,y,z,female,scale)
	local saved=frame
	frame=frame*C(x,y,z)
	local s=scale
	for _,i in {-1,1} do
		for _,j in {-1,1} do
			local u,v=i*1.84*s,j*2.53*s
			rod(m,"Oxide",u,v,.277,.033,.39*s,"99552e","z",mat.CorrodedMetal)
			rod(m,"Screw",u,v,.324,.086,.255*s,"704431","z",steel)
			part(m,"Slot",u,v,.37,.19*s,.039,.023,"311f19",nil,false,R(0,0,i*.42+j*.91))
			if j==1 then part(m,"RustRun",u,v-.24*s,.27,.064*s,.31*s,.017,"b47143") end
		end
	end
	local color=female and "ac3a31" or "244765"
	part(m,"SignFrame",0,0,0,4.5*s,6*s,.38,trim,steel)
	part(m,"WhitePlastic",0,0,.21,4.2*s,5.7*s,.1,"ffffff",mat.Plastic)
	rod(m,"Head",0,1.78*s,.32,.12,1.02*s,color,"z",plastic)
	part(m,"Torso",0,.34*s,.32,1.36*s,1.65*s,.12,color)
	for _,k in {-1,1} do
		part(m,"Arm",k*1.02*s,.25*s,.32,.38*s,1.9*s,.12,color,nil,false,R(0,0,k*(female and .34 or .055)))
		part(m,"Leg",k*.38*s,-1.36*s,.32,.51*s,1.88*s,.12,color)
		if female then
			part(m,"Skirt",k*.64*s,-.1*s,.32,.52*s,1.72*s,.12,color,nil,false,R(0,0,k*.33))
		end
	end
	if female then part(m,"Hem",0,-.78*s,.32,2.26*s,.38*s,.12,color) end
	frame=saved
end
-- 男子トイレの入口寄りの個室だけ、扉と一緒に動く金具をまとめる。
local function prepareCreakingDoor(stall)
	local door=stall.Door
	local leaf=group(nil,"CreakingDoor")
	local pivot=Instance.new("Attachment")
	pivot.Name="蝶番"
	pivot.Position=Vector3.new(-door.Size.X/2,0,0)
	-- 回転木馬と同じ音源。扉の近くでは金属音が際立つようにする。
	local function sound(name,id,volume,speed)
		local s=Instance.new("Sound")
		s.Name,s.SoundId=name,"rbxassetid://"..id
		s.Volume,s.PlaybackSpeed=volume,speed
		s.RollOffMode=Enum.RollOffMode.InverseTapered
		s.RollOffMinDistance,s.RollOffMaxDistance=6,36
		s.Parent=pivot
	end
	sound("WoodGroan","9126263691",.55,.94)
	sound("MetalSqueak","9116604303",1.35,.85)
	for _,name in {"Door","KickPlate","Lock","Indicator","Pull"} do
		stall[name].Parent=leaf
	end
	pivot.Parent=door
	leaf.PrimaryPart=door
	leaf.Parent=stall
end
local function stall(m,x,w,col,closed)
	local s=group(m,"SquatStall")
	local save=frame
	frame=frame*C(x,2.12,-50)
	porcelain(s)
	rod(s,"Elbow",0,.64,1.49,1.88,.24,chrome,"z")
	frame=save*C(x,1.5,-50)
	rod(s,"FlushPipe",0,2.97,.65,3.53,.23,chrome)
	rod(s,"Valve",0,4.7,.65,1.03,.59,chrome)
	rod(s,"Handle",.64,4.83,.65,1.1,.17,chrome,"x")
	rod(s,"Supply",0,5,.33,.66,.32,chrome,"z")
	part(s,"Holder",w/2-.48,3.38,6.9,.77,1.25,1.68,chrome,steel)
	rod(s,"Paper",w/2-.86,3.08,6.9,1.35,.97,china,"z",plastic)
	part(s,"LooseSheet",w/2-1.32,2.64,6.9,.05,.81,1.18,china)
	for _,k in {-1,1} do
		part(s,"Jamb",k*(w/4+1.5),5.8,13,w/2-3,11,.36,col,nil,true)
		rod(s,"Leg",k*(w/2-.67),.3,13,.6,.34,chrome)
	end
	local angle=closed and 0 or math.rad(-78)
	frame=frame*C(-3,0,13)*R(0,angle,0)*C(2.94,0,0)
	local door=part(s,"Door",0,5.82,0,5.88,10.62,.24,col,nil,true)
	decal(door,"wear","Back",.84,"b99575")
	decal(door,"oxide","Front",.9)
	part(s,"KickPlate",0,1.13,.14,5.78,.88,.055,trim,steel)
	rod(s,"Lock",2.31,5.4,.2,.21,.69,chrome,"z")
	part(s,"Indicator",2.31,5.4,.323,.46,.23,.05,closed and "af4735" or "448579")
	rod(s,"Pull",2.32,4.2,.32,1.16,.18,chrome)
	for _,y in {2,9} do rod(s,"Hinge",-2.94,y,0,1,.23,chrome) end
	frame=save
	return s
end
local rng=Random.new(1973)
-- 陶器と内側の型を別々に作る。奥に蛇口用の平らな面を残す。
local basin,basinOffset
local function roundedBlock(name,w,d,r,y,h,z)
	local a=part(nil,name,0,y,z,w-2*r,h,d,china,nil,true)
	local pieces={part(nil,name,0,y,z,w,h,d-2*r,china)}
	for _,i in {-1,1} do
		for _,j in {-1,1} do
			table.insert(pieces,rod(nil,name,i*(w/2-r),y,z+j*(d/2-r),h,2*r,china,nil,plastic))
		end
	end
	return cut(a,pieces,true)
end
local function ceramic(s)
	if not basin then
		local blank=roundedBlock("WallBasin",5.14,4.01,.57,3.07,1.42,2.015)
		-- 下側を斜めに落とし、薄い前縁からふくらみのある底へつなぐ。
		local bevels={part(nil,"FrontBevel",0,2.18,4.15,7,1.48,1.93,china,nil,false,R(.65,0,0))}
		for _,k in {-1,1} do
			table.insert(bevels,part(nil,"SideBevel",k*2.97,2.12,2.1,1.57,1.56,6,china,nil,false,R(0,0,k*.65)))
		end
		blank=cut(blank,bevels)
		local mold=roundedBlock("Mold",4.38,2.63,.85,3.6,2.14,2.325)
		-- 横向きの円筒に沿ってボウルの底を湾曲させる。
		local arc=rod(nil,"Curve",0,4.192,2.325,6,3.06,china,"x",plastic)
		local clipped=geometry:IntersectAsync(mold,{arc},{SplitApart=false})
		assert(#clipped==1)
		mold:Destroy()
		arc:Destroy()
		local drain=rod(nil,"DrainCut",0,2.68,2.325,1.22,.41,dark)
		basin=cut(blank,{clipped[1],drain,part(nil,"Slot",0,3.49,1.085,.53,.085,.49,dark)})
		basin.Reflectance=.065
		basinOffset=frame:ToObjectSpace(basin.CFrame)
	end
	local bowl=basin:Clone()
	bowl.CFrame=frame*basinOffset
	bowl.Parent=s
	part(s,"Overflow",0,3.49,.86,.52,.08,.035,"28201c")
	part(s,"SplashLip",0,3.847,.138,4.19,.18,.24,china)
	rod(s,"Flange",0,2.663,2.325,.041,.61,chrome)
	rod(s,"Drain",0,2.69,2.325,.025,.435,"201d18",nil,plastic)
	rod(s,"Crossbar",0,2.709,2.325,.41,.035,trim,"x")
	rod(s,"Crossbar",0,2.71,2.325,.41,.035,trim,"z")
	rod(s,"Tailpiece",0,1.86,2.325,1.22,.29,chrome)
	rod(s,"Nut",0,2.25,2.325,.2,.5,chrome)
	rod(s,"BottleTrap",0,1.17,2.325,.88,.53,chrome)
	rod(s,"Cap",0,.768,2.325,.14,.59,trim)
	rod(s,"WasteArm",0,1.31,1.16,2.32,.28,chrome,"z")
	rod(s,"Escutcheon",0,1.31,.08,.155,.71,chrome,"z")
end
local function faucet(s)
	local m=group(s,"ColdTap")
	local save=frame
	frame=frame*C(1.2,3.78,.657)*R(0,-.58,0)
	local metal="b9bdba"
	rod(m,"Seal",0,.025,0,.055,.62,trim)
	rod(m,"Base",0,.089,0,.113,.594,metal)
	rod(m,"Stem",0,.35,0,.5,.315,metal)
	rod(m,"Valve",0,.604,0,.43,.435,metal)
	rod(m,"Bonnet",0,.841,0,.117,.494,chrome)
	rod(m,"Spindle",0,.994,0,.235,.185,metal)
	local top=frame
	frame=frame*R(0,-.205,0)
	for _,axis in {"x","z"} do
		rod(m,"CrossHandle",0,1.148,0,.85,.119,metal,axis)
		for _,k in {-1,1} do
			oval(m,"Grip",axis=="x" and k*.414 or 0,1.148,axis=="z" and k*.414 or 0,.18,.18,.18,metal,steel)
		end
	end
	frame=top
	rod(m,"Hub",0,1.15,0,.216,.325,metal)
	rod(m,"BlueIndex",0,1.269,0,.041,.215,"33697b",nil,plastic)
	local points={V(0,.61,.04),V(0,.64,.3),V(0,.72,.72),V(0,.74,1.035),V(0,.7,1.19),V(0,.59,1.29),V(0,.45,1.32)}
	for i=2,#points do
		local v=points[i]
		tube(m,"Spout",points[i-1],v,.213,metal)
		oval(m,"Bend",v.X,v.Y,v.Z,.214,.214,.214,metal,steel)
	end
	rod(m,"Nozzle",0,.395,1.32,.225,.274,chrome)
	rod(m,"Mouth",0,.28,1.32,.024,.183,"37332c")
	for _,p in m:GetChildren() do
		if p.Material==steel then p.Reflectance=.24 end
	end
	frame=save
end
local function wash(m,x)
	local s=group(m,"Washstand")
	local save=frame
	frame=frame*C(x,1.5,-50)
	part(s,"MirrorFrame",0,8.16,.16,5.65,7.32,.32,trim,steel)
	local mirror=part(s,"Silvering",0,8.16,.35,5.39,7,.11,"92a7a2",steel)
	mirror.Reflectance=.23
	for i=1,14 do
		local side=i%2==0 and -1 or 1
		local y=rng:NextNumber(-3.28,3.28)
		local size=rng:NextNumber(.07,.39)
		oval(s,"BlackEdge",side*(2.66-size*.34),8.16+y,.415,size,.14+size*1.65,.037,"282820")
		if i%3==0 then oval(s,"Foxing",side*2.27,8.22+y,.416,.105,.14,.035,"493922") end
	end
	ceramic(s)
	faucet(s)
	frame=save
end
local function cleaning(m,x,z)
	local s=group(m,"Janitor")
	for k=0,1 do
		local a=V(x+2*k,1.92,z-2.4)
		tube(s,"Handle",a,a+V(.74,8.7,2.21),.17,"a67b48",mat.Wood)
		part(s,"Head",a.X,2.1,a.Z,1.93,.29,.68,"647e78")
		for j=-3,3 do
			part(s,k==0 and "Cotton" or "Bristles",a.X+j*.257,1.77,a.Z,.25,.53,k==0 and rng:NextNumber(.85,1.47) or .58,k==0 and "bfb496" or "745338")
		end
	end
	rod(s,"Pail",x-2.48,2.61,z-2.4,2.2,2.55,"5e8a90",nil,plastic)
	rod(s,"Lip",x-2.48,3.68,z-2.4,.21,2.73,"83a49e",nil,plastic)
	rod(s,"Inside",x-2.48,3.8,z-2.4,.05,2.37,"2d4646")
end
for _,female in {false,true} do
	frame=female and floor or floor*R(0,pi/2,0)
	local m=group(root,female and "Women" or "Men")
	local a,b=female and -50 or -54,female and 54 or 16
	local door=female and 6 or -6
	local col=female and "b57165" or "91aba5"
	local shell=group(m,"Architecture")
	local n,w,start=female and 6 or 2,10,female and -19 or -40
	tiles(shell,a,b,female and "c5b1a0" or "9dafaa",start,n)
	if female then a=-16 end
	local lo,hi=door-6,door+6
	wall(shell,(a+lo)/2,-16.55,lo-a,1.1)
	wall(shell,(hi+b)/2,-16.55,b-hi,1.1)
	part(shell,"Lintel",door,20.75,-16.55,12,10,1.1,"afa999",stone,true)
	part(shell,"BrassNosing",door,1.48,-16.19,12,.1,.36,"a28754",steel)
	wall(shell,door,-24.8,18,.95)
	for _,k in {-1,1} do
		local l,r=k<0 and a or hi,k<0 and lo or b
		part(shell,"Dado",(l+r)/2,5.3,-15.93,r-l,.82,.15,col,stone)
		part(shell,"Trim",(l+r)/2,5.85,-15.93,r-l,.14,.15,trim,steel)
	end
	part(shell,"ScreenBand",door,5.3,-24.28,18,.82,.13,col,stone)
	symbol(shell,door+9.5,10.1,-15.78,female,1)
	symbol(shell,door,9.55,-24.08,female,.78)
	if female then
		wall(shell,53.35,-29,1.2,26)
		wall(shell,-33,-16,34,.88)
	else
		wall(shell,-53.35,-29,1.2,26)

	end
	local row=group(m,"Cubicles")

	part(row,"DrainChannel",start+n*w/2,1.528,-35,n*w,.035,.72,trim,steel)
	for i=0,n*5-1 do
		part(row,"DrainSlot",start+i*2+1,1.55,-35,1.38,.024,.17,dark,steel)
	end
	for i=0,n do
		part(row,"SteelEdge",start+w*i,7.25,-36.91,.41,11.24,.26,chrome,steel)
		part(row,"Divider",start+w*i,7.25,-43.5,.32,11.1,13,col,nil,true)
	end
	part(row,"Rail",start+n*w/2,12.97,-37,n*w+.54,.38,.53,chrome,steel)
	for i=1,n do
		local cubicle=stall(row,start+(i-.5)*w,w,col,female and i==3)
		if not female and i==n then prepareCreakingDoor(cubicle) end
	end
	if female then
		frame=floor*R(0,pi/2,0)
		for _,x in {21,27,33,39} do wash(m,x) end
		frame=floor
	else
		for _,x in {5,11} do wash(m,x) end
	end
	if not female then
		for _,x in {-14,-7,0} do
			local s=group(m,"Urinal")
			local origin=frame*C(x,1.5,-50)
			if not urinal then
				local back=part(nil,"FloorUrinal",x,5.02,-48.91,4.05,7.04,2.18,china,nil,true)
				local lip=rod(nil,"Lip",x,2.07,-47.96,1.1,2.87,china,nil,plastic)
				urinal=cut(back,{lip},true)
				urinal=cut(urinal,{
					part(nil,"Hollow",x,5.27,-47.55,3.11,4.67,3.65,china),
					rod(nil,"Vault",x,7.51,-47.55,3.65,1.19,china,"z",plastic),
					rod(nil,"Well",x,2.93,-48.02,1.89,2.16,china,nil,plastic),
					rod(nil,"Curve",x,3.02,-47.55,3.62,2.1,china,"z",plastic)
				})
				urinalOffset=origin:ToObjectSpace(urinal.CFrame)
			end
			local body=urinal:Clone()
			body.CFrame=origin*urinalOffset
			body.Parent=s
			rod(s,"Drain",x,2.013,-47.86,.065,.68,trim)
			rod(s,"Strainer",x,2.058,-47.86,.035,.43,dark)
			rod(s,"Pipe",x,8.8,-49.34,.88,.22,chrome)
			rod(s,"Valve",x,9.29,-49.55,.93,.53,chrome,"z")
			part(s,"Screen",x+3.45,5.76,-47.61,.29,8.3,4.78,col,nil,true)
		end
		cleaning(m,-32,-17.14)
	else
		cleaning(m,-30,-17.14)
	end
	for _,x in (female and {-34,-7,16,36} or {-32,-8,9}) do
		for _,dx in {-3,3} do rod(m,"Suspension",x+dx,21.53,-31,8.42,.09,trim) end
		lamp(m,x,17,-31,8,1.25)
	end
end
local lounge=group(root,"WaitingArea")
frame=floor*C(46,.75,26)*R(0,-pi/2,0)
local vm=group(lounge,"CannedDrinks")
local lit=group(vm,"ControlledLighting")
local red="ab3522"
part(vm,"Plinth",0,.31,0,5.16,.62,4.19,dark,steel,true)
part(vm,"BakedEnamel",0,8.04,0,5.56,15.14,4.5,red,steel,true)
part(vm,"Bezel",0,12.69,2.29,5.29,5.48,.16,chrome,steel)
vm:SetAttribute("PriceYen",50)
local sign=part(lit,"Marquee",0,14.67,2.39,4.26,1.66,.09,"fff0cb",glow)
decal(sign,"orange","Back",.08,"f2e5c4")
local tag=part(vm,"PricePlate",1.23,8.85,2.31,2.05,1.47,.09,ivory,steel,false,R(0,0,-.035))
decal(tag,"price","Back",.075,"f6ebe0")
for _,side in {"Back","Left","Right"} do
	decal(vm.BakedEnamel,"wear",side,.66,"bd9976")
	decal(vm.BakedEnamel,"oxide",side,.46,nil,2)
end
decal(vm.BakedEnamel,"flaked","Back",.68,nil,3)
decal(vm.Bezel,"oxide","Back",.5)
part(lit,"LitDisplay",0,12.77,2.44,4.98,1.96,.13,"fff1bb",glow)
part(vm,"SelectionPanel",0,11.29,2.42,4.99,.97,.13,dark,steel)
local colors={"d16b22","a83922","667c43","307778","73462c","d09e29"}
for j,color in colors do
	local x=(j-3.5)*.811
	local sample=group(vm,"DrinkSample")
	sample:SetAttribute("Flavor",({"オレンジ","リンゴ","メロン","サイダー","コーヒー","レモン"})[j])
	rod(sample,"Can",x,12.66,2.76,1.38,.63,color,nil,steel)
	rod(sample,"Lid",x,13.36,2.76,.062,.68,chrome)
	rod(sample,"Base",x,11.99,2.76,.065,.68,chrome)
	-- 3列2段の絵柄を半周ずつ前後に印刷。各面には隣り合う帯だけを表示する。
	local slices=8
	local radius=.329
	local width=2*radius*math.tan(pi/(2*slices))
	for i=0,2*slices-1 do
		local angle=((i+.5)/slices-.5)*pi
		local strip=part(sample,"Label",x+.319*math.sin(angle),12.675,2.76+.319*math.cos(angle),
			width+.001,1.316,.02,color,plastic,false,R(0,angle,0))
		local ink=Instance.new("Decal")
		ink.Name="Print"
		ink.Face=Enum.NormalId.Back
		ink.Texture="rbxassetid://130783151110203"
		ink.UVScale=Vector2.new(.326/slices,.487)
		ink.UVOffset=Vector2.new((j-1)%3/3+.0037+(i%slices)*.326/slices,math.floor((j-1)/3)*.5+.0065)
		ink.Color3=Color3.fromRGB(247,240,220)
		ink.Parent=strip
	end
	part(vm,"Select",x,11.31,2.57,.62,.64,.18,trim,steel)
	part(lit,"Ready",x,11.46,2.67,.42,.16,.043,"ffe6ab",glow)
	rod(vm,"Push",x,11.15,2.68,.08,.2,chrome,"z")
end
rod(vm,"CoinRim",-1.68,10.39,2.45,.18,.49,dark,"z")
part(vm,"CoinSlot",-1.68,10.39,2.56,.065,.35,.06,chrome)
rod(vm,"Change",-.87,10.39,2.46,.26,.38,trim,"z")
part(vm,"AccessSeam",0,5.43,2.26,5.46,.052,.045,"692218")
part(vm,"Lock",-2.1,6.23,2.31,.46,.61,.14,dark)
part(vm,"ChuteTrim",0,3.67,2.31,2.32,1.63,.18,trim,steel)
part(vm,"Chute",0,3.69,2.42,2.06,1.36,.08,"191919")
part(vm,"Lip",0,2.96,2.56,2.25,.22,.53,dark,steel)
for i=-11,11 do
	part(vm,"Vent",i*.211,1.21,2.27,.091,.83,.045,"471c17")
end
frame=floor*C(29,.75,46)*R(0,pi,0)
local bench=group(lounge,"VinylBench")
for _,k in {-1,1} do
	part(bench,"Foot",k*7,.21,0,.58,.4,4.3,trim,steel)
	part(bench,"Leg",k*7,1.15,0,.55,2.1,.58,chrome,steel,true)
	part(bench,"Upright",k*7,3.23,-1.83,.35,3.96,.35,chrome,steel)
end
part(bench,"Rail",0,1.94,0,19,.52,.74,trim,steel)
for i=-2,2 do
	local x=i*3.89
	local color=i==1 and "ab5430" or "b75e32"
	local seat=part(bench,"Cushion",x,2.49,0,3.81,.87,3.95,color,nil,true)
	local back=part(bench,"Back",x,4.43,-1.52,3.81,3.49,.8,color,nil,true,R(-.13,0,0))
	for _,p in {seat,back} do
		if game.MaterialService:FindFirstChild("WornVinyl") then p.MaterialVariant="WornVinyl" end
	end
	rod(bench,"Welt",x,2.54,1.97,3.8,.12,"783b22","x",plastic)
	for _,k in {-1,1} do rod(bench,"Button",x+k*.84,4.43,-1.11,.08,.22,"833e24","z",plastic) end
end
local ash=group(lounge,"StainlessAshtray")
frame=floor*C(40,.75,39)
part(ash,"Collision",0,2,0,2.26,4,2.26,chrome,nil,true).Transparency=1
-- 円筒のローカル+Xが上面。胴の擦れは薄く、受け皿は焦げ茶から黒にする。
local drum=rod(ash,"Drum",0,2.11,0,4.2,2.99,"a4a59f")
drum.Reflectance=.18
for _,side in {"Front","Back","Top","Bottom"} do
	decal(drum,"wear",side,.865,"a4a199")
end
rod(ash,"Bottom",0,.18,0,.34,3.1,dark)
rod(ash,"FootSeam",0,.37,0,.055,3.014,"70716b")
rod(ash,"FootRoll",0,.427,0,.065,3.025,"b8b9b2").Reflectance=.24
rod(ash,"LidSeam",0,3.948,0,.09,3.035,"504b41")
rod(ash,"Rim",0,4.114,0,.256,3.19,"8f897b").Reflectance=.15
rod(ash,"RolledLip",0,4.234,0,.056,3.208,"b4ac97").Reflectance=.23
local top=rod(ash,"TarredLip",0,4.282,0,.076,3.18,"684327")
decal(top,"oxide","Right",.18,"8c5d37")
decal(top,"flaked","Right",.52,"aa784a",2)
local inner=rod(ash,"TarRing",0,4.319,0,.039,2.94,"402310")
decal(inner,"wear","Right",.32,"ac7748")
local tray=rod(ash,"Ash",0,4.342,0,.039,2.66,"211610",mat.Concrete)
decal(tray,"flaked","Right",.27,"b38a62")
decal(tray,"oxide","Right",.48,"663811",2)
local patina=Random.new(714)
for i=-1,1 do
	local bar=rod(ash,"Grate",0,4.415,i*.61,2.71,.11,"694729","x")
	decal(bar,"wear","Top",.31,"806041")
	for _,k in {-1,1} do
		rod(ash,"Scorch",k*patina:NextNumber(.28,.78),4.415,i*.61,patina:NextNumber(.23,.46),.117,"342012","x")
	end
end
for i=1,26 do
	local angle=patina:NextNumber(0,2*pi)
	local r=patina:NextNumber(1.36,1.53)
	local y=if r>1.47 then 4.322 else 4.34
	rod(ash,"TarSpot",r*math.cos(angle),y,r*math.sin(angle),.013,patina:NextNumber(.035,.102),
		i%4==0 and "875327" or "28180d",nil,plastic)
end
frame=floor*C(46,.75,37)*R(0,-pi/2,0)
local tel=group(lounge,"RemovedPayphone")
part(tel,"Backboard",0,5.18,-1.86,6.62,10.36,.52,"92958e",steel,true)
for _,k in {-1,1} do
	part(tel,"Side",k*3.14,4.98,.03,.34,9.95,3.91,chrome,steel,true)
	rod(tel,"RolledEdge",k*3.14,4.98,1.98,9.94,.35,"c4c7bf")
end
part(tel,"Shelf",0,4.46,.51,6.68,.5,4.56,"bfc1bb",steel,true)
rod(tel,"Bullnose",0,4.46,2.79,6.68,.5,chrome,"x")
-- 灰皿の胴と同じステンレス仕上げ。撤去跡と配線には触れない。
local faces={
	Backboard={"Front","Back"}, Side={"Left","Right"}, Shelf={"Top","Bottom"},
	RolledEdge={"Front","Back","Top","Bottom"}, Bullnose={"Front","Back","Top","Bottom"},
}
local finish=drum:FindFirstChild("wear")
for _,p in tel:GetChildren() do
	local sides=faces[p.Name]
	if sides then
		p.Color=drum.Color
		p.Material=drum.Material
		p.Reflectance=drum.Reflectance
		for _,side in sides do
			local scuff=finish:Clone()
			scuff.Face=Enum.NormalId[side]
			scuff.Parent=p
		end
	end
end
part(tel,"PhoneOutline",0,4.724,.39,3.37,.028,2.99,"888983",steel)
for _,x in {-1.34,1.34} do
	for _,z in {-.77,1.52} do rod(tel,"EmptyBoltHole",x,4.75,z,.04,.22,"281e16") end
end
part(tel,"Jack",-1.6,6,-1.52,.86,1.12,.24,ivory)
part(tel,"Socket",-1.6,6,-1.38,.46,.45,.07,dark)
tube(tel,"CutCord",V(-1.6,5.91,-1.28),V(-1.41,5.24,-.93),.13,dark)
tube(tel,"CutCord",V(-1.41,5.24,-.93),V(-.84,4.83,-.85),.13,dark)
part(tel,"MissingPlaque",0,8.7,-1.58,4.22,1.38,.06,"85877f",steel)
for _,k in {-1,1} do rod(tel,"Screw",k*1.87,8.7,-1.52,.09,.16,chrome,"z") end
frame=floor
lamp(lounge,35,25.28,34,8,1.35)
-- 外壁の既存開口に合わせて室内側へ引き出す
-- 下端の水染みは外壁に沿う薄い面に置き、開口と既存壁には手を加えない。
local aging=group(root,"WallStains")
for _,yaw in {0,pi/2} do
	frame=floor*R(0,yaw,0)
	for i=-3,3 do
		local height=rng:NextNumber(5,10)
		local patch=part(aging,"WaterMarks",12*i,1.52+height/2,-49.975,12,height,.026,ivory)
		patch.Transparency=1
		decal(patch,"run","Back",rng:NextNumber(.79,.9),"9a714b")
		decal(patch,"oxide","Back",rng:NextNumber(.76,.88),"ba966d",2)
	end
end
frame=floor
local fans={}
for _,fan in unit:GetChildren() do
	if fan.Name=="wallFan" then
		local hub=fan.HumanoidRootPart
		local blade=fan.Model_Gent_Vent_Fan_1
		assert(blade.Joint.Part0==hub and blade.Joint.Part1==blade)
		local cf=floor:ToObjectSpace(fan:GetPivot())
		local z=cf.Z
		assert(math.abs(z+31)<.3 or math.abs(z+19)<.3 or math.abs(z+7)<.3)
		fans[fan]=floor*C(-50.14,cf.Y,z)*cf.Rotation
		local surround=group(root,"VentTrim")
		for _,k in {-1,1} do
			part(surround,"Flange",-49.9,cf.Y+k*2.18,z,.28,.31,4.94,ivory,steel)
			part(surround,"Flange",-49.9,cf.Y,z+k*2.32,.28,4.12,.31,ivory,steel)
		end
	end
end
local count=0
for _ in fans do count+=1 end
assert(count==3)
local parts=0
for _,p in root:GetDescendants() do
	if not p:IsA("BasePart") then continue end
	local cf=floor:ToObjectSpace(p.ExtentsCFrame)
	local h=p.ExtentsSize/2
	local e=cf.RightVector:Abs()*h.X+cf.UpVector:Abs()*h.Y+cf.LookVector:Abs()*h.Z
	assert(math.abs(cf.X)+e.X<=54.002 and math.abs(cf.Z)+e.Z<=54.002
		and cf.Y-e.Y>=.249 and cf.Y+e.Y<=25.752,p:GetFullName().." "..tostring(cf.Position).." "..tostring(e))
	parts+=1
end
local panelTarget=floor*C(51.34,4.2,-24)*R(0,pi/2,0)
if old then old:Destroy() end
root.Parent=unit
for fan,cf in fans do fan:PivotTo(cf) end
panel:PivotTo(panelTarget)
return {unit.Name,parts,count}
