-- Server-only. The homestead owns the animals together. Leads and fishing
-- lines are temporary, friendship and the last safe resting place survive.
local Players = game:GetService("Players")
local Storage = game:GetService("ServerStorage")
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

-- These rules recognize both the V0.2 terrain lake and the handmade lily pond.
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
	sign.Size = UDim2.fromOffset(156, 40)
	sign.StudsOffset = up * height
	sign.MaxDistance = 65
	sign.Parent = part
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Size = UDim2.fromScale(1, 1)
	text.Font = Enum.Font.GothamBold
	text.TextSize = 20
	text.TextColor3 = Color3.fromHex("ffdfac")
	text.TextStrokeTransparency = .24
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
		or (root.Position - line.origin).Magnitude > 12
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
	bob.Size = Vector3.one * .68
	bob.Color = Color3.fromHex("ff6943")
	bob.Position = tip.WorldPosition
	local beam = Instance.new("Beam")
	beam.Attachment0 = tip
	beam.Attachment1 = Instance.new("Attachment", bob)
	beam.Width0, beam.Width1 = .038, .045
	beam.FaceCamera = true
	beam.Color = ColorSequence.new(Color3.fromHex("fff1c2"))
	beam.Parent = bob
	bob.Parent = workspace.Fishing
	return {root=root, origin=root.Position, tip=tip, temporaryTip=temporary,
		bob=bob, pos=pos, text=caption(bob, 1.8)}
end

local function watchLine(p, line)
	local start = line.tip.WorldPosition
	for i = 1, 10 do
		if not valid(p, line) then return end
		local t = i / 10
		line.bob.Position = start:Lerp(line.pos, t) + up * (4 * math.sin(t * math.pi))
		task.wait(.04)
	end
	if not valid(p, line) then return end
	p:SetAttribute("Fishing", "Waiting")
	local bite = os.clock() + 2.3 + math.random() * 1.8
	while valid(p, line) and not line.reeling do
		local t = os.clock() - bite
		if t >= 9 then
			Life.cancel(p)
			api.tell(p, "It slipped away. Cast again when you like.")
			return
		elseif t >= 0 and not line.deadline then
			line.deadline = bite + 9
			line.bob.Color = Color3.fromHex("ffdf69")
			line.text.Text = "Bite!  Reel in"
			p:SetAttribute("Fishing", "Bite")
			api.tell(p, "A bite! Tap again to reel in")
		end
		local bobbing = if t < 0 then .16 + math.sin(t * 5) * .10 else .17 + math.sin(t * 11) * .42
		line.bob.Position = line.pos + up * bobbing
		task.wait(.085)
	end
end

local catches = {{"sun carp","ff9444"}, {"silver trout","9bd3d2"}, {"rose minnow","ff8198"}}
local function reel(p, line)
	line.reeling = true
	p:SetAttribute("Fishing", "Reeling")
	api.hit(p, line.pos, Color3.fromHex("a3f9ff"))
	line.text.Text = ""
	local catch = catches[math.random(#catches)]
	local fish = Storage.Fish:Clone()
	line.fish = fish
	fish:ScaleTo(fish:GetScale() * 1.25 / fish:GetExtentsSize().Y)
	fish:FindFirstChildWhichIsA("MeshPart", true).Color = Color3.fromHex(catch[2])
	local center = fish:GetBoundingBox()
	local offset = center:ToObjectSpace(fish:GetPivot())
	fish.Parent = workspace.Fishing
	for i = 1, 22 do
		if not valid(p, line) then return end
		local t = i / 22
		local finish = line.root.Position + up
		local pos = line.pos:Lerp(finish, t) + up * (4 * math.sin(math.pi * t))
		line.bob.Position = pos
		fish:PivotTo(CFrame.lookAt(pos, finish + up * 2) * CFrame.Angles(0, math.pi/2, t-.5) * offset)
		task.wait(.045)
	end
	if not valid(p, line) then return end
	Life.cancel(p)
	if api.give(p, "Fish", 1) == false then
		api.tell(p, "No space for fish. Released it back into the water.")
	else
		api.tell(p, "Caught a "..catch[1].."!   +1 Fish")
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
			api.tell(p, "Watch the float. Reel when it turns gold.")
		end
		return
	end
	if typeof(point) ~= "Vector3" or not (point.Magnitude < 250) then return end
	local hit = groundAt(point)
	if not isWater(hit) or math.abs(point.Y - hit.Position.Y) > 2 then
		api.tell(p, "Aim at Minnow Lake or the lily pond")
		return
	end
	local target = hit.Position
	if not ((root.Position - target).Magnitude <= 45) then
		api.tell(p, "Move a little closer to the water")
		return
	end
	local arc = include({workspace.Terrain, workspace["Rose Cottage"], workspace:FindFirstChild("Homestead")})
	arc.RespectCanCollide = true
	local from = root.Position + up * 2
	local mid = from:Lerp(target, .5) + up * 4
	if workspace:Raycast(from, mid - from, arc) or workspace:Raycast(mid, target + up * .4 - mid, arc) then
		api.tell(p, "Cast from a clear spot along the shore")
		return
	end
	line = makeFloat(root, target)
	lines[p] = line
	p:SetAttribute("Fishing", "Casting")
	api.hit(p, target, Color3.fromHex("a3f9ff"))
	api.tell(p, "Line out. Watch for a golden float!")
	task.spawn(watchLine, p, line)
end

-- Ground sampling ignores roofs. A separate forward ray checks the solid
-- leaves of doors and gates, so following a player requires an open route.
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

-- A player may finish a wall while a rabbit is standing on its footprint.
-- Nudge an obstructed animal onto the nearest free patch, once, before it
-- takes its next step. Don't bypass a fence simply because a route is blocked.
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
			if piece.Name == "Shelter" and (piece:GetPivot().Position - pos).Magnitude <= 8 then return true end
		end
	end
	return false
end

local function updatePrompts(a)
	a.model:SetAttribute("Befriended", a.friend)
	a.model:SetAttribute("Following", a.leader and a.leader.UserId or nil)
	a.prompt.ActionText = if a.leader then "Stay here" elseif a.friend then "Follow me" else "Pet"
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
			api.tell(p, "Grow wheat or pumpkin to feed "..a.model.Name)
			return
		end
	end
	local item = if a.rabbit then "Flower" else "Egg"
	local amount = if sheltered(a.pos) then 2 else 1
	if not api.give(p, item, amount) then
		api.give(p, food, 1)
		api.tell(p, "Make room for "..item.." in your bag")
		return
	end
	local first = not a.friend
	a.friend = true
	updatePrompts(a)
	local detail = if first then "  •  New friend!" elseif amount == 2 then "  •  Hen house bonus" else ""
	api.tell(p, a.model.Name.." ate "..food.."  •  +"..amount.." "..item..detail)
	return "Yum!  ♥"
end

local function greet(p, a)
	if not a.friend then
		api.tell(p, a.model.Name.." leans in for a cuddle. Feed to make friends!")
		return "♥  ♥  ♥"
	end
	if not a.leader then
		a.leader = p
		a.destination = nil
		a.trail = {}
		updatePrompts(a)
		api.tell(p, a.model.Name.." is following you. Pick Stay here to settle.")
		return "Let's go!"
	elseif a.leader == p then
		stay(a)
		api.tell(p, a.model.Name.." will stay nearby")
		return "Home  ♥"
	else
		api.tell(p, a.model.Name.." is out with a friend")
	end
end

local function attach(a, isFeed)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = a.model.Name
	prompt.ActionText = if isFeed then "Feed" else "Pet"
	prompt.KeyboardKeyCode = if isFeed then Enum.KeyCode.F else Enum.KeyCode.Q
	prompt.GamepadKeyCode = if isFeed then Enum.KeyCode.ButtonY else Enum.KeyCode.ButtonX
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 8
	prompt.UIOffset = Vector2.new(0, if isFeed then -39 else -105)
	prompt.Triggered:Connect(function(p)
		local root = rootFor(p)
		local now = os.clock()
		if not root or not prompt.Enabled or now - (lastAction[p] or -1) < .55 then return end
		if not ((root.Position - a.model.Handle.Position).Magnitude <= 9) then return end
		lastAction[p] = now
		local reaction = if isFeed then feed(p, a) else greet(p, a)
		if not reaction then return end
		a.text.Text = reaction
		a.reactAt = now
		a.eating = isFeed
		a.destination = nil
		a.restUntil = now + 2
	end)
	prompt.Parent = a.model.Handle
	return prompt
end

-- When a friend was already behind a wall when called, there is no
-- walker's trail through the doorway yet. Search only the immediate area.
-- Keep both height probes so neither thin fence rails nor doors are skipped.
local function detour(a,now)
 if not a.leader or now<(a.retryAt or 0) then return end
 local root=rootFor(a.leader)
 if not root then return end
 a.retryAt=now+1.35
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

-- Follow the walker's actual turns through a gate rather than constantly
-- steering straight at them through the nearest fence.
local function goalFor(a, now)
	if a.leader then
		local root = rootFor(a.leader)
		if not root or (root.Position - a.pos).Magnitude > 50 then
			stay(a)
			return
		end
		local path = a.trail
		local pos = root.Position
		if #path == 0 or ((path[#path] - pos) * flat).Magnitude > 1 then
			table.insert(path, pos)
		end
		while #path > 1 and ((path[1] - a.pos) * flat).Magnitude < .9 do table.remove(path, 1) end
		if #path > 42 then
			api.tell(a.leader, a.model.Name.." stopped to rest. Check the path and gate.")
			stay(a)
		elseif ((pos - a.pos) * flat).Magnitude > 3.1 or #path>1 then
			return path[1]
		end
		return
	end
	if now < a.restUntil then return end
	for _,p in Players:GetPlayers() do
		local root = rootFor(p)
		if root and (root.Position - a.pos).Magnitude < 9 then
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

local function advance(a, now, dt)
 if now>(a.clearAt or 0) then
  a.clearAt=now+1
  stepClear(a)
 end
	local goal = goalFor(a, now)
	local reaction = now - a.reactAt
	if reaction > 1.5 then a.text.Text = "" end
	local pose = CFrame.identity
	if reaction < .72 then
		local pulse = math.abs(math.sin(reaction / .72 * math.pi * 2))
		pose = if a.eating then CFrame.Angles(-.32 * pulse, 0, 0) else CFrame.new(0, .44 * pulse, 0)
	elseif goal then
		local delta = (goal - a.pos) * flat
		if delta.Magnitude > .15 then
			local distance = math.min(delta.Magnitude, dt * (if a.leader then 17 else 2.2))
			local nextPos = land(a.pos + delta.Unit * distance)
			if nextPos and math.abs(nextPos.Y - a.pos.Y) < 2 and not blocked(a.pos, nextPos) then
				a.pos = nextPos
				a.face = CFrame.lookAt(Vector3.zero, delta)
				local hop = math.abs(math.sin(now * (if a.leader then 9 else 5)))
				pose = CFrame.new(0, hop * (if a.rabbit then .38 else .10), 0) * CFrame.Angles(0, 0, hop * .08)
			else
				a.destination = nil
				a.restUntil = now + 3
				detour(a,now)
			end
		else
			a.destination = nil
			a.restUntil = now + math.random(2, 6)
		end
	else
		-- Re-seat an idle friend if its floor was salvaged or newly built.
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
			text=caption(model.Handle, 4.3), reactAt=-10, restUntil=os.clock()+3, nextCheck=0,
		}
		animals[model.Name] = a
		a.prompt = attach(a, false)
		attach(a, true)
		updatePrompts(a)
		task.spawn(function()
			while model.Parent do
				local dt = task.wait(.08)
				advance(a, os.clock(), math.min(dt, .13))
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
