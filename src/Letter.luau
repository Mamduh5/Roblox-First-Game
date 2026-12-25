-- Keep the personal note editable here.
local message = "I wanted to make a little world for us."
local rs=game.ReplicatedStorage
local player=game.Players.LocalPlayer
local input=game:GetService("UserInputService")
local tween=game:GetService("TweenService")
local run=game:GetService("RunService")
local starter=game:GetService("StarterGui")
starter:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false)

local event=rs:WaitForChild("GardenAction")
local Locale=require(rs:WaitForChild("Locale"))
local book=require(rs:WaitForChild("Book"))
local Build=require(rs:WaitForChild("Build"))
local Aim=require(rs:WaitForChild("Aim"))
local chest=rs:WaitForChild("Chest")
local icons=rs:WaitForChild("Icons")

local gui=Instance.new("ScreenGui")
gui.Name="FieldBook"
gui.ResetOnSpawn=false
gui.IgnoreGuiInset=false
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.Parent=player:WaitForChild("PlayerGui")

-- Cozy warm handcrafted cottage palette
local C_PINE = "1a3830"
local C_PINE_SOFT = "254d42"
local C_SAGE = "2f5e4d"
local C_SAGE_READY = "3b8060"
local C_PAPER = "fff4dd"
local C_CARD = "f3e1bc"
local C_CARD_DIM = "e5d4b3"
local C_HONEY = "ffd16e"
local C_RUST = "b85538"
local C_CEDAR = "8c5534"
local C_CORAL = "c94f3d"
local C_MUTED = "4c5f59"
local C_MINT = "8cf0b4"
local C_CORAL_TXT = "ffb09c"
local C_DARK_TXT = "1f3b33"
local C_BORDER = "d6bc8c"

local FONT_REG = Enum.Font.BuilderSansMedium
local FONT_BOLD = Enum.Font.BuilderSansBold

local function stroke(parent, hex, thickness, transparency)
 local s = Instance.new("UIStroke")
 s.Color = Color3.fromHex(hex)
 s.Thickness = thickness or 1.5
 s.Transparency = transparency or 0
 s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
 s.Parent = parent
 return s
end

local function box(parent,kind,name,x,y,w,h,color,text,size,bold)
 local o=Instance.new(kind)
 o.Name=name
 o.Position=UDim2.fromOffset(x,y)
 o.Size=UDim2.fromOffset(w,h)
 if color then
  o.BackgroundColor3=Color3.fromHex(color)
  local corner=Instance.new("UICorner")
  corner.CornerRadius=UDim.new(0,12)
  corner.Parent=o
 else o.BackgroundTransparency=1 end
 o.BorderSizePixel=0
 if text then
  o.TextColor3=Color3.fromHex((color==C_PAPER or color==C_CARD or color==C_CARD_DIM) and C_DARK_TXT or C_PAPER)
  o.TextSize=size or 15
  o.Font=bold and FONT_BOLD or FONT_REG
  o.Text=text
 end
 o.Parent=parent
 return o
end

-- Client 2D Audio API (gentle UI taps, cozy chimes, peaceful ambient birds)
local audioOut = Instance.new("AudioDeviceOutput")
audioOut.Name = "CozyOutput"
audioOut.Parent = gui

local function make2DPlayer(name, asset, speed, vol, looped)
 local ap = Instance.new("AudioPlayer")
 ap.Name = name
 ap.Asset = asset
 ap.PlaybackSpeed = speed or 1
 ap.Volume = vol or .25
 ap.Looping = looped == true
 ap.Parent = gui
 local w = Instance.new("Wire")
 w.SourceInstance = ap
 w.TargetInstance = audioOut
 w.Parent = ap
 return ap
end

local sfxClick = make2DPlayer("UiClick", "rbxasset://sounds/volume_slider.ogg", 1.18, .20, false)
local sfxSoft = make2DPlayer("UiSoft", "rbxasset://sounds/volume_slider.ogg", .92, .16, false)
local sfxChime = make2DPlayer("Chime", "rbxassetid://9120750072", 1.25, .28, false)
local sfxAmbient = make2DPlayer("ForestAmbience", "rbxassetid://9116971178", 1.0, .09, true)
local ambientOn = true
sfxAmbient:Play()

local function playClick(pitch)
 sfxClick.PlaybackSpeed = pitch or 1.18
 sfxClick:Play()
end

local chimeSeq = 0
local function playChime(speed, duration)
 chimeSeq += 1
 local seqId = chimeSeq
 sfxChime.PlaybackSpeed = speed or 1.22
 sfxChime.TimePosition = .15
 sfxChime.Volume = .26
 sfxChime:Play()
 task.delay(duration or .85, function()
  if chimeSeq == seqId then
   tween:Create(sfxChime, TweenInfo.new(.35), {Volume = 0}):Play()
   task.delay(.36, function() if chimeSeq == seqId then sfxChime:Stop() end end)
  end
 end)
end

local function btn(parent,name,x,y,w,h,color,text,fn,size,bold)
 local o=box(parent,"TextButton",name,x,y,w,h,color,text,size,bold)
 o.AutoButtonColor=true
 o.Activated:Connect(function()
  playClick()
  fn()
 end)
 return o
end
local function tint(label,color) label.TextColor3=Color3.fromHex(color) return label end
local function center(o,scale,dy)
 o.AnchorPoint=Vector2.new(.5,scale)
 o.Position=UDim2.new(.5,0,scale,dy)
 return o
end

local function isTouchMode()
 return input.PreferredInput == Enum.PreferredInput.Touch
end

-- Top-center supply pill in its own IgnoreGuiInset ScreenGui so it sits cleanly
-- in the open topbar strip above Roblox Chat and PlayerList without shifting FieldBook inset.
local topGui = Instance.new("ScreenGui")
topGui.Name = "CozyTopBar"
topGui.ResetOnSpawn = false
topGui.IgnoreGuiInset = true
topGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
topGui.Parent = player:WaitForChild("PlayerGui")

local supplyBar = center(box(topGui, "Frame", "Supplies", 0, 0, 396, 34, C_PINE), 0, 10)
supplyBar.Position = UDim2.new(.54, 0, 0, 10)
supplyBar.BackgroundTransparency = .10
stroke(supplyBar, C_HONEY, 1.2, .62)

local function makeSupplyChip(name, x, dotHex)
 local chip = box(supplyBar, "Frame", name, x, 4, 88, 26)
 local dot = box(chip, "Frame", "Dot", 4, 7, 12, 12, dotHex)
 dot:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
 local lbl = box(chip, "TextLabel", "Val", 20, 1, 68, 24, nil, "", 14, true)
 lbl.TextXAlignment = Enum.TextXAlignment.Left
 lbl.TextColor3 = Color3.fromHex(C_PAPER)
 return lbl
end
local supWood = makeSupplyChip("WoodChip", 10, "c68c53")
local supStone = makeSupplyChip("StoneChip", 102, "b3a395")
local supFlower = makeSupplyChip("FlowerChip", 194, "f08ca0")

local langBtn = btn(supplyBar, "LangToggle", 292, 5, 52, 24, C_SAGE, "ไทย", function() end, 13, true)
langBtn:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 8)
local soundBtn = btn(supplyBar, "SoundToggle", 350, 5, 36, 24, C_SAGE, "♪", function()
 ambientOn = not ambientOn
 if ambientOn then sfxAmbient:Play() else sfxAmbient:Stop() end
 soundBtn.BackgroundColor3 = Color3.fromHex(ambientOn and C_SAGE or C_MUTED)
 soundBtn.Text = ambientOn and "♪" or "×"
end, 14, true)
soundBtn:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 8)

-- === HOTBAR (Belt) ===
local bar = center(box(gui, "Frame", "Belt", 0, 0, 608, 82, C_PINE), 1, -10)
stroke(bar, C_HONEY, 1.6, .55)

-- Contextual Hint Pill directly above Belt (full readable width!)
local hint = center(box(gui, "TextButton", "Hint", 0, 0, 560, 36, C_PINE, "", 14, true), 1, -100)
hint.AutoButtonColor = false
stroke(hint, C_HONEY, 1.3, .65)
local hintPad = Instance.new("UIPadding", hint)
hintPad.PaddingLeft = UDim.new(0, 28)
hintPad.PaddingRight = UDim.new(0, 14)
local hintDot = box(hint, "Frame", "Dot", -16, 13, 10, 10, C_HONEY)
hintDot:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)

-- Secondary Action Strip right above Hint (appears ONLY when holding item/building/fishing bite)
local actionStrip = center(box(gui, "Frame", "ActionStrip", 0, 0, 608, 36), 1, -142)
actionStrip.Visible = false
local actionLayout = Instance.new("UIListLayout")
actionLayout.FillDirection = Enum.FillDirection.Horizontal
actionLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
actionLayout.VerticalAlignment = Enum.VerticalAlignment.Center
actionLayout.SortOrder = Enum.SortOrder.LayoutOrder
actionLayout.Padding = UDim.new(0, 8)
actionLayout.Parent = actionStrip

local heldPill = box(actionStrip, "TextLabel", "Held", 0, 0, 0, 34, C_PINE_SOFT, "", 14, true)
heldPill.LayoutOrder = 1
heldPill.AutomaticSize = Enum.AutomaticSize.X
local heldPad = Instance.new("UIPadding", heldPill)
heldPad.PaddingLeft = UDim.new(0, 14)
heldPad.PaddingRight = UDim.new(0, 14)
stroke(heldPill, C_HONEY, 1.2, .45)

-- Toast notification (sits neatly below topbar at top-center)
local toast = center(box(gui, "TextLabel", "Toast", 0, 0, 480, 38, C_RUST, "", 15, true), 0, 10)
stroke(toast, C_HONEY, 1.4, .35)
toast.Visible = false
toast.ZIndex = 9

-- Main Journal Modal (Pack)
local pack = center(box(gui, "Frame", "Pack", 0, 0, 684, 452, C_PAPER), .5, 0)
stroke(pack, C_BORDER, 2.5, .1)
pack.Visible = false
pack.Active = true

-- Keep the built-in chat available during play, out of the way during crafting.
local chat = game:GetService("TextChatService"):WaitForChild("ChatWindowConfiguration")
local wasChat, wasList
pack:GetPropertyChangedSignal("Visible"):Connect(function()
 supplyBar.Visible = not pack.Visible and not (gui:FindFirstChild("Letter") and gui.Letter.Visible)
 if pack.Visible then
  wasChat = chat.Enabled
  wasList = starter:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList)
  chat.Enabled = false
  starter:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
 else
  chat.Enabled = wasChat
  starter:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, wasList)
 end
end)

-- Personal Letter Card (preserves editable message)
local card = center(box(gui, "TextButton", "Letter", 0, 0, 520, 176, C_PAPER, ""), 1, -84)
stroke(card, C_BORDER, 2.5, .1)
card.Visible = false

local scales = {}
for _, o in {bar, pack, hint, actionStrip, toast, card, supplyBar} do
 scales[o] = Instance.new("UIScale", o)
end

local function resize()
 local v = workspace.CurrentCamera.ViewportSize
 local s = math.min(1, (v.X - 20) / 700, (v.Y - 54) / 468)
 scales[pack].Scale = math.max(.48, s)
 local bs = math.min(1, (v.X - 20) / 620, v.Y / 490)
 scales[bar].Scale = bs
 local hs = math.min(1, (v.X - 20) / 576)
 scales[hint].Scale = hs
 scales[actionStrip].Scale = hs
 scales[toast].Scale = math.min(1, (v.X - 20) / 500)
 scales[card].Scale = math.min(1, (v.X - 20) / 540)
 scales[supplyBar].Scale = math.min(1, (v.X - 24) / 420)
 local baseH = 16 + 82 * bs
 hint.Position = UDim2.new(.5, 0, 1, -baseH)
 actionStrip.Position = UDim2.new(.5, 0, 1, -baseH - 42 * hs)
end
resize()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)

-- Floating gain popup (+24 ไม้, +14 หิน, etc.)
local function showGain(text)
 if not text or text == "" or card.Visible then return end
 local pop = center(box(gui, "TextLabel", "GainPop", 0, 0, 220, 32, C_PINE, text, 16, true), 1, -186)
 pop.TextColor3 = Color3.fromHex(C_HONEY)
 pop.BackgroundTransparency = .12
 pop.ZIndex = 10
 stroke(pop, C_HONEY, 1.5, .2)
 local sc = Instance.new("UIScale", pop)
 sc.Scale = .82
 tween:Create(sc, TweenInfo.new(.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
 tween:Create(pop, TweenInfo.new(1.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
  Position = UDim2.new(.5, 0, 1, -242),
  BackgroundTransparency = 1,
  TextTransparency = 1,
 }):Play()
 local st = pop:FindFirstChildOfClass("UIStroke")
 if st then tween:Create(st, TweenInfo.new(1.15), {Transparency = 1}):Play() end
 task.delay(1.2, function() pop:Destroy() end)
end

local seq = 0
local function notify(s, fx)
 if not s or s == "" then return end
 seq += 1
 local n = seq
 toast.Text = s
 local bg = C_RUST
 if fx and (fx.kind == "craft" or fx.kind == "harvest" or fx.kind == "catch" or fx.kind == "wood" or fx.kind == "stone" or fx.kind == "heart") then
  bg = C_SAGE_READY
 elseif fx and fx.kind == "bite" then
  bg = C_CORAL
 end
 toast.BackgroundColor3 = Color3.fromHex(bg)
 toast.Visible = not card.Visible
 if fx then
  if fx.kind == "craft" or fx.kind == "catch" then
   playChime(1.28, .85)
  elseif fx.kind == "bite" then
   playChime(1.48, .55)
  elseif fx.kind == "heart" or fx.kind == "harvest" then
   playClick(1.38)
  elseif fx.kind == "warn" then
   sfxSoft:Play()
  end
  if fx.gain then showGain(fx.gain) end
 end
 task.delay(2.7, function() if n == seq then toast.Visible = false end end)
end

local function qty(id, owner) return (owner or player):GetAttribute(id) or 0 end
local function equipped() return player:GetAttribute("Equipped") end
local function send(verb, id) event:FireServer(verb, id) end
local turn = 0
local pinned = nil

local function choose(id)
 pack.Visible = false
 pinned = nil
 turn = 0
 Aim.clear()
 send("Equip", id or "")
end

-- === HOTBAR SLOTS ===
local slots = {}
local slotStrokes = {}
local slotBars = {}
local slotKeyLabels = {}
local slotNameLabels = {}

for i, id in book.tools do
 local x = 8 + (i - 1) * 78
 local b = btn(bar, id, x, 7, 74, 68, C_SAGE, "", function()
  choose(equipped() ~= id and id or nil)
 end)
 slots[id] = b
 local st = stroke(b, C_HONEY, 2.6, 1)
 slotStrokes[id] = st
 local topBar = box(b, "Frame", "ActiveBar", 18, 3, 38, 3, C_HONEY)
 topBar.Visible = false
 slotBars[id] = topBar

 local viewport = box(b, "ViewportFrame", "Art", 13, 3, 48, 42)
 viewport.Ambient = Color3.new(.95, .87, .78)
 viewport.LightColor = Color3.new(1, .96, .89)
 local cam = Instance.new("Camera", viewport)
 viewport.CurrentCamera = cam
 cam.FieldOfView = 38
 local obj = icons[id]:Clone()
 obj:PivotTo(CFrame.Angles(math.rad(id == "Can" and 0 or id == "Rod" and -36 or -28), 0, 0))
 obj.Parent = viewport
 local cf, sz = obj:GetBoundingBox()
 local d = math.max(sz.Y, sz.Z) * .59 / math.tan(math.rad(19))
 cam.CFrame = CFrame.lookAt(cf.Position + Vector3.new(1, .08, .1) * d, cf.Position)

 local keyLbl = tint(box(b, "TextLabel", "Key", 4, 2, 16, 18, nil, tostring(i), 12, true), C_HONEY)
 keyLbl.TextXAlignment = Enum.TextXAlignment.Left
 slotKeyLabels[id] = keyLbl

 local nameLbl = box(b, "TextLabel", "Name", 1, 44, 72, 22, nil, book.label(id), 13, true)
 nameLbl.TextColor3 = Color3.fromHex(C_PAPER)
 slotNameLabels[id] = nameLbl
end

local mode, pick = "Bag", nil
local redraw, open

local bagBtn = btn(bar, "Bag", 480, 7, 120, 31, C_RUST, "", function() open("Bag") end, 14, true)
stroke(bagBtn, C_HONEY, 1, .6)
local craftBtn = btn(bar, "Craft", 480, 44, 120, 31, C_CEDAR, "", function() open("Make") end, 14, true)
stroke(craftBtn, C_HONEY, 1, .6)

-- Docked contextual action buttons inside actionStrip
local rotateBtn = btn(actionStrip, "Rotate", 0, 0, 96, 34, C_SAGE, "", function()
 turn = (turn + 1) % 4
end, 14, true)
rotateBtn.LayoutOrder = 2
stroke(rotateBtn, C_HONEY, 1.2, .45)

local confirmBtn = btn(actionStrip, "Place", 0, 0, 88, 34, C_SAGE_READY, "", function()
 if Aim.last then event:FireServer("Use", Aim.last[1], Aim.last[2], nil, turn) end
end, 14, true)
confirmBtn.LayoutOrder = 3
stroke(confirmBtn, C_HONEY, 1.4, .2)

local cancelBtn = btn(actionStrip, "Cancel", 0, 0, 96, 34, C_PINE, "", function()
 choose(nil)
end, 13, true)
cancelBtn.LayoutOrder = 4
stroke(cancelBtn, C_HONEY, 1.1, .55)

-- Clicking Hint directly during a fishing bite reels in cleanly!
hint.Activated:Connect(function()
 if equipped() == "Rod" and player:GetAttribute("Fishing") == "Bite" then
  event:FireServer("Use", "Rod", Vector3.zero)
 end
end)

local function close() pack.Visible = false end

-- === JOURNAL TABS ===
local tabs = {}
local tabOrder = {"Bag", "Make", "Share", "Guide"}
local tabKeys = {Bag = "tab_bag", Make = "tab_make", Share = "tab_share", Guide = "tab_guide"}
for i, name in tabOrder do
 tabs[name] = btn(pack, name, 18 + (i - 1) * 144, 14, 136, 38, C_SAGE, Locale.t(tabKeys[name]), function()
  open(name)
 end, 15, true)
end
local closeBtn = btn(pack, "Close", 622, 14, 44, 38, C_RUST, "×", close, 20, true)

local list = box(pack, "ScrollingFrame", "List", 18, 64, 400, 336)
list.ScrollBarThickness = 6
list.ScrollBarImageColor3 = Color3.fromHex("b89b6f")
list.ScrollingDirection = Enum.ScrollingDirection.Y
list.AutomaticCanvasSize = Enum.AutomaticSize.None

local details = box(pack, "Frame", "Details", 428, 64, 238, 336, C_PINE)
stroke(details, C_HONEY, 1.4, .55)

local footer = tint(box(pack, "TextLabel", "Summary", 18, 408, 648, 34, nil, "", 14, true), C_PINE)
footer.TextXAlignment = Enum.TextXAlignment.Center

local guide = tint(box(pack, "TextLabel", "Tips", 30, 68, 624, 332, nil, Locale.t("guide_body"), 16, false), C_DARK_TXT)
guide.TextWrapped = true
guide.TextXAlignment = Enum.TextXAlignment.Left
guide.TextYAlignment = Enum.TextYAlignment.Top
guide.LineHeight = 1.25

local function usable(id) return Build.items[id] or table.find(book.seeds, id) end

local function canCraft(id)
 local recipe = book.recipes[id]
 if not recipe then return false end
 for item, n in recipe do
  if qty(item) < n then return false, item, n - qty(item) end
 end
 return true
end

local function detailButton(name, y, text, color, fn)
 local b = btn(details, name, 14, y, 210, 38, color, text, fn, 15, true)
 stroke(b, C_HONEY, 1.1, .6)
 return b
end

local function refreshStaticChrome()
 local touch = isTouchMode()
 for _, id in book.tools do
  slotNameLabels[id].Text = book.label(id)
  slotKeyLabels[id].Visible = not touch
 end
 bagBtn.Text = touch and Locale.t("btn_bag") or (Locale.t("btn_bag").."  ·  B")
 craftBtn.Text = touch and Locale.t("btn_make") or (Locale.t("btn_make").."  ·  C")
 rotateBtn.Text = touch and Locale.t("btn_rotate") or (Locale.t("btn_rotate").." · R")
 confirmBtn.Text = Locale.t("btn_place")
 cancelBtn.Text = touch and ("×  "..Locale.t("btn_cancel")) or (Locale.t("btn_cancel").." · X")
 for _, name in tabOrder do
  tabs[name].Text = Locale.t(tabKeys[name])
 end
 guide.Text = Locale.t("guide_body")
 langBtn.Text = Locale.lang == "th" and "ไทย" or "EN"
 card.Text = '<font size="18">'..Locale.t("letter_header")..'</font>\n\n'..message..'\n\n<font size="15">'..Locale.t("letter_fold")..'</font>'
 -- Sync world signs and ReadLetter prompt dynamically for this client
 local waymarks = workspace:FindFirstChild("Waymarks")
 if waymarks then
  for _, d in waymarks:GetDescendants() do
   if d:IsA("TextLabel") then
    local canonical = d:GetAttribute("CanonicalText") or Locale.canonicalSign(d.Text)
    d.Text = Locale.signText(canonical, Locale.lang)
   end
  end
 end
 local lastLight = workspace:FindFirstChild("Last Light")
 local readPrompt = lastLight and lastLight:FindFirstChild("ReadLetter", true)
 if readPrompt and readPrompt:IsA("ProximityPrompt") then
  readPrompt.ActionText = Locale.t("prompt_read")
  readPrompt.ObjectText = Locale.t("prompt_letter_obj")
 end
end

local function updateSupplies()
 supWood.Text = Locale.name("Wood").." "..qty("Wood")
 supStone.Text = Locale.name("Stone").." "..qty("Stone")
 supFlower.Text = Locale.name("Flower").." "..qty("Flower")
end

local function buildCategoriesForMode()
 if mode == "Make" then
  return {
   {key = "cat_structure", items = book.structures},
   {key = "cat_decor", items = book.decor},
   {key = "cat_seeds", items = book.seeds},
  }
 end
 return {
  {key = "cat_structure", items = book.structures},
  {key = "cat_decor", items = book.decor},
  {key = "cat_seeds", items = book.seeds},
  {key = "cat_goods", items = book.goods},
 }
end

local lastListSig = ""
local listNodes = {}
local lastDetailSig = ""
local detailNodes = {}

redraw = function()
 local cur = equipped()
 for id, b in slots do
  local selected = cur == id
  b.BackgroundColor3 = Color3.fromHex(selected and C_RUST or C_SAGE)
  slotStrokes[id].Transparency = selected and 0 or 1
  slotBars[id].Visible = selected
 end
 updateSupplies()
 local jKey = workspace:GetAttribute("JournalKey")
 local journalTxt = jKey and Locale.t(jKey) or (workspace:GetAttribute("Journal") or "")
 footer.Text = Locale.name("Wood").." "..qty("Wood").."   •   "
  ..Locale.name("Stone").." "..qty("Stone").."   •   "
  ..Locale.name("Flower").." "..qty("Flower").."     |     "..journalTxt
 if not pack.Visible then return end
 for name, b in tabs do
  b.BackgroundColor3 = Color3.fromHex(name == mode and C_RUST or C_SAGE)
 end
 guide.Visible = mode == "Guide"
 details.Visible = not guide.Visible
 list.Visible = not guide.Visible
 if guide.Visible then return end

 -- Collect visible items grouped by cozy categories
 local sections = {}
 local allIds = {}
 for _, cat in buildCategoriesForMode() do
  local bucket = {}
  for _, id in cat.items do
   local visible = (mode == "Make" and book.recipes[id] ~= nil)
    or (mode == "Bag" and qty(id) > 0)
    or (mode == "Share" and (qty(id) > 0 or qty(id, chest) > 0))
   if visible then
    table.insert(bucket, id)
    table.insert(allIds, id)
   end
  end
  if #bucket > 0 then
   table.insert(sections, {title = Locale.t(cat.key), ids = bucket})
  end
 end

 if not table.find(allIds, pick or "") then pick = allIds[1] end

 -- Reuse list buttons in place when item membership hasn't changed (prevents dropped clicks during co-op)
 local listSig = mode.."|"..Locale.lang.."|"..table.concat(allIds, ",")
 if listSig ~= lastListSig then
  lastListSig = listSig
  table.clear(listNodes)
  for _, child in list:GetChildren() do child:Destroy() end
  local cursorY = 2
  for sIdx, sec in sections do
   local hdr = tint(box(list, "TextLabel", "Header_"..sIdx, 4, cursorY, 380, 24, nil, sec.title, 13, true), C_SAGE)
   hdr.TextXAlignment = Enum.TextXAlignment.Left
   cursorY += 26
   for i, id in sec.ids do
    local col = (i - 1) % 2
    local row = math.floor((i - 1) / 2)
    local x = col * 194
    local y = cursorY + row * 48
    local b = btn(list, id, x, y, 188, 42, C_CARD, "", function()
     pick = id
     redraw()
    end)
    local st = stroke(b, C_HONEY, 2, 1)
    local swatch = box(b, "Frame", "Swatch", 7, 8, 6, 26, book.accent[id] or C_SAGE)
    swatch:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
    local nameLbl = box(b, "TextLabel", "Label", 18, 0, 112, 42, nil, book.label(id), 14, true)
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
    local badge = box(b, "TextLabel", "Badge", 130, 9, 52, 24, "e6d0a3", "", 12, true)
    badge:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 8)
    listNodes[id] = {btn = b, stroke = st, label = nameLbl, badge = badge}
   end
   cursorY += math.ceil(#sec.ids / 2) * 48 + 8
  end
  list.CanvasSize = UDim2.fromOffset(0, cursorY)
 end

 -- Update list visual states & counts in place
 for _, id in allIds do
  local node = listNodes[id]
  if not node then continue end
  local isSel = id == pick
  local craftOk = mode ~= "Make" or canCraft(id)
  local cardBg = if isSel then C_SAGE elseif (mode == "Make" and not craftOk) then C_CARD_DIM else C_CARD
  node.btn.BackgroundColor3 = Color3.fromHex(cardBg)
  node.stroke.Transparency = isSel and .1 or 1
  node.label.TextColor3 = Color3.fromHex(isSel and C_PAPER or C_DARK_TXT)

  local badgeTxt, badgeBg, badgeTxtCol
  if mode == "Share" then
   badgeTxt = qty(id).." | "..qty(id, chest)
   badgeBg = isSel and C_PINE or "e6d0a3"
   badgeTxtCol = isSel and C_HONEY or C_DARK_TXT
  elseif mode == "Make" then
   local held = qty(id)
   if craftOk then
    badgeTxt = held > 0 and ("✓ ×"..held) or ("✓ "..Locale.t("badge_can_craft"))
    badgeBg = C_SAGE_READY
    badgeTxtCol = C_PAPER
   else
    badgeTxt = held > 0 and ("×"..held) or "–"
    badgeBg = isSel and C_PINE or "d4c2a1"
    badgeTxtCol = isSel and C_PAPER or "6c6356"
   end
  else
   badgeTxt = "×"..qty(id)
   badgeBg = isSel and C_PINE or "e6d0a3"
   badgeTxtCol = isSel and C_HONEY or C_DARK_TXT
  end
  node.badge.Text = badgeTxt
  node.badge.BackgroundColor3 = Color3.fromHex(badgeBg)
  node.badge.TextColor3 = Color3.fromHex(badgeTxtCol)
 end

 -- Build or update Details panel in place so Give/Take/Craft never destroy mid-click
 local hasUse = pick ~= nil and usable(pick) and qty(pick) > 0
 local detailSig = mode.."|"..Locale.lang.."|"..tostring(pick).."|"..tostring(hasUse)
 if detailSig ~= lastDetailSig then
  lastDetailSig = detailSig
  table.clear(detailNodes)
  for _, child in details:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end
  if not pick then
   local empty = box(details, "TextLabel", "Empty", 16, 40, 206, 90, nil,
    Locale.t(mode == "Share" and "share_empty" or "bag_empty"), 15, false)
   empty.TextWrapped = true
   return
  end
  local id = pick
  local title = tint(box(details, "TextLabel", "Title", 12, 12, 214, 34, nil, book.label(id), 20, true), C_HONEY)
  title.TextTruncate = Enum.TextTruncate.AtEnd

  local owned = box(details, "TextLabel", "Count", 12, 48, 214, 24, C_PINE_SOFT, "", 13, true)
  owned:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 8)
  detailNodes.owned = owned

  local desc = box(details, "TextLabel", "About", 14, 78, 210, 62, nil, book.tip(id), 14, false)
  desc.TextWrapped = true
  desc.TextYAlignment = Enum.TextYAlignment.Top

  if mode == "Share" then
   local leg = tint(box(details, "TextLabel", "Legend", 14, 148, 210, 44, nil, Locale.t("share_legend"), 13, false), C_HONEY)
   leg.TextWrapped = true
   detailNodes.giveBtn = detailButton("Give", 218, Locale.t("btn_give"), C_SAGE_READY, function() send("Give", id) end)
   detailNodes.takeBtn = detailButton("Take", 266, Locale.t("btn_take"), C_RUST, function() send("Take", id) end)
  else
   if mode == "Make" and book.recipes[id] then
    local outCount = table.find(book.seeds, id) and 2 or 1
    tint(box(details, "TextLabel", "Result", 14, 142, 210, 22, nil,
     Locale.t("recipe_output", book.label(id), outCount), 13, true), C_HONEY)
    detailNodes.ings = {}
    local rowY = 166
    local recipe = book.recipes[id]
    for _, mat in book.goods do
     local need = recipe[mat]
     if need then
      local ing = box(details, "TextLabel", "Ing_"..mat, 14, rowY, 210, 22, nil, "", 13, true)
      ing.TextXAlignment = Enum.TextXAlignment.Left
      detailNodes.ings[mat] = {lbl = ing, need = need}
      rowY += 22
     end
    end
    detailNodes.outCount = outCount
    detailNodes.craftBtn = detailButton("Craft", 224, "", C_SAGE_READY, function() send("Craft", id) end)
   end
   if mode == "Bag" then
    if hasUse then
     detailButton("Use", 224, Locale.t(Build.items[id] and "btn_build" or "btn_plant"), C_RUST, function() choose(id) end)
    end
    detailButton("Share", 272, Locale.t("btn_share"), C_SAGE, function() open("Share", id) end)
   elseif hasUse then
    detailButton("Use", 272, Locale.t(Build.items[id] and "btn_build" or "btn_plant"), C_RUST, function() choose(id) end)
   end
  end
 end

 if not pick then return end
 local id = pick
 if detailNodes.owned then
  detailNodes.owned.Text = Locale.t("owned_pair", qty(id), qty(id, chest))
 end
 if detailNodes.giveBtn then
  detailNodes.giveBtn.BackgroundColor3 = Color3.fromHex(qty(id) > 0 and C_SAGE_READY or C_MUTED)
 end
 if detailNodes.takeBtn then
  detailNodes.takeBtn.BackgroundColor3 = Color3.fromHex(qty(id, chest) > 0 and C_RUST or C_MUTED)
 end
 if detailNodes.ings then
  for mat, entry in detailNodes.ings do
   local have = qty(mat)
   local need = entry.need
   local ok = have >= need
   local missTxt = Locale.lang == "th" and ("ขาด "..(need - have)) or ("need "..(need - have))
   entry.lbl.Text = ok
    and ("✓  "..book.label(mat).."   "..have.." / "..need)
    or ("×  "..book.label(mat).."   "..have.." / "..need.."  ("..missTxt..")")
   entry.lbl.TextColor3 = Color3.fromHex(ok and C_MINT or C_CORAL_TXT)
  end
 end
 if detailNodes.craftBtn then
  local okCraft = canCraft(id)
  detailNodes.craftBtn.BackgroundColor3 = Color3.fromHex(okCraft and C_SAGE_READY or C_MUTED)
  detailNodes.craftBtn.Text = if not okCraft then Locale.t("btn_craft_locked")
   elseif detailNodes.outCount == 2 then Locale.t("btn_craft_two") else Locale.t("btn_craft_one")
 end
end

open = function(tab, id)
 if card.Visible then return end
 pinned = nil
 Aim.clear()
 mode = tab
 pick = id
 list.CanvasPosition = Vector2.zero
 pack.Visible = true
 redraw()
end

langBtn.Activated:Connect(function()
 Locale.setLang(Locale.lang == "th" and "en" or "th")
 book.refreshLocale()
 refreshStaticChrome()
 redraw()
end)

event.OnClientEvent:Connect(function(msg, fx)
 if msg == "OpenChest" then open("Share") else notify(msg, fx) end
end)
player.AttributeChanged:Connect(function(id)
 if id == "Equipped" then pinned = nil Aim.clear() end
 if book.items[id] or id == "Equipped" then redraw() end
end)
chest.AttributeChanged:Connect(redraw)
workspace:GetAttributeChangedSignal("Journal"):Connect(redraw)
workspace:GetAttributeChangedSignal("JournalKey"):Connect(redraw)
input:GetPropertyChangedSignal("PreferredInput"):Connect(refreshStaticChrome)

refreshStaticChrome()
redraw()

local keys = {Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five, Enum.KeyCode.Six}
local function use(pos, touch)
 local id = equipped()
 if not id or card.Visible or pack.Visible then return end
 if id == "Rod" and player:GetAttribute("Fishing") then
  event:FireServer("Use", id, Vector3.zero)
  return
 end
 local why = Aim.update(pos, touch, id, turn)
 if touch and Build.items[id] then pinned = pos return end
 local a = Aim.last
 if a then event:FireServer("Use", id, a[2], a[3], turn) else notify(why, {kind = "warn"}) end
end

input.InputBegan:Connect(function(obj, processed)
 if processed or card.Visible then return end
 local key = obj.KeyCode
 local i = table.find(keys, key)
 if i then
  choose(equipped() ~= book.tools[i] and book.tools[i] or nil)
 elseif key == Enum.KeyCode.B or key == Enum.KeyCode.C then
  local tab = key == Enum.KeyCode.B and "Bag" or "Make"
  if pack.Visible and tab == mode then close() else open(tab) end
 elseif key == Enum.KeyCode.X then
  choose(nil)
 elseif key == Enum.KeyCode.R then
  turn = (turn + 1) % 4
  playClick(1.28)
 elseif obj.UserInputType == Enum.UserInputType.MouseButton1 then
  use(input:GetMouseLocation(), false)
 end
end)
input.TouchTapInWorld:Connect(function(pos, processed) if not processed then use(pos, true) end end)

local fishingKeys = {
 Casting = "fish_casting",
 Waiting = "fish_waiting",
 Bite = "fish_bite",
 Reeling = "fish_reeling",
}

local elapsed = 0
run.RenderStepped:Connect(function(dt)
 elapsed += dt
 if elapsed < .055 then return end
 elapsed = 0
 local id = equipped()
 local active = not pack.Visible and not card.Visible
 local building = id ~= nil and Build.items[id] == true
 local isSeed = id ~= nil and table.find(book.seeds, id) ~= nil
 local fState = player:GetAttribute("Fishing")
 hint.Visible = active

 if not active or not id then
  Aim.clear()
  actionStrip.Visible = false
  hint.BackgroundColor3 = Color3.fromHex(C_PINE)
  hintDot.BackgroundColor3 = Color3.fromHex(C_HONEY)
  hint.Text = Locale.t(isTouchMode() and "idle_touch" or "idle_kb")
  return
 end

 local tip = Aim.update(pinned or input:GetMouseLocation(), pinned ~= nil, id, turn)
 if fState then
  tip = Locale.t(fishingKeys[fState] or "fish_waiting")
 end
 hint.Text = tip or ""

 if fState == "Bite" then
  hint.BackgroundColor3 = Color3.fromHex(C_CORAL)
  hintDot.BackgroundColor3 = Color3.fromHex(C_HONEY)
 elseif Aim.state == "build_ok" or Aim.state == "ready" then
  hint.BackgroundColor3 = Color3.fromHex(C_PINE)
  hintDot.BackgroundColor3 = Color3.fromHex(C_MINT)
 elseif Aim.state == "build_bad" then
  hint.BackgroundColor3 = Color3.fromHex("6e3028")
  hintDot.BackgroundColor3 = Color3.fromHex("ff8578")
 elseif Aim.state == "warn" then
  hint.BackgroundColor3 = Color3.fromHex(C_PINE)
  hintDot.BackgroundColor3 = Color3.fromHex(C_HONEY)
 else
  hint.BackgroundColor3 = Color3.fromHex(C_PINE)
  hintDot.BackgroundColor3 = Color3.fromHex(C_HONEY)
 end

 -- Show clean contextual ActionStrip when holding a build piece or seed (with live count!)
 local showStrip = active and (building or isSeed)
 actionStrip.Visible = showStrip
 if showStrip then
  heldPill.Visible = true
  heldPill.Text = Locale.t("holding_item", book.label(id), qty(id))
  rotateBtn.Visible = building
  confirmBtn.Visible = building and pinned ~= nil
  cancelBtn.Visible = true
 end
end)

-- === PERSONAL LETTER ON SUNSET HILL (preserves editable message) ===
card.Visible = false
card.TextWrapped = true
card.TextColor3 = Color3.fromHex("7d3439")
card.RichText = true
card.Font = Enum.Font.Garamond
card.TextSize = 25
card.Text = '<font size="18">'..Locale.t("letter_header")..'</font>\n\n'..message..'\n\n<font size="15">'..Locale.t("letter_fold")..'</font>'

local sunset = Instance.new("ColorCorrectionEffect", game.Lighting)
sunset.Enabled = false
sunset.TintColor = Color3.fromHex("ffc49c")
sunset.Saturation = .18

local function fold()
 if not card.Visible then return end
 card.Visible = false
 bar.Visible = true
 supplyBar.Visible = not pack.Visible
 sunset.Enabled = false
 workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
end
card.Activated:Connect(fold)

run.Heartbeat:Connect(function()
 if card.Visible and (not player.Character or (player.Character:GetPivot().Position - Vector3.new(-72, 31, 65)).Magnitude > 15) then
  fold()
 end
end)

game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt, reader)
 if reader == player and prompt.Name == "ReadLetter" then
  close()
  choose(nil)
  hint.Visible = false
  actionStrip.Visible = false
  toast.Visible = false
  supplyBar.Visible = false
  card.Visible = true
  bar.Visible = false
  local cam = workspace.CurrentCamera
  sunset.Enabled = true
  cam.CameraType = Enum.CameraType.Scriptable
  cam.CFrame = CFrame.lookAt(Vector3.new(-74, 33.7, 65), Vector3.new(-114, 37, 71))
 end
end)

player.CharacterAdded:Connect(function()
 fold()
 choose(nil)
end)
