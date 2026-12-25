-- Edit-mode installation on a disposable V0.2 clone, after copying code.
assert(game:GetService("RunService"):IsEdit() and (game.PlaceId==0 or game.PlaceId==79412586069118 and game.GameId==10794421550))
local old=game.ServerScriptService:FindFirstChild("Countryside")
if old then old:Destroy() end
if game.ServerStorage:FindFirstChild("Decor") then game.ServerStorage.Decor.Parent=game.ReplicatedStorage end
for _,m in workspace.Woodland:GetChildren() do
 local c=m:GetBoundingBox()
 if m.Name=="Pine" and (c.Position*Vector3.new(1,0,1)-Vector3.new(-26,0,30)).Magnitude<1 then m:PivotTo(m:GetPivot()+Vector3.new(-2,1.6,9)) end
end
for _,a in workspace.Waymarks:GetChildren() do
 if a:IsA("Part") and a.Name~="Path" and (a.Position.X==-11 and a.Position.Z==-8 or a.Position.X==13 and a.Position.Z==-9) then
  a.Position+=Vector3.new(math.sign(a.Position.X)*3.6,0,0)
 end
end
-- Keep the evening sun, ease the glare on windows.
game.Lighting.ExposureCompensation=-.12
game.Lighting.EnvironmentDiffuseScale=.48
game.Lighting.EnvironmentSpecularScale=.36
return game.ReplicatedStorage.Decor:GetFullName()
