-- Cosmetic equipment only. The homestead server decides which actions succeed.
-- The same silhouettes double as hotbar models. Local +Y runs up the shaft,
-- -Z faces the work, and the handle origin is the center of the right palm.
local Tools = {}
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local V, C, X = Vector3.new, CFrame.new, Vector3.xAxis
local function tilt(degrees)
	return CFrame.Angles(math.rad(degrees), 0, 0)
end
local oak, grip, brass = "b87541", "683e32", "ffbd57"
local iron, steel, edge = "354357", "7397aa", "dbf9f2"
local jade, cream, red = "24988c", "ffe8b5", "e06242"
local metal = Enum.Material.Metal
local specs = {
	-- Handle length, resting angle, sound file from Roblox's built-in library, speed
	Axe = {1.92, -25, "action_jump_land.mp3", .78},
	Pick = {1.86, -22, "action_jump_land.mp3", 1.46},
	Hammer = {1.42, -25, "action_jump_land.mp3", 1.08},
	Sickle = {.83, -34, "action_jump.mp3", 1.45},
	Can = {0, -3, "impact_water.mp3", 1.6},
	Rod = {3.65, -47, "impact_water.mp3", 1.13},
}

local function modelFor(id)
	local model = Instance.new("Model")
	model.Name = id
	local function part(size, cf, hex, material, shape)
		local p = Instance.new("Part")
		p.Name = "Detail"
		p.Anchored = true
		p.CanTouch, p.CanCollide, p.CanQuery = false, false, false
		p.Massless = true
		p.CastShadow = false
		p.Shape = shape or Enum.PartType.Block
		p.Size = size
		p.CFrame = cf
		p.Color = Color3.fromHex(hex)
		p.Material = material or Enum.Material.SmoothPlastic
		p.Parent = model
		return p
	end
	local function bar(a, b, diameter, hex, material)
		local axis = (b - a).Unit
		local up = if math.abs(axis.X) > .98 then Vector3.yAxis else X
		local cf = CFrame.fromMatrix((a + b) / 2, axis, up)
		return part(V((b-a).Magnitude, diameter, diameter), cf, hex, material, Enum.PartType.Cylinder)
	end
	local function shaft(y1, y2, diameter, hex, material)
		return bar(V(0,y1,0), V(0,y2,0), diameter, hex, material)
	end
	local function rivet(y,z,width,diameter,hex)
		bar(V(-width/2,y,z), V(width/2,y,z), diameter, hex, metal)
	end
	local function blade(a,b,width,thickness,hex)
		part(V(thickness,width,(b-a).Magnitude+.032), CFrame.lookAt((a+b)/2,b), hex, metal)
	end
	local handle = part(V(.1,.1,.1), C(), oak)
	handle.Name = "Handle"
	handle.Transparency = 1
	model.PrimaryPart = handle
	local height = specs[id][1]
	if id ~= "Can" then
		shaft(-.55, if id=="Rod" then .82 else height, .17, oak, Enum.Material.Wood)
		shaft(-.49,.32,.205,grip)
		for _, y in {-.54,-.37,.26,.36} do shaft(y,y+.055,.224,brass,metal) end
		shaft(.415,.61,.185,jade)
	end
	local tip = V(0,height,0)
	if id == "Axe" then
		part(V(.34,.45,.58),C(0,1.68,.015),iron,metal)
		-- A flared bit with a contrasting polished bevel.
		part(V(.24,.49,.46),C(0,1.66,-.37)*tilt(-7),steel,metal)
		part(V(.185,.68,.32),C(0,1.59,-.66)*tilt(-9),steel,metal)
		part(V(.14,.81,.15),C(0,1.57,-.865)*tilt(-9),edge,metal)
		rivet(1.68,0,.365,.215,brass)
		shaft(1.31,1.46,.235,red)
		tip = V(0,1.57,-.92)
	elseif id == "Pick" then
		for _, side in {-1,1} do
			local a,b,c,d=V(0,1.71,0),V(0,1.64,.59*side),V(0,1.45,.99*side),V(0,1.23,1.23*side)
			blade(a,b,.27,.245,iron)
			blade(b,c,.18,.185,steel)
			blade(c,d,.1,.105,edge)
		end
		part(V(.35,.42,.41),C(0,1.72,0),steel,metal)
		rivet(1.72,0,.38,.2,brass)
		shaft(1.32,1.52,.23,jade)
		tip = V(0,1.23,-1.23)
	elseif id == "Hammer" then
		part(V(.49,.52,1.04),C(0,1.23,0),iron,metal)
		for _,z in {-.52,.52} do
			part(V(.555,.58,.18),C(0,1.23,z),brass,metal)
		end
		part(V(.515,.54,.29),C(0,1.23,0),red)
		rivet(1.23,0,.54,.16,cream)
		tip = V(0,1.23,-.61)
	elseif id == "Sickle" then
		shaft(.62,.88,.235,brass,metal)
		local last = V(0,.8,0)
		for i=1,10 do
			local angle = math.rad(207)*i/10
			local nextPoint = V(0,.8+.69*math.sin(angle),.58*(math.cos(angle)-1))
			local width = .09+.16*math.sin(i*math.pi/10)
			blade(last,nextPoint,width,.095,steel)
			local inset = (V(0,.8,-.58)-(last+nextPoint)/2).Unit * (width*.42)
			blade(last+inset,nextPoint+inset,.066,.1,edge)
			last = nextPoint
		end
		tip = last
	elseif id == "Rod" then
		shaft(.8,2.04,.118,oak)
		shaft(2.04,3.05,.092,jade)
		shaft(3.05,height,.067,oak)
		for _,y in {.79,2,3.02,3.58} do shaft(y,y+.082,.152,brass,metal) end
		rivet(.62,.162,.27,.43,iron)
		rivet(.62,.162,.33,.331,brass)
		rivet(.62,.162,.36,.19,jade)
		rivet(.72,.18,.455,.065,red)
		bar(V(0,.79,.24),V(0,height,.09),.028,cream)
	else
		-- Enamel pail with a wooden bail, rose and side handle.
		shaft(-1.21,-.42,1.08,jade)
		shaft(-1.225,-1.15,1.13,brass,metal)
		shaft(-.5,-.41,1.13,cream)
		shaft(-.42,-.402,.88,iron)
		bar(V(0,0,-.32),V(0,0,.32),.135,oak)
		for _,side in {-1,1} do bar(V(0,0,.32*side),V(0,-.46,.43*side),.085,brass,metal) end
		bar(V(0,-.6,.5),V(0,-.6,.86),.088,cream)
		bar(V(0,-.6,.86),V(0,-1.03,.8),.088,cream)
		bar(V(0,-1.03,.8),V(0,-1.03,.49),.088,cream)
		bar(V(0,-1,-.41),V(0,-.27,-1.37),.17,jade)
		tip = V(0,-.2,-1.46)
		bar(V(0,-.31,-1.32),tip,.38,brass,metal)
		rivet(-.81,0,1.1,.32,cream)
		rivet(-.81,0,1.12,.18,red)
	end
	local anchor = Instance.new("Attachment")
	anchor.Name = "Tip"
	anchor.Position = tip
	anchor.Parent = handle
	return model
end

local prototypes = {}
for id in specs do prototypes[id] = modelFor(id) end

function Tools.icons()
	local folder = Instance.new("Folder")
	folder.Name = "ToolIcons"
	for _, model in prototypes do model:Clone().Parent = folder end
	return folder
end

local function addFeedback(handle, id)
	local spec = specs[id]
	local audio = Instance.new("AudioPlayer")
	audio.Name = "Impact"
	audio.Asset = "rbxasset://sounds/"..spec[3]
	audio.PlaybackSpeed = spec[4]
	audio.Volume = if id == "Rod" or id == "Can" then .17 else .48
	audio.Parent = handle
	local speaker = Instance.new("AudioEmitter")
	speaker:SetDistanceAttenuation({[0]=1,[13]=1,[38]=0})
	speaker.Parent = handle
	local wire = Instance.new("Wire")
	wire.SourceInstance = audio
	wire.TargetInstance = speaker
	wire.Parent = speaker
	if id == "Rod" or id == "Can" then return end
	local inner = Instance.new("Attachment")
	inner.Position = handle.Tip.Position * .68
	inner.Parent = handle
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = handle.Tip, inner
	trail.Color = ColorSequence.new(Color3.fromHex(cream))
	trail.Transparency = NumberSequence.new(.5,1)
	trail.Lifetime = .13
	trail.Enabled = false
	trail.Parent = handle
end

local rest = C(1.34,-.1,-1.17) * tilt(62)

function Tools.equip(player, id)
	local char = player.Character
	if not char then return end
	local old = char:FindFirstChild("HandTool")
	if old and old:GetAttribute("Kind") == id then return old end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
	if old then old:Destroy() end
	local control = hum and hum:FindFirstChild("HoldTool")
	if control then control:Destroy() end
	if root then
		for _,name in {"PalmPose","ElbowPole"} do
			local a = root:FindFirstChild(name)
			if a then a:Destroy() end
		end
	end
	if not prototypes[id] or not hum or not root or not hand or hum.Health <= 0 then return end

	local model = prototypes[id]:Clone()
	model.Name = "HandTool"
	model:SetAttribute("Kind",id)
	local handle = model.Handle
	local upper = char:FindFirstChild("RightUpperArm")
	-- R15 uses native IK so the tool stays in the palm while the avatar
	-- walks. R6 simply rotates the equipment weld, never avatar joints.
	local gripCF = if upper then tilt(specs[id][2]-62) else C(0,-.94,0)*tilt(specs[id][2])
	model:PivotTo(hand.CFrame*gripCF)
	for _, part in model:GetChildren() do
		if part ~= handle then
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1 = handle, part
			weld.Parent = part
		end
		part.Anchored = false
	end
	local gripWeld = Instance.new("Weld")
	gripWeld.Name = "Palm"
	gripWeld.C0 = gripCF
	gripWeld.Part0, gripWeld.Part1 = hand,handle
	gripWeld.Parent = handle
	addFeedback(handle,id)
	model.Parent = char
	if upper then
		local pose = Instance.new("Attachment")
		pose.Name = "PalmPose"
		pose.CFrame = rest
		pose.Parent = root
		local pole = Instance.new("Attachment")
		pole.Name = "ElbowPole"
		pole.Position = V(2.45,-.82,1)
		pole.Parent = root
		local ik = Instance.new("IKControl")
		ik.Name = "HoldTool"
		ik.Type = Enum.IKControlType.Transform
		ik.ChainRoot, ik.EndEffector = upper, hand
		ik.Target, ik.Pole = pose, pole
		ik.SmoothTime = .035
		ik.Parent = hum
	end
	return model
end

local function ease(object, seconds, goals)
	TweenService:Create(object, TweenInfo.new(seconds,Enum.EasingStyle.Quad), goals):Play()
end

local function chips(point, color, wet)
	for i=1,6 do
		local a = i * math.pi / 3
		local chip = Instance.new("Part")
		chip.Name = "Fleck"
		chip.Anchored = true
		chip.CanCollide, chip.CanQuery, chip.CanTouch = false, false, false
		chip.Size = if wet then V(.12,.22,.12) else V(.12,.12,.31)
		if wet then chip.Shape = Enum.PartType.Ball end
		chip.Color = color:Lerp(Color3.new(1,1,1),.12*(i%3))
		chip.CFrame = C(point)*CFrame.Angles(0,a,0)
		chip.Parent = workspace
		local endCF = chip.CFrame*C(0,.6+.38*(i%3),1.2)*tilt(i*70)
		ease(chip,.34,{CFrame=endCF,Transparency=1})
		Debris:AddItem(chip,.4)
	end
end

function Tools.hit(player, point, color)
	local char = player.Character
	local tool = char and char:FindFirstChild("HandTool")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not tool or not root then return end
	local id = tool:GetAttribute("Kind")
	local rod, can = id == "Rod", id == "Can"
	local reeling = rod and player:GetAttribute("Fishing") == "Reeling"
	local handle = tool.Handle
	local trail = handle:FindFirstChildOfClass("Trail")
	local pose = root:FindFirstChild("PalmPose")
	local token = (tool:GetAttribute("Swing") or 0)+1
	tool:SetAttribute("Swing",token)
	local function active()
		return tool.Parent == char and tool:GetAttribute("Swing") == token
	end
	local function move(seconds, cf, angle)
		if pose then
			ease(pose, seconds, {CFrame=cf*tilt(62+angle)})
		else
			ease(handle.Palm,seconds,{C0=C(0,-.94,0)*tilt(specs[id][2]+angle)})
		end
	end
	move(.085,C(1.45,.75,-1.04),if can or reeling then 6 else 44)
	task.delay(.085,function()
		if not active() then return end
		if trail then trail.Enabled = true end
		if reeling then
			move(.15,C(1.1,.55,-1.05),55)
		elseif id == "Sickle" then
			move(.14,C(.59,-.38,-1.24),-37)
		else
			move(.13,C(1.26,-.29,-1.53),if can then -35 elseif rod then -25 else -60)
		end
	end)
	task.delay(.2,function()
		if not active() then return end
		if trail then trail.Enabled = false end
		handle.Impact:Play()
		if typeof(point) == "Vector3" then chips(point,color or Color3.fromHex(cream),rod or can) end
	end)
	task.delay(if can or reeling then .46 else .24,function()
		if active() then move(.18,C(rest.Position),0) end
	end)
end

return Tools
