-- Stable item IDs. Quantities and recipes are checked independently by the server.
local book = {}
book.tools = {"Axe","Pick","Sickle","Can","Rod","Hammer"}
book.labels = {Pick="Pickaxe",Can="Water",Hammer="Salvage",Rod="Fish",Sickle="Gather",
 Floor="Oak floor",StoneFloor="Stone floor",Wall="Oak wall",StoneWall="Stone wall",
 Flowerpot="Planter",Shelter="Hen house",Chest="Chest",Door="Doorway",Roof="Tile roof",
 Supper="Fish supper",Brunch="Farm brunch"}
book.tips = {
 Axe="Chop a tree twice for wood and saplings", Pick="Strike a rock twice for stone",
 Sickle="Cut wildflowers for seeds or gather a ripe crop", Can="Water a new planting to start growth",
 Rod="Cast into the lake, then tap again on a bite", Hammer="Tap a build or crop to reclaim it",
 Floor="Aim at clear land • walls snap to the edges",StoneFloor="Aim at clear land • walls snap to the edges",
 Wall="Aim at the edge of a floor",StoneWall="Aim at the edge of a floor",
 Door="Aim at an empty floor edge • open with E",Roof="Aim inside a floor • rotate the ridge",
 Fence="Line up rails across the grass",Gate="Leave a path through your fence",
 Shelter="Bring a fed chicken here",Chest="Opens the same shared chest as your bag",
 Supper="A candlelit table for two. Walk onto a stool to sit.",
 Brunch="Eggs for two at a small table. Jump to get up."
}
book.seeds = {"PumpkinSeed","WheatSeed","DaisySeed","SunflowerSeed","CherrySeed","PineSeed"}
book.goods = {"Wood","Stone","Flower","Pumpkin","Wheat","Fish","Egg"}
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
book.items={}
for _,group in {book.goods,book.seeds,book.parts} do
 for _,id in group do book.items[id]=true end
end
for _,id in book.seeds do
 book.labels[id]=id:gsub("Seed"," seed")
 book.tips[id]="Plant on grass or a bed • water to grow"
end
function book.label(id) return book.labels[id] or id end
return book
