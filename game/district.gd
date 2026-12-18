extends "res://game/scenery.gd"

func _ready():
	rng.seed=474
	floor_tile(Vector3(0,-.015,0),48,55)
	var b=lot()
	# A feira segue o trilho em diagonal. O centro fica livre para a alavanca.
	for i in range(8):
		var p=Vector3(-22.3+i*2.63,0,7.2-5.25*i)
		house(p,1.09,2+(i*5)%3)
		for j in range(12):
			var pt=p+Vector3(6.25,0,3.05)+Vector3(.23,0,-.46)*(j-6)
			b.box(pt.x,.063,pt.z,.3,.19,.51,"88817c",0,1.09)
		if i in [1,2,4,5,7]:
			var m=p+Vector3(3.32,0,1.72)
			kiosk(m,1.09,["9d3522","244779","9f6131","1b535c","722e42","436382","ad7921","aa4430"][i])
		if i%2:
			leaves(b,p+Vector3(4.4,1,4.6),1.1)
	for i in range(5):
		var p=Vector3(20.5,0,8-i*5.85)
		house(p,-1.39,2+i%2)
		if i<3:
			kiosk(p+Vector3(-3.72,0,.21),-1.31,["a05e27","2e4b64","a7302d"][i])
	for i in range(4):
		var p=Vector3(4.3+i*5.56,0,19.7)
		house(p,-.14,1+i%2)
		kiosk(p+Vector3(0,0,-3.94),PI,pick(["9c4521","20706a","a02723","40446c"]))
	for k in range(3):
		house(Vector3(7.98,0,-16.8-k*5.54),-.2,1+k)
	palm(b,-9,-9,1.53)
	palm(b,16,-10,1.38)
	palm(b,15,8,1.16)
	palm(b,-16,5,.91)
	for i in range(62):
		var x=rng.randf_range(4,17)
		b.box(x,.06,rng.randf_range(11,15),.17,.11,.13,pick(["7b604a","36241e","5b3d2b"]))
	b.finish()
	wire_run([Vector3(-15,0,6),Vector3(-10,0,-5),Vector3(-4,0,-16),Vector3(-1,0,-23)])
	wire_run([Vector3(5,0,15),Vector3(14.9,0,11),Vector3(15.15,0,.4),Vector3(15.4,0,-12)])
	glow(Vector3(6,.014,-3.89),1.81,5.1,"ffa53797",true)
	glow(Vector3(-1,.012,-8),1.65,5.2,"e83a2d80",true)

	plaza()

func plaza():
	var arcade=preload("res://game/arcade.gd").new()
	add_child(arcade)
	arcade.position=Vector3(15.77,0,-10.24)
	arcade.rotation.y=-.87
	arcade.build(3,48,3)
	var shop=preload("res://game/arcade.gd").new()
	add_child(shop)
	shop.position=Vector3(-11.8,0,3.25)
	shop.rotation.y=1.09
	shop.build(0,77,2)
	var cafe=preload("res://game/tea_house.gd").new()
	add_child(cafe)
	cafe.position=Vector3(-5.1,0,-8.73)
	cafe.build()
	for s in [-1,1]:
		lamps.append(cafe.position+Vector3(s*1.68,1.98,2.24))
		glow(cafe.position+Vector3(1.7*s,.038,4),1.96,4.85,"ff9a38b7",true)
	var p=lot(Vector3(-4.89,0,-1.64))
	var shades=["3f4351","373e4a","4d4e5a","343746","323944","38424a"]
	for row in range(-15,10):
		for col in range(-10,11):
			var x=.432*col+.21*(row%2)
			var z=.289*row
			if x< -4.26-.46*z or (x>3.9 and z>2.1):
				continue
			var band=abs(row)==8 or abs(col)==10
			p.box(x,.006,z,.422,.049,.278,("a4794b" if (row+col)%2==0 else "746554") if band else pick(shades),1)
	for s in [-1,1]:
		for j in range(3):
			p.box(s*4.13,.147+j*.081,1.82,.714-.084*j,.117,.714-.084*j,"494554" if j!=1 else "ba8753")
		p.box(s*4.13,.681,1.82,.22,.696,.22,"423337")
		p.box(s*4.13,1.056,1.82,.416,.224,.416,"ffbc5c",2)
		for j in range(4):
			p.box(s*4.13,1.209+j*.064,1.82,.66-j*.144,.068,.66-j*.144,"24636a" if j%2 else "24414c")
		p.lamp(s*4.13,1.182,1.82,"ffb461",.86,3.51)
		lamps.append(p.position+Vector3(s*4.13,1.04,1.82))
		for j in range(3):
			cafe.flowers(1.22*s,.05,7.1+j*.21)
	p.finish()
	cafe.finish()
