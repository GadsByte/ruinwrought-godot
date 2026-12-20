extends RefCounted
const PATH="user://preferences.cfg"
const SIZES=[Vector2i(1152,720),Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080),Vector2i(2560,1440)]
const OPTIONS={
 "Display":["Maximised","Windowed","Borderless","Fullscreen"],
 "Window size":["1152 × 720","1280 × 720","1600 × 900","1920 × 1080","2560 × 1440"],
 "UI scale":["100%","90%","80%"],
 "Battle text":["Regular","Large"],
 "Tooltip delay":["0.5 s","Instant","1 s"],
 "Palette":["Classic","Colourblind friendly"],
 "Highlights":["Standard","High contrast"],
 "Wheel zoom":["Normal","Fine","Fast"],
 "Drag speed":["Normal","Slow","Fast"],
 "Centre camera":["C","Home","Space"],
 "Record":["Recent","Detailed"],
 "Feedback":["Normal","Fast","Instant"],
 "Master":["100%","75%","50%","25%","Off"],
 "Music":["100%","75%","50%","25%","Off"],
 "Effects":["100%","75%","50%","25%","Off"],
 "Ambience":["100%","75%","50%","25%","Off"]
}
var values={}
var inputs={}
func _init():
 var cfg=ConfigFile.new()
 cfg.load(PATH)
 for key in OPTIONS:
  values[key]=clampi(int(cfg.get_value("game",key,0)),0,OPTIONS[key].size()-1)

func build(app):
 inputs={}
 var j=0
 for key in OPTIONS:
  var x=94+650*floori(j/8.0)
  var y=187+(j%8)*54
  app.label(key,x,y,225,44)
  inputs[key]=app.opt(OPTIONS[key],x+230,y,values[key])
  j+=1
 app.label("Window size applies in windowed and borderless modes. Audio levels apply when tracks are available.",94,630,1260,42,17)
 app.btn("Defaults",748,770,240,func():
  for c in inputs.values():c.select(0))
 app.btn("Apply",1010,770,250,func():
  var cfg=ConfigFile.new()
  for key in inputs:
   values[key]=inputs[key].selected
   cfg.set_value("game",key,values[key])
  app.info.text="Preferences saved" if cfg.save(PATH)==OK else "Applied for this session only"
  apply(app))

func apply(app):
 var w=app.get_window()
 if DisplayServer.get_name()!="headless":
  w.mode=Window.MODE_WINDOWED
  w.borderless=values.Display==2
  if values.Display in [1,2]:
   var area=DisplayServer.screen_get_usable_rect(w.current_screen)
   w.size=SIZES[values["Window size"]].min(area.size)
   w.position=area.position+(area.size-w.size)/2
  else:w.mode=Window.MODE_FULLSCREEN if values.Display==3 else Window.MODE_MAXIMIZED
 w.content_scale_size=[Vector2i(1440,900),Vector2i(1600,1000),Vector2i(1800,1125)][values["UI scale"]]
 app.get_viewport().gui_embed_subwindows=true
 ProjectSettings.set_setting("gui/timers/tooltip_delay_sec",[0.5,0.0,1.0][values["Tooltip delay"]])
 app.colors=["56b4e9","e69f00","009e73","cc79a7","f0e442","d55e00","afceff","ffffff"] if values.Palette else app.CLASSIC.duplicate()
 AudioMix.apply(values)
 app.fit_window()
const AudioMix=preload("res://audio_mix.gd")
