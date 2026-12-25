-- Execute in Edit on an unsaved local clone only. Poll workspace:GetAttribute("OLWResult").
assert(game.PlaceId==0 and game.GameId==0 and game:GetService("RunService"):IsEdit())
assert(game.ServerScriptService:FindFirstChild("Gardener") and not game.ServerScriptService:FindFirstChild("OLWTest"))
local function install(kind,parent,source)
 local s=Instance.new(kind)
 s.Name="OLWTest"
 s.Source=source
 s.Parent=parent
 return s
end
local server=install("Script",game.ServerScriptService,[==[
if not game:GetService("RunService"):IsStudio() or game.PlaceId~=0 then return end
local studio=game:GetService("StudioTestService")
local tests=game:GetService("TestService")
local players=game.Players
local gate=Instance.new("RemoteEvent")
gate.Name="CheckGate"
gate.Parent=game.ReplicatedStorage
local result={status="FAIL",clients={},phase="join"}
local finished=false
local function finish()
 if finished then return end
 finished=true
 local ok,value=pcall(function()
  local snapshot=require(game.ServerScriptService.World).snapshot()
  return game:GetService("HttpService"):JSONEncode(snapshot)
 end)
 if ok then result.snapshot=value else result.error=tostring(value) result.status="FAIL" end
 studio:EndTest(result)
end
task.delay(310,finish)
local reports=0
gate.OnServerEvent:Connect(function(p,step,report)
 if typeof(step)=="number" then
  p:SetAttribute("TestStep",step) result[p.Name]=step
 elseif step=="done" and not result.clients[p.Name] then
  result.clients[p.Name]=report
  reports+=1
  if report.status~="PASS" then finish()
  elseif reports==2 then result.status="PASS" result.phase="complete" finish() end
 end
end)
local function run()
 repeat task.wait(.25) until #players:GetPlayers()==2
 local pair=players:GetPlayers()
 result.phase="spawn and respawn"
 local function healthy(p,old)
  local c=p.Character
  local h=c and c:FindFirstChildOfClass("Humanoid")
  return c~=old and h and h.Health>0 and c:FindFirstChild("HumanoidRootPart")
 end
 local function spawnCheck()
  local old={}
  for i,p in pair do
   repeat task.wait(.1) until healthy(p)
   old[i]=p.Character
   p.Character.Humanoid.Health=0
  end
  for i,p in pair do
   repeat task.wait(.1) until healthy(p,old[i])
   p:SetAttribute("First",i==1)
  end
 end
 if tests.Enabled then
  local test=tests:RegisterTest("OLW respawn",spawnCheck,{TimeoutSec=40})
  result.native=tostring(tests:RunTestsAsync({TestId=test.TestId}).Status)
  assert(result.native==tostring(Enum.TestRunStatus.Pass),result.native)
 else
  result.native="SKIP disabled"
  spawnCheck()
 end
 result.phase="client gameplay"
 gate:SetAttribute("Ready",true)
end
local ok,err=pcall(run)
if not ok then result.error=tostring(err) finish() end
]==])
local client=install("LocalScript",game.StarterPlayer.StarterPlayerScripts,[==[
if not game:GetService("RunService"):IsStudio() or game.PlaceId~=0 then return end
local p=game.Players.LocalPlayer
local u=game:GetService("UserInputService")
local v=u:CreateVirtualInput()
local g=p.PlayerGui:WaitForChild("FieldBook")
local cam=workspace.CurrentCamera
local function waitFor(fn,t)
 local stop=os.clock()+(t or 5)
 repeat task.wait(.08) until fn() or os.clock()>stop
 return fn()
end
local function key(k)
 v:SendKey(true,Enum.KeyCode[k],false)
 task.wait(.085)
 v:SendKey(false,Enum.KeyCode[k],false)
 task.wait(.32)
end
local function click(pos)
 v:SendMousePosition(pos)
 task.wait(.17)
 v:SendMouseButton(pos,Enum.UserInputType.MouseButton1,true,0)
 task.wait(.08)
 v:SendMouseButton(pos,Enum.UserInputType.MouseButton1,false,0)
 task.wait(.37)
end
local function button(path)
 local b=g
 for n in path:gmatch("[^.]+") do b=assert(b:FindFirstChild(n),path.." missing "..n) end
 if b.Parent:IsA("ScrollingFrame") then
  local list=b.Parent
  if b.AbsolutePosition.Y<list.AbsolutePosition.Y or b.AbsolutePosition.Y+b.AbsoluteSize.Y>list.AbsolutePosition.Y+list.AbsoluteSize.Y then
   list.CanvasPosition=Vector2.new(0,b.Position.Y.Offset-60)
   task.wait(.2)
  end
 end
 local pos=b.AbsolutePosition+b.AbsoluteSize*.5+game:GetService("GuiService"):GetGuiInset()
 click(pos)
end
local V=Vector3.new
local function walk(x,z)
 cam.CameraType=Enum.CameraType.Custom
 local h=p.Character.Humanoid
 local root=p.Character.HumanoidRootPart
 local point=V(x,root.Position.Y,z)
 h:MoveTo(point)
 local ok=h.MoveToFinished:Wait()
 if not ok then h.Jump=true task.wait(.8) h:MoveTo(point) ok=h.MoveToFinished:Wait() end
 assert(ok or ((root.Position-point)*V(1,0,1)).Magnitude<2.5,"walk "..x..","..z)
 task.wait(.35)
end
local function aim(pt,offset)
 cam=workspace.CurrentCamera
 cam.CameraType=Enum.CameraType.Scriptable
 cam.CFrame=CFrame.lookAt(pt+offset,pt)
 task.wait(.26)
 local pt2=cam:WorldToViewportPoint(pt)
 local pos=Vector2.new(pt2.X,pt2.Y)
 v:SendMousePosition(pos)
 task.wait(.2)
 return pos
end
local trace={}
local function hit(pt,offset)
 local pos=aim(pt,offset)
 local ray=cam:ViewportPointToRay(pos.X,pos.Y)
 local h=workspace:Raycast(ray.Origin,ray.Direction*120)
 table.insert(trace,{expected=tostring(pt),mouse=tostring(u:GetMouseLocation()),origin=tostring(ray.Origin),actual=h and h.Instance:GetFullName(),hint=g.Hint.Text})
 click(pos)
end
local function status()
 return {p:GetAttributes(),g.Toast.Text,g.Hint.Text,g.Pack.Visible,tostring(u:GetMouseLocation())}
end
local function make(id,n,useNow)
 if not g.Pack.Visible then button("Belt.Craft") else button("Pack.Make") end
 button("Pack.List."..id)
 for i=1,n do button("Pack.Details.Craft") end
 if useNow then button("Pack.Details.Use") end
end
local function qty(id) return p:GetAttribute(id) or 0 end
local function share(id,verb,n)
 if not g.Pack.Visible then button("Belt.Bag") end
 button("Pack.Share")
 button("Pack.List."..id)
 for i=1,n do button("Pack.Details."..verb) end
 button("Pack.Close")
end
local function equipItem(id)
 if not g.Pack.Visible then button("Belt.Bag") else button("Pack.Bag") end
 button("Pack.List."..id)
 button("Pack.Details.Use")
end
local overhead=V(1,18,5)
local function buildAt(x,z)
 hit(V(x,.45,z),overhead)
end
local rs=game.ReplicatedStorage
local players=game.Players
local gate=rs:WaitForChild("CheckGate")
local report={passed={},status="FAIL"}
local function add(s) table.insert(report.passed,s) end
local function run()
 assert(waitFor(function() return gate:GetAttribute("Ready") and p:GetAttribute("Ready") and p:GetAttribute("First")~=nil and #players:GetPlayers()==2 end,185),"join")
 local pair=players:GetPlayers()
 local peer=pair[1]==p and pair[2] or pair[1]
 local one=p:GetAttribute("First")
 report.role=one and "builder" or "grower"
 local function sync(step)
  gate:FireServer(step)
  assert(waitFor(function() return (peer:GetAttribute("TestStep") or 0)>=step end,100),"peer "..step)
 end
 local homes=workspace:WaitForChild("Homestead")
 local function count(id)
  local n=0
  for _,m in homes:GetChildren() do if m.Name==id then n+=1 end end
  return n
 end
 local function nearby(id,x,z)
  for _,m in workspace:GetDescendants() do
   local a=m:GetAttribute("Base")
   if typeof(a)=="Vector3" and m:GetAttribute("Resource")==id and (a-V(x,0,z)).Magnitude<1.4 then return m end
  end
 end
 sync(1)
 task.wait(2)
 assert(peer.Character and peer.Character:FindFirstChild("HumanoidRootPart"),"avatar")
 local tree=assert(nearby("Axe",-24,21),"tree before")
 local stone=assert(nearby("Pick",-19,14),"rock before")
 assert(qty("Wood")==2 and qty("Stone")==2,"starter")
 add("Both avatars and resources present")
 sync(2)
 if one then
  button("Belt.Axe")
walk(-12,18) walk(-15,21)
for i=1,2 do hit(V(-24,2,21),V(14,6,5)) end
assert(qty("Wood")==26,"chop "..g.Toast.Text)
button("Belt.Pick")
for i=1,2 do hit(V(-19,.6,14),V(3,12,6)) end
assert(qty("Stone")==16,"mine "..g.Toast.Text)

  add("2 axe hits +24 wood, 2 pick hits +14 stone")
  make("Floor",1,true)
assert(qty("Floor")==1 and qty("Wood")==22 and qty("Stone")==15,"floor cost")
buildAt(-24,24)
assert(qty("Floor")==0 and workspace.Homestead:FindFirstChild("Floor"),"floor placement "..g.Toast.Text)

  add("Floor consumed 4 wood + 1 stone, placed 1/1")
  share("Wood","Give",2)
  assert(qty("Wood")==20,"wood deposit")
 else
  walk(-6,19)
  button("Belt.Sickle")
  local herb=assert(nearby("Sickle",-12.3,19.8),"wildflower")
  hit(herb:GetBoundingBox().Position,V(1,9,1))
  assert(qty("PumpkinSeed")==4 and qty("Flower")==1,"gather")
  add("Wildflower to seeds")
  walk(-5,19)
equipItem("PumpkinSeed")
hit(V(-5.5,.2,13),V(-3,11,3))
assert(qty("PumpkinSeed")==3,"plant "..g.Toast.Text)
button("Belt.Can")
hit(V(-5.5,.4,13),V(-3,11,3))
assert(waitFor(function() return workspace.Growing:FindFirstChild("Pumpkin") and workspace.Growing.Pumpkin:GetAttribute("Stage")==4 end,12),"growth "..g.Toast.Text)
button("Belt.Sickle")
hit(V(-5.5,1,13),V(-3,11,3))
assert(qty("Pumpkin")==3 and qty("PumpkinSeed")==5,"harvest "..g.Toast.Text)

  add("Bed planted, watered, grew to stage 4, harvested 3 pumpkins and 2 seeds")
  share("Pumpkin","Give",2)
  assert(qty("Pumpkin")==1,"crop deposit")
 end
 sync(3)
 assert(count("Floor")==1 and not tree.Parent and not stone.Parent,"shared clearing")
 assert(rs.Chest:GetAttribute("Wood")==2 and rs.Chest:GetAttribute("Pumpkin")==2,"chest")
 add("Saw clearing, shared floor, 2 wood + 2 pumpkin in chest")
 sync(4)
 if one then
  share("Pumpkin","Take",1)
  assert(qty("Pumpkin")==1,"take crop")
  make("Wall",3,true)
  assert(qty("Wall")==3 and qty("Wood")==11,"3 wall cost")
  buildAt(-28,24) buildAt(-24,28) buildAt(-24,20)
  assert(qty("Wall")==0 and count("Wall")==3,"walls")
  make("Roof",1,true)
  key("R") buildAt(-24,24)
  assert(qty("Wood")==7 and qty("Stone")==13 and qty("Roof")==0 and homes.Roof:GetAttribute("Turn")==1,"rotated roof")
  add("Took pumpkin, crafted 3 walls and a rotated roof, spent 13 wood + 2 stone")
  walk(-13,17)
 else
  share("Wood","Take",2)
  assert(qty("Wood")==4,"withdraw wood")
  walk(-11,23)
  make("Door",1,true)
  assert(qty("Door")==1 and qty("Wood")==0,"door cost")
  buildAt(-20,24)
  assert(qty("Door")==0 and count("Door")==1,"door")
  add("Used shared wood in 4-wood doorway, placed on existing floor")
 end
 sync(5)
 assert(count("Door")==1 and count("Wall")==3 and count("Roof")==1,"shared cabin")
 if not one then
  walk(-15,24)
  aim(V(-18,3,25),V(11,4,3))
  key("E")
  assert(waitFor(function() return homes.Door:GetAttribute("Open") end),"open door")
  task.wait(.55)
  walk(-23,24)
 end
 sync(6)
 local visitor=(one and peer or p).Character:GetPivot().Position
 assert(homes.Door:GetAttribute("Open") and math.abs(visitor.X+24)<3 and math.abs(visitor.Z-24)<4,"entry")
 add("Both observed completed cabin, open door and grower inside")
 sync(7)
 if one then
  walk(-27,9) walk(-38,6) walk(-50,5)
  button("Belt.Rod")
  hit(V(-61,0,5),V(17,9,7))
  assert(waitFor(function() return p:GetAttribute("Fishing")=="Bite" end,12),"cast "..g.Toast.Text)
  click(cam.ViewportSize*.5)
  assert(waitFor(function() return qty("Fish")==1 end,5),"reel")
  add("Cast, bite and reel yielded +1 fish")
  walk(-37,6) walk(-32,13)
  equipItem("WheatSeed")
  hit(V(-32,0,18),V(2,12,3))
  button("Belt.Can")
  hit(V(-32,.4,18),V(2,12,3))
  assert(waitFor(function() return workspace.Growing:FindFirstChild("Wheat") and workspace.Growing.Wheat:GetAttribute("Stage")==4 end,12),"free wheat")
  add("Planted and grew wheat off plot")
 else
  walk(-14,24) walk(-15,27)
  local pet=workspace.Friends.Clover
  aim(pet.Handle.Position,V(7,6,5))
  key("F")
  assert(waitFor(function() return pet:GetAttribute("Befriended") and qty("Pumpkin")==0 and qty("Flower")==2 end),"feed "..g.Toast.Text)
  task.wait(1.6) key("Q")
  assert(waitFor(function() return pet:GetAttribute("Following")==p.UserId end),"follow")
  local start=pet.Handle.Position
  walk(-11,31) walk(-10,37)
  assert(waitFor(function() return (pet.Handle.Position-start).Magnitude>2 end,6),"pet walk "..tostring(start).." to "..tostring(pet.Handle.Position))
  task.wait(1.5)
  aim(pet.Handle.Position,V(7,6,5))
  key("Q")
  assert(waitFor(function() return not pet:GetAttribute("Following") end),"stay")
  add("Harvest fed Clover, earned a flower, followed then stayed")
 end
 sync(8)
 assert(workspace.Friends.Clover:GetAttribute("Befriended") and workspace.Growing.Wheat:GetAttribute("Stage")==4,"shared farm")
 if one then
  make("Lantern",1,true)
  buildAt(-31,13)
  assert(count("Lantern")==1,"lantern")
 end
 sync(9)
 assert(count("Lantern")==1,"shared lantern")
 sync(10)
 if one then
  button("Belt.Hammer")
  hit(V(-31,1,13),V(5,8,4))
  assert(count("Lantern")==0 and qty("Lantern")==1,"recover")
  equipItem("Lantern") buildAt(-31,13)
  assert(qty("Lantern")==0 and count("Lantern")==1,"reuse")
  add("Built, reclaimed and reused lantern")
 end
 sync(11)
 if one then walk(-34,33) else walk(-22,37) end
 walk(-50,one and 46 or 42)
 walk(-59,one and 64 or 66)
 walk(-68,one and 62 or 65)
 aim(V(-72,31,65),V(10,4,2))
 cam.CameraType=Enum.CameraType.Custom
 task.wait(.5) key("E")
 assert(waitFor(function() return g.Letter.Visible and cam.CameraType==Enum.CameraType.Scriptable end),"letter")
 button("Letter")
 assert(not g.Letter.Visible and cam.CameraType==Enum.CameraType.Custom,"fold")
 add("Sunset Hill letter opened and folded")
 sync(12)
 report.inventory=p:GetAttributes()
end
local ok,err=pcall(run)
if ok then report.status="PASS" else
 report.error=tostring(err)
 report.trace=trace report.observed=status()
 report.observed[4]=tostring(report.observed[4])
 report.position=tostring(p.Character and p.Character:GetPivot().Position)
end
gate:FireServer("done",report)
]==])
workspace:SetAttribute("OLWResult","RUNNING")
task.spawn(function()
 local ok,data=pcall(function()
  return game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2,{})
 end)
 server:Destroy()
 client:Destroy()
 if not ok or type(data)~="table" then data={status="FAIL",error=tostring(data)} end
 workspace:SetAttribute("OLWResult",game:GetService("HttpService"):JSONEncode(data))
end)
return "RUNNING"
