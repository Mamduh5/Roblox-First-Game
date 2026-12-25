-- One private homestead. Studio never creates or contacts a production data store.
-- Preserves V0.3 DataStore OLW_Homestead_03, key OurHome, version 1 and lease/revision contract.
local Save={}
local Run=game:GetService("RunService")
local Http=game:GetService("HttpService")
local Locale=require(game.ReplicatedStorage:WaitForChild("Locale"))
local key="OurHome"
local function valid(row)
 return type(row)=="table" and row.version==1 and type(row.world)=="table"
  and type(row.owner)=="string" and type(row.untilTime)=="number"
  and type(row.rev)=="number" and row.rev>=0 and row.rev%1==0
end

local function setJournal(statusKey)
 workspace:SetAttribute("JournalKey", statusKey)
 workspace:SetAttribute("Journal", Locale.t(statusKey))
end

-- Injectable store for an isolated Studio fixture. A lease prevents split servers
-- overwriting each other. A stale or foreign writer always aborts its update.
function Save.acquire(store,token)
 local revision
 local row=store:UpdateAsync(key,function(old)
  if old~=nil then
   if not valid(old) or old.untilTime>os.time() and old.owner~=token then return nil end
  else old={version=1,world={},rev=0} end
  old.owner=token
  old.untilTime=os.time()+145
  return old
 end)
 if not valid(row) or row.owner~=token then return end
 revision=row.rev
 local function write(world,release)
  assert(#Http:JSONEncode(world)<700000,"Unexpected homestead size")
  local saved=store:UpdateAsync(key,function(old)
   if not valid(old) or old.owner~=token or old.rev~=revision then return nil end
   return {version=1,world=world,owner=release and "" or token,
    untilTime=release and 0 or os.time()+145,rev=revision+1}
  end)
  if not saved or saved.rev~=revision+1 then return false end
  revision=saved.rev
  return true
 end
 return row.world,write
end

function Save.open(snapshot,restore)
 if Run:IsStudio() or game.GameId~=10794421550 or game.PlaceId~=79412586069118 then
  setJournal("save_studio")
  return
 end
 local ok,data,write=pcall(function()
  local db=game:GetService("DataStoreService"):GetDataStore("OLW_Homestead_03")
  return Save.acquire(db,game.JobId)
 end)
 if not ok or not write then
  setJournal(ok and "save_busy" or "save_offline")
  return
 end
 if next(data) then
  local read,accepted=pcall(restore,data)
  if not read or not accepted then
   warn("Homestead rejected. Original save retained.",accepted)
   setJournal("save_failed")
   return
  end
 end
 setJournal("save_autosave")
 local closing,busy,lost=false,false,false
 local function save(release)
  if lost or busy then return end
  busy=true
  local success,wrote=pcall(function() return write(snapshot(),release) end)
  busy=false
  if success and not wrote then lost=true end
  setJournal(lost and "save_lost" or (success and "save_saved" or "save_retrying"))
 end
 game:BindToClose(function()
  closing=true
  while busy do task.wait(.2) end
  save(true)
 end)
 task.spawn(function()
  while not closing and not lost do
   task.wait(45)
   if not closing then save(false) end
  end
 end)
end
return Save
