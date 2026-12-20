extends RefCounted
const Titan=preload("res://titan.gd")
const Layout = preload("res://map_layout.gd")
const Data=preload("res://factions.gd")
const N=Data.N
const R=Data.R
const F=Data.F
const HELP=Data.HELP
const D=[Vector2i.RIGHT,Vector2i.DOWN,Vector2i(-1,1),Vector2i.LEFT,Vector2i.UP,Vector2i(1,-1)]
var s={}
# Keep the archive outside replicated snapshots and reaction deep copies.
var history=[]

func cell_name(p):
 return "(%d,%d)"%[p.x+floori(p.y/2.0)+1,p.y+1]

func describe_unit(u):
 if u.get("boss",false) or u.has("id"):return u.name+" "+cell_name(u.p)
 return "P%d #%d %s %s"%[u.i+1,s.units.find(u)%s.army+1,u.name,cell_name(u.p)]

func trace_event(message):
 history.append("R%d  %s"%[s.round,message])

func trace_impact():
 var points=[]
 for p in s.impact:
  var victim=at(p)
  points.append(describe_unit(victim) if victim and victim.h else cell_name(p)+" empty")
 trace_event("%s / %s / %d HP • %s"%[s.boss.name,s.pattern,s.boss.h,", ".join(points)])
 for pair in s.links:trace_event("Exchange "+cell_name(pair[0])+" ↔ "+cell_name(pair[1]))
 for pair in s.echo_hits:
  var echo=s.echoes[pair[0]]
  trace_event("Echo → "+cell_name(pair[1])+(" cancelled" if !echo.h or echo.pin else ""))

var rng=RandomNumberGenerator.new()
func hex(c,r): return Vector2i(c-floori(r/2.0),r)
func dist(a,b):
 var v=a-b
 return maxi(maxi(abs(v.x),abs(v.y)),abs(v.x+v.y))
func start(fs,size,mode,b,config={}):
 var n=fs.size()
 var layout=Layout.layout(n)
 var w=layout.dimensions.x
 var height=layout.dimensions.y
 s={"units":[],"tiles":{},"round":1,"turn":0,"first":0,"sel":-1,"rev":0,"mode":mode,"n":n,"w":w,"height":height,"end":"","log":[],"passed":[],"hp":[],"fs":fs}
 s.practice=false
 s.result=""
 s.winner=-1
 s.breaker=b
 history=[]
 s.events=0
 s.preview=false
 s.cap=int(config.get("cap",n+6+int(size==9)*2))
 s.control=config.get("control",true)
 s.seconds=config.get("seconds",30)
 s.deploy=config.get("deploy",false)
 s.hazard_step=0
 s.rolls=[]
 s.placing=-1
 s.locked=[]
 s.army=size
 s.pending={}
 s.queue=[]
 s.streak={}
 s.holder={}
 s.order=[]
 if config.has("seed"):rng.seed=config.seed
 var remaining=range(n)
 if config.get("solo",false):
  s.order=[0,1]
  remaining.clear()
 while remaining.size()>0:
  var tied=remaining.duplicate()
  while tied.size()>1:
   var high=0
   var winners=[]
   for seat in tied:
    var die=rng.randi_range(1,6)
    if die>high:
     high=die
     winners.clear()
    if die==high:winners.append(seat)
   tied=winners
  s.order.append(tied[0])
  remaining.erase(tied[0])
 s.first=s.order[0]
 s.turn=s.first
 for r in height:
  for c in w:
   s.tiles[hex(c,r)]={"terrain":"!" if !s.deploy and Vector2i(c,r) in layout.hazards else "","owner":-1,"spent":false}
 for i in n:
  var f=fs[i]
  var obj_pos=layout.objectives[i]
  if s.deploy:
   var roll=rng.randi_range(1,5)
   s.rolls.append(roll)
   obj_pos=objective_cell(layout,i,roll)
  s.tiles[hex(obj_pos.x,obj_pos.y)].owner=i
  s.hp.append(0)
  for j in size:
   var k=[0,0,0,3,4,2,0,5,1][j]
   if f==8 and k==0:k=1
   var profile=Data.profile(f,k,b)
   var h=profile.hp
   var m=profile.mp
   var name=profile.name
   var skill=profile.help
   var spawn=layout.spawns[i][j]
   var p=hex(spawn.x,spawn.y)
   s.hp[i]+=h
   s.units.append({"kills":0,"losses":0,"dealt":0,"taken":0,"restored":0,"p":p,"i":i,"k":k,"f":f,"name":name,"help":skill,"h":h,"max":h,"m":m,"mp":m,"atk":true,"act":true,"done":false,"once":true,"react":true,"pin":false,"dead":false,"slow":0,"speed":0,"arm":0,"power":0,"mark":0,"drain":false,"cover":false,"bonus":0,"steps":0})
func at(p):
 if s.has("boss"):
  if p in s.body:return s.boss
  for echo in s.echoes:
   if echo.p==p and echo.h:return echo
 for u in s.units:
  if u.p==p and (u.h>0 or u.dead):return u
 return {}
func note(t):
 trace_event(t)
 s.events+=1
 s.log.push_front("R%d  %s"%[s.round,t])
 if s.log.size()>300:s.log.pop_back()

func restore(source,target,amount):
 var actual=mini(target.max-target.h,amount)
 target.h+=actual
 source.restored+=actual
 if actual:note("%s healed %s +%d"%[source.name,target.name,actual])

func damage_after(u,d,raw,up):
 if raw:return d
 d=maxi(0,d-int(u.get("brace",false)))+u.mark
 if u.cover or s.tiles[u.p].owner>=0:d=floori(d/2.0)+int(up and d%2==1)
 return maxi(0,d-u.arm-int(u.f==2 and not near(u,3).is_empty()))

func attack_bonus(u):
 var value=u.power
 if u.f==2 and u.k==0 and near(u,0):value+=1
 if u.f==3 and u.k==3 and u.h<=5:value+=2
 if u.name=="Crucible Breaker" and u.steps>=2:value+=1
 return value

func roll(v):
 if s.mode==0:return v
 if s.mode==1:return rng.randi_range(v-1,v+1)
 if v>=5:return rng.randi_range(1,6)+rng.randi_range(1,6)
 return rng.randi_range(1,4 if v==2 else 6)
func near(u,k):
 for a in s.units:
  if a.h and a.i==u.i and a.k==k and dist(a.p,u.p)==1:return a
 return {}
func hit(u,d,raw=false,source={}):
 var up=false
 if !raw and (u.cover or s.tiles[u.p].owner>=0):
  if (maxi(0,d-int(u.get("brace",false)))+u.mark)%2==1:up=rng.randi_range(1,4)>=3
 var initial=d
 d=damage_after(u,d,raw,up)
 if !raw:u.brace=false
 var a=near(u,2)
 if d>=u.h and u.f==0 and a and a.once and not a.pin and s.round>1 and ask(u.i,"Save "+u.name,[u.p],true)!=null:
  d=u.h-1
  a.once=false
  note(a.name+" saved "+u.name)
 trace_event("%s → %s"%[describe_unit(source) if source else "Environment",describe_unit(u)])
 var actual=mini(u.h,d)
 u.h-=actual
 u.taken+=actual
 if source:source.dealt+=actual
 note("%s −%d HP  (%d incoming, %d left)"%[u.name,actual,initial,u.h])
 if u.h and u.get("boss",false) and actual:
  Titan.retaliate(self,u.h+actual)
  return
 if !u.h:
  u.losses+=1
  if source and source.i!=u.i:source.kills+=1
  note(u.name+" destroyed")
  release_hold(u)
  u.dead=true
  u.bonus=0
func shift(u,p):
 release_hold(u)
 u.p=p
 note("%s moved to (%d, %d)"%[u.name,p.x+floori(p.y/2.0)+1,p.y+1])
 if s.tiles[p].terrain=="!":
  note(u.name+" on hazard")
  hit(u,rng.randi_range(1,4),true)
const ATTACK_BASE=[3,2,2,5,5,2]
func dice_profile(k):
 var value=ATTACK_BASE[k]
 return "2d6" if value>=5 else ("1d4" if value==2 else "1d6")
func strike(u,t,v):
 var rolled=roll(v)+int(v==4 and s.mode==2)*2
 var d=rolled+attack_bonus(u)+u.bonus
 note("%s → %s   %s %d + %d"%[u.name,t.name,"roll" if s.mode else "base",rolled,d-rolled])
 u.bonus=0
 var old=t.h
 hit(t,d,u.f==5 and u.k==3,u)
 if t.h==old:return
 if t.get("boss",false):
  if u.h and u.drain:restore(u,u,2)
  return
 if u.drain or (u.f==3 and u.k==0 and !t.h):restore(u,u,2)
 if !t.h:
  if u.f==0 and u.k==0:t.cleansed=true
  return
 if u.k==3 and u.f==1 and t.f!=5:
  var p=t.p+(t.p-u.p)
  if s.tiles.has(p) and !at(p):
   note(t.name+" pushed one hex")
   shift(t,p)
  elif rng.randi_range(1,6)>=5:
   t.pin=true
   note(t.name+" pinned")
 if (u.k==0 and u.f in [4,6]) or (u.k==1 and u.f==8) or (u.k==3 and u.f==7):t.slow=2 if u.k==3 else 1
 evade(t)
 if t.f==8 and t.k==3 and dist(u.p,t.p)==1:hit(u,2,false,t)
func evade(t):
 if t.h and t.f==1 and t.k==0 and t.react and !t.pin:
  var options=[]
  for e in D:
   var p=t.p+e
   if s.tiles.has(p) and !at(p):options.append(p)
  var dest=ask(t.i,"Evade",options,true)
  if dest!=null:
   note(t.name+" evaded")
   t.react=false
   shift(t,dest)
func cost(p):return 2 if (s.has("boss") and s.flood.has(p.y)) or s.tiles[p].owner>=0 or s.tiles[p].terrain=="~" else 1
func movement_left(u):
 if s.preview and s.sel>=0 and s.units[s.sel]==u:
  return maxi(0,u.m+u.speed-u.slow)
 return u.mp

func commit_unit(u):
 if !s.preview:return
 u.mp=movement_left(u)
 s.preview=false
 u.slow=0
 u.brace=false
 if s.turn in s.queue and !u.pin:
  s.queue.erase(s.turn)
  u.bonus=rng.randi_range(1,4)

func legal(u,a,p):
 if !s.tiles.has(p):return false
 var t=at(p)
 var d=dist(p,u.p)
 var ally=t and t.h and t.i==u.i
 var enemy=t and t.h and t.i!=u.i
 var f=u.f
 if a=="Brace":return u.atk and d==0 and (s.preview or !u.get("brace",false))
 if a=="Move":
  if t:return false
  if d==1:return cost(p)<=movement_left(u)
  return f==7 and u.k==0 and d==2 and movement_left(u)>=cost(p)+1 and (p-u.p)/2 in D and (p-u.p)==((p-u.p)/2)*2 and !at(u.p+(p-u.p)/2).is_empty()
 if a=="Arc":
  if u.name!="Vitriol Projector" or !u.atk or d!=1:return false
  for side in [0,1,5]:
   var victim=at(u.p+D[(D.find(p-u.p)+side)%6])
   if victim and victim.h and victim.i!=u.i:return true
  return false
 if a=="Attack":
  if !u.atk or !enemy:return false
  if d==1:return true
  if u.k!=1 or d>3:return false
  for x in s.units+s.get("echoes",[]):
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
  3:return u.atk and f in [4,6] and enemy and !t.get("boss",false) and d==2 and (p-u.p)==((p-u.p)/2)*2 and !at(u.p+(p-u.p)/2)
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
    restore(u,t,3)
    note(u.name+" raised "+t.name)
    t.dead=false
    t.done=true
   2,6:
    for x in s.units:
     if x.h and x.i==u.i and dist(x.p,p)==1:restore(u,x,3)
   4,7:
    var old=u.p
    shift(u,t.p)
    shift(t,old)
   3:
    u.h-=2
    restore(u,t,4)
   _:restore(u,t,5 if f==8 else t.max)
 elif f==6 or (u.k==4 and f==4):s.tiles[p].terrain="!" if f==4 else "~"
 elif u.k==4:
  for x in s.units:
   if x.h and x.i==u.i and x!=u and dist(u.p,x.p)<=2:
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
    restore(u,t,4)
   4,7:shift(u,p)
   5:t.arm=1
   8:t.mark=1
func resolve(a,p):
 if s.end or !s.tiles.has(p):return false
 var t=at(p)
 if (s.practice or s.has("boss")) and a=="Delay":return false
 if s.practice and a=="Example":
  if s.fs[0]>1 or s.sel>=0 or s.example_used:return false
  s.example_used=true
  var ally=s.units[0]
  if ally.f==0:hit(ally,ally.h)
  else:
   hit(ally,1)
   evade(ally)
  s.rev+=1
  return true
 if a=="Delay" and s.sel<0 and !s.passed.has(s.turn):
  var counts=[]
  counts.resize(s.n)
  counts.fill(0)
  for x in s.units:
   if x.h and !x.done:counts[x.i]+=1
  if counts[s.turn]>=counts.max():return false
  trace_event("P%d delayed"%(s.turn+1))
  s.passed.append(s.turn)
  for j in s.n:
   s.turn=next_seat(s.turn)
   if counts[s.turn]:break
 elif s.sel<0 or a=="Select":
  if a!="Select" or !t or !t.h or t.done or t.i!=s.turn:return false
  if s.sel>=0 and (!s.preview or t.pin or s.units[s.sel]==t):return false
  s.sel=s.units.find(t)
  s.preview=true
  if t.pin:
   commit_unit(t)
   t.pin=false
   finish(t)
 else:
  var u=s.units[s.sel]
  if a!="End" and !legal(u,a,p):return false
  commit_unit(u)
  trace_event(describe_unit(u)+" / "+a+(" → "+cell_name(p) if a!="End" else ""))
  if a!="End":
   note("P%d • %s • %s"%[u.i+1,u.name,u.help if a=="Skill" else a])
  match a:
   "Brace":
    u.atk=false
    u.brace=true
   "Move":
    u.mp-=cost(p)+dist(p,u.p)-1
    u.steps+=1
    shift(u,p)
   "Attack","Arc":
    u.atk=false
    if u.k==1 and dist(p,u.p)>1:u.mp=0
    if a=="Arc":
     var i=D.find(p-u.p)
     var targets=[t,at(u.p+D[(i+1)%6]),at(u.p+D[(i+5)%6])]
     var struck=[]
     for x in targets:
      if x and x.h and x.i!=u.i and x not in struck:
       struck.append(x)
       strike(u,x,4 if x==t else 2)
    else:strike(u,t,ATTACK_BASE[u.k])
   "Heal":
    u.act=false
    restore(u,t,rng.randi_range(1,4))
   "Skill":
    u.act=false
    if u.k==3:u.atk=false
    skill(u,t,p)
   "Claim":
    s.tiles[p].spent=true
    reward(u)

  if victory(false):s.sel=-1
  elif a in ["End","Claim"] or !u.h or !available(u):finish(u)
 s.rev+=1
 return true
func available(u):
 if s.has("boss"):
  for echo in s.echoes:
   if echo.h and (legal(u,"Attack",echo.p) or legal(u,"Skill",echo.p)):return true
  for p in s.body:
   if legal(u,"Attack",p) or legal(u,"Skill",p):return true
 if legal(u,"Brace",u.p) or legal(u,"Claim",u.p) or legal(u,"Heal",u.p) or legal(u,"Skill",u.p):return true
 for e in D:
  if legal(u,"Arc",u.p+e) or legal(u,"Move",u.p+e) or legal(u,"Move",u.p+e*2):return true
 for x in s.units:
  if legal(u,"Attack",x.p) or legal(u,"Heal",x.p) or legal(u,"Skill",x.p):return true
 if u.act and u.k in [4,5] and u.f in [4,6,7]:
  for p in s.tiles:
   if legal(u,"Skill",p):return true
 return false
func victory(limit):
 if s.has("boss"):return Titan.finished(self)
 if s.practice:return false
 var scores={}
 for u in s.units:
  if u.h:scores[u.i]=scores.get(u.i,0)+u.h
 if scores.size()>1 and !limit:return false
 s.result="Time" if limit and scores.size()>1 else "Skirmish"
 s.winner=-1
 var best=-1.0
 var survivors=-1
 s.end="Draw"
 for i in scores:
  var score=float(scores[i])/s.hp[i]
  var alive=0
  for x in s.units:
   if x.i==i and x.h:alive+=1
  if score>best or (score==best and alive>survivors):
   survivors=alive
   s.end="Player %d wins"%(i+1)
   s.winner=i
   best=score
  elif score==best and alive==survivors:
   s.end="Draw"
   s.winner=-1
 return true
func finish(u):
 if u.h and s.tiles[u.p].terrain=="!":
  note(u.name+" on hazard")
  hit(u,rng.randi_range(1,4),true)
 u.done=true
 if victory(false):
  s.sel=-1
  return
 advance()
func advance():
 s.preview=false
 s.sel=-1
 for j in s.n:
  s.turn=next_seat(s.turn)
  for x in s.units:
   if x.h and !x.done and x.i==s.turn:return
 if s.has("boss"):
  trace_impact()
  Titan.resolve(self)
 if checkpoint() or victory(s.cap>0 and s.round>=s.cap):return
 s.round+=1
 note("New round")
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
 if s.has("boss"):
  s.boss.mark=0
  Titan.warn(self)
 for j in s.n:
  s.first=next_seat(s.first)
  for x in s.units:
   if x.h and x.i==s.first:
    s.turn=s.first
    return

func next_seat(i):
 if s.practice or s.has("boss"):return 0
 return s.order[(s.order.find(i)+1)%s.n]

func release_hold(u):
 if s.holder.get(u.i,-1)==s.units.find(u):
  s.streak[u.i]=0
  s.holder.erase(u.i)

func checkpoint():
 if !s.control:return false
 var qualified=[]
 for u in s.units:
  if u.h and s.tiles[u.p].owner==u.i:
   var id=s.units.find(u)
   s.streak[u.i]=s.streak.get(u.i,0)+1 if s.holder.get(u.i,-1)==id else 1
   s.holder[u.i]=id
   if s.streak[u.i]>=3:qualified.append(u.i)
 if qualified.size()>1:
  s.control=false
  note("Objectives secured - Destroy the enemy")
 elif qualified.size()==1:
  s.result="Objective"
  s.winner=qualified[0]
  s.end="P%d wins by control"%(qualified[0]+1)
  return true
 return false

func reward(u):
 var die=rng.randi_range(1,6)
 note("Objective rolled "+str(die))
 var wounded=[]
 var allies=[]
 for x in s.units:
  if x.i==u.i and x.h:
   allies.append(x.p)
   if x.h<x.max and (die>=5 or dist(x.p,u.p)==1):wounded.append(x.p)
 if die<=2 or die>=5:
  var target=ask(u.i,"Heal",wounded,false)
  if target!=null:
   var patient=at(target)
   restore(u,patient,patient.max if die>=5 else rng.randi_range(1,6))
  elif wounded.is_empty():note("No eligible patient")
 if die>=5:
  var recipient=ask(u.i,"Grant attack bonus",allies,false)
  if recipient!=null:
   var chosen=at(recipient)
   chosen.bonus=rng.randi_range(1,4)
 elif die>=3:s.queue.append(u.i)

# Replay the interrupted command privately with identical RNG and prior choices.
# Publish only the prompt or the final, fully resolved state.
var answers=[]
var prompt={}
var interrupted=[]
func ask(seat,title,options,optional):
 if s.practice and seat!=0:return null
 if options.is_empty() or prompt:return null
 if answers:
  var answer=answers.pop_front()
  note("P%d • %s • %s"%[seat+1,title,"declined" if answer==null else "accepted"])
  return answer
 prompt={"seat":seat,"title":title,"options":options,"optional":optional}
 return null

func formation(a,p):
 var seat=actor()
 var base=seat*s.army
 var zone=Layout.layout(s.n).spawns[seat]
 if a=="Lock":
  trace_event("P%d locked formation"%(seat+1))
  for x in s.units:
   if x.i==seat:trace_event(describe_unit(x)+" • %d HP"%x.h)
  s.locked.append(seat)
  s.deploy=s.locked.size()<s.n
  if s.has("boss"):
   s.deploy=false
   Titan.warn(self)
  s.placing=-1
 elif a in ["Line","Guard","Flank"]:
  var indices=range(s.army)
  if a=="Guard":
   indices[0]=3
   indices[3]=0
  elif a=="Flank":
   indices[2]=4
   indices[4]=2
  for j in s.army:
   var cell=zone[indices[j]]
   s.units[base+j].p=hex(cell.x,cell.y)
  s.placing=-1
 elif a=="Manual":
  s.placing=-1
 elif a=="Place":
  var other=at(p)
  if s.placing<0:
   if !other or other.i!=seat:return false
   s.placing=s.units.find(other)
  else:
   if Vector2i(p.x+floori(p.y/2.0),p.y) not in zone:return false
   var unit=s.units[s.placing]
   if other:other.p=unit.p
   unit.p=p
   s.placing=-1
 else:return false
 s.rev+=1
 return true

func objective_cell(layout,seat,roll):
 var anchor=layout.objectives[seat]
 if s.n==2:return Vector2i(roll+1,anchor.y)
 # Reserve future anchors so a roll cannot block another seat.
 var candidates=[]
 for row in range(s.height/2-2,s.height/2+2):
  for col in range((s.w-5)/2,(s.w-5)/2+5):
   var cell=Vector2i(col,row)
   if cell!=anchor and cell in layout.objectives:continue
   var p=hex(col,row)
   if s.tiles[p].owner>=0:continue
   var own=999
   var enemy=999
   for i in s.n:
    for q in layout.spawns[i]:
     var distance=dist(p,hex(q.x,q.y))
     if i==seat:own=mini(own,distance)
     else:enemy=mini(enemy,distance)
   if enemy<own and enemy>=3:candidates.append(cell)
 var origin=hex(anchor.x,anchor.y)
 candidates.sort_custom(func(a,b):return dist(origin,hex(a.x,a.y))<dist(origin,hex(b.x,b.y)))
 if candidates.is_empty():return anchor
 return candidates[(roll-1)%mini(5,candidates.size())]

func placing_hazards():
 return s.deploy and s.hazard_step<2*s.n

func hazard_legal(p):
 if !placing_hazards() or !s.tiles.has(p):return false
 if p.y<s.height/2-2 or p.y>=s.height/2+2:return false
 var tile=s.tiles[p]
 if tile.owner>=0 or tile.terrain!="" or at(p):return false
 var offset=Vector2i(p.x+floori(p.y/2.0),p.y)
 for zone in Layout.layout(s.n).spawns:
  if offset in zone:return false
 return true

func actor():
 if placing_hazards():return s.hazard_step%s.n
 if s.deploy:return s.locked.size()
 return s.turn if !s.pending else s.pending.seat

func play(a,p):
 if s.end:return false
 if placing_hazards():
  if a!="Hazard" or !hazard_legal(p):return false
  s.tiles[p].terrain="!"
  trace_event("P%d placed hazard at %s"%[actor()+1,cell_name(p)])
  s.hazard_step+=1
  s.rev+=1
  return true
 if s.deploy:return formation(a,p)
 if s.pending:
  if a=="Choose" and p in s.pending.options:interrupted[2].append(p)
  elif a=="Decline" and s.pending.optional:interrupted[2].append(null)
  else:return false
  a=interrupted[0]
  p=interrupted[1]
 else:interrupted=[a,p,[]]
 answers=interrupted[2].duplicate()
 prompt={}
 var archive_start=history.size()
 var before=s.duplicate(true)
 var random_state=rng.state
 s.pending={}
 if !resolve(a,p):
  history.resize(archive_start)
  s=before
  rng.state=random_state
  return false
 if prompt:
  history.resize(archive_start)
  s=before
  rng.state=random_state
  s.pending=prompt
  s.rev+=1
 elif s.get("encounter",0) and !s.end: Titan.Catalog.refresh(self)
 return true

func concede(seat):
 if s.practice:return false
 if s.end or s.deploy:return false
 if s.has("boss"):
  s.pending={}
  s.sel=-1
  s.end="Hunt abandoned"
  s.danger=[]
  s.rev+=1
  note(s.end)
  return true
 var found=false
 for u in s.units:
  if u.i==seat and u.h:
   release_hold(u)
   u.h=0
   u.dead=false
   found=true
 if !found:return false
 s.rev+=1
 note("P%d conceded"%(seat+1))
 if victory(false):
  s.pending={}
  s.sel=-1
 elif s.turn==seat:
  s.pending={}
  advance()
 elif s.pending:
  # Revalidate the suspended action after removal of a participant.
  var cmd=interrupted
  s.pending={}
  play(cmd[0],cmd[1])
 return true

func practice_opponent(faction):
 return 1 if faction==0 else 0

func start_practice(faction):
 assert(faction>=0 and faction<N.size())
 start([faction,practice_opponent(faction)],9,2,false,{"cap":0,"control":false,"seed":724})
 s.practice=true
 s.example_used=false
 s.turn=0
 s.first=0
 s.order=[0,1]
 s.round=4
 # Offset positions. The heavy can push east onto the hazard or sweep the arc.
 var positions=[Vector2i(2,3),Vector2i(3,2),Vector2i(2,5),Vector2i(5,3),Vector2i(4,2),Vector2i(2,2),Vector2i(3,5),Vector2i(3,3),Vector2i(5,1),
  Vector2i(6,2),Vector2i(6,4),Vector2i(2,4),Vector2i(6,3),Vector2i(5,5),Vector2i(7,5),Vector2i(3,4),Vector2i(6,6),Vector2i(1,5)]
 for i in positions.size():
  var p=positions[i]
  s.units[i].p=hex(p.x,p.y)
 s.units[0].h=4
 s.units[11].h=1
 if faction==1:
  s.units[6].h=0
  s.units[6].dead=true
  s.units[1].pin=true
  note("Gravebinder: revive the †")
  note("Herald: clear the pin")
 elif faction==0:
  note("Alchemist: heal the Warder")
  note("Projector: aim Arc east")

 else:
  var hints={
   2:"Confessor: heal the line",
   3:"Harvester: heal the Thrall",
   4:"Rift Adept: blink past the line",
   5:"Forge Keeper: repair the Husk",
   6:"Briar Warden: place mire",
   7:"Soul Lantern: swap with an ally",
   8:"Pathfinder: mark a target"
  }
  note(hints[faction])
