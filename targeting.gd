extends RefCounted

# Read-only. Do not sample RNG, consume a bonus or resolve reactions.
static func preview(g,u,a,p):
 var result={"cells":[],"lines":[]}
 if !u or g.s.pending or !g.legal(u,a,p):return result
 var cells=result.cells
 var lines=result.lines
 var t=g.at(p)
 cells.append(p)
 if a in ["Attack","Arc"]:
  if a=="Arc":
   var i=g.D.find(p-u.p)
   for side in [1,5]:
    var q=u.p+g.D[(i+side)%6]
    if g.s.tiles.has(q):cells.append(q)
  var bonus=u.bonus
  var waiting=g.s.preview and u.i in g.s.queue
  var seen=[]
  for q in cells.duplicate():
   var x=g.at(q)
   if !x or !x.h or x.i==u.i:continue
   if x in seen:continue
   seen.append(x)
   var base=g.ATTACK_BASE[u.k] if a=="Attack" else (4 if q==p else 2)
   var low=base
   var high=base
   var dice=str(base)
   if g.s.mode==1:
    low-=1
    high+=1
    dice="%d ±1"%base
   elif g.s.mode==2:
    low={2:1,3:1,4:3,5:2}[base]
    high={2:4,3:6,4:8,5:12}[base]
    dice={2:"1d4",3:"1d6",4:"1d6+2",5:"2d6"}[base]
   var ignore=u.f==5 and u.k==3
   var mod=g.attack_bonus(u)+bonus
   low=g.damage_after(x,low+mod+int(waiting),ignore,false)
   high=g.damage_after(x,high+mod+4*int(waiting),ignore,true)
   bonus=0
   waiting=false
   lines.append("%s • %d HP"%[x.name,x.h])
   lines.append("%s → %d–%d damage"%[dice,low,high])
   if ignore:lines.append("Bypasses defences")
   elif x.cover or g.s.tiles[q].owner>=0:lines.append("Half cover included")
   if x.f==1 and x.k==0 and x.react and !x.pin and !g.s.practice:
    for e in g.D:
     if g.s.tiles.has(q+e) and !g.at(q+e):
      lines.append("May evade after a hit")
      break
   var medic=g.near(x,2)
   if x.f==0 and medic and medic.once and !medic.pin and g.s.round>1 and high>=x.h and !g.s.practice:lines.append("May be saved at 1 HP")
   if x.f==8 and x.k==3 and g.dist(u.p,q)==1:lines.append("Retaliation on survival • 2")
   if u.f==1 and u.k==3 and x.f!=5 and !x.get("boss",false):
    var dest=q+(q-u.p)
    if g.s.tiles.has(dest) and !g.at(dest):
     cells.append(dest)
     lines.append("Push on hit" + (" • hazard" if g.s.tiles[dest].terrain=="!" else ""))
    else:lines.append("Blocked push • possible pin")
  if u.k==1 and g.dist(u.p,p)>1:lines.append("Firing ends movement")
 elif a=="Move":
  lines.append("Move • %d MP"%(g.cost(p)+g.dist(u.p,p)-1))
  if g.s.tiles[p].terrain=="!":lines.append("Hazard • 1d4 on entry and again if you finish here")
 elif a=="Heal":
  lines.append("Heal %s • 1–%d HP"%[t.name,mini(4,t.max-t.h)])
 elif a=="Skill":
  lines.append(u.help)
  if u.k==3:cells.append(u.p+(p-u.p)/2)
  elif u.k==2 and u.f in [4,7]:cells.append(u.p)
  elif (u.k==4 and u.f not in [4,6]) or (u.k==2 and u.f in [2,6]):
   var distance=2 if u.k==4 else 1
   for x in g.s.units:
    if x.i==u.i and x.h and x!=u and g.dist(x.p,p)<=distance:
     if distance==2 or x.h<x.max:cells.append(x.p)
   lines.append("%d allies affected"%(cells.size()-1))
  elif t:lines.append(t.name+" • "+str(t.h)+" HP")
 elif a=="Claim":lines.append("Spend this activation to roll an objective reward.")
 return result
