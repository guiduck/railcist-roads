extends RefCounted
const LCD=Color("c0d69a")
const TEXT=Color("1b362d")
const MUTE=Color("446447")
const CASE=Color("20303a")

static func chime():
	var sound=AudioStreamWAV.new()
	sound.format=AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate=22050
	var data=PackedByteArray()
	data.resize(22050)
	for i in range(11025):
		var t=i/22050.0
		var local=fmod(t,.14)
		var f=[880,1174,880,0][int(t/.14)]
		var amp=clampf(1.0-local*10,0,1)*minf(1,local*250)
		data.encode_s16(i*2,int(5400*amp*sin(TAU*f*t)))
	sound.data=data
	return sound

func button(u,x,y):
	var b=u.b
	var n=b.messages.size()-b.read_count
	u.btn("phone",x,y,172,46,"C    Celular"+("   • "+str(n) if n>0 else ""),1 if n>0 else 0,17)

func draw(u):
	var g=u.game
	var b=u.b
	var page=g.sms_page
	u.targets.clear()
	u.draw_rect(Rect2(0,0,1600,900),Color("02080dcc"))
	u.box(1003,16,33,103,Color("283039"),Color("64747c"),10)
	u.box(520,46,560,817,Color("0c151a"),Color("68767d"),48)
	u.box(527,51,546,801,CASE,Color("4b626a"),43)
	for i in range(11):
		u.box(724+i*14,77,8,14,Color("081012"),Color("0e171c"),3)
	u.draw_circle(Vector2(595,84),5,u.AQUA)
	u.txt(930,92,"NR • 97",17,u.GRAY)
	u.box(549,111,502,613,Color("0e1a1e"),Color("586669"),17)
	u.box(559,122,482,589,LCD,Color("879869"),8)
	for j in range(4):
		u.draw_rect(Rect2(582+6*j,157-j*4,4,5+j*4),TEXT)
	u.txt(619,163,"NARA     /     SMS",17,TEXT)
	u.txt(870,163,b.date(page).left(6),17,TEXT)
	u.draw_rect(Rect2(965,147,43,16),TEXT,false,2)
	for j in range(3):
		u.draw_rect(Rect2(969+j*10,151,8,8),TEXT)
	u.draw_rect(Rect2(1009,151,4,8),TEXT)
	u.line(579,178,1020,178,MUTE,2)
	u.txt(580,215,"Ana",29,TEXT)
	u.txt(676,214,b.REGIONS[b.region][2].to_upper()+"    /    CASA",16,MUTE)
	for i in range(b.legs()+1):
		var k=page*(b.legs()+1)+i
		if k>=b.messages.size():
			break
		var row=b.messages[k]
		var y=249+i*113
		u.line(579,y-22,1020,y-22,Color("92ad76"))
		u.txt(582,y,row[1],16,MUTE)
		var line=""
		for word in row[2].split(" "):
			if u.normal.get_string_size(line+word,0,-1,18).x>430:
				y+=24
				u.txt(582,y,line,18,TEXT,u.normal)
				line=""
			line+=word+" "
		u.txt(582,y+24,line,18,TEXT,u.normal)
	u.btn("older" if page>0 else "",559,743,140,53,"‹   Anterior",0 if page>0 else 3,17)
	u.btn("phone",709,741,182,57,"C    Guardar",2,19)
	var newer=page<b.messages.back()[0]
	u.btn("newer" if newer else "",901,743,140,53,"Seguinte   ›",0 if newer else 3,17)
	u.center(800,830,"DIA %d     /     %d"%[page+1,b.messages.back()[0]+1],16,u.GRAY)
