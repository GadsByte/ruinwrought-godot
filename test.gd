extends SceneTree
func _init():
 var g=load("res://rules.gd").new()
 for n in range(2,9):
  for mode in 3:
   var fs=[]
   for i in n:fs.append((i+mode)%9)
   g.start(fs,9,mode,false)
   for step in range(g.s.cap*g.s.units.size()*12):
    if g.s.end:break
    if g.s.pending:
     assert(g.play("Choose",g.s.pending.options[0]))
    elif g.s.sel<0:
     for x in g.s.units:
      if x.i==g.s.turn and x.h and !x.done:
       assert(g.play("Select",x.p))
       break
    else:
     var u=g.s.units[g.s.sel]
     var moved=false
     for a in ["Attack","Skill","Heal","Move"]:
      for p in ([u.p]+g.D.map(func(e):return u.p+e)):
       if g.legal(u,a,p):
        assert(g.play(a,p))
        moved=true
        break
      if moved:break
     if !moved:assert(g.play("End",Vector2i.ZERO))
   assert(g.s.end!="")
   print(n," ",mode," ",g.s.end)
 quit()
