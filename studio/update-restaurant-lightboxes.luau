-- Studio編集用。サニーバーガーの内照看板を食堂の両入口の金枠に合わせる。
local unit=workspace.Unit_Corner_restaurant
local shop=unit["ファミリー食堂"]
local source=workspace.Unit_DeadEnd_burgershop.SunnyBurger.Marquee["内照看板"].ControlledLighting
local origin=source["乳白アクリル"].CFrame
local C,V=CFrame.new,Vector3.new
-- images/restaurant/sign.pngの赤い文字を256×68の格子で読み取った矩形。左、上、幅、高さを各2桁で記録。
local glyph="c50f0701e10f0201e90f0401f40f03016c100301c4100901df100602e8100704f21006016a110b018611060196110601c2110c01f111080231121d01691210018512080195120801c1120e01df1207022f1320016913150184130a1194130a12bf131201f01308012f140b013b14150168141a02bd141601dd141e012f152101bb150d01c9150d01db1522012e16220168161b01b8160e01ca160e01db1623012f17210369171a01b7170e01c6170501cc170d01da172402531812016a181901b6180d01c5180701cd180c01511917026f191401b6190b01c4190801cf192f01311a1f01741a0e01b61a2b01f61a0802431b0c04501b19036c1b0301791b0801b61b2301da1b07026b1c09017d1c0301b71c2201e21c1c016a1d0f01a11d1501b91d0101bb1d1a01d61d0101da1d2402511e2c01a01e1702bb1e0801cd1e0801421f0c03521f1601691f1701bb1f1a03db1f0501e11f1c0160200802692018029f201903dd200101e1200702f020070156210601ef21080141220c01552208025f2208016a221701bb220802cd220802e122160240230d015e2309016b2316019f2318013f240d01552411026e24130185240801a0241701bb241a02e12415013e250e0172250e018625060193250b02a0251601e22514013d260e01552610016926040176260a01a3261101bb261801d5260101e82607013a27110155270f0167270a017b27030192270c01bb271701d3270501de271c0137281301542810016628100191280c01bb280804c5280a01d2280701dd281e0333291701542908015d290601662914018f290e01c5290901d0290901312a1801532a0901652a1a018b2a1201c62a1201302b1801512b0b01652b1d01882b1401c42b0201c72b1001dd2b1d01302c17014f2c0c01652c1e02872c1402bb2c1b01e82c07012f2d17014e2d0d01b72d2101dc2d1f012f2e16014d2e0d01662e1d01862e1401b62e2301db2e22012f2f14014d2f0c02672f1c01862f1301b62f1301ca2f0f01da2f24042f3013016a30190186301201b6301202cb300e01303110014d310b016f31140187310f01cd310c0130320e014e32080173320f0187320e01b6320f01ce320b01323309014f3306017833090188330b01b7330b01d0330801db332201343403017c34030189340701b8340601d2340501dc341101ee340901f8340401"
local function build(door)
 local old=door.ControlledLighting["ファミリー食堂"]
 local graphics=old:FindFirstChildOfClass("Decal")
 assert(graphics.Texture=="rbxassetid://74473487621794")
 local frame=door["看板枠"].CFrame*C(0,0,1.22)
 local w,h=30.26,8.07
 local lights=source:Clone()
 local body=Instance.new("Model")
 body.Name="内照看板"
 lights.Parent=body
 local function piece(m,name,x,y,z,a,b,d,col)
  local p=Instance.new("Part")
  p.Name,p.Size,p.CFrame=name,V(a,b,d),frame*C(x,y,z)
  p.Anchored,p.CanCollide,p.CanTouch=true,false,false
  p.Material,p.Color=Enum.Material.Metal,Color3.fromHex(col)
  p.Parent=m
  return p
 end
 for _,s in {-1,1} do
  piece(body,"金縁",0,s*4.15,-.25,30.8,.23,1.08,"ad8448")
  piece(body,"側枠",s*15.26,0,-.25,.24,8.07,1.08,"936c39")
 end
 for _,p in lights:GetChildren() do
  local cf=origin:ToObjectSpace(p.CFrame)
  local scale=V(w/44.58,h/8.64,1)
  p.Size=p.Size*cf:VectorToObjectSpace(scale):Abs()
  p.CFrame=frame*C(cf.Position*scale)*cf.Rotation
  local weak=cf.X>0 and cf.Y< -1
  if p.Name=="蛍光管" then
   p.Color=Color3.fromHex(weak and "d7be8b" or "fffbe8")
  elseif p.Name=="乳白板の透過光" then
   p.Color=p.Color:Lerp(Color3.fromHex("725330"),weak and .48 or .2)
  elseif p.Name=="乳白アクリル" then
   p:FindFirstChildOfClass("Decal"):Destroy()
   local face=graphics:Clone()
   face.Transparency=.37
   face.Color3=Color3.fromHex("f7e3bc")
   face.Parent=p
  end
 end
 local text=Instance.new("Model")
 text.Name="浮き文字"
 text.Parent=body
 for i=1,#glyph,8 do
  local function byte(k) return tonumber(glyph:sub(i+k,i+k+1),16) end
  local x,y,a,b=byte(0),byte(2),byte(4),byte(6)
  local stroke=piece(text,"切文字",((x+a/2)/256-.5)*w,(.5-(y+b/2)/68)*h,.295,a*w/256,b*h/68,.226,"561813")
  local ink=graphics:Clone()
  ink.Transparency=0
  ink.UVScale=Vector2.new(a/256,b/68)
  ink.UVOffset=Vector2.new(x/256,y/68)
  ink.Color3=Color3.fromHex("d7b4a1")
  ink.Parent=stroke
 end
 local age=piece(body,"表面のくすみ",0,0,.44,w,h,.03,"ffffff")
 age.Transparency=1
 for i,id in {"11254907942","127637967312446"} do
  local d=Instance.new("Decal")
  d.Texture="rbxassetid://"..id
  d.Face,d.ZIndex=Enum.NormalId.Back,i
  d.Color3=Color3.fromHex("997046")
  d.Transparency=i==1 and .84 or .78
  d.Parent=age
 end
 for _,p in body:GetDescendants() do
  if not p:IsA("BasePart") then continue end
  local cf=unit.Floor.CFrame:ToObjectSpace(p.CFrame)
  local half=p.Size/2
  local edge=cf.Position:Abs()+cf.RightVector:Abs()*half.X+cf.UpVector:Abs()*half.Y+cf.LookVector:Abs()*half.Z
  assert(p.Anchored and edge.X<=54 and edge.Z<=54 and edge.Y<=25.75,p.Name..tostring(edge))
 end
 return function()
  local prior=door:FindFirstChild(body.Name)
  if prior then prior:Destroy() end
  old.Transparency=1
  old.Material=Enum.Material.SmoothPlastic
  graphics.Transparency=1
  body.Parent=door
 end
end
local first=build(shop["後側入口"])
local second=build(shop["右側入口"])
first()
second()
return #glyph/8
