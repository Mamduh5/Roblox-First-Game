-- Shared snap rules and artwork. Only the server commits plans, and never trusts a client plan.
-- Preserves V0.3 Build.save() / Build.restore() schema and geometry contracts.
local Build = {}
local Run = game:GetService("RunService")
local Tween = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Locale = require(script.Parent:WaitForChild("Locale"))
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local wood, stone = Enum.Material.Wood, Enum.Material.Slate
local halfTurn = math.pi / 2
local limit = 160
local floors = {Floor=true,StoneFloor=true}
local walls = {Wall=true,StoneWall=true,Door=true}
local rails = {Gate=true,Fence=true}
local decor = {Bench=true,Flowerpot=true,Lantern=true}
-- Footprints in local X and Z. Exterior walls and corner fence posts share their ends.
local sizes = {
 Floor={12,12},StoneFloor={12,12},Roof={12,12},
 Wall={11.15,.76},StoneWall={11.15,.76},Door={11.15,.76},
 Fence={5.35,.65},Gate={5.35,.65},Shelter={7,5},
 Bench={6.7,2.8},Flowerpot={2.6,2.4},Lantern={1.25,1.25},Chest={4,2.5},
 Supper={5.5,8.4},Brunch={5.5,8.4}
}
Build.items = {}
for id in sizes do Build.items[id] = true end
local onChest, hideWild, fxApi

local function live(player, pos, range)
 local char = player.Character
 local h = char and char:FindFirstChildOfClass("Humanoid")
 local r = char and char:FindFirstChild("HumanoidRootPart")
 return r and h and h.Health > 0 and (r.Position-pos).Magnitude <= range
end
local function extent(id, turn)
 local size = sizes[id]
 if turn % 2 == 1 then return size[2]/2, size[1]/2 end
 return size[1]/2, size[2]/2
end
local function snap(n, unit)
 return math.round(n/unit)*unit
end
local function heading(turn)
 return A(0,turn*halfTurn,0)
end
local function nearestFloor(folder,x,z,margin)
 local best, distance
 for _,item in folder:GetChildren() do
  if floors[item.Name] then
   local pos = item:GetPivot().Position
   local dx,dz = x-pos.X,z-pos.Z
   local d = dx*dx+dz*dz
   if math.max(math.abs(dx),math.abs(dz))<=margin and (not distance or d<distance) then
    best,distance = item,d
   end
  end
 end
 return best
end
local function ground(x,z,w,d)
 local filter = RaycastParams.new()
 filter.FilterType = Enum.RaycastFilterType.Include
 filter.FilterDescendantsInstances = {workspace.Terrain,workspace.Baseplate}
 local top, bottom = -math.huge, math.huge
 -- Sample the corners as well as the center so a floor can't bridge across water.
 for _,dx in {-w,0,w} do
  for _,dz in {-d,0,d} do
   local hit = workspace:Raycast(V(x+dx,80,z+dz),V(0,-110,0),filter)
   if not hit or (hit.Material~=Enum.Material.Grass and hit.Material~=Enum.Material.LeafyGrass
    and hit.Material~=Enum.Material.Ground and hit.Material~=Enum.Material.Mud) then return end
   top,bottom = math.max(top,hit.Position.Y),math.min(bottom,hit.Position.Y)
  end
 end
 return top,top-bottom
end
-- Protected centers include the approach to the cottage, spawn, letter, bridge and jetty.
local reserves = {
 {0,-19,15,13},{0,4,10,11},{0,16,5,5},{-70,64,10,8},
 {-53,-40,15,6},{-48,5,11,5},{73,-31,10,10},{27,5,13,11}
}
local function blocked(plan, restoring)
 local x,z,w,d = plan.x,plan.z,plan.w,plan.d
 for _,rect in reserves do
  if math.abs(x-rect[1])<rect[3]+w and math.abs(z-rect[2])<rect[4]+d then
   return Locale.t("err_landmarks")
  end
 end
 local exclude = {workspace.Terrain,workspace.Baseplate,workspace.Homestead,workspace.Friends}
 local effects = workspace:FindFirstChild("Effects")
 if effects then table.insert(exclude, effects) end
 local filter = OverlapParams.new()
 filter.FilterType = Enum.RaycastFilterType.Exclude
 filter.FilterDescendantsInstances = exclude
 local box = C(x,plan.cf.Y+2,z)
 for _,part in workspace:GetPartBoundsInBox(box,V(w*2,7,d*2),filter) do
  local a = part
  while a.Parent and a.Parent~=workspace and not a:GetAttribute("Resource") do a=a.Parent end
  local resource = a:GetAttribute("Resource")
  if a:IsDescendantOf(workspace.Growing) or a==workspace.Growing then return Locale.t("err_crops_first")
  elseif resource=="Axe" or resource=="Pick" or resource=="Sickle" then
   local center = a:GetAttribute("Base") or a:GetPivot().Position
   if math.abs(center.X-x)<w+.65 and math.abs(center.Z-z)<d+.65 then
    if restoring then restoring[a]=true
    elseif resource=="Sickle" then plan.flowers[a]=true
    else return Locale.t(resource=="Axe" and "err_chop_first" or "err_mine_first") end
   end
  elseif a==workspace.Waymarks and part.Name~="Path" then return Locale.t("err_keep_sign")
  elseif a.Name=="Tea for Two" or a.Name=="Lily Pond" or a.Name=="Last Light" or a==workspace.Garden then
   return Locale.t("err_open_land")
  elseif a.Name=="Amber Fields" and (part.Name=="Timber" or part.Name=="Post" or part.Name=="Mill") then
   return Locale.t("err_farm_fence")
  elseif a==workspace.Woodland and not resource then
   local tree=part
   while tree.Parent and tree.Parent~=a do tree=tree.Parent end
   local center=tree:GetPivot().Position
   if math.abs(center.X-x)<w and math.abs(center.Z-z)<d then return Locale.t("err_clear_tree") end
  end
 end
end
local function conflicts(plan,folder,restoring)
 for _,other in folder:GetChildren() do
  local id = other.Name
  if not sizes[id] then continue end
  local pos = other:GetPivot().Position
  local dx,dz = math.abs(plan.x-pos.X),math.abs(plan.z-pos.Z)
  if plan.id=="Roof" or id=="Roof" then
   if id==plan.id and dx<1 and dz<1 then return Locale.t("err_roof_exists") end
   continue
  end
  if floors[id] and (walls[plan.id] or plan.floor==other) then continue end
  if floors[plan.id] and walls[id] and (dx>=6 or dz>=6) then continue end
  local w,d=extent(id,other:GetAttribute("Turn") or 0)
  if dx<plan.w+w-.03 and dz<plan.d+d-.03 then return Locale.t("err_occupied") end
 end
 if not restoring and (walls[plan.id] or rails[plan.id] or plan.id=="Shelter" or plan.id=="Chest") then
  for _,p in game.Players:GetPlayers() do
   local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
   if root then
    local pos=root.Position
    if math.abs(plan.x-pos.X)<plan.w+.85 and math.abs(plan.z-pos.Z)<plan.d+.85 and math.abs(pos.Y-plan.cf.Y)<7 then
     return Locale.t("err_step_clear")
    end
   end
  end
 end
end
local function compute(player,id,target,turn,restoring)
 if type(id)~="string" or not sizes[id] or typeof(target)~="Vector3" or not (target.Magnitude<145)
  or type(turn)~="number" or turn%1~=0 or turn<0 or turn>3 then return nil,Locale.t("err_choose_piece") end
 local folder = workspace:FindFirstChild("Homestead")
 if not folder then return nil,Locale.t("err_wait_homestead") end
 if #folder:GetChildren()>=limit then return nil,Locale.t("err_build_limit") end
 local isFloor = floors[id]
 local isPanel = walls[id] or id=="Roof"
 local unit = (isFloor or rails[id]) and 3 or 1
 local x,z = snap(target.X,unit),snap(target.Z,unit)
 local y,reason,base
 if not isFloor then base=nearestFloor(folder,target.X,target.Z,isPanel and 7.8 or 6) end
 if isPanel then
  if not base then return nil,Locale.t("err_aim_floor") end
  local center = base:GetPivot().Position
  x,y,z = center.X,center.Y,center.Z
  if walls[id] then
   local dx,dz = target.X-x,target.Z-z
   if math.max(math.abs(dx),math.abs(dz))>1.5 then
    if math.abs(dx)>math.abs(dz) then turn=dx>0 and 1 or 3
    else turn=dz>0 and 0 or 2 end
   end
   local edge=heading(turn)*V(0,0,6)
   x,z = math.round(x+edge.X),math.round(z+edge.Z)
  end
 end
 local w,d=extent(id,turn)
 if not isPanel and base then
  local center=base:GetPivot().Position
  if math.abs(x-center.X)+w>5.7 or math.abs(z-center.Z)+d>5.7 then reason=Locale.t("err_inward_floor") end
  y=center.Y
 elseif not isPanel then
  local height,slope=ground(x,z,w*.96,d*.96)
  if not height then reason=Locale.t("err_open_grass")
  elseif slope>(isFloor and 1.65 or 1.15) then reason=Locale.t("err_flatter_land") end
  y=(height or target.Y)+(isFloor and .45 or 0)
 end
 local plan={id=id,x=x,z=z,turn=turn,w=w,d=d,floor=base,cf=C(x,y,z)*heading(turn),flowers={}}
 plan.key=table.concat({id,x,z,turn,y},":")
 if (math.abs(x)+w)^2+(math.abs(z)+d)^2>108^2 then reason=Locale.t("err_valley") end
 if not restoring and not live(player,plan.cf.Position,24) then reason=Locale.t("err_reach_build") end
 if not reason and not base then reason=blocked(plan,restoring) end
 if not reason then reason=conflicts(plan,folder,restoring) end
 if reason then return nil,reason,plan end
 return plan
end
function Build.plan(player,id,target,turn)
 return compute(player,id,target,turn)
end

-- House kit. The front is local +Z. Floor pivots are on the finished walking surface.
local oak,cedar,cream,teal,gold = "9c5538","6a3a29","fce1b3","33716a","ffbd55"
local function addSteam(part, rate)
 local em = Instance.new("ParticleEmitter")
 em.Name = "WarmSteam"
 em.Color = ColorSequence.new(Color3.fromHex("fff6e4"))
 em.Transparency = NumberSequence.new({
  NumberSequenceKeypoint.new(0, 1),
  NumberSequenceKeypoint.new(.3, .55),
  NumberSequenceKeypoint.new(1, 1),
 })
 em.Size = NumberSequence.new({
  NumberSequenceKeypoint.new(0, .12),
  NumberSequenceKeypoint.new(1, .38),
 })
 em.Lifetime = NumberRange.new(1.3, 2.0)
 em.Speed = NumberRange.new(.45, .85)
 em.SpreadAngle = Vector2.new(14, 14)
 em.Rate = rate or 2.2
 em.Parent = part
end

local function artwork(plan,ghost)
 local id,cf = plan.id,plan.cf
 if decor[id] then
  local copy=game.ReplicatedStorage.Decor[id]:Clone()
  copy:PivotTo(cf)
  return copy
 end
 local m=Instance.new("Model")
 m.Name=id
 m.WorldPivot=cf
 local function piece(name,size,frame,color,material,solid,kind,parent)
  local p=Instance.new(kind or "Part")
  p.Name=name
  p.Anchored=true
  p.CanCollide=solid~=false
  p.CanTouch=p:IsA("Seat")
  p.Size=size
  p.CFrame=cf*frame
  p.Material=material or wood
  p.Color=Color3.fromHex(color)
  p.Parent=parent or m
  return p
 end
 local function box(name,w,h,d,x,y,z,color,material,solid)
  return piece(name,V(w,h,d),C(x,y,z),color,material,solid)
 end
 local function timber(name,from,to,width,depth,color,parent)
  local delta=to-from
  return piece(name,V(delta.Magnitude,width,depth),C((from+to)/2)*A(0,0,math.atan2(delta.Y,delta.X)),color,wood,false,nil,parent)
 end
 local function light(where)
  local bulb = piece("Lamp",V(.56,.68,.56),where,"ffdf86",Enum.Material.Neon,false)
  for _,s in {-1,1} do piece("Rim",V(.72,.12,.72),where*C(0,s*.38,0),cedar,wood,false) end
  if not ghost then
   local glow=Instance.new("PointLight")
   glow.Range=11
   glow.Brightness=.92
   glow.Color=Color3.fromHex("ffc071")
   glow.Parent=bulb
  end
 end
 local function roof(y,halfWidth,halfDepth,rise)
  local step=halfWidth/3
  local gradient=rise/halfWidth
  local angle=math.atan(gradient)
  local wide=halfWidth+.7
  for _,s in {-1,1} do
   for j=0,2 do
    local x=(j+.5)*step*(wide/halfWidth)
    local course = C(s*x,y+rise-x*gradient,.0)*A(0,0,-s*angle)
    piece("Terracotta",V(wide/3/math.cos(angle)+.07,.38,2*halfDepth+1.3),course,
     ({"c45340","ce6046","ba4536"})[j+1],stone)
    piece("Lip",V(.18,.45,2*halfDepth+1.4),course*C(s*wide/6/math.cos(angle),0,0),"a73b34",stone,false)
   end
   for _,side in {-1,1} do
    piece("Gable",V(.34,rise,halfWidth),C(s*halfWidth/2,y+rise/2,side*(halfDepth-.16))*heading(-s),cream,wood,false,"WedgePart")
    local z=side*(halfDepth+.75)
    timber("Fascia",V(0,y+rise,z),V(s*wide,y-.7*gradient,z),.38,.27,cedar)
    timber("Brace",V(0,y+rise*.85,z-side*.32),V(s*halfWidth*.56,y,z-side*.32),.26,.2,oak)
   end
   box("Beam",halfWidth*2,.3,.36,0,y,s*halfDepth,cedar)
   box("Truss",.34,rise,.38,0,y+rise*.5,s*halfDepth,oak,wood,false)
  end
  box("Ridge",.5,.52,2*halfDepth+1.75,0,y+rise,0,"983737",stone)
 end
 local function swing(opening,height,isGate)
  local leaf=Instance.new("Model")
  leaf.Name="Leaf"
  leaf.Parent=m
  leaf.WorldPivot=cf*C(-opening/2,0,0)
  local centerY=(isGate and .5 or .12)+height/2
  for i=1,6 do
   piece("Board",V(opening/6-.035,height,.28),C((i-3.5)*opening/6,centerY,0),i%2==0 and teal or "3b8075",wood,true,nil,leaf)
  end
  for _,s in {-1,1} do
   for _,j in {-1,1} do
    piece("Band",V(opening,.25,.12),C(0,centerY+j*height*.35,s*.17),cedar,wood,false,nil,leaf)
   end
   local handle=piece("Brass",V(.38,.38,.38),C(opening/2-.48,centerY,s*.29),gold,Enum.Material.Metal,false,nil,leaf)
   handle.Shape=Enum.PartType.Ball
   timber("Brace",V(-opening*.42,centerY-height*.33,s*.16),V(opening*.42,centerY+height*.33,s*.16),.25,.1,oak,leaf)
  end
  local jamb=box("Hinge",.45,height+.55,.75,-opening/2-.24,(height+.55)/2,0,cedar)
  box("Post",.45,height+.55,.75,opening/2+.24,(height+.55)/2,0,cedar)
  if ghost then return end
  local prompt=Instance.new("ProximityPrompt")
  prompt.ActionText=Locale.t("prompt_open")
  prompt.ObjectText=Locale.name(id)
  prompt.RequiresLineOfSight=false
  prompt.MaxActivationDistance=9
  prompt.Parent=jamb
  local pivot=leaf:GetPivot()
  local busy=false
  m:SetAttribute("Open",false)
  prompt.Triggered:Connect(function(p)
   if busy or not live(p,jamb.Position,10) then return end
   local open=not m:GetAttribute("Open")
   if not open then
    for _,user in game.Players:GetPlayers() do
     local root=user.Character and user.Character:FindFirstChild("HumanoidRootPart")
     if root then
      local offset=cf:PointToObjectSpace(root.Position)
      if math.abs(offset.X)<=opening*.5+.6 and math.abs(offset.Z)<1.25 and math.abs(offset.Y)<7 then return end
     end
    end
   end
   busy=true
   prompt.ActionText=Locale.t(open and "prompt_close" or "prompt_open")
   m:SetAttribute("Open",open)
   if fxApi and fxApi.playAt then
    fxApi.playAt(jamb.Position, fxApi.SFX.woodChop, open and 1.15 or .92, .32, 1.0)
   end
   for _,v in leaf:GetChildren() do v.CanCollide=false end
   local start=os.clock()
   repeat
    local t=math.clamp((os.clock()-start)/.34,0,1)
    local ease=Tween:GetValue(t,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut)
    if not m.Parent then return end
    leaf:PivotTo(pivot*heading(open and ease or 1-ease))
    if t==1 then break end
    Run.Heartbeat:Wait()
   until false
   if not open then
    for _,v in leaf:GetChildren() do v.CanCollide=v.Name=="Board" end
   end
   busy=false
  end)
 end
 if floors[id] then
  local tile=id=="StoneFloor"
  box("Footing",11.96,1.5,11.96,0,-1.08,0,tile and "685859" or cedar,tile and stone or wood)
  if tile then
   for row=1,4 do for col=1,4 do
    box("Tile",2.98,.4,2.98,(col-2.5)*3,-.2,(row-2.5)*3,(row+col)%2==0 and "b39580" or "c5ac92",stone)
   end end
  else
   for i=1,12 do
    box("Plank",11.98,.4,.984,0,-.2,i-6.5,({"c68c53","d49d62","cc905a"})[i%3+1])
   end
  end
 elseif walls[id] then
  local masonry=id=="StoneWall"
  local mat=masonry and Enum.Material.Brick or Enum.Material.WoodPlanks
  local color=masonry and "b3a08a" or cream
  for _,s in {-1,1} do
   box("Corner",.56,9,.62,5.71*s,4.5,0,oak)
   box("Panel",2.47,8.6,.4,4.24*s,4.3,0,color,mat)
   box("Foot",2.64,.52,.57,4.26*s,.26,0,cedar)
  end
  box("Lintel",11.98,.5,.64,0,8.75,0,cedar)
  box("Header",6.1,1.05,.4,0,7.985,0,color,mat)
  if id=="Door" then
   swing(5.55,7.25,false)
   box("Doorframe",6.4,.36,.75,0,7.56,0,cedar)
   light(C(3.82,6.03,.55))
  else
   box("Dado",6.1,3.2,.4,0,1.6,0,color,mat)
   box("Base",6.1,.52,.57,0,.26,0,cedar)
   for _,x in {-3,0,3} do box("Frame",.23,4.32,.52,x,5.31,0,teal) end
   for _,y in {3.2,5.45,7.46} do box("Sash",6.22,.21,.52,0,y,0,teal) end
   box("Sill",6.72,.27,.89,0,3.05,0,oak)
   local glass=box("Glass",6,4.1,.1,0,5.37,0,"fbe8a4",Enum.Material.Glass)
   glass.Transparency=.68
  end
 elseif id=="Roof" then
  roof(9,6,6,3.4)
 elseif id=="Gate" then
  swing(4.95,2.75,true)
  for _,s in {-1,1} do box("Cap",.64,.24,.9,s*2.71,3.39,0,gold) end
 elseif id=="Fence" then
  for _,s in {-1,1} do
   box("Post",.49,3.9,.49,s*2.73,1.3,0,oak)
   box("Cap",.63,.24,.63,s*2.73,3.36,0,gold)
  end
  for _,y in {1,2.49} do box("Rail",5.94,.56,.27,0,y,0,"d59d63") end
 elseif id=="Supper" or id=="Brunch" then
  -- Two cozy place settings with gentle warm steam above the tea and dishes.
  local function disc(name,x,y,z,width,height,depth,color)
   local p=piece(name,V(height,width,depth),C(x,y,z)*A(0,0,math.pi/2),color,Enum.Material.SmoothPlastic,false)
   p.Shape=Enum.PartType.Cylinder
   return p
  end
  box("Table",5.4,.32,3.7,0,2.6,0,oak)
  box("Runner",2.4,.05,3.74,0,2.79,0,id=="Supper" and "93453c" or "48775d",Enum.Material.Fabric,false)
  for _,s in {-1,1} do
   for _,i in {-1,1} do
    box("Leg",.34,2.52,.34,i*2.32,1.22,s*1.52,cedar)
    box("Stool",.35,1.3,1.38,i*.86,.65,s*3.22,cedar,wood,false)
   end
   piece("Seat",V(2.38,.34,1.83),C(0,1.32,s*3.22)*heading(s==1 and 0 or 2),teal,wood,true,ghost and "Part" or "Seat")
   local plate = disc("Plate",0,2.85,s*1.03,1.58,.09,1.45,cream)
   if id=="Supper" then
    box("Fillet",1.05,.14,.57,0,2.99,s*1.03,"e38361",Enum.Material.SmoothPlastic,false)
    disc("Lemon",.36,3.08,s*1.13,.4,.06,.4,"fee379")
   else
    disc("Egg",0,2.95,s*1.03,1.06,.1,.92,"fffaf0")
    disc("Yolk",.08,3.03,s*1.03,.46,.12,.46,"ffad26")
   end
   disc("Cup",s*1.72,3.06,s*.94,.56,.62,.56,"e4ae78")
   local tea = disc("Tea",s*1.72,3.38,s*.94,.46,.025,.46,"773c2c")
   if not ghost then
    addSteam(tea, 1.8)
    addSteam(plate, 1.2)
   end
  end
  light(C(0,3.26,0))
 elseif id=="Chest" then
  box("Box",3.95,1.75,2.48,0,.875,0,oak)
  local lid=box("Lid",4.05,.48,2.58,0,1.96,0,teal)
  for _,s in {-1,1} do
   box("Band",.33,2.25,2.63,1.47*s,1.13,0,cedar)
   box("Clasp",.54,.68,.22,0,1.64,s*1.29,gold,Enum.Material.Metal)
  end
  if not ghost and onChest then
   local prompt=Instance.new("ProximityPrompt")
   prompt.ObjectText=Locale.t("prompt_chest")
   prompt.ActionText=Locale.t("prompt_share")
   prompt.MaxActivationDistance=8
   prompt.RequiresLineOfSight=false
   prompt.Parent=lid
   prompt.Triggered:Connect(function(p) if live(p,lid.Position,9) then onChest(p) end end)
  end
 elseif id=="Shelter" then
  roof(5,3.5,2.5,1.9)
  for _,s in {-1,1} do
   box("Side",.33,5,5,s*3.3,2.5,0,teal,Enum.Material.WoodPlanks)
   box("Panel",1.7,5,.36,s*2.55,2.5,2.3,cream)
   box("Trim",.28,5,.5,s*1.72,2.5,2.3,oak)
   box("Straw",1.5,.42,1.68,s*2,.21,-.84,"e1ad52",Enum.Material.Grass,false)
  end
  box("Back",6.73,5,.33,0,2.5,-2.32,teal,Enum.Material.WoodPlanks)
  box("Lintel",3.57,1.08,.33,0,4.46,2.3,oak)
  light(C(0,4.38,2.82))
 end
 return m
end

function Build.preview(plan,invalid)
 local m=artwork(plan,true)
 local tint=Color3.fromHex(invalid and "ff5247" or "5bf29f")
 for _,v in m:GetDescendants() do
  if v:IsA("BasePart") then
   v.Anchored=true
   v.CanTouch=false
   v.CanCollide=false
   v.CanQuery=false
   v.CastShadow=false
   v.Transparency=.44
   v.Color=v.Color:Lerp(tint,.72)
  elseif v:IsA("Light") then v.Enabled=false end
 end
 local hl = Instance.new("Highlight")
 hl.DepthMode = Enum.HighlightDepthMode.Occluded
 hl.FillColor = tint
 hl.FillTransparency = .74
 hl.OutlineColor = Color3.fromHex(invalid and "ff847a" or "d4ffe6")
 hl.OutlineTransparency = .08
 hl.Parent = m
 return m
end

function Build.init(callback,clear,fx)
 assert(Run:IsServer())
 onChest,hideWild,fxApi=callback,clear,fx
 local folder=workspace:FindFirstChild("Homestead") or Instance.new("Folder")
 folder.Name="Homestead"
 folder.Parent=workspace
end

local function commit(plan)
 local model=artwork(plan,false)
 model:SetAttribute("Turn",plan.turn)
 if plan.floor then model:SetAttribute("Support",plan.floor:GetPivot().Position) end
 model.Parent=workspace.Homestead
 return model
end

function Build.place(player,id,point,turn)
 assert(Run:IsServer())
 local plan,reason=Build.plan(player,id,point,turn)
 if not plan then return nil,reason end
 local model=commit(plan)
 if hideWild then for flower in plan.flowers do hideWild(flower) end end
 -- Satisfying visual and audible placement feedback (never modifies pivot or save data)
 local flash = Instance.new("Highlight")
 flash.FillColor = Color3.fromHex("ffe8a3")
 flash.OutlineColor = Color3.fromHex("fff6d1")
 flash.FillTransparency = .42
 flash.OutlineTransparency = .15
 flash.Parent = model
 Tween:Create(flash, TweenInfo.new(.34, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
  FillTransparency = 1, OutlineTransparency = 1
 }):Play()
 Debris:AddItem(flash, .4)
 if fxApi then
  local pos = plan.cf.Position
  if fxApi.playAt then
   local isStone = id == "StoneFloor" or id == "StoneWall" or id == "Roof" or id == "Lantern"
   fxApi.playAt(pos, isStone and fxApi.SFX.rockHit or fxApi.SFX.woodChop, isStone and .92 or .82, .52, 1.1)
  end
  if fxApi.burst then
   fxApi.burst(pos + Vector3.yAxis * .6, Color3.fromHex("ffe4a8"), "build", 10)
  end
  if fxApi.ripple then
   fxApi.ripple(pos, Color3.fromHex("ffdf94"), math.min(math.max(plan.w, plan.d) * 1.9, 10), .42)
  end
 end
 return model
end

function Build.remove(player,target)
 assert(Run:IsServer())
 local folder=workspace.Homestead
 if typeof(target)~="Instance" or not target:IsDescendantOf(folder) then return nil,Locale.t("err_aim_built") end
 while target.Parent~=folder do target=target.Parent end
 if not Build.items[target.Name] then return nil,Locale.t("err_aim_built") end
 local pos=target:GetPivot().Position
 if not live(player,pos,24) then return nil,Locale.t("err_closer_recover") end
 if floors[target.Name] then
  for _,child in folder:GetChildren() do
   if child:GetAttribute("Support")==pos then return nil,Locale.t("err_remove_upper") end
  end
 end
 for _,v in target:GetDescendants() do
  if v:IsA("Seat") and v.Occupant then return nil,Locale.t("err_occupied_seat") end
 end
 local id=target.Name
 target:Destroy()
 return id
end

function Build.nearChest(player)
 for _,m in workspace.Homestead:GetChildren() do
  if m.Name=="Chest" and live(player,m:GetPivot().Position,10) then return true end
 end
 return false
end

-- Store only recipe IDs and snapped input coordinates. Recompute heights, occupancy and artwork.
function Build.save()
 assert(Run:IsServer())
 local rows={}
 for _,m in workspace.Homestead:GetChildren() do
  local pos=walls[m.Name] and m:GetAttribute("Support") or m:GetPivot().Position
  table.insert(rows,{m.Name,math.round(pos.X),math.round(pos.Z),m:GetAttribute("Turn")})
 end
 return rows
end

function Build.restore(rows,clearResource)
 assert(Run:IsServer())
 local folder=workspace.Homestead
 if type(rows)~="table" or #rows>limit or #folder:GetChildren()>0 then return false end
 local length=0
 for i,row in rows do
  length+=1
  if type(i)~="number" or i<1 or i%1~=0 or i>#rows or type(row)~="table" or not sizes[row[1]] then return false end
  for n=2,4 do
   local value=row[n]
   if type(value)~="number" or value%1~=0 or math.abs(value)>108 then return false end
  end
  local unit=(floors[row[1]] or rails[row[1]]) and 3 or 1
  if row[2]%unit~=0 or row[3]%unit~=0 or row[4]<0 or row[4]>3 then return false end
 end
 if length~=#rows then return false end
 local hidden={}
 for _,row in rows do
  local plan=compute(nil,row[1],V(row[2],0,row[3]),row[4],hidden)
  if not plan then
   folder:ClearAllChildren()
   return false
  end
  commit(plan)
 end
 if clearResource then for m in hidden do clearResource(m) end end
 return true
end

return Build
