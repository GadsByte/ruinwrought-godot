extends RefCounted
# One target, seven occupied cells. Keep the boss out of the player activation list.
static func setup(g,faction,army):
 g.start([faction,0],army,2,false,{"solo":true,"cap":0,"control":false})
 var s=g.s
 s.turn=0
 s.first=0
 s.deploy=true
 s.hazard_step=2*s.n
 s.order=[0,1]
 for tile in s.tiles.values():
  tile.owner=-1
  tile.terrain=""
 var boss=s.units[army+3]
 s.units.resize(army)
 boss.name="Entombed Titan"
 boss.boss=true
 boss.f=-1
 boss.p=g.hex(4,4)
 boss.max=60 if army==6 else 90
 boss.h=boss.max
 boss.m=0
 boss.mp=0
 boss.help="One target. Immune to push, pull, Pin and slow."
 s.titan=boss
 s.body=[boss.p]
 for direction in g.D:s.body.append(boss.p+direction)
 s.danger=[]
 s.pattern=""
 s.dice=1
 g.interrupted=[]
 g.answers=[]
 g.prompt={}

static func warn(g,forced=0):
 var s=g.s
 var origin=s.titan.p
 var die=forced if forced else g.rng.randi_range(1,6)
 s.danger=[]
 s.dice=1
 if die<=2:
  s.pattern="Earthshatter"
  for p in s.tiles:
   if g.dist(p,origin)==2:s.danger.append(p)
 elif die<=4:
  s.pattern="Cleave"
  s.dice=2
  var facing=g.rng.randi_range(0,5)
  for k in 3:
   for distance in [2,3]:
    var p=origin+g.D[(facing+k)%6]*distance
    if s.tiles.has(p):s.danger.append(p)
 else:
  s.pattern="Falling Ruin"
  var occupied=[]
  var free=[]
  for p in s.tiles:
   if p in s.body or g.dist(p,origin)>4:continue
   var target=g.at(p)
   if target and target.h:occupied.append(p)
   else:free.append(p)
  for j in 4:
   var pool=occupied if occupied else free
   s.danger.append(pool.pop_at(g.rng.randi_range(0,pool.size()-1)))
 g.note("Warning • %s • %dd6 at round end"%[s.pattern,s.dice])

static func resolve(g):
 var s=g.s
 g.note("Titan • "+s.pattern)
 for p in s.danger:
  var target=g.at(p)
  if !target or !target.h:continue
  var damage=g.rng.randi_range(1,6)
  if s.dice==2:damage+=g.rng.randi_range(1,6)
  var old=target.h
  g.hit(target,damage,false,s.titan)
  if target.h and target.h<old:
   g.evade(target)
   if target.f==8 and target.k==3 and g.dist(target.p,s.titan.p)==2:
    g.hit(s.titan,2,false,target)
  if !s.titan.h:break

static func finished(g):
 var s=g.s
 if s.titan.h:
  for x in s.units:
   if x.h:return false
 s.winner=0 if !s.titan.h else -1
 s.end="Titan slain" if !s.titan.h else "Warband fallen"
 s.result="Boss Hunt"
 s.danger=[]
 return true

static func report(g):
 var s=g.s
 var alive=0
 var healed=0
 for x in s.units:
  if x.h:alive+=1
  healed+=x.restored
 return "\n\n".join([s.end.to_upper()+"   /   ENTOMBED TITAN",g.N[s.fs[0]]+"   •   Round "+str(s.round),"Survivors   %d / %d"%[alive,s.army],"Titan HP   %d / %d"%[s.titan.h,s.titan.max],"Damage dealt   %d     •     Healing   %d"%[s.titan.taken,healed],"Final events","\n".join(s.log.slice(0,5))])
