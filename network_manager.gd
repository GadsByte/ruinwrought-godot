extends Node
# Peers request commands. Only the host publishes resolved revisions.
@onready var app=get_parent()
func sync():
 if app.net==1:
  for i in range(1,app.seats.size()):receive.rpc_id(app.seats[i],app.game.s,i)
 app.queue_redraw()
@rpc("authority","call_remote","reliable")
func receive(state,id):
 var fresh=!app.game.s or app.game.s.end!=""
 app.me=id
 app.game.s=state
 if fresh:app.hud()
 app.cancel_target()
 app.queue_redraw()
@rpc("any_peer","call_remote","reliable")
func request(a:String,p:Vector2i,rev:int):
 if app.net==1 and app.game.s and rev==app.game.s.rev:
  var seat=app.seats.find(multiplayer.get_remote_sender_id())
  if seat<0:return
  if a=="Concede":
   if app.game.concede(seat):sync()
   return
  if seat!=app.game.actor():return
  if app.game.play(a,p):
   app.cancel_target()
   sync()
func submit(a,p):
 request.rpc_id(1,a,p,app.game.s.rev)
