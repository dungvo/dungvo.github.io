extends Control
const Art=preload("res://ink.gd")
var g
var in_garden=false
var previous=""
var curtain=ColorRect.new()
var heading=Label.new()
var original=""
var body=""
var emblem="walker"
var pin_text=""
var mode_line=""
var sub=""
var width=400.
var choosing=false
var geometry=Vector2.ZERO

func attach(owner_game):
 g=owner_game
 in_garden="outing" in g
 g.hud.add_child(self)
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 g.status.get_parent().get_parent().hide()
 Art.bind_btn(g.action,"action")
 Art.bind_btn(g.cam_btn,"camera","camera")
 Art.bind_btn(g.rest,"top","pause")
 g.rest.tooltip_text="Tạm dừng"
 g.cam_btn.custom_minimum_size.x=179
 g.rest.custom_minimum_size.x=86
 g.action.custom_minimum_size.y=90
 if in_garden:
  var tour=g.outing
  var lamps=tour.light
  var ants=tour.guard
  Art.bind_btn(g.home_button,"home","home")
  Art.bind_btn(g.backpack,"bag","bag")
  Art.bind_btn(g.pace_button,"pace","run")
  Art.bind_btn(g.map_button,"map","map")
  Art.bind_btn(g.size_button,"size")
  Art.bind_btn(tour.mount_button,"ride","ant")
  Art.bind_btn(tour.quest_button,"trail","pin")
  Art.bind_btn(lamps.festival_btn,"trail","star")
  Art.bind_btn(lamps.run_btn,"trail","run")
  Art.bind_btn(lamps.replay_btn,"trail","star")
  Art.bind_btn(lamps.time_btn,"top","moon")
  Art.bind_btn(ants.replay_btn,"trail","ant")
  Art.bind_btn(ants.guard_btn,"guard","shield")
  g.backpack.custom_minimum_size.x=232
  for i in 3:Art.bind_btn(ants.choices[i],"clan","",i)
 for obj in g.hud.get_children():
  if obj is Button and not obj.has_meta("paint"):Art.bind_btn(obj,"plain")
 # The curtain stays behind the menu and above all movement/action controls.
 g.hud.add_child(curtain)
 curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 curtain.color=Color("041f29ad")
 curtain.hide()
 g.hud.move_child(g.modal,-1)
 var box=g.menu.get_parent()
 g.modal.add_theme_stylebox_override("panel",Art.panel("fff1cf","f4c569",28,28))
 box.add_theme_constant_override("separation",8)
 box.add_child(heading)
 box.move_child(heading,0)
 heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 heading.add_theme_font_override("font",Art.font(true))
 heading.add_theme_font_size_override("font_size",28)
 heading.add_theme_color_override("font_color",Color("185444"))
 var label_bg=Art.panel("f8da9b","efbd6c",13,9)
 label_bg.shadow_size=0
 heading.add_theme_stylebox_override("normal",label_bg)
 g.letter.add_theme_font_size_override("font_size",24)
 g.letter.add_theme_color_override("font_color",Color("193d37"))
 g.letter.add_theme_constant_override("line_spacing",4)
 g.letter.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 g.letter.custom_minimum_size.x=620
 Art.bind_btn(g.menu,"primary")
 for child in box.get_children():
  if child is Button:Art.bind_btn(child,"plain")
 g.modal.visibility_changed.connect(focus_sheet)
 focus_sheet()

func focus_sheet():
 curtain.visible=g.modal.visible
 if curtain.visible:refresh_sheet()
 g.pad.queue_redraw()
 queue_redraw()

func refresh_sheet():
 heading.visible=not (in_garden and g.pouch)
 if not heading.visible:return
 if g.letter.text==body and original!="":return
 original=g.letter.text
 var parts=original.split("\n",true,1)
 heading.text=parts[0].strip_edges() if parts.size()>1 else "Sổ tay"
 body=parts[1].strip_edges() if parts.size()>1 else original
 g.letter.text=body
 for child in g.menu.get_parent().get_children():
  if child is Button:Art.bind_btn(child,"plain")

# Align the three choices with their mounts even when the aspect ratio changes.
# During a pick the two secondary actions stay on their own row.
func layout_controls():
 var ants=g.outing.guard
 var pick=g.outing.kind==8 and ants.phase=="pick"
 if pick==choosing and size==geometry:return
 choosing=pick
 geometry=size
 g.pad.visible=not pick
 if pick:
  for i in 3:
   ants.choices[i].position=Vector2(roundf(size.x*.5-354.)+i*241.,size.y-236.)
  g.map_button.position=Vector2(size.x*.5-198.,size.y-127.)
  g.size_button.position=Vector2(size.x*.5+13.,size.y-127.)
 else:
  g.size_button.position=size-Vector2(505,127)
  g.map_button.position=size-Vector2(505,228)
 queue_redraw()

func _process(_dt):
 if g.journey and g.journey.has_method("opening_hint"):g.journey.opening_hint()
 if in_garden:layout_controls()
 if g.modal.visible:refresh_sheet()
 var value=str(g.title.text,"|",g.status.text,"|",g.hint.text,"|",g.paused)
 if value==previous:return
 previous=value
 if not g.paused:update_heading()
 queue_redraw()

func update_heading():
 pin_text=g.title.text
 sub=g.hint.text
 mode_line=g.status.text.replace("    "," ").replace("   "," ").replace("  "," ")
 emblem="walker"
 if in_garden:
  var tour=g.outing
  if tour.kind==8:
   var q=tour.guard
   emblem=["crimson","onyx","honey"][q.clan] if q.clan>=0 else "ant"
   mode_line="TRẠM KIẾN   •   "+(q.CLANS[q.clan].to_upper() if q.clan>=0 else "GIA TỘC")
   if q.phase=="battle":pin_text=q.RIVALS[q.stage]
  elif tour.kind==0:
   if tour.mount==0:mode_line=("CỠ NGƯỜI" if g.big else "TÍ HON")+("    /    ĐÊM" if tour.light.evening else "")
   if tour.mount==1:emblem="ant"
  elif tour.kind==2:emblem="ant"
  if g.journey and "chapter01_mode" in g.journey and g.journey.chapter01_mode:mode_line=g.status.text
  elif tour.kind==0:mode_line+=("   ·   S01" if g.journey and g.journey.has_method("opening_hint") else "   ·   R5")
 var f=Art.font()
 width=clampf(maxf(f.get_string_size(sub,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+123.,Art.font(true).get_string_size(pin_text,HORIZONTAL_ALIGNMENT_LEFT,-1,33).x+123.),384.,503.)

func _draw():
 if not g or g.paused or pin_text=="":return
 var n=minf(width,size.x*.5-227.) if in_garden and g.outing.kind==8 and not choosing else width
 var x=42.
 var y=21.
 var accent="ffda78"
 # A portrait, a title and one short instruction. Keep the centre of the scene clear.
 Art.tile(self,Rect2(x+30,y,n-30,135),"0c302ff1",26,"a1dfb88c",2,8)
 Art.tile(self,Rect2(x+98,y+80,n-122,2),"8bcca052",1)
 Art.label(self,mode_line,x+106,y+24,n-129,19,accent,true)
 Art.label(self,pin_text,x+105,y+56,n-126,33,"fff8d8",true)
 Art.label(self,sub,x+105,y+106,n-122,22,"edfff0")
 var cx=x+45
 Art.circ(self,cx,y+59,53,"092525ae")
 Art.circ(self,cx,y+55,50,"0d3435")
 Art.ring(self,cx,y+55,46,accent,4.)
 Art.circ(self,cx,y+55,41,"82d3af" if emblem=="walker" else "f3c262")
 Art.glyph(self,emblem,Vector2(cx,y+54),75)
 Art.glint(self,cx+36,y+26,10,"fff9bf")
 if in_garden:
  Art.tile(self,Rect2(cx-35,y+94,72,30),"f8cc71",12,"563e27",2)
  Art.label(self,"1 : 1" if g.big and g.outing.kind==0 else "1 : 100",cx-34,y+109,68,17,"48341b",true,true)

static func compass(c,p,stick):
 Art.circ(c,p.x,p.y+2,88,"062b309e")
 Art.ring(c,p.x,p.y,86,"fff8cef0",3.)
 Art.ring(c,p.x,p.y,76,"ffe1a745",2.)
 for i in 16:
  var dir=Vector2.from_angle(TAU*i/16.)
  if i%4==0:
   var tip=p+dir*80.
   var base=p+dir*63.
   var a=base+dir.orthogonal()*9.
   var b=base-dir.orthogonal()*9.
   Art.poly(c,[tip.x,tip.y,a.x,a.y,b.x,b.y],"ffda73" if i==12 else "f8f5d9cc")
  else:c.draw_line(p+dir*71.,p+dir*77.,Color("fffadaad"),2.5,true)
 var q=p+stick*55.
 Art.circ(c,q.x,q.y+5,38,"06192279")
 Art.circ(c,q.x,q.y,37,"f4dda1")
 Art.circ(c,q.x,q.y-3,33,"fff7dc")
 Art.ring(c,q.x,q.y-2,30,"d3a951",2.)
 Art.glyph(c,"leaf",q-Vector2(0,2),33,"28624e","63b183")
