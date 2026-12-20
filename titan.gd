extends RefCounted
const Catalog=preload("res://encounters.gd")
const DEADLINE=6
const ULTIMATE="Worldbreaker"
const LEVELS=["Easy","Medium","Hard"]
static func setup(g,faction,army,difficulty=0,encounter=0):
 g.start([faction,0],army,2,false,{"solo":true,"cap":DEADLINE if encounter==0 else 0,"control":false})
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
 s.encounter=encounter
 s.links=[]
 s.echoes=[]
 s.echo_hits=[]
 s.flood={}
 s.faces=6
 boss.name=Catalog.NAMES[encounter]
 boss.boss=true
 boss.f=-1
 boss.p=g.hex(4,4)
 boss.max=Catalog.HP[encounter]*(2 if army==6 else 3)/2
 boss.h=boss.max
 boss.m=0
 boss.mp=0
 boss.help="One target. Immune to push, pull, Pin and slow."
 s.boss=boss
 s.difficulty=difficulty
 s.waves=0
 s.impact=[]
 s.warning=""
 s.body=[boss.p]
 if !encounter:
  for direction in g.D:s.body.append(boss.p+direction)
 s.danger=[]
 s.pattern=""
 s.dice=1
 g.interrupted=[]
 g.answers=[]
 g.prompt={}

static func warn(g,forced=0):
 var s=g.s
 if s.encounter:
  Catalog.warn(g)
  return
 if s.round>=s.cap:
  s.pattern=ULTIMATE
  s.impact=[]
  s.danger=[]
  s.warning=""
  g.note("Final round • Slay the Titan before Worldbreaker strikes.")
  return
 var origin=s.boss.p
 var die=forced if forced else g.rng.randi_range(1,6)
 s.impact=[]
 s.dice=1
 if die<=2:
  s.pattern="Earthshatter"
  for p in s.tiles:
   if g.dist(p,origin)==2:s.impact.append(p)
 elif die<=4:
  s.pattern="Cleave"
  s.dice=2
  var facing=g.rng.randi_range(0,5)
  for k in 3:
   for distance in [2,3]:
    var p=origin+g.D[(facing+k)%6]*distance
    if s.tiles.has(p):s.impact.append(p)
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
   s.impact.append(pool.pop_at(g.rng.randi_range(0,pool.size()-1)))
 # Only public cells go to the renderer and hover inspector.
 s.danger=s.impact.duplicate() if s.difficulty<2 else []
 s.warning=("%s • %dd6"%[s.pattern,s.dice]) if s.difficulty<2 else s.pattern
 g.note("Warning • "+s.warning)

static func resolve(g):
 var s=g.s
 if s.encounter:
  Catalog.resolve(g)
  return
 if s.round>=s.cap:
  if !s.boss.h:return
  # This is the encounter deadline, independent of saves and mitigation.
  for unit in s.units:
   if unit.h:
    unit.taken+=unit.h
    s.boss.dealt+=unit.h
    unit.h=0
    unit.dead=true
    unit.losses+=1
    s.boss.kills+=1
  s.worldbreaker=true
  g.note("Worldbreaker struck. The entire warband was destroyed.")
  return
 g.note("Titan • "+s.pattern)
 for p in s.impact:
  var target=g.at(p)
  if !target or !target.h:continue
  var damage=g.rng.randi_range(1,6)
  if s.dice==2:damage+=g.rng.randi_range(1,6)
  var old=target.h
  g.hit(target,damage,false,s.boss)
  if target.h and target.h<old:
   g.evade(target)
   if target.f==8 and target.k==3 and g.dist(target.p,s.boss.p)==2:
    g.hit(s.boss,2,false,target)
  if !s.boss.h:break

# A burst is part of the damage command. Replay and rollback include
# its threshold flags, rolls, saves and evades just like an ordinary strike.
static func retaliate(g,previous):
 var s=g.s
 if s.encounter or s.difficulty==0:return
 while s.boss.h>0 and s.waves<2:
  var threshold=[66,33][s.waves]*s.boss.max
  if previous*100<=threshold or s.boss.h*100>threshold:return
  s.waves+=1
  var reach=s.waves
  var victims=[]
  for unit in s.units:
   if unit.h and g.dist(unit.p,s.boss.p)<=reach+1:victims.append(unit)
  g.note("Titan shockwave • radius %d • 2d6 • %d caught"%[reach,victims.size()])
  var counters=[]
  for unit in victims:
   var old=unit.h
   g.hit(unit,g.rng.randi_range(1,6)+g.rng.randi_range(1,6),false,s.boss)
   if unit.h and unit.h<old:
    g.evade(unit)
    if unit.f==8 and unit.k==3 and g.dist(unit.p,s.boss.p)==2:counters.append(unit)
  for unit in counters:
   if s.boss.h:g.hit(s.boss,2,false,unit)

static func finished(g):
 var s=g.s
 if s.boss.h:
  for x in s.units:
   if x.h:return false
 s.winner=0 if !s.boss.h else -1
 s.end="Titan slain" if !s.boss.h else "Warband fallen"
 if s.encounter and !s.boss.h:s.end="Hunt won"
 if s.get("worldbreaker",false):s.end="Worldbreaker unleashed"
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
 return "\n\n".join([s.end.to_upper()+"   /   "+s.boss.name.to_upper(),LEVELS[s.difficulty]+"   /   "+g.N[s.fs[0]]+"   •   Round "+str(s.round),"Survivors   %d / %d"%[alive,s.army],"Boss HP   %d / %d"%[s.boss.h,s.boss.max],"Damage dealt   %d     •     Healing   %d"%[s.boss.taken,healed],"Final events","\n".join(s.log.slice(0,5))])
