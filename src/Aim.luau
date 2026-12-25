local player=game.Players.LocalPlayer
local rs=game.ReplicatedStorage
local Build=require(rs.Build)
local book=require(rs.Book)
local Aim={}
local glow=Instance.new("Highlight")
glow.DepthMode=Enum.HighlightDepthMode.Occluded
glow.OutlineColor=Color3.fromHex("ffe69f")
glow.FillColor=Color3.fromHex("ffcc66")
glow.FillTransparency=.8
glow.Enabled=false
glow.Parent=player.PlayerGui
local preview,key
local function clear()
 if preview then preview:Destroy() preview=nil end
 key=nil
end
function Aim.clear()
 glow.Enabled=false
 glow.Adornee=nil
 clear()
end
local function raycast(pos,touch,id)
 local cam=workspace.CurrentCamera
 -- GetMouseLocation and TouchTapInWorld both report full viewport pixels.
 local ray=cam:ViewportPointToRay(pos.X,pos.Y)
 local params=RaycastParams.new()
 if id=="Can" then
  params.FilterType=Enum.RaycastFilterType.Include
  params.FilterDescendantsInstances={workspace.Growing,workspace.Terrain,workspace.Baseplate}
 elseif Build.items[id] or table.find(book.seeds,id) or id=="Rod" then
  params.FilterType=Enum.RaycastFilterType.Include
  local list={workspace.Terrain,workspace.Baseplate}
  if id=="Rod" then table.insert(list,workspace["Lily Pond"])
  elseif not Build.items[id] then table.insert(list,workspace.Garden)
  elseif id~="Floor" and id~="StoneFloor" then
   for _,m in workspace.Homestead:GetChildren() do
    if m.Name=="Floor" or m.Name=="StoneFloor" then table.insert(list,m) end
   end
  end
  params.FilterDescendantsInstances=list
 else
  params.FilterDescendantsInstances={cam,player.Character}
 end
 local hit=workspace:Raycast(ray.Origin,ray.Direction*260,params)
 if id=="Pick" or id=="Axe" or id=="Sickle" or id=="Can" or id=="Hammer" then
  local first=hit
  -- Ignore competing foliage rather than making players clear petals to reach stone.
  for _=1,8 do
   if not hit then break end
   local part=hit.Instance
   while part and part~=workspace and not part:GetAttribute("Resource") and not part:GetAttribute("Crop") do part=part.Parent end
   if not part or part==workspace or part:GetAttribute("Resource")==id or part:GetAttribute("Crop") then break end
   params:AddToFilter(part)
   hit=workspace:Raycast(ray.Origin,ray.Direction*260,params)
  end
  if hit and (hit.Instance==workspace.Terrain or hit.Instance==workspace.Baseplate) then
   local best,limit=nil,1.8
   for _,item in workspace:GetPartBoundsInRadius(hit.Position,2.5) do
    local m=item
    while m and m~=workspace and not m:GetAttribute("Base") do m=m.Parent end
    if m and m~=workspace and (m:GetAttribute("Resource")==id or m:GetAttribute("Crop") and id=="Can") then
     local d=(m:GetAttribute("Base")-hit.Position).Magnitude
     if d<limit then best=m limit=d end
    end
   end
   if best then return {Instance=best,Position=best:GetAttribute("Base")} end
   return first
  end
 end
 return hit
end
function Aim.update(pos,touch,id,turn)
 Aim.last=nil
 glow.Enabled=false
 local hit=raycast(pos,touch,id)
 if not hit then clear() return "Aim at the ground" end
 local point=hit.Position
 if Build.items[id] then
  local plan,reason,invalid=Build.plan(player,id,point,turn)
  local show=plan or invalid
  local k=show and (id..tostring(show.key)..tostring(show.cf)..tostring(not plan))
  if key~=k then
   clear()
   if show then
    key=k
    preview=Build.preview(show,not plan)
    preview.Parent=workspace.CurrentCamera
   end
  end
  if plan then Aim.last={id,point,nil,turn} end
  return plan and ("Place "..book.label(id).."   ·   R to turn") or reason or "Find clear land"
 end
 clear()
 local target=hit.Instance
 if id=="Rod" or table.find(book.seeds,id) then
  Aim.last={id,point,nil,turn}
  return book.tips[id]
 end
 if id=="Hammer" and target:IsDescendantOf(workspace.Homestead) then
  while target.Parent~=workspace.Homestead do target=target.Parent end
 else
  while target and target~=workspace and not target:GetAttribute("Resource") and not target:GetAttribute("Crop") do target=target.Parent end
  if not target or target==workspace then return book.tips[id] end
 end
 local base=target:GetAttribute("Base") or point
 local c=player.Character
 local crop=target:GetAttribute("Crop")
 local resource=target:GetAttribute("Resource")
 local reach=if crop then (id=="Hammer" or resource) and 15 or 13 elseif id=="Hammer" then 24 else 15
 local close=c and (c:GetPivot().Position-base).Magnitude<=reach
 if crop and not resource then
  local stage=target:GetAttribute("Stage")
  resource=if stage==1 then "Can" elseif stage==4 then "Sickle" else "Growing"
 end
 local correct=not resource or resource==id or (id=="Hammer" and crop)
 glow.Adornee=target
 glow.Enabled=true
 glow.OutlineColor=Color3.fromHex(close and correct and "fff2a5" or "ee9364")
 if not close then return "Move closer" end
 if resource=="Growing" and id~="Hammer" then return "Still growing" end
 if not correct then return "Try "..book.label(resource) end
 Aim.last={id,point,target,turn}
 if id=="Hammer" then return "Reclaim  ·  "..book.label(target.Name) end
 if id=="Axe" or id=="Pick" then
  return (id=="Axe" and "Chop tree" or "Break stone").."   ·   "..((target:GetAttribute("Hits") or 0)+1).." / 2"
 end
 return target:GetAttribute("Crop") and target.Name or "Gather seeds"
end
return Aim
