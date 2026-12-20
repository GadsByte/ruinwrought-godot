extends Node2D
var matches=preload("res://match_controller.gd").new()
var network=preload("res://network_manager.gd").new()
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
const UnitRenderer=preload("res://unit_renderer.gd")
const Targeting=preload("res://targeting.gd")
var prefs=preload("res://preferences.gd").new()
var battle_ui=preload("res://battle_hud.gd").new()
var colors=CLASSIC.duplicate()
const CLASSIC=["83dbc1","f29370","a6baff","f4d582","df96db","99d777","65caff","eb809d"]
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
 network.name="Network"
 add_child(network)
 add_child(board)
 prefs.apply(self)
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
 btn("Boss Hunts",94,222,370,func():navigate("hunts")).modulate=Color("e1c58d")
 btn("Local Play",94,284,370,func():navigate("local"))
 btn("Online Play",94,346,370,func():navigate("online"))
 btn("Factions",94,408,370,open_guide)
 btn("Settings",94,488,370,func():navigate("settings"))
 btn("How to Play",94,550,370,func():navigate("help"))
 btn("Quit",94,612,370,func():get_tree().quit())
 screens.title=panel.get_children().slice(start)
 start=panel.get_child_count()
 build_hunt_menu()
 screens.hunts=panel.get_children().slice(start)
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
 prefs.build(self)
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
 ui(timed,798,610,156,40)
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
 ui(limit,972,610,126,40)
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
 if page=="settings":
  for key in prefs.inputs:prefs.inputs[key].select(prefs.values[key])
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
 matches.start(self,fs,6 if size.selected==0 else 9,mode.selected,breaker.button_pressed,{"deploy":deployment.button_pressed and "--probe" not in OS.get_cmdline_user_args(),"control":control.button_pressed,"cap":int(limit.value) if timed.button_pressed else 0,"seconds":int(seconds.value)})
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
 battle_ui.build(self)
 if game.s.get("practice",false):
  btn("Reset",0,0,120,practice_start)
  if game.s.fs[0] in [0,1]:btn("Try reaction",0,0,155,practice_example).tooltip_text="Reset the scenario and trigger a reaction"
  btn("Factions",0,0,130,open_guide)
 else:
  if !game.s.has("boss"):btn("Delay",0,0,110,delay)
  concede_button=btn("Concede",0,0,130,confirm_concede)
  btn("Leave",0,0,110,menu)

var unit_buttons={}
var aiming=false
func cancel_target():
 aiming=false
 action="Move"
 queue_redraw()

# Keep the initial fit and floating actions clear of the HUD. Unhandled
# pointer events can reach exposed tiles all the way to the window edges.
func board_input_area():
 return Rect2(-position,Vector2(field().size.x,get_viewport_rect().size.y))

func field():
 return Rect2(-position.x,84-position.y,1100+2*position.x,706+2*position.y)

func layout_actions(u):
 var s=game.s
 var area=field()
 var mine=!net or me==game.actor()
 var offset=area.end.x+310
 for c in panel.get_children():
  if !(c is Button) or c.has_meta("unit_action") or c.has_meta("hud"):continue
  if s.end:
   c.hide()
   continue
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
 battle_ui.reset_hint()
 if a=="Brace":
  brace()
  return
 aiming=true
 action=a
 queue_redraw()
func finish():
 send("End",Vector2i.ZERO)
func sync():
 network.sync()
var hunt_notes
var hunt_layout
func hunt_copy(parent,copy,sz,tint="e3e7dc"):
 var line=Label.new()
 line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 line.add_theme_font_size_override("font_size",sz)
 line.modulate=Color(tint)
 line.text=copy
 parent.add_child(line)
 return line

func hunt_picker(parent,items,index):
 var picker=OptionButton.new()
 for item in items:picker.add_item(item)
 picker.select(index)
 picker.custom_minimum_size.y=46
 parent.add_child(picker)
 return picker

const Hunts=preload("res://encounters.gd")
var encounter_picker
var encounter_index=0
var hunt_title
var hunt_brief
var hunt_tip
var hunt_meta

func select_encounter(i):
 encounter_index=i
 hunt_title.text=Hunts.PROMISE[i]
 hunt_brief.text=Hunts.BRIEF[i]
 hunt_tip.text=Hunts.TIPS[i]
 hunt_meta.text="Offline   •   Classic dice   •   "+("6 rounds" if i==0 else "No round limit")
 for j in 2:
  hunt_size.set_item_text(j,("%s   /   %d units   /   %d boss HP"%[["Standard","Expanded"][j],6+j*3,Hunts.HP[i]*(2+j)/2]))
 show_hunt_rules(hunt_level.selected)

func show_hunt_rules(index):
 var warnings="Only the attack name is shown." if index==2 else "Watch the numbered hexes before ending the round."
 var response="No shockwaves on Easy." if index==0 else "At 66% and 33% HP, the Titan immediately deals 2d6 within one and then two hexes of its body."
 if encounter_index:response="Easy reduces each boss or echo roll by 1, minimum 1." if index==0 else "Full damage. No turn limit."
 hunt_notes.text=warnings+" "+response

func build_hunt_menu():
 hunt_layout=VBoxContainer.new()
 ui(hunt_layout,94,62,1233,610)
 hunt_layout.add_theme_constant_override("separation",19)
 hunt_copy(hunt_layout,"B O S S   H U N T S     /     S O L O",20,"e1c58d")
 encounter_picker=hunt_picker(hunt_layout,Hunts.NAMES,encounter_index)
 encounter_picker.add_theme_font_size_override("font_size",28)
 encounter_picker.custom_minimum_size.y=60
 hunt_title=hunt_copy(hunt_layout,"",21,"efce94")
 var row=HBoxContainer.new()
 row.add_theme_constant_override("separation",74)
 hunt_layout.add_child(row)
 var left=VBoxContainer.new()
 left.custom_minimum_size.x=430
 left.add_theme_constant_override("separation",18)
 row.add_child(left)
 hunt_copy(left,"YOUR WARBAND",19,"83dbc1")
 hunt_faction=hunt_picker(left,game.N,hunt_index)
 hunt_size=hunt_picker(left,["Standard   /   6 units   /   60 boss HP","Expanded   /   9 units   /   90 boss HP"],hunt_format)
 hunt_level=hunt_picker(left,["Easy   /   Full warnings","Medium   /   Full warnings","Hard   /   Attack name only"],hunt_difficulty)
 hunt_meta=hunt_copy(left,"Offline   •   Classic dice   •   6 rounds",17)
 var right=VBoxContainer.new()
 right.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 right.add_theme_constant_override("separation",14)
 row.add_child(right)
 hunt_copy(right,"END OF ROUND",19,"e1c58d")
 hunt_brief=hunt_copy(right,"",20)
 hunt_tip=hunt_copy(right,"",18)
 hunt_copy(right,"WARNINGS AND REACTIONS",18,"e1c58d")
 hunt_notes=hunt_copy(right,"",18)
 hunt_level.item_selected.connect(show_hunt_rules)
 encounter_picker.item_selected.connect(select_encounter)
 select_encounter(encounter_index)
 btn("Deploy warband",962,770,365,start_hunt)

var hunt_faction
var hunt_size
var hunt_index=0
var hunt_format=0
var hunt_level
var hunt_difficulty=0

func start_hunt():
 hunt_index=hunt_faction.selected
 hunt_format=hunt_size.selected
 hunt_difficulty=hunt_level.selected
 retry_hunt()

func retry_hunt():
 game.Titan.setup(game,hunt_index,6 if hunt_format==0 else 9,hunt_difficulty,encounter_index)
 hover=Vector2i(-100,-100)
 hud()

func rematch():
 if game.s.has("boss"):
  retry_hunt()
  return
 matches.replay(self)
func return_lobby():
 if game.s.has("boss"):
  menu()
  navigate("hunts")
  return
 matches.lobby(self)
func send(a,p):
 if net and me!=game.actor() and a!="Concede":return
 if net==2:network.submit(a,p)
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
 if game.s.end:return
 if e is InputEventKey and e.pressed and e.keycode==[KEY_C,KEY_HOME,KEY_SPACE][prefs.values["Centre camera"]]:
  centre()
  return
 if e is InputEventKey and e.pressed and !e.echo and !game.s.deploy and !game.s.pending:
  if e.keycode==[KEY_L,KEY_V,KEY_B][prefs.values["Toggle record"]]:
   battle_ui.toggle.pressed.emit()
   return
  if e.keycode==[KEY_M,KEY_W,KEY_G][prefs.values["Move key"]] and unit_buttons.Move.visible:
   choose("Move")
   return
  if e.keycode==[KEY_A,KEY_F,KEY_T][prefs.values["Attack key"]] and unit_buttons.Attack.visible:
   choose("Attack")
   return
  if e.keycode==[KEY_S,KEY_Q,KEY_R][prefs.values["Skill key"]]:
   for key in ["Arc","Skill","Heal"]:
    if unit_buttons[key].visible:
     choose(key)
     return
 if e is InputEventMouse:e=make_input_local(e)
 if e is InputEventMouseMotion:
  battle_ui.reset_hint()
  if not board_input_area().has_point(e.position):
   hover=Vector2i(-100,-100)
   queue_redraw()
   return
  if e.button_mask&MOUSE_BUTTON_MASK_RIGHT:pan+=e.relative*[1.0,0.6,1.6][prefs.values["Drag speed"]]
  hover=Vector2i(-100,-100)
  var best=radius()
  for p in game.s.tiles:
   var d=pos(p).distance_to(e.position)
   if d<best:
    hover=p
    best=d
  queue_redraw()
 if e is InputEventMouseButton and e.pressed:
  battle_ui.reset_hint()
  if not board_input_area().has_point(e.position):return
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
  elif e.button_index in [4,5]:zoom=clampf(zoom*pow([1.12,1.06,1.24][prefs.values["Wheel zoom"]],1 if e.button_index==4 else -1),0.7,4)
  queue_redraw()
func ink(t,x,y,sz=18,col="e3e7dc"):
 draw_string(ThemeDB.fallback_font,Vector2(x,y),str(t),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,Color(col))
func hud_text(t,x,y,sz=18,col="e3e7dc"):
 if x==1120:
  x+=position.x
 else:
  y+=position.y if y==840 else -position.y
  if x==1200:x+=position.x
  if x==42 or x==54:x-=position.x
  draw_string_outline(ThemeDB.fallback_font,Vector2(x,y),str(t),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,5,Color("081013"))
 ink(t,x,y,sz,col)

func _draw():
 var s=game.s
 if !s:return
 var u=s.units[s.sel] if s.sel>=0 else {}
 layout_actions(u)
 var r=radius()
 var prediction=Targeting.preview(game,u,action,hover) if aiming and u else {"cells":[],"lines":[]}
 board.render(self,s,u,r,prediction)
 UnitRenderer.render(self,s,r)
 var area=field()
 draw_rect(Rect2(area.end.x,area.position.y,340,area.size.y),Color("1c292d"))
 hud_text("R U I N W R O U G H T",42,51,23,"e1c58d")
 hud_text("R %d / %s"%[s.round,str(s.cap) if s.cap else "∞"],398,51,21)
 if game.placing_hazards():
  hud_text("P%d   •   Place hazard %d of 2"%[game.actor()+1,1+floori(float(s.hazard_step)/s.n)],530,51,22,colors[game.actor()])
  battle_ui.hide_all()
  hud_text("HAZARD PLACEMENT",1120,140,21,"e1c58d")
  hud_text("Choose a green hex in the",1120,195)
  hud_text("middle four rows.",1120,224)
  hud_text("Objective rolls",1120,305,19,"e1c58d")
  for i in s.rolls.size():hud_text("P%d    •    %d"%[i+1,s.rolls[i]],1120,345+i*34,18,colors[i])
  if net and game.actor()!=me:hud_text("Waiting for P%d"%(game.actor()+1),1120,685)
  hud_text("Formations follow hazard placement",54,840,20)
  return
 elif s.deploy:
  hud_text("P%d • Pick preset or click unit then green tile • Lock"%(game.actor()+1),530,51,18)
 elif s.pending:
  hud_text("P%d • %s • click green hex%s"%[game.actor()+1,s.pending.title,("  %ds"%ceili(timer)) if net and s.pending.optional else ""],545,51,18,colors[game.actor()])
 else:hud_text(s.end if s.end else "P%d   %s"%[s.turn+1,game.N[s.fs[s.turn]]],600,51,22,colors[s.turn])
 hud_text("Hunt • "+game.Titan.LEVELS[s.difficulty] if s.has("boss") else "Test Battle" if s.practice else "Hotseat" if !net else "You • P%d"%(me+1),1200,51)
 if s.deploy:
  if s.has("boss"):
   hud_text("%s • %d HP"%[s.boss.name,s.boss.h],1120,208,16,"e1c58d")
   hud_text("Target the ringed boss.",1120,246)
   hud_text("Lock to begin • "+game.Titan.LEVELS[s.difficulty],1120,280)
  hud_text("DEPLOYMENT   P%d"%(game.actor()+1),1120,130,20,"e1c58d")
  hud_text("Choose a preset or rearrange",1120,425,17)
  hud_text("units on the green tiles.",1120,450,17)
  hud_text("1. Click your unit.",1120,495,17)
  hud_text("2. Click a tile to move or swap.",1120,520,17)
  hud_text("3. Lock your formation.",1120,545,17)
  if s.placing>=0:hud_text("Selected: "+s.units[s.placing].name,1120,590,16)
  elif net and game.actor()!=me:hud_text("Waiting for P%d"%(game.actor()+1),1120,590,16)
 battle_ui.refresh(self,u,prediction)

func _process(_delta):
 if game.s:battle_ui.update_hint(self,_delta)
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
   print("SYNC ",s.rev," ",hash(s)," history ",hash(game.history))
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
const Guide=preload("res://factions.gd")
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
 guide_text(Guide.HISTORY[faction],80,282,554,180)
 label("Battlefield tactics",80,472,530,44,24).modulate=Color("e1c58d")
 guide_text(Guide.TACTICS[faction],80,538,554,170)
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
 guide_text(Guide.DOSSIER[faction][unit.k],710,482,625,240)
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
