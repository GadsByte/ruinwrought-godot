extends RefCounted
const Effects=preload("res://effects.gd")
# Replace token bodies here when models are available. Overlay stays independent.
static func render(view,s,r):
 var colors=view.colors
 for x in s.units:
  var v=view.pos(x.p)
  if x.h:
   var col=Color(colors[x.i])
   view.draw_circle(v,r*.55,col.darkened(.48 if x.done else 0))
   var sz=clampi(int(r*.48),10,32)
   view.ink(["G","R","M","H","C","S"][x.k],v.x-sz*.36,v.y+sz*.34,sz,"10191c")
   view.draw_line(v+Vector2(-.52,.62)*r,v+Vector2(.52,.62)*r,Color.BLACK,4)
   view.draw_line(v+Vector2(-.52,.62)*r,v+Vector2(-.52+1.04*x.h/x.max,.62)*r,col,4)
   var tags=Effects.describe(view.game,x)
   tags.erase("–")
   if tags:
    var symbols="".join(tags.keys())
    if symbols.length()>3:symbols=symbols.left(2)+"+"
    var at=v+Vector2(.26,-.51)*r
    var fs=clampi(int(r*.3),11,16)
    view.draw_rect(Rect2(at-Vector2(3,fs),Vector2(fs*symbols.length()+5,fs+4)),Color("10191c"))
    view.ink(symbols,at.x,at.y,fs,"ffdc8c")
  elif x.dead:view.ink("†",v.x-4,v.y,22)

 # Draw warnings after tokens so occupied danger cells remain legible.
 if s.has("titan"):
  for i in s.danger.size():
   var v=view.pos(s.danger[i])
   var outline=PackedVector2Array()
   for j in 7:outline.append(v+Vector2.UP.rotated(j*PI/3)*(r-5))
   view.draw_polyline(outline,Color("ff8367"),3,true)
   var marker=v+Vector2(-.49,-.47)*r
   var font=clampi(int(r*.32),12,21)
   view.draw_circle(marker,font*.84,Color("851e20"))
   view.ink(str(i+1),marker.x-font*(.6 if i>=9 else .31),marker.y+font*.35,font,"ffffff")
