-- Studio編集用。エントランス制作後に実行。原型を追加したときも再実行できる。
local entrance=workspace.Unit_Entrance
local hall=entrance.GrandHall
local source=hall["床の石象嵌"]
local template=entrance.Floor.CFrame
local inlayName="床の石象嵌"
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

local steps={}
for _,p in hall["増設エスカレーター・休止中"]:GetChildren() do
 if p.Name=="鋼製ステップ" then
  for _,d in p:GetChildren() do
   if d:IsA("Decal") and d.Face==Enum.NormalId.Top then steps[p]=d end
  end
  assert(steps[p] and p.Material==Enum.Material.Metal)
 end
end

-- 迷路の接続属性と床の形が異なる通用口も、実際の通路床に合わせる。
local function layout(unit)
 local f=unit.Floor.CFrame
 local arms={left=false,right=false,front=false,back=false}
 local surfaces={}
 for _,p in unit.carpet:GetChildren() do
  if not p:IsA("BasePart") then continue end
  local base=entrance.carpet:FindFirstChild(p.Name)
  if not base then continue end
  surfaces[p]=base
  local v=f:PointToObjectSpace(p.Position)
  assert(math.abs(v.Y+p.Size.Y/2-.75)<.01,unit.Name.." 床の高さを確認してください")
  if p.Name:match("^aisle") then
   if v.X < -16 then arms.left=true elseif v.X > 16 then arms.right=true end
   if v.Z < -16 then arms.front=true elseif v.Z > 16 then arms.back=true end
  end
 end
 local model=Instance.new("Model")
 model.Name=inlayName
 model:SetAttribute("EntranceInlay",true)
 local previous=unit.carpet:FindFirstChild(inlayName)
 assert(not previous or previous:GetAttribute("EntranceInlay"))
 -- 直進・袋小路では菱形の列を通路に沿って90度回す。
 local turn=not arms.left and not arms.right
 for _,piece in source:GetChildren() do
  local cf=template:ToObjectSpace(piece.CFrame)
  local size=piece.Size
  if piece.Name=="縁取り" then
   local alongX=size.X>size.Z
   local low,high
   if alongX then low,high=arms.left,arms.right else low,high=arms.front,arms.back end
   local a,b=low and -53.995 or -15.365,high and 53.995 or 15.365
   local mid=(a+b)/2
   if alongX then
    cf=cf+Vector3.new(mid,0,0)
    size=Vector3.new(b-a,size.Y,size.Z)
   else
    cf=cf+Vector3.new(0,0,mid)
    size=Vector3.new(size.X,size.Y,b-a)
   end
  elseif piece.Name=="菱形" then
   if turn then cf=CFrame.Angles(0,-math.pi/2,0)*cf end
   if (cf.X < -16 and not arms.left) or (cf.X > 16 and not arms.right)
    or (cf.Z < -16 and not arms.front) or (cf.Z > 16 and not arms.back) then continue end
  end
  local p=piece:Clone()
  p.Size=size
  p.CFrame=f*cf
  p.CanCollide=false
  p.CanTouch=false
  p.CanQuery=false
  p.CastShadow=false
  p.Parent=model
 end
 return function()
  for p,base in surfaces do
   p.Material=base.Material
   p.MaterialVariant=base.MaterialVariant
   p.Color=base.Color
   p.Reflectance=base.Reflectance
  end
  if previous then previous:Destroy() end
  model.Parent=unit.carpet
 end
end
local changes={}
for _,unit in workspace:GetChildren() do
 if unit~=entrance and unit:IsA("Model") and unit.Name:match("^Unit_") and unit:FindFirstChild("carpet") then
  table.insert(changes,layout(unit))
 end
end
for _,apply in changes do apply() end
local count=0
for step,top in steps do stripeSides(step,top) count+=1 end
return {#changes,count}
