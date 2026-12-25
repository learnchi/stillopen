-- Studio編集用。座標は売り場の床面を基準とし、+Zを店の奥に向ける。
local name = "Unit_Straight_stationery"
local unit = assert(workspace:FindFirstChild(name) or workspace:FindFirstChild(name.." "))
local origin = unit.Floor.CFrame * CFrame.new(0,.75,0) * CFrame.Angles(0,math.pi/2,0)
local assets = {
	woodSign = "93032633724679",
	postal = "138049086730312",
	asahi = "123532660107458",
	capsule = "81670373253294",
	shelf = "74209621437987",
	goods = "73656177072568",
	sign = "107440225991878",
	cards = "104677557582494",
}
local C, M, F = Color3.fromRGB, Enum.Material, Enum.NormalId
local walnut, oak, paper = C(73,43,30), C(152,94,54), C(226,207,161)
local blue, rust, brass = C(35,83,92), C(170,60,33), C(176,136,73)
local colors = {blue,rust,paper,C(207,146,36),C(70,108,80),C(54,63,97),C(183,107,92)}
local rng = Random.new(1973)
local function model(parent,label)
	local m = Instance.new("Model")
	m.Name,m.Parent = label,parent
	return m
end
local shop = model(nil,"吉田商店")
local closed = model(nil,"向かいのシャッター")
local facade = model(shop,"木枠とひさし")
local lights = model(shop,"ControlledLighting")
local frame = origin
local function part(parent,label,x,y,z,w,h,d,color,material,solid,rotation)
	local p = Instance.new("Part")
	p.Anchored,p.CanCollide,p.CanTouch = true,solid == true,false
	p.Name,p.Color,p.Material = label,color,material or M.Wood
	p.Size = Vector3.new(w,h,d)
	p.CFrame = frame * CFrame.new(x,y,z) * (rotation or CFrame.identity)
	p.TopSurface,p.BottomSurface = Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
local function image(p,key,tile,face)
	local decal = Instance.new("Decal")
	decal.Face = face or F.Front
	decal.Texture = "rbxassetid://"..assets[key]
	if tile then
		decal.UVScale = Vector2.new(.244,.244)
		decal.UVOffset = Vector2.new(tile%4*.25+.003,math.floor(tile/4)*.25+.003)
	end
	decal.Parent = p
end
local function lamp(p,power,range)
	local light = Instance.new("PointLight")
	light.Color,light.Range,light.Brightness = C(255,219,163),range,power
	light.Parent = p
end
local function disc(parent,label,x,y,z,h,d,color,material,vertical)
	local p = part(parent,label,x,y,z,h,d,d,color,material,false,
		vertical and CFrame.Angles(0,0,math.pi/2) or CFrame.Angles(0,math.pi/2,0))
	p.Shape = Enum.PartType.Cylinder
	return p
end

for _,side in {-1,1} do
	part(facade,"袖壁",side*53.25,12.47,29.8,1,24.94,24.4,paper,M.Plaster,true)
	part(facade,"腰板",side*53.25,3,29.8,1.1,6,24.4,walnut,nil,true)
	part(closed,"袖壁",side*53.25,12.47,-30,1,24.94,24,C(155,146,127),M.Plaster,true)
end
-- 縦波の亜鉛鉄板。小口と継ぎ目にだけ錆を残す。
local tin = model(facade,"亜鉛引き波板")
local zinc, stain = C(151,153,149), C(119,81,54)
local wear = Random.new(1949)
part(tin,"鉄板",0,19.43,20,106.5,11,.9,zinc,M.Metal,true)
for i=-76,76 do
	local x = i*.695
	local tone = zinc:Lerp(C(100,105,103),wear:NextNumber(0,.28))
	disc(tin,"縦波",x,19.68,19.55,10.48,.42,tone,M.Metal,true)
	if (i+76)%12==0 then
		part(tin,"重ね目",x+.29,19.68,19.51,.076,10.48,.09,stain,M.CorrodedMetal)
		for _,y in {14.81,24.48} do
			disc(tin,"傘釘",x,y,19.32,.1,.16,stain,M.CorrodedMetal)
		end
	end
	if wear:NextNumber()<.35 then
		local h=wear:NextNumber(.12,.86)
		part(tin,"錆だれ",x+.24,14.5+h/2,19.49,.085,h,.13,stain,M.CorrodedMetal)
	end
end
for _,y in {14.55,24.8} do
	part(tin,"水切り",0,y,19.39,106.5,.18,.49,C(109,113,109),M.Metal)
end

-- name.pngの墨の輪郭を横に走査。各8桁は文字内のX、Y、幅、高さを各2桁の16進数で表す。
local glyphs = {
	{"吉", table.concat({
		"3c050301370601013b06070136070d0136080f0135091301340a1701340b1801340c1a01350d1a01350e1b0336111b01",
		"37121b0138131a01391419033a1718013a1817013a1916013a1a15013a1b14033a1e1306661e0601651f0a0164200c01",
		"62210f015c2216015b2318013a2414025124040156241e01502526013a263d013a2714014f2729013a283f0139294101",
		"392a4201382b4301392c4301382d44012b2e0101372e4501282f0701332f4901243005022b30020132304a012e314e01",
		"203208012c3250011b33420162331a010f34020118344101633418010e3505011535400162351801063604010c364701",
		"633602016936100104374d016d370b0103384a017138010103394902033b4802023d3601393d1201023e2f01343e0201",
		"3a3e1102023f2d0101402d013a40100100412d023a410f025042050100432b01394310024e430a01004429014d440e01",
		"0145270139452301014624013a462201024722013a4723020348200104491d0139492501054a1a01394a2601064b1801",
		"374b2801064c1601344c2b01074d1301324d2d01084e1001304e2e01094f0e012f4f2f010d5008012c5032010e510501",
		"2a51330126523701255336012454350123552b015055070122562a01235725012358230124591e01255a1c01595a0601",
		"265b1801555b0c01275c1601545c0f01285d01012a5d1101525d12012c5e0401325e0701505e1601315f05014d5f1c01",
		"2f6003014b60200149612301476226014563290144642b0142652d0121660101236601013d663301206706013b673501",
		"206809013968380120690b0138693901206a0d01356a1c01526a1f01206b0e01346b1901536b1e011f6c1001336c1801",
		"526c1f011e6d1101326d1601526d1e021e6e1201326e13011e6f2501516f1e011e70230151701d011e71210151711b01",
		"1e7215013672080150721701697202011f731401397301014f73170169730101207413014f741601217513024f751501",
		"4e761601227712024d7717014c781801237911024c7915014b7a1502237b1001237c11014a7c1601247d1001487d1701",
		"247e1101457e1b01247f1001427f1f01248011013e802401258110013b8128012582110139822b0125833f0125844002",
		"25863f0125873e0125883d0126893d02268b27014e8b1501278c21014f8c1301288d1a01528d0f01298e1401578e0101",
		"5b8e0201298f11012a900f012b910e022c930d022d950c01309608013197050133980301",
	}), 10},
	{"田", table.concat({
		"5424040151250a014f260e014927150145281a013f29020144291e01392a2b01372b2e01312c3501302d3701092e0101",
		"2f2e3901072f05012d2f3c0104300a012c303e0103310c012a31400103320d012532460102330f012333480102341002",
		"1934080122344a01183554010236110118362a0150361d010137120117372a0151371c07003814021738270117392201",
		"003a3902013c3901013d29012c3d0f01013e1601193e10012d3e0f01503e1d01023f15011a3f0e012d3f1002503f1c02",
		"024016011a400d01034116011b410a012e41100250411b01044215011c42080150421a01044316012f430f0350431901",
		"05441502504418014f451901054616012e4610014f461804064715052e470f012e481001404803012e4919012e4a1a01",
		"4e4a18032e4b1b02074c1401074d13062d4d1d014e4d17012c4e1e014e4e16022a4f2001275024014d50170224512801",
		"22522a014d5216020753140120532b01075415011f542b014d541202605402010755420160550101075641014c561501",
		"08573e014c57160208583c01085934014c5911025e590301085a3301085b32034c5b13014c5c14014b5d10015e5d0301",
		"085e21022c5e0e014a5e0401505e0b015e5e02012d5f0d024a5f0302505f0c02086013021d600b011e6109012c610d03",
		"496104014e61050154610701096211021f62070149621101496303014d630c010a6410032c640c054864110148651001",
		"476610010a6701010d670d0147671102096802010e680d01096913012c690b023d691b010a6a12013a6a1e010b6b1101",
		"2c6b2d020b6c01010d6c10010b6d03010f6d0e032b6d33010b6e0201286e3501256f38010d70100122703a010d711101",
		"20713c010c724f010b7350040b774f010c782c013b781f010c792701417919020c7a23010c7b1c01427b17010c7c1a01",
		"427c16010d7d1701427d15010d7e1401437e14010e7f1201447f12010f8011014580110110811001458106014c810901",
		"11820e01468203014a8201014d82070113830c014e83040214840b01158508015085010116860601178705011a880101",
	}), 144},
	{"商", table.concat({
		"2b0703012a08090126090e01260a1001250b1401250c1701260d1701260e1801260f19012710190127111a0228131a01",
		"29141a012a1519022b1718012c1817025a18080155190f012c1a1601541a11012b1b1601531b13012a1c17014e1c1a01",
		"2a1d16014b1d1f01291e1a01451e2601281f44012820060131203c012721020131213d022f233f012e2441012d254201",
		"21260101292646011d2705012827290152271c011b2806012628290157281701182909012329270159291401042a0301",
		"162a33015c2a0e01032b0601122b38015e2b0c01032c08010f2c28013b2c1101602c0701032d30013b2d1301032e2f01",
		"3c2e1301022f2f013d2f120202302e0102312c013c31130101322b013b321402003329023a3414010135280139351401",
		"013629013936130101371d011f370c013837100101381c0120380e0238380e01523806010239190137390e0150390a01",
		"033a17011f3a0f04373a0c014d3a0f01043b1501363b0e01473b1701043c1401363c2a01053d1201353d2d01053e1101",
		"203e0e02343e2f01063f0f01333f310107400d0121400c01324032010b41080122410b02304135010d4203012f423701",
		"23431c0141430101454322012444180150441701244519015145160223461a0120471e01514717031e48210119491901",
		"34490c01194a1601354a0b01514a1602184b1701364b0b010a4c0301194c1601364c1301514c1501094d0701194d1702",
		"364d1601524d1301084e0a01364e1701524e1206074f0c011a4f1601364f180107500d021b501601355019011c511501",
		"35511a0108520c0123520d0235521b0208530d0109540d0122540d0136541a02525411030a550d0122550c010b560c01",
		"21560d01365618010b570d0221570c01375717015257120320580d01385815010b590c041f590d01395913011e5a0d01",
		"3b5a0a01525a11051d5b0e011c5c0e013b5c01010a5d0d051b5d0f01385d08011b5e0e01375e0a011a5f0e01365f0c01",
		"525f10051a600d013460100119610d013261130109620e0119620c0130621601096310011a630a012e63190109640f01",
		"1a6405012c641c0153640f0809650e011b6502012b651d0109660d022a661e011e6704012967200108680e021d680701",
		"28680c01356814011d69080128690a0136691301096a0d011d6a0901276a0901366a1201086b0d021c6b1201356b1201",
		"1c6c0d012a6c0201356c1101526c1001076d0e021d6d0b01346d1002526d11021d6e0c02086f0d02336f1001536f1003",
		"1e700c0233700f0107710d0232710f011f720a02317210015372110206730e022f7312011f740b012d74150152741202",
		"06750f021f752306517613020577100105780f0252781205047a0f021f7b2201037c10011f7c2001027d1102207d1601",
		"517d1402207e0e01017f1305217f0a01507f1501228009034f801601468102014a811b0146821f022383070101841403",
		"258404013d84030146841e013e8526013f862501018713014187230102881201438820010389110145891d02048a1001",
		"048b0f01468b1b01048c0e01458c1c01058d0b01478d1902068e0901078f0701488f1701089005014990160108910401",
		"4b9113014c9212014c9311014d9410014e950e014f960c014f9707015098060151990301",
	}), 263},
	{"店", table.concat({
		"3e0909013b0a0d01390b1101350c1801340d1b01340e1c01330f1f013310200133112102331322013414220136152001",
		"37161f0138171e0139181d013a191c013b1a1a013c1b19015f1b08013d1c17015d1c0c013d1d16015b1d10013c1e1601",
		"581e16013b1f1501561f19013a20150153201d01392138013922390138233a0138240801412432023725070134260701",
		"3d263502332708012f2842012d2944012a2a4601272b48011a2c0501232c4b01192d3a015a2d0301612d0901182e3901",
		"5a2e0201172f34014e2f01011730310217323201173333011734260140340c011835240141350c011936220141360d01",
		"1a372001403710011a381f01403811011a391d01403912021b3a1a01603a02011c3b1701413b12015e3b08011d3c1401",
		"423c11025d3c0a011e3d13015d3d0d011f3e1201433e10025c3e0f01243f0e04593f130144400f015740150144412901",
		"44422a0123430f0243432b032245100122460f0243462a014347290221480f0120490f0243492801434a27011f4b0f02",
		"434b2601434c15015c4c0301604c06011f4d0e02434d1101434e0f031e4f0f011d500f0243510e011c520f0143520d02",
		"1c530e0342540e021b560e0142560f021a570e015f5707011a580d0142580e035e580b0119590f015c590e011a5a0e02",
		"585a1401425b0d03565b19011b5c0c01545c1c011a5d0c01525d1f011b5e0a01435e2f011b5f0b01435f0101455f2e01",
		"1b600a014160030146602e011a610b014161010146612f0119620c012b6207014462310119630b022b6309013c630301",
		"436333012a640b0139643d0218650c012a650c0118660b012a660d013a661b0159661d0117670c022a672a015a671c02",
		"2a68270116690d012a69240159691d02166a0c012a6a2101156b0d022b6b1b01596b1c012b6c1a01586c1c01146d0e01",
		"2c6d1701576d1b01146e0d012c6e1002576e1a01136f0e01576f190113700d012d700f055670190112710e0156711801",
		"11720f015572180210731002547418010f7510012d751004537518010e761101537617010d771101527717010c781201",
		"507818010b7913012d790f014f7918010b7a12012e7a0e014b7a1b010a7b13012e7b0f02477b20010b7c1201427c2501",
		"0a7d12022e7d1101407d29012d7e3e01097f12022e7f3e02088112012e813f01088211012e8240020783110106841101",
		"2f843f0205850d011485010104860d0130863e0103870d0131873b0202880b0101890b01318918014a892301018a0a01",
		"318a1601558a1701008b0401068b0401328b1101578b1401008c0301068c0301328c0e015b8c0e01008d0201328d0d01",
		"5e8d0501338e0c01348f0a013590080137910601399203013a930101",
	}), 373},
}
local letters = model(facade,"真鍮切文字")
local geo = game:GetService("GeometryService")
for _,glyph in glyphs do
	local strips = {}
	for run in glyph[2]:gmatch("........") do
		local x,y = glyph[3]+tonumber(run:sub(1,2),16),tonumber(run:sub(3,4),16)
		local w,h = tonumber(run:sub(5,6),16),tonumber(run:sub(7,8),16)
		-- 通路から見て左がローカル+X。作業用の部材はWorkspaceに置かない。
		local p = Instance.new("Part")
		p.Anchored = true
		p.Size = Vector3.new(w*.059,h*.05+.003,.48)
		p.CFrame = CFrame.new((250-x-w/2)*.059,(79-y-h/2)*.05,0)
		table.insert(strips,p)
	end
	local first = table.remove(strips,1)
	local result = geo:UnionAsync(first,strips,{SplitApart=false,CollisionFidelity=Enum.CollisionFidelity.Box})
	local letter = assert(result[1])
	letter.CFrame = origin*CFrame.new(0,19.65,19.12)*first.CFrame
	letter.Name,letter.Anchored,letter.CanCollide,letter.CanTouch = glyph[1],true,false,false
	letter.UsePartColor = true
	letter.Material,letter.Color,letter.Reflectance = M.Metal,C(77,52,23),.025
	letter.Parent = letters
	first:Destroy()
	for _,p in strips do p:Destroy() end
end

-- 既存のメーカー看板を、長さの異なる取付金具で波板の上に固定。
local function billboard(label,key,x,y,w,h,angle,trim)
	local mounts = model(facade,label.."取付枠")
	frame = origin*CFrame.new(x,y,18.98)*CFrame.Angles(0,0,math.rad(angle))
	part(mounts,"縁金",0,0,0,w,h,.55,trim,M.Metal)
	image(part(lights,label,0,0,-.37,w-.46,h-.46,.22,paper,M.Neon),key)
	for _,s in {-1,1} do
		for _,t in {-1,1} do
			local u,v = s*(w/2-.18),t*(h/2-.86)
			part(mounts,"継ぎ金",u,v,.34,1.58,.46,.41,C(89,86,73),M.Metal)
			part(mounts,"押さえ",u,v,-.4,.7,.54,.21,trim,M.CorrodedMetal)
			disc(mounts,"六角ボルト",u,v,-.54,.1,.18,zinc,M.Metal)
			disc(mounts,"固定鋲",u+s*.65,v,.09,.18,.19,stain,M.Metal)
		end
	end
	frame = origin
end
billboard("つばめ鉛筆","sign",34.2,19.61,36.4,9.35,-.68,brass)
billboard("朝日事務用品","asahi",-34.65,19.45,34.7,9.02,.92,blue)
part(facade,"桁",0,14,19.1,107,1,1.5,walnut,nil,true)
for _,x in {-52,-33,-11,11,33,52} do
	part(facade,"柱",x,7,20,.94,14,1,walnut,nil,true)
	part(facade,"根巻",x,.68,20,1.06,1.36,1.1,brass,M.Metal)
end
-- 看板の通路側の端はZ=14.55。ひさしの先に0.8studの余裕を取る。
local lip, rear = 13.75,19.75
local slope = (14.03-12.7)/(rear-lip)
local function awningHeight(z)
	return 12.7+(z-lip)*slope
end
local middle = (rear+lip)/2
local length = (rear-lip)*math.sqrt(1+slope*slope)
local tilt = CFrame.Angles(-math.atan(slope),0,0)
for j=0,59 do
	local x = (j-29.5)*1.77
	local color = j%3==0 and paper or rust
	part(facade,"縞の帆布",x,awningHeight(middle),middle,1.773,.14,length,color,M.Fabric,false,tilt)
	part(facade,"垂れ",x,12.32,lip,1.773,.9,.13,color,M.Fabric)
end
for _,x in {-42.5,42.5} do
	part(facade,"腰壁",x,1.5,20,18.1,3,.8,blue,nil,true)
	part(facade,"引戸ガラス",x,8.25,20,18,10.5,.12,C(173,201,188),M.Glass,true).Transparency=.78
	image(part(facade,"琺瑯広告",x,1.55,19.47,7.2,2.3,.28,brass,M.Metal),"sign")
end

-- 左右の引戸は柱の内側から隣の柱までを木枠で納める。
local lattice = model(facade,"引戸の格子")
for _,s in {-1,1} do
	local x = s*42.5
	for _,dx in {-9,9} do
		part(lattice,"戸框",x+dx,8.25,20,.44,10.5,.54,walnut)
	end
	for j=0,4 do
		local edge = j==0 or j==4
		part(lattice,"横桟",x,3+j*2.625,20,18,edge and .34 or .17,.38,walnut)
	end
	for j=-2,2 do
		part(lattice,"縦桟",x+j*3,8.25,20,j==0 and .32 or .16,10.5,.43,walnut)
	end
	for _,dx in {-.38,.38} do
		part(lattice,"引手",x+dx,4.62,19.75,.12,1.05,.16,brass,M.Metal)
	end
end

local postal = model(facade,"郵便切手類・印紙")
local steel = C(86,76,62)
frame = origin*CFrame.new(49,0,17.25)*CFrame.Angles(0,math.pi/2,0)
local plate = part(postal,"琺瑯看板",0,9.42,0,5.4,3.6,.09,C(231,226,207),M.Metal)
plate.Reflectance = .08
image(plate,"postal")
image(plate,"postal",nil,F.Back)
for _,x in {-1.65,1.65} do
	local top = awningHeight(17.25-x)-.15
	part(postal,"軒金具",x,top,0,.3,.26,.28,steel,M.Metal)
	disc(postal,"吊り棒",x,(11+top)/2,0,top-11,.066,steel,M.Metal,true)
	disc(postal,"留め金",x,11.03,0,.16,.19,steel,M.Metal)
	disc(postal,"鋲",x,11.03,0,.19,.095,brass,M.Metal)
end
frame = origin

local rack = model(shop,"店頭のガチャガチャ")
local standFrame = origin*CFrame.new(-29,0,13.35)*CFrame.Angles(0,.12,0)
frame = standFrame
local iron = model(rack,"錆びた鉄台")
local green,oxide = C(55,94,66),C(130,64,33)
local chrome,black = C(188,186,171),C(34,27,24)
for _,s in {-1,1} do
	local x = s*2.14
	part(iron,"接地脚",x,.075,0,.15,.15,2.9,green,M.CorrodedMetal,true)
	part(iron,"後支柱",x,3.37,1.03,.13,6.54,.14,green,M.CorrodedMetal,true)
	part(iron,"前脚",x,.88,-.96,.14,1.62,.14,green,M.CorrodedMetal,true)
	part(iron,"赤錆",x,.31,-.96,.15,.34,.15,oxide,M.CorrodedMetal)
	for _,y in {1.65,5.25} do
		part(iron,"腕木",x,y,0,.15,.15,2.22,green,M.CorrodedMetal)
		part(iron,"補強",x,y-.56,.49,.11,1.45,.11,green,M.CorrodedMetal,false,CFrame.Angles(-.785,0,0))
	end
end
part(iron,"足元の横棒",0,.15,.79,4.28,.12,.13,green,M.CorrodedMetal)
for _,y in {1.65,5.25} do
	part(iron,"棚板",0,y,0,4.67,.16,1.96,green,M.CorrodedMetal,true)
	for j=1,5 do
		part(iron,"塗装剥がれ",j*.83-2.6,y,-.986,.13+j*.045,.043+j*.013,.018,oxide,M.CorrodedMetal)
	end
end

local function attachment(p,label,offset)
	local a = Instance.new("Attachment")
	a.Name,a.Position,a.Parent = label,offset,p
end
for i,series in {"ブリキのロボット","お花のゆびわ","恐竜","レーシングカー"} do
	local m = model(rack,"CapsuleMachine0"..i)
	m:SetAttribute("PriceYen",50)
	m:SetAttribute("Series",series)
	m:SetAttribute("MachineId","Yoshida0"..i)
	frame = standFrame*CFrame.new(i%2==1 and 1.15 or -1.15,i<=2 and 5.33 or 1.73,0)
	local red = C(178,46,32):Lerp(C(134,56,36),i*.09)
	local body = part(m,"Body",0,.715,0,2.12,1.43,1.75,red,M.Metal,true)
	m.PrimaryPart = body
	part(m,"裾",0,.075,0,2.16,.15,1.8,C(128,36,26),M.Metal)
	part(m,"上蓋",0,3.27,0,2.2,.15,1.88,red,M.Metal)
	part(m,"天板",0,3.38,0,1.98,.09,1.66,red,M.Metal)
	disc(m,"鍵穴",0,3.45,0,.06,.16,chrome,M.Metal,true)
	local glass = part(m,"透明ケース",0,2.315,0,2.08,1.77,1.73,C(194,214,208),M.Glass,true)
	glass.Transparency=.82
	for _,s in {-1,1} do
		for _,t in {-1,1} do
			disc(m,"アルミ枠",s*.98,2.31,t*.8,1.78,.13,chrome,M.Metal,true)
		end
	end
	for n=0,11 do
		local ball = part(m,"カプセル",n%2==0 and -.66 or .66,1.74+math.floor(n/6)*.58,
			-.42+math.floor(n%6/2)*.48,.48,.48,.48,colors[(n+i)%7+1],M.SmoothPlastic)
		ball.Shape = Enum.PartType.Ball
	end
	local card = part(m,"商品台紙_50円",0,2.315,-.837,1.81,1.75,.05,paper,M.SmoothPlastic)
	image(card,"capsule")
	local decal = card:FindFirstChildOfClass("Decal")
	decal.UVScale = Vector2.new(.496,.496)
	decal.UVOffset = Vector2.new((i-1)%2*.5+.002,math.floor((i-1)/2)*.5+.002)
	part(m,"硬貨パネル",.17,.83,-.913,.87,1.04,.09,chrome,M.DiamondPlate)
	part(m,"CoinSlot",.17,1.2,-.975,.35,.065,.055,black,M.Metal)
	disc(m,"軸受",.17,.82,-1,.13,.61,black,M.Metal)
	local handle = model(m,"Handle")
	local hub = disc(handle,"Hub",.17,.82,-1.09,.15,.53,chrome,M.Metal)
	handle.PrimaryPart = hub
	part(handle,"つまみ",.17,.82,-1.21,.71,.14,.16,chrome,M.Metal,false,CFrame.Angles(0,0,.08*i))
	attachment(body,"InteractionPoint",Vector3.new(.17,.105,-1.36))
	part(m,"取出口",-.65,.39,-.91,.62,.62,.1,black,M.Metal)
	disc(m,"受皿",-.65,.105,-.96,.14,.72,red,M.Metal,true)
	disc(m,"取出口カバー",-.65,.47,-.96,.59,.65,C(104,53,37),M.SmoothPlastic,true).Transparency=.42
	attachment(body,"CapsuleOutlet",Vector3.new(-.65,-.36,-1.37))
end
frame = origin

-- 通路の反対側
frame = origin*CFrame.Angles(0,math.pi,0)
part(closed,"上壁",0,20.4,19,106.8,9,1,C(175,165,142),M.Plaster,true)
part(closed,"帯",0,17,18.36,107,1,.34,blue,M.Metal)
for j=0,6 do
	local x = (j-3)*17.6
	part(closed,"ガイド",x,8,19,1,16,1.3,walnut,M.Metal,true)
	if j==6 then break end
	local tint = C(157,155,141):Lerp(C(113,121,116),j%3*.21)
	part(closed,"鋼板",x+8.8,8,19,16.64,16,.4,tint,M.Metal,true)
	for row=1,30 do
		part(closed,"スラット",x+8.8,row*.515,18.77,16.62,.083,.12,tint:Lerp(walnut,.34),M.Metal)
	end
	part(closed,"座板",x+8.8,.2,18.7,16.62,.4,.38,blue,M.Metal)
	part(closed,"錠",x+8.8,1.25,18.65,1.15,.45,.27,walnut,M.Metal)
end
frame = origin

local function cabinet(x,z,w,h,key,turn)
	frame = origin*CFrame.new(x,0,z)*CFrame.Angles(0,turn or 0,0)
	local m = model(shop,key=="cards" and "吊り文具" or "帳簿と鉛筆削り")
	part(m,"台輪",0,.64,0,w,1.28,2.5,walnut,nil,true)
	image(part(m,"商品棚",0,1.28+h/2,0,w,h,2.32,oak,nil,true),key)
	for _,s in {-1,1} do
		part(m,"縁",s*(w/2-.09),1.28+h/2,-1.2,.2,h,.4,walnut)
	end
	part(m,"天板",0,1.39+h,0,w+.12,.23,2.74,walnut)
	if key=="shelf" then
		for _,r in {.25,.425,.588,.773} do
			part(m,"棚板",0,1.28+h*r,-1.34,w,.13,.47,oak)
		end
	end
	frame = origin
end
cabinet(-26,48.4,18,12,"shelf")
cabinet(-10,48.4,13.5,13,"cards")
cabinet(7,48.4,20,13.5,"shelf")
cabinet(23,48.4,11.5,11.5,"cards")
cabinet(35.5,48.4,13,9,"shelf")
for _,s in {-1,1} do
	cabinet(51*s,32,17.5,12,"shelf",s*math.pi/2)
	cabinet(s*43,22.6,12,10,"cards")
end

local function pack(m,x,y,z,w,h,tile,flat)
	local depth = flat and .24 or rng:NextNumber(.25,.56)
	local p = part(m,"紙箱",x,y+(flat and depth or h)/2,z,w,flat and depth or h,flat and h or depth,
		colors[tile%7+1],M.SmoothPlastic,false,flat and CFrame.Angles(0,rng:NextNumber(-.08,.08),0) or nil)
	image(p,"goods",tile,flat and F.Top or F.Front)
end
local function stand(x,z,turn,variant)
	frame = origin*CFrame.new(x,0,z)*CFrame.Angles(0,turn,0)
	local m = model(shop,"文具の平台"..variant)
	part(m,"箱台",0,1.45,0,13,2.9,4.7,walnut,nil,true)
	part(m,"天板",0,3,0,13.5,.2,5,oak,nil,true)
	for j=-1,1 do
		part(m,"引出し",j*4.24,1.62,-2.38,4.09,2.32,.13,oak)
		part(m,"引手",j*4.24,2,-2.51,1,.16,.2,brass,M.Metal)
	end
	for row=0,2 do
		local y,z0 = 3.1+row*.82,row*1.47-1.5
		if row>0 then part(m,"段",0,(y+3.1)/2,z0,13,y-3.1,1.47,oak) end
		part(m,"こぼれ止め",0,y+.11,z0-.71,13,.22,.09,brass,M.Metal)
		for j=1,9 do
			local px = (j-5)*1.42
			local tile = (j+row*5+variant*3)%16
			if row==0 then
				for n=0,rng:NextInteger(0,2) do pack(m,px,y+n*.24,z0,1.27,1.22,tile,true) end
			else
				pack(m,px,y,z0-.24,1.35,rng:NextNumber(1.26,1.96),tile)
			end
		end
	end
	frame = origin
end
for i,x in {-31,-14,14,31} do
	stand(x,26,0,i)
	stand(x,37,math.pi,i+4)
end
-- 旧看板をレジ奥の壁へ。吊り灯の間に収め、下から板の厚みが見えるようにする。
local plaque = model(shop,"吉田商店の旧木札")
local board = part(plaque,"一枚板",9,19.6,49.12,17.4,5.8,1.32,C(134,78,36),M.Wood)
image(board,"woodSign")
for _,x in {3.3,14.7} do
	part(plaque,"背面の桟",x,19.53,49.89,.65,5.66,.22,walnut,M.Wood)
	part(plaque,"受け金具",x,16.63,49.18,.49,.14,1.62,C(79,59,39),M.Metal)
	part(plaque,"爪",x,16.78,48.4,.49,.44,.12,C(79,59,39),M.Metal)
	disc(plaque,"鋲",x,16.85,48.32,.07,.13,brass,M.Metal)
end

local counter = model(shop,"レジとばら売り鉛筆")
part(counter,"カウンター",0,1.8,39,12,3.6,4,walnut,nil,true)
part(counter,"化粧板",0,1.9,36.95,11.5,3.1,.14,blue)
part(counter,"天板",0,3.7,39,12.4,.2,4.3,oak)
image(part(counter,"広告",0,2,36.84,7,2.2,.1,paper),"sign")
part(counter,"金銭登録機",3.5,4.27,39,3.4,.94,2.5,paper,M.Metal)
part(counter,"表示窓",3.5,5.05,39.74,3.2,.8,.9,blue,M.Metal)
part(counter,"黒ガラス",3.5,5.1,39.25,2.66,.45,.1,walnut,M.SmoothPlastic)
for j=1,6 do
	for k=1,3 do
		part(counter,"キー",1.9+j*.45,4.82,37.69+k*.39,.33,.17,.29,j==6 and rust or walnut,M.SmoothPlastic)
	end
end
for j=1,5 do
	local x = j*1.29-6.5
	disc(counter,"鉛筆立て",x,4.35,38.5,1.1,1.15,colors[j],M.Metal,true)
	for k=1,12 do
		local angle = k*2.4
		local dx,dz = math.cos(angle),math.sin(angle)
		local h = rng:NextNumber(1.2,2)
		part(counter,"色鉛筆",x+dx*.43,4.78+h/2,38.5+dz*.43,.13,h,.13,colors[(j+k)%7+1],M.Wood,false,CFrame.Angles(dz*.15,0,-dx*.15))
	end
end

for _,x in {-36,-18,0,18,36} do
	for _,z in {25,41} do
		local y = z==25 and 11.5 or 14.6
		part(facade,"吊り線",x,(24.95+y)/2,z,.085,24.95-y,.085,walnut)
		disc(facade,"ソケット",x,y,z,.7,.8,brass,M.Metal,true)
		disc(facade,"琺瑯の笠",x,y-.4,z,.34,2.3,blue,M.Metal,true)
		disc(facade,"笠の縁",x,y-.61,z,.13,3.1,blue,M.Metal,true)
		local bulb = part(lights,"白熱球",x,y-1,z,.93,.93,.93,C(255,230,184),M.Neon)
		bulb.Shape = Enum.PartType.Ball
		lamp(bulb,1.16,19)
	end
end

local parts, decals = 0,0
for _,m in {shop,closed} do
	local old = unit:FindFirstChild(m.Name)
	assert(not old or old:GetAttribute("StationeryBuild"),m.Name)
	m:SetAttribute("StationeryBuild",true)
	for _,p in m:GetDescendants() do
		if p:IsA("Decal") then decals+=1 end
		if not p:IsA("BasePart") then continue end
		parts+=1
		local cf = origin:ToObjectSpace(p.ExtentsCFrame)
		for _,x in {-1,1} do
			for _,y in {-1,1} do
				for _,z in {-1,1} do
					local v = cf * (p.Size*Vector3.new(x,y,z)*.5)
					assert(math.abs(v.X)<=54 and math.abs(v.Z)<=54 and v.Y>=-.001 and v.Y<=25,p.Name.." "..tostring(v))
				end
			end
		end
	end
end
unit.Name = name
for _,m in {shop,closed} do
	local old = unit:FindFirstChild(m.Name)
	if old then old:Destroy() end
	m.Parent = unit
end
return {parts=parts,decals=decals,unit=unit:GetFullName()}
