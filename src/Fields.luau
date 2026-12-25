local Fields={}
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
 m.Parent=nil
 a.hits=0
 m:SetAttribute("Hits",0)
 local function returnToWorld()
  local filter=OverlapParams.new()
  filter.FilterType=Enum.RaycastFilterType.Include
  filter.FilterDescendantsInstances={workspace.Homestead,garden}
  if #workspace:GetPartBoundsInBox(CFrame.new(a.point+Vector3.yAxis*3),Vector3.new(4,8,4),filter)>0 then
   task.delay(20,returnToWorld)
  else m.Parent=a.parent end
 end
 task.delay(a.tool=="Sickle" and 42 or 105,returnToWorld)
end
Fields.hide=hide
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
   wild[m]={tool=tool,point=hit.Position,parent=folder,hits=0}
   m:SetAttribute("Resource",tool)
   m:SetAttribute("Base",hit.Position)
  end
 end
 -- The old beds remain usable through the same seed stock as free planting.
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
 prompt.ObjectText=name prompt.MaxActivationDistance=7 prompt.RequiresLineOfSight=false
 prompt.UIOffset=Vector2.new(0,-66) prompt.Parent=at
 return prompt
end

local function grow(name,point,initial)
 local spec=seeds[name]
 local m=Instance.new("Model") m.Name=name
 local soil=Instance.new("Part")
 soil.Name="Roots" soil.Anchored=true soil.CanCollide=false soil.Shape=Enum.PartType.Cylinder
 soil.Size=Vector3.new(.14,1.75,1.75) soil.CFrame=CFrame.new(point)*CFrame.Angles(0,0,math.pi/2)
 soil.Color=Color3.fromHex("935833") soil.Material=Enum.Material.Ground soil.Parent=m
 local plant=storage[spec[1]]:Clone()
 plant.Name="Plant" plant.Parent=m
 if name=="Daisy" then plant.Petals.Color=Color3.fromHex(({"ff748b","fff1c2","d298ff"})[math.random(3)]) end
 if name=="Cherry" then for _,o in plant:GetDescendants() do if o.Name=="Leaves" then o.Color=Color3.fromHex("f398a4") end end end
 if spec[3]>=3.5 then plant:SetAttribute("Canopy",true) end
 local scale=plant:GetScale()*spec[2]/plant:GetExtentsSize().Y
 local angle=CFrame.Angles(0,math.random()*6.28,0)
 local function stage(n,f)
  m:SetAttribute("Stage",n)
  plant:ScaleTo(scale*f)
  local b,size=plant:GetBoundingBox()
  plant:PivotTo(CFrame.new(point+Vector3.yAxis*(size.Y*.5-.06))*angle*b:ToObjectSpace(plant:GetPivot()))
 end
 local prompt=promptAt(soil,name,Vector3.new(1.2,0,0))

 local a={point=point,radius=spec[3],hits=0}
 active[m]=a
 count+=1
 m:SetAttribute("Base",point)
 m:SetAttribute("Crop",true)
 local tree=spec[3]>3
 local function mature()
  stage(4,1)
  prompt.ActionText="Harvest"
  prompt.Enabled=not tree
  if tree then m:SetAttribute("Resource","Axe") end
 end
 local function water()
  prompt.Enabled=false
  soil.Color=Color3.fromHex("503326")
  if initial==3 then
   stage(3,.72)
   task.delay(tree and 7.5 or 3,function() if active[m] then mature() end end)
   return
  end
  stage(2,.45)
  task.delay(2.5,function()
   if active[m] then stage(3,.72) end
  end)
  task.delay(tree and 10 or 5.5,function() if active[m] then mature() end end)
 end
 function a.use(p,tool)
  if not active[m] or not near(p,point,13) then return end
  local n=m:GetAttribute("Stage")
  if n==1 and (not tool or tool=="Can") then
   water()
   if p:GetAttribute("Equipped")=="Can" then api.hit(p,point,Color3.fromRGB(118,220,255)) end
   api.tell(p,name.." watered  •  growing")
  elseif n==4 and not tree and (not tool or tool=="Sickle") then
   erase(m)
   local item=(name=="Daisy" or name=="Sunflower") and "Flower" or name
   api.give(p,item,3)
   api.give(p,name.."Seed",2)
   if p:GetAttribute("Equipped")=="Sickle" then api.hit(p,point,Color3.fromRGB(255,208,77)) end
   api.tell(p,"+3 "..item.."   +2 "..name.." seeds")
  else api.tell(p,n==1 and "Water this first" or n==4 and (tree and "Use your axe" or "Use Gather") or "Still growing") end
 end
 prompt.ActionText="Water"
 prompt.Triggered:Connect(function(p)
  if prompt.Enabled and api.allow(p) and near(p,point,8) then a.use(p) end
 end)
 stage(1,.25)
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
 local params=OverlapParams.new()
 params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances={workspace.Baseplate,workspace.Terrain,workspace.Friends}
 local high=radius>=3.5 and 14 or 3
 if #workspace:GetPartBoundsInBox(CFrame.new(point+Vector3.yAxis*(high*.5-.25)),Vector3.new(radius*2,high+.8,radius*2),params)>0 then return end
 return point
end
function Fields.plant(p,id,target)
 local name=id:sub(1,-5)
 if not seeds[name] or count>=80 then return api.tell(p,"Harvest or remove a plant first") end
 local point=site(target,name)
 if not point or not near(p,point,18) then return api.tell(p,"Try a clear patch of nearby grass or a garden bed") end
 for _,a in active do if (point-a.point).Magnitude<a.radius+seeds[name][3] then return api.tell(p,"Leave more space between plants") end end
 if api.take(p,id,1) then
  grow(name,point,1)
  api.tell(p,"Planted "..name.."  •  water with E or the can")
 end
end
function Fields.use(p,m,tool)
 local a=active[m] or wild[m]
 if not a or not m:IsDescendantOf(workspace) then return api.tell(p,"Aim at a highlighted resource") end
 if not near(p,a.point,15) then return api.tell(p,"Walk closer to the base") end
 if active[m] then
  if tool=="Hammer" then
   api.give(p,m.Name.."Seed",1)
   erase(m)
   return api.tell(p,"Seed recovered")
  end
  if not m:GetAttribute("Resource") then return a.use(p,tool) end
 end
 if tool~=m:GetAttribute("Resource") then return api.tell(p,"Try the "..m:GetAttribute("Resource")) end
 local wood=tool=="Axe"
 api.hit(p,a.point+Vector3.yAxis*(wood and 2 or 1),wood and Color3.fromRGB(207,147,75) or Color3.fromRGB(255,223,158))
 if tool=="Sickle" then
  local kind=m.Name
  hide(m)
  api.give(p,"Flower",1)
  local seed=if kind=="Sunflower" then "SunflowerSeed" elseif kind=="Wheat" then "WheatSeed" else "PumpkinSeed"
  api.give(p,seed,2)
  api.give(p,"WheatSeed",1)
  return api.tell(p,"+1 flower   +2 "..seed:gsub("Seed","").." seeds   +1 wheat seed")
 end
 a.hits+=1
 m:SetAttribute("Hits",a.hits)
 if a.hits<2 then return api.tell(p,"One more hit  •  "..(wood and "Timber" or "Stone")) end
 local seed=(m.Name=="Pine" and "PineSeed" or "CherrySeed")
 if active[m] then erase(m) else hide(m) end
 if wood then
  api.give(p,"Wood",24)
  api.give(p,seed,2)
  api.tell(p,"+24 wood   +2 "..seed:gsub("Seed","").." seeds")
 else api.give(p,"Stone",14) api.tell(p,"+14 stone") end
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
