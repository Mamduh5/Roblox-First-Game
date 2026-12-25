-- Cosmetic equipment, audio feedback and shared tactile world effects.
-- The homestead server decides which actions succeed.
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

-- Official free ProSoundEffects + Roblox built-in sounds
Tools.SFX = {
	woodChop = "rbxassetid://9120893061",
	woodDrop = "rbxassetid://9120842734",
	rockHit = "rbxassetid://9118622414",
	waterSplash = "rbxassetid://9117940486",
	woodLatch = "rbxassetid://9120844977",
	builtinJump = "rbxasset://sounds/action_jump.mp3",
	builtinLand = "rbxasset://sounds/action_jump_land.mp3",
	builtinWater = "rbxasset://sounds/impact_water.mp3",
}

local specs = {
	-- Handle length, resting angle, audio asset, playback speed, volume
	Axe = {1.92, -25, Tools.SFX.woodChop, .88, .58},
	Pick = {1.86, -22, Tools.SFX.rockHit, 1.08, .55},
	Hammer = {1.42, -25, Tools.SFX.woodChop, 1.18, .48},
	Sickle = {.83, -34, Tools.SFX.builtinJump, 1.62, .34},
	Can = {0, -3, Tools.SFX.builtinWater, 1.48, .32},
	Rod = {3.65, -47, Tools.SFX.builtinWater, 1.15, .30},
}

local function fxFolder()
	local f = workspace:FindFirstChild("Effects")
	if not f then
		f = Instance.new("Folder")
		f.Name = "Effects"
		f.Parent = workspace
	end
	return f
end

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

local function wireAudio(parent, asset, speed, volume, range)
	local audio = Instance.new("AudioPlayer")
	audio.Name = "Impact"
	audio.Asset = asset
	audio.PlaybackSpeed = speed or 1
	audio.Volume = volume or .45
	audio.Parent = parent
	local speaker = Instance.new("AudioEmitter")
	speaker:SetDistanceAttenuation({[0]=1, [14]=1, [range or 42]=0})
	speaker.Parent = parent
	local wire = Instance.new("Wire")
	wire.SourceInstance = audio
	wire.TargetInstance = speaker
	wire.Parent = speaker
	return audio
end

local function addFeedback(handle, id)
	local spec = specs[id]
	wireAudio(handle, spec[3], spec[4], spec[5], 40)
	if id == "Rod" or id == "Can" then return end
	local inner = Instance.new("Attachment")
	inner.Position = handle.Tip.Position * .64
	inner.Parent = handle
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = handle.Tip, inner
	trail.Color = ColorSequence.new(Color3.fromHex(cream), Color3.fromHex(brass))
	trail.Transparency = NumberSequence.new(.32, 1)
	trail.Lifetime = .14
	trail.Enabled = false
	trail.Parent = handle
end

-- Play a one-shot 3D sound at a world position (e.g., build thud, tree fall, door latch)
function Tools.playAt(pos, asset, speed, volume, duration)
	if typeof(pos) ~= "Vector3" then return end
	local host = Instance.new("Part")
	host.Name = "SfxHost"
	host.Anchored = true
	host.CanCollide, host.CanQuery, host.CanTouch = false, false, false
	host.Transparency = 1
	host.Size = V(.2,.2,.2)
	host.Position = pos
	host.Parent = fxFolder()
	local audio = wireAudio(host, asset, speed or 1, volume or .45, 48)
	audio:Play()
	Debris:AddItem(host, duration or 2.4)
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
		ik.SmoothTime = .03
		ik.Parent = hum
	end
	return model
end

local function ease(object, seconds, goals, style, dir)
	TweenService:Create(object, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), goals):Play()
end

-- Expanding flat ring (water ripple or placement dust ring)
function Tools.ripple(point, color, maxRadius, duration)
	if typeof(point) ~= "Vector3" then return end
	local ring = Instance.new("Part")
	ring.Name = "Ripple"
	ring.Anchored = true
	ring.CanCollide, ring.CanQuery, ring.CanTouch = false, false, false
	ring.CastShadow = false
	ring.Shape = Enum.PartType.Cylinder
	ring.Material = Enum.Material.Neon
	ring.Color = color or Color3.fromHex("d8fbff")
	ring.Transparency = .35
	ring.Size = V(.06, .7, .7)
	ring.CFrame = C(point + Vector3.yAxis * .06) * CFrame.Angles(0, 0, math.pi / 2)
	ring.Parent = fxFolder()
	local r = maxRadius or 3.6
	ease(ring, duration or .52, {Size = V(.04, r, r), Transparency = 1})
	Debris:AddItem(ring, (duration or .52) + .06)
end

-- Richer burst flecks with wood/stone/water/sparkle/dust variants
function Tools.burst(point, color, kind, count)
	if typeof(point) ~= "Vector3" then return end
	local n = count or 8
	local wet = kind == "water" or kind == "splash"
	local leaf = kind == "leaf" or kind == "harvest"
	local stone = kind == "stone"
	local sparkle = kind == "sparkle" or kind == "build"
	local folder = fxFolder()
	for i = 1, n do
		local a = (i / n) * math.pi * 2 + (math.random() - .5) * .35
		local chip = Instance.new("Part")
		chip.Name = "Fleck"
		chip.Anchored = true
		chip.CanCollide, chip.CanQuery, chip.CanTouch = false, false, false
		chip.CastShadow = false
		if wet then
			chip.Shape = Enum.PartType.Ball
			chip.Size = V(.16, .22, .16)
			chip.Material = Enum.Material.Neon
			chip.Transparency = .15
		elseif leaf then
			chip.Size = V(.26, .06, .34)
			chip.Material = Enum.Material.SmoothPlastic
		elseif stone then
			chip.Size = V(.22, .20, .24) * (.75 + math.random() * .55)
			chip.Material = Enum.Material.Slate
		elseif sparkle then
			chip.Shape = Enum.PartType.Ball
			chip.Size = V(.18, .18, .18)
			chip.Material = Enum.Material.Neon
		else
			chip.Size = V(.14, .12, .36)
			chip.Material = Enum.Material.Wood
		end
		chip.Color = (color or Color3.fromHex(cream)):Lerp(Color3.new(1,1,1), .14 * (i % 3))
		chip.CFrame = C(point) * CFrame.Angles(0, a, 0)
		chip.Parent = folder
		local dist = if leaf then 1.8 + math.random() * 1.4 elseif sparkle then 1.3 + math.random() * 1.1 else 1.25 + math.random() * 1.1
		local lift = if wet then 1.1 + math.random() * .7 elseif leaf then 1.4 + math.random() * .9 else .75 + math.random() * .85
		local endCF = chip.CFrame * C(0, lift, dist) * tilt(i * 65)
		local dur = if leaf then .52 elseif sparkle then .46 else .38
		ease(chip, dur, {CFrame = endCF, Transparency = 1, Size = chip.Size * .4})
		Debris:AddItem(chip, dur + .08)
	end
	if stone then
		-- Bright metallic sparks on pickaxe strike
		for i = 1, 3 do
			local sp = Instance.new("Part")
			sp.Name = "Spark"
			sp.Anchored = true
			sp.CanCollide, sp.CanQuery, sp.CanTouch = false, false, false
			sp.Material = Enum.Material.Neon
			sp.Color = Color3.fromHex("fff09e")
			sp.Size = V(.08, .08, .28)
			sp.CFrame = C(point) * CFrame.Angles(0, math.random() * 6.28, 0)
			sp.Parent = folder
			ease(sp, .24, {CFrame = sp.CFrame * C(0, .9 + math.random() * .5, 1.4), Transparency = 1})
			Debris:AddItem(sp, .3)
		end
	elseif wet then
		Tools.ripple(point, color or Color3.fromHex("9ef3ff"), kind == "splash" and 4.4 or 2.8, .48)
	end
end

-- Floating hearts burst above friendly animals
function Tools.hearts(point, count)
	if typeof(point) ~= "Vector3" then return end
	local folder = fxFolder()
	for i = 1, (count or 4) do
		local host = Instance.new("Part")
		host.Name = "HeartFX"
		host.Anchored = true
		host.CanCollide, host.CanQuery, host.CanTouch = false, false, false
		host.Transparency = 1
		host.Size = V(.2,.2,.2)
		local ox = (math.random() - .5) * 1.8
		local oz = (math.random() - .5) * 1.8
		host.Position = point + V(ox, 1.4 + i * .22, oz)
		host.Parent = folder
		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromOffset(34, 34)
		gui.AlwaysOnTop = true
		gui.MaxDistance = 55
		gui.Parent = host
		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.Font = Enum.Font.BuilderSansBold
		lbl.TextSize = 24
		lbl.Text = "♥"
		lbl.TextColor3 = Color3.fromHex(i % 2 == 0 and "ff7a96" or "ffb3c6")
		lbl.TextStrokeTransparency = .35
		lbl.Parent = gui
		ease(host, .95, {Position = host.Position + V(ox * .4, 2.5, oz * .4)})
		ease(lbl, .95, {TextTransparency = 1, TextStrokeTransparency = 1})
		Debris:AddItem(host, 1.05)
	end
end

function Tools.hit(player, point, color, fxKind)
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
	-- Snappier anticipation & follow-through
	move(.06, C(1.46,.78,-1.02), if can or reeling then 8 else 48)
	task.delay(.06, function()
		if not active() then return end
		if trail then trail.Enabled = true end
		if reeling then
			move(.12, C(1.06,.62,-1.02), 58)
		elseif id == "Sickle" then
			move(.11, C(.52,-.36,-1.28), -40)
		else
			move(.10, C(1.24,-.32,-1.56), if can then -38 elseif rod then -28 else -64)
		end
	end)
	task.delay(.145, function()
		if not active() then return end
		if trail then trail.Enabled = false end
		local impact = handle:FindFirstChild("Impact")
		if impact then
			impact.PlaybackSpeed = specs[id][4] * (.94 + math.random() * .12)
			impact:Play()
		end
		if typeof(point) == "Vector3" then
			local kind = fxKind or (if can then "water" elseif rod then "splash" elseif id == "Pick" then "stone" elseif id == "Sickle" then "harvest" else "wood")
			Tools.burst(point, color or Color3.fromHex(cream), kind, can and 9 or 8)
		end
		-- Extra water stream droplets from watering can spout
		if can and typeof(point) == "Vector3" and handle:FindFirstChild("Tip") then
			local spout = handle.Tip.WorldPosition
			local folder = fxFolder()
			for i = 1, 6 do
				local drop = Instance.new("Part")
				drop.Name = "WaterDrop"
				drop.Anchored = true
				drop.CanCollide, drop.CanQuery, drop.CanTouch = false, false, false
				drop.Shape = Enum.PartType.Ball
				drop.Material = Enum.Material.Neon
				drop.Color = Color3.fromHex("88e5ff")
				drop.Transparency = .15
				drop.Size = V(.14, .18, .14)
				drop.Position = spout + V((math.random()-.5)*.2, 0, (math.random()-.5)*.2)
				drop.Parent = folder
				ease(drop, .28 + i * .03, {Position = point + V((math.random()-.5)*.7, .05, (math.random()-.5)*.7), Transparency = 1})
				Debris:AddItem(drop, .46)
			end
		end
	end)
	task.delay(if can or reeling then .40 else .21, function()
		if active() then move(.16, C(rest.Position), 0) end
	end)
end

return Tools
