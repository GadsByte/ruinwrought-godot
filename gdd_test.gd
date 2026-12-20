extends SceneTree

func _init():
 var g=load("res://rules.gd").new()
 g.start([0,1],9,2,false,{"seed":42,"deploy":true})
 assert(g.s.cap==10 and g.s.units[6].k==0 and g.s.units[7].k==5)
 assert(g.s.units[8].k==1 and g.s.units.size()==18)
 var home=g.hex(g.s.rolls[0]+1,4)
 var away=g.hex(g.s.rolls[1]+1,3)
 assert(g.s.tiles[home].owner==0 and g.s.tiles[away].owner==1)
 assert(!g.play("Hazard",home) and !g.play("Hazard",g.hex(0,1)))
 assert(!g.play("Lock",Vector2i.ZERO))
 for i in 4:
  assert(g.actor()==i%2)
  assert(g.play("Hazard",g.hex(0,2+i)))
  assert(!g.play("Hazard",g.hex(0,2+i)))
 var first=g.s.units[0].p
 var ranger=g.s.units[8].p
 assert(g.play("Manual",Vector2i.ZERO))
 assert(g.play("Place",ranger))
 assert(!g.play("Place",g.s.units[9].p))
 assert(g.play("Place",first))
 assert(g.s.units[8].p==first and g.s.units[0].p==ranger)
 assert(g.play("Guard",Vector2i.ZERO))
 assert(g.play("Lock",Vector2i.ZERO))
 assert(g.play("Lock",Vector2i.ZERO))
 assert(!g.s.deploy and g.s.order.size()==2)
 var a=g.s.units[0]
 var b=g.s.units[9]
 g.shift(a,home)
 assert(!g.checkpoint())
 assert(!g.checkpoint())
 g.shift(a,g.hex(1,4))
 g.shift(a,home)
 assert(!g.checkpoint() and g.s.streak[0]==1)
 g.shift(b,away)
 g.s.streak[0]=0
 for j in 3:assert(!g.checkpoint())
 assert(!g.s.control and !g.s.end)
 g.start([0,1],6,2,false,{"seed":43})
 var heavy=g.s.units[3]
 g.shift(heavy,g.hex(1,3))
 var after=heavy.h
 g.finish(heavy)
 assert(after<10 and heavy.h<after)
 g.start([0,1],6,0,false)
 g.s.turn=0
 var attacker=g.s.units[0]
 var defender=g.s.units[6]
 g.shift(attacker,g.hex(3,3))
 g.shift(defender,g.hex(4,3))
 assert(g.play("Select",attacker.p))
 assert(g.play("Attack",defender.p))
 assert(g.s.pending and g.actor()==1)
 assert(g.play("Decline",Vector2i.ZERO))
 assert(!g.s.pending and g.s.units[6].react and g.s.units[6].h<6)
 assert(g.concede(1) and g.s.end=="Player 1 wins")
 g.start([0,1],6,2,false,{"seed":91})
 g.s.turn=0
 g.s.queue.append(0)
 g.s.units[0].slow=1
 g.s.units[0].brace=true
 var initial=g.s.units.duplicate(true)
 var random_before=g.rng.state
 assert(g.play("Select",initial[0].p))
 assert(g.movement_left(g.s.units[0])==2)
 assert(!g.play("Select",initial[6].p))
 assert(!g.play("Move",initial[1].p))
 assert(g.play("Select",initial[1].p))
 assert(g.s.units==initial and g.rng.state==random_before and g.s.queue==[0])
 assert(g.play("Move",g.hex(4,2)))
 assert(!g.play("Select",initial[0].p))
 assert(g.s.sel==1 and g.s.units[1].bonus>0 and g.s.queue.is_empty())
 assert(g.s.units[0]==initial[0])
 print("GDD regression checks complete")
 quit()
