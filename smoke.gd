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
  assert(app.timed.get_rect().end.x+10<=app.limit.position.x)
  assert(app.limit.get_rect().end.x<app.reaction_label.position.x)
  app.count.select(n-2)
  app.update_seats(n-2)
  for i in 8:assert(app.picks[i].visible==(i<n))
  app.begin()
  var state=app.game.s
  assert(state.n==n)
  var exposed=app.board_input_area()
  assert(exposed.size.y==app.get_viewport_rect().size.y)
  assert(exposed.end.x==app.field().end.x)
  app.zoom=2
  var cell_at_edge=state.units[0].p
  for y in [exposed.position.y+22,exposed.end.y-22]:
   var point=Vector2(exposed.get_center().x,y)
   app.pan+=point-app.pos(cell_at_edge)
   var motion=InputEventMouseMotion.new()
   motion.position=app.to_global(point)
   app._unhandled_input(motion)
   assert(app.hover==cell_at_edge)
  app.centre()
  var r=app.radius()
  for p in state.tiles:
   var v=app.pos(p)
   assert(v.x-r*sqrt(3.0)/2.0>=app.field().position.x and v.x+r*sqrt(3.0)/2.0<=app.field().end.x)
   assert(v.y-r>=app.field().position.y and v.y+r<=app.field().end.y)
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
 for faction in app.game.N.size():
  app.open_guide()
  var picker=app.panel.get_node("FactionPicker")
  assert(picker.item_count==app.game.N.size())
  picker.select(faction)
  picker.item_selected.emit(faction)
  assert(app.panel.get_node("FactionPicker").selected==faction)
  for role in 6:
   if faction==8 and role==0:continue
   app.choose_role(role)
   for resolution in [Vector2(1152,720),Vector2(1440,900),Vector2(1920,1080),Vector2(3440,1440)]:
    var scale_factor=minf(resolution.x/1440.0,resolution.y/900.0)
    var width=resolution.x/scale_factor
    app.layout_guide(width)
    await process_frame
    var paragraphs=0
    for child in app.panel.get_children():
     if !child.has_meta("paragraph"):continue
     paragraphs+=1
     assert(child.get_line_count()>1)
     if child.size.y>child.get_meta("base_rect").size.y+1:
      push_error(str(child.text,child.get_rect()))
      quit(1)
      return
     for other in app.panel.get_children():
      if other!=child and child.get_rect().intersects(other.get_rect()):
       push_error(str(child.text,child.get_rect(),other.text,other.get_rect()))
       quit(1)
       return
    assert(paragraphs==3)
  print("Guide layout checks passed for faction ",faction)
  app.practice_start()
  var battle=app.game
  assert(battle.s.practice and battle.s.round==4 and battle.actor()==0)
  if faction==0:
   var heavy=battle.s.units[3]
   app.send("Select",heavy.p)
   app.layout_actions(heavy)
   assert(app.unit_buttons.Attack.text=="Melee" and app.unit_buttons.Attack.visible)
   assert(app.unit_buttons.Arc.visible and !app.unit_buttons.Skill.visible)
   for offset in [Vector2.ZERO,Vector2(450,340),Vector2(-510,-300)]:
    app.pan=offset
    app.layout_actions(heavy)
    for button in app.unit_buttons.values():
     if button.visible:assert(app.field().encloses(button.get_rect()))
   app.centre()
   app.unit_buttons.Arc.pressed.emit()
   assert(app.action=="Arc")
   app.send("Arc",heavy.p+Vector2i.RIGHT)
   app.layout_actions(heavy)
   assert(!heavy.atk and !app.unit_buttons.Arc.visible and !app.unit_buttons.Attack.visible)
   app.practice_start()
  var start_units=battle.s.units.duplicate(true)
  assert(battle.s.fs[0]==faction and battle.s.fs[1]!=faction)
  if faction<2:
   app.practice_example()
   assert(battle.s.pending and battle.actor()==0)
   var dest=battle.s.pending.options[0]
   assert(battle.play("Choose",dest))
   assert(!battle.s.pending)
   if faction==0:assert(battle.s.units[0].h==1 and !battle.s.units[5].once)
   else:assert(battle.s.units[0].p==dest and !battle.s.units[0].react)
   app.practice_start()
  else:
   assert(!battle.play("Example",Vector2i.ZERO))
   app.practice_start()
  assert(battle.s.units==start_units)
  if faction==1:
   assert(battle.play("Select",battle.s.units[5].p))
   assert(battle.play("Skill",battle.s.units[6].p))
   assert(battle.s.units[6].h==3)
   if battle.s.sel>=0:assert(battle.play("End",Vector2i.ZERO))
  for unit in battle.s.units:
   if unit.i==0 and unit.h and !unit.done:
    assert(battle.play("Select",unit.p))
    if battle.s.sel>=0:assert(battle.play("End",Vector2i.ZERO))
    assert(battle.actor()==0)
  assert(battle.s.round==5 and !battle.s.end)
  app.open_guide()
  assert(app.guide_faction==faction and app.guide_role==5)
  app.go_back()
  assert(app.screen=="title")
 app.navigate("settings")
 assert(app.prefs.inputs.size()==20)
 app.navigate("local")
 app.begin()
 var match_game=app.game
 assert(match_game.s.deploy)
 for step in 4:
  for cell in match_game.s.tiles:
   if match_game.hazard_legal(cell):
    app.send("Hazard",cell)
    break
 for seat in 2:app.send("Lock",Vector2i.ZERO)
 for j in 305:match_game.note("archive entry "+str(j))
 assert(match_game.concede(1))
 app.sync()
 await process_frame
 await process_frame
 assert(app.battle_ui.results.visible and "Skirmish" in app.battle_ui.report.text)
 app.battle_ui.log_button.pressed.emit()
 var archive=app.battle_ui.report.text
 assert("Hotseat" in archive and "P2 conceded" in archive)
 assert(archive.find("archive entry 0")>=0 and archive.find("archive entry 0")<archive.find("archive entry 304"))
 assert(match_game.s.log.size()==300 and archive==app.battle_ui.export_text)
 assert("Online" in app.battle_ui.full_log(match_game,true))
 app.battle_ui.log_button.pressed.emit()
 assert("Skirmish" in app.battle_ui.report.text)
 app.rematch()
 assert(!match_game.history and !app.battle_ui.export_text)
 print("Full archive and rematch checks passed")
 assert(match_game.s.deploy and !match_game.s.end)
 app.return_lobby()
 assert(app.screen=="local")
 app.choose_faction(0)
 app.practice_start()
 var projector=match_game.s.units[3]
 app.send("Select",projector.p)
 app.choose("Arc")
 app.hover=projector.p+Vector2i.RIGHT
 var snapshot=match_game.s.duplicate(true)
 var rs=match_game.rng.state
 var prediction=app.Targeting.preview(match_game,projector,"Arc",app.hover)
 assert(prediction.cells.size()==3 and prediction.lines.size()>=6)
 assert(match_game.s==snapshot and match_game.rng.state==rs)
 app.send("Arc",app.hover)
 assert(projector.dealt>0 and match_game.s.log.size()>6)
 app.battle_ui.toggle.pressed.emit()
 await process_frame
 assert(app.battle_ui.expanded)
 app.practice_start()
 var surgeon=match_game.s.units[5]
 app.send("Select",surgeon.p)
 app.send("Heal",match_game.s.units[0].p)
 assert(surgeon.restored>0)
 app.practice_start()
 var ally=match_game.s.units[0]
 ally.arm=1
 ally.mark=1
 ally.cover=true
 assert(app.battle_ui.Effects.describe(match_game,ally).size()>=3)
 assert(match_game.damage_after(ally,6,false,false)==2)
 assert(match_game.damage_after(ally,6,false,true)==3)
 assert(match_game.damage_after(ally,6,true,false)==6)
 app.practice_example()
 assert(match_game.s.units[0].taken==0)
 assert(match_game.play("Choose",match_game.s.pending.options[0]))
 assert(match_game.s.units[0].taken==3)
 for i in 305:match_game.note(str(i))
 assert(match_game.s.log.size()==300 and match_game.s.log[0].ends_with("304"))
 app.menu()
 app.navigate("hunts")
 for choice in 3:
  app.hunt_level.select(choice)
  app.hunt_level.item_selected.emit(choice)
  await process_frame
  await process_frame
  assert(app.hunt_layout.get_rect().end.y<app.back_button.position.y)
  assert(app.hunt_layout.get_rect().end.x<=1340)
  assert(app.hunt_notes.get_line_count()>0)
 app.hunt_level.select(0)
 app.start_hunt()
 var g=app.game
 for faction in 9:
  for army in [6,9]:
   g.Titan.setup(g,faction,army)
   assert(g.s.units.size()==army and g.s.body.size()==7 and !g.placing_hazards())
   assert(g.play("Guard",Vector2i.ZERO))
   for unit in g.s.units:assert(unit.p not in g.s.body)
   assert(g.play("Lock",Vector2i.ZERO))
   assert(!g.s.deploy and g.actor()==0 and g.s.danger)
   for die in [1,3,5]:
    g.Titan.warn(g,die)
    assert(g.s.danger.size()=={1:12,3:6,5:4}[die])
    for cell in g.s.danger:assert(cell not in g.s.body and g.s.danger.count(cell)==1)
 app.retry_hunt()
 app.send("Lock",Vector2i.ZERO)
 await process_frame
 await process_frame
 var titan=g.s.boss
 var heavy=g.s.units[3]
 heavy.p=titan.p+Vector2i.LEFT*2+Vector2i.DOWN
 var aim=heavy.p+Vector2i.RIGHT
 assert(aim in g.s.body)
 app.send("Select",heavy.p)
 var arc=app.Targeting.preview(g,heavy,"Arc",aim)
 assert(arc.lines.size()==2)
 app.send("Arc",aim)
 assert(titan.taken>=3 and titan.taken<=8 and g.s.events>0)
 app.retry_hunt()
 app.send("Lock",Vector2i.ZERO)
 for unit in g.s.units:unit.done=true
 var last=g.s.units[0]
 last.done=false
 last.p=g.s.boss.p+Vector2i.LEFT*2
 g.Titan.warn(g,1)
 app.send("Select",last.p)
 app.finish()
 assert(g.s.round==2 and last.taken>0 and g.actor()==0)
 # Play through a loss without taking any offensive actions.
 for i in range(1,g.s.army):g.s.units[i].h=0
 last.h=1
 g.Titan.warn(g,1)
 app.send("Select",last.p)
 app.finish()
 assert(g.s.end=="Warband fallen")
 app.rematch()
 assert(g.s.deploy and g.s.boss.h==60 and !g.s.end)
 app.send("Lock",Vector2i.ZERO)
 g.s.boss.h=1
 g.s.units[0].p=g.s.boss.p+Vector2i.LEFT*2
 app.send("Select",g.s.units[0].p)
 app.send("Attack",g.s.boss.p+Vector2i.LEFT)
 assert(g.s.end=="Titan slain" and g.s.danger.is_empty())
 await process_frame
 await process_frame
 assert(app.battle_ui.results.visible)
 app.battle_ui.log_button.pressed.emit()
 assert("Boss Hunt" in app.battle_ui.report.text and "Titan slain" in app.battle_ui.report.text)
 app.return_lobby()
 assert(app.screen=="hunts")
 for army_size in [6,9]:
  assert(play_full_hunt(army_size))
 for level in 3:
  for army in [6,9]:check_shockwaves(level,army)
 app.hunt_level.select(2)
 app.start_hunt()
 app.send("Lock",Vector2i.ZERO)
 await process_frame
 assert(app.game.s.difficulty==2 and app.game.s.warning==app.game.s.pattern)
 app.rematch()
 assert(app.game.s.difficulty==2 and app.game.s.waves==0)
 print("Titan difficulty and shockwave checks passed")
 for difficulty in 3:
  for roster in [6,9]:
   check_deadline(difficulty,roster,false)
   check_deadline(difficulty,roster,true)
 print("Worldbreaker deadline checks passed")
 print("Titan hunt checks passed")
 app.menu()
 app.navigate("hunts")
 for encounter in range(1,6):
  app.encounter_picker.select(encounter)
  app.encounter_picker.item_selected.emit(encounter)
  await process_frame
  await process_frame
  assert(app.hunt_layout.get_rect().end.y<app.back_button.position.y)
  app.start_hunt()
  app.send("Lock",Vector2i.ZERO)
  assert(app.game.s.encounter==encounter)
  await process_frame
  app.send("Concede",Vector2i.ZERO)
  await process_frame
  app.rematch()
  assert(app.game.s.deploy and app.game.s.encounter==encounter)
  app.return_lobby()
  for army in [6,9]:
   for faction in 9:
    var sim=load("res://rules.gd").new()
    sim.Titan.setup(sim,faction,army,faction%3,encounter)
    assert(sim.play("Lock",Vector2i.ZERO))
    assert(sim.s.units.size()==army and sim.s.cap==0)
    for turn in 5:
     if sim.s.end:break
     if sim.s.difficulty==2:assert(sim.s.danger.is_empty())
     sim.Titan.resolve(sim)
     if sim.Titan.finished(sim):break
     sim.s.round+=1
     sim.Titan.warn(sim)
   if !play_full_hunt(army,encounter):
    push_error("Hunt failed: "+str([army,encounter]))
    quit(1)
    return
 check_patterns()
 print("All six hunt checks passed")
 print("Presentation checks passed")
 print("Practice scenarios passed")
 print("All seven battlefield sizes fit the initial viewport")
 quit()

# Use ordinary inputs only, with repeatable dice and no HP or position edits.
func play_full_hunt(army_size,encounter=0):
 var g=load("res://rules.gd").new()
 g.rng.seed=724
 g.Titan.setup(g,8,army_size,0,encounter)
 if !g.play("Lock",Vector2i.ZERO):return false
 for step in 600:
  var s=g.s
  if s.end:
   print("Full hunt ",s.boss.name," ",army_size," • ",s.end," in round ",s.round)
   return s.winner==0
  if s.sel<0:
   for unit in s.units:
    if unit.h and !unit.done:
     if !g.play("Select",unit.p):return false
     break
   continue
  var actor=s.units[s.sel]
  var cmd="End"
  var dest=Vector2i.ZERO
  for tile in s.body:
   if g.legal(actor,"Attack",tile):
    cmd="Attack"
    dest=tile
    break
  if cmd=="End" and (actor.atk or actor.p in s.danger):
   var best=g.dist(actor.p,s.boss.p)+10*int(actor.p in s.danger)
   for d in g.D:
    var cell=actor.p+d
    var score=g.dist(cell,s.boss.p)+10*int(cell in s.danger)
    if score<best and g.legal(actor,"Move",cell):
     best=score
     cmd="Move"
     dest=cell
  if !g.play(cmd,dest):return false
 return false

func check_shockwaves(level,army):
 var g=load("res://rules.gd").new()
 g.Titan.setup(g,0,army,level)
 assert(g.play("Lock",Vector2i.ZERO))
 var s=g.s
 var boss=s.boss
 for die in [1,3,5]:
  g.Titan.warn(g,die)
  assert(s.impact.size()=={1:12,3:6,5:4}[die])
  if level<2:
   assert(s.danger==s.impact and s.warning=="%s • %dd6"%[s.pattern,s.dice])
  else:
   assert(s.danger.is_empty() and s.warning==s.pattern and s.log[0].ends_with(s.pattern))
 var attacker=s.units[3]
 var mid=s.units[1]
 var far=s.units[2]
 attacker.p=boss.p+Vector2i.LEFT*2
 mid.p=boss.p+Vector2i.LEFT*3
 far.p=boss.p+Vector2i.LEFT*4
 attacker.h=40
 mid.h=40
 var first=floori(boss.max*0.66)
 boss.h=first+1
 assert(g.play("Select",attacker.p))
 assert(g.play("Attack",boss.p+Vector2i.LEFT))
 assert(!mid.taken and !far.taken)
 if level==0:
  assert(!attacker.taken and !s.waves)
  return
 assert(s.waves==1 and attacker.taken>=2 and attacker.taken<=12)
 var prior=attacker.taken
 g.hit(boss,1)
 assert(attacker.taken==prior)
 boss.h=floori(boss.max*0.33)+1
 g.hit(boss,1)
 assert(s.waves==2 and attacker.taken>prior and mid.taken>=2 and mid.taken<=12 and !far.taken)
 g.Titan.warn(g,1)
 prior=attacker.taken
 g.Titan.resolve(g)
 assert(attacker.taken>prior)

func check_deadline(level,army,kill):
 var g=load("res://rules.gd").new()
 g.Titan.setup(g,0,army,level)
 assert(g.play("Lock",Vector2i.ZERO))
 var s=g.s
 assert(s.cap==6)
 s.round=5
 for unit in s.units:unit.done=true
 s.impact=[]
 g.advance()
 assert(s.round==6 and !s.end and s.pattern=="Worldbreaker" and !s.danger)
 for i in army:
  var unit=s.units[i]
  assert(!s.end and g.play("Select",unit.p))
  if kill and i==army-1:
   unit.p=s.boss.p+Vector2i.LEFT*2
   s.boss.h=1
   assert(g.play("Attack",s.boss.p+Vector2i.LEFT))
  else:assert(g.play("End",Vector2i.ZERO))
 assert(s.round==6 and s.end==("Titan slain" if kill else "Worldbreaker unleashed"))
 for unit in s.units:assert((unit.h>0)==kill)
 assert(!g.play("End",Vector2i.ZERO))

func check_patterns():
 var g=load("res://rules.gd").new()
 g.rng.seed=27
 for boss_id in range(1,6):
  g.Titan.setup(g,3,6,1,boss_id)
  assert(g.play("Lock",Vector2i.ZERO))
  var s=g.s
  var first=s.units[0]
  var second=s.units[1]
  var centre=s.boss.p
  first.p=g.hex(1,6)
  second.p=g.hex(2,6)
  match boss_id:
   1:
    s.round=2
    g.Titan.warn(g)
    assert(0 in s.marked and 1 in s.marked)
    second.p=g.hex(7,6)
    g.Titan.Catalog.refresh(g)
    assert(first.p not in s.danger)
    second.p=g.hex(2,6)
    g.Titan.resolve(g)
    assert(first.taken>0 and first.slow==1)
   2:
    s.links=[[first.p,second.p]]
    s.impact=[second.p]
    g.Titan.resolve(g)
    assert(first.p==g.hex(2,6) and second.p==g.hex(1,6))
    assert(first.taken>0 and second.taken==0)
   3:
    s.row=6
    s.flow=1
    s.impact=[second.p,first.p]
    g.Titan.resolve(g)
    assert(first.p==g.hex(2,6) and second.p==g.hex(3,6))
    assert(g.cost(g.hex(5,6))==2)
    s.impact=[]
    for turn in [2,3]:
     s.round=turn
     s.row=turn
     g.Titan.resolve(g)
    assert(!s.flood.has(6) and s.flood.size()==2)
   4:
    s.pattern="Ink echoes"
    s.impact=[g.hex(1,5),g.hex(2,5)]
    g.Titan.resolve(g)
    assert(s.echoes.size()==2)
    s.pattern="Eruption"
    s.echo_hits=[[0,first.p],[1,second.p]]
    s.impact=[]
    g.hit(s.echoes[0],3,false,first)
    g.Titan.Catalog.refresh(g)
    assert(s.danger==[second.p])
    g.Titan.resolve(g)
    assert(first.taken==0 and second.taken>0 and !s.echoes)
   5:
    first.p=centre+Vector2i.RIGHT*2
    s.impact=[centre+Vector2i.RIGHT,first.p,centre+Vector2i.RIGHT*3]
    g.Titan.resolve(g)
    assert(first.taken>0 and s.boss.p==centre+Vector2i.RIGHT)
    s.round=2
    s.boss.h=10
    g.Titan.warn(g)
    assert(s.pattern=="Sweep" and s.impact.size()==4)
  for unit in s.units:unit.h=0
  assert(g.victory(false) and s.end=="Warband fallen")
 print("Signature patterns and defeat checks passed")
