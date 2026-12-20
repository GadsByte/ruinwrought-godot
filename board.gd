extends Node3D
var tiles={}
var camera=Camera3D.new()
func _ready():
 camera.projection=Camera3D.PROJECTION_ORTHOGONAL
 camera.size=900
 camera.position=Vector3(720,-450,500)
 camera.far=1200
 add_child(camera)
 var sun=DirectionalLight3D.new()
 sun.rotation_degrees=Vector3(-25,-20,0)
 sun.light_energy=1.25
 add_child(sun)
func reset():
 for mesh in tiles.values():mesh.queue_free()
 tiles.clear()
func tile(key,v,r,c):
 if !tiles.has(key):
  var node=MeshInstance3D.new()
  var hex=CylinderMesh.new()
  hex.radial_segments=6
  hex.top_radius=0.96
  hex.bottom_radius=1
  hex.height=0.18
  node.mesh=hex
  node.rotation.x=PI/2-0.13
  node.material_override=StandardMaterial3D.new()
  add_child(node)
  tiles[key]=node
 var node=tiles[key]
 node.position=Vector3(v.x,-v.y,0)
 node.scale=Vector3.ONE*(r-0.7)
 node.material_override.albedo_color=Color(c)

# Project the board independently of token and HUD rendering.
func render(view,s,u,r,prediction):
 var game=view.game
 var action=view.action
 var zone=game.Layout.layout(s.n).spawns[game.actor()] if s.deploy else []
 for p in s.tiles:
  var v=view.pos(p)
  var poly=PackedVector2Array()
  for i in 6:poly.append(v+Vector2.UP.rotated(i*PI/3)*(r-1.4))
  var tile=s.tiles[p]
  var c="374648" if (p.x+p.y)%2 else "304044"
  if tile.terrain:c="854935" if tile.terrain=="!" else "665571"
  if tile.owner>=0:c="806839"
  if s.has("boss"):
   if s.flood.has(p.y):c="265d79"
   if p in s.body:c=view.Hunts.COLOURS[s.encounter]
  if s.has("boss") and p in s.danger:c="8a3937"
  if game.placing_hazards():
   if game.hazard_legal(p):c="487d69"
  elif s.deploy:
   if Vector2i(p.x+floori(p.y/2.0),p.y) in zone:c="487d69"
   if s.placing>=0 and s.units[s.placing].p==p:c="c68a45"
  elif s.pending:
   if p in s.pending.options:c="487d69"
  elif u and game.legal(u,action,p):c="487d69" if action=="Move" else "9e5548"
  if p in prediction.cells:c="bf8335" if action in ["Attack","Arc"] else "288b92"
  if view.prefs.values.Highlights:
   if c=="487d69":c="168d77"
   if c=="9e5548":c="d54e37"
  self.tile(p,v,r,c)
  if p in prediction.cells:view.draw_polyline(poly+PackedVector2Array([poly[0]]),Color("ffdf91"),3)
  if p==view.hover or (u and u.p==p):
   poly.append(poly[0])
   view.draw_polyline(poly,Color.WHITE,2)
  if s.has("boss") and p in s.body:
   view.draw_arc(v,r*.72,0,TAU,30,Color("dbb888"),2,true)
   if p==s.boss.p:
    var size=clampi(int(r*.52),12,44)
    view.ink(view.Hunts.SIGILS[s.encounter],v.x-size*.32,v.y+size*.34,size,"ffdc93")
  if tile.owner>=0:
   var objective_color=Color(view.colors[tile.owner])
   if tile.spent:objective_color=objective_color.darkened(0.5)
   view.draw_arc(v,r*0.67,0,TAU,24,objective_color,2.0,true)
   var objective_size=clampi(int(r*.32),10,20)
   var progress=" "+str(s.streak.get(tile.owner,0))+"/3" if s.control else ""
   view.ink("P%d"%(tile.owner+1)+progress,v.x-r*.5,v.y-r*.48,objective_size)
   if tile.spent:view.draw_line(v+Vector2(-0.26,0.22)*r,v+Vector2(0.26,-0.22)*r,objective_color,2.0)
  if tile.terrain:view.ink(tile.terrain,v.x-5,v.y+6)
