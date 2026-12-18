extends RefCounted
const Layout = preload("res://map_layout.gd")
const N=["Verdigris Crucible","Ossuary Dominion","Ivory Inquisition","Hollow Court","Ashen Covenant","Ironbound","Thorn Communion","Veilborn","Gallows Company"]
const R=["Grunt","Ranger","Healer","Heavy","Captain","Specialist"]
const F=[
"Crucible Warder|Venom Slinger|Flesh Alchemist|Vitriol Projector|Grand Artificer|Siege Engineer",
"Sepulchral Legionary|Marrow Archer|Gravebinder|Cinderforged Behemoth|Death Praetor|Tomb Herald",
"Penitent Knight|Divine Marksman|Sacred Confessor|Cathedral Sentinel|High Inquisitor|Standard Bearer",
"Blood Thrall|Blood Hexer|Sanguine Priest|Crimson Abomination|Hollow Monarch|Blood Harvester",
"Rune Acolyte|Void Caster|Soul Weaver|Rift Horror|Archmagister|Rift Adept",
"Iron Husk|Bolt Automaton|Forge Keeper|Siege Colossus|Iron Sovereign|Armoursmith",
"Rootbound Stalker|Thornspitter|Mycelial Shepherd|Ancient Entombed|Rotfather|Briar Warden",
"Wraithblade|Soul Hunter|Soul Lantern|Dread Spectre|Forgotten King|Shadow Walker",
"Company Guard|Gallows Arbalist|Field Surgeon|Iron Executioner|Huntsmaster|Pathfinder"]
const D=[Vector2i.RIGHT,Vector2i.DOWN,Vector2i(-1,1),Vector2i.LEFT,Vector2i.UP,Vector2i(1,-1)]
const HELP=[
["Cleanse kills","Venom","Save adjacent ally automatically at 1 HP once","Arc hits three adjacent hexes","Armour +1","Grant cover"],
["Evade after hit automatically","Marrow","Raise fallen Legionary at 3 HP","Push or pin on collision","Damage +1","Clear pin and grant +1 MP"],
["Paired knights gain +1","Divine","Group heal","Adjacent allies resist 1","Damage +2","Grant +1 attack"],
["Heal 2 on kill","Blood","Trade 2 HP to heal 4","Enraged +2 below 6 HP","Drain 2 on hit","Trade 2 HP to heal 4"],
["Slow on hit","Void","Swap with ally","Pull at range 2","Create hazard","Blink to empty hex"],
["Anchored","Bolt","Full repair","Ignore cover","Speed +2","Grant armour"],
["Slow on hit","Thorn","Group heal","Pull at range 2","Create mire","Create mire"],
["Phase through a unit","Soul","Swap with ally","Slow by 2","Speed +2","Blink to empty hex"],
["Company infantry","Slow on hit","Heal 5","Retaliate for 2","Damage +1","Mark enemy +1 damage"]]
var s={}
var rng=RandomNumberGenerator.new()
func hex(c,r): return Vector2i(c-floori(r/2.0),r)
func dist(a,b):
 var v=a-b
 return maxi(maxi(abs(v.x),abs(v.y)),abs(v.x+v.y))
func start(fs,size,mode,b):
 var n=fs.size()
 var layout=Layout.layout(n)
 var w=layout.dimensions.x
 var height=layout.dimensions.y
 s={"units":[],"tiles":{},"round":1,"turn":0,"first":0,"sel":-1,"rev":0,"mode":mode,"n":n,"w":w,"height":height,"end":"","log":[],"passed":[],"hp":[],"fs":fs}
 for r in height:
  for c in w:
   s.tiles[hex(c,r)]={"terrain":"!" if Vector2i(c,r) in layout.hazards else "","owner":-1,"spent":false}
 for i in n:
  var f=fs[i]
  var obj_pos=layout.objectives[i]
  s.tiles[hex(obj_pos.x,obj_pos.y)].owner=i
  s.hp.append(0)
  for j in size:
   var k=[0,0,0,3,4,2,1,5][j]
   if f==8 and k==0:k=1
   var h=[6,5,6,10,12,5][k]
   if f==5 and k in [0,3]:h+=1 if k==0 else 2
   if f==7 and k in [0,3]:h-=1
   var m=[3,3,2,2,3,3][k]
   var name=F[f].split("|")[k]
   var skill=HELP[f][k]
   if k==1:skill="Range 1–3 • firing locks movement. "+skill
   if f==0 and k==3 and b:
    name="Crucible Breaker"
    skill="+1 after moving two steps"
    m=3
   var spawn=layout.spawns[i][j]
   var p=hex(spawn.x,spawn.y)
   s.hp[i]+=h
   s.units.append({"p":p,"i":i,"k":k,"f":f,"name":name,"help":skill,"h":h,"max":h,"m":m,"mp":m,"atk":true,"act":true,"done":false,"once":true,"react":true,"pin":false,"dead":false,"slow":0,"speed":0,"arm":0,"power":0,"mark":0,"drain":false,"cover":false,"bonus":0,"steps":0})
func at(p):
 for u in s.units:
  if u.p==p and (u.h>0 or u.dead):return u
 return {}
func note(t):
 s.log.push_front(t)
 s.log.resize(mini(6,s.log.size()))
func roll(v):
 if s.mode==0:return v
 if s.mode==1:return rng.randi_range(v-1,v+1)
 if v>=5:return rng.randi_range(1,6)+rng.randi_range(1,6)
 return rng.randi_range(1,4 if v==2 else 6)
func near(u,k):
 for a in s.units:
  if a.h and a.i==u.i and a.k==k and dist(a.p,u.p)==1:return a
 return {}
func hit(u,d,raw=false):
 if not raw:
  if u.get("brace",false):
   d=maxi(0,d-1)
   u.brace=false
  d+=u.mark
  if (u.cover or s.tiles[u.p].owner>=0):d=ceili(d/2.0)
  d=maxi(0,d-u.arm-int(u.f==2 and not near(u,3).is_empty()))
 var a=near(u,2)
 if d>=u.h and u.f==0 and a and a.once and not a.pin and s.round>1:
  d=u.h-1
  a.once=false
 u.h=maxi(0,u.h-d)
 note(u.name+" −"+str(d))
 if !u.h:u.dead=true
func shift(u,p):
 u.p=p
 if s.tiles[p].terrain=="!":hit(u,roll(2),true)
func strike(u,t,v):
 var d=roll(v)+u.power+u.bonus
 u.bonus=0
 if u.f==2 and u.k==0 and near(u,0):d+=1
 if u.f==3 and u.k==3 and u.h<=5:d+=2
 if u.name=="Crucible Breaker" and u.steps>=2:d+=1
 var old=t.h
 hit(t,d,u.f==5 and u.k==3)
 if t.h==old:return
 if u.drain or (u.f==3 and u.k==0 and !t.h):u.h=mini(u.max,u.h+2)
 if !t.h:
  if u.f==0 and u.k==0:t.cleansed=true
  return
 if u.k==3 and u.f==1 and t.f!=5:
  var p=t.p+(t.p-u.p)
  if s.tiles.has(p) and !at(p):shift(t,p)
  else:t.pin=true
 if (u.k==0 and u.f in [4,6]) or (u.k==1 and u.f==8) or (u.k==3 and u.f==7):t.slow=2 if u.k==3 else 1
 if t.h and t.f==1 and t.k==0 and t.react and !t.pin:
  for e in D:
   var p=t.p+e
   if dist(p,u.p)>1 and s.tiles.has(p) and !at(p) and s.tiles[p].terrain=="":
    shift(t,p)
    t.react=false
    break
 if t.f==8 and t.k==3 and dist(u.p,t.p)==1:hit(u,2)
func cost(p):return 2 if s.tiles[p].owner>=0 or s.tiles[p].terrain=="~" else 1
func legal(u,a,p):
 if !s.tiles.has(p):return false
 var t=at(p)
 var d=dist(p,u.p)
 var ally=t and t.h and t.i==u.i
 var enemy=t and t.h and t.i!=u.i
 var f=u.f
 if a=="Brace":return u.atk and d==0 and !u.get("brace",false)
 if a=="Move":
  if t:return false
  if d==1:return cost(p)<=u.mp
  return f==7 and u.k==0 and d==2 and u.mp>=cost(p)+1 and (p-u.p)/2 in D and (p-u.p)==((p-u.p)/2)*2 and !at(u.p+(p-u.p)/2).is_empty()
 if a=="Attack":
  if !u.atk or !enemy:return false
  if d==1:return true
  if u.k!=1 or d>3:return false
  for x in s.units:
   if x.h and x.p!=u.p and x.p!=p and dist(x.p,p)+dist(x.p,u.p)==d:return false
  return true
 if a=="Claim":return d==0 and s.tiles[p].owner==u.i and !s.tiles[p].spent and u.atk and u.act and u.steps==0
 if !u.act:return false
 if a=="Heal":return u.k==2 and ally and d<=1 and t.h<t.max
 if a!="Skill":return false
 if u.k in [2,4] and (!u.once or s.round<2):return false
 match u.k:
  2:
   match f:
    0:return false
    1:return t and t.dead and t.i==u.i and t.k==0 and !t.get("cleansed",false)
    2,6:return d==0
    4,7:return ally and d==1
    _:return ally and d==1 and t.h<t.max and (f!=3 or u.h>2)
  3:return f in [4,6] and enemy and d==2 and (p-u.p)==((p-u.p)/2)*2 and !at(u.p+(p-u.p)/2)
  4,5:
   if f==6 or (f==4 and u.k==4):return !t and d<=2 and s.tiles[p].owner<0 and !s.tiles[p].terrain
   if u.k==4:return d==0
   if f in [4,7]:return !t and d<=3
   if f==8:return enemy and d<=4
   return ally and d==1 and (f!=3 or (u.h>2 and t.h<t.max))
 return false
func skill(u,t,p):
 var f=u.f
 if u.k in [2,4]:u.once=false
 if u.k==3:shift(t,u.p+(p-u.p)/2)
 elif u.k==2:
  match f:
   1:
    t.h=3
    t.dead=false
    t.done=true
   2,6:
    for x in s.units:
     if x.h and x.i==u.i and dist(x.p,p)==1:x.h=mini(x.h+3,x.max)
   4,7:
    var old=u.p
    shift(u,t.p)
    shift(t,old)
   3:
    u.h-=2
    t.h=mini(t.max,t.h+4)
   _:t.h=mini(t.max,t.h+5) if f==8 else t.max
 elif f==6 or (u.k==4 and f==4):s.tiles[p].terrain="!" if f==4 else "~"
 elif u.k==4:
  for x in s.units:
   if x.i==u.i and x!=u and dist(u.p,x.p)<=2:
    match f:
     0:x.arm=1
     3:x.drain=true
     5,7:x.speed=2
     _:x.power=2 if f==2 else 1
 else:
  match f:
   0:t.cover=true
   1:
    t.pin=false
    t.speed=1
   2:t.power=1
   3:
    u.h-=2
    t.h=mini(t.max,t.h+4)
   4,7:shift(u,p)
   5:t.arm=1
   8:t.mark=1
func play(a,p):
 if s.end or !s.tiles.has(p):return false
 var t=at(p)
 if a=="Delay" and s.sel<0 and !s.passed.has(s.turn):
  var counts=[]
  counts.resize(s.n)
  counts.fill(0)
  for x in s.units:
   if x.h and !x.done:counts[x.i]+=1
  if counts[s.turn]>=counts.max():return false
  s.passed.append(s.turn)
  for j in s.n:
   s.turn=(s.turn+1)%s.n
   if counts[s.turn]:break
 elif s.sel<0:
  if a!="Select" or !t or !t.h or t.done or t.i!=s.turn:return false
  s.sel=s.units.find(t)
  t.brace=false
  t.mp=maxi(0,t.m+t.speed-t.slow)
  t.slow=0
  if t.pin:
   t.pin=false
   finish(t)
 else:
  var u=s.units[s.sel]
  if a!="End" and !legal(u,a,p):return false
  match a:
   "Brace":
    u.atk=false
    u.brace=true
   "Move":
    u.mp-=cost(p)+dist(p,u.p)-1
    u.steps+=1
    shift(u,p)
   "Attack":
    u.atk=false
    if u.k==1 and dist(p,u.p)>1:u.mp=0
    if u.name=="Vitriol Projector":
     var i=D.find(p-u.p)
     var targets=[t,at(u.p+D[(i+1)%6]),at(u.p+D[(i+5)%6])]
     for x in targets:
      if x and x.h and x.i!=u.i:strike(u,x,4 if x==t else 2)
    else:strike(u,t,[3,2,2,5,5,2][u.k])
   "Heal":
    u.act=false
    t.h=mini(t.max,t.h+3)
   "Skill":
    u.act=false
    skill(u,t,p)
   "Claim":
    s.tiles[p].spent=true
    u.h=mini(u.max,u.h+3)
    u.bonus=2
  if victory(false):s.sel=-1
  elif a in ["End","Claim"] or !u.h or !available(u):finish(u)
 s.rev+=1
 return true
func available(u):
 if legal(u,"Claim",u.p) or legal(u,"Heal",u.p) or legal(u,"Skill",u.p):return true
 for e in D:
  if legal(u,"Move",u.p+e) or legal(u,"Move",u.p+e*2):return true
 for x in s.units:
  if legal(u,"Attack",x.p) or legal(u,"Heal",x.p) or legal(u,"Skill",x.p):return true
 if u.act and u.k in [4,5] and u.f in [4,6,7]:
  for p in s.tiles:
   if legal(u,"Skill",p):return true
 return false
func victory(limit):
 var scores={}
 for u in s.units:
  if u.h:scores[u.i]=scores.get(u.i,0)+u.h
 if scores.size()>1 and !limit:return false
 var best=-1.0
 s.end="Draw"
 for i in scores:
  var score=float(scores[i])/s.hp[i]
  if score>best:
   s.end="Player %d wins"%(i+1)
   best=score
  elif score==best:s.end="Draw"
 return true
func finish(u):
 u.done=true
 s.sel=-1
 for j in s.n:
  s.turn=(s.turn+1)%s.n
  for x in s.units:
   if x.h and !x.done and x.i==s.turn:return
 if victory(s.round>=8):return
 s.round+=1
 s.passed.clear()
 for x in s.units:
  x.done=false
  x.atk=true
  x.act=true
  x.react=true
  x.dead=false
  x.steps=0
  x.arm=0
  x.cover=false
  x.mark=0
  x.power=0
  x.speed=0
  x.drain=false
 for j in s.n:
  s.first=(s.first+1)%s.n
  for x in s.units:
   if x.h and x.i==s.first:
    s.turn=s.first
    return
