extends RefCounted

var setup={}
func start(app,fs,army,mode,breaker,config):
 setup={"fs":fs.duplicate(),"army":army,"mode":mode,"breaker":breaker,"config":config.duplicate()}
 app.game.start(fs,army,mode,breaker,config)
 app.prompt_rev=-1
 app.hover=Vector2i(-100,-100)
 app.hud()
 app.sync()

func replay(app):
 if !app.game.s.end or app.net==2 or setup.is_empty():return
 start(app,setup.fs,setup.army,setup.mode,setup.breaker,setup.config)

func lobby(app):
 var online=app.net
 var previous=setup
 app.menu()
 app.navigate(["local","host","join"][online])
 if online==2 or !previous:return
 app.count.select(previous.fs.size()-2)
 app.size.select(int(previous.army==9))
 app.update_seats(app.count.selected)
 for i in previous.fs.size():app.picks[i].select(previous.fs[i])
 app.mode.select(previous.mode)
 app.breaker.button_pressed=previous.breaker
 app.advanced.button_pressed=previous.mode!=2 or previous.breaker
 app.control.button_pressed=previous.config.control
 app.timed.button_pressed=previous.config.cap>0
 if previous.config.cap:app.limit.value=previous.config.cap
 app.seconds.value=previous.config.seconds
