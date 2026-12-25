-- 編集モード用。各店の正面を十字路の中央へ向ける。
local unit=workspace.Unit_Cross_popcorn
local source=workspace.Unit_Corner_wallfan_restroom.Restroom.WaitingArea.CannedDrinks
local C,R,V,M=CFrame.new,CFrame.Angles,Vector3.new,Enum.Material
local pi=math.pi
local wood,metal,glow=M.Wood,M.Metal,M.Neon
local cream,red,oak,dark,brass,steel,blue="f1dca9","ae3825","875137","372c28","bf9050","aaa99c","243846"
local function group(parent,name)
 local m=Instance.new("Model")
 m.Name,m.Parent=name,parent
 return m
end
local shops={}
local frame,shop,lit
local function part(m,n,x,y,z,w,h,d,col,mat,solid,rot)
 local p=Instance.new("Part")
 p.Name,p.Size=n,V(w,h,d)
 p.CFrame=frame*C(x,y,z)*(rot or CFrame.identity)
 p.Color,p.Material=Color3.fromHex(col),mat or M.SmoothPlastic
 p.Anchored,p.CanCollide,p.CanTouch=true,solid==true,false
 p.TopSurface,p.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
 p.Parent=m
 return p
end
local function round(m,n,x,y,z,h,d,col,rot,mat)
 local p=part(m,n,x,y,z,h,d,d,col,mat or metal,false,rot or R(0,0,pi/2))
 p.Shape=Enum.PartType.Cylinder
 return p
end
local function printOn(p,x,y,w,h,face)
 local a=Instance.new("Decal")
 a.Face=face or Enum.NormalId.Back
 a.Texture="rbxassetid://134664680255670"
 a.UVOffset=Vector2.new(x+2,y+2)/1024
 a.UVScale=Vector2.new(w-4,h-4)/1024
 a.Parent=p
 return a
end
local function light(p,b,r)
 local a=Instance.new("PointLight")
 a.Color,a.Brightness,a.Range,a.Parent=Color3.fromHex("ffdc9c"),b,r,p
end
local function sign(x,y,z,w,row)
 part(shop,"看板枠",x,y,z,w+.46,w/4+.46,.74,brass,metal)
 local p=part(lit,"電飾看板",x,y,z+.41,w,w/4,.12,"ffebbb",glow)
 printOn(p,0,row*192,768,192).Transparency=.07
end
local function artwork(p,x,y,w,h,face)
 local d=printOn(p,x*1024-2,y*1024-2,w*1024+4,h*1024+4,face)
 d.Texture="rbxassetid://78514878678408"
 return d
end
local function duplicate(m,object,anchor,at)
 local copy=object:Clone()
 copy:PivotTo(frame*at*copy[anchor].CFrame:ToObjectSpace(copy:GetPivot()))
 copy.Parent=m
 return copy
end
-- 光量を省略した売店の球は断線したままにする。
local function pendant(x,top,z,y,brightness,range)
 local socket=group(brightness and lit or shop,brightness and "吊り下げ電球" or "切れた裸電球")
 round(socket,"引掛け金具",x,top-.12,z,.24,.65,dark)
 local len=top-y-1.25
 round(socket,"ゴムコード",x,top-.22-len/2,z,len,.092,"282423")
 round(socket,"磁器ソケット",x,y+.89,z,.59,.58,"99896b")
 round(socket,"口金",x,y+.6,z,.2,.54,"785638",nil,M.CorrodedMetal)
 round(socket,"ガラスの首",x,y+.44,z,.36,.52,"827565",nil,M.SmoothPlastic).Transparency=.39
 local lamp=part(socket,"曇りガラス",x,y,z,1.04,1.15,1.04,"afa486",M.SmoothPlastic)
 lamp.Shape=Enum.PartType.Ball
 lamp.Transparency=.48
 lamp.Reflectance=.035
 for _,face in {Enum.NormalId.Back,Enum.NormalId.Front,Enum.NormalId.Left,Enum.NormalId.Right} do
  local dust=Instance.new("Decal")
  dust.Name="煤汚れ"
  dust.Face,dust.Texture=face,"rbxassetid://11254907942"
  dust.Color3,dust.Transparency,dust.Parent=Color3.fromHex("594831"),.64,lamp
 end
 round(socket,"芯",x,y+.31,z,.38,.14,"544a39")
 for _,s in {-1,1} do
  part(socket,"導入線",x+.118*s,y+.04,z,.032,.5,.032,"443428",metal,false,R(0,0,.29*s))
  if not brightness then
   part(socket,"切れたフィラメント",x+s*.128,y-.21,z,.14,.034,.034,"28251f",metal,false,R(0,0,s*.36))
  end
 end
 if brightness then
  -- 導入線の先端を細いタングステン線で結ぶ。ガラスと口金は発光させない。
  local points={V(-.19,-.2,0),V(-.12,-.31,.046),V(-.05,-.23,.074),
   V(.05,-.23,.074),V(.12,-.31,.046),V(.19,-.2,0)}
  for i=2,#points do
   local a,b=points[i-1],points[i]
   local mid=(a+b)/2
   local wire=part(socket,"フィラメント",x+mid.X,y+mid.Y,z+mid.Z,.052,.052,(b-a).Magnitude+.02,
    "ffcf76",glow,false,CFrame.lookAt(a,b).Rotation)
   if i==4 then light(wire,brightness,range) end
  end
 end
end
local function begin(i,name,color)
 shop=group(nil,name)
 shop:SetAttribute("PopcornBuild",true)
 table.insert(shops,shop)
 lit=group(shop,"ControlledLighting")
 local base=unit.Floor.CFrame*C(0,.8,0)*R(0,i*pi/2,0)
 local sides=group(shop,"外周の羽目板")
 for j=0,1 do
  frame=base*(j==0 and C(-29,0,-53.5) or C(-53.5,0,-29)*R(0,pi/2,0))
  part(sides,"下地",0,12.45,0,25.98,24.9,.76,color,M.Plaster,true)
  part(sides,"腰板",0,3,.44,25.98,6,.2,oak,wood,true)
  for k=-6,6 do part(sides,"押縁",2*k,3,.57,.11,6,.12,dark,wood) end
  for _,y in {.4,6,21.5} do part(sides,"見切り",0,y,.62,25.98,.35,.25,dark,wood) end
 end
 frame=base*C(-35,0,-35)*R(0,pi/4,0)
end

begin(0,"ポップコーン屋台","d1ac71")
local cart=group(shop,"手押し屋台")
part(cart,"車体",0,3.6,3,14,4.4,6,red,metal,true)
for _,y in {1.55,5.67} do part(cart,"金縁",0,y,3,14.3,.27,6.25,brass,metal) end
part(cart,"作業台",0,6,3,16,.4,7,cream,metal,true)
for _,s in {-1,1} do
 local x=s*5.4
 round(cart,"車輪",x,2.1,6.45,.45,4.2,dark,R(0,pi/2,0))
 round(cart,"リム",x,2.1,6.46,.49,3.68,brass,R(0,pi/2,0))
 round(cart,"ホイール",x,2.1,6.48,.51,3.24,red,R(0,pi/2,0))
 for j=0,5 do part(cart,"スポーク",x,2.1,6.77,.1,3.29,.1,cream,metal,false,R(0,0,j*pi/6)) end
 round(cart,"車軸",x,2.1,6.8,.23,.76,brass,R(0,pi/2,0))
 part(cart,"脚",x,.8,.55,.52,1.6,.5,dark,metal,true)
 for _,z in {.35,5.7} do part(cart,"支柱",s*6.75,9.8,z,.32,7.2,.32,brass,metal) end
 part(cart,"側面ガラス",s*6.75,9.6,3,.11,6.6,5.2,"f2f1e7",M.SmoothPlastic,true).Transparency=.58
end
local price=Instance.new("Decal")
price.Face=Enum.NormalId.Back
price.Texture="rbxassetid://71354863557937"
price.Parent=part(cart,"値札",0,3.6,6.12,6.8,2.55,.18,cream)
part(cart,"ガラス",0,9.7,5.72,13.4,6.9,.1,"f5f3eb",M.SmoothPlastic,true).Transparency=.62
local kettle=group(shop,"釜とポップコーン")
round(kettle,"吊り棒",0,12.6,3,1.5,.37,steel)
round(kettle,"釜",0,10.8,3,2.2,3.6,"746955")
round(kettle,"蓋",0,11.95,3,.23,4.1,brass)
part(kettle,"取っ手",2.7,11.4,3,2.1,.31,.44,dark)
local rng=Random.new(71)
for _,p in cart:GetChildren() do
 if p.Name=="ガラス" or p.Name=="側面ガラス" then
  local d=Instance.new("Decal")
  d.Texture="rbxassetid://11254907942"
  d.Face=p.Name=="ガラス" and Enum.NormalId.Back or (frame:PointToObjectSpace(p.Position).X>0 and Enum.NormalId.Right or Enum.NormalId.Left)
  d.Color3=Color3.fromHex("fffbee")
  d.Transparency=.82
  d.Parent=p
 end
end
-- ひと山を4面に分け、正面の絵柄は隣の面へつなげる。
local levels={.74,1.32,1.72,1.38,.86}
for j=1,4 do
 local x=-7.98+j*2.32
 local h=(levels[j]+levels[j+1])/2
 local slope=(levels[j+1]-levels[j])/2.32
 local angle=math.atan(slope)
 local top=part(kettle,"粒の山",x,6.2+h,3.18,2.32/math.cos(angle),.14,4.32,"eac17a",nil,false,R(0,0,angle))
 artwork(top,0,0,.275,.495,Enum.NormalId.Top)
 artwork(top,0,.23,.32,.02)
 for n=0,4 do
  local dx=(n-2)*.464
  local height=h+dx*slope
  local base=part(kettle,"粒の層",x+dx,6.2+height/2,3.18,.464,height,4.31,"eac17a")
  artwork(base,(j-1)*.12+n*.024,.16-height*.055,.024,height*.055)
  artwork(base,(j-1)*.12+n*.024,.16-height*.055,.024,height*.055,Enum.NormalId.Front)
  if n==0 then artwork(base,0,0,.24,height*.055,Enum.NormalId.Left) end
  if n==4 then artwork(base,0,0,.24,height*.055,Enum.NormalId.Right) end
 end
 for k=1,19 do
  local dx,z=rng:NextNumber(-1.12,1.12),rng:NextNumber(1.14,5.29)
  local size=rng:NextNumber(.21,.36)
  local puff=part(kettle,"ポップコーン",x+dx,6.28+h+slope*dx,z,size,size*.88,size*1.05,k%3==0 and "edc16d" or "ffedba",nil,false,R(k,k,0))
  puff.Shape=Enum.PartType.Ball
 end
end
for i=0,1 do
 local x=3.7+i*1.72
 part(kettle,"紙袋",x,7.55,4,1.58,2.7,1.55,cream)
 for j=-1,1 do part(kettle,"赤縞",x+j*.52,7.55,4.79,.25,2.7,.03,red) end
end
for i=-6,6 do
 local color=i%2==0 and red or cream
 for _,s in {-1,1} do
  part(cart,"縞の天幕",i*1.47,14.35,3+s*2.5,1.47,.28,5.46,color,M.Fabric,false,R(s*.39,0,0))
  round(cart,"波形の縁",i*1.47,13.35,3+s*5,.23,1.47,color,R(0,pi/2,0),M.Fabric)
 end
end
sign(0,16.55,4,17,0)
for _,x in {-4,4} do pendant(x,15.22,3,13.23,.72,12) end
for j=-5,5 do
 part(lit,"飾り電球",j*1.46,13.24,8.18,.38,.38,.38,"ffd575",glow).Shape=Enum.PartType.Ball
end

local balloons=group(shop,"風船屋")
local bx,bz=13,2
round(balloons,"鋳鉄台",bx,.26,bz,.52,4.15,"415447").CanCollide=true
round(balloons,"台の縁",bx,.58,bz,.14,3.68,brass)
round(balloons,"ポール",bx,3.94,bz,6.74,.36,red).CanCollide=true
for j=1,8 do round(balloons,"白帯",bx,.95+j*.72,bz,.32,.38,cream) end
round(balloons,"束ね環",bx,7.25,bz,.46,.81,brass)
local colors={"c63a31","efa820","379dbc","ef7994","51ad73","9767bc","ee6338","f8da53","4291bc","cf4152","66bd9e","ec9337"}
local tie=V(bx,7.34,bz)
for j,color in colors do
 local a=j*2*pi/6
 local radius,y=3.29,13.24
 if j>6 then a=(j-7)*2*pi/5+.46 radius,y=2.68,16.81 end
 if j==12 then radius,y=0,19.94 end
 local pos=V(bx+math.cos(a)*radius,y+.24*math.sin(j*8),bz+math.sin(a)*radius)
 local axis=(pos-tie).Unit
 local knot=pos-axis*1.85
 local mid=(tie+knot)/2
 part(balloons,"木綿糸",mid.X,mid.Y,mid.Z,.045,.045,(knot-tie).Magnitude,"dfcfac",M.Fabric,false,CFrame.lookAt(mid,knot).Rotation)
 local cross=Vector3.yAxis:Cross(axis)
 local tilt=CFrame.fromAxisAngle(cross.Magnitude>.001 and cross.Unit or Vector3.xAxis,math.acos(math.clamp(axis.Y,-1,1)))
 local latex=part(balloons,"ゴム風船",pos.X,pos.Y,pos.Z,3.17,3.82,3.17,color,nil,false,tilt)
 latex.Shape=Enum.PartType.Ball
 latex.Reflectance=.09
 part(balloons,"結び目",knot.X,knot.Y,knot.Z,.26,.36,.26,color,nil,false,tilt).Shape=Enum.PartType.Ball
end

begin(1,"閉店した売店","98a795")
local kiosk=group(shop,"木造の売店")
part(kiosk,"背板",0,7,-6,25,14,.56,oak,wood,true)
part(kiosk,"腰板",0,2.5,4,25,5,4,"345f56",wood,true)
for j=-11,11 do part(kiosk,"縦桟",j,2.5,6.05,.13,5,.14,"24403c",wood) end
part(kiosk,"窓台",0,5.2,4,26,.44,5,oak,wood,true)
for _,s in {-1,1} do
 part(kiosk,"袖板",s*12.3,7,0,.46,14,12,oak,wood,true)
end
local shutter=group(shop,"窓シャッター")
local sheet=part(shutter,"鋼板",0,9.515,5.35,24.32,8.19,.28,"a59e8c",metal,true)
local function rust(p,face,fade)
 local d=Instance.new("Decal")
 d.Name="浮き錆"
 d.Texture="rbxassetid://127637967312446"
 d.Face,d.Transparency,d.Color3=face,fade,Color3.fromHex("bc7546")
 d.ZIndex,d.Parent=3,p
end
-- 空き店舗と同じ鋼板を窓の高さに合わせ、腐食した下端まで見せる。
local sample=workspace.Unit_Straight_vacant.Vacant_East.Front.Shutter1.ShutterPanel
sheet.Color=sample.Color
for _,texture in sample:GetChildren() do
 if texture:IsA("Texture") and texture.Name=="WeatheredSteel" then
  local d=texture:Clone()
  d.StudsPerTileU=sheet.Size.X/2
  d.StudsPerTileV=sheet.Size.Y
  d.OffsetStudsU,d.OffsetStudsV=0,0
  d.Parent=sheet
 end
end
rust(sheet,Enum.NormalId.Back,.67)
part(shutter,"巻き箱",0,13.22,5.56,24.8,.77,1.06,"817d70",metal,true)
part(shutter,"座板",0,5.62,5.55,24.4,.39,.42,"5c6157",metal,true)
part(shutter,"錠前",0,6.1,5.62,1.36,.64,.19,"746e60",metal)
round(shutter,"鍵穴",0,6.1,5.74,.09,.29,dark,R(0,pi/2,0))
for _,s in {-1,1} do
 part(shutter,"レール",12.14*s,9.5,5.63,.45,8.16,.46,"595d53",metal,true)
 part(shutter,"取っ手",6*s,6.33,5.83,1.56,.15,.16,steel,metal)
 for _,dx in {-.7,.7} do
  part(shutter,"台座",6*s+dx,6.33,5.68,.16,.21,.35,"69645a",metal)
 end
end
for _,p in shutter:GetChildren() do
 if p~=sheet and p.Name~="鍵穴" then
  p.Material=M.CorrodedMetal
  p.Color=p.Color:Lerp(Color3.fromHex("783a1d"),.44)
  rust(p,Enum.NormalId.Back,.24)
 end
end
part(kiosk,"軒裏",0,13.84,1,27,.46,16,dark,wood,true)
local canopy=group(shop,"赤い帆布のひさし")
local wine="8e3633"
local pitch=math.atan(5.7/8)
local length=math.sqrt(8^2+5.7^2)
local slope=R(pitch-pi/2,0,0)
-- 斜面の座標で裂け目の輪郭を決め、切り口の奥に骨組みを通す。
local roof=C(0,17,5)*slope
local half=length/2
local function fabric(m,n,cf,w,h,color)
 local p=part(m,n,cf.X,cf.Y,cf.Z,w,h,.085,color,M.Fabric,false,cf.Rotation)
 return p
end
local ribs=group(canopy,"露出した鉄骨")
for _,x in {-13,-8.8,-4.3,.2,5,10,13} do
 local cf=roof*C(x,0,-.21)
 part(ribs,"垂木",x,cf.Y,cf.Z,.19,length,.25,"79452b",M.CorrodedMetal,false,slope)
end
for _,y in {-half+.1,-.87,half-.13} do
 local cf=roof*C(0,y,-.34)
 part(ribs,"横骨",0,cf.Y,cf.Z,29.2,.21,.23,"633721",M.CorrodedMetal,false,slope)
end
local torn=group(canopy,"裂けた帆布")
local edge={{-14.7,-half},{-9.6,-half},{-8.4,-2.7},{-8.13,-3.24},
 {-7.24,.52},{-6.86,-.25},{-6.38,1.35},{-5.22,1.92},{-4.97,3.35},
 {-4.69,1.89},{-3.42,1.48},{-3.15,.55},{-2.98,1.18},{-1.82,.26},
 {-.88,-2.63},{-.48,-1.85},{.54,-half},{14.7,-half}}
for i=2,#edge do
 local x0,y0=table.unpack(edge[i-1])
 local x1,y1=table.unpack(edge[i])
 local bottom=math.max(y0,y1)
 local w,h=x1-x0,half-bottom
 local panel=fabric(torn,"日焼けした帆布",roof*C((x0+x1)/2,half-h/2,0),w,h,wine)
 artwork(panel,.503+.494*(x0+14.7)/29.4,.003,.494*w/29.4,.494*h/length).Transparency=.18
 if y0~=y1 then
  local dy=math.abs(y1-y0)
  local rot=CFrame.fromMatrix(Vector3.zero,Vector3.zAxis*(y0>y1 and 1 or -1),-Vector3.yAxis)
  local cf=roof*C((x0+x1)/2,(y0+y1)/2,0)*rot
  local tip=part(torn,"裂け目",cf.X,cf.Y,cf.Z,.085,dy,w,"853530",M.Fabric,false,cf.Rotation)
  tip.Shape=Enum.PartType.Wedge
  local ink=artwork(tip,.503+.494*(x0+14.7)/29.4,.003+.494*h/length,.494*w/29.4,.494*dy/length,
   y0>y1 and Enum.NormalId.Right or Enum.NormalId.Left)
  ink.Transparency=.29
 end
end
-- 裂け目の上部に短い布切れを残す。
local function flap(x,y,w,h,angle,twist)
 local joint=roof*C(x,y,.075)*R(angle,0,twist)
 local cloth=fabric(torn,"垂れた布",joint*C(0,-h/2,0),w,h,"87332e")
 artwork(cloth,.55,.15,w*.016,h*.046).Transparency=.34
 local root=joint*C(0,-h,0)*R(-.34,.12,0)
 for j=-2,2 do
  local len=.33+((j+3)*.83%1)*1.55
  local strand=root*C(j*w/5,0,0)*R(.08*j,0,.055*j)
  fabric(torn,"ほつれ",strand*C(0,-len/2,0),w*.19,len,j%2==0 and "732922" or "9b4540")
 end
end
flap(-3.81,1.68,.54,1.12,.73,.04)
part(canopy,"背面",0,17,-6.72,29.4,5.7,.18,wine,M.Fabric)
part(canopy,"天面",0,19.85,-2.9,29.4,.23,7.8,wine,M.Fabric)
for _,span in {{-14.7,-9.6},{.54,14.7}} do
 local x,w=(span[1]+span[2])/2,span[2]-span[1]
 part(canopy,"前垂れ",x,13.85,9,w,.68,.21,wine,M.Fabric)
 part(canopy,"縁取り",x,13.51,9,w,.1,.24,"582621",M.Fabric)
end
for _,s in {-1,1} do
 local x=s*14.56
 part(canopy,"側面",x,17,-2.9,.24,5.7,7.8,wine,M.Fabric)
 local endCap=part(canopy,"三角マチ",x,17,5,.24,5.7,8,wine,M.Fabric,false,R(0,pi,0))
 endCap.Shape=Enum.PartType.Wedge
 part(canopy,"縫い目",x,17.08,5,.31,length,.27,"6d302b",M.Fabric,false,slope)
 pendant(s*6.45,13.61,8.02,10.8)
end
local blade=group(shop,"突き出し看板")
local sx,sy,sz=12.14,10.7,9.62
for _,y in {8.78,12.62} do
 part(blade,"持ち送り",sx,y,8.91,.34,.23,6.16,"655c4b",metal)
 part(blade,"取付金具",sx,y,5.92,.85,.8,.17,steel,metal)
end
part(blade,"吊り金具",sx,13.03,8.4,.24,1.39,.32,dark,metal)
part(blade,"アルミ箱",sx,sy,sz,.83,4.7,6.02,"c0b7a4",metal)
for _,s in {-1,1} do
 local rotation=R(0,s*pi/2,0)
 part(blade,"金属の縁",sx+s*.43,sy,sz,5.92,4.62,.13,"e0d6bf",metal,false,rotation)
 local face=part(lit,"日焼けした袖看板",sx+s*.52,sy,sz,5.65,4.34,.09,"ffe9c7",glow,false,rotation)
 artwork(face,.002,.502,.495,.495).Transparency=.04
 for _,y in {sy-2.31,sy+2.31} do
  round(blade,"巻き縁",sx+s*.43,y,sz,5.93,.17,steel,R(0,pi/2,0))
 end
end

-- 軒裏と取付面の位置を保ち、両面の発光板も枠と同じ倍率で縮める。
local signScale=.425
local anchor=blade["アルミ箱"].CFrame:PointToWorldSpace(V(0,3.025,-3.785))
local function resizeBlade(p)
 local cf=p.CFrame
 p.Size*=signScale
 p.CFrame=C(anchor+(cf.Position-anchor)*signScale)*cf.Rotation
end
for _,p in blade:GetChildren() do
 resizeBlade(p)
 p.Material=M.CorrodedMetal
 local box=p.Name=="アルミ箱"
 p.Color=Color3.fromHex(box and "93451f" or p.Name=="巻き縁" and "5d2c19" or "80472b")
 for _,face in {Enum.NormalId.Back,Enum.NormalId.Front,Enum.NormalId.Top,Enum.NormalId.Bottom} do
  rust(p,face,box and .06 or .24)
 end
end
local case=blade["アルミ箱"]
local origin=frame:ToObjectSpace(case.CFrame)
local peeling=Instance.new("Decal")
peeling.Name="剥離した塗膜"
peeling.Face,peeling.Texture=Enum.NormalId.Back,"rbxassetid://79571179437687"
peeling.Color3,peeling.Transparency=Color3.fromHex("e4cfa3"),.49
peeling.ZIndex,peeling.Parent=4,case
for _,s in {-1,1} do
 local z=origin.Z+case.Size.Z/2
 local y=origin.Y+.79*s
 round(blade,"錆びた鋲",origin.X,y,z+.021,.06,.127,"391f16",R(0,pi/2,0),M.CorrodedMetal)
end
for _,p in lit:GetChildren() do
 if p.Name=="日焼けした袖看板" then resizeBlade(p) end
end

begin(2,"飲み物の自販機","aab9ae")
for i=-1,1 do
 local vm=source:Clone()
 vm.Name=({"みどりサイダー","夕焼けオレンジ","純喫茶 琥珀"})[i+2]
 vm:PivotTo(frame*C(i*6.1,8.04,0)*vm.BakedEnamel.CFrame:ToObjectSpace(vm:GetPivot()))
 vm.Parent=shop
 if i==0 then continue end
 vm.BakedEnamel.Color=Color3.fromHex(i==1 and "603726" or "21716c")
 local panel=vm.ControlledLighting.Marquee
 panel:ClearAllChildren()
 printOn(panel,i==1 and 0 or 384,576,384,144)
 for _,can in vm:GetChildren() do
  if can.Name~="DrinkSample" then continue end
  local slot=math.round(frame:PointToObjectSpace(can.Can.Position).X/.811-i*6.1/.811+3.5)
  local flavor=(i==1 and {5,5,5,5,5,1} or {4,4,3,3,6,2})[slot]
  can:SetAttribute("Flavor",({"オレンジ","リンゴ","メロン","サイダー","コーヒー","レモン"})[flavor])
  for _,strip in can:GetChildren() do
   if strip.Name~="Label" then continue end
   local ink=strip.Print
   local dx=ink.UVOffset.X% (1/3)
   ink.UVOffset=Vector2.new((flavor-1)%3/3+dx,math.floor((flavor-1)/3)*.5+.0065)
   if flavor==5 and slot<=4 then
    ink.Color3=Color3.fromHex(({"fff2d6","efbf85","957c72","fffdf3"})[slot])
   end
  end
  if flavor==5 and slot<=4 then
   local x=(slot-3.5)*.811+i*6.1
   printOn(part(vm,"珈琲ラベル",x,12.68,3.1,.44,1.04,.025,blue),64*(10+slot),864,64,160)
  end
 end
end
local rest=group(shop,"休憩所")
local lounge=source.Parent
duplicate(rest,lounge.VinylBench,"Rail",C(0,1.94,12)*R(0,pi,0))
duplicate(rest,lounge.StainlessAshtray,"Collision",C(12,2,10))
for _,x in {-6,6} do
 pendant(x,24.94,6,17.45,.72,12)
end

begin(3,"立ち食いそば 夕月","ceb585")
local stall=group(shop,"厨房と立ち食い台")
part(stall,"背壁",0,8,-7.5,27,16,.5,oak,wood,true)
part(stall,"調理台",0,2.5,-5,26,5,4,steel,metal,true)
part(stall,"天板",0,5.1,-5,26.5,.35,4.3,"cac5ac",metal,true)
part(stall,"腰板",0,2.45,6,26,4.9,3.5,oak,wood,true)
for i=-12,12 do part(stall,"板目",i,2.45,7.76,.09,4.9,.12,dark,wood) end
part(stall,"カウンター",0,5.19,6,27,.58,5,"b27344",wood,true)
part(stall,"鼻隠し",0,14,0,29,.75,17,dark,wood,true)
for _,s in {-1,1} do
 part(stall,"柱",s*13.6,7,4,.68,14,.68,dark,wood,true)
 part(stall,"側板",s*13.6,7,-2,.62,14,11.8,oak,wood,true)
 part(stall,"吊り金具",s*8.75,13.77,8.85,.23,.24,1.8,dark,metal)
 pendant(s*8.75,13.65,9.43,10.66,1.65,16)
end
sign(0,17.84,6,25,2)
round(stall,"暖簾棒",0,13.34,7,25,.19,oak,CFrame.identity,wood)
for j=0,5 do
 local x=(j-2.5)*3.92
 local cloth=part(stall,"暖簾",x,11.55,7,3.81,3.65,.12,blue,M.Fabric)
 if j==2 or j==3 then
  artwork(cloth,.503+(j-2)*.248,.698,.246,.299)
 else
  artwork(cloth,.506,.506,.23,.18)
 end
end
local flags=workspace.Unit_TJunction_foodcourt["軽食コーナー"]["のぼりと赤提灯"]["のぼり"]
duplicate(shop,flags["そば"],"注水台",C(-15.6,.32,8.28)*R(0,-.25,0)*R(0,0,pi/2)).Name="そばののぼり"
for j=0,4 do
 printOn(part(stall,"短冊",(j-2)*2.56,9.41,-7.13,2.18,6,.17,cream,wood),64*j,864,64,160)
end
for _,x in {-9,9} do
 round(stall,"寸胴",x,6.8,-5,3,3.72,steel)
 round(stall,"蓋",x,8.35,-5,.19,3.87,"c9c5ac")
 round(stall,"つまみ",x,8.58,-5,.32,.85,dark)
 round(stall,"箸立て",x,6.22,5,1.48,1.14,"822d20")
 for j=-2,2 do round(stall,"割箸",x+j*.16,7.46,5,1.89,.12,cream,R(0,0,pi/2-j*.06),wood) end
 round(stall,"七味",x+1.45,6.04,5,1.1,.69,red)
 round(stall,"七味の蓋",x+1.45,6.65,5,.13,.73,dark)
end
-- カウンター上の空の丼。球の内側と上部を抜き、薄い口縁と高台を付ける。
local function emptyBowl(counter)
 local geo=game:GetService("GeometryService")
 local bowl=Instance.new("Model")
 bowl.Name="空の丼"
 local base=counter.CFrame*C(-3,counter.Size.Y/2,.63)
 local function blank(shape,size,cf,color)
  local p=Instance.new("Part")
  p.Shape,p.Size,p.CFrame=shape,size,cf
  p.Color,p.Material=Color3.fromHex(color),M.SmoothPlastic
  p.Anchored,p.CanCollide,p.CanTouch=true,false,false
  return p
 end
 local function finish(p,name)
  p.Name,p.CFrame=name,base*p.CFrame
  p.Anchored,p.CanCollide,p.CanTouch=true,false,false
  p.Reflectance=.05
  p.Parent=bowl
 end
 local function cut(name,body,tools)
  local pieces=geo:SubtractAsync(body,tools)
  assert(#pieces==1,name)
  local p=pieces[1]
  p.Color,p.Material=body.Color,body.Material
  if p:IsA("PartOperation") then p.UsePartColor=true end
  finish(p,name)
  body:Destroy()
  for _,tool in tools do tool:Destroy() end
 end
 local ball=Enum.PartType.Ball
 cut("朱塗りの鉢",blank(ball,V(3.14,3.14,3.14),C(0,1.67,0),"872f21"),{
  blank(ball,V(2.94,2.94,2.94),C(0,1.69,0),"872f21"),
  blank(Enum.PartType.Block,V(4,3,4),C(0,2.75,0),"872f21")
 })
 local function disk(y,h,d)
  return blank(Enum.PartType.Cylinder,V(h,d,d),C(0,y,0)*R(0,0,pi/2),"301d19")
 end
 cut("黒い口縁",disk(1.265,.075,3.06),{disk(1.265,.22,2.78)})
 finish(disk(.105,.21,1.16),"高台")
 return bowl
end
emptyBowl(stall["カウンター"]).Parent=stall

local count=0
for _,m in shops do
 local old=unit:FindFirstChild(m.Name)
 assert(not old or old:GetAttribute("PopcornBuild"),m.Name)
 for _,p in m:GetDescendants() do
  if not p:IsA("BasePart") then continue end
  local cf=unit.Floor.CFrame:ToObjectSpace(p.CFrame)
  local h=p.Size/2
  local e=cf.RightVector:Abs()*h.X+cf.UpVector:Abs()*h.Y+cf.LookVector:Abs()*h.Z
  local a,b=cf.Position:Abs()-e,cf.Position:Abs()+e
  assert(p.Anchored and math.min(a.X,a.Z)>=15.999 and math.max(b.X,b.Z)<=54 and a.Y>=.749 and b.Y<=25.75,p:GetFullName()..tostring(a)..tostring(b))
  count+=1
 end
end
for _,m in shops do
 local old=unit:FindFirstChild(m.Name)
 if old then old:Destroy() end
 m.Parent=unit
end
unit:SetAttribute("MaxUses",99)
return count
