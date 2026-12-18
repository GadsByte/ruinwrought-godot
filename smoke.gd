extends SceneTree
func _initialize():
 run.call_deferred()
func run():
 var app=load("res://main.tscn").instantiate()
 root.add_child(app)
 await process_frame
 for n in range(2,9):
  app.count.select(n-2)
  app.update_seats(n-2)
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
  app.send("Select",state.units[0].p)
  app.finish()
  assert(state.turn==1)
  app.menu()
  await process_frame
 print("All seven battlefield sizes fit the initial viewport")
 quit()
