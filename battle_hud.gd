extends RefCounted
const Effects=preload("res://effects.gd")
var details
var record
var toggle
var results
var report
var rematch
var log_button
var copy_button
var log_open=false
var export_text=""
var result_text=""
var expanded=false
var last_rev=-1
var last_text=""
var flash
var hint
var elapsed=0.0
var hint_rev=-1

func reset_hint():
 elapsed=0.0
 if is_instance_valid(hint):hint.hide()

func update_hint(app,dt):
 var g=app.game
 if !is_instance_valid(hint):return
 if hint_rev!=g.s.rev:
  reset_hint()
  hint_rev=g.s.rev
 var cursor=app.get_local_mouse_position()
 if g.s.end or g.s.deploy or app.aiming or g.s.pending or !app.board_input_area().has_point(cursor) or app.get_viewport().gui_get_hovered_control():
  reset_hint()
  return
 elapsed+=dt
 if elapsed<[0.5,0.0,1.0][app.prefs.values["Tooltip delay"]] or hint.visible:return
 var x=g.at(app.hover)
 if !x or !x.h or cursor.distance_to(app.pos(x.p))>app.radius():return
 var tags=Effects.describe(g,x)
 if !tags:return
 hint.text=x.name+"\n"+"\n".join(tags.values())
 hint.reset_size()
 var area=app.field()
 var point=cursor+Vector2(20,18)
 if point.y+hint.size.y>area.end.y:point.y=cursor.y-hint.size.y-18
 hint.position=point.clamp(area.position,area.end-hint.size)
 hint.show()
var last_events=0

func box(parent,font):
 var node=RichTextLabel.new()
 parent.add_child(node)
 node.add_theme_font_size_override("normal_font_size",font)
 node.add_theme_color_override("default_color",Color("e3e7dc"))
 node.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 node.selection_enabled=true
 node.focus_mode=Control.FOCUS_ALL
 var bg=StyleBoxFlat.new()
 bg.bg_color=Color("1c292d")
 bg.set_content_margin_all(8)
 node.add_theme_stylebox_override("normal",bg)
 return node

func build(app):
 expanded=app.prefs.values.Record==1
 last_rev=-1
 last_events=0
 last_text=""
 var fs=17+3*app.prefs.values["Battle text"]
 hint=Label.new()
 hint.mouse_filter=Control.MOUSE_FILTER_IGNORE
 hint.add_theme_font_size_override("font_size",fs)
 var style=StyleBoxFlat.new()
 style.bg_color=Color("10191c")
 style.set_content_margin_all(10)
 style.border_color=Color("d6bd83")
 style.set_border_width_all(1)
 hint.add_theme_stylebox_override("normal",style)
 app.panel.add_child(hint)
 reset_hint()
 details=box(app.panel,fs)
 record=box(app.panel,fs-1)
 toggle=app.btn("Battle record",0,0,294,func():
  expanded=!expanded
  last_rev=-1
  app.queue_redraw())
 toggle.set_meta("hud",true)
 flash=ColorRect.new()
 flash.color=Color("d6bd83")
 flash.mouse_filter=Control.MOUSE_FILTER_IGNORE
 app.panel.add_child(flash)
 results=Panel.new()
 results.size=Vector2(1310,786)
 results.position=Vector2(65,57)
 var bg=StyleBoxFlat.new()
 bg.bg_color=Color("10191c")
 bg.border_color=Color("d6bd83")
 bg.set_border_width_all(2)
 results.add_theme_stylebox_override("panel",bg)
 app.panel.add_child(results)
 report=box(results,fs+2)
 report.position=Vector2(40,36)
 report.size=Vector2(1230,540)
 log_open=false
 export_text=""
 result_text=""
 log_button=button("View full log",50,toggle_log)
 log_button.position.y=606
 copy_button=button("Copy full log to clipboard",470,copy_log)
 copy_button.position.y=606
 rematch=button("Rematch",50,app.rematch)
 button("Choose hunt" if app.game.s.has("boss") else "Return to lobby",470,app.return_lobby)
 button("Main menu",890,app.menu)
 hide_all()

func button(title,x,cb):
 var b=Button.new()
 b.text=title
 b.position=Vector2(x,696)
 b.size=Vector2(365,56)
 b.pressed.connect(cb)
 results.add_child(b)
 return b

func hide_all():
 for c in [hint,details,record,toggle,results,flash]:c.hide()

func toggle_log():
 log_open=!log_open
 log_button.text="Back to results" if log_open else "View full log"
 report.text=export_text if log_open else result_text
 report.scroll_to_line(0)

func copy_log():
 if !export_text:return
 DisplayServer.clipboard_set(export_text)
 if DisplayServer.clipboard_get().replace("\r\n","\n")==export_text:
  copy_button.text="Copied to clipboard"
 else:
  if !log_open:toggle_log()
  report.select_all()
  report.grab_focus()
  copy_button.text="Selected • press Ctrl+C"

static func full_log(g,online):
 var s=g.s
 var mode="Boss Hunt" if s.has("boss") else ("Online" if online else "Hotseat")
 var lines=["RUINWROUGHT / "+mode,"Standard • 6 units" if s.army==6 else "Expanded • 9 units"]
 if s.has("boss"):
  lines.append("%s • %s • %d starting HP"%[s.boss.name,g.Titan.LEVELS[s.difficulty],s.boss.max])
  lines.append("Boss starts at "+g.cell_name(g.hex(4,4)))
 else:
  lines.append("Damage • "+["Fixed","Bounded","Classic"][s.mode])
  for p in s.tiles:
   var owner=s.tiles[p].owner
   if owner>=0:lines.append("P%d objective %s"%[owner+1,g.cell_name(p)])
 for i in (1 if s.has("boss") else s.n):
  lines.append("P%d • %s"%[i+1,g.N[s.fs[i]]])
 lines.append("Round limit • "+(str(s.cap) if s.cap else "None"))
 lines.append("Coordinates • (column,row) starting at (1,1)")
 lines.append("\nBATTLE RECORD • oldest first")
 lines.append_array(g.history)
 lines.append("\nRESULT • "+s.end+" • Round "+str(s.round))
 if s.has("boss"):
  lines.append("Boss HP remaining • %d/%d"%[s.boss.h,s.boss.max])
 else:lines.append(s.result)
 for unit in s.units:
  lines.append("%s • %d/%d HP • %d dealt • %d taken • %d healed"%[g.describe_unit(unit),unit.h,unit.max,unit.dealt,unit.taken,unit.restored])
 return "\n".join(lines)

static func summary(g):
 if g.s.has("boss"):return g.Titan.report(g)
 var s=g.s
 var title="Draw" if s.winner<0 else "P%d • %s wins"%[s.winner+1,g.N[s.fs[s.winner]]]
 var rows=[title,"","%s victory condition   /   Round %d"%[s.result,s.round],""]
 var best=0
 var mvp="No combat recorded"
 for i in s.n:
  var total=[0,0,0,0,0]
  for u in s.units:
   if u.i!=i:continue
   var score=u.dealt+u.restored+5*u.kills
   if score>best:
    best=score
    mvp="P%d • %s (unit %d)"%[i+1,u.name,1+s.units.find(u)%s.army]
   var stats=[u.kills,u.losses,u.dealt,u.taken,u.restored]
   for j in 5:total[j]+=stats[j]
  rows.append("P%d   %s     /     "%[i+1,g.N[s.fs[i]]]+"%d kills    %d losses    %d dealt    %d taken    %d healed"%total)
 rows.append("")
 rows.append("MVP   /   "+mvp)
 rows.append("Score = damage dealt + health restored + 5 per elimination")
 return "\n".join(rows)

func refresh(app,u,prediction):
 var g=app.game
 var s=g.s
 if s.deploy:
  hide_all()
  return
 if s.end:
  hide_all()
  results.show()
  if last_rev!=s.rev or !export_text:
   result_text=summary(g)
   export_text=full_log(g,app.net!=0)
   report.text=export_text if log_open else result_text
  rematch.disabled=app.net==2
  rematch.text="Retry" if s.has("boss") else "Waiting for host" if app.net==2 else "Rematch"
  last_rev=s.rev
  return
 results.hide()
 var area=app.field()
 var x=area.end.x+14
 var y=area.position.y+12
 var h=area.size.y-24
 if s.has("boss"):
  var at_risk=0
  for unit in s.units:
   if unit.h and unit.p in s.danger:at_risk+=1
  if s.links and s.difficulty<2:
   at_risk=0
   for pair in s.links:
    var entry=g.at(pair[0])
    if entry and entry.h:at_risk+=1
  app.ink("%s   %d/%d HP"%[s.boss.name,s.boss.h,s.boss.max],x+6,y+20,16,"efce94")
  app.draw_rect(Rect2(x+6,y+32,290,6),Color("503531"))
  app.draw_rect(Rect2(x+6,y+32,290.0*s.boss.h/s.boss.max,6),Color("ec916f"))
  if s.warning:app.ink(s.warning,x+6,y+64,20,"ffa68a")
  if s.round==s.cap:app.ink("FINAL ROUND • Kill the Titan",x+6,y+65,19,"ff9678")
  elif s.pattern=="Ink echoes" and s.difficulty<2:app.ink("Occupy a mark to block a spawn",x+6,y+90,16)
  elif s.difficulty<2:app.ink("Round end   /   %d threatened"%at_risk,x+6,y+90,17)
  else:app.ink("Round end   /   Tiles hidden",x+6,y+90,17)
  var left=s.cap-s.round+1
  var charge="Worldbreaker • %d rounds left"%left if left>1 else "Worldbreaker hits at round end"
  if s.encounter:
   charge=["","Separate marked allies","Exchange linked positions","Flooded rows cost 2 MP","E • Destroy echoes to interrupt","Keep clear of the blade"][s.encounter]
   if s.difficulty==2:charge="Hard • Attack name only"
  app.ink(charge,x+6,y+116,17,"ff9678" if s.cap and left<=2 else "efce94")
  h-=132
  y+=132
 var compact=!expanded or app.aiming
 var split=floori(h*0.64) if compact else 0
 details.visible=compact
 details.position=Vector2(x,y)
 details.size=Vector2(310,maxi(1,split-6))
 var lines=["Choose a ready unit" if !u else (app.action if app.aiming else "Selected")+"  /  "+u.name]
 if prediction.lines:
  lines.append_array(prediction.lines)
  lines.append("Esc cancels targeting")
 var target=g.at(app.hover)
 var inspected=target if target and target.h else u
 if s.has("boss") and app.hover in s.danger:
  if s.echo_hits and app.hover not in s.impact:lines.append("Echo strike • 1d4")
  elif s.encounter:lines.append("Marked • "+s.pattern)
  else:lines.append("Impact %d • %dd6 at round end"%[1+s.danger.find(app.hover),s.dice])
 if s.get("encounter",0)==2 and s.difficulty<2:
  for pair in s.links:
   if app.hover==pair[0]:lines.append("Entry • travels to the strike")
   if app.hover==pair[1]:lines.append("Exit • swaps before damage")
 if s.has("boss") and s.flood.has(app.hover.y):lines.append("Flood • 2 MP through round %d"%s.flood[app.hover.y])
 if inspected.get("boss",false):
  lines.append(inspected.help)
  if inspected.mark:lines.append("Marked • +1 incoming damage")
 elif inspected.has("id") and inspected.i==1 and s.has("boss"):
  lines.append("Ink echo • %d/3 HP"%inspected.h)
  lines.append(inspected.help)
 elif inspected:
  var a=inspected
  lines.append("P%d  •  %s"%[a.i+1,a.name])
  lines.append("%s   %d/%d HP   %d MP"%[g.R[a.k],a.h,a.max,g.movement_left(a)])
  var base=g.ATTACK_BASE[a.k]
  lines.append("Attack %s   •   Range %s"%[[str(base),"%d–%d"%[base-1,base+1],g.dice_profile(a.k)][s.mode],"1–3" if a.k==1 else "1"])
  var tags=Effects.describe(g,a)
  for symbol in tags:lines.append(symbol+"   "+tags[symbol])
  if a.help not in lines:lines.append(a.help)
 if s.tiles.has(app.hover):
  var tile=s.tiles[app.hover]
  if tile.owner>=0:lines.append("P%d objective • "%(tile.owner+1)+("spent" if tile.spent else "ready"))
  elif tile.terrain:lines.append("Hazard • 1d4" if tile.terrain=="!" else "Mire • 2 MP")
 if u:
  if inspected!=u:lines.append("Selected • "+u.name)
  lines.append(("Melee or Arc" if u.atk else "Melee and Arc spent") if u.name=="Vitriol Projector" else ("Attack ready" if u.atk else "Attack spent"))
  if u.k in [2,4,5]:lines.append("Action ready" if u.act else "Action spent")
  lines.append("Free selection" if s.preview else "Activation committed")
 else:lines.append("G Infantry   R Ranger   M Medic\nH Heavy   C Captain   S Specialist\nWheel zoom   /   Right-drag pan")
 var copy="\n".join(lines)
 if copy!=last_text:
  details.text=copy
  details.scroll_to_line(0)
  last_text=copy
 toggle.show()
 toggle.text="Collapse record" if expanded else "Battle record   +"
 toggle.disabled=app.aiming
 toggle.position=Vector2(x,y+split)
 record.show()
 record.position=Vector2(x,y+split+50)
 record.size=Vector2(310,h-split-50)
 if last_rev!=s.rev:
  record.text="\n\n".join(s.log if expanded else s.log.slice(0,6))
  record.scroll_to_line(0)
  last_rev=s.rev
  if s.events!=last_events and app.prefs.values.Feedback<2:
   flash.position=record.position
   flash.size=Vector2(310,3)
   flash.show()
   flash.modulate.a=1
   flash.create_tween().tween_property(flash,"modulate:a",0.0,[0.65,0.22][app.prefs.values.Feedback])
  last_events=s.events
