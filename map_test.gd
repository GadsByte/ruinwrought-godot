extends SceneTree
func _init():
 var game=load("res://rules.gd").new()
 var layout=game.Layout
 for count in range(2,9):
  var specs=layout.layout(count)
  var w=specs.dimensions.x
  var height=specs.dimensions.y
  for size in [6,9]:
   var factions=[]
   for i in count:factions.append(i)
   game.start(factions,size,0,false)
   var state=game.s
   assert(state.tiles.size()==w*height)
   assert(state.units.size()==count*size)
   var occupied={}
   var minimum_gap=999
   var objectives={}
   for p in state.tiles:
    var t=state.tiles[p]
    if t.owner>=0:
     assert(not objectives.has(t.owner))
     assert(t.terrain=="")
     objectives[t.owner]=p
     if count>2:
      var centre=Vector2((w-0.5)/2.0,(height-1)/2.0)
      var projected=Vector2(p.x+p.y/2.0,p.y)
      assert(abs(projected.x-centre.x)<=2.0 and abs(projected.y-centre.y)<=2.0)
   assert(objectives.size()==count)
   for u in state.units:
    assert(state.tiles.has(u.p))
    assert(not occupied.has(u.p))
    assert(state.tiles[u.p].owner==-1 and state.tiles[u.p].terrain=="")
    var column=u.p.x+floori(u.p.y/2.0)
    var depth=mini(mini(column,w-1-column),mini(u.p.y,height-1-u.p.y))
    assert(depth<=1, "Deployment must remain on the outer two tile layers")
    for other in occupied:
     if occupied[other]!=u.i:
      minimum_gap=mini(minimum_gap,game.dist(u.p,other))
    occupied[u.p]=u.i
   var nearest=[]
   for i in count:
    var minimum=999
    var own=999
    for u in state.units:
     if u.i!=i:continue
     for j in objectives:
      minimum=mini(minimum,game.dist(u.p,objectives[j]))
     own=mini(own,game.dist(u.p,objectives[i]))
    nearest.append(minimum)
    assert(own>minimum)
   assert(nearest.max()-nearest.min()<=1)
   if count>2:
    var minimum_objective_distance={3:3,4:3,5:3,6:3,7:4,8:4}
    var minimum_enemy_gap={3:5,4:4,5:4,6:(3 if size==9 else 4),7:3,8:2}
    assert(nearest.min()>=minimum_objective_distance[count])
    assert(minimum_gap>=minimum_enemy_gap[count])
   if count%2==0:
    for p in occupied:
     var c=p.x+floori(p.y/2.0)
     var opposite=game.hex(w-1-c,height-1-p.y)
     assert(occupied.has(opposite))
     var partner=1-occupied[p] if count==2 else (occupied[p]+count/2)%count
     assert(occupied[opposite]==partner)
   print("%d players, %d units each: %dx%d, nearest objectives %s, closest opposing deployments %d" % [count,size,w,height,str(nearest),minimum_gap])
 quit()
