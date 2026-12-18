extends Node3D
const Blocks=preload("res://game/blocks.gd")
const Clothes=preload("res://game/wardrobe.gd")
var role=""
var stride=1.29
var chest
var head
var arms:=[]
var thighs:=[]
var calves:=[]
var parcel
var umbrella:bool
var prop:="none"
var two_hands:=false
var phase:float
var travel:=0.0
var lateral:=0.0
var initialized:=false
var struck:=false
var start_angle:float
var gait:=0.0
var stroller
var family:=""
var elbows=[]

func part(parent,offset):
	var child=Blocks.new()
	parent.add_child(child)
	child.position=offset
	return child

func build_resident(book,i):
	var card=book.name_card(i)
	var variant=book.day*3+i+(12 if book.cases else 0)
	if card[0]=="Raul Vilar":
		variant=15
	if book.has_method("legs"):
		variant+=book.region*4
	build(i,book.day,false,book.item(i),variant,card[1],"",Clothes.JOBS.get(card[2],""))

func build(i,day,attendant=false,item="none",variant=0,age=30,outing="",look=""):
	role=look
	stride=1.29 if not role else 1.12+.066*(variant%6)
	family=outing
	phase=i*2.16+day*.31
	prop=item
	umbrella=item=="umbrella"
	two_hands=item in ["tea","choir","books"]
	start_angle=.38 if i!=1 else -.44
	var skin=["b16a42","88462d","dc9460"][(i+day)%3]
	var coat=["e8a321","37a2a9","d73a45","7d6adb","e2c9aa","3d7799","ad5627","278577","d78c18"][day*3+i]
	if variant>0:
		coat=["13716e","ad2934","535ca0","f19748","eacbb6","aa366f","297284","a9903d","505779","237052","eacda3","b26b3d"][variant%12]
		skin=["af6b43","835135","d08e64","724635","daa27d","885d44","c57c5c"][(variant*3)%7]
	if family=="gestante":
		coat="e15d46" if variant==7 else "f0b638"
	if attendant:
		coat="e69619"
	coat=Clothes.COATS.get(role,coat)
	chest=part(self,Vector3(0,.59,0))
	chest.box(0,.28,0,.45,.61,.34,coat)
	chest.box(0,.47,0,.47,.079,.36,"fff0bc")
	chest.box(0,.6,0,.22,.13,.21,skin)
	if family=="gestante":
		for j in range(9):
			var r=sqrt(1.0-pow((j-4)/4.7,2))
			for k in range(5):
				var width=.51*r*sqrt(1.0-pow(k/5.0,2))
				chest.box(0,-.016+.056*j,.116+r*k*.086,width,.06,.103,Color(coat).lightened(.014*j))
		chest.box(0,.397,.235,.483,.066,.128,"ffdc9d")
		for j in range(3):
			chest.box(0,-.031-.062*j,.029,.52+.028*j,.064,.44+.019*j,coat)
		chest.box(0,-.206,.025,.586,.036,.493,"efc683")
	elif not role and (variant%3==2 or prop=="tea"):
		chest.box(.12,.28,.182,.155,.54,.066,"cb4929")
		chest.box(0,-.08,0,.51,.2,.37,coat)
	if age>=60:
		chest.box(0,.265,.185,.055,.38,.03,"5b1627")
	if family in ["pai","mãe"]:
		stroller=preload("res://game/stroller.gd").new()
		add_child(stroller)
		stroller.build(variant,skin)
	if family!="gestante":
		for k in range(3):
			chest.box(-.062,.39-k*.128,.186,.031,.036,.029,"f2cc83")
		chest.box(.117,.293,.179,.129,.114,.026,Color(coat).darkened(.19))
		chest.box(.116,.341,.197,.148,.026,.024,Color(coat).lightened(.2))
	Clothes.outfit(role,chest,coat)
	chest.finish()
	head=part(chest,Vector3(0,.63,0))
	head.box(0,.21,0,.43,.443,.42,skin)
	var hair=["281c23","352121","2b2427","50362a","171d27","746052"][variant%6]
	if age>=60:
		hair="a9a19a" if age<70 else "e6dfcf"
		head.box(.198,.237,-.012,.08,.27,.445,hair)
		head.box(-.198,.237,-.012,.08,.27,.445,hair)
		head.box(.03,.127,.23,.19,.052,.04,hair)
	head.box(0,.443,-.04,.49,.17,.48,hair)
	if family in ["gestante","mãe"] or (family=="" and (variant%4==1 or prop=="kite")):
		head.box(0,.27,-.257,.47,.38,.17,hair)
		head.box(0,.44,-.288,.24,.21,.21,hair)
	if family in ["mãe","gestante"]:
		head.box(0,.526,-.212,.296,.236,.243,hair)
		head.box(0,.458,-.208,.321,.057,.257,"ebb454")
		for s in [-1,1]:
			head.box(.214*s,.233,-.045,.067,.414,.323,hair)
			head.box(.228*s,.094,.132,.049,.094,.05,"f7c068")
	elif not role and (family=="pai" or variant%6==3 or prop=="keys"):
		head.box(0,.514,.041,.51,.138,.583,coat)
		head.box(0,.084,.179,.349,.133,.09,hair)
	if not role and (variant%5==4 or prop=="book"):
		for side in [-1,1]:
			head.box(.11*side,.228,.232,.159,.107,.039,"30232b")
			head.box(.11*side,.23,.251,.113,.058,.02,"9ebaba")
	for j in range(6):
		head.box(-.194+j*.078,.532,-.014,.079,.038+.017*(j%3),.366-.022*(j%2),Color(hair).lightened((j%3)*.036))
	head.box(0,.29,-.197,.469,.257,.15,hair)
	head.box(.04,.18,.22,.058,.08,.07,skin)
	head.box(.036,.082,.215,.117,.03,.016,"713635")
	for j in range(4):
		head.box(-.145+j*.106,.36,.2,.11,.048+(j%2)*.07,.04,hair)
	head.box(-.18,.3,-.008,.13,.26,.43,hair)
	if attendant:
		head.box(0,.469,0,.52,.191,.59,coat)
		head.box(0,.257,-.19,.514,.522,.219,coat)
	Clothes.hat(head,role,coat,hair,variant)
	var pants="283043" if role in ["executivo","ferrovia","doca"] else ["30354b","475458","633c37","363449","224456"][variant%5] if role else "30354b"
	for s in [-1,1]:
		head.box(.094*s,.218,.217,.04,.05,.028,"201620")
		var leg=part(self,Vector3(.114*s,.6,0))
		leg.box(0,-.14,0,.186,.32,.2,pants)
		leg.finish()
		var calf=part(leg,Vector3(0,-.28,0))
		calf.box(0,-.14,0,.16,.255,.19,"262b41")
		calf.box(0,-.25,.046,.18,.14,.27,"281d19")
		if role in ["doca","pesca","fabrica","obra"]:
			calf.box(0,-.19,.025,.195,.207,.25,"432d28")
			calf.box(0,-.1,.02,.205,.057,.27,"cb8833")
		calf.finish()
		thighs.append(leg)
		calves.append(calf)
		if stroller:
			var upper=part(self,Vector3.ZERO)
			upper.box(0,0,0,.138,.138,1,coat)
			upper.finish()
			var lower=part(self,Vector3.ZERO)
			lower.box(0,0,0,.108,.109,1,skin)
			lower.finish()
			var hand=part(self,Vector3(stroller.HANDLE.x*s,stroller.HANDLE.y,stroller.HANDLE.z))
			hand.box(0,0,0,.115,.123,.106,skin)
			hand.finish()
			elbows.append([upper,lower,hand])
			continue
		var arm=part(chest,Vector3(.285*s,.49,0))
		arm.box(0,-.15,0,.142,.38,.183,coat)
		arm.box(0,-.35,.087,.134,.166,.257,skin)
		arm.box(0,-.344,.218,.126,.148,.117,skin)
		if role:
			arm.box(0,-.29,0,.158,.063,.204,"f8d077" if role in ["ferrovia","doca","obra"] else Color(coat).darkened(.32))
		arm.finish()
		arms.append(arm)
	head.finish()
	parcel=part(chest,Vector3.ZERO)
	preload("res://game/props.gd").make(parcel,prop,coat)

func segment(mesh,a,b):
	mesh.position=a.lerp(b,.5)
	mesh.basis=Basis.looking_at((b-a).normalized(),Vector3.UP).scaled_local(Vector3(1,1,a.distance_to(b)+.047))

# A passada segue a distância percorrida. A respiração tem tempo e fase próprios.
func pose(dt,clock,z,facing,flinch):
	if struck:
		return
	var step=absf(z-lateral) if initialized else 0.0
	initialized=true
	lateral=z
	travel+=step*TAU/stride
	gait=move_toward(gait,clampf(step/maxf(dt,.001)/1.75,0,1),dt*10)
	var breath=sin(clock*2.55+phase)
	var walk=sin(travel)
	var lift=absf(cos(travel))*.043*gait
	rotation.y=facing if family!="" else lerp_angle(rotation.y,lerp_angle(start_angle,facing,gait),1-exp(-dt*11))
	chest.position.y=.59+.017*breath+lift-.048*flinch
	chest.rotation=Vector3(.047*gait-.13*flinch,.09*walk*gait,.03*breath+.056*walk*gait)
	if family=="gestante":
		chest.rotation.x-=.102
		chest.rotation.z+=.043*walk
	if stroller:
		stroller.roll(z)
		chest.rotation*=.47
	head.rotation=Vector3(.037*breath-.15*flinch,.16*sin(clock*1.62+phase)-.6*flinch,.025*breath)
	if role in ["musica","punk"]:
		head.rotation.x+=.108*sin(clock*5.6+phase)
	elif role in ["turista","foto","estudante"]:
		head.rotation.y+=.39*sin(clock*1.45+phase)
	for i in range(2):
		var cycle=travel+i*PI
		thighs[i].position.y=.59+lift
		thighs[i].rotation.x=-.58*sin(cycle)*gait-.05
		calves[i].rotation.x=.09+.69*maxf(0,cos(cycle))*gait
		if stroller:
			var joints=elbows[i]
			var s=i*2-1
			var shoulder=chest.transform*Vector3(.264*s,.48,0)
			var hand=joints[2].position
			var joint=shoulder.lerp(hand,.5)+Vector3(.056*s,-.13,-.056)
			segment(joints[0],shoulder,joint)
			segment(joints[1],joint,hand)
			continue
		if family=="gestante" and i==1:
			arms[i].rotation=Vector3(-.92,0,-.16)
			continue
		var busy=two_hands or (prop!="none" and i==(0 if prop=="kite" else 1))
		arms[i].rotation.x=(-.4 if busy else .56*walk*gait*(1 if i==0 else -1))+.05*breath-.16*flinch
	parcel.rotation.z=.056*sin(clock*2+phase)+.08*flinch+(-.25 if prop=="bamboo" else .21 if prop=="kite" else 0)
	parcel.rotation.x=-.07+.048*gait*walk

func pieces():
	return [head,arms[0],arms[1],parcel,thighs[0],thighs[1],chest]
