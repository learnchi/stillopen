-- 吉田商店、向かいのシャッター、軽食コーナーを作った後に編集モードで実行。
local u=workspace:FindFirstChild("Unit_Straight_stationery") or workspace["Unit_Straight_stationery "]
local shop=u["吉田商店"]
local front=shop["木枠とひさし"]
local closed=u["向かいのシャッター"]
local food=workspace.Unit_TJunction_foodcourt["軽食コーナー"]["店構え"]
local C,R,V=CFrame.new,CFrame.Angles,Vector3.new
local pi=math.pi
local base=u.Floor.CFrame*C(0,.75,0)*R(0,pi/2,0)
local function copy(m,p,cf,size)
 local q=p:Clone()
 q.Size=size
 q.CFrame=cf
 q.Parent=m
 return q
end
local doors=Instance.new("Model")
doors.Name="両側の格子戸"
local shutters=Instance.new("Model")
shutters.Name="両側のシャッター"
local shelves={}
for _,p in shop:GetDescendants() do
 if p.Name=="商品棚" and math.abs(base:PointToObjectSpace(p.Position).X)>48 then
  local d=assert(p:FindFirstChildOfClass("Decal"))
  assert(d.Face==Enum.NormalId.Front)
  table.insert(shelves,p)
 end
end
assert(#shelves==2)
for _,side in {-1,1} do
 local turn=R(0,-side*pi/2,0)
 local dest=base*C(side*53.25,0,31.15)*turn
 local src=base*C(side*42.5,0,20)
 for _,p in front:GetDescendants() do
  if p.Name=="引戸ガラス" or p.Name=="腰壁" or p.Parent==front["引戸の格子"] then
   local cf=src:ToObjectSpace(p.CFrame)
   if math.abs(cf.X)<10 then
    local k=21.24/18
    copy(doors,p,dest*C(cf.X*k,cf.Y,cf.Z),p.Size*V(k,1,1))
   end
  end
 end
 local tin=front["亜鉛引き波板"]
 copy(doors,tin["鉄板"],dest*C(0,19.43,0),V(21.7,11,.9))
 for i=-15,15 do
  copy(doors,tin["縦波"],dest*C(i*.69,19.68,-.45)*R(0,0,pi/2),V(10.48,.42,.42))
 end
 copy(doors,front["引戸の格子"]["横桟"],dest*C(0,13.84,0),V(21.7,.54,.68))
 local corner=side==1 and -1 or 1
 copy(doors,front["柱"],dest*C(corner*11.17,6.94,0),V(1.02,13.88,1.04))
 local endFrame=base*C(side*53.25,0,-30.65)*turn
 local function panel(n,y,z,w,h,d,x)
  copy(shutters,closed[n],endFrame*C(x or 0,y,z),V(w,h,d))
 end
 panel("上壁",20.4,0,22.7,9,1)
 panel("帯",17,-.64,22.7,1,.2)
 panel("鋼板",8,0,21.7,16,.4)
 for j=1,30 do panel("スラット",j*.515,-.23,21.68,.083,.12) end
 panel("座板",.2,-.3,21.68,.4,.38)
 panel("錠",1.25,-.35,1.15,.45,.27)
 for _,x in {-11.1,11.1} do panel("ガイド",8,0,.5,16,1.26,x) end
end
for _,m in {doors,shutters} do
 for _,p in m:GetChildren() do
  local cf=base:ToObjectSpace(p.CFrame)
  local h=p.Size/2
  local edge=cf.Position:Abs()+cf.RightVector:Abs()*h.X+cf.UpVector:Abs()*h.Y+cf.LookVector:Abs()*h.Z
  assert(edge.X<=54.001 and edge.Z<=54.001 and edge.Y<=25.001,p.Name)
 end
end
for _,p in shelves do
 local prev=p:FindFirstChild("裏側の陳列")
 if prev then prev:Destroy() end
 local d=p:FindFirstChildOfClass("Decal"):Clone()
 d.Name,d.Face,d.Parent="裏側の陳列",Enum.NormalId.Back,p
end
for _,m in {front,closed,food} do
 for _,p in m:GetChildren() do
  if p.Name=="袖壁" or (m==front and p.Name=="腰板") or (m==food and p.Name=="見切り")
   or (m==front and p.Name==doors.Name) or (m==closed and p.Name==shutters.Name) then p:Destroy() end
 end
end
doors.Parent,shutters.Parent=front,closed
return {#doors:GetChildren(),#shutters:GetChildren(),#shelves}
