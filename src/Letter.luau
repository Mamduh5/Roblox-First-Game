-- Keep the personal note editable here.
local message = "I wanted to make a little world for us."
local rs=game.ReplicatedStorage
local player=game.Players.LocalPlayer
local input=game:GetService("UserInputService")
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false)
local run=game:GetService("RunService")
local event=rs:WaitForChild("GardenAction")
local book=require(rs:WaitForChild("Book"))
local Build=require(rs:WaitForChild("Build"))
local Aim=require(rs:WaitForChild("Aim"))
local chest=rs:WaitForChild("Chest")
local icons=rs:WaitForChild("Icons")
local gui=Instance.new("ScreenGui")
gui.Name="FieldBook"
gui.ResetOnSpawn=false
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.Parent=player:WaitForChild("PlayerGui")
local green,dark,paper,honey,rust="315a49","1f4038","ffefd1","ffcf77","a34e34"
local function box(parent,kind,name,x,y,w,h,color,text,size)
 local o=Instance.new(kind)
 o.Name=name
 o.Position=UDim2.fromOffset(x,y)
 o.Size=UDim2.fromOffset(w,h)
 if color then
  o.BackgroundColor3=Color3.fromHex(color)
  local corner=Instance.new("UICorner")
  corner.CornerRadius=UDim.new(0,11)
  corner.Parent=o
 else o.BackgroundTransparency=1 end
 o.BorderSizePixel=0
 if text then
  o.TextColor3=Color3.fromHex(color==paper and dark or paper)
  o.TextSize=size or 15
  o.Font=Enum.Font.GothamMedium
  o.Text=text
 end
 o.Parent=parent
 return o
end
local function btn(parent,name,x,y,w,h,color,text,fn)
 local o=box(parent,"TextButton",name,x,y,w,h,color,text)
 o.Activated:Connect(fn)
 return o
end
local function tint(label,color) label.TextColor3=Color3.fromHex(color) return label end
local function center(o,scale,dy)
 o.AnchorPoint=Vector2.new(.5,scale)
 o.Position=UDim2.new(.5,0,scale,dy)
 return o
end
local bar=center(box(gui,"Frame","Belt",0,0,530,76,dark),1,-10)
local hint=center(box(gui,"TextLabel","Hint",0,0,426,32,dark,"",14),1,-94)
local toast=center(box(gui,"TextLabel","Toast",0,0,450,37,"88442f","",15),0,9)
toast.Visible=false
toast.ZIndex=8
local pack=center(box(gui,"Frame","Pack",0,0,626,412,paper),.5,0)
pack.Visible=false
pack.Active=true
-- Keep the built-in chat available during play, out of the way during crafting.
local chat=game:GetService("TextChatService"):WaitForChild("ChatWindowConfiguration")
local wasChat,wasList
local starter=game:GetService("StarterGui")
pack:GetPropertyChangedSignal("Visible"):Connect(function()
 if pack.Visible then
  wasChat=chat.Enabled
  wasList=starter:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList)
  chat.Enabled=false
  starter:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false)
 else
  chat.Enabled=wasChat
  starter:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,wasList)
 end
end)
local card=center(box(gui,"TextButton","Letter",0,0,490,156,paper,""),1,-84)
card.Visible=false
local scales={}
for _,o in {bar,pack,hint,toast,card} do scales[o]=Instance.new("UIScale",o) end
local function resize()
 local v=workspace.CurrentCamera.ViewportSize
 local s=math.min(1,(v.X-18)/640,(v.Y-68)/430)
 scales[pack].Scale=math.max(.5,s)
 scales[bar].Scale=math.min(1,(v.X-30)/540,v.Y/480)
 hint.Position=UDim2.new(.5,0,1,-16-76*scales[bar].Scale)
 for _,o in {hint,toast,card} do scales[o].Scale=math.min(1,(v.X-15)/500) end
end
resize()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
local seq=0
local function notify(s)
 seq+=1
 local n=seq
 toast.Text=s
 toast.Visible=not card.Visible
 task.delay(2.6,function() if n==seq then toast.Visible=false end end)
end
local function qty(id,owner) return (owner or player):GetAttribute(id) or 0 end
local function equipped() return player:GetAttribute("Equipped") end
local function send(verb,id) event:FireServer(verb,id) end
local turn=0
local pinned=nil
local function choose(id)
 pack.Visible=false
 pinned=nil
 turn=0
 Aim.clear()
 send("Equip",id or "")
end
local slots={}
for i,id in book.tools do
 local x=7+(i-1)*70
 local b=btn(bar,id,x,6,65,64,green,"",function() choose(equipped()~=id and id or nil) end)
 slots[id]=b
 local viewport=box(b,"ViewportFrame","Art",10,0,46,44)
 viewport.Ambient=Color3.new(.94,.85,.75)
 viewport.LightColor=Color3.new(1,.95,.88)
 local cam=Instance.new("Camera",viewport)
 viewport.CurrentCamera=cam
 cam.FieldOfView=38
 local obj=icons[id]:Clone()
 obj:PivotTo(CFrame.Angles(math.rad(id=="Can" and 0 or id=="Rod" and -36 or -28),0,0))
 obj.Parent=viewport
 local cf,sz=obj:GetBoundingBox()
 local d=math.max(sz.Y,sz.Z)*.59/math.tan(math.rad(19))
 cam.CFrame=CFrame.lookAt(cf.Position+Vector3.new(1,.08,.1)*d,cf.Position)
 tint(box(b,"TextLabel","Key",1,0,15,20,nil,tostring(i),12),honey)
 box(b,"TextLabel","Name",0,42,65,19,nil,book.label(id),13)
end
local mode,pick="Bag",nil
local redraw,open
btn(bar,"Bag",427,6,96,30,rust,"Bag  ·  B",function() open("Bag") end)
btn(bar,"Craft",427,39,96,31,"875539","Make  ·  C",function() open("Make") end)
local rotate=btn(bar,"Rotate",424,-45,100,36,green,"Turn  ·  R",function() turn=(turn+1)%4 end)
local confirm=btn(bar,"Place",315,-45,103,36,rust,"Place",function()
 if Aim.last then event:FireServer("Use",Aim.last[1],Aim.last[2],nil,turn) end
end)
confirm.Visible=false rotate.Visible=false
local function close() pack.Visible=false end
local tabs={}
for i,name in {"Bag","Make","Share","Guide"} do
 tabs[name]=btn(pack,name,16+(i-1)*110,14,104,35,green,name,function() open(name) end)
end
btn(pack,"Close",566,14,44,35,rust,"×",close)
local list=box(pack,"ScrollingFrame","List",16,61,367,302)
list.ScrollBarThickness=5
list.ScrollBarImageColor3=Color3.fromHex("b89b6f")
list.ScrollingDirection=Enum.ScrollingDirection.Y
local details=box(pack,"Frame","Details",393,61,217,302,dark)
local footer=tint(box(pack,"TextLabel","Summary",8,369,610,34,nil,"",14),green)
local guide=tint(box(pack,"TextLabel","Tips",28,65,570,295,nil,
 "A little place of our own\n\n1   Equip a tool, aim and tap. Two hits fell a tree or split a rock.\n2   Cut flowers for seeds. Plant in grass or beds, water, then harvest.\n3   Make a floor. Fit walls and a doorway to its edges. Add a roof.\n4   Share sends one item at a time to our common chest.\n5   Feed a pet with crops to invite it along. Try fishing at the lake.\n\nUse Salvage to recover builds. Tap a tool twice to put it away.\nB   Bag      C   Make      R   Rotate      X   Empty hands",16),dark)
guide.TextWrapped=true
guide.TextXAlignment=Enum.TextXAlignment.Left
local function usable(id) return Build.items[id] or table.find(book.seeds,id) end
local function ingredients(id)
 local words={}
 for _,item in book.goods do
  local n=book.recipes[id][item]
  if n then table.insert(words,item.."  "..qty(item).." / "..n) end
 end
 return table.concat(words,"     ")
end
local goodsTip={Wood="Build with timber at Make.",Stone="Make floors, walls or a lantern.",Flower="Craft a planter or flower seeds.",Pumpkin="Feed a friend or make seeds.",Wheat="Feed animals, make seeds or build a shelter.",Egg="Set a table for farm brunch.",Fish="Make a candlelit fish supper."}
local function detailButton(name,y,text,fn)
 return btn(details,name,12,y,193,39,name=="Use" and rust or green,text,fn)
end
redraw=function()
 for id,b in slots do b.BackgroundColor3=Color3.fromHex(equipped()==id and rust or green) end
 footer.Text="Wood  "..qty("Wood").."     Stone  "..qty("Stone").."     Flowers  "..qty("Flower").."    ·    "..(workspace:GetAttribute("Journal") or "")
 if not pack.Visible then return end
 for name,b in tabs do b.BackgroundColor3=Color3.fromHex(name==mode and rust or green) end
 guide.Visible=mode=="Guide"
 details.Visible=not guide.Visible
 list.Visible=not guide.Visible
 if guide.Visible then return end
 for _,child in list:GetChildren() do child:Destroy() end
 for _,child in details:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end
 local ids={}
 local groups=mode=="Make" and {book.parts,book.seeds} or {book.parts,book.seeds,book.goods}
 for _,g in groups do for _,id in g do
  if (mode=="Make" and book.recipes[id]) or (mode~="Make" and (qty(id)>0 or mode=="Share" and qty(id,chest)>0)) then table.insert(ids,id) end
 end end
 if not table.find(ids,pick or "") then pick=ids[1] end
 list.CanvasSize=UDim2.fromOffset(0,math.ceil(#ids/2)*44)
 for i,id in ids do
  local count=mode=="Share" and (qty(id).." | "..qty(id,chest)) or tostring(qty(id))
  local b=btn(list,id,(i-1)%2*180,math.floor((i-1)/2)*44,175,39,id==pick and green or "eed7ac",
    book.label(id).."   "..count,function() pick=id redraw() end)
  b.TextSize=14
  if id~=pick then tint(b,dark) end
 end
 if not pick then box(details,"TextLabel","Empty",0,25,217,50,nil,"Your bag is empty") return end
 local id=pick
 local label=tint(box(details,"TextLabel","Title",2,12,213,34,nil,book.label(id),21),honey)
 label.Font=Enum.Font.GothamBold
 box(details,"TextLabel","Count",0,48,217,22,nil,"Bag  "..qty(id).."      Chest  "..qty(id,chest),14)
 local desc=box(details,"TextLabel","About",15,77,187,66,nil,book.tips[id] or goodsTip[id],14)
 desc.TextWrapped=true
 if mode=="Share" then
  box(details,"TextLabel","Legend",0,151,217,28,nil,"Bag   |   Shared chest",14)
  detailButton("Give",201,"Give one   →",function() send("Give",id) end)
  detailButton("Take",249,"←   Take one",function() send("Take",id) end)
 else
  if book.recipes[id] then
   tint(box(details,"TextLabel","Cost",0,148,217,38,nil,ingredients(id),13),honey)
   detailButton("Craft",201,table.find(book.seeds,id) and "Make two" or "Make one",function() send("Craft",id) end)
  end
  if usable(id) and qty(id)>0 then
   detailButton("Use",249,Build.items[id] and "Build" or "Plant",function() choose(id) end)
  elseif mode=="Bag" then
   detailButton("Share",249,"Share",function() open("Share",id) end)
  end
 end
end
open=function(tab,id)
 if card.Visible then return end
 pinned=nil
 Aim.clear()
 mode=tab pick=id
 list.CanvasPosition=Vector2.zero
 pack.Visible=true
 redraw()
end
event.OnClientEvent:Connect(function(msg)
 if msg=="OpenChest" then open("Share") else notify(msg) end
end)
player.AttributeChanged:Connect(function(id)
 if id=="Equipped" then pinned=nil Aim.clear() end
 if book.items[id] or id=="Equipped" then redraw() end
end)
chest.AttributeChanged:Connect(redraw)
workspace:GetAttributeChangedSignal("Journal"):Connect(redraw)
redraw()
local keys={Enum.KeyCode.One,Enum.KeyCode.Two,Enum.KeyCode.Three,Enum.KeyCode.Four,Enum.KeyCode.Five,Enum.KeyCode.Six}
local function use(pos,touch)
 local id=equipped()
 if not id or card.Visible or pack.Visible then return end
 if id=="Rod" and player:GetAttribute("Fishing") then event:FireServer("Use",id,Vector3.zero) return end
 local why=Aim.update(pos,touch,id,turn)
 if touch and Build.items[id] then pinned=pos return end
 local a=Aim.last
 if a then event:FireServer("Use",id,a[2],a[3],turn) else notify(why) end
end
input.InputBegan:Connect(function(obj,processed)
 if processed or card.Visible then return end
 local key=obj.KeyCode
 local i=table.find(keys,key)
 if i then choose(equipped()~=book.tools[i] and book.tools[i] or nil)
 elseif key==Enum.KeyCode.B or key==Enum.KeyCode.C then
  local tab=key==Enum.KeyCode.B and "Bag" or "Make"
  if pack.Visible and tab==mode then close() else open(tab) end
 elseif key==Enum.KeyCode.X then choose(nil)
 elseif key==Enum.KeyCode.R then turn=(turn+1)%4
 elseif obj.UserInputType==Enum.UserInputType.MouseButton1 then use(input:GetMouseLocation(),false) end
end)
input.TouchTapInWorld:Connect(function(pos,processed) if not processed then use(pos,true) end end)
local elapsed=0
run.RenderStepped:Connect(function(dt)
 elapsed+=dt
 if elapsed<.065 then return end
 elapsed=0
 local id=equipped()
 local active=not pack.Visible and not card.Visible
 local building=id and Build.items[id]
 rotate.Visible=active and building==true
 confirm.Visible=rotate.Visible and pinned~=nil
 hint.Visible=active
 if not active or not id then
  Aim.clear()
  hint.Size=UDim2.fromOffset(426,32)
  hint.Position=UDim2.new(.5,0,1,-16-76*scales[bar].Scale)
  hint.BackgroundColor3=Color3.fromHex(dark)
  hint.Text="1–6   Tools     ·     B   Bag     ·     C   Make     ·     X   Clear"
  return
 end
 local state=player:GetAttribute("Fishing")
 local tip=Aim.update(pinned or input:GetMouseLocation(),pinned~=nil,id,turn)
 if state then tip=state=="Bite" and "A bite!   Tap to reel in" or state.."…" end
 hint.Text=tip or ""
 hint.BackgroundColor3=Color3.fromHex(state=="Bite" and rust or dark)
 if building then hint.Size=UDim2.fromOffset(pinned and 220 or 300,32)
  hint.Position=UDim2.new(.5,pinned and -130 or -50,1,-16-76*scales[bar].Scale)
 else hint.Size=UDim2.fromOffset(426,32) hint.Position=UDim2.new(.5,0,1,-16-76*scales[bar].Scale) end
end)
card.Visible=false card.TextWrapped=true card.TextColor3=Color3.fromHex("83383d")
card.RichText=true card.Font=Enum.Font.Garamond card.TextSize=26
card.Text='<font size="18">♥   F O R   Y O U   ♥</font>\n\n'..message..'\n\n<font size="15">Tap to fold</font>'
local sunset=Instance.new("ColorCorrectionEffect",game.Lighting)
sunset.Enabled=false sunset.TintColor=Color3.fromHex("ffc49c") sunset.Saturation=.18
local function fold()
 if not card.Visible then return end
 card.Visible=false bar.Visible=true sunset.Enabled=false
 workspace.CurrentCamera.CameraType=Enum.CameraType.Custom
end
card.Activated:Connect(fold)
game:GetService("RunService").Heartbeat:Connect(function()
 if card.Visible and (not player.Character or (player.Character:GetPivot().Position-Vector3.new(-72,31,65)).Magnitude>15) then fold() end
end)
game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt,reader)
 if reader==player and prompt.Name=="ReadLetter" then
  close() choose(nil) hint.Visible=false toast.Visible=false card.Visible=true bar.Visible=false
  local cam=workspace.CurrentCamera
  sunset.Enabled=true cam.CameraType=Enum.CameraType.Scriptable
  cam.CFrame=CFrame.lookAt(Vector3.new(-74,33.7,65),Vector3.new(-114,37,71))
 end
end)
player.CharacterAdded:Connect(function() fold() choose(nil) end)
