-- Studio の編集用。Unit_Entrance に置いた glass door から正面玄関を組み立てる。
local u=workspace.Unit_Entrance
local f=u.Floor.CFrame
local wall,notice=u.Wall_Front,u.Notice
local source=u["glass door"]
assert(not u:FindFirstChild("GrandHall") and notice:GetAttribute("NoticeId")=="EntranceClosed")
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local rng=Random.new(1974)
local function rand(a,b) return rng:NextNumber(a,b) end
local function model(pa,n)
 local m=Instance.new("Model") m.Name=n m.Parent=pa return m
end
local root=model(nil,"GrandHall")
local stone,metal,wood,glass,cloth="Marble","Metal","Wood","Glass","Fabric"
local cream,green,black,gold,brass,red="e1d6bd","38534c","292827","c39b54","957142","932f26"
local function part(pa,n,cf,x,y,z,col,mat,solid,shape)
 local p=Instance.new(shape=="wedge" and "WedgePart" or "Part")
 if shape=="cyl" then p.Shape=Enum.PartType.Cylinder elseif shape=="ball" then p.Shape=Enum.PartType.Ball end
 p.Name=n p.Anchored=true p.CanCollide=solid==true p.CanTouch=false p.CanQuery=p.CanCollide
 p.Material=Enum.Material[mat or "SmoothPlastic"] if mat==metal and col==black then p.MaterialVariant="AgedBlackIron" end p.Color=Color3.fromHex(col)
 p.Size=V(x,y,z) p.CFrame=f*cf
 if mat==glass then p.Transparency=.68 p.CastShadow=false end
 if math.max(x,y,z)<2 then p.CastShadow=false end
 p.Parent=pa return p
end
local function bar(pa,n,a,b,w,d,col,mat,solid)
 local delta=b-a
 local up=delta.Unit
 local axis=if math.abs(up.Z)<.96 then Vector3.zAxis else Vector3.xAxis
 local right=up:Cross(axis).Unit
 return part(pa,n,CFrame.fromMatrix((a+b)/2,right,up,right:Cross(up)),w,delta.Magnitude,d,col,mat,solid)
end
local function drum(pa,n,x,y,z,h,d,col,mat,solid)
 return part(pa,n,C(x,y,z)*R(0,0,pi/2),h,d,d,col,mat,solid,"cyl")
end
local function decal(p,face,id,t,col)
 local q=Instance.new("Decal") q.Face=Enum.NormalId[face] q.Texture="rbxassetid://"..id q.Transparency=t or 0 q.Color3=Color3.fromHex(col or "ffffff") q.Parent=p return q
end
local function printSign(p,x,y,w,h)
 local d=decal(p,"Back","102359014084184",.035,"fff6e6")
 d.UVScale=Vector2.new((w-2)/1024,(h-2)/768) d.UVOffset=Vector2.new((x+1)/1024,(y+1)/768)
 d.Name="印刷" return d
end
local function age(p,face,t)
 local d=decal(p,face,"11254907942",t,"826345") d.Name="日焼け" d.ZIndex=3
end
local function safety(pa,cf,x,y,z)
 local p=part(pa,"通行境界",cf,x,y,z,black,nil,true) p.Transparency=1 p.CastShadow=false return p
end
local entry=model(root,"正面玄関")
local door=source:Clone()
door:ScaleTo(source:GetScale()*.72)
local bb,sz=door:GetBoundingBox()
door:PivotTo(f*C(0,.75+sz.Y/2,-49)*bb.Rotation*bb:ToObjectSpace(door:GetPivot()))
door.Parent=entry
for _,p in door:GetDescendants() do
 if p:IsA("BasePart") then
  p.Anchored=true p.CanTouch=false
  if p.Transparency>.2 then p.Color=Color3.fromHex("b9d2cd") p.CastShadow=false p.Transparency=.77
  else p.Material=Enum.Material.Metal p.Color=Color3.fromHex("514635") end
 end
end
safety(entry,C(0,13,-49.55),84,25,.22)
for _,s in {-1,1} do
 local x=s*6.4
 for _,y in {1.36,6.1,14.41} do
  part(entry,"引戸框",C(x,y,-48.73),12.32,y==1.36 and .94 or .22,.24,brass,metal)
 end
 part(entry,"戸当たり",C(s*.12,7.68,-48.7),.21,13.7,.28,black,metal)
 part(entry,"引手",C(s*.78,5.95,-48.43),.16,3.2,.17,gold,metal)
 for _,h in {4.4,7.5} do part(entry,"引手座",C(s*.78,h,-48.6),.34,.21,.42,brass,metal) end
 for k=0,2 do
  local xx=s*(12.5+(k+.5)*9.84)
  local pane=part(entry,"袖ガラス",C(xx,12.93,-49),9.81,23.72,.22,"aecac3",glass,true)
  pane.Transparency=.74 age(pane,"Back",rand(.82,.93))
  part(entry,"方立",C(s*(12.5+k*9.84),12.93,-49),.41,24.1,.73,black,metal)
  part(entry,"金縁",C(s*(12.5+k*9.84),12.93,-48.61),.1,24.1,.08,brass,metal)
 end
 for _,y in {1.25,6.1,14.68,22.9} do part(entry,"横桟",C(s*27.25,y,-49),29.5,y==1.25 and 1.2 or .27,.61,y==1.25 and green or brass,y==1.25 and stone or metal) end
end
part(entry,"無目",C(0,15.2,-49),25.36,.85,1.21,black,metal)
for x=-10,10,5 do
 part(entry,"欄間",C(x,20.18,-49),4.95,9.1,.16,"b5d0c7",glass,true)
 part(entry,"欄間縦枠",C(x-2.5,20.18,-49),.19,9.26,.47,brass,metal)
end
part(entry,"案内額",C(0,18.47,-48.23),16.58,4.57,.74,brass,metal)
local exit=part(entry,"正面出口",C(0,18.47,-47.83),16,4,.1,cream)
printSign(exit,0,512,1024,256) age(exit,"Back",.78)
local stand=model(entry,"閉館案内台")
for _,s in {-1,1} do
 part(stand,"木脚",C(3.44*s,3.98,-43.54),.36,6.46,.42,"573523",wood,true)
 part(stand,"脚台",C(3.44*s,.94,-43.54),.72,.38,3.5,brass,metal,true)
 part(stand,"飾り玉",C(3.44*s,7.39,-43.54),.59,.59,.59,gold,metal,false,"ball")
end
part(stand,"額",C(0,4.82,-43.35),10.2,5.43,.38,"573423",wood,true)
part(stand,"真鍮の見切り",C(0,4.82,-43.13),9.8,5.05,.08,gold,metal)
part(entry,"風除マット",C(0,.79,-41),24,.08,10,green,cloth)
for _,s in {-1,1} do part(entry,"縁",C(0,.838,-41+4.74*s),23.7,.02,.095,brass,metal) end
local gallery=model(root,"二階回廊")
local deck=28.75
local function rail(pa,base,len)
 local count=math.max(1,math.floor(len/5+.5))
 local span=len/count
 safety(pa,base*C(0,2.25,0),len,4.5,.45)
 for _,h in {.25,1,3.73,4.12} do part(pa,"欄干",base*C(0,h,0),len,.16,.27,black,metal) end
 part(pa,"磨かれた笠木",base*C(0,4.28,0),len,.22,.49,"663c26",wood)
 part(pa,"象嵌",base*C(0,4.16,0),len,.055,.51,gold,metal)
 for j=0,count do
  local b=base*C(-len/2+j*span,0,0)
  part(pa,"親柱",b*C(0,2.24,0),.28,4.48,.28,black,metal)
  part(pa,"真鍮飾り",b*C(0,4.52,0),.39,.39,.39,gold,metal,false,"ball")
  if j<count then
   for _,s in {-1,1} do
    part(pa,"縦格子",b*C(span*(.5+s*.29),2,0),.116,3.8,.12,black,metal)
    for _,v in {-1,1} do
     part(pa,"菱格子",b*C(span/2+s*.45,2.36+v*.61,0)*R(0,0,s*v*.635),.12,1.55,.14,black,metal)
    end
   end
   part(pa,"菱の芯",b*C(span/2,2.36,0)*R(0,0,pi/4),.51,.51,.18,brass,metal)
  end
 end
end
local shutter=workspace.Unit_Straight_vacant.Vacant_East.Front.Shutter1.ShutterPanel.WeatheredSteel
for i=0,3 do
 local b=R(0,-i*pi/2,0)
 local side=model(gallery,({"正面","東廊","奥廊","西廊"})[i+1])
 local width=if i%2==0 then 108 else 76
 part(side,"大理石床",b*C(0,27.1,-46),width,3.3,16,cream,stone,true)
 part(side,"深緑の蛇腹",b*C(0,26.9,-37.92),76,1.83,.24,green,stone)
 for _,y in {25.91,27.89} do part(side,"金モール",b*C(0,y,-37.71),76,.137,.24,brass,metal) end
 for _,z in {-39.2,-47.8} do part(side,"床象嵌",b*C(0,28.767,z),76,.034,.26,green,stone) end
 if i==1 then
  rail(side,b*C(-15.5,deck,-38.15),45)
  rail(side,b*C(37.35,deck,-38.15),1.3)
 else rail(side,b*C(0,deck,-38.15),76) end
 part(side,"上部軒天",b*C(0,58,-48),84,4,12,cream,stone,true)
 part(side,"軒見切り",b*C(0,56.4,-41.93),84,1,.21,brass,metal)
 if i==0 then
  for j=-5,5 do
   local x=j*7.6
   local win=part(side,"高窓",C(x,42.375,-49),7.59,27.25,.23,"b5d1ce",glass,true)
   win.Transparency=rand(.58,.75) age(win,"Back",rand(.79,.94))
   part(side,"縦框",C(x-3.8,42.375,-49),.36,27.25,.8,black,metal)
  end
  for _,y in {29.35,34,47.2,54.5} do part(side,"横框",C(0,y,-49),84,.46,.75,brass,metal) end
  part(side,"腰石",C(0,29.8,-49),84,2.1,1.25,green,stone,true)
 else
  part(side,"店舗裏壁",b*C(0,42.375,-52),84,27.25,4,cream,stone,true)
  for j=0,3 do
   local shop=model(side,"閉店区画"..(j+1))
   local t=b*C(-31.5+21*j,deck,-50)
   local shade=({"734236","36554b","746240","534648"})[(i+j)%4+1]
   local panel=part(shop,"巻上げ戸",t*C(0,8,.39),19.86,16,.39,({"979484","888678","a39c88"})[(i+j)%3+1],metal,true)
   local d=shutter:Clone() d.Face=Enum.NormalId.Back d.Transparency=rand(.28,.44) d.Color3=Color3.fromHex("d8cfb9") d.Parent=panel
   for _,s in {-1,1} do part(shop,"戸袋",t*C(s*10.14,8.5,.66),.72,17,1.15,brass,metal,true) end
   for _,h in {.24,15.86} do part(shop,"座板",t*C(0,h,.68),19.7,.4,.27,black,metal) end
   part(shop,"鍵穴",t*C(.45,1.46,.67),.54,.32,.17,black,metal)
   local fascia=part(shop,"化粧板",t*C(0,20.91,.8),20.93,8.1,1.54,shade,wood)
   age(fascia,"Back",.62)
   for _,h in {18.6,23.33} do part(shop,"額縁",t*C(0,h,1.61),20.94,.15,.18,gold,metal) end
   local awning=part(shop,"日除け",t*C(0,17.1,2.03)*R(.31,0,0),20.92,.24,3.55,shade,cloth)
   awning.MaterialVariant="WeatheredLinen"
   part(shop,"垂れ",t*C(0,16.17,3.62),20.88,.92,.18,shade,cloth).MaterialVariant="WeatheredLinen"
   part(shop,"玉縁",t*C(0,15.75,3.63),20.89,.09,.21,"d1b886",cloth)
  end
 end
end
local stairs=model(root,"中央大階段")
local escalator=model(root,"増設エスカレーター・休止中")
local pitch=math.atan2(28,48)
local length=math.sqrt(48^2+28^2)
local function slope(pa,n,z,y,w,h,col,mat,solid)
 return part(pa,n,C(14,14.75+y,z)*R(0,0,pitch),length,h,w,col,mat,solid)
end
local function ramp(pa,z,w)
 local p=slope(pa,"歩行面",z,.29-.17/math.cos(pitch),w,.34,black,nil,true)
 p.Transparency=1 p.CastShadow=false
end
ramp(stairs,18,20.5) ramp(escalator,32.75,6.4)
slope(stairs,"階段裏",18,-1.04,21,1.71,cream,stone,true)
slope(escalator,"機械室",32.75,-1.23,7.47,1.99,"514d43",metal,true)
for k=1,42 do
 local x=-10+(k-.5)*48/42 local y=.75+28*k/42
 part(stairs,"踏石",C(x,y-.495,18),48/42,.93,20.4,cream,stone)
 local carpet=part(stairs,"臙脂の絨毯",C(x-.016,y-.31,18),48/42+.02,.73,16.74,({"983e31","963c2f","9c4232"})[k%3+1],cloth)
 if k%4==1 then age(carpet,"Top",.72) end
 for _,s in {-1,1} do part(stairs,"織り縁",C(x,y+.064,18+s*8.02),48/42,.025,.18,"d5a761",cloth) end
 part(stairs,"真鍮の段鼻",C(x-.548,y+.027,18),.113,.1,17.08,brass,metal)
end
local function stripeSides(step, top)
 step.Color=Color3.fromHex("485563")
 top.Color3=Color3.fromHex("778ea5")
 for _,face in {Enum.NormalId.Left, Enum.NormalId.Right, Enum.NormalId.Front, Enum.NormalId.Back} do
  local name="鋼製ステップの溝_"..face.Name
  local stripe=step:FindFirstChild(name) or top:Clone()
  stripe.Name=name
  stripe.Face=face
  stripe.Color3=top.Color3
  local across=face==Enum.NormalId.Left or face==Enum.NormalId.Right
  stripe.Rotation=top.Rotation+(across and 90 or 0)
  local uv=top.UVScale
  -- 縦面は画像を90度回すため、段幅方向の倍率を上面のVから横軸へ移す。
  stripe.UVScale=if across then Vector2.new(uv.Y,uv.X*step.Size.Y/step.Size.X)
   else Vector2.new(uv.X,uv.Y*step.Size.Y/step.Size.Z)
  stripe.Parent=step
 end
end
for k=1,36 do
 local x=-10+(k-.5)*48/36 local y=.75+28*k/36
 local p=part(escalator,"鋼製ステップ",C(x,y-.494,32.75),48/36,.988,5.76,"485563",metal)
 local grooves=decal(p,"Top","123537974059612",.15,"778ea5") grooves.UVScale=Vector2.new(.18,.45)
 stripeSides(p,grooves)
 part(escalator,"黄線",C(x-.595,y+.018,32.75),.119,.041,5.69,"c59436",metal)
end
for _,s in {-1,1} do
 local z=18+s*10.26
 slope(stairs,"側桁",z,-.34,.83,2.45,green,stone,true)
 slope(stairs,"縁石",z,1,.94,.29,cream,stone)
 slope(stairs,"唐草の下桟",z,1.45,.18,.16,black,metal)
 slope(stairs,"手摺",z,4.54,.49,.31,"593626",wood)
 slope(stairs,"手摺の縁",z,4.28,.45,.133,gold,metal)
 for j=0,32 do
  local x=-10+j*1.5 local y=.75+j*.875
  part(stairs,"鋳鉄子柱",C(x,y+2.74,z),.15,3.22,.18,black,metal)
  part(stairs,"真鍮の節",C(x,y+2.91,z)*R(0,0,pi/4),.38,.38,.26,brass,metal)
  if j%8==0 then
   part(stairs,"親柱",C(x,y+2.38,z),.68,4.9,.68,green,stone,true)
   drum(stairs,"台座",x,y+4.9,z,.29,.91,brass,metal)
   part(stairs,"擬宝珠",C(x,y+5.51,z),1.07,1.07,1.07,gold,metal,false,"ball")
  end
 end
 local guard=slope(stairs,"手摺の当たり",z,2.55,.49,3.63,black,nil,true) guard.Transparency=1 guard.CastShadow=false
 local ez=32.75+s*3.32
 slope(escalator,"側板",ez,.68,.89,3.55,"958976",metal,true)
 local trim=slope(escalator,"木目化粧板",ez,2.25,.85,1.72,"693e29",wood,true)
 age(trim,"Back",.69) age(trim,"Front",.69)
 slope(escalator,"ベルト受",ez,3.39,.82,.55,brass,metal,true)
 slope(escalator,"ゴム手摺",ez,3.83,.71,.37,"2c2928","Rubber",true)
 for _,endX in {-10,38} do
  local dir=if endX<0 then -1 else 1 local h=if dir<0 then .75 else deck
  part(escalator,"水平枠",C(endX+dir*1.39,h+1.84,ez),2.81,3.64,.86,"8d826f",metal,true)
  part(escalator,"ベルト",C(endX+dir*1.39,h+3.82,ez),2.91,.39,.72,black,"Rubber",true)
  for j=1,8 do local a=(j-.5)*pi/8
   part(escalator,"折返し",C(endX+dir*(2.8+1.27*math.sin(a)),h+2.55+1.27*math.cos(a),ez)*R(0,0,-dir*a),.55,.38,.72,black,"Rubber",true)
  end
  part(escalator,"端部",C(endX+dir*2.78,h+2.55,ez)*R(0,pi/2,0),.65,2.47,2.47,"978975",metal,true,"cyl")
 end
end
for _,top in {true,false} do
 local x=if top then 40.47 else -12.47 local y=if top then deck else .75
 local plate=part(escalator,"乗降板",C(x,y+.06,32.75),4.92,.12,5.73,"807867",metal,true)
 age(plate,"Top",.38)
 for j=-9,9 do part(escalator,"櫛板",C(x,y+.13,32.75+j*.29),4.82,.032,.039,black,metal) end
end
local roof=model(root,"硝子の大屋根")
local function roofY(x) return 74-14*(x/42)^2 end
local repairs={["2/3"]=true,["3/3"]=true,["10/8"]=true,["7/2"]=true,["1/11"]=true,["9/9"]=true}
for i=1,12 do
 local x=-42+(i-1)*7 local y=roofY(x) local dy=roofY(x+7)-y
 local h=math.sqrt(49+dy*dy) local a=math.atan2(dy,7)
 local mid=C(x+3.5,y+dy/2,0)*R(0,0,a)
 for j=1,12 do
  local t=mid*C(0,0,-45.5+j*7)
  if repairs[i.."/"..j] then
   local patch=part(roof,"麻布の応急覆い",t,h,.12,7,"c1a478",cloth)
   patch.MaterialVariant="WeatheredLinen"
   for _,s in {-1,1} do
    part(roof,"継ぎ目",t*C(s*h*.413,-.081,0),.15,.05,6.98,"83603e",cloth)
    part(roof,"押さえ帯",t*C(0,-.087,2.84*s),h,.08,.14,"957151",cloth)
    for k=-2,2 do part(roof,"鳩目",t*C(s*h*.413,-.124,k*1.22)*R(0,0,pi/2),.07,.23,.23,black,metal,false,"cyl") end
   end
  else
   local edge=(j==1 or j==12 or i==1 or i==12)
   local cloud=rand(0,1)
   local pane=part(roof,"天窓",t,h,.12,7,if edge and (i+j)%2==0 then "c7a362" elseif cloud>.72 then "d7d2ba" else "afc9c0",glass)
   pane.Transparency=if cloud>.72 then rand(.32,.48) else rand(.59,.8)
   if cloud>.5 then age(pane,"Bottom",rand(.62,.86)) end
  end
 end
 for j=0,12 do
  local big=j%3==0
  part(roof,"アーチ",mid*C(0,-.19,j*7-42),h+.09,big and .95 or .45,big and .66 or .24,black,metal)
  if big then part(roof,"リブ飾り",mid*C(0,-.72,j*7-42),h+.056,.13,.47,brass,metal) end
 end
 for _,s in {-1,1} do
  local bot=math.min(y,y+dy)
  if bot>60 then part(roof,"妻窓",C(x+3.5,(60+bot)/2,42*s),7,bot-60,.19,"a7c6bf",glass) end
  local rot=if dy>0 then pi/2 else -pi/2
  part(roof,"三角窓",C(x+3.5,bot+math.abs(dy)/2,42*s)*R(0,rot,0),.18,math.abs(dy),7,"a7c6bf",glass,false,"wedge")
  if y>60 then part(roof,"妻束",C(x,(60+y)/2,42*s),.33,y-60,.46,black,metal) end
 end
end
for i=-6,6 do part(roof,"母屋",C(i*7,roofY(i*7),0),.33,.4,84.3,black,metal) end
for _,s in {-1,1} do
 part(roof,"軒梁",C(42*s,59.84,0),.72,1.07,84.2,black,metal)
 part(roof,"軒梁",C(0,59.84,42*s),84,1.07,.72,black,metal)
end
local piers=model(root,"花形柱頭と大理石柱")
local function column(x,z,top,r)
 local height=top-.75
 drum(piers,"円柱",x,.75+height/2,z,height,2*r,cream,stone,true)
 for _,v in {{.36,.72,.44,green},{.83,.18,.36,gold},{1.56,1.25,.16,green},{2.24,.15,.19,brass},{height-2.5,.26,.24,brass},{height-2,.77,.33,green}} do
  drum(piers,"柱帯",x,v[1]+.75,z,v[2],2*r+v[3],v[4],if v[4]==green then stone else metal)
 end
 local rad=r+2.37
 for j=1,12 do
  local t=C(x,top-.98,z)*R(0,j*pi/6,0)*C(0,0,rad*.76)*R(-.56,0,0)
  part(piers,"乳白の花弁",t,rad*.46,.2,2.87,"e5cea0","SmoothPlastic")
  part(piers,"桟",t*C(rad*.222,-.08,0),.11,.22,2.89,brass,metal)
  part(piers,"色ガラス",t*C(0,-.133,.43)*R(0,pi/4,0),.82,.091,.82,if j%2==0 then "bc712f" else "438078","SmoothPlastic")
 end
 drum(piers,"冠",x,top-.126,z,.28,rad*2.11,brass,metal)
end
for _,x in {-35,35} do
 column(x,-34,59.7,1.66)
end
for _,x in {-15.4,15.4} do
 column(x,40.35,25.45,1.59)
 column(x,-40.35,25.45,1.59)
end
for _,x in {-40.5,40.5} do
 for _,z in {-17,17} do column(x,z,25.45,1.49) end
end
local tiles=model(root,"床の石象嵌")
for _,s in {-1,1} do
 for _,d in {14.68,15.27} do
  part(tiles,"縁取り",C(d*s,.759,0),.19,.018,107.99,brass,metal)
  part(tiles,"縁取り",C(0,.76,d*s),107.99,.02,.19,brass,metal)
 end
 for x=-4,4 do part(tiles,"菱形",C(7*x,.77,12.95*s)*R(0,pi/4,0),1.07,.031,1.07,green,stone) end
end
for _,s in {-1,1} do
 local x=35*s
 drum(piers,"柱頭受",x,61.85,-34,4.37,1.1,brass,metal)
 part(piers,"繋ぎ梁",C(38.5*s,59.97,-34),8,.64,1.2,green,stone)
 part(piers,"桁受",C(x,63.91,-34),.67,.48,16,black,metal)
 for _,k in {-1,1} do
  bar(piers,"方杖",V(x,60,-34),V(x,63.92,-34+k*7.9),.23,.31,black,metal)
  bar(piers,"真鍮の斜材",V(x,60,-34),V(x,63.92,-34+k*3.6),.14,.17,brass,metal)
 end
end
-- 玄関上部の飾り窓と床の模様
for _,s in {-1,1} do
 for j=0,2 do
  local x=s*(17.42+9.84*j)
  local t=C(x,18.84,-48.72)
  for _,k in {-1,1} do
   for _,v in {-1,1} do
    part(entry,"菱窓の桟",t*C(1.17*k,1.64*v,0)*R(0,0,.62*k*v),.13,4.09,.18,brass,metal)
   end
  end
  local amber=part(entry,"琥珀ガラス",t*R(0,0,pi/4),1.58,1.58,.11,"c77b24",glass)
  amber.Transparency=.27
 end
 for _,d in {1,2,3,4,5} do
  local v=(16+6*d)*s
  for _,other in {-1,1} do
   part(tiles,"真鍮目地",C(v,.757,other*35),.07,.014,37.98,"b8a986",metal)
   part(tiles,"真鍮目地",C(other*35,.756,v),37.98,.012,.07,"b8a986",metal)
  end
 end
end
-- 完成した一式を配置する。壁の識別名と通行止め属性を残す。
local remove={}
for _,p in u:GetChildren() do
 if p==source or (p:IsA("Model") and (p.Name=="Bldg_C_Top_30_Wall_a" or p.Name=="Bldg_C_Top_30_WallShort_a" or p.Name=="Bldg_C_Top_7.5_Window_a")) then table.insert(remove,p) end
end
local originalPivot=u:GetPivot()
wall.Size=V(108,.88,4)
wall.CFrame=f*C(0,25.01,-49)
wall.Material=Enum.Material.Marble
notice.CFrame=f*C(0,4.82,-42.998)
notice.Size=V(9.48,4.74,.12)
notice.Anchored=true notice.CanCollide=false notice.CastShadow=false
notice.Color=Color3.fromHex("ecdaba")
printSign(notice,0,0,1024,512)
age(notice,"Back",.83)
for _,p in u.Pillars:GetChildren() do
 if p:IsA("BasePart") and p.Size.X>100 and math.abs(p.CFrame.XVector.Y)>.99 then
  p.Size=V(60.3,p.Size.Y,p.Size.Z)
  p.CFrame=p.CFrame+V(0,-23.85,0)
 end
end
for _,p in u.carpet:GetChildren() do
 if p.Name=="shopbase" then p.Color=Color3.fromHex("9a9278") end
end
root.Parent=u
for _,p in remove do p:Destroy() end
if not u.PrimaryPart then u.WorldPivot=originalPivot end
