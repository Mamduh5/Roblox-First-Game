local World={}
local players=game.Players
local rs=game.ReplicatedStorage
local book=require(rs.Book)
local Build=require(rs.Build)
local Tools=require(script.Parent.Tools)
local Fields=require(script.Parent.Fields)
local Life=require(script.Parent.Life)
local Save=require(script.Parent.Save)
local event=rs.GardenAction
local bags,shared={},{}
local chest=Instance.new("Folder")
chest.Name="Chest"
local last={}
local online=false
local function ready(p)
 return online and p.Parent==players and p:GetAttribute("Ready")==true
end
local function allow(p)
 local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
 if not ready(p) or not h or h.Health<=0 or os.clock()-(last[p] or -1)<.16 then return false end
 last[p]=os.clock()
 return true
end
local function tell(p,msg) event:FireClient(p,msg) end
local function bag(p) return bags[tostring(p.UserId)] end
local function change(p,id,delta)
 local b=p and bag(p) or shared
 local n=(b[id] or 0)+delta
 if not book.items[id] or n<0 or n>1000000 then return false end
 b[id]=n
 local owner=p or chest
 owner:SetAttribute(id,n)
 return true
end
local function give(p,id,n) return change(p,id,n) end
local function take(p,id,n) return change(p,id,-n) end
local function equip(p,id)
 p:SetAttribute("Equipped",id)
 Tools.equip(p,id)
end
local function transfer(p,id,deposit)
 local from=deposit and bag(p) or shared
 local to=deposit and shared or bag(p)
 if (from[id] or 0)<1 or (to[id] or 0)>=1000000 then return tell(p,"Nothing to move") end
 local d=deposit and -1 or 1
 change(p,id,d)
 change(nil,id,-d)
 tell(p,(deposit and "Shared  •  " or "Took  •  ")..book.label(id))
end
local function craft(p,id)
 local recipe=book.recipes[id]
 if not recipe then return end
 local b=bag(p)
 if (b[id] or 0)>=999999 then return end
 for item,n in recipe do
  if (b[item] or 0)<n then return tell(p,"Need "..(n-(b[item] or 0)).." more "..item) end
 end
 for item,n in recipe do take(p,item,n) end
 local amount=table.find(book.seeds,id) and 2 or 1
 give(p,id,amount)
 tell(p,"Made "..amount.."  •  "..book.label(id))
end
local function act(p,verb,id,point,target,turn)
 if type(verb)~="string" or type(id)~="string" or #id>24 or not allow(p) then return end
 if verb=="Equip" then
  if id=="" then return equip(p,nil) end
  if table.find(book.tools,id) or ((Build.items[id] or table.find(book.seeds,id)) and (bag(p)[id] or 0)>0) then
   equip(p,id)
  else tell(p,"Craft or collect this item first") end
  return
 elseif verb=="Craft" then return craft(p,id)
 elseif verb=="Give" or verb=="Take" then
  if book.items[id] then transfer(p,id,verb=="Give") end
  return
 end
 if verb~="Use" or id~=p:GetAttribute("Equipped") or typeof(point)~="Vector3" or not (point.Magnitude<400) then return end
 if id=="Rod" then return Life.cast(p,point) end
 if Build.items[id] or table.find(book.seeds,id) then
  if (bag(p)[id] or 0)<1 then return tell(p,"Out of "..book.label(id).."  •  open your bag") end
  if Build.items[id] then
   if type(turn)~="number" or turn%1~=0 or turn<0 or turn>3 then return end
   local placed,reason=Build.place(p,id,point,turn)
   if not placed then return tell(p,reason or "Find level open land") end
   take(p,id,1)
   tell(p,"Placed "..book.label(id).."  •  "..bag(p)[id].." left")
  else Fields.plant(p,id,point) end
  if bag(p)[id]==0 then equip(p,nil) end
  return
 end
 if typeof(target)~="Instance" or not target:IsA("Model") or not target:IsDescendantOf(workspace) then return tell(p,"Aim at something in reach") end
 if id=="Hammer" and target:IsDescendantOf(workspace.Homestead) then
  local where=target:GetPivot().Position
  local item,reason=Build.remove(p,target)
  if item then
   Tools.hit(p,where,Color3.fromHex("ffd693"))
   give(p,item,1)
   tell(p,"Recovered  •  "..book.label(item))
  else tell(p,reason or "Remove the upper pieces first") end
  return
 end
 Fields.use(p,target,id)
end

function World.snapshot()
 -- Freeze counts before UpdateAsync yields. A later transfer or salvage
 -- must never change the inventory paired with this set of buildings.
 local inventory={}
 for user,items in bags do inventory[user]=table.clone(items) end
 return {bags=inventory,chest=table.clone(shared),plants=Fields.save(),build=Build.save(),animals=Life.save()}
end
local function validItems(t)
 if type(t)~="table" then return false end
 for id,n in t do
  if not book.items[id] or type(n)~="number" or n%1~=0 or n<0 or n>1000000 then return false end
 end
 return true
end
local function restore(data)
 if not validItems(data.chest) or type(data.bags)~="table" then return false end
 local count=0
 for key,b in data.bags do
  count+=1
  if count>64 or type(key)~="string" or #key>22 or not key:match("^%-?%d+$") or not validItems(b) then return false end
 end
 if not Life.validate(data.animals) or not Build.restore(data.build,Fields.hide) or
  not Fields.restore(data.plants) or not Life.restore(data.animals) then return false end
 bags,shared=data.bags,data.chest
 return true
end
local function join(p)
 if p:GetAttribute("Ready") then return end
 local key=tostring(p.UserId)
 if not bags[key] then
  local count=0
  for _ in bags do count+=1 end
  if count>=64 then return tell(p,"This private home has reached its guest limit") end
  bags[key]=table.clone(book.starter)
 end
 for id,n in bags[key] do p:SetAttribute(id,n) end
 p.CharacterAdded:Connect(function() p:SetAttribute("Equipped",nil) end)
 p:SetAttribute("Ready",true)
end
function World.start()
 workspace:SetAttribute("Journal","Opening home…")
 local icons=Tools.icons()
 icons.Name="Icons"
 icons.Parent=rs
 local api={give=give,take=take,tell=tell,ready=ready,allow=allow,hit=Tools.hit}
 Build.init(function(p) if ready(p) then event:FireClient(p,"OpenChest") end end,Fields.hide)
 Fields.start(api)
 Life.start(api)
 Save.open(World.snapshot,restore)
 for id,n in shared do chest:SetAttribute(id,n) end
 chest.Parent=rs
 online=true
 players.PlayerAdded:Connect(join)
 players.PlayerRemoving:Connect(function(p) last[p]=nil end)
 for _,p in players:GetPlayers() do join(p) end
 event.OnServerEvent:Connect(act)
end
return World
