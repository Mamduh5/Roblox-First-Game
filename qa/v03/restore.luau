-- Run only as the temporary entry point of a clean local clone. No user data store calls.
assert(game:GetService("RunService"):IsStudio() and game.PlaceId==0)
local json=game:GetService("HttpService")
local Save=require(script.Parent.Save)
local World=require(script.Parent.World)
local function equal(a,b)
 if type(a)~="table" then return a==b end
 if type(b)~="table" then return false end
 for k,v in a do if not equal(v,b[k]) then return false end end
 for k in b do if a[k]==nil then return false end end
 return true
end
local receipt={status="FAIL"}
local function test()
 local db={}
 function db:UpdateAsync(key,fn)
  assert(key=="OurHome")
  local row=fn(self.data and json:JSONDecode(self.data))
  if row then self.data=json:JSONEncode(row) end
  return row
 end
 local source=json:JSONDecode(script:GetAttribute("Fixture"))
 local empty,write=Save.acquire(db,"A")
 assert(not next(empty))
 assert(not Save.acquire(db,"B"),"lease conflict")
 assert(write(source,false))
 assert(write(source,true))
 local data,second=Save.acquire(db,"B")
 assert(equal(source,data),"codec")
 assert(not write(source,true),"stale writer")
 receipt.lease="PASS"
 Save.open=function(snapshot,restore)
  assert(restore(data),"restore")
  local actual=snapshot()
  for _,k in {"build","chest","bags","plants","animals"} do
   assert(equal(source[k],actual[k]),"mismatch "..k)
   receipt[k]="PASS"
  end
  assert(second(actual,true))
 end
 World.start()
 assert(#workspace.Homestead:GetChildren()==#source.build and workspace.Homestead:FindFirstChild("Door"))
 assert(workspace.Growing.Wheat:GetAttribute("Stage")==4)
 assert(workspace.Friends.Clover:GetAttribute("Befriended"))
 assert(game.ReplicatedStorage.Chest:GetAttribute("Pumpkin")==1)
 receipt.status="PASS"
end
local ok,err=pcall(test)
if not ok then receipt.error=tostring(err) end
workspace:SetAttribute("Restored",json:JSONEncode(receipt))
