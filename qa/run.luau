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
 studio:EndTest(result)
end
task.delay(210,finish)
local reports=0
gate.OnServerEvent:Connect(function(p,step,report)
 if typeof(step)=="number" then
  p:SetAttribute("Gate",step)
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
local P=game.Players
local p=P.LocalPlayer
local report={passed={},status="FAIL"}
local function add(s) table.insert(report.passed,s) end
local function waitFor(f,t)
 local endTime=os.clock()+(t or 14)
 repeat task.wait(.12) until f() or os.clock()>endTime
 return f()
end
local gate=game.ReplicatedStorage:WaitForChild("CheckGate")
local e=game.ReplicatedStorage:WaitForChild("GardenAction")
local latest=""
e.OnClientEvent:Connect(function(s) latest=s end)
local shown={}
local prompts=game:GetService("ProximityPromptService")
prompts.PromptShown:Connect(function(a) shown[a]=true end)
prompts.PromptHidden:Connect(function(a) shown[a]=nil end)
local function run()
 assert(waitFor(function() return gate:GetAttribute("Ready") and #P:GetPlayers()==2 and p:GetAttribute("First")~=nil end,180),"no peer")
 local peer=if P:GetPlayers()[1]==p then P:GetPlayers()[2] else P:GetPlayers()[1]
 local one=p:GetAttribute("First")
 local function sync(step)
  gate:FireServer(step)
  assert(waitFor(function() return (peer:GetAttribute("Gate") or 0)>=step end,90),"peer "..step)
 end
 local c=p.Character or p.CharacterAdded:Wait()
 local h=c:WaitForChild("Humanoid")
 local root=c:WaitForChild("HumanoidRootPart")
 local function walk(x,z)
  h:MoveTo(Vector3.new(x,root.Position.Y,z))
  local ok=h.MoveToFinished:Wait()
  if not ok then h.Jump=true task.wait(.8) h:MoveTo(Vector3.new(x,root.Position.Y,z)) ok=h.MoveToFinished:Wait() end
  assert(ok or (Vector3.new(x,root.Position.Y,z)-root.Position).Magnitude<2.4,"walk "..x..","..z)
  task.wait(.35)
 end
 local function tap(a)
  assert(a and a.Enabled,"no prompt")
  if not shown[a] then waitFor(function() return shown[a] end,3) end
  assert(shown[a],"hidden "..a.ActionText)
  a:InputHoldBegin() task.wait(.22) a:InputHoldEnd() task.wait(.7)
 end
 sync(1) task.wait(2)
 local gui=p.PlayerGui:WaitForChild("FieldBook",5)
 local v=game:GetService("UserInputService"):CreateVirtualInput()
 if v then
  for _,visible in {true,false} do
   v:SendKey(true,Enum.KeyCode.B,false)
   task.wait(.12)
   v:SendKey(false,Enum.KeyCode.B,false)
   assert(waitFor(function() return gui.Frame.Visible==visible end,2),"Garden toggle")
  end
  report.menu="PASS"
 else report.menu="SKIP unavailable" end
 assert(peer.Character and peer.Character:FindFirstChild("HumanoidRootPart"),"peer avatar")
 add("Spawn + peer visible")
 walk(-12,one and 18 or 23)
 walk(-22,one and 18 or 23)
 walk(-26,one and 13 or 19)
 local g=workspace.Growing
 sync(2)
 local own=one and "Pumpkin" or "Wheat"
 local other=one and "Wheat" or "Pumpkin"
 local site=Vector3.new(-32,0,13)
 e:FireServer(own,one and site or Vector3.new(-32,0,19))
 assert(waitFor(function() return g:FindFirstChild(own) and g:FindFirstChild(other) end),"plant "..latest)
 add("Walk + planted "..own.." + saw "..other)
 sync(3)
 if one then walk(-23,24) walk(-32,23) else walk(-27,9) walk(-32,9) end
 task.wait(1)
 local a=g[other]:FindFirstChildWhichIsA("ProximityPrompt",true)
 tap(a)
 assert(waitFor(function() return g[other]:GetAttribute("Stage")>=2 end),"water")
 add("Watered peer's "..other)
 assert(waitFor(function() return g[own]:GetAttribute("Stage")==4 and g[other]:GetAttribute("Stage")==4 end,25),"growth")
 add("Both reached maturity")
 sync(4)
 tap(a)
 assert(waitFor(function() return #g:GetChildren()==0 and (p:GetAttribute("Food") or 0)==1 end),"harvest "..latest)
 add("Harvest + food + replicated removal")
 walk(-24,one and 12 or 19)
 sync(5)
 for i,n in {"Bench","Flowerpot","Lantern"} do
  if one then task.wait(1) e:FireServer(n,site) end
  assert(waitFor(function() return g:FindFirstChild(n) end),"place "..n.." "..latest)
  sync(i*2+4)
  if one then task.wait(.7) e:FireServer("Remove",site) end
  assert(waitFor(function() return not g:FindFirstChild(n) end),"remove "..n)
  sync(i*2+5)
 end
 add("Bench, pot, light placed + removed")
 if one then
  walk(-22,22) walk(-16,27)
  local pet,feed
  for _,o in workspace.Friends.Clover:GetDescendants() do if o:IsA("ProximityPrompt") then if o.ActionText=="Pet" then pet=o else feed=o end end end
  sync(12)
  tap(pet) waitFor(function() return latest:find('cuddle') end,3) assert(latest:find("cuddle"),"pet "..latest) add("Pet response")
  task.wait(3.2) tap(feed) waitFor(function() return p:GetAttribute('Food')==0 end,3)
  assert(p:GetAttribute("Food")==0 and latest:find("harvest"),"feed "..latest)
  add("Fed the harvested crop")
 else
  walk(-38,6) walk(-50,5)
  sync(12)
  local function visibleRod()
   for a in shown do if a.ActionText=="Cast line" then return a end end
  end
  tap(waitFor(visibleRod,4))
  assert(waitFor(function() return latest:find("Caught") end),"fish "..latest)
  add(latest)
 end
 sync(13)
 if not one then walk(-37,6) end
 walk(one and -20 or -33,35)
 walk(-50,one and 46 or 42)
 walk(-59,one and 64 or 66)
 walk(-68,one and 62 or 65) task.wait(.7)
 tap(workspace["Last Light"].Keepsake.Letter.ReadLetter)
 assert(workspace.CurrentCamera.CameraType==Enum.CameraType.Scriptable,"card")
 local card=false
 for _,b in gui:GetChildren() do
  if b:IsA("TextButton") and b.Visible and b.Text:find("Tap to fold") then card=true end
 end
 assert(card,"letter text")
 add("Hill climb + letter")
 task.wait(1)
 walk(-54,one and 64 or 67) walk(-46,one and 47 or 43) walk(-24,one and 35 or 32)
 walk(one and -4 or 4,23) walk(one and -4 or 4,one and 12 or 9)
 sync(14)
 assert(workspace.CurrentCamera.CameraType==Enum.CameraType.Custom,"camera return")
end
local ok,err=pcall(run)
if ok then report.status="PASS" else report.error=tostring(err) end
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