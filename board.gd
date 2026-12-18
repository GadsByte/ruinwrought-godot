extends Node3D
var tiles={}
func _ready():
 var camera=Camera3D.new()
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
