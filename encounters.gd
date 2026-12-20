extends RefCounted

const NAMES=["Entombed Titan","Choir Without Breath","Meridian Weaver","Drowned Sovereign","The Unwritten","Sisu, the Fallen Hero"]
const SIGILS=["T","C","W","D","U","S"]
const COLOURS=["785338","735688","385c8a","236761","69466c","983f35"]
const HP=[60,48,48,54,48,42]
const PROMISE=[
 "Slay the Titan by the end of round 6 or Worldbreaker destroys your army.",
 "The dead sing in harmony. Break formation before their voices join.",
 "The Weaver stitches distant places together. Watch where each thread ends.",
 "A drowned king calls the tide. Leave room to retreat before the water rises.",
 "The page fills with copies of the fallen. Destroy their author to end the hunt.",
 "A fallen hero charges the living. Draw his blade away from your wounded."
]
const BRIEF=[
 "Earthshatter • 1d6 on the ring around the Titan\nCleave • 2d6 along three rays\nFalling Ruin • 1d6 on four hexes",
 "Resonance • 1d6 on a ring around the Choir.\nChorus • Marked fighters still beside an ally take 1d4 and lose 1 MP on their next activation.",
 "Crossing • Two linked pairs exchange occupants. Each exit then takes 1d6. A vacant endpoint lets one fighter travel alone.",
 "Undertow • A current hits a row for 1d4, then pushes survivors one hex. Flooded ground costs 2 MP for the next two rounds.",
 "Unstable ground • Four hexes erupt for 1d6.\nInk echoes • Two 3 HP copies emerge. Each threatens an adjacent hex for 1d4 next round.",
 "Charge • 1d6 along a line up to three hexes. Sisu stops before a blocker.\nSweep • 1d6 across three adjacent hexes, plus a flank below half health."
]
const TIPS=[
 "Attack any bronze hex. All seven share one health pool.",
 "Spread out to break Chorus. Regroup after the strike.",
 "A and B identify pairs. The ! marks the damaging exit.",
 "Arrows show the current. Blue hexes mark lingering water.",
 "Attack an E token to cancel its strike, or focus the boss.",
 "Odd rounds bring a charge. Move behind Sisu before the sweep."
]

static func pick(g,items):
 return items.pop_at(g.rng.randi_range(0,items.size()-1))

static func adjacent(g,u):
 for x in g.s.units:
  if x!=u and x.h and g.dist(x.p,u.p)==1:return true
 return false

static func closest(g,p):
 var best=999
 for x in g.s.units:
  if x.h:best=mini(best,g.dist(x.p,p))
 return best

static func warn(g):
 var s=g.s
 var pos=s.boss.p
 var living=[]
 var empty=[]
 for u in s.units:
  if u.h:living.append(u.p)
 for p in s.tiles:
  if !g.at(p):empty.append(p)
 s.impact=[]
 s.links=[]
 s.marked=[]
 s.faces=6
 s.echo_hits=[]
 var odd=s.round%2==1
 match s.encounter:
  1:
   if odd:
    s.pattern="Resonance"
    var radius=g.dist(pick(g,living),pos)
    for p in s.tiles:
     if g.dist(pos,p)==radius:s.impact.append(p)
   else:
    s.pattern="Chorus"
    s.faces=4
    for i in s.units.size():
     var unit=s.units[i]
     if unit.h and adjacent(g,unit):
      s.marked.append(i)
      s.impact.append(unit.p)
  2:
   s.pattern="Crossing"
   for i in 2:
    var entry=pick(g,living) if living else pick(g,empty)
    var exit_cell=pick(g,empty)
    s.links.append([entry,exit_cell])
    s.impact.append(exit_cell)
  3:
   s.pattern="Undertow"
   s.faces=4
   var rows=[]
   for p in living:
    if !rows.has(p.y) and !s.flood.has(p.y):rows.append(p.y)
   s.row=pick(g,rows) if rows else pick(g,living).y
   s.flow=1 if g.rng.randi_range(0,1) else -1
   for i in s.w:
    var p=g.hex(i if s.flow<0 else s.w-1-i,s.row)
    if p!=pos:s.impact.append(p)
  4:
   if odd:
    s.pattern="Eruption"
    for j in 4:s.impact.append(pick(g,living) if living else pick(g,empty))
    for echo in s.echoes:
     if !echo.h:continue
     var options=[]
     for d in g.D:
      var p=echo.p+d
      if s.tiles.has(p) and p!=pos:
       if g.at(p) and g.at(p).i==0:
        options=[p]
        break
       options.append(p)
     if options:s.echo_hits.append([echo.id,pick(g,options)])
   else:
    s.pattern="Ink echoes"
    for i in 2:
     var near=[]
     for cell in empty:
      if closest(g,cell)==1:near.append(cell)
     var spawn=pick(g,near) if near else empty[0]
     empty.erase(spawn)
     s.impact.append(spawn)
  5:
   s.pattern="Charge" if odd else "Sweep"
   var facing=0
   var best=999
   for i in 6:
    for j in range(1,4 if odd else 2):
     var p=pos+g.D[i]*j
     if !s.tiles.has(p):break
     var score=closest(g,p)*10+j
     if score<best:
      best=score
      facing=i
   if odd:
    for i in range(1,4):
     var p=pos+g.D[facing]*i
     if s.tiles.has(p):s.impact.append(p)
   else:
    for i in range(-1,3 if s.boss.h*2<s.boss.max else 2):
     var p=pos+g.D[(facing+i+6)%6]
     if s.tiles.has(p):s.impact.append(p)
 s.warning=s.pattern
 if s.difficulty<2 and s.pattern!="Ink echoes":
  s.warning+=" • 1d%d"%s.faces
  if s.echo_hits:s.warning+=" + 1d4"
 refresh(g)
 g.note("Warning • "+s.warning)

static func refresh(g):
 var s=g.s
 s.danger=[]
 if s.difficulty==2:return
 if s.pattern=="Chorus":
  for id in s.marked:
   var x=s.units[id]
   if x.h and adjacent(g,x):s.danger.append(x.p)
  return
 s.danger=s.impact.duplicate()
 for pair in s.echo_hits:
  var echo=s.echoes[pair[0]]
  if echo.h and !echo.pin and pair[1] not in s.danger:s.danger.append(pair[1])

static func hurt(g,u,faces,source):
 var s=g.s
 if !source.h or !s.boss.h or !u or !u.h or u.i!=0:return
 var old=u.h
 g.hit(u,maxi(1,g.rng.randi_range(1,faces)-int(s.difficulty==0)),false,source)
 if u.h and u.h<old:
  if u.f==8 and u.k==3 and g.dist(u.p,source.p)==1:g.hit(source,2,false,u)
  g.evade(u)

static func resolve(g):
 var s=g.s
 var boss=s.boss
 g.note(boss.name+" • "+s.pattern)
 match s.pattern:
  "Chorus":
   var caught=[]
   for id in s.marked:
    var u=s.units[id]
    if u.h and adjacent(g,u):caught.append(u)
   for u in caught:
    if !boss.h:break
    u.slow=maxi(1,u.slow)
    hurt(g,u,4,boss)
  "Crossing":
   for pair in s.links:
    var a=g.at(pair[0])
    var b=g.at(pair[1])
    if (a and !a.h) or (b and !b.h):continue
    if a:g.shift(a,pair[1])
    if b:g.shift(b,pair[0])
   for p in s.impact:hurt(g,g.at(p),6,boss)
  "Undertow":
   var victims=[]
   for p in s.impact:
    var u=g.at(p)
    if u and u.h:victims.append(u)
   for u in victims:
    if !boss.h:break
    var start=u.p
    hurt(g,u,4,boss)
    var dest=start+Vector2i(s.flow,0)
    if u.h and u.p==start and u.f!=5 and s.tiles.has(dest) and !g.at(dest):g.shift(u,dest)
   for row in s.flood.keys():
    if s.flood[row]<=s.round:s.flood.erase(row)
   s.flood[s.row]=s.round+2
  "Ink echoes":
   s.echoes=[]
   for p in s.impact:
    if g.at(p):
     g.note("Occupied hex blocked an echo")
     continue
    var echo=boss.duplicate()
    echo.boss=false
    echo.id=s.echoes.size()
    echo.name="Ink echo"
    echo.help="Destroy before its strike."
    echo.p=p
    echo.h=3
    echo.max=3
    echo.k=0
    echo.mark=0
    s.echoes.append(echo)
  "Eruption":
   for p in s.impact:hurt(g,g.at(p),6,boss)
   for pair in s.echo_hits:
    var echo=s.echoes[pair[0]]
    if echo.h and !echo.pin:hurt(g,g.at(pair[1]),4,echo)
   s.echoes=[]
  "Charge":
   var dest=boss.p
   for p in s.impact:
    if g.at(p):break
    dest=p
   for p in s.impact:hurt(g,g.at(p),6,boss)
   if boss.h and !g.at(dest):
    boss.p=dest
    s.body=[dest]
  _:
   for p in s.impact:hurt(g,g.at(p),s.faces,boss)
