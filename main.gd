extends Node2D
var board=preload("res://board.gd").new()
var game=preload("res://rules.gd").new()
var seats=[1]
var deployment
var control
var limit
var seconds
var timer=0.0
var prompt_rev=-1
var concede_button
var net=0
var me=0
var count
var picks=[]
var size
var mode
var breaker
var address
var info
var map_info
var panel
var action="Move"
var hover=Vector2i(-100,-100)
var zoom=1.0
var pan=Vector2.ZERO
var colors=["83dbc1","f29370","a6baff","f4d582","df96db","99d777","65caff","eb809d"]
func ui(c,x,y,w,h):
 panel.add_child(c)
 c.position=Vector2(x,y)
 c.size=Vector2(w,h)
 return c
func label(t,x,y,w,h,sz=18):
 var c=Label.new()
 c.text=t
 c.add_theme_font_size_override("font_size",sz)
 return ui(c,x,y,w,h)
func btn(t,x,y,w,cb):
 var c=Button.new()
 c.text=t
 c.pressed.connect(cb)
 return ui(c,x,y,w,46)
func opt(arr,x,y,i=0):
 var c=OptionButton.new()
 for v in arr:c.add_item(str(v))
 c.select(i)
 return ui(c,x,y,283,44)
func clear():
 board.reset()
 if panel:
  remove_child(panel)
  panel.queue_free()
 panel=Control.new()
 panel.theme=Theme.new()
 panel.theme.default_font_size=18
 for style in ["normal","hover","pressed","focus"]:
  var box=StyleBoxFlat.new()
  box.bg_color=Color("203034") if style=="normal" else Color("364449")
  box.border_color=Color("d4b57c") if style!="normal" else Color("415154")
  box.set_border_width_all(2 if style=="focus" else 1)
  box.draw_center=style!="focus"
  panel.theme.set_stylebox(style,"Button",box)
 add_child(panel)
 queue_redraw()
func fit_window():
 var extent=get_viewport_rect().size
 position=((extent-Vector2(1440,900))*0.5).round()
 board.camera.size=extent.y
 board.camera.position=Vector3(extent.x*0.5-position.x,position.y-extent.y*0.5,500)
 if screen=="guide" and !game.s and panel:layout_guide(extent.x)
 queue_redraw()

func _ready():
 add_child(board)
 get_viewport().size_changed.connect(fit_window)
 fit_window()
 RenderingServer.set_default_clear_color(Color("10191c"))
 multiplayer.peer_connected.connect(connected)
 multiplayer.server_disconnected.connect(func():menu("Host disconnected"))
 multiplayer.connection_failed.connect(func():retry_connection("Connection failed. Check the address and retry."))
 multiplayer.peer_disconnected.connect(func(id):
  if net==1 and id in seats:menu("Player disconnected • session closed"))
 menu("")
 if "--host" in OS.get_cmdline_user_args():host()
 if "--join" in OS.get_cmdline_user_args():join()
func menu(msg=""):
 net=0
 multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
 game.s={}
 seats=[1]
 me=0
 clear()
 screens={}
 var start=panel.get_child_count()
 label("R U I N W R O U G H T",90,48,1100,90,52).modulate=Color("e1c58d")
 label("THE WORLD ENDED.    THE WAR DID NOT.",94,140,900,40)
 btn("Local Play",94,284,370,func():navigate("local"))
 btn("Online Play",94,346,370,func():navigate("online"))
 btn("Factions",94,408,370,open_guide)
 btn("Settings",94,488,370,func():navigate("settings"))
 btn("How to Play",94,550,370,func():navigate("help"))
 btn("Quit",94,612,370,func():get_tree().quit())
 screens.title=panel.get_children().slice(start)
 start=panel.get_child_count()
 label("Online Play",94,84,900,75,46)
 btn("Host Game",94,284,370,func():navigate("host"))
 btn("Join Game",94,346,370,func():navigate("join"))
 screens.online=panel.get_children().slice(start)
 start=panel.get_child_count()
 label("Join Game",94,84,900,75,46)
 label("Host address",94,230,450,40)
 address=LineEdit.new()
 address.text="127.0.0.1"
 ui(address,94,284,450,46)
 btn("Connect",94,350,300,join)
 label("Direct connection   /   ENet UDP 24568",94,430,800,40)
 screens.join=panel.get_children().slice(start)
 start=panel.get_child_count()
 label("Settings",94,84,900,75,46)
 btn("Toggle fullscreen",94,284,370,func():
  get_window().mode=Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN)
 screens.settings=panel.get_children().slice(start)
 start=panel.get_child_count()
 label("How to Play",94,84,900,75,46)
 label("Place two hazards each on green tiles. Then choose a formation or click a unit and a green tile to swap. Lock to continue.\n\nSelect a ready unit. Move before or after attacking and using a skill.\nEnd activation to pass. Click a green hex to react or choose Decline.\n\nEliminate all rivals or hold your own objective with one unit for three round ends.\nTime Victory compares remaining health as a share of starting health.\n\nUse the wheel to zoom and right drag to pan.",94,220,1260,480,23)
 screens.help=panel.get_children().slice(start)
 start=panel.get_child_count()
 heading=label("",94,68,1100,78,46)
 label("BATTLEFIELD",94,210,370,38).modulate=Color("e1c58d")
 label("FACTIONS",530,174,400,38).modulate=Color("e1c58d")
 seat_labels=[]
 count=opt(["2 players","3 players","4 players","5 players","6 players","7 players","8 players"],94,282)
 size=opt(["6 units • Standard","9 units • Expanded"],94,323)
 mode=opt(["Fixed damage","Bounded  ±1","Classic dice"],94,394,2)
 breaker=CheckBox.new()
 breaker.text="Experimental Breaker"
 deployment=CheckBox.new()
 deployment.text=""
 deployment.disabled=true
 deployment.button_pressed=true
 panel.add_child(deployment)
 advanced=CheckBox.new()
 advanced.text="Advanced rules"
 ui(advanced,94,395,350,40)
 advanced.toggled.connect(func(on):
  mode.visible=on
  breaker.visible=on)
 mode.position.y=447
 timed=CheckBox.new()
 timed.text="Time Victory"
 ui(timed,820,610,160,40)
 timed.button_pressed=true
 timed.toggled.connect(func(on):limit.visible=on)
 label("Skirmish   •   Required",94,610,350,40)
 control=CheckBox.new()
 control.text="Objective Victory"
 control.button_pressed=true
 ui(control,530,610,250,32)

 limit=SpinBox.new()
 limit.min_value=1
 limit.suffix="rounds"
 limit.max_value=999
 ui(limit,970,610,130,36)
 reaction_label=label("Reaction sec",1110,610,130,36,16)
 seconds=SpinBox.new()
 seconds.min_value=1
 seconds.max_value=600
 seconds.value=30
 ui(seconds,1240,610,100,36)
 size.item_selected.connect(func(_i):update_seats(count.selected))
 ui(breaker,94,505,370,40)
 picks=[]
 for i in 8:
  var x=530+395*(i%2)
  var y=234+94*floori(i/2.0)
  seat_labels.append(label("P%d"%(i+1),x,y,50,44))
  seat_labels[i].modulate=Color(colors[i])
  picks.append(opt(game.N,x+50,y,i))
 map_info=label("",94,154,400,40,17)
 count.item_selected.connect(update_seats)
 update_seats(0)
 proceed=btn("",935,770,390,func():
  if screen=="host":host()
  else:begin())
 screens.local=panel.get_children().slice(start)
 screens.host=screens.local
 back_button=btn("Back",94,770,200,go_back)
 info=label(msg,94,690,1240,52,21)
 navigate("title")
 info.text=msg
var screens={}
var screen=""
var seat_labels=[]
var heading
var advanced
var timed
var proceed
var back_button
var reaction_label
func navigate(page):
 screen=page
 for c in panel.get_children():c.hide()
 for c in screens[page]:c.show()
 back_button.visible=page!="title"
 info.show()
 info.text=""
 if page in ["local","host"]:
  deployment.hide()
  heading.text="Local Play" if page=="local" else "Host Game"
  proceed.text="Continue to Deployment" if page=="local" else "Host Game"
  seconds.visible=page=="host"
  reaction_label.visible=seconds.visible
  limit.visible=timed.button_pressed
  mode.visible=advanced.button_pressed
  breaker.visible=advanced.button_pressed
  show_seats()
 for c in screens[page]:
  if c.visible and c.focus_mode==Control.FOCUS_ALL:
   c.grab_focus()
   break
func go_back():
 if screen=="guide":
  menu()
  return
 if net:
  retry_connection("")
  return
 navigate("online" if screen in ["host","join"] else "title")
func retry_connection(message):
 net=0
 seats=[1]
 multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
 navigate(screen)
 info.text=message
func show_seats():
 for i in 8:
  picks[i].visible=i<count.selected+2
  seat_labels[i].visible=picks[i].visible
func update_seats(n):
 limit.value=8+n+size.selected*2
 show_seats()
 var dimensions=game.Layout.dimensions(n+2)
 map_info.text="%d × %d hexes  •  %d tiles"%[dimensions.x,dimensions.y,dimensions.x*dimensions.y]
func host():
 var peer=ENetMultiplayerPeer.new()
 if peer.create_server(24568,count.selected+1)!=OK:
  info.text="Port unavailable"
  return
 net=1
 multiplayer.multiplayer_peer=peer
 wait_screen("Hosting • waiting for players")
func join():
 var peer=ENetMultiplayerPeer.new()
 if peer.create_client(address.text.strip_edges(),24568)!=OK:
  info.text="Invalid address"
  return
 net=2
 multiplayer.multiplayer_peer=peer
 wait_screen("Connecting • waiting for host")
func wait_screen(t):
 for c in panel.get_children():c.hide()
 info.show()
 info.text=t
 back_button.show()
 back_button.grab_focus()
func connected(id):
 if net!=1:return
 seats.append(id)
 info.text="Connected %d / %d"%[seats.size(),count.selected+2]
 if seats.size()==count.selected+2:
  multiplayer.multiplayer_peer.refuse_new_connections=true
  begin()
func begin():
 var fs=[]
 for i in count.selected+2:fs.append(picks[i].selected)
 game.start(fs,6 if size.selected==0 else 9,mode.selected,breaker.button_pressed,{"deploy":deployment.button_pressed and "--probe" not in OS.get_cmdline_user_args(),"control":control.button_pressed,"cap":int(limit.value) if timed.button_pressed else 0,"seconds":int(seconds.value)})
 prompt_rev=-1
 hud()
 sync()
func hud():
 clear()
 zoom=1
 pan=Vector2.ZERO
 action="Move"
 for j in 5:
  var choice=["Manual","Line","Guard","Flank","Lock"][j]
  var button=btn("Lock formation" if choice=="Lock" else choice,42+j*180,808,165,send.bind(choice,Vector2i.ZERO))
  button.set_meta("deploy",true)
 aiming=false
 unit_buttons={}
 for key in ["Move","Attack","Arc","Heal","Skill","Claim","Brace"]:
  var b=btn(key,0,0,90,choose.bind(key))
  b.add_theme_font_size_override("font_size",16)
  b.set_meta("unit_action",true)
  b.hide()
  unit_buttons[key]=b
 btn("End activation",0,0,180,finish)
 btn("Centre",0,0,120,centre)
 btn("Decline",0,0,130,func():send("Decline",Vector2i.ZERO))
 btn("Cancel target",0,0,155,cancel_target)
 if game.s.get("practice",false):
  btn("Reset",0,0,120,practice_start)
  if game.s.fs[0] in [0,1]:btn("Try reaction",0,0,155,practice_example).tooltip_text="Reset the scenario and trigger a reaction"
  btn("Factions",0,0,130,open_guide)
 else:
  btn("Delay",0,0,110,delay)
  concede_button=btn("Concede",0,0,130,confirm_concede)
  btn("Leave",0,0,110,menu)

var unit_buttons={}
var aiming=false
func cancel_target():
 aiming=false
 action="Move"
 queue_redraw()

func field():
 return Rect2(-position.x,84-position.y,1100+2*position.x,706+2*position.y)

func layout_actions(u):
 var s=game.s
 var area=field()
 var mine=!net or me==game.actor()
 var offset=area.end.x+310
 for c in panel.get_children():
  if !(c is Button) or c.has_meta("unit_action"):continue
  var show_it=!s.deploy and !s.end
  if c.has_meta("deploy"):show_it=s.deploy and !game.placing_hazards() and mine
  elif c.text in ["Leave","Factions","Centre"]:show_it=true
  elif c.text=="Decline":show_it=mine and s.pending.get("optional",false)
  elif c.text=="End activation":show_it=mine and !s.pending and !s.end and s.sel>=0
  elif c.text=="Cancel target":show_it=aiming and mine and !s.pending and s.sel>=0
  elif c.text=="Delay":
   show_it=false
   if mine and !s.deploy and !s.end and !s.pending and s.sel<0 and !s.passed.has(s.turn):
    var ready=[]
    ready.resize(s.n)
    ready.fill(0)
    for x in s.units:
     if x.h and !x.done:ready[x.i]+=1
    show_it=ready[s.turn]<ready.max()
  c.visible=show_it
  if show_it:
   if c.has_meta("deploy"):c.position.y=area.end.y+28
   else:
    offset-=c.size.x
    c.position=Vector2(offset,area.end.y+28)
    offset-=14
 var buttons=[]
 var width=0.0
 for key in unit_buttons:
  var b=unit_buttons[key]
  if !u or !mine or aiming or s.pending or s.end:
   b.hide()
   continue
  var possible=false
  for p in s.tiles:
   if game.legal(u,key,p):
    possible=true
    break
  if !possible:
   b.hide()
   continue
  var caption=key
  if key=="Attack" and u.name=="Vitriol Projector":caption="Melee"
  if key=="Arc":caption="Vitriol Arc"
  if key=="Skill" and u.f<2:
   caption=[["","","","","Bulwark","Cover"],["","","Revive","","Mandate","Rally"]][u.f][u.k]
  b.text=caption
  b.size=Vector2(maxf(68,b.get_combined_minimum_size().x+20),36)
  b.show()
  buttons.append(b)
  width+=b.size.x+4
 if buttons.is_empty():return
 var anchor=pos(u.p)
 var left=clampf(anchor.x-width/2,area.position.x+8,area.end.x-width-8)
 var y=anchor.y+radius()*0.72+5
 if y+40>area.end.y:y=anchor.y-radius()*0.72-43
 y=clampf(y,area.position.y+4,area.end.y-42)
 for b in buttons:
  b.position=Vector2(left,y)
  left+=b.size.x+4

func confirm_concede():
 if concede_button.text!="Confirm":
  concede_button.text="Confirm"
  return
 concede_button.text="Concede"
 send("Concede",Vector2i.ZERO)
func brace():
 if game.s.sel>=0:send("Brace",game.s.units[game.s.sel].p)
func delay():
 send("Delay",Vector2i.ZERO)
func centre():
 pan=Vector2.ZERO
 zoom=1
 queue_redraw()
func choose(a):
 if a=="Brace":
  brace()
  return
 aiming=true
 action=a
 queue_redraw()
func finish():
 send("End",Vector2i.ZERO)
func sync():
 if net==1:
  for i in range(1,seats.size()):receive.rpc_id(seats[i],game.s,i)
 queue_redraw()
@rpc("authority","call_remote","reliable")
func receive(state,id):
 if !game.s:hud()
 me=id
 game.s=state
 action="Move"
 aiming=false
 queue_redraw()
@rpc("any_peer","call_remote","reliable")
func request(a:String,p:Vector2i,rev:int):
 if net==1 and game.s and rev==game.s.rev:
  var seat=seats.find(multiplayer.get_remote_sender_id())
  if seat<0:return
  if a=="Concede":
   if game.concede(seat):sync()
   return
  if seat!=game.actor():return
  if game.play(a,p):
   cancel_target()
   sync()
func send(a,p):
 if net and me!=game.actor() and a!="Concede":return
 if net==2:request.rpc_id(1,a,p,game.s.rev)
 elif a=="Concede":
  if game.concede(me if net else game.actor()):sync()
 elif game.play(a,p):
  aiming=false
  action="Move"
  sync()
func radius():
 # Fit both axes to the playable viewport, accounting for staggered rows.
 var horizontal=(field().size.x-40)/(sqrt(3.0)*(game.s.w+0.5))
 var vertical=(field().size.y-26)/(1.5*(game.s.height-1)+2)
 return minf(horizontal,vertical)*zoom
func pos(p):
 return field().get_center()+pan+Vector2(sqrt(3.0)*(p.x+p.y*0.5-(game.s.w-0.5)/2),1.5*(p.y-(game.s.height-1)/2.0))*radius()
func board_command(p):
 if game.placing_hazards():return "Hazard"
 if game.s.deploy:return "Place"
 if game.s.pending:return "Choose"
 if game.s.sel<0:return "Select"
 var target=game.at(p)
 if game.s.preview and target and target.i==game.s.turn and target.h and !target.done and !target.pin:
  if !game.legal(game.s.units[game.s.sel],action,p):return "Select"
 return action

func _unhandled_input(e):
 if !game.s and e.is_action_pressed("ui_cancel") and screen!="title":
  go_back()
  return
 if !game.s:return
 if e.is_action_pressed("ui_cancel"):
  cancel_target()
  return
 if e is InputEventMouse:e=make_input_local(e)
 if e is InputEventMouseMotion:
  if not field().has_point(e.position):
   hover=Vector2i(-100,-100)
   queue_redraw()
   return
  if e.button_mask&MOUSE_BUTTON_MASK_RIGHT:pan+=e.relative
  hover=Vector2i(-100,-100)
  var best=radius()
  for p in game.s.tiles:
   var d=pos(p).distance_to(e.position)
   if d<best:
    hover=p
    best=d
  queue_redraw()
 if e is InputEventMouseButton and e.pressed:
  if not field().has_point(e.position):return
  if e.button_index==1:
   var hit_cell=Vector2i(-100,-100)
   var closest=radius()
   for cell in game.s.tiles:
    var distance=pos(cell).distance_to(e.position)
    if distance<closest:
     closest=distance
     hit_cell=cell
   if aiming and game.s.sel>=0 and hit_cell==game.s.units[game.s.sel].p and !game.legal(game.s.units[game.s.sel],action,hit_cell):cancel_target()
   else:send(board_command(hit_cell),hit_cell)
  elif e.button_index in [4,5]:zoom=clampf(zoom*(1.12 if e.button_index==4 else 0.89),0.7,4)
  queue_redraw()
func ink(t,x,y,sz=18,col="e3e7dc"):
 if x==1120:x+=position.x
 elif y==51:
  y-=position.y
  if x==1200:x+=position.x
  if x==42:x-=position.x
 elif y==840:y+=position.y
 draw_string(ThemeDB.fallback_font,Vector2(x,y),str(t),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,Color(col))
func _draw():
 var s=game.s
 if !s:return
 var u=s.units[s.sel] if s.sel>=0 else {}
 layout_actions(u)
 var r=radius()
 for p in s.tiles:
  var v=pos(p)
  var poly=PackedVector2Array()
  for i in 6:poly.append(v+Vector2.UP.rotated(i*PI/3)*(r-1.4))
  var tile=s.tiles[p]
  var c="374648" if (p.x+p.y)%2 else "304044"
  if tile.terrain:c="854935" if tile.terrain=="!" else "665571"
  if tile.owner>=0:c="806839"
  if game.placing_hazards():
   if game.hazard_legal(p):c="487d69"
  elif s.deploy:
   if Vector2i(p.x+floori(p.y/2.0),p.y) in game.Layout.layout(s.n).spawns[game.actor()]:c="487d69"
   if s.placing>=0 and s.units[s.placing].p==p:c="c68a45"
  elif s.pending:
   if p in s.pending.options:c="487d69"
  elif u and game.legal(u,action,p):c="487d69" if action=="Move" else "9e5548"
  board.tile(p,v,r,c)
  if p==hover or (u and u.p==p):
   poly.append(poly[0])
   draw_polyline(poly,Color.WHITE,2)
  if tile.owner>=0:
   var objective_color=Color(colors[tile.owner])
   if tile.spent:objective_color=objective_color.darkened(0.5)
   draw_arc(v,r*0.67,0,TAU,24,objective_color,2.0,true)
   var objective_size=clampi(int(r*.32),10,20)
   var progress=" "+str(s.streak.get(tile.owner,0))+"/3" if s.control else ""
   ink("P%d"%(tile.owner+1)+progress,v.x-r*.5,v.y-r*.48,objective_size)
   if tile.spent:draw_line(v+Vector2(-0.26,0.22)*r,v+Vector2(0.26,-0.22)*r,objective_color,2.0)
  if tile.terrain:ink(tile.terrain,v.x-5,v.y+6)
 for x in s.units:
  var v=pos(x.p)
  if x.h:
   var col=Color(colors[x.i])
   draw_circle(v,r*.55,col.darkened(.48 if x.done else 0))
   var sz=clampi(int(r*.48),10,32)
   ink(["G","R","M","H","C","S"][x.k],v.x-sz*.36,v.y+sz*.34,sz,"10191c")
   draw_line(v+Vector2(-.52,.62)*r,v+Vector2(.52,.62)*r,Color.BLACK,4)
   draw_line(v+Vector2(-.52,.62)*r,v+Vector2(-.52+1.04*x.h/x.max,.62)*r,col,4)
   if x.pin:ink("×",v.x+10,v.y,22)
  elif x.dead:ink("†",v.x-4,v.y,22)
 var area=field()
 draw_rect(Rect2(-position.x,-position.y,1440+2*position.x,84),Color("10191c"))
 draw_rect(Rect2(-position.x,area.end.y,1440+2*position.x,110),Color("10191c"))
 draw_rect(Rect2(area.end.x,area.position.y,340,area.size.y),Color("1c292d"))
 ink("R U I N W R O U G H T",42,51,23,"e1c58d")
 ink("R %d / %s"%[s.round,str(s.cap) if s.cap else "∞"],398,51,21)
 if game.placing_hazards():
  ink("P%d   •   Place hazard %d of 2"%[game.actor()+1,1+floori(float(s.hazard_step)/s.n)],530,51,22,colors[game.actor()])
  ink("HAZARD PLACEMENT",1120,140,21,"e1c58d")
  ink("Choose a green hex in the",1120,195)
  ink("middle four rows.",1120,224)
  ink("Objective rolls",1120,305,19,"e1c58d")
  for i in s.rolls.size():ink("P%d    •    %d"%[i+1,s.rolls[i]],1120,345+i*34,18,colors[i])
  if net and game.actor()!=me:ink("Waiting for P%d"%(game.actor()+1),1120,685)
  ink("Formations follow hazard placement",54,840,20)
  return
 elif s.deploy:
  ink("P%d • Pick preset or click unit then green tile • Lock"%(game.actor()+1),530,51,18)
 elif s.pending:
  ink("P%d • %s • click green hex%s"%[game.actor()+1,s.pending.title,("  %ds"%ceili(timer)) if net and s.pending.optional else ""],545,51,18,colors[game.actor()])
 else:ink(s.end if s.end else "P%d   %s"%[s.turn+1,game.N[s.fs[s.turn]]],600,51,22,colors[s.turn])
 ink("Test Battle" if s.practice else "Hotseat" if !net else "You • P%d"%(me+1),1200,51)
 if s.deploy:
  ink("DEPLOYMENT   P%d"%(game.actor()+1),1120,130,20,"e1c58d")
  ink("Choose a preset or rearrange",1120,425,17)
  ink("units on the green tiles.",1120,450,17)
  ink("1. Click your unit.",1120,495,17)
  ink("2. Click a tile to move or swap.",1120,520,17)
  ink("3. Lock your formation.",1120,545,17)
  if s.placing>=0:ink("Selected: "+s.units[s.placing].name,1120,590,16)
  elif net and game.actor()!=me:ink("Waiting for P%d"%(game.actor()+1),1120,590,16)
 else:ink("Choose a ready unit" if !u else (action if aiming else "Selected")+"   /   "+u.name,1120,130,18,"e1c58d")
 var x=u if u else game.at(hover)
 if x:
  ink(x.name,1120,182,21,colors[x.i])
  ink("%s    %d/%d HP    %d MP"%[game.R[x.k],x.h,x.max,game.movement_left(x)],1120,215)
  draw_multiline_string(ThemeDB.fallback_font,Vector2(1120+position.x,252),x.help,HORIZONTAL_ALIGNMENT_LEFT,288,17)
 if s.tiles.has(hover):
  var t=s.tiles[hover]
  ink(("P%d objective "%(t.owner+1)+("spent" if t.spent else "ready")) if t.owner>=0 else ("Hazard" if t.terrain=="!" else "Ground"),1120,333)
 if u:
  var status="Attack ready" if u.atk else "Attack used"
  if u.name=="Vitriol Projector":status="Melee or Arc • choose one" if u.atk else "Melee and Arc spent"
  elif u.k in [2,4,5] and !u.act:status+="   •   Ability used"
  ink(status,1120,372,16)
  ink("Esc cancels targeting" if aiming else ("Free selection" if s.preview else "Activation committed"),1120,398,15,"e1c58d")
 if s.deploy:return
 ink("BATTLE RECORD",1120,425,16,"e1c58d")
 for i in s.log.size():ink(s.log[i],1120,462+i*19,16)
 if x:
  var base=game.ATTACK_BASE[x.k]
  var value=[str(base),str(base-1)+"–"+str(base+1),"2d6" if base==5 else ("1d6" if base==3 else "1d4")][s.mode]
  if x.name=="Vitriol Projector" and action=="Arc":value=["4 / 2","3–5 / 1–3","1d6+2 / 1d4"][s.mode]
  ink("Base damage  "+value+("   •   Braced" if x.get("brace",false) else ""),1120,692,15)
 ink("G Infantry    R Ranger    M Medic",1120,716,16)
 ink("H Heavy    C Captain    S Specialist",1120,740,16)
 ink("Wheel zoom   /   Right-drag pan",1120,766,16)

func _process(_delta):
 if net and game.s and game.s.pending and game.s.pending.optional:
  if prompt_rev!=game.s.rev:
   prompt_rev=game.s.rev
   timer=game.s.seconds
  timer=maxf(0,timer-_delta)
  queue_redraw()
  if net==1 and timer<=0 and game.play("Decline",Vector2i.ZERO):sync()
 if "--probe" not in OS.get_cmdline_user_args() or !game.s:return
 var s=game.s
 if s.rev>=4:
  if !has_meta("complete"):
   set_meta("complete",true)
   print("SYNC ",s.rev," ",hash(s))
   await get_tree().create_timer(0.5).timeout
   get_tree().quit()
 elif s.turn==me and get_meta("sent",-1)!=s.rev:
  set_meta("sent",s.rev)
  if s.sel<0:
   for u in s.units:
    if u.i==me:
     send("Select",u.p)
     break
  else:finish()

var guide_faction=0
var guide_role=0
const HISTORY=[
 "When the waters of Veyr began eating away at living flesh, Isera Vann gathered the surviving healers. Their successors believe the body must change if life is to endure.",
 "Namar’s archives tell of soldiers who kept answering roll call after death. To the Dominion, citizenship carries duties that outlast the body.",
 "After the Divine Silence, the faithful still gathered for judgement. The Inquisition took on the duty of keeping sacred order in a world where the gods no longer answered.",
 "The houses of the Hollow Court call the catastrophe the First Awakening. Their lords kept their titles and memories across the centuries, at the cost of a constant thirst for living blood.",
 "The scholars of the Covenant call the catastrophe the Breach. Where others saw the laws of nature fail, they saw a chance to rewrite them.",
 "In a city of foundries, craftsmen tried to preserve the knowledge of dying colleagues. Today the Ironbound carry their memories into battle in bodies of forged metal.",
 "The groves remember the Reckoning through a web of living roots. Those who join the Communion share in its strength, though some struggle to remember which thoughts were once their own.",
 "The Veilborn remember streets that no longer exist. For these wandering spirits, a single witness who remembers a lost home can keep it from disappearing forever.",
 "The Company traces its beginnings to a garrison of deserters. Its monster hunters leave the cause of the Fall to scholars. What matters to them is who promised to guard the road home."
]
const TACTICS=[
 "Form up for Bulwark, then push forward. Heal wounded allies and burn enemy remains before a Gravebinder can reach them.",
 "Use the Behemoth to break enemy lines. Evade retaliation, recover fallen troops and time the Praetor’s order before a coordinated attack.",
 "Keep Knights in pairs beside the Sentinel. Use the Inquisitor’s order before the line advances, then regroup around the Confessor for healing.",
 "Leave weakened enemies for wounded Thralls to finish. Spend the Harvester’s health to keep the front line alive, then use the Monarch to recover health on hits.",
 "Slow the front rank and open a straight lane for the Horror to pull an enemy in. Place a hazard behind them to cut off their retreat.",
 "Keep the Forge Keeper close to the Colossus. Use the Sovereign’s speed boost to close the gap before the enemy can surround your slower troops.",
 "Lay mire across the enemy’s approach. Slow anyone who gets through and drag isolated targets towards your waiting Stalkers.",
 "Slip through occupied hexes to reach the back line. Swap a vulnerable ally out of trouble and slow pursuit with the Spectre.",
 "Arbalists replace every Grunt in this army. Mark one target with the Pathfinder, then focus your shots. Move into clear firing lanes before shooting."
]
const DOSSIER=[
 [
 "Warders guard the surgeons of Veyr. Scorch the Fallen cleanses a slain enemy’s remains, preventing resurrection this round.",
 "Venom Slingers keep threats away from the surgical lines. A shot at range 2–3 requires clear sight and ends movement. Adjacent attacks leave movement available.",
 "Flesh Alchemists carry the work of Veyr into battle. Purge heals yourself or an adjacent ally for 1d4 once per round. From round 2, Final Intervention can save an adjacent ally at 1 HP once per battle.",
 "The Projector turns corrosive reagents into a weapon. Choose melee or aim Arc at an adjacent hex. Deal 1d6+2 ahead and 1d4 on either side to enemies. Both modes share one attack.",
 "The Artificer prepares the line for a costly advance. From round 2, use Bulwark once per battle. Other allies within two hexes take 1 less attack damage for the round, even after moving away.",
 "Siege Engineers shelter the Crucible’s advance. Once per round, use Skill on an adjacent ally to grant half cover until round end."
 ],
 [
 "A Legionary’s service survives the grave. Once per round after surviving a damaging hit, choose a free adjacent step or decline. Pinned troops cannot evade. Hazards still hurt.",
 "Marrow Archers cover the advancing dead. Ranged shots at 2–3 hexes need clear sight and end movement. Adjacent attacks leave movement available.",
 "Gravebinders restore the ranks. Heal yourself or an adjacent ally for 1d4. From round 2, instead use Skill once per battle to raise an uncleansed Legionary corpse anywhere at 3 HP. It acts next round.",
 "A Behemoth clears a path for the legion. Cinderfist pushes a surviving foe one hex after dealing damage. A blocked push pins on 5–6. Try forcing a foe onto a hazard.",
 "The Praetor’s word carries the authority of Namar. From round 2, use Imperial Mandate once per battle. Other allies within two hexes gain +1 attack damage for the round, even after leaving formation.",
 "Tomb Heralds recall soldiers to duty. Once per round use Skill on an adjacent ally to clear Pin and grant +1 MP for the round."
 ],
 ["Gain +1 attack damage while adjacent to another Penitent Knight. Keep the pair together as they advance.","Shoot along a clear line at range 2–3. A ranged shot ends movement. Attacking an adjacent enemy leaves movement available.","Heal yourself or an adjacent ally for 1d4. Use Skill on your own hex to restore 3 HP to each adjacent ally. Skill is available once per battle from round 2.","Adjacent allies take 1 less attack damage. Stand beside the Knights to protect them while they hold formation.","Grant other allies within two hexes +2 attack damage for the round. Issue the order before they break formation. Skill is available once per battle from round 2.","Grant an adjacent ally +1 attack damage for the round. Choose a fighter who still has an attack available."],
 ["Recover 2 HP on a kill. Seek out a wounded enemy when your Thrall needs to recover health.","Shoot along a clear line at range 2–3. A ranged shot ends movement. Attacking an adjacent enemy leaves movement available.","Heal yourself or an adjacent ally for 1d4. Use Skill to spend 2 HP and restore 4 HP to a wounded adjacent ally. You need at least 3 HP. Skill is available once per battle from round 2.","At 5 HP or less, deal 2 extra attack damage. Consider striking before the Priest heals you above the threshold.","Other allies within two hexes recover 2 HP on each hit this round. Activate before your wounded fighters attack. Skill is available once per battle from round 2.","Spend 2 HP to restore 4 HP to a wounded adjacent ally. Keep at least 3 HP available before attempting the transfer."],
 ["On a damaging hit, slow the survivor by 1 MP. Strike before the enemy moves to limit their escape.","Shoot along a clear line at range 2–3. A ranged shot ends movement. Attacking an adjacent enemy leaves movement available.","Heal yourself or an adjacent ally for 1d4. Use Skill to exchange places with an adjacent ally. Skill is available once per battle from round 2.","Instead of attacking, pull an enemy two hexes away one step towards you. Choose a straight line with an empty hex between you.","Create a hazard on empty ground within two hexes. Block a retreat or punish an enemy who takes the shortest route. Skill is available once per battle from round 2.","Blink to an empty hex within three steps. Cross a crowded line to threaten an exposed flank."],
 ["Iron Husks resist the Behemoth’s push. Use their extra health to hold a contested hex while reinforcements catch up.","Shoot along a clear line at range 2–3. A ranged shot ends movement. Attacking an adjacent enemy leaves movement available.","Heal yourself or an adjacent ally for 1d4. Use Skill to fully repair an adjacent wounded ally. Save it for a badly damaged Colossus. Skill is available once per battle from round 2.","Ignore cover when attacking. Send the Colossus against enemies who rely on protection to hold their ground.","Grant other allies within two hexes +2 speed for the round. Give slower allies a head start before they move. Skill is available once per battle from round 2.","Grant an adjacent ally 1 armour for the round. Protect a front-line fighter before the enemy can strike."],
 ["On a damaging hit, slow the survivor by 1 MP. Strike before the enemy moves to limit their escape.","Shoot along a clear line at range 2–3. A ranged shot ends movement. Attacking an adjacent enemy leaves movement available.","Heal yourself or an adjacent ally for 1d4. Use Skill on your own hex to restore 3 HP to each adjacent ally. Skill is available once per battle from round 2.","Instead of attacking, pull an enemy two hexes away one step towards you. Choose a straight line with an empty hex between you.","Place mire on an empty ground hex within two steps. Choose a narrow approach to make the enemy spend extra movement. Skill is available once per battle from round 2.","Place mire on an empty ground hex within two steps. Choose a narrow approach to make the enemy spend extra movement."],
 ["Move through an occupied hex to land directly beyond it. Pay the landing cost plus 1 MP and keep the destination clear.","Shoot along a clear line at range 2–3. A ranged shot ends movement. Attacking an adjacent enemy leaves movement available.","Heal yourself or an adjacent ally for 1d4. Use Skill to exchange places with an adjacent ally. Skill is available once per battle from round 2.","Slow a surviving target by 2 MP on hit. Strike a mobile enemy before it can reach your fragile allies.","Grant other allies within two hexes +2 speed for the round. Give slower allies a head start before they move. Skill is available once per battle from round 2.","Blink to an empty hex within three steps. Cross a crowded line to threaten an exposed flank."],
 ["","Shoot along a clear line at range 2–3. A ranged shot ends movement. Attacking an adjacent enemy leaves movement available. Hits slow survivors by 1 MP.","Heal yourself or an adjacent ally for 1d4. Use Skill to restore 5 HP to a wounded adjacent ally. Skill is available once per battle from round 2.","Retaliate for 2 damage when you survive an adjacent attack. Keep enemies close and shield the firing line.","Grant other allies within two hexes +1 attack damage for the round. Gather your Arbalists before calling the volley. Skill is available once per battle from round 2.","Mark an enemy within four hexes to increase the damage it takes by 1. Pick a target several Arbalists can reach."]
]
func guide_text(copy,x,y,w,h):
 var line=Label.new()
 line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 line.vertical_alignment=VERTICAL_ALIGNMENT_TOP
 line.add_theme_font_size_override("font_size",21)
 line.size=Vector2(w,h)
 line.text=copy
 line.set_meta("paragraph",true)
 ui(line,x,y,w,h)
 line.set_meta("base_rect",Rect2(x,y,w,h))
 return line

func layout_guide(width):
 # Keep text readable on ultrawide displays without stretching every line.
 var extra=clampf((width-1440.0)*0.5,0,190)
 for child in panel.get_children():
  if !child.has_meta("base_rect"):child.set_meta("base_rect",child.get_rect())
  var original=child.get_meta("base_rect")
  var left=original.position.x<710
  child.position.x=original.position.x+(-extra if left else extra*0.25)
  if child.has_meta("paragraph"):
   child.size=Vector2(original.size.x+extra*0.75,original.size.y)
func choose_faction(index):
 guide_faction=index
 guide_role=1 if index==8 else 0
 open_guide()
func choose_role(index):
 guide_role=index
 open_guide()
func open_guide():
 game.s={}
 screen="guide"
 clear()
 var faction=guide_faction
 var data=preload("res://rules.gd").new()
 data.start([faction,data.practice_opponent(faction)],9,2,false,{"seed":1})
 label("F A C T I O N S",80,36,500,46,23).modulate=Color("e1c58d")
 var picker=opt(game.N,80,106,faction)
 picker.name="FactionPicker"
 picker.size.x=394
 picker.item_selected.connect(choose_faction)
 var accent=Color(colors[faction]) if faction<colors.size() else Color("dfbb83")
 label(game.N[faction],80,190,630,72,40).modulate=accent
 guide_text(HISTORY[faction],80,282,554,180)
 label("Battlefield tactics",80,472,530,44,24).modulate=Color("e1c58d")
 guide_text(TACTICS[faction],80,538,554,170)
 for k in 6:
  var pick=btn(game.R[k],710+(k%3)*214,193+floori(k/3.0)*60,201,choose_role.bind(k))
  if faction==8 and k==0:
   pick.disabled=true
   pick.text="No Grunts"
  if k==guide_role:
   pick.modulate=Color("e1c58d")
   pick.grab_focus()
 var unit=data.s.units[[0,8,5,3,4,7][guide_role]]
 label(unit.name,710,339,654,55,31).modulate=accent
 var reach="1–3" if unit.k==1 else "1"
 label("%d HP     %d MP     %s damage     Range %s"%[unit.max,unit.m,data.dice_profile(unit.k),reach],710,411,670,46,21)
 guide_text(DOSSIER[faction][unit.k],710,482,625,240)
 btn("Back",80,786,196,go_back)
 label("Round 4   /   Solo practice",710,786,326,46,18)
 btn("Test Battle",1040,786,300,practice_start)
 layout_guide(get_viewport_rect().size.x)
func practice_start():
 game.start_practice(guide_faction)
 hover=Vector2i(-100,-100)
 hud()
func practice_example():
 practice_start()
 send("Example",Vector2i.ZERO)
