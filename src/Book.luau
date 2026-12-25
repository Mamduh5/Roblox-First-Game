-- Stable item IDs. Quantities and recipes are checked independently by the server.
local Locale = require(script.Parent:WaitForChild("Locale"))
local book = {}

book.tools = {"Axe","Pick","Sickle","Can","Rod","Hammer"}
book.seeds = {"PumpkinSeed","WheatSeed","DaisySeed","SunflowerSeed","CherrySeed","PineSeed"}
book.goods = {"Wood","Stone","Flower","Pumpkin","Wheat","Fish","Egg"}
book.structures = {"Floor","Wall","Door","Roof","StoneFloor","StoneWall","Fence","Gate","Shelter"}
book.decor = {"Bench","Lantern","Flowerpot","Chest","Supper","Brunch"}
book.parts = {"Floor","Wall","Door","Roof","StoneFloor","StoneWall","Fence","Gate","Shelter","Bench","Lantern","Flowerpot","Chest","Supper","Brunch"}

book.recipes = {
 Floor={Wood=4,Stone=1}, Wall={Wood=3}, Door={Wood=4}, Roof={Wood=4,Stone=2},
 StoneFloor={Stone=4}, StoneWall={Stone=3}, Fence={Wood=1}, Gate={Wood=2},
 Bench={Wood=2}, Lantern={Stone=1,Wood=1}, Flowerpot={Flower=1,Stone=1},
 Shelter={Wood=4,Wheat=1}, Chest={Wood=2},
 Supper={Wood=2,Fish=1}, Brunch={Wood=2,Egg=1},
 PumpkinSeed={Pumpkin=1},WheatSeed={Wheat=1},DaisySeed={Flower=1},SunflowerSeed={Flower=1}
}
book.starter={Wood=2,Stone=2,PumpkinSeed=2,WheatSeed=2,DaisySeed=3,SunflowerSeed=2,CherrySeed=1,PineSeed=1}

-- Subtle cozy category swatch colors for scannable UI badges
book.accent = {
 Floor="c68c53", Wall="b87846", Door="33716a", Roof="c45340",
 StoneFloor="9a887a", StoneWall="8c7b6e", Fence="c99457", Gate="3b8075", Shelter="d49a4c",
 Bench="b56b3d", Lantern="f0ba4e", Flowerpot="e07a8a", Chest="33716a", Supper="c2594a", Brunch="e3a942",
 PumpkinSeed="e38632", WheatSeed="deb247", DaisySeed="e88aa0", SunflowerSeed="f0c146", CherrySeed="f094a4", PineSeed="4d8a5e",
 Wood="a66838", Stone="8c8279", Flower="e87a90", Pumpkin="e6812c", Wheat="d9a838", Fish="5ca8b5", Egg="e8c882",
}

book.items = {}
for _,group in {book.goods,book.seeds,book.parts} do
 for _,id in group do book.items[id] = true end
end

-- Dynamic lookups always follow Locale.lang (default Thai, English fallback).
function book.label(id, lang)
 return Locale.name(id, lang)
end

function book.tip(id, lang)
 return Locale.tip(id, lang)
end

-- Backward-compatible lookup tables populated in default Thai
book.labels = {}
book.tips = {}
local function syncStatic()
 for _,list in {book.tools, book.goods, book.seeds, book.parts} do
  for _,id in list do
   book.labels[id] = Locale.name(id)
   book.tips[id] = Locale.tip(id)
  end
 end
end
syncStatic()
book.refreshLocale = syncStatic

return book
