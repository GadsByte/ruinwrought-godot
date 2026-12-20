extends RefCounted
static func apply(levels):
 for bus in ["Master","Music","Effects","Ambience"]:
  var idx=AudioServer.get_bus_index(bus)
  if idx<0:
   AudioServer.add_bus()
   idx=AudioServer.bus_count-1
   AudioServer.set_bus_name(idx,bus)
   AudioServer.set_bus_send(idx,"Master")
  AudioServer.set_bus_mute(idx,levels[bus]==4)
  AudioServer.set_bus_volume_db(idx,linear_to_db(maxf(0.01,1.0-levels[bus]*0.25)))
