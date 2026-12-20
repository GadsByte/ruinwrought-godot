extends RefCounted

static func describe(g,x):
 var tags={}
 if x.arm:tags["A"]="Armour −%d damage • round"%x.arm
 if x.f==2 and g.near(x,3):tags["S"]="Sentinel −1 while adjacent"
 if x.power:tags["+"]="+%d damage • round"%x.power
 if x.speed:tags[">"]="+%d movement • round"%x.speed
 if x.slow:tags["<"]="−%d MP next activation"%x.slow
 if x.pin:tags["X"]="Pinned • skip next activation"
 if x.cover:tags["C"]="Half cover • round"
 elif g.s.tiles[x.p].owner>=0:tags["C"]="Half cover while on objective"
 if x.mark:tags["M"]="Marked +1 incoming • round"
 if x.drain:tags["D"]="Drain 2 HP on hit • round"
 if x.get("brace",false):tags["B"]="Brace −1 next hit until activation"
 if x.bonus:tags["!"]="+%d next strike"%x.bonus
 if x.k in [2,4] and x.once and g.s.round>=2:tags["*"]="Once per battle • unused"
 if x.done:tags["–"]="Activation complete"
 return tags
