-- Isolated rejection checks in solo Play on an expendable Studio file.
assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
local p=game.Players.LocalPlayer
local event=game.ReplicatedStorage.GardenAction
local failures={}
local function try(label,...)
 event:FireServer(...)
 task.wait(.38)
 if p:GetAttribute("Wood")~=2 or p:GetAttribute("Stone")~=2 or (p:GetAttribute("Floor") or 0)>0 or
  p:GetAttribute("PumpkinSeed")~=2 or #workspace.Homestead:GetChildren()>0 or #workspace.Growing:GetChildren()>0 then
  table.insert(failures,label)
 end
end
try("old plant","Pumpkin",Vector3.new(2,0,14))
try("old decor","Bench",Vector3.new(3,0,16))
try("unknown","Craft","axe2")
try("forged","Craft",{Wood=-9})
try("cost","Craft","Floor")
try("fake item","Equip","Floor")
try("no stock","Use","Floor",Vector3.new(-24,0,24),nil,0)
try("empty chest","Take","Wood",nil,nil,-50)
try("equip","Equip","PumpkinSeed")
assert(p:GetAttribute("Equipped")=="PumpkinSeed")
try("not finite","Use","PumpkinSeed",Vector3.new(0/0,0,0))
try("far","Use","PumpkinSeed",Vector3.new(32,0,22))
try("house","Use","PumpkinSeed",Vector3.new(0,0,-18))
try("empty bag","Give","Fish")
try("malformed stamp","Use","Axe",Vector3.zero,workspace)
return {passed=#failures==0,failures=failures,checks=14}
