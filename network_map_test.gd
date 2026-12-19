extends SceneTree
var app
var is_host=false
var players=4
var sent=-1
var finished=false
func _initialize():
 run.call_deferred()
func run():
 var args=OS.get_cmdline_user_args()
 is_host="--server" in args
 if "--eight" in args:players=8
 app=load("res://main.tscn").instantiate()
 root.add_child(app)
 await process_frame
 if is_host:
  app.count.select(players-2)
  app.update_seats(players-2)
  app.deployment.button_pressed=false
  app.host()
 else:app.join()
func _process(_dt):
 if not is_instance_valid(app) or app.game.s.is_empty() or finished:return false
 var state=app.game.s
 assert(state.n==players and state.tiles.size()==state.w*state.height)
 if state.rev>=2*players:
  finished=true
  print("MAP_SYNC ",state.n," ",state.w,"x",state.height," ",state.rev," ",hash(state))
  await create_timer(1.5).timeout
  quit()
 elif state.turn==app.me and sent!=state.rev:
  sent=state.rev
  if state.sel<0:
   for u in state.units:
    if u.i==app.me and !u.done:
     app.send("Select",u.p)
     break
  else:app.finish()
 return false
