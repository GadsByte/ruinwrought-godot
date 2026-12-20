extends Node
# Peers request commands. Only the host publishes resolved revisions.
@onready var app=get_parent()
var sent=0
func sync():
 if app.net==1:
  if app.game.s.rev==0:sent=0
  var delta_log=app.game.history.slice(sent)
  for i in range(1,app.seats.size()):receive.rpc_id(app.seats[i],app.game.s,i,delta_log)
  sent=app.game.history.size()
 app.queue_redraw()
@rpc("authority","call_remote","reliable")
func receive(state,id,delta_log):
 var fresh=!app.game.s or app.game.s.end!=""
 if fresh or state.rev==0:app.game.history=[]
 app.game.history.append_array(delta_log)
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
