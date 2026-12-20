extends SceneTree
func _initialize():
 run.call_deferred()
func run():
 var app=load("res://main.tscn").instantiate()
 root.add_child(app)
 await process_frame
 assert(app.screen=="title" and !app.address.visible)
 app.navigate("join")
 assert(app.address.visible and !app.count.visible)
 app.go_back()
 assert(app.screen=="online")
 for n in range(2,9):
  app.navigate("local")
  assert(!app.address.visible and !app.seconds.visible)
  app.count.select(n-2)
  app.update_seats(n-2)
  for i in 8:assert(app.picks[i].visible==(i<n))
  app.begin()
  var state=app.game.s
  assert(state.n==n)
  var r=app.radius()
  for p in state.tiles:
   var v=app.pos(p)
   assert(v.x-r*sqrt(3.0)/2.0>=0 and v.x+r*sqrt(3.0)/2.0<=1100)
   assert(v.y-r>=84 and v.y+r<=790)
   app.board.tile(p,v,r,"aaaaaa")
  assert(app.board.tiles.size()==state.w*state.height)
  assert(state.deploy)
  assert(state.rolls.size()==n)
  var objectives=0
  for p in state.tiles:
   if state.tiles[p].owner>=0:objectives+=1
   assert(state.tiles[p].terrain=="")
  assert(objectives==n)
  for j in range(2*n):
   assert(app.game.actor()==j%n)
   for p in state.tiles:
    if app.game.hazard_legal(p):
     app.send("Hazard",p)
     break
  assert(state.hazard_step==2*n)
  for seat in n:app.send("Lock",Vector2i.ZERO)
  assert(!state.deploy)
  var first=state.turn
  app.send("Select",state.units[first*6].p)
  var second=state.units[first*6+1]
  assert(app.board_command(second.p)=="Select")
  app.send(app.board_command(second.p),second.p)
  assert(state.sel==first*6+1)
  if n==2:
   var healer=state.units[first*6+5]
   app.send("Select",healer.p)
   second.h-=1
   app.choose("Heal")
   assert(app.board_command(second.p)=="Heal")
   app.send("Heal",second.p)
   assert(second.h==second.max and !state.preview)
  app.finish()
  assert(state.turn!=first)
  app.menu()
  await process_frame
 print("All seven battlefield sizes fit the initial viewport")
 quit()
