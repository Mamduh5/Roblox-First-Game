-- Farming, wild gathering, woodcutting and mining.
-- Preserves V0.3 Fields.save() / Fields.restore() schema and resource yield contracts.
local Fields={}
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local Run=game:GetService("RunService")
local Locale=require(game.ReplicatedStorage:WaitForChild("Locale"))
local storage=game.ServerStorage
local garden=workspace.Growing
local api
local active, wild={},{}
local count=0
local seeds = {
 Daisy={"Flower",2.6,1.15}, Sunflower={"Sunflower",4.4,1.2},
 Pumpkin={"Pumpkin",2.8,1.65}, Wheat={"Wheat",3.4,1.25},
 Cherry={"Tree1",14,3.6}, Pine={"Pine",15,3.6}
}

local function fxFolder()
 local f=workspace:FindFirstChild("Effects")
 if not f then f=Instance.new("Folder") f.Name="Effects" f.Parent=workspace end
 return f
end

local ground=RaycastParams.new()
ground.FilterType=Enum.RaycastFilterType.Include
ground.FilterDescendantsInstances={workspace.Terrain,workspace.Baseplate}
local function surface(point)
 return workspace:Raycast(Vector3.new(point.X,80,point.Z),-Vector3.yAxis*120,ground)
end
local function near(p,pos,limit)
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 if not root or (pos-root.Position).Magnitude>limit then return false end
 local rp=RaycastParams.new()
 rp.FilterType=Enum.RaycastFilterType.Include
 rp.FilterDescendantsInstances={workspace.Homestead,workspace["Rose Cottage"]}
 rp.RespectCanCollide=true
 return not workspace:Raycast(root.Position,pos+Vector3.yAxis-root.Position,rp)
end
local function hide(m)
 local a=wild[m]
 if not a or not m.Parent then return end
 if a.origPivot then m:PivotTo(a.origPivot) end
 m.Parent=nil
 a.hits=0
 m:SetAttribute("Hits",0)
 local function returnToWorld()
  local filter=OverlapParams.new()
  filter.FilterType=Enum.RaycastFilterType.Include
  filter.FilterDescendantsInstances={workspace.Homestead,garden}
  if #workspace:GetPartBoundsInBox(CFrame.new(a.point+Vector3.yAxis*3),Vector3.new(4,8,4),filter)>0 then
   task.delay(20,returnToWorld)
  else
   if a.origPivot then m:PivotTo(a.origPivot) end
   m.Parent=a.parent
  end
 end
 task.delay(a.tool=="Sickle" and 35 or 85,returnToWorld)
end
Fields.hide=hide

-- Tactile visual shake on Hit 1 (always restores exact original pivot)
local function wobble(m, a, awayDir, strength)
 if not m or not m.Parent then return end
 a.origPivot = a.origPivot or m:GetPivot()
 local base = a.origPivot
 local dir = Vector3.new(awayDir.X, 0, awayDir.Z)
 if dir.Magnitude < .05 then dir = Vector3.xAxis else dir = dir.Unit end
 local axis = Vector3.yAxis:Cross(dir)
 if axis.Magnitude < .05 then axis = Vector3.zAxis else axis = axis.Unit end
 local token = (a.wobbleToken or 0) + 1
 a.wobbleToken = token
 task.spawn(function()
  local start = os.clock()
  local dur = .24
  while m.Parent and a.wobbleToken == token do
   local t = (os.clock() - start) / dur
   if t >= 1 then break end
   local angle = math.sin(t * math.pi * 2.5) * (1 - t) * (strength or .11)
   m:PivotTo(base * CFrame.fromAxisAngle(axis, angle))
   Run.Heartbeat:Wait()
  end
  if m.Parent and a.wobbleToken == token then
   m:PivotTo(base)
  end
 end)
end

-- Extract foliage accent color for leaf shower
local function foliageColor(m)
 for _,d in m:GetDescendants() do
  if d:IsA("BasePart") and (d.Name == "Leaves" or d.Color.G > d.Color.R * .95 or d.Color.R > .8) then
   if d.Name ~= "Trunk" and d.Name ~= "Roots" then return d.Color end
  end
 end
 return Color3.fromHex("7cb868")
end

-- Detached falling-tree visual clone so the real tree hides immediately (clean collision & QA)
local function animateTreeFall(m, basePos, awayDir)
 local ok, clone = pcall(function() return m:Clone() end)
 if not ok or not clone then return end
 for _,d in clone:GetDescendants() do
  if d:IsA("BasePart") then
   d.Anchored = true
   d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
   d.CastShadow = false
  elseif d:IsA("ProximityPrompt") or d:IsA("Script") then
   d:Destroy()
  end
 end
 clone:SetAttribute("Resource", nil)
 clone:SetAttribute("Crop", nil)
 clone:SetAttribute("Canopy", nil)
 clone.Name = "FallingTreeFX"
 local dir = Vector3.new(awayDir.X, 0, awayDir.Z)
 if dir.Magnitude < .05 then dir = Vector3.xAxis else dir = dir.Unit end
 local axis = Vector3.yAxis:Cross(dir)
 if axis.Magnitude < .05 then axis = Vector3.zAxis else axis = axis.Unit end
 local pivot = CFrame.new(basePos)
 local orig = clone:GetPivot()
 local rel = pivot:ToObjectSpace(orig)
 local leafCol = foliageColor(m)
 clone.Parent = fxFolder()
 if api and api.playAt and api.SFX then
  api.playAt(basePos, api.SFX.woodDrop, 1.15, .36, 1.6)
 end
 task.spawn(function()
  local start = os.clock()
  local dur = .48
  while clone.Parent do
   local t = math.clamp((os.clock() - start) / dur, 0, 1)
   local fall = t * t * math.rad(76)
   clone:PivotTo(pivot * CFrame.fromAxisAngle(axis, fall) * rel)
   if t > .55 then
    local fade = (t - .55) / .45
    for _,d in clone:GetDescendants() do
     if d:IsA("BasePart") then d.Transparency = math.min(1, fade) end
    end
   end
   if t >= 1 then break end
   Run.Heartbeat:Wait()
  end
  if api and api.burst then
   api.burst(basePos + dir * 4 + Vector3.yAxis * 1.4, leafCol, "leaf", 10)
   api.burst(basePos + Vector3.yAxis * 1.1, Color3.fromHex("cf934b"), "wood", 6)
  end
  clone:Destroy()
 end)
end

-- Shattering rock debris on Hit 2
local function animateRockBreak(basePos)
 if api and api.burst then
  api.burst(basePos + Vector3.yAxis * .9, Color3.fromHex("a69b8d"), "stone", 12)
  api.burst(basePos + Vector3.yAxis * .6, Color3.fromHex("e6dccb"), "build", 6)
 end
 if api and api.ripple then
  api.ripple(basePos, Color3.fromHex("e3d3ba"), 3.8, .38)
 end
end

function Fields.start(context)
 api=context
 for _,folder in workspace:GetChildren() do
  for _,m in folder:GetChildren() do
   if not m:IsA("Model") then continue end
   local name=m.Name
   local tool=if m:GetAttribute("Canopy") then "Axe" elseif name=="Low Poly Rocks" then "Pick"
    elseif name=="Flower" or name=="Sunflower" or name=="Wheat" or name=="Pumpkin" then "Sickle" else nil
   if not tool then continue end
   local c=m:GetBoundingBox()
   local hit=surface(c.Position)
   if not hit or hit.Material==Enum.Material.Water then continue end
   wild[m]={tool=tool,point=hit.Position,parent=folder,hits=0,origPivot=m:GetPivot()}
   m:SetAttribute("Resource",tool)
   m:SetAttribute("Base",hit.Position)
  end
 end
 for _,bed in workspace.Garden:GetChildren() do
  local q=bed:FindFirstChildWhichIsA("ProximityPrompt",true)
  if q then q:Destroy() end
 end
end

local function erase(m)
 if active[m] then active[m]=nil count-=1 m:Destroy() end
end

local function promptAt(parent,name,offset)
 local at=Instance.new("Attachment",parent)
 at.Position=offset or Vector3.new(0,1,0)
 local prompt=Instance.new("ProximityPrompt")
 prompt.ObjectText=Locale.name(name)
 prompt.MaxActivationDistance=7.5
 prompt.RequiresLineOfSight=false
 prompt.UIOffset=Vector2.new(0,-58)
 prompt.Parent=at
 return prompt
end

local function makeStateBadge(soil)
 local gui = Instance.new("BillboardGui")
 gui.Name = "StateCue"
 gui.Size = UDim2.fromOffset(34, 34)
 gui.StudsOffset = Vector3.new(0, 2.3, 0)
 gui.MaxDistance = 20
 gui.Parent = soil
 local lbl = Instance.new("TextLabel")
 lbl.BackgroundTransparency = 1
 lbl.Size = UDim2.fromScale(1, 1)
 lbl.Font = Enum.Font.BuilderSansBold
 lbl.TextSize = 20
 lbl.TextStrokeTransparency = .3
 lbl.Text = ""
 lbl.Parent = gui
 return gui, lbl
end

local function grow(name,point,initial)
 local spec=seeds[name]
 local m=Instance.new("Model") m.Name=name
 local soil=Instance.new("Part")
 soil.Name="Roots" soil.Anchored=true soil.CanCollide=false soil.Shape=Enum.PartType.Cylinder
 soil.Size=Vector3.new(.14,1.8,1.8) soil.CFrame=CFrame.new(point)*CFrame.Angles(0,0,math.pi/2)
 soil.Color=Color3.fromHex("9c6038") soil.Material=Enum.Material.Ground soil.Parent=m
 local plant=storage[spec[1]]:Clone()
 plant.Name="Plant" plant.Parent=m
 if name=="Daisy" then plant.Petals.Color=Color3.fromHex(({"ff748b","fff1c2","d298ff"})[math.random(3)]) end
 if name=="Cherry" then for _,o in plant:GetDescendants() do if o.Name=="Leaves" then o.Color=Color3.fromHex("f398a4") end end end
 if spec[3]>=3.5 then plant:SetAttribute("Canopy",true) end
 local scale=plant:GetScale()*spec[2]/plant:GetExtentsSize().Y
 local angle=CFrame.Angles(0,math.random()*6.28,0)

 local cueGui, cueLbl = makeStateBadge(soil)
 local ripeGlow = Instance.new("ParticleEmitter")
 ripeGlow.Name = "RipeShimmer"
 ripeGlow.Color = ColorSequence.new(Color3.fromHex("ffe885"), Color3.fromHex("fff9d6"))
 ripeGlow.Transparency = NumberSequence.new({
  NumberSequenceKeypoint.new(0, 1),
  NumberSequenceKeypoint.new(.3, .15),
  NumberSequenceKeypoint.new(1, 1),
 })
 ripeGlow.Size = NumberSequence.new({
  NumberSequenceKeypoint.new(0, .06),
  NumberSequenceKeypoint.new(.5, .16),
  NumberSequenceKeypoint.new(1, .02),
 })
 ripeGlow.Lifetime = NumberRange.new(1.0, 1.6)
 ripeGlow.Speed = NumberRange.new(.6, 1.3)
 ripeGlow.SpreadAngle = Vector2.new(35, 35)
 ripeGlow.Rate = 2.4
 ripeGlow.Enabled = false
 ripeGlow.Parent = soil

 local function stage(n,f,animate)
  m:SetAttribute("Stage",n)
  local function applyScale(factor)
   plant:ScaleTo(math.max(.05, scale*factor))
   local b,size=plant:GetBoundingBox()
   plant:PivotTo(CFrame.new(point+Vector3.yAxis*(size.Y*.5-.06))*angle*b:ToObjectSpace(plant:GetPivot()))
  end
  if animate then
   -- Gentle bounce-in on stage advance
   applyScale(f * 1.12)
   task.delay(.09, function()
    if active[m] and m:GetAttribute("Stage") == n then applyScale(f) end
   end)
  else
   applyScale(f)
  end
  if n == 1 then
   cueLbl.Text = "💧"
   cueLbl.TextColor3 = Color3.fromHex("8be8ff")
   cueGui.StudsOffset = Vector3.new(0, 2.0, 0)
   cueGui.Enabled = true
   ripeGlow.Enabled = false
  elseif n == 4 then
   local isTree = spec[3] > 3
   cueLbl.Text = isTree and "" or "✨"
   cueLbl.TextColor3 = Color3.fromHex("ffe67a")
   cueGui.StudsOffset = Vector3.new(0, spec[2] + .8, 0)
   cueGui.Enabled = not isTree
   ripeGlow.Enabled = not isTree
  else
   cueGui.Enabled = false
   ripeGlow.Enabled = false
  end
 end

 local prompt=promptAt(soil,name,Vector3.new(1.2,0,0))
 local a={point=point,radius=spec[3],hits=0}
 active[m]=a
 count+=1
 m:SetAttribute("Base",point)
 m:SetAttribute("Crop",true)
 local tree=spec[3]>3

 local function mature()
  stage(4,1,true)
  a.origPivot = m:GetPivot()
  prompt.ActionText=Locale.t("prompt_harvest")
  prompt.Enabled=not tree
  if tree then m:SetAttribute("Resource","Axe") end
  if api and api.burst and not tree then
   api.burst(point + Vector3.yAxis * 1.2, Color3.fromHex("ffe885"), "sparkle", 6)
  end
 end

 local function water()
  prompt.Enabled=false
  soil.Color=Color3.fromHex("4d3022")
  if initial==3 then
   stage(3,.72,false)
   task.delay(tree and 6.0 or 2.8,function() if active[m] then mature() end end)
   return
  end
  stage(2,.45,true)
  task.delay(tree and 4.2 or 2.2,function()
   if active[m] then
    stage(3,.72,true)
    if api and api.burst then api.burst(point + Vector3.yAxis * .8, Color3.fromHex("9de38a"), "leaf", 4) end
   end
  end)
  task.delay(tree and 8.5 or 5.0,function() if active[m] then mature() end end)
 end

 function a.use(p,tool)
  if not active[m] or not near(p,point,15) then return end
  local n=m:GetAttribute("Stage")
  if n==1 and (not tool or tool=="Can") then
   water()
   if p:GetAttribute("Equipped")=="Can" then
    api.hit(p,point,Color3.fromRGB(118,220,255),"water")
   elseif api.burst then
    api.burst(point + Vector3.yAxis * .3, Color3.fromRGB(118,220,255), "water", 7)
    if api.playAt and api.SFX then api.playAt(point, api.SFX.builtinWater, 1.45, .3, 1.0) end
   end
   api.tell(p, Locale.t("msg_watered", Locale.name(name)), {kind="water"})
  elseif n==4 and not tree and (not tool or tool=="Sickle") then
   erase(m)
   local item=(name=="Daisy" or name=="Sunflower") and "Flower" or name
   api.give(p,item,3)
   api.give(p,name.."Seed",2)
   if p:GetAttribute("Equipped")=="Sickle" then
    api.hit(p,point,Color3.fromRGB(255,214,92),"harvest")
   elseif api.burst then
    api.burst(point + Vector3.yAxis * .8, Color3.fromRGB(255,214,92), "harvest", 8)
   end
   api.tell(p, Locale.t("msg_harvested", 3, Locale.name(item), 2, Locale.name(name.."Seed")), {
    kind="harvest", gain="+3 "..Locale.name(item)
   })
  else
   api.tell(p, Locale.t(n==1 and "msg_water_first" or n==4 and (tree and "msg_use_axe" or "msg_use_sickle") or "msg_still_growing"))
  end
 end

 prompt.ActionText=Locale.t("prompt_water")
 prompt.Triggered:Connect(function(p)
  if prompt.Enabled and api.allow(p) and near(p,point,8.5) then a.use(p) end
 end)
 stage(1,.25,false)
 if initial==4 then mature() elseif initial>1 then water() end
 m.Parent=garden
end

local function site(target,name)
 local radius=seeds[name][3]
 if Vector3.new(target.X,0,target.Z).Magnitude>106 then return end
 for _,bed in workspace.Garden:GetChildren() do
  if (bed.Position-target).Magnitude<2 and radius<3 then return bed.Position+Vector3.yAxis*.14 end
 end
 local h=surface(target)
 if not h or math.abs(h.Position.Y-target.Y)>2 or h.Normal.Y<.87 then return end
 local point=h.Position
 if math.abs(point.X)<13+radius and point.Z< -11+radius and point.Z> -31-radius then return end
 if ((point.X-27)/(14+radius))^2+((point.Z-5)/(12+radius))^2<1 then return end
 for _,d in {Vector3.zero,Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.zAxis} do
  local hit=surface(point+d*radius)
  if not hit or (hit.Material~=Enum.Material.Grass and hit.Material~=Enum.Material.LeafyGrass)
   or math.abs(hit.Position.Y-point.Y)>1.65 then return end
 end
 local exclude={workspace.Baseplate,workspace.Terrain,workspace.Friends}
 local effects=workspace:FindFirstChild("Effects")
 if effects then table.insert(exclude, effects) end
 local params=OverlapParams.new()
 params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances=exclude
 local high=radius>=3.5 and 14 or 3
 if #workspace:GetPartBoundsInBox(CFrame.new(point+Vector3.yAxis*(high*.5-.25)),Vector3.new(radius*2,high+.8,radius*2),params)>0 then return end
 return point
end

function Fields.plant(p,id,target)
 local name=id:sub(1,-5)
 if not seeds[name] or count>=80 then return api.tell(p, Locale.t("msg_plant_limit")) end
 local point=site(target,name)
 if not point or not near(p,point,18) then return api.tell(p, Locale.t("msg_plant_spot")) end
 for _,a in active do if (point-a.point).Magnitude<a.radius+seeds[name][3] then return api.tell(p, Locale.t("msg_plant_space")) end end
 if api.take(p,id,1) then
  grow(name,point,1)
  if api.burst then api.burst(point + Vector3.yAxis * .25, Color3.fromHex("a67146"), "build", 6) end
  if api.playAt and api.SFX then api.playAt(point, api.SFX.builtinLand, 1.35, .28, .8) end
  api.tell(p, Locale.t("msg_planted", Locale.name(name)), {kind="plant"})
 end
end

function Fields.use(p,m,tool)
 local a=active[m] or wild[m]
 if not a or not m:IsDescendantOf(workspace) then return api.tell(p, Locale.t("msg_aim_resource")) end
 local maxReach = if tool == "Can" then 15 else 17
 if not near(p,a.point,maxReach) then return api.tell(p, Locale.t("msg_walk_closer")) end
 if active[m] then
  if tool=="Hammer" then
   api.give(p,m.Name.."Seed",1)
   api.hit(p,a.point+Vector3.yAxis*.5,Color3.fromHex("ffd693"),"build")
   erase(m)
   return api.tell(p, Locale.t("msg_seed_recovered"), {kind="salvage"})
  end
  if not m:GetAttribute("Resource") then return a.use(p,tool) end
 end
 if tool~=m:GetAttribute("Resource") then
  return api.tell(p, Locale.t("msg_try_other", Locale.name(m:GetAttribute("Resource"))))
 end
 local isWood=tool=="Axe"
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 local away=root and (a.point - root.Position) or Vector3.xAxis
 api.hit(p, a.point+Vector3.yAxis*(isWood and 2.1 or 1.1),
  isWood and Color3.fromRGB(207,147,75) or Color3.fromRGB(190,180,165),
  isWood and "wood" or (tool=="Pick" and "stone" or "harvest"))
 if tool=="Sickle" then
  local kind=m.Name
  hide(m)
  api.give(p,"Flower",1)
  local seed=if kind=="Sunflower" then "SunflowerSeed" elseif kind=="Wheat" then "WheatSeed" else "PumpkinSeed"
  api.give(p,seed,2)
  api.give(p,"WheatSeed",1)
  return api.tell(p, Locale.t("msg_wild_gathered", Locale.name(seed)), {
   kind="harvest", gain="+1 "..Locale.name("Flower")
  })
 end
 a.hits+=1
 m:SetAttribute("Hits",a.hits)
 if a.hits<2 then
  wobble(m, a, away, isWood and .09 or .14)
  if isWood and api.burst then
   api.burst(a.point + Vector3.yAxis * 5.2, foliageColor(m), "leaf", 6)
  end
  return api.tell(p, Locale.t(isWood and "msg_one_more_wood" or "msg_one_more_stone"), {
   kind=isWood and "woodHit" or "stoneHit"
  })
 end
 local seed=(m.Name=="Pine" and "PineSeed" or "CherrySeed")
 if isWood then
  animateTreeFall(m, a.point, away)
 else
  animateRockBreak(a.point)
 end
 if active[m] then erase(m) else hide(m) end
 if isWood then
  api.give(p,"Wood",24)
  api.give(p,seed,2)
  api.tell(p, Locale.t("msg_chopped", Locale.name(seed)), {
   kind="wood", gain="+24 "..Locale.name("Wood")
  })
 else
  api.give(p,"Stone",14)
  api.tell(p, Locale.t("msg_mined"), {
   kind="stone", gain="+14 "..Locale.name("Stone")
  })
 end
end

function Fields.save()
 local rows={}
 for m,a in active do
  table.insert(rows,{m.Name,a.point.X,a.point.Y,a.point.Z,m:GetAttribute("Stage")})
 end
 return rows
end

function Fields.restore(rows)
 if type(rows)~="table" or #rows>80 or next(active) then return false end
 for i,row in rows do
  if type(i)~="number" or i<1 or i>#rows or type(row)~="table" or not seeds[row[1]] then return false end
  for j=2,5 do if type(row[j])~="number" or not (math.abs(row[j])<=110) then return false end end
  if row[5]%1~=0 or row[5]<1 or row[5]>4 then return false end
  local point=Vector3.new(row[2],row[3],row[4])
  local hit=surface(point)
  if not hit or math.abs(hit.Position.Y-point.Y)>2 or hit.Material==Enum.Material.Water then return false end
 end
 for _,row in rows do grow(row[1],Vector3.new(row[2],row[3],row[4]),row[5]) end
 local overlap=OverlapParams.new()
 overlap.FilterType=Enum.RaycastFilterType.Include
 overlap.FilterDescendantsInstances={workspace.Homestead,garden}
 for m,a in wild do
  if #workspace:GetPartBoundsInBox(CFrame.new(a.point+Vector3.yAxis*3),Vector3.new(3,8,3),overlap)>0 then hide(m) end
 end
 return true
end

return Fields
