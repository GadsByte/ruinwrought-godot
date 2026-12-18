extends SceneTree
func _initialize():
 run.call_deferred()
func run():
 var app=load("res://main.tscn").instantiate()
 root.add_child(app)
 await process_frame
 app.begin()
 app.send("Select",app.game.s.units[0].p)
 for p in app.game.s.tiles:
  app.board.tile(p,app.pos(p),app.radius(),"aaaaaa")
 assert(app.board.tiles.size()==72)
 app.finish()
 assert(app.game.s.turn==1)
 app.menu()
 print("Scene OK")
 quit()
