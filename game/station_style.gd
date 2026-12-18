extends RefCounted
# O mesmo sinete aparece nas chapas esmaltadas da via e nos bilhetes do T17.
const ENAMEL=["963d23","126279","286052","962737"]
const TINT=["ffb66d","8ce0ff","9cedb9","ff9e96"]
const SYMBOLS=[
	["001100110","010011001","001111100","011010110","100110001","000010000","000010000","000110000","001111100"],
	["000111000","000101000","000111000","011111110","000010000","100010001","110010011","011111110","000111000"],
	["000010000","000111000","001111100","011111110","001010100","001011100","001000100","001111100","011111110"],
	["000010000","001111100","011111110","110101011","110101011","110101011","011111110","001111100","000010000"]]
const LETTERS=preload("res://game/square.gd").GLYPHS
const EXTRA={"F":[7,4,6,4,4],"C":[7,4,4,4,7],"H":[5,5,7,5,5],"Ê":[7,4,6,4,7]}

static func badge(u,i,x,y):
	u.box(x-18,y-18,36,36,Color(ENAMEL[i]),Color(TINT[i]),4)
	for row in range(9):
		for col in range(9):
			if SYMBOLS[i][row][col]=="1":
				u.draw_rect(Rect2(x-11+col*2.5,y-11+row*2.5,2.6,2.6),u.BONE)

static func stops(u,b):
	var day=u.game.book.day
	u.box(30,23,9+215*b.legs(),65,u.INK,Color("876849"),6)
	for j in range(b.legs()):
		var town=b.station(j+1)
		var x=36+j*215
		var active=j==b.day
		var done=j<day
		var rect=Rect2(x,29,209,53)
		var hot=not done and rect.has_point(u.mouse)
		if not done:
			u.targets.append([rect,"city_"+str(j)])
		if active or hot:
			u.box(x,29,209,53,Color("433221") if active else Color("20363c"),u.GOLD if active else u.SKY,4)
		if done:
			u.symbol("check",x+28,55,21,u.AQUA)
		else:
			badge(u,town,x+28,55)
		u.txt(x+57,62,str(j+1)+"   "+b.destination(j),18,u.GOLD if active else u.GRAY if done else u.BONE)
		if not done:
			u.line(x+170,45,x+170,66,Color("8d7759"))
			u.center(x+189,62,["A","D"][b.routes[j]],17,u.GOLD if active else u.GRAY)

static func board(b,i,x,z,town):
	var word=town.to_upper().replace("Á","A").replace("É","E").replace("Ç","C").replace("Ó","O")
	var width=2.1+.65*word.length()
	var left=x-width*.5
	for side in [-1,1]:
		var support=x+side*(width*.5-.25)
		b.box(support,1.55,z,.107,3.1,.135,"29303a",1)
		b.box(support,.32,z,.27,.66,.28,"5c4b40")
		b.box(support,3.21,z,.2,.18,.19,"f4ac55")
	b.box(x,2.43,z,width,1.43,.16,"b5824a",1)
	b.box(x,2.43,z+.089,width-.086,1.31,.069,ENAMEL[i])
	b.box(x,3.16,z,width+.23,.12,.51,"22212a")
	b.box(x,3.09,z+.18,width-.2,.06,.095,"ffce82",2)
	for row in range(9):
		for col in range(9):
			if SYMBOLS[i][row][col]=="1":
				b.box(left+.837+(col-4)*.112,2.41+(4-row)*.112,z+.14,.112,.112,.061,"ffda87",2)
	for j in range(word.length()):
		var ch=word[j]
		var letter=EXTRA.get(ch,LETTERS.get(ch))
		var px=left+1.97+j*.65
		for row in range(5):
			for col in range(3):
				if letter[row] & (4>>col):
					b.box(px+(col-1)*.159,2.38+(2-row)*.16,z+.145,.151,.156,.065,"ffebbc",2)
		if ch=="Ê":
			for k in [-1,0,1]:
				b.box(px+k*.113,2.94-.062*abs(k),z+.145,.11,.084,.065,"ffebbc",2)
