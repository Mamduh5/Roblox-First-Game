-- Targeting, highlights, smooth placement previews and contextual Thai prompts.
local player=game.Players.LocalPlayer
local rs=game.ReplicatedStorage
local Locale=require(rs:WaitForChild("Locale"))
local Build=require(rs:WaitForChild("Build"))
local book=require(rs:WaitForChild("Book"))
local Aim={}
Aim.state="idle"

local glow=Instance.new("Highlight")
glow.DepthMode=Enum.HighlightDepthMode.Occluded
glow.OutlineColor=Color3.fromHex("ffe69f")
glow.FillColor=Color3.fromHex("ffcc66")
glow.FillTransparency=.78
glow.Enabled=false
glow.Parent=player:WaitForChild("PlayerGui")

local preview, previewId, previewInvalid

local function clearPreview()
 if preview then preview:Destroy() preview=nil end
 previewId=nil
 previewInvalid=nil
end

function Aim.clear()
 glow.Enabled=false
 glow.Adornee=nil
 Aim.last=nil
 Aim.state="idle"
 clearPreview()
end

local function raycast(pos,touch,id)
 local cam=workspace.CurrentCamera
 if not cam then return nil end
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
  local exclude={cam,player.Character}
  local fx=workspace:FindFirstChild("Effects")
  if fx then table.insert(exclude, fx) end
  params.FilterDescendantsInstances=exclude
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
   local best,limit=nil,2.6
   for _,item in workspace:GetPartBoundsInRadius(hit.Position,3.2) do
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
 Aim.state="idle"
 glow.Enabled=false
 local hit=raycast(pos,touch,id)
 if not hit then
  clearPreview()
  return Locale.t("aim_ground")
 end
 local point=hit.Position
 if Build.items[id] then
  local plan,reason,invalid=Build.plan(player,id,point,turn)
  local show=plan or invalid
  local isInvalid = not plan
  if show then
   if not preview or previewId ~= id or previewInvalid ~= isInvalid then
    clearPreview()
    preview = Build.preview(show, isInvalid)
    previewId = id
    previewInvalid = isInvalid
    preview.Parent = workspace.CurrentCamera
   else
    local cur = preview:GetPivot()
    if (cur.Position - show.cf.Position).Magnitude > 16 then
     preview:PivotTo(show.cf)
    else
     preview:PivotTo(cur:Lerp(show.cf, .52))
    end
   end
  else
   clearPreview()
  end
  if plan then
   Aim.last={id,point,nil,turn}
   Aim.state="build_ok"
   return touch and Locale.t("place_ready_touch") or Locale.t("place_ready", book.label(id))
  else
   Aim.state="build_bad"
   return reason or Locale.t("err_open_grass")
  end
 end
 clearPreview()
 local target=hit.Instance
 if id=="Rod" or table.find(book.seeds,id) then
  Aim.last={id,point,nil,turn}
  Aim.state="ready"
  return book.tip(id)
 end
 if id=="Hammer" and target:IsDescendantOf(workspace.Homestead) then
  while target.Parent~=workspace.Homestead do target=target.Parent end
 else
  while target and target~=workspace and not target:GetAttribute("Resource") and not target:GetAttribute("Crop") do target=target.Parent end
  if not target or target==workspace then return book.tip(id) end
 end
 local base=target:GetAttribute("Base") or point
 local c=player.Character
 local crop=target:GetAttribute("Crop")
 local resource=target:GetAttribute("Resource")
 local reach=if crop then (id=="Hammer" or resource) and 17 or 15 elseif id=="Hammer" then 24 else 17
 local close=c and (c:GetPivot().Position-base).Magnitude<=reach
 local stage=crop and target:GetAttribute("Stage") or nil
 if crop and not resource then
  resource=if stage==1 then "Can" elseif stage==4 then "Sickle" else "Growing"
 end
 local correct=not resource or resource==id or (id=="Hammer" and crop)
 glow.Adornee=target
 glow.Enabled=true
 if close and correct then
  glow.OutlineColor=Color3.fromHex(id=="Hammer" and "ffc457" or "fff2a5")
  glow.FillColor=Color3.fromHex(id=="Hammer" and "ffaa3b" or "ffd266")
 else
  glow.OutlineColor=Color3.fromHex("f28d68")
  glow.FillColor=Color3.fromHex("e87254")
 end
 if not close then
  Aim.state="warn"
  return Locale.t("move_closer")
 end
 if resource=="Growing" and id~="Hammer" then
  Aim.state="warn"
  return Locale.t("still_growing", Locale.name(target.Name), stage or 2)
 end
 if not correct then
  Aim.state="warn"
  return Locale.t("try_tool", book.label(resource))
 end
 Aim.last={id,point,target,turn}
 Aim.state="ready"
 if id=="Hammer" then
  return Locale.t("reclaim_hint", book.label(target.Name))
 end
 if id=="Axe" then
  return Locale.t("chop_hint", (target:GetAttribute("Hits") or 0)+1)
 elseif id=="Pick" then
  return Locale.t("mine_hint", (target:GetAttribute("Hits") or 0)+1)
 end
 if crop then
  if stage == 1 then return Locale.t("need_water_hint", Locale.name(target.Name))
  elseif stage == 4 then return Locale.t("ripe_hint", Locale.name(target.Name)) end
  return Locale.name(target.Name)
 end
 return Locale.t("gather_hint")
end

return Aim
