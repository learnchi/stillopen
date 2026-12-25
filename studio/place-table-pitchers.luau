-- Studio編集用。両店を作成した後に実行。再実行すると水差しだけを再配置する。
local locations={
	{workspace.Unit_Corner_restaurant,"ファミリー食堂",16,9},
	{workspace.Unit_TJunction_foodcourt,"軽食コーナー",6,4},
}
local rng=Random.new()
local C,R,V=CFrame.new,CFrame.Angles,Vector3.new
local function pitcher(cf)
	local m=Instance.new("Model")
	m.Name="水差し"
	m:SetAttribute("Builder","TablePitcher")
	local bodyColor=BrickColor.new("Sand green").Color
	local lid=Color3.fromHex("f4f2e6")
	local function piece(name,shape,pose,size,color)
		local p=Instance.new("Part")
		p.Name,p.Shape,p.Size=name,shape,size
		p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery=true,false,false,false
		p.CastShadow=false
		p.Color,p.Material=color,Enum.Material.SmoothPlastic
		p.CFrame=cf*pose
		p.Parent=m
		return p
	end
	local function disc(name,y,h,d,color)
		return piece(name,Enum.PartType.Cylinder,C(0,y,0)*R(0,0,math.pi/2),V(h,d,d),color)
	end
	disc("底縁",.038,.076,1.22,bodyColor)
	disc("底",.092,.064,1.32,bodyColor)
	disc("胴",.665,1.1,1.365,bodyColor)
	for j=1,9 do
		disc("肩",1.215+(j-.5)*.095,.096,1.365-.156*(j/9)^1.4,bodyColor)
	end
	disc("口縁",2.075,.067,1.235,bodyColor)
	disc("白い蓋",2.177,.155,1.224,lid)
	disc("蓋の縁",2.267,.045,1.176,lid)
	disc("くぼみ",2.295,.018,1.025,Color3.fromHex("dfdfcd"))
	piece("蓋のつまみ",Enum.PartType.Block,C(-.04,2.332,0),V(.73,.065,.105),lid)
	piece("注ぎ口",Enum.PartType.Block,C(.665,2.208,0)*R(0,0,.32),V(.36,.058,.232),lid)
	for _,s in {-1,1} do
		piece("注ぎ口の縁",Enum.PartType.Block,C(.664,2.249,.104*s)*R(0,s*.15,.22),V(.345,.09,.041),lid)
	end
	local points={V(-.56,.66,0)}
	for _,arc in {{.85,-90},{1.75,-180}} do
		for j=0,5 do
			local a=math.rad(arc[2]-j*18)
			table.insert(points,V(-.81+.19*math.cos(a),arc[1]+.19*math.sin(a),0))
		end
	end
	table.insert(points,V(-.55,1.94,0))
	for i=2,#points do
		local a,b=points[i-1],points[i]
		local delta=b-a
		piece("取っ手",Enum.PartType.Cylinder,C((a+b)/2)*R(0,0,math.atan2(delta.Y,delta.X)),V(delta.Magnitude,.158,.158),bodyColor)
		if i<#points then piece("丸み",Enum.PartType.Ball,C(b),V(.159,.159,.159),bodyColor) end
	end
	return m
end

local function placement(t)
	local top=t["メラミン天板"]
	local circular=top.Shape==Enum.PartType.Cylinder
	local plane=top.CFrame*(circular and R(0,0,-math.pi/2) or C())*C(0,(circular and top.Size.X or top.Size.Y)/2,0)
	local radius=1.14 -- 取っ手を含め、どの向きでも卓上に収める
	local function free(x,z)
		if circular then
			if math.sqrt(x*x+z*z)+radius>top.Size.Y/2 then return false end
		elseif math.abs(x)+radius>top.Size.X/2 or math.abs(z)+radius>top.Size.Z/2 then
			return false
		end
		for _,p in t:GetDescendants() do
			if not p:IsA("BasePart") or p==top or p:FindFirstAncestor("水差し") then continue end
			local c=plane:ToObjectSpace(p.ExtentsCFrame)
			local h=p.ExtentsSize*.5
			local e=c.RightVector:Abs()*h.X+c.UpVector:Abs()*h.Y+c.LookVector:Abs()*h.Z
			if c.Y+e.Y>.003 and c.Y-e.Y<2.4 then
				local dx=math.max(0,math.abs(c.X-x)-e.X)
				local dz=math.max(0,math.abs(c.Z-z)-e.Z)
				if dx*dx+dz*dz<radius*radius then return false end
			end
		end
		return true
	end
	for _=1,160 do
		local x=rng:NextNumber(-3.38,2.75)
		local z=rng:NextNumber(-1.45,1.45)
		if circular then z=rng:NextNumber(-2.77,2.77) end
		if free(x,z) then return plane*C(x,0,z)*R(0,rng:NextNumber(-math.pi,math.pi),0) end
	end
end

local previous,pending,report={},{},{}
for _,spec in locations do
	local unit,name,total,number=table.unpack(spec)
	local seats=unit[name]["客席"]
	local order={}
	for i=1,total do
		local t=seats["テーブル席"..i]
		local old=t:FindFirstChild("水差し")
		if old then
			assert(old:GetAttribute("Builder")=="TablePitcher")
			table.insert(previous,old)
		end
		table.insert(order,t)
	end
	local chosen={}
	while #chosen<number do
		assert(#order>0,name.."の卓上に空きがありません")
		local t=table.remove(order,rng:NextInteger(1,#order))
		local cf=placement(t)
		if cf then
			local m=pitcher(cf)
			for _,p in m:GetChildren() do
				local c=unit.Floor.CFrame:ToObjectSpace(p.CFrame)
				local h=p.Size*.5
				local e=c.RightVector:Abs()*h.X+c.UpVector:Abs()*h.Y+c.LookVector:Abs()*h.Z
				assert(math.abs(c.X)+e.X<=54 and math.abs(c.Z)+e.Z<=54 and c.Y+e.Y<=25.75 and c.Y-e.Y>=.75)
			end
			pending[t]=m
			table.insert(chosen,t.Name)
		end
	end
	report[name]=chosen
end
for _,m in previous do m:Destroy() end
for t,m in pending do m.Parent=t end
return report
