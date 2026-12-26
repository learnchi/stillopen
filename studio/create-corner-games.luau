-- Studio 編集モード用。+Z が各台の正面。遊技の処理はまだ接続しない。
local unit=workspace.Unit_Corner_games
local old=unit:FindFirstChild("ゲームコーナー")
assert(not old or old:GetAttribute("Builder")=="CornerGames")
local floor=unit.Floor.CFrame*CFrame.new(0,.75,0)
local C,R,V,M,F=CFrame.new,CFrame.Angles,Vector3.new,Enum.Material,Enum.NormalId
local pi=math.pi
local wood,steel,plastic,neon=M.Wood,M.Metal,M.SmoothPlastic,M.Neon
local ink,white,chrome,red,gold,blue,mint,oak="272326","efdeb5","bdbbad","b63924","e4a426","254667","247974","785039"
local function group(parent,name)
 local m=Instance.new("Model")
 m.Name,m.Parent=name,parent
 return m
end
local root=group(nil,"ゲームコーナー")
root:SetAttribute("Builder","CornerGames")
local frame=floor
local machine,shell,controls,lit,field
local function block(m,n,x,y,z,w,h,d,color,material,solid,rot)
 local p=Instance.new("Part")
 p.Name,p.Size=n,V(w,h,d)
 p.CFrame=frame*C(x,y,z)*(rot or CFrame.identity)
 p.Color,p.Material=Color3.fromHex(color),material or plastic
 p.Anchored,p.CanCollide,p.CanTouch=true,solid==true,false
 p.TopSurface,p.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
 p.Parent=m
 return p
end
local function disk(m,n,x,y,z,h,d,c,axis,mat)
 local p=block(m,n,x,y,z,h,d,d,c,mat or steel,false,axis=="z" and R(0,pi/2,0) or axis=="x" and CFrame.identity or R(0,0,pi/2))
 p.Shape=Enum.PartType.Cylinder
 return p
end
local function arcadeLamp(p,index)
 p:SetAttribute("ArcadeLampIndex",index)
 p:SetAttribute("ArcadeLampColor",p.Color)
end
local function ball(m,n,x,y,z,w,h,d,c,mat)
 local p=block(m,n,x,y,z,w,h,d,c,mat)
 p.Shape=Enum.PartType.Ball
 return p
end
local function mark(p,name,offset)
 local a=Instance.new("Attachment")
 a.Name,a.Position,a.Parent=name or "InteractionPoint",offset or Vector3.zero,p
 return p
end
local function glass(m,x,y,z,w,h,d)
 local p=block(m,"Glass",x,y,z,w,h,d,"bdcfbf",M.Glass)
 p.Transparency=.83
 return p
end
local function decal(p,id,face,alpha)
 local d=Instance.new("Decal")
 d.Texture,d.Face,d.Transparency="rbxassetid://"..id,face or F.Back,alpha or 0
 d.Parent=p
 return d
end
local function printOn(p,x,y,w,h,face,alpha)
 local d=decal(p,"131133178990340",face,alpha)
 d.UVScale,d.UVOffset=Vector2.new(w-6,h-6)/1536,Vector2.new(x+3,y+3)/1536
 return d
end
local function art(p,i,face,alpha)
 local d=decal(p,"119970570842389",face,alpha)
 d.UVScale,d.UVOffset=Vector2.new(.245,.245),Vector2.new(i%4*.25+.0025,math.floor(i/4)*.25+.0025)
 return d
end
local function patina(p,face,amount)
 local d=decal(p,"127637967312446",face,amount or .76)
 d.Color3,d.ZIndex=Color3.fromHex("af774a"),3
 return p
end
local function lamp(p,b,r)
 local l=Instance.new("SurfaceLight")
 l.Face,l.Angle,l.Range,l.Brightness=F.Back,118,r,b
 l.Color,l.Parent=Color3.fromHex("ffe1a1"),p
end
local function marquee(i,x,y,z,w,h)
 patina(block(shell,"MarqueeFrame",x,y,z,w+.28,h+.27,.38,chrome,steel))
 local p=block(lit,"Marquee",x,y,z+.21,w,h,.08,"ffe8ae",neon)
 printOn(p,i%3*512,math.floor(i/3)*128,512,128,F.Back,.085)
 return p
end
local function score(x,y,z,w)
 local p=block(field,"ScoreReels",x,y,z,w,w/4,.1,ink)
 printOn(p,1024,896,512,128)
 return p
end
local function start(id,title,kind,price,x,z,angle)
 frame=floor*C(x,0,z)*R(0,math.rad(angle),0)
 machine=group(root,title)
 machine:SetAttribute("MachineId",id)
 machine:SetAttribute("GameType",kind)
 machine:SetAttribute("PriceYen",price)
 shell=group(machine,"Cabinet")
 field=group(machine,"Playfield")
 controls=group(machine,"Controls")
 lit=group(machine,"ControlledLighting")
 machine.WorldPivot=frame
end
local function pay(x,y,z)
 local m=group(machine,"Payment")
 local price=machine:GetAttribute("PriceYen")
 local col=assert(({[10]=0,[20]=1,[30]=2,[50]=3})[price])
 patina(block(m,"CoinPlate",x,y,z,2.32,1.18,.13,chrome,steel),F.Back,.82)
 local label=block(m,"Price",x-.33,y,z+.086,1.51,.81,.055,white)
 printOn(label,col*256,896,256,128)
 local slot=mark(block(m,"CoinSlot",x+.79,y+.14,z+.11,.135,.64,.12,ink),nil,V(0,0,.13))
 slot:SetAttribute("PriceYen",price)
 disk(m,"ReturnButton",x+.79,y-.32,z+.13,.15,.27,red,"z")
end
local function base(w,h,d,col,material)
 block(shell,"Foot",0,.28,0,w-.36,.56,d-.32,ink,steel,true)
 local p=block(shell,"Body",0,h/2+.25,0,w,h-.5,d,col,material or steel,true)
 patina(p,F.Back,.78)
 for _,side in {F.Left,F.Right} do patina(p,side,.83) end
 return p
end
local function stripe(p,i,face)
 printOn(p,i%3*512,1280,512,256,face)
end
local function rod(m,n,a,b,width,c,mat)
 local mid=(a+b)/2
 return block(m,n,mid.X,mid.Y,mid.Z,width,width,(a-b).Magnitude,c,mat or steel,false,CFrame.lookAt(a,b).Rotation)
end
local function wheel(x,y,z)
 local m=group(controls,"SteeringWheel")
 local hub=mark(disk(m,"Hub",x,y,z,.44,.65,chrome,"z"))
 m.PrimaryPart=hub
 for j=1,18 do
  local a,b=j*pi/9,(j+1)*pi/9
  local v=V(x,y,z)
  local endPt=v+V(math.cos(a),math.sin(a),0)*1.19
  rod(m,"Grip",endPt,v+V(math.cos(b),math.sin(b),0)*1.19,.2,ink,plastic)
  if j%6==0 then rod(m,"Spoke",v,endPt,.17,chrome) end
 end
end

-- 木目のアップライト筐体。画面と操作盤は機種別に差し替えられる。
for i=0,5 do
 local k=math.floor(i/2)
 local title=({"急行レーサー","ペアテニス","月面着陸"})[k+1]
 start("Video0"..(i+1),title..(i%2+1),({"Race","Tennis","Lander"})[k+1],50,-26+i*9,-44,0)
 local color=({"d77325","ce4a21","e5b52b","e3a630","317e77","286371"})[i+1]
 base(7.1,6,6.3,k==0 and ink or oak,wood)
 block(shell,"Upper",0,10.03,-.91,7.1,8.12,4.46,oak,wood,true)
 for _,s in {-1,1} do
  local side=block(shell,"Cheek",3.53*s,10,-.43,.23,8.36,5.47,oak,wood)
  art(side,12+k,s==1 and F.Right or F.Left)
  block(shell,"Edge",3.53*s,10,2.34,.24,8.38,.13,ink,steel)
 end
 patina(block(shell,"Enamel",0,9.91,1.49,6.9,7.84,.41,color,steel))
 block(shell,"Bezel",0,9.64,1.78,5.72,4.69,.25,ink)
 local crt=block(lit,"CRT",0,9.64,1.94,4.97,3.75,.1,"9ec7ac",neon)
 printOn(crt,k*512,512,512,384,F.Back,.045)
 glass(shell,0,9.64,2.04,5,3.8,.07)
 marquee(k,0,13.24,2.23,6.78,1.54)
 block(shell,"Hood",0,14.19,-.25,7.43,.29,6.02,ink,steel)
 block(shell,"ControlDeck",0,6.32,2.54,6.94,.45,2.42,k==1 and color or ink,steel,true,R(-.19,0,0))
 for j=-4,4 do block(shell,"SpeakerSlot",j*.24,6.99,1.72,.095,.31,.06,ink) end
 if k==0 then
  disk(controls,"Column",-.45,6.78,2.7,2.12,.44,ink,"z")
  wheel(-.45,6.78,3.78)
  mark(block(controls,"Pedal",1.84,.86,3.53,1.13,.23,1.18,ink,steel,false,R(.45,0,0)))
  mark(ball(controls,"Shift",2,6.84,3,.61,.68,.61,red))
 elseif k==1 then
  for _,s in {-1,1} do
   mark(disk(controls,s<0 and "Dial1" or "Dial2",s*2.14,6.72,2.67,.47,.96,chrome))
   disk(controls,"DialCap",s*2.14,6.97,2.67,.06,.73,ink)
  end
 else
  disk(controls,"Stick",-.98,6.92,2.62,1,.18,chrome)
  mark(ball(controls,"Joystick",-.98,7.43,2.62,.74,.74,.74,red))
  mark(disk(controls,"Thrust",1.6,6.69,2.68,.29,.77,gold))
 end
 patina(block(shell,"ServiceDoor",0,3.03,3.19,4.48,4.15,.11,"746d5b",steel))
 block(shell,"Return",0,1.84,3.29,.9,.49,.13,ink)
 pay(0,4.04,3.31)
end

local geo=game:GetService("GeometryService")
local function cut(p,tools)
 local parts=geo:SubtractAsync(p,tools)
 assert(#parts==1,p.Name)
 local result=parts[1]
 result.Name,result.Material,result.Color=p.Name,p.Material,p.Color
 result.Anchored,result.CanCollide,result.CanTouch=true,false,false
 if result:IsA("PartOperation") then result.UsePartColor=true end
 result.Parent=p.Parent
 p:Destroy()
 for _,tool in tools do tool:Destroy() end
 return result
end

-- 発射位置に一玉、右の溝と手前の受け皿に予備の玉を残す。
local smartPrint="85480769849431"
local function smartBoard(bed)
 local holes={}
 for j,pos in {{-1.55,-3.31},{.7,-3.31},{-2.39,-1.94},{1.57,-1.94},
  {-1,-.62},{.18,-.62},{-2.44,.85},{-.42,.85},{1.59,.85},{-1.55,2.35},{.74,2.35}} do
  local x,z=table.unpack(pos)
  table.insert(holes,disk(nil,"Cut",x,0,z,.7,.69,ink))
  disk(field,"Pocket"..j,x,-.107,z,.04,.78,"241e1b")
  local col=({[3]=gold,[4]=gold,[7]=blue,[8]=red,[9]=blue})[j]
  if col then
   local collar=disk(field,"Rim",x,.16,z,.15,.95,col,nil,plastic)
   cut(collar,{disk(nil,"Cut",x,.16,z,.52,.7,ink)})
  end
  for _,s in {-1,1} do
   disk(field,"Pin",x+s*.385,.29,z-.12,.42,.065,chrome)
  end
 end
 local board=cut(bed,holes)
 local clouds=decal(board,smartPrint,F.Top,.09)
 clouds.UVOffset,clouds.UVScale=Vector2.new(0,.325),Vector2.new(1,.675)
 for j=-4,4 do
  disk(field,"Pin",-.42+j*.59,.29,1.55+.028*j*j,.42,.063,chrome)
 end
 local lane=group(field,"LaunchLane")
 block(lane,"Channel",2.98,.1,.36,1.02,.03,9.91,"243346",steel)
 block(lane,"Guide",2.43,.35,.42,.12,.53,9.83,chrome,steel)
 block(lane,"Stop",2.98,.32,4.99,.99,.45,.18,chrome,steel)
 block(lane,"Deflector",2.94,.35,-4.89,.12,.5,1.43,chrome,steel,false,R(.79,0,0))
 block(field,"BallReturn",-.52,.11,4.57,6.06,.05,1.49,"a6a398",steel)
 block(field,"Lip",-.52,.24,3.82,6.06,.31,.1,chrome,steel)
 block(shell,"FrontRail",0,.34,5.39,7.24,.73,.25,"23538a",steel)
 local function marble(parent,name,x,z)
  return ball(parent,name,x,.425,z,.57,.57,.57,"ffffff",plastic)
 end
 mark(marble(lane,"Ball",2.98,4.6))
 for j=1,5 do marble(lane,"Reserve"..j,2.98,4.6-j*.59) end
 for j=0,8 do marble(field,"ReturnBall",-3.09+j*.61,4.93) end
 for _,x in {-3.1,-2.49,.18,1.36,1.97} do marble(field,"ReturnBall",x,4.32) end
end

-- 絵ガラスと木箱を貫く窓の奥に、横軸を中心に回せる独立した数字ドラムを並べる。
local function pinballSign(box,i)
 local y=8.57
 local panel=block(lit,"Backglass",0,11.73,-4.89,7.12,8.43,.18,"fff1c8",neon)
 local function window(p)
  return cut(p,{block(nil,"Cut",0,y,-5.5,3.18,.94,2,ink)})
 end
 window(box).CanCollide=true
 art(window(panel),i,F.Back,.065)
 local counter=group(field,"ScoreReels")
 block(counter,"Shadow",0,y,-6.26,3.24,1.1,.12,"171410")
 for _,s in {-1,1} do
  block(counter,"Bezel",0,y+s*.52,-4.78,3.41,.12,.11,ink,steel)
  block(counter,"Jamb",s*1.64,y,-4.78,.12,.93,.11,ink,steel)
 end
 for j=1,5 do
  local x=(j-3)*.612
  local reel=group(counter,"Reel"..j)
  reel:SetAttribute("Digit",0)
  reel.PrimaryPart=disk(reel,"Drum",x,y,-5.58,.59,1.18,"f1dfb8","x",plastic)
  local face=block(reel,"DigitFace",x,y,-4.987,.575,.72,.034,white)
  -- 料金表と共用の印刷素材から、左端のゼロ一桁を切り出す。
  printOn(face,1029,904,75,112,F.Back)
 end
end

-- 弾き台は盤面に沿ったローカル座標で球とレバーを配置する。
for i=0,5 do
 local smart=i>=4
 local name=({"オービット","波乗り","急行列車","深海","スマートボール白","スマートボール赤"})[i+1]
 start("Table0"..(i+1),name,smart and "SmartBall" or "Pinball",smart and 10 or 20,-42,-33+i*9.4,90)
 local paint=({blue,mint,red,blue,white,red})[i+1]
 for _,s in {-1,1} do
  for _,j in {-1,1} do
   block(shell,"Leg",s*3,1.99,j*5.04,.44,3.98,.5,chrome,steel,true)
   disk(shell,"Leveler",s*3,.1,j*5.04,.2,.76,ink)
  end
 end
 local body=block(shell,"Body",0,4.63,0,7.47,2.27,12.35,paint,steel,true)
 local top=smart and 13.6 or 16.32
 local box=block(shell,"Backbox",0,(top+5.55)/2,-5.66,7.73,top-5.55,1.29,paint,wood,true)
 if smart then
  local sign=block(shell,"SmartBallSign",0,10.38,-4.89,7.24,5.9,.19,white,steel)
  decal(sign,smartPrint,F.Back,.04)
 else
  pinballSign(box,i)
 end
 pay(0,4.58,6.21)
 disk(controls,"PlungerRod",2.92,4.84,6.52,1,.19,chrome,"z")
 mark(ball(controls,"Plunger",2.92,4.84,7,.63,.63,.45,ink))
 local save=frame
 frame=save*C(0,6.17,.5)*R(.078,0,0)
 local bed=block(field,"Board",0,0,0,7.21,.17,11,smart and "d6b784" or paint,wood)
 if not smart then
  -- 盤面の手前は下箱と接するので、両方に同じ落下口を切る。
  local function drain(p)
   return cut(p,{block(nil,"Cut",0,-.22,4.84,1.98,1.14,1.14,ink)})
  end
  body=drain(body)
  body.CanCollide=true
  art(drain(bed),i+4,F.Top)
  block(field,"Drain",0,-.48,4.84,2.01,.08,1.15,"080708")
  for _,s in {-1,1} do
   block(field,"DrainWall",s*.975,-.19,4.84,.04,.54,1.14,"141111")
   block(field,"DrainWall",0,-.19,4.84+s*.55,1.96,.54,.04,"141111")
  end
 end
 for _,side in {F.Left,F.Right} do stripe(body,i,side) end
 for _,s in {-1,1} do
  block(shell,"SideRail",s*3.62,.29,0,.23,.9,11.2,chrome,steel)
  if not smart then
   mark(disk(controls,s<0 and "LeftButton" or "RightButton",s*3.83,-.54,3.53,.24,.52,red,"x"))
   local flipper=block(field,s<0 and "LeftFlipper" or "RightFlipper",s*1.16,.21,3.8,1.87,.25,.4,white,plastic,false,R(0,-s*.34,0))
   flipper.PivotOffset=C(.8*s,0,0)
   block(field,"Guide",s*2.48,.24,2.55,.19,.29,2.61,chrome,steel,false,R(0,-s*.44,0))
  end
 end
 if smart then
  smartBoard(bed)
 else
  for j,pos in {{-1.59,-2.68},{1.59,-2.68},{0,-1},{-2,.52},{2,.52}} do
   local x,z=table.unpack(pos)
   disk(field,"Bumper"..j,x,.29,z,.41,1.12,chrome)
   arcadeLamp(disk(lit,"BumperCap",x,.52,z,.11,.87,j%2==0 and "ffc147" or "ee5436",nil,neon),j)
  end
  ball(field,"Ball",3.05,.33,3.24,.47,.47,.47,chrome,steel).Reflectance=.39
  if name=="深海" then
   -- Roblox Pinball Bumper Low Bells 01。生成後にサーバーから鳴らす。
   local bell=Instance.new("Sound")
   bell.Name="PinballBell"
   bell.SoundId="rbxassetid://16480571476"
   bell.Volume=.6
   bell.RollOffMode=Enum.RollOffMode.InverseTapered
   bell.RollOffMinDistance=9
   bell.RollOffMaxDistance=62
   bell.Parent=field.Bumper3
  end
 end
 glass(shell,0,.75,0,7.05,.06,10.96)
 frame=save
end

-- 青い盤面、アルミの縁と赤い側板。両端に独立した操作位置を置く。
for j=1,2 do
 start("Hockey0"..j,"エアホッケー"..j,"AirHockey",50,j==1 and -12 or 8,-15,0)
 for _,s in {-1,1} do
  for _,k in {-1,1} do
   block(shell,"Leg",s*4.77,1.93,k*8.21,1.31,3.86,1.44,ink,steel,true)
  end
 end
 local box=block(shell,"BlowerBox",0,4.11,0,12.36,2.12,21.55,"c34426",steel,true)
 for _,f in {F.Left,F.Right,F.Back,F.Front} do patina(box,f,.61) end
 block(field,"Rink",0,5.23,0,11.77,.18,20.96,"32699c")
 block(field,"CenterLine",0,5.334,0,11.76,.027,.13,gold)
 for _,s in {-1,1} do
  block(shell,"Bank",s*6,5.38,0,.65,.47,21.89,chrome,steel)
  for k=-4,4 do disk(shell,"Bolt",s*6,5.63,k*2.48,.05,.15,ink) end
  for _,k in {-1,1} do block(shell,"EndRail",k*4,5.38,s*10.61,4.28,.47,.59,chrome,steel) end
  block(field,s==1 and "Goal1" or "Goal2",0,5.21,s*10.66,3.98,.47,.24,ink)
  block(shell,"GoalCover",0,5.69,s*10.83,4.56,.35,1.21,red,steel)
  local mallet=group(controls,s==1 and "Mallet1" or "Mallet2")
  local x,z=s*1.8,s*(6+j*.54)
  mallet.PrimaryPart=mark(disk(mallet,"Base",x,5.47,z,.27,1.58,white,nil,plastic),nil,V(0,.47,0))
  disk(mallet,"Handle",x,5.89,z,.69,.63,white,nil,plastic)
  ball(mallet,"Knob",x,6.19,z,.67,.49,.67,white)
 end
 disk(field,"Puck",j==1 and 1 or -2,5.45,1-j,.21,1.19,red,nil,plastic)
 pay(-4.11,4.16,10.82)
end
start("Mole01","モグラたいじ","Mole",30,29,-18,0)
base(11.8,4.8,9.28,"e7b328")
block(field,"Turf",0,4.91,0,11.95,.28,9.52,"497447",M.Grass)
for _,s in {-1,1} do
 for k=0,3 do
  local a=s*k*pi/8
  local x,z=5.69*math.sin(a),-4.51*math.cos(a)
  if k>0 or s==1 then
   block(shell,"Fence",x,6.12,z,2.2,1.99,.16,"72976b",M.Fabric,false,R(0,-a,0))
   block(shell,"Handrail",x,7.15,z,2.21,.13,.18,chrome,steel,false,R(0,-a,0))
   disk(shell,"Post",x,6.19,z,2.29,.16,chrome)
  end
 end
 disk(shell,"SignPost",s*2.2,8.23,-4.38,6.44,.19,chrome)
end
local function moleTexture(p,face,tile,fade)
 local d=decal(p,"98812782515955",face,fade)
 d.UVOffset=Vector2.new(tile%2*.5+.003,math.floor(tile/2)*.5+.003)
 d.UVScale=Vector2.new(.494,.494)
 return d
end
local backbox=block(shell,"Backbox",0,11.14,-4.34,6.97,8,.54,"ad9073",M.CorrodedMetal)
for _,face in {F.Back,F.Front,F.Left,F.Right,F.Top,F.Bottom} do
 moleTexture(backbox,face,(face==F.Back or face==F.Front) and 2 or 3,.09)
end
for _,s in {-1,1} do
 for _,y in {7.28,13.31,14.95} do
  disk(shell,"錆びた鋲",s*3.34,y,-4.04,.1,.155,"713413","z",M.CorrodedMetal)
 end
end
-- 絵柄の縦横比を保ったまま胸元をくり抜き、表示面を奥に置く。
local yScore=8.58
local holes={}
local scoreBoard=group(lit,"NixieScore")
local function digit(name,x,value)
 local tube=block(scoreBoard,name,x,yScore,-4.038,1.49,1.49,.042,"ffc048",neon)
 tube:SetAttribute("Digit",value)
 local mask=decal(tube,"109312259659898",F.Back)
 mask.Name="CathodeMask"
 mask.UVScale=Vector2.new(.2,.5)
 mask.UVOffset=Vector2.new(value%5*.2,math.floor(value/5)*.5)
end
for _,s in {-1,1} do
 local x=s*.838
 table.insert(holes,disk(nil,"Cut",x,yScore,-3.96,.65,1.39,ink,"z"))
 local bezel=disk(shell,"TubeRim",x,yScore,-3.916,.12,1.59,"4b3829","z",M.CorrodedMetal)
 cut(bezel,{disk(nil,"Cut",x,yScore,-3.916,.55,1.34,ink,"z")})
 digit(s<0 and "Tens" or "Ones",x,0)
end
local picture=cut(block(lit,"MoleArt",0,10.37,-3.96,6.41,5.92,.08,white,neon),holes)
art(picture,8,F.Back,.05)
marquee(3,0,14.16,-4,6.45,1.44)
for j,pos in {{-3,2.87},{0,2.18},{2.83,2.96},{-3.8,-.16},{-1.31,-.63},{1.48,-.56},{3.81,-.1},{0,-2.99}} do
 local x,z=table.unpack(pos)
 local rim=disk(field,"RubberRing",x,5.14,z,.21,1.99,"784733",nil,plastic)
 moleTexture(rim,F.Right,1,.24)
 disk(field,"Hole",x,5.26,z,.08,1.56,ink)
 local mole=group(field,"Mole"..j)
 local raised=j==2 or j==6
 local y=raised and 5.9 or 4.65
 local saved=frame
 frame=frame*C(x,y,z)*R(0,math.rad(j==2 and -9 or 14),0)
 local head=mark(ball(mole,"Head",0,0,0,1.42,1.82,1.34,"563323"))
 mole.PrimaryPart=head
 for _,face in {F.Back,F.Front,F.Left,F.Right,F.Top} do moleTexture(head,face,0,.12) end
 -- 古い成形ゴムの顔。突き出した鼻のすぐ下に赤い口を置く。
 local snout=ball(mole,"Snout",0,.35,.49,.68,.58,.51,"72412b")
 moleTexture(snout,F.Back,0,.24)
 ball(mole,"Mouth",0,.231,.713,.364,.314,.13,"260e0c")
 ball(mole,"Tongue",0,.197,.769,.284,.205,.085,"c12219")
 ball(mole,"Nose",0,.433,.704,.413,.316,.29,"110f13").Reflectance=.11
 for _,s in {-1,1} do
  local eye=ball(mole,"Eye",s*.414,.485,.342,.183,.196,.178,"0b0909")
  eye.Reflectance=.085
  ball(mole,"Glint",s*.414-.026,.532,.413,.038,.04,.027,"e2d4ac")
  local paw=ball(mole,"Paw",s*.427,-.428,.46,.368,.487,.31,"bb9663")
  paw.CFrame*=R(0,0,s*.41)
  for k=-1,1 do
   local nail=ball(mole,"Claw",s*.409+k*.087,-.315,.563,.069,.191,.079,"dcc392")
   nail.CFrame*=R(0,0,s*.36)
  end
 end
 frame=saved
end
local hammer=group(controls,"Mallet")
hammer.PrimaryPart=mark(block(hammer,"Handle",4.85,5.5,3.83,.29,.31,3.29,"8d613f",wood))
patina(hammer.PrimaryPart,F.Top,.51)
local grip=disk(hammer,"Grip",4.85,5.5,4.77,1.34,.46,"674536","z",plastic)
moleTexture(grip,F.Top,1,.34)
local rubber=disk(hammer,"RubberHead",4.85,5.69,2.3,1.72,1.27,"575d46","x",plastic)
for _,side in {F.Left,F.Right,F.Top,F.Bottom,F.Front,F.Back} do
 local endFace=side==F.Left or side==F.Right
 local d=moleTexture(rubber,side,1,endFace and .08 or .45)
 d.Color3=Color3.fromHex(endFace and "daad83" or "998e64")
 decal(rubber,"79571179437687",side,endFace and .36 or .53).ZIndex=2
end
local tape=disk(hammer,"Tape",4.85,5.69,2.3,.67,1.31,"963e2d","x",M.Fabric)
for _,side in {F.Top,F.Bottom,F.Front,F.Back} do
 moleTexture(tape,side,1,.53)
 decal(tape,"11254907942",side,.42).ZIndex=2
end
for j=1,4 do
 block(hammer,"ほつれ",5.18+j*.032,6.33,2.23+.085*j,.13+j*.016,.03,.043,"b79062",M.Fabric,false,R(0,j*.14,0))
end
pay(3.2,3.69,4.68)

-- 古いパンチング台の焼付塗装と、景品の包み紙に使う絵柄。
local function swatch(p,face,u,v,w,h,alpha)
 local d=decal(p,"97968964371521",face,alpha)
 d.UVOffset=Vector2.new(u+.003,v+.003)
 d.UVScale=Vector2.new(w-.006,h-.006)
 return d
end
local function chipped(p)
 for _,f in {F.Back,F.Front,F.Left,F.Right,F.Top,F.Bottom} do
  swatch(p,f,.5,0,.5,.5,.17)
 end
 return p
end
start("Punch01","ボクシング","Punch",20,43,-19,-14)
local faded="647785"
local plate=block(shell,"Footplate",0,.17,0,7,.34,8.3,"544f48",M.DiamondPlate,true)
patina(plate,F.Top,.32)
chipped(block(shell,"Tower",0,7.42,-2.27,6.7,14.5,2.9,faded,steel,true))
local boxer=block(shell,"Boxer",-1.19,5.47,-.77,3.88,9.02,.16,"b29d77",steel)
art(boxer,9,F.Back,.31).Color3=Color3.fromHex("dbc8a2")
decal(boxer,"79571179437687",F.Back,.43).ZIndex=2
patina(boxer,F.Back,.56)
local meter=block(shell,"Meter",0,12.36,-.71,6.33,2.44,.22,"c4b28d",steel)
patina(meter,F.Back,.47)
for i=-3,3 do
 disk(shell,"Socket",i*.78,11.97,-.54,.19,.58,ink,"z")
 local on=i==-3
 disk(on and lit or field,"Level"..(i+4),i*.78,11.97,-.41,.15,.4,on and "cf923c" or "713527","z",on and neon or plastic)
end
local pad=block(shell,"Padding",0,10.56,-.38,6.79,1.26,1.02,"404756")
swatch(pad,F.Back,.02,.34,.45,.15,.18)
chipped(block(shell,"Canopy",0,14.36,.41,7.01,1.29,8.41,faded,steel))
-- 興行ポスター風の専用看板。印刷面の退色に薄く錆を重ねる。
patina(block(shell,"MarqueeFrame",0,14.32,4.59,7.18,1.71,.38,chrome,steel))
local header=block(lit,"Marquee",0,14.32,4.8,6.9,1.44,.08,"c9a368",neon)
decal(header,"117935992197854",F.Back,.07).Color3=Color3.fromHex("f4e7d0")
patina(header,F.Back,.78)
for _,s in {-1,1} do
 patina(block(shell,"錆びた縁",s*3.26,6.91,-.72,.18,13.15,.23,"85583b",M.CorrodedMetal),F.Back,.29)
 for j=1,6 do disk(shell,"鋲",s*3.23,j*2.03,-.54,.09,.17,"604830","z",M.CorrodedMetal) end
end
local bag=group(controls,"PunchBag")
bag.PrimaryPart=disk(bag,"Pivot",0,13.51,2.52,.54,.63,"785e40",nil,M.CorrodedMetal)
disk(bag,"Collar",0,12.81,2.52,.89,.4,ink)
local leather=mark(ball(bag,"Bag",0,10.89,2.52,2.78,3.59,2.78,"463c34"))
swatch(leather,F.Back,0,0,.5,.5,.03)
for _,side in {F.Left,F.Right,F.Front,F.Bottom,F.Top} do
 swatch(leather,side,0,.32,.38,.17,.14)
end
local seam=disk(bag,"Stitching",0,11.58,2.52,.145,2.62,"826952",nil,plastic)
patina(seam,F.Back,.35)
-- 割れた縫い目に沿って、芯の詰め物と切れた糸がのぞく。
for j=-2,2 do
 local x,y=j*.144,j*.156
 local z=2.52+1.39*math.sqrt(1-(x/1.39)^2-(y/1.795)^2)
 local tuft=ball(bag,"中綿",x,10.89+y,z-.027,.16,.21,.16,j%2==0 and "b79b70" or "d2b885",M.Fabric)
 tuft.CFrame*=R(0,0,-.51)
 if j%2==0 then rod(bag,"ほつれ",V(x+.09,10.89+y,z),V(x+.17,10.64+y,z+.09),.025,"a68b65",M.Fabric) end
end
pay(1.98,1.53,-.58)
patina(machine.Payment.CoinPlate,F.Back,.42)

start("Gallery01","荒野の射的","Gallery",20,34,-44,-12)
base(9.45,6.16,6.78,oak,wood)
block(shell,"Back",0,10.67,-2.96,9.45,9.02,.69,oak,wood)
art(block(lit,"Landscape",0,10.04,-2.52,8.68,7.3,.1,white,neon),10,F.Back,.06)
for _,s in {-1,1} do
 block(shell,"Side",4.49*s,10.24,0,.52,8.57,6.87,oak,wood,true)
 block(shell,"Lining",4.17*s,10.24,0,.12,8.17,6.81,red,steel)
end
for j=0,1 do
 local y,z=7.1+j*2.33,1.14-j*2.25
 block(field,"Track",0,y,z,8.48,.28,.55,"624632",wood)
 for k=-1,1 do
  local target=group(field,"Target"..(j*3+k+2))
  local x=k*2.58+.39*j
  target.PrimaryPart=block(target,"Pivot",x,y+.14,z,.17,.34,.17,chrome)
  for t=0,2 do
   disk(target,"Ring",x,y+1,z+t*.087,.105,1.39-t*.45,t==1 and white or red,"z")
  end
 end
end
glass(shell,0,10.14,3.22,8.37,7.83,.09)
block(shell,"Header",0,14.81,0,9.66,2.47,7,red,steel)
marquee(5,0,14.88,3.61,9.36,2.16)
block(shell,"Plinth",0,3.19,5.19,2.71,6.38,4.39,oak,wood,true)
block(shell,"SightDeck",0,6.33,5.05,3.65,.34,5.02,red,steel)
local aim=group(controls,"Aim")
aim.PrimaryPart=disk(aim,"Swivel",0,6.74,6,.54,1.02,chrome)
block(aim,"PaintedStock",0,7.2,6.34,.75,.76,3.92,red,wood)
disk(aim,"OpticalTube",0,7.53,4.51,3.75,.46,blue,"z")
disk(aim,"OrangeTip",0,7.53,2.74,.35,.52,gold,"z")
mark(block(aim,"Trigger",0,6.96,7.44,.45,.79,.32,ink))
score(-2.75,5.38,3.46,2.45)
for j=-4,4 do
 arcadeLamp(disk(lit,"Shot"..(j+5),j*.79,6.67,3.44,.14,.41,"ffb54b","z",neon),j+5)
end
pay(2.83,4.71,3.43)

-- 前後の傾斜ガラスと水平な天窓を備えた、低い菓子すくい機。
for i=1,2 do
 start("Crane0"..i,"お菓子クレーン"..i,"Crane",20,-17,i==1 and 12 or 29,90)
 local c=i==1 and "ae412d" or "33756f"
 local trim="b4b4ae"
 local timber=i==1 and "905736" or "724832"
 local function rail(a,b,w)
  return rod(shell,"窓枠",a,b,w,chrome)
 end
 base(9.58,4.24,8.5,timber,wood)
 block(shell,"裾の縁",0,.68,0,10.98,.24,8.92,chrome,steel,true)
 for _,s in {-1,1} do
  local skirt=block(shell,"裾広がり",s*5.08,2.44,0,8.48,3.5,.61,timber,wood,true,R(0,-s*pi/2,0))
  skirt.Shape=Enum.PartType.Wedge
  patina(skirt,F.Front,.66)
 end
 block(shell,"天板",0,4.31,0,10.9,.28,9.46,trim,M.Metal,true)
 block(shell,"菓子盆",0,4.53,0,10.27,.24,8.9,"824736",steel)
 local low,high,d0,d1=4.49,9.26,4.49,2.28
 local mid,h,run=(low+high)/2,high-low,d0-d1
 for _,s in {-1,1} do
  -- 左右は長方形と三角形を継ぎ、窓の上辺を狭くする。
  glass(shell,s*5.11,mid,0,.078,h,d1*2).CanCollide=true
  for _,k in {-1,1} do
   local wedge=glass(shell,s*5.11,mid,k*(d0+d1)/2,.078,h,run)
   wedge.Shape=Enum.PartType.Wedge
   if k==1 then wedge.CFrame*=R(0,pi,0) end
   rail(V(s*5.11,low,k*d0),V(s*5.11,high,k*d1),.19)
  end
  local pane=glass(shell,0,mid,s*(d0+d1)/2,10.18,math.sqrt(h*h+run*run),.08)
  pane.CFrame*=R(-s*math.atan(run/h),0,0)
  pane.CanCollide=true
  pane.Transparency=.88
  rail(V(s*5.11,high,-d1),V(s*5.11,high,d1),.2)
  rail(V(-5.18,high,s*d1),V(5.18,high,s*d1),.2)
  block(shell,"玉縁",0,4.64,s*d0,10.46,.32,.21,c,steel)
  block(shell,"脇縁",5.14*s,4.64,0,.2,.32,9.11,c,steel)
  local bar=block(lit,"蛍光管",4.82*s,9.08,0,.17,.17,4.35,"ffedbd",neon)
  lamp(bar,.76,7)
  bar.SurfaceLight.Face=F.Bottom
 end
 glass(shell,0,high,0,10.16,.07,d1*2).CanCollide=true
 -- 後ろの軌道から斜めに伸びるブームと、底のあるショベル。
 for _,y in {5.18,5.83} do disk(field,"Track",0,y,-3.28,9.93,.14,chrome,"x") end
 local trolley=group(field,"Carriage")
 local x=i==1 and 1.54 or -1.06
 trolley.PrimaryPart=block(trolley,"Motor",x,5.64,-3.28,1.55,1.56,.8,c,steel)
 local boom=group(trolley,"Boom")
 boom.PrimaryPart=disk(boom,"Axis",x,6.16,-3,1.03,.48,ink,"x")
 local reach=i==1 and .96 or -.34
 for _,s in {-1,1} do
  local xx=x+s*.36
  rod(boom,"支柱",V(xx,6.16,-3),V(xx,8.26,-1.72),.17,chrome)
  rod(boom,"腕",V(xx,8.26,-1.72),V(xx,8.26,reach),.18,trim)
  rod(boom,"筋交い",V(xx,7.2,-2.36),V(xx,8.26,reach),.09,chrome)
 end
 disk(boom,"Pulley",x,8.26,reach,.98,.55,c,"x")
 local y=i==1 and 6.23 or 5.65
 local scoop=group(boom,"Scoop")
 for _,s in {-1,1} do
  local xx=x+.33*s
  rod(boom,"Wire",V(xx,8.22,reach),V(xx,y+.78,reach),.064,ink)
  rod(scoop,"Bail",V(xx,y+.78,reach),V(x+.91*s,y,reach),.085,chrome)
  local side=block(scoop,"頬板",x+s*.91,y-.08,reach+.07,.08,.65,1.34,chrome,steel)
  side.Shape=Enum.PartType.Wedge
  side.CFrame*=R(0,pi,0)
 end
 scoop.PrimaryPart=mark(disk(scoop,"Pivot",x,y+.78,reach,.86,.16,chrome,"x"))
 block(scoop,"Bucket",x,y-.38,reach+.09,1.92,.12,1.39,chrome,steel)
 block(scoop,"BackPlate",x,y-.02,reach-.58,1.89,.77,.1,chrome,steel)
 block(scoop,"Lip",x,y-.43,reach+.86,1.93,.08,.29,trim,M.Metal,false,R(.27,0,0))
 local prizes=group(field,"Prizes")
 local rng=Random.new(1958+i)
 local function candy(parent,kind,xx,yy,zz,angle)
  local rot=R(0,angle,0)
  local color=({"efb432","592c22","e55032","33795c"})[kind]
  local bar=block(parent,({"Caramel","Chocolate","OrangeCandy","MintCandy"})[kind],
   xx,yy,zz,1.31,.36,.58,color,plastic,false,rot)
  bar:SetAttribute("PrizeType",bar.Name)
  for _,f in {F.Top,F.Back,F.Front} do swatch(bar,f,.5,.5+(kind-1)*.125,.5,.125,.025) end
  if kind>=3 then
   for _,s in {-1,1} do
    local v=rot:VectorToWorldSpace(V(s*.74,0,0))
    local twist=block(parent,"ひねり包み",xx+v.X,yy,zz+v.Z,.23,.29,.46,color,plastic,false,rot*R(.53*s,0,0))
    twist.Shape=Enum.PartType.Wedge
   end
  end
 end
 -- 落とし口は菓子の山で覆わない。
 for _,spec in {{0,-.68,9.94,5.22},{1.3,2.99,7.32,2.16}} do
  local xx,zz,w,d=table.unpack(spec)
  local layer=block(prizes,"包み菓子の山",xx,4.78,zz,w,.32,d,"b56836")
  swatch(layer,F.Top,0,.5,.5,.5*d/w,.03)
  swatch(layer,F.Back,0,.73,.5,.032,.04)
 end
 for row=0,6 do
  for col=0,4 do
   if row>=4 and col==0 then continue end
   local xx,zz=(col-2)*1.89+rng:NextNumber(-.16,.16),-2.59+row*1.01
   if i==2 and math.abs(xx-x)<1.71 and math.abs(zz-reach)<1.51 then continue end
   candy(prizes,rng:NextInteger(1,4),xx,5.09,zz,rng:NextNumber(-.59,.59))
  end
 end
 if i==1 then candy(scoop,1,x,y-.13,reach,.09) end
 block(field,"PrizeChute",-3.66,4.74,3,2.36,.19,2,ink)
 block(shell,"受け口の縁",-3.19,2.28,4.33,2.67,1.69,.18,chrome,steel)
 mark(block(controls,"Pickup",-3.19,2.26,4.44,2.34,1.38,.15,ink))
 block(shell,"Tray",-3.19,1.61,4.77,2.53,.16,.94,trim,M.Metal)
 patina(block(shell,"操作盤",0,4.27,4.99,9.72,.51,1.61,trim,M.Metal,true))
 for _,s in {-1,1} do
  disk(controls,"金輪",s*2.42,4.59,5.12,.15,1.04,chrome)
  mark(disk(controls,s<0 and "Travel" or "ScoopButton",s*2.42,4.75,5.12,.21,.78,s<0 and red or mint))
 end
 block(shell,"投入口の台座",0,3.94,5.03,2.57,1.22,1.54,timber,wood)
 pay(0,3.94,5.85)
end

-- 床を支点に縮める。盤面や操作部の形は保ち、残りの高さは脚と下箱で調整する。
-- 機種ごとに、全体倍率、基準部品、床からの目標高、上面を使うかを指定。
local fits={
 Pinball={.90,"Board",3.8}, SmartBall={.90,"Board",3.5},
 AirHockey={.88,"Rink",2.8,true}, Mole={.85,"Turf",2.8,true},
 Race={.74,"Hub",3.6}, Tennis={.74,"Dial1",3.2}, Lander={.74,"Joystick",3.65},
 Crane={.76,"Travel",3}, Gallery={.74,"Trigger",3.7}, Punch={.60,"Bag",4.5},
}
local function fitCabinet(m,spec)
 local scale,ref,target,surface=table.unpack(spec)
 local kind=m:GetAttribute("GameType")
 local origin=m:GetPivot()
 local up=origin.UpVector
 local function height(p)
  return (p.Position-origin.Position):Dot(up)
 end
 local point=assert(m:FindFirstChild(ref,true),ref)
 local function measure()
  return height(point)+(surface and point.Size.Y/2 or 0)
 end
 local drop=measure()-target/scale
 local video=kind=="Race" or kind=="Tennis" or kind=="Lander"
 for _,p in m:GetDescendants() do
  if not p:IsA("BasePart") then continue end
  local n=p.Name
  local shift=drop
  if n=="Foot" or n=="Footplate" or n=="Leveler" or n=="Pedal" or n=="裾の縁" then
   continue
  elseif n=="Leg" or n=="Tower" or n=="錆びた縁" or n=="裾広がり" or n=="Plinth"
    or (n=="Body" and kind~="Pinball" and kind~="SmartBall") then
   -- 下端は床側に固定する。
   p.Size-=V(0,drop,0)
   shift=drop/2
  elseif video then
   -- 点検扉の中に返却口と料金板を収め直す。
   local top=6-drop-.24
   if n=="ServiceDoor" then
    p.Size=V(p.Size.X,top-.72,p.Size.Z)
    shift=height(p)-(top+.72)/2
   elseif n=="Return" then
    shift=height(p)-1.14
   elseif p.Parent==m.Payment then
    shift=4.04-(top-.76)
   end
  elseif kind=="Punch" then
   if n=="鋲" then
    shift=height(p)*drop/13.15
   elseif n=="Boxer" then
    p.Size-=V(0,drop,0)
    shift=drop/2
   elseif p.Parent==m.Payment then
    continue
   end
  elseif kind=="Crane" and (n=="受け口の縁" or n=="Pickup" or n=="Tray") then
   shift=drop/2
  end
  p.CFrame-=up*shift
 end
 m:ScaleTo(scale)
 assert(math.abs(measure()-target)<.005,m.Name)
end
for _,m in root:GetChildren() do
 local spec=fits[m:GetAttribute("GameType")]
 if spec then fitCabinet(m,spec) end
end

-- プレイランドの備品は原型を変更せず、床からの高さを保って移す。
local pl=workspace.Unit_DeadEnd_playland
local play=pl.Playland
local function copy(name,x,z,angle)
 local source=assert(play:FindFirstChild(name,true))
 local m=source:Clone()
 local cf=source:GetBoundingBox()
 local center=pl.Floor.CFrame:PointToObjectSpace(cf.Position)
 local origin=pl.Floor.CFrame*C(center.X,.75,center.Z)
 m:PivotTo(floor*C(x,0,z)*R(0,math.rad(angle),0)*origin:ToObjectSpace(source:GetPivot()))
 m.Parent=root
 return m
end
local elephant=copy("ぞうのポッポ",27,24,-108)
elephant:SetAttribute("MachineId","Ride01")
elephant:SetAttribute("GameType","Elephant")
elephant:SetAttribute("PriceYen",10)
mark(elephant:FindFirstChild("投入口",true))
local train=copy("豆機関車",13.5,26,149)
train:SetAttribute("MachineId","Ride02")
train:SetAttribute("GameType","Locomotive")
train:SetAttribute("PriceYen",10)
mark(train:FindFirstChild("投入口",true))
copy("スターコーラ",-45,30,162)
copy("広場側の長椅子",-33,39,180)
copy("広場側の長椅子",26,42,180)
copy("広場側の長椅子",45,24,-90)

-- 入口から曲がり角を見通せる高さに看板を置く。
local decor=group(root,"壁面と電飾")
local lights=group(decor,"ControlledLighting")
for i=0,1 do
 frame=floor*R(0,i*pi/2,0)*C(0,0,-49.67)
 for _,s in {-1,1} do
  block(decor,"化粧合板",s*20.96,12.42,0,41.91,24.78,.39,"754933",wood,true)
  for j=0,9 do block(decor,"押縁",s*(j*4.18+2),12.42,.25,.098,24.74,.14,"42291e",wood) end
 end
 for j,color in {red,gold,white} do
  block(decor,"帯",0,15.73+j*.52,.27,83.68,.48,.12,color)
 end
 block(decor,"庇",0,17.53,1.43,83.67,.47,3.32,ink,steel)
 block(decor,"銘板",0,20.94,.56,33.17,5.99,.76,chrome,steel)
 local sign=block(lights,"ゲームコーナー",0,20.94,.98,32.63,5.47,.16,"ffdc93",neon)
 printOn(sign,0,1024,1536,256,F.Back,.07)
 lamp(sign,.86,18)
 for _,s in {-1,1} do
  for k=0,2 do
   local x=s*(20.83+8.21*k)
   local poster=block(decor,"絵看板",x,20.92,.36,5.38,5.38,.23,white,steel)
   art(poster,({15,13,12,14,11,8})[1+k+i*3])
  end
 end
 for j=-8,8 do
  ball(lights,"豆電球",j*4.9,17.53,3.18,.39,.39,.39,j%2==0 and "ffb250" or "fff3bd",neon)
 end
end
frame=floor
for _,x in {-12,8} do
 for _,s in {-1,1} do disk(decor,"吊り棒",x+s*3.72,21.17,-15,7.51,.12,chrome) end
 block(decor,"ホッケー灯具",x,17.11,-15,10,.72,2.43,red,steel)
 local tube=block(lights,"蛍光灯",x,16.71,-15,9.5,.16,1.98,"ffedbe",neon)
 lamp(tube,1.12,17)
 tube.SurfaceLight.Face=F.Bottom
end
local shadeSource=workspace.Unit_Straight_florist["花のこみち"]:FindFirstChild("鋼板の笠",true)
local function pendantShade(x,z)
 local m=group(decor,"鋼製ペンダント")
 disk(m,"布コード",x,22.78,z,4.34,.089,ink)
 disk(m,"コード押さえ",x,20.61,z,.22,.4,ink)
 disk(m,"ソケット",x,20.28,z,.61,.79,"544738")
 disk(m,"真鍮カラー",x,20.08,z,.12,.93,"a78246")
 disk(m,"口金",x,19.49,z,.99,.45,chrome)
 local shade=shadeSource:Clone()
 shade.Size*=1.4
 shade.Anchored,shade.CanCollide,shade.CanTouch=true,false,false
 -- 花屋の笠は原点と形状の中心が異なるので、実際の外形で合わせる。
 local offset=shade.CFrame:ToObjectSpace(shade.ExtentsCFrame)
 shade.CFrame=frame*C(x,19.42,z)*offset:Inverse()
 shade.Parent=m
 disk(m,"巻き縁",x,18.86,z,.095,3.51,"344840")
end
for _,pos in {{-16,14},{-16,30},{29,26},{-42,29},{32,-21}} do
 local x,z=table.unpack(pos)
 pendantShade(x,z)
 local bulb=ball(lights,"電球",x,18.48,z,1.03,1.27,1.03,"ffe3ad",neon)
 local l=Instance.new("PointLight")
 l.Range,l.Brightness,l.Color,l.Parent=20,1.04,Color3.fromHex("ffdfab"),bulb
end

-- 両替機は景品機と区別し、硬貨の受け皿と返却口を分ける。
frame=floor*C(37,0,45)*R(0,pi,0)
local change=group(root,"両替機")
local changeLit=group(change,"ControlledLighting")
patina(block(change,"筐体",0,5,0,5.24,10,4.6,"c5b680",steel,true),F.Back,.56)
block(change,"下台",0,.37,0,5.41,.74,4.72,ink,steel,true)
block(change,"前扉",0,5.27,2.35,4.79,8.69,.2,red,steel)
local face=block(changeLit,"両替",0,8.67,2.51,4.48,1.38,.11,"ffe8c0",neon)
printOn(face,512,384,512,128,F.Back,.07)
lamp(face,.42,7)
block(change,"操作盤",0,6.16,2.48,3.98,2.46,.17,chrome,steel)
mark(block(change,"CoinSlot",.91,6.42,2.61,.13,.82,.14,ink))
disk(change,"返却ボタン",-.88,6.3,2.65,.22,.64,red,"z")
block(change,"払出口",0,3.82,2.51,2.91,1.48,.19,ink)
block(change,"受け皿",0,3.05,2.84,3.17,.27,.96,chrome,steel)
block(change,"受け皿の縁",0,3.24,3.29,3.18,.31,.12,chrome,steel)
for j=-5,5 do block(change,"放熱孔",j*.31,1.91,2.49,.097,.8,.1,ink) end

-- 休憩席の背面に低い柵を回す。外からも太陽のマークが見える。
for _,spec in {{27,49,0},{50,26,90}} do
 frame=floor*C(spec[1],0,spec[2])*R(0,math.rad(spec[3]),0)
 for i=-5,5 do disk(decor,"手すり支柱",i*2,2.14,0,4.27,.13,chrome) end
 block(decor,"腰枠",0,1.24,0,20.1,.18,.22,chrome,steel,true)
 block(decor,"手すり",0,4.09,0,20.3,.39,.43,red,steel,true)
 local badge=block(decor,"太陽マーク",0,2.62,0,3.29,3.22,.29,white,steel)
 art(badge,15,F.Back)
 art(badge,15,F.Front)
end

-- 全パーツの外接範囲と、後・右の入口を結ぶ幅12studの動線を検査する。
local count,ids,games=0,{},0
for _,m in root:GetChildren() do
 local id=m:GetAttribute("MachineId")
 if id then
  assert(not ids[id] and m:GetAttribute("PriceYen") and m:FindFirstChild("InteractionPoint",true),id)
  games+=1
  ids[id]=true
 end
end
assert(games==21)
for _,p in root:GetDescendants() do
 if p:IsA("Light") or p:IsA("BasePart") and p.Material==neon then
  assert(p:FindFirstAncestor("ControlledLighting"),p:GetFullName())
 end
 if not p:IsA("BasePart") then continue end
 count+=1
 local cf=floor:ToObjectSpace(p.ExtentsCFrame)
 local h=p.ExtentsSize/2
 local e=cf.RightVector:Abs()*h.X+cf.UpVector:Abs()*h.Y+cf.LookVector:Abs()*h.Z
 local a,b=cf.Position-e,cf.Position+e
 local function clear(x0,z0,x1,z1)
  return b.X<=x0 or b.Z<=z0 or a.X>=x1 or a.Z>=z1
 end
 local msg=p:GetFullName().." "..tostring(a).." "..tostring(b)
 assert(p.Anchored and a.X>=-50.01 and a.Z>=-50.01 and b.X<=54.001 and b.Z<=54.001 and a.Y>=-.005 and b.Y<=25.001,msg)
 for _,x in {-54,42} do for _,z in {-54,42} do assert(clear(x,z,x+12,z+12),msg) end end
 if a.Y<10 then
  assert(clear(-6,2,6,54) and clear(-6,2,54,14) and clear(44,38,51,42),msg)
 end
end
if old then old:Destroy() end
root.Parent=unit
unit:SetAttribute("MaxUses",99)
return {games,count}
