-- Server-only. The homestead owns the animals together. Leads and fishing
-- lines are temporary, friendship and the last safe resting place survive.
-- Preserves V0.3 Life.save() / Life.validate() / Life.restore() and Fishing attribute states.
local Players = game:GetService("Players")
local Storage = game:GetService("ServerStorage")
local Locale = require(game.ReplicatedStorage:WaitForChild("Locale"))
local Life = {}
local api
local animals, lines, lastAction = {}, {}, {}
local up = Vector3.yAxis
local flat = Vector3.new(1, 0, 1)

local function rootFor(p)
	if not p or p.Parent ~= Players or not api.ready(p) then return end
	local c = p.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if h and h.Health > 0 then return c:FindFirstChild("HumanoidRootPart") end
end

local function include(list)
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Include
	ray.FilterDescendantsInstances = list
	return ray
end

-- Recognize both the V0.2 terrain lake and the handmade lily pond.
local surfaces = {workspace.Terrain, workspace.Baseplate}
for _,area in {workspace["Lily Pond"], workspace["Minnow Landing"], workspace["Honey Bridge"]} do
	for _,part in area:GetDescendants() do
		if part:IsA("BasePart") and (part.Name == "Pool" or part.Name == "Shallows"
			or part.Name == "Jetty" or part.Name == "Board") then
			table.insert(surfaces, part)
		end
	end
end
local groundRay = include(surfaces)
local function groundAt(pos)
	return workspace:Raycast(pos * flat + up * 70, -up * 120, groundRay)
end
local function isWater(hit)
	return hit and (hit.Material == Enum.Material.Water or hit.Instance.Name == "Pool"
		or hit.Instance.Name == "Shallows")
end

local function caption(part, height)
	local sign = Instance.new("BillboardGui")
	sign.Size = UDim2.fromOffset(210, 44)
	sign.StudsOffset = up * height
	sign.AlwaysOnTop = true
	sign.MaxDistance = 65
	sign.Parent = part
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Size = UDim2.fromScale(1, 1)
	text.Font = Enum.Font.BuilderSansBold
	text.TextSize = 20
	text.TextColor3 = Color3.fromHex("fff0c2")
	text.TextStrokeColor3 = Color3.fromHex("2c1f1a")
	text.TextStrokeTransparency = .2
	text.Text = ""
	text.Parent = sign
	return text
end

-- One line per player. Only the server advances to Bite, and the first
-- successful reel consumes it before any animation yields.
function Life.cancel(p)
	local line = lines[p]
	if not line then return end
	lines[p] = nil
	line.bob:Destroy()
	if line.fish then line.fish:Destroy() end
	if line.temporaryTip then line.tip:Destroy() end
	p:SetAttribute("Fishing", nil)
end

local function valid(p, line)
	if lines[p] ~= line then return false end
	local root = rootFor(p)
	if not root or root ~= line.root or p:GetAttribute("Equipped") ~= "Rod"
		or (root.Position - line.origin).Magnitude > 14
		or not line.tip:IsDescendantOf(p.Character) then
		Life.cancel(p)
		return false
	end
	return true
end

local function makeFloat(root, pos)
	local tool = root.Parent:FindFirstChild("HandTool")
	local tip = tool and tool:FindFirstChild("Tip", true)
	local temporary = not (tip and tip:IsA("Attachment"))
	if temporary then
		tip = Instance.new("Attachment")
		tip.Position = Vector3.new(1.3, 2, -1.5)
		tip.Parent = root
	end
	local bob = Instance.new("Part")
	bob.Name = "Float"
	bob.Anchored = true
	bob.CanCollide, bob.CanTouch, bob.CanQuery = false, false, false
	bob.Shape = Enum.PartType.Ball
	bob.Material = Enum.Material.Neon
	bob.Size = Vector3.one * .74
	bob.Color = Color3.fromHex("ff6e48")
	bob.Position = tip.WorldPosition
	-- Small white cap ring makes the bobber read unmistakably on water
	local cap = Instance.new("Part")
	cap.Name = "Cap"
	cap.Anchored = true
	cap.CanCollide, cap.CanTouch, cap.CanQuery = false, false, false
	cap.Shape = Enum.PartType.Ball
	cap.Material = Enum.Material.SmoothPlastic
	cap.Size = Vector3.one * .38
	cap.Color = Color3.fromHex("fff7e3")
	cap.Position = bob.Position + up * .32
	cap.Parent = bob
	local beam = Instance.new("Beam")
	beam.Attachment0 = tip
	beam.Attachment1 = Instance.new("Attachment", bob)
	beam.Width0, beam.Width1 = .042, .048
	beam.CurveSize0, beam.CurveSize1 = -1.1, .75
	beam.FaceCamera = true
	beam.Color = ColorSequence.new(Color3.fromHex("fff4cf"))
	beam.Parent = bob
	bob.Parent = workspace.Fishing
	return {root=root, origin=root.Position, tip=tip, temporaryTip=temporary,
		bob=bob, cap=cap, beam=beam, pos=pos, text=caption(bob, 2.1)}
end

local function placeBob(line, pos)
	line.bob.Position = pos
	if line.cap then line.cap.Position = pos + up * .32 end
end

local function watchLine(p, line)
	local start = line.tip.WorldPosition
	for i = 1, 16 do
		if not valid(p, line) then return end
		local t = i / 16
		placeBob(line, start:Lerp(line.pos, t) + up * (4.2 * math.sin(t * math.pi)))
		task.wait(.024)
	end
	if not valid(p, line) then return end
	-- Splashdown ripples & droplets
	if api.ripple then api.ripple(line.pos, Color3.fromHex("c9f8ff"), 4.2, .55) end
	if api.burst then api.burst(line.pos + up * .15, Color3.fromHex("b8f4ff"), "splash", 6) end
	if api.playAt and api.SFX then api.playAt(line.pos, api.SFX.builtinWater, 1.2, .35, 1.0) end
	p:SetAttribute("Fishing", "Waiting")
	local bite = os.clock() + 1.6 + math.random() * 1.6
	local nextRipple = os.clock() + .85
	while valid(p, line) and not line.reeling do
		local now = os.clock()
		local t = now - bite
		if t >= 10 then
			Life.cancel(p)
			api.tell(p, Locale.t("msg_fish_slipped"))
			return
		elseif t >= 0 and not line.deadline then
			line.deadline = bite + 10
			line.bob.Color = Color3.fromHex("ffe266")
			line.bob.Size = Vector3.one * .92
			line.beam.CurveSize0, line.beam.CurveSize1 = 0, 0
			line.text.Text = Locale.t("bobber_bite")
			p:SetAttribute("Fishing", "Bite")
			if api.burst then api.burst(line.pos + up * .25, Color3.fromHex("ffe985"), "splash", 10) end
			if api.ripple then api.ripple(line.pos, Color3.fromHex("ffe67d"), 5.6, .62) end
			if api.playAt and api.SFX then api.playAt(line.pos, api.SFX.waterSplash, 1.15, .48, 1.4) end
			api.tell(p, Locale.t("msg_fish_bite"), {kind="bite"})
		end
		if now >= nextRipple then
			if t < 0 then
				nextRipple = now + 1.15
				if api.ripple then api.ripple(line.pos, Color3.fromHex("d8fbff"), 2.6, .65) end
			else
				nextRipple = now + .48
				if api.ripple then api.ripple(line.pos, Color3.fromHex("ffe885"), 4.8, .48) end
			end
		end
		local bobbing = if t < 0 then .14 + math.sin(t * 4.5) * .09 else .05 + math.sin(t * 14) * .48
		placeBob(line, line.pos + up * bobbing)
		task.wait(.05)
	end
end

local catches = {{"sun_carp","ff9444"}, {"silver_trout","9bd3d2"}, {"rose_minnow","ff8198"}}
local function reel(p, line)
	line.reeling = true
	line.beam.CurveSize0, line.beam.CurveSize1 = 0, 0
	p:SetAttribute("Fishing", "Reeling")
	api.hit(p, line.pos, Color3.fromHex("a3f9ff"), "splash")
	if api.ripple then api.ripple(line.pos, Color3.fromHex("b8f8ff"), 5.2, .52) end
	line.text.Text = ""
	local catch = catches[math.random(#catches)]
	local fish = Storage.Fish:Clone()
	line.fish = fish
	fish:ScaleTo(fish:GetScale() * 1.32 / fish:GetExtentsSize().Y)
	fish:FindFirstChildWhichIsA("MeshPart", true).Color = Color3.fromHex(catch[2])
	local center = fish:GetBoundingBox()
	local offset = center:ToObjectSpace(fish:GetPivot())
	fish.Parent = workspace.Fishing
	for i = 1, 20 do
		if not valid(p, line) then return end
		local t = i / 20
		local finish = line.root.Position + up * 1.2
		local pos = line.pos:Lerp(finish, t) + up * (4.4 * math.sin(math.pi * t))
		placeBob(line, pos)
		fish:PivotTo(CFrame.lookAt(pos, finish + up * 2) * CFrame.Angles(0, math.pi/2, math.sin(t * 10) * .35) * offset)
		task.wait(.032)
	end
	if not valid(p, line) then return end
	local finishPos = line.root.Position + up * 1.4
	Life.cancel(p)
	if api.give(p, "Fish", 1) == false then
		api.tell(p, Locale.t("msg_fish_full"))
	else
		if api.burst then api.burst(finishPos, Color3.fromHex("ffe885"), "sparkle", 10) end
		api.tell(p, Locale.t("msg_fish_caught", Locale.name(catch[1])), {
			kind="catch", gain="+1 "..Locale.name("Fish")
		})
	end
end

function Life.cast(p, point)
	local root = rootFor(p)
	if not root or p:GetAttribute("Equipped") ~= "Rod" then return end
	local line = lines[p]
	if line then
		if not valid(p, line) or line.reeling then return end
		if line.deadline and os.clock() < line.deadline then
			task.spawn(reel, p, line)
		else
			api.tell(p, Locale.t("msg_fish_wait"))
		end
		return
	end
	if typeof(point) ~= "Vector3" or not (point.Magnitude < 250) then return end
	local hit = groundAt(point)
	if not isWater(hit) or math.abs(point.Y - hit.Position.Y) > 2.2 then
		api.tell(p, Locale.t("msg_fish_water"))
		return
	end
	local target = hit.Position
	if not ((root.Position - target).Magnitude <= 50) then
		api.tell(p, Locale.t("msg_fish_closer"))
		return
	end
	local arc = include({workspace.Terrain, workspace["Rose Cottage"], workspace:FindFirstChild("Homestead")})
	arc.RespectCanCollide = true
	local from = root.Position + up * 2
	local mid = from:Lerp(target, .5) + up * 4
	if workspace:Raycast(from, mid - from, arc) or workspace:Raycast(mid, target + up * .4 - mid, arc) then
		api.tell(p, Locale.t("msg_fish_clear"))
		return
	end
	line = makeFloat(root, target)
	lines[p] = line
	p:SetAttribute("Fishing", "Casting")
	api.hit(p, target, Color3.fromHex("a3f9ff"), "splash")
	api.tell(p, Locale.t("msg_fish_cast"), {kind="cast"})
	task.spawn(watchLine, p, line)
end

-- Ground sampling ignores roofs. A separate forward ray checks solid leaves of doors and gates.
local function land(pos)
	local hit = groundAt(pos)
	if not hit or isWater(hit) then return end
	local village = workspace:FindFirstChild("Homestead")
	if village then
		local base = workspace:Raycast(hit.Position + up * 3, -up * 3.5, include({village}))
		if base and (base.Instance.Name == "Plank" or base.Instance.Name == "Tile") then
			return base.Position
		end
	end
	return hit.Position
end

local function blocked(from, to)
	local ray = include({workspace["Rose Cottage"], workspace["Honey Bridge"], workspace:FindFirstChild("Homestead")})
	ray.RespectCanCollide = true
	for _,height in {.88, 1.52} do
		if workspace:Raycast(from + up * height, to - from, ray) then return true end
	end
	return false
end

local function freeOfWalls(pos)
	local filter=OverlapParams.new()
	filter.FilterType=Enum.RaycastFilterType.Include
	filter.FilterDescendantsInstances={workspace.Homestead}
	filter.RespectCanCollide=true
	return #workspace:GetPartBoundsInBox(CFrame.new(pos+up*1.32),Vector3.new(.96,1.25,.96),filter)==0
end

local function stepClear(a)
	if freeOfWalls(a.pos) then return end
	for distance=1,6 do
		for _,dir in {Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.zAxis} do
			local candidate=land(a.pos+dir*distance)
			if candidate and freeOfWalls(candidate) and math.abs(candidate.Y-a.pos.Y)<2 then
				a.pos=candidate
				if not a.leader then a.home=a.pos end
				a.destination=nil
				table.clear(a.trail)
				return
			end
		end
	end
end

local function sheltered(pos)
	local village = workspace:FindFirstChild("Homestead")
	if village then
		for _,piece in village:GetChildren() do
			if piece.Name == "Shelter" and (piece:GetPivot().Position - pos).Magnitude <= 8.5 then return true end
		end
	end
	return false
end

local function updatePrompts(a)
	a.model:SetAttribute("Befriended", a.friend)
	a.model:SetAttribute("Following", a.leader and a.leader.UserId or nil)
	a.prompt.ActionText = Locale.t(if a.leader then "prompt_stay" elseif a.friend then "prompt_follow" else "prompt_pet")
end

local function stay(a)
	a.home = a.pos
	a.leader = nil
	a.trail = {}
	a.destination = nil
	a.restUntil = os.clock() + 3
	updatePrompts(a)
end

local function feed(p, a)
	local food = "Wheat"
	if not api.take(p, food, 1) then
		food = "Pumpkin"
		if not api.take(p, food, 1) then
			api.tell(p, Locale.t("msg_need_food", Locale.name(a.model.Name)))
			return
		end
	end
	local item = if a.rabbit then "Flower" else "Egg"
	local amount = if sheltered(a.pos) then 2 else 1
	if not api.give(p, item, amount) then
		api.give(p, food, 1)
		api.tell(p, Locale.t("msg_bag_full_animal", Locale.name(item)))
		return
	end
	local first = not a.friend
	a.friend = true
	updatePrompts(a)
	local detail = if first then Locale.t("msg_new_friend") elseif amount == 2 then Locale.t("msg_shelter_bonus") else ""
	if api.hearts then api.hearts(a.pos, 5) end
	if api.burst then api.burst(a.pos + up * 1.1, Color3.fromHex("ffe08c"), "sparkle", 6) end
	api.tell(p, Locale.t("msg_fed_animal", Locale.name(a.model.Name), Locale.name(food), amount, Locale.name(item), detail), {
		kind="heart", gain="+"..amount.." "..Locale.name(item)
	})
	return Locale.t("react_yum")
end

local function greet(p, a)
	if not a.friend then
		if api.hearts then api.hearts(a.pos, 4) end
		api.tell(p, Locale.t("msg_pet_cuddle", Locale.name(a.model.Name)), {kind="heart"})
		return Locale.t("react_cuddle")
	end
	if not a.leader then
		a.leader = p
		a.destination = nil
		a.trail = {}
		updatePrompts(a)
		if api.hearts then api.hearts(a.pos, 3) end
		api.tell(p, Locale.t("msg_pet_follow", Locale.name(a.model.Name)), {kind="heart"})
		return Locale.t("react_follow")
	elseif a.leader == p then
		stay(a)
		if api.hearts then api.hearts(a.pos, 3) end
		api.tell(p, Locale.t("msg_pet_stay", Locale.name(a.model.Name)), {kind="heart"})
		return Locale.t("react_stay")
	else
		api.tell(p, Locale.t("msg_pet_busy", Locale.name(a.model.Name)))
	end
end

local function attach(a, isFeed)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = Locale.name(a.model.Name)
	prompt.ActionText = Locale.t(isFeed and "prompt_feed" or "prompt_pet")
	prompt.KeyboardKeyCode = if isFeed then Enum.KeyCode.F else Enum.KeyCode.Q
	prompt.GamepadKeyCode = if isFeed then Enum.KeyCode.ButtonY else Enum.KeyCode.ButtonX
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 8.5
	prompt.UIOffset = Vector2.new(0, if isFeed then -22 else -92)
	prompt.Triggered:Connect(function(p)
		local root = rootFor(p)
		local now = os.clock()
		if not root or not prompt.Enabled or now - (lastAction[p] or -1) < .4 then return end
		if not ((root.Position - a.model.Handle.Position).Magnitude <= 9.5) then return end
		lastAction[p] = now
		-- Face the interacting player warmly
		local toPlayer = (root.Position - a.pos) * flat
		if toPlayer.Magnitude > .2 then a.face = CFrame.lookAt(Vector3.zero, toPlayer) end
		local reaction = if isFeed then feed(p, a) else greet(p, a)
		if not reaction then return end
		a.text.Text = reaction
		a.reactAt = now
		a.eating = isFeed
		a.destination = nil
		a.restUntil = now + 1.8
	end)
	prompt.Parent = a.model.Handle
	return prompt
end

local function detour(a,now)
	if not a.leader or now<(a.retryAt or 0) then return end
	local root=rootFor(a.leader)
	if not root then return end
	a.retryAt=now+1.1
	local goal=land(root.Position)
	if not goal then return end
	local queue={{pos=a.pos,x=0,z=0}}
	local seen={[0]=true}
	local dirs={Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.zAxis}
	for i=1,240 do
		local cell=queue[i]
		if not cell then break end
		local gap=goal-cell.pos
		if gap.Magnitude<14 and math.abs(gap.Y)<2 and not blocked(cell.pos,goal) then
			local path={root.Position}
			while cell.prev do
				table.insert(path,1,cell.pos)
				cell=cell.prev
			end
			a.trail=path
			return
		end
		for _,dir in dirs do
			local x,z=cell.x+dir.X,cell.z+dir.Z
			local key=x*64+z
			if seen[key] or math.abs(x)>11 or math.abs(z)>11 then continue end
			local candidate=land(cell.pos+dir*1.35)
			if not candidate or not freeOfWalls(candidate) then seen[key]=true continue end
			if math.abs(candidate.Y-cell.pos.Y)<2 and not blocked(cell.pos,candidate) then
				seen[key]=true
				table.insert(queue,{pos=candidate,x=x,z=z,prev=cell})
			end
		end
	end
end

local function goalFor(a, now)
	if a.leader then
		local root = rootFor(a.leader)
		if not root or (root.Position - a.pos).Magnitude > 65 then
			stay(a)
			return
		end
		local path = a.trail
		local pos = root.Position
		if #path == 0 or ((path[#path] - pos) * flat).Magnitude > 1.1 then
			table.insert(path, pos)
		end
		while #path > 1 and ((path[1] - a.pos) * flat).Magnitude < 1.0 do table.remove(path, 1) end
		if #path > 48 then
			api.tell(a.leader, Locale.t("msg_pet_stopped", Locale.name(a.model.Name)))
			stay(a)
		elseif ((pos - a.pos) * flat).Magnitude > 4.2 or #path > 1 then
			return path[1]
		end
		return
	end
	if now < a.restUntil then return end
	for _,p in Players:GetPlayers() do
		local root = rootFor(p)
		if root and (root.Position - a.pos).Magnitude < 8.5 then
			a.destination = nil
			a.restUntil = now + 1
			return
		end
	end
	if not a.destination then
		a.destination = a.home + Vector3.new(math.random(-3, 3), 0, math.random(-3, 3))
	end
	return a.destination
end

local function tryStep(a, dir, distance)
	local candidate = land(a.pos + dir * distance)
	if candidate and math.abs(candidate.Y - a.pos.Y) < 2 and not blocked(a.pos, candidate) then
		return candidate
	end
	return nil
end

local function advance(a, now, dt)
	if now>(a.clearAt or 0) then
		a.clearAt=now+1
		stepClear(a)
	end
	local goal = goalFor(a, now)
	local reaction = now - a.reactAt
	if reaction > 1.8 then a.text.Text = "" end
	local pose = CFrame.identity
	if reaction < .72 then
		local pulse = math.abs(math.sin(reaction / .72 * math.pi * 2))
		pose = if a.eating then CFrame.Angles(-.36 * pulse, 0, 0) * CFrame.new(0, .14 * pulse, 0)
			else CFrame.new(0, .52 * pulse, 0) * CFrame.Angles(0, 0, math.sin(reaction * 16) * .12)
	elseif goal then
		local delta = (goal - a.pos) * flat
		if delta.Magnitude > .15 then
			local distance = math.min(delta.Magnitude, dt * (if a.leader then 17.5 else 2.3))
			local dir = delta.Unit
			local nextPos = tryStep(a, dir, distance)
			-- Gentle corner slide reduces snagging on posts and fence corners
			if not nextPos and a.leader then
				local left = Vector3.new(-dir.Z, 0, dir.X)
				nextPos = tryStep(a, (dir + left * .75).Unit, distance * .85)
					or tryStep(a, (dir - left * .75).Unit, distance * .85)
			end
			if nextPos then
				local stepDir = (nextPos - a.pos) * flat
				a.pos = nextPos
				if stepDir.Magnitude > .02 then
					a.face = a.face:Lerp(CFrame.lookAt(Vector3.zero, stepDir), math.min(1, dt * 11))
				end
				local hop = math.abs(math.sin(now * (if a.leader then 9.5 else 5.2)))
				pose = CFrame.new(0, hop * (if a.rabbit then .40 else .12), 0) * CFrame.Angles(0, 0, hop * .08)
			else
				a.destination = nil
				a.restUntil = now + 2.5
				detour(a,now)
			end
		else
			a.destination = nil
			a.restUntil = now + math.random(2, 5)
		end
	else
		if now > a.nextCheck then
			a.nextCheck = now + 1
			a.pos = land(a.pos) or a.pos
		end
		if a.idle and a.pos == a.lastPos then return end
	end
	a.idle = not goal and reaction >= .72
	a.lastPos = a.pos
	a.model:PivotTo(CFrame.new(a.pos) * a.face * pose)
end

function Life.start(services)
	assert(not api, "Life already started")
	api = services
	for _,model in workspace.Friends:GetChildren() do
		local initial = model:GetPivot()
		local a = {
			model=model, rabbit=model:GetAttribute("Rabbit"), friend=false, trail={},
			pos=initial.Position, home=initial.Position, face=initial.Rotation,
			text=caption(model.Handle, 5.0), reactAt=-10, restUntil=os.clock()+3, nextCheck=0,
		}
		animals[model.Name] = a
		a.prompt = attach(a, false)
		attach(a, true)
		updatePrompts(a)
		task.spawn(function()
			while model.Parent do
				local dt = task.wait(.04)
				advance(a, os.clock(), math.min(dt, .10))
			end
		end)
	end
	Players.PlayerRemoving:Connect(function(p)
		Life.cancel(p)
		lastAction[p] = nil
		for _,a in animals do
			if a.leader == p then stay(a) end
		end
	end)
end

function Life.save()
	local data = {}
	for name,a in animals do
		local pos = if a.leader then a.pos else a.home
		data[name] = {x=pos.X, z=pos.Z, friend=a.friend}
	end
	return data
end

function Life.validate(data)
	if type(data) ~= "table" then return false end
	for key in data do if not animals[key] then return false end end
	for name in animals do
		local entry = data[name]
		if type(entry) ~= "table" or type(entry.friend) ~= "boolean" then return false end
		for field in entry do
			if field ~= "x" and field ~= "z" and field ~= "friend" then return false end
		end
		for _,field in {"x", "z"} do
			local value = entry[field]
			if type(value) ~= "number" or not (math.abs(value) <= 150) then return false end
		end
		if not land(Vector3.new(entry.x, 0, entry.z)) then return false end
	end
	return true
end

function Life.restore(data)
	if not Life.validate(data) then return false end
	for name,a in animals do
		local entry = data[name]
		a.pos = land(Vector3.new(entry.x, 0, entry.z))
		a.friend = entry.friend
		a.reactAt = -10
		a.text.Text = ""
		stay(a)
		a.model:PivotTo(CFrame.new(a.pos) * a.face)
	end
	return true
end

return Life
