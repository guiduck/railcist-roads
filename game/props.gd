extends RefCounted

# Cada id acompanha a ficha do morador. Coordenadas relativas ao tórax.
const TITLES={
	"diary":"diário de guerra", "chain":"corrente com cadeado", "tickets":"talão de bilhetes",
	"tea":"bandeja com duas xícaras", "meal":"marmita de entrega", "tool":"chave de boca",
	"books":"pilha de livros", "choir":"partitura do coral", "book":"livro encadernado",
	"keys":"chaves da escola", "kite":"pipa azul de papel", "bamboo":"varetas de bambu",
	"umbrella":"guarda-chuva", "bouquet":"flores", "bag":"bolsa de trabalho", "none":"mãos livres"
}
static func make(p,key,c):
	p.position=Vector3(.33,.18,.258)
	match key:
		"tea":
			p.position=Vector3(0,.16,.43)
			p.box(0,0,0,.79,.057,.44,"aa6732")
			for side in [-1,1]:
				p.box(.19*side,.122,0,.213,.198,.208,"ffefd0")
				p.box(.19*side,.222,0,.163,.009,.161,"642d16")
				p.box(.32*side,.13,0,.076,.096,.045,"fffdd6")
		"meal":
			for i in range(3):
				p.box(0,-.3+i*.107,0,.39,.109,.32,"7ecabe",1)
				p.box(0,-.25+i*.107,0,.41,.028,.33,"f9dca4",1)
			p.box(0,-.14,0,.059,.37,.35,"546062")
		"tool":
			p.box(0,.125,0,.091,.66,.087,"cdd9de",1)
			for s in [-1,1]:
				p.box(s*.099,.51,0,.076,.19,.1,"e8f1ef",1)
			p.box(0,.417,0,.227,.098,.1,"9cabbc",1)
			p.box(0,-.08,0,.116,.27,.102,"d33624")
		"books":
			p.position=Vector3(0,.184,.42)
			for i in range(4):
				var x=sin(i*4)*.055
				p.box(x,.099*i,0,.59,.09,.365,["ab4030","286f64","284993","e0a63b"][i])
				p.box(x+.03,.099*i,.024,.54,.057,.351,"f8e8cd")
		"chain":
			for j in range(8):
				p.box(.05*j,-.24*sin(j*.45),0,.087,.086,.042,"adadad",1)
			p.box(.355,-.079,.028,.154,.18,.106,"dba747",1)
			p.box(.355,-.072,.088,.043,.074,.014,"393032")
		"tickets":
			for j in range(4):
				p.box(.055*j,.028*j,.02*j,.24,.347,.046,"ffeeaa")
				p.box(.055*j,.028*j+.094,.02*j+.026,.228,.034,.013,"991f13")
		"book","diary":
			p.box(.01,.014,0,.39,.56,.145,"186257" if key=="book" else "58281e")
			p.box(.01,.014,-.01,.404,.482,.081,"eedeb8")
			p.box(.01,.116,.076,.253,.065,.018,"dfad34")
		"choir":
			p.position=Vector3(0,.28,.379)
			for s in [-1,1]:
				p.box(.162*s,0,0,.32,.443,.055,"fff6da",0,.26*s)
				for j in range(5):
					p.box(.162*s,.114-j*.044,.046,.225,.013,.015,"33253e",0,.26*s)
				p.box(.195*s,.05,.061,.058,.063,.029,"23202a")
		"keys":
			for j in range(3):
				p.box(.084*j,-.15,0,.047,.31-.041*j,.042,"ffcd64",1)
				p.box(.084*j+.02,-.251+.023*j,0,.079,.047,.052,"ffcd64",1)
			p.box(.086,0,0,.224,.11,.068,"d64822")
		"kite":
			p.position=Vector3(-.38,.18,.34)
			p.box(-.105,.37,0,.036,.95,.035,"dbbf74")
			for j in range(-7,8):
				var width=(8-abs(j))*.064
				for s in [-1,1]:
					p.box(-.126+width*s*.5,.7+j*.078,.05,width,.081,.044,"128fdf" if j*s>0 else "50d9ff")
			p.box(-.126,.71,.082,.029,1.2,.022,"fff2bf")
			p.box(-.126,.7,.083,.98,.037,.02,"fff1d6")
			for j in range(7):
				p.box(-.126-.05*j,.096-.088*j,0,.078 if j%2 else .19,.09,.05,"ef4a3c" if j%2==0 else "fff0b6")
		"bamboo":
			for j in range(6):
				p.box(.057*(j%3),.29,.05*(j/3),.045,1.39-.05*j,.039,["eeac44","fee494","c88226"][j%3])
			for y in [-.134,.46]:
				p.box(.046,y,.024,.209,.066,.137,"af3426")
		"umbrella":
			p.box(0,.544,0,.036,1.42,.036,"856232",1)
			for j in range(4):
				for f in range(3):
					p.box(-.1,1.21+j*.084,0,1.44-.265*j-.19*f,.088,1.061-.265*j+.19*f,c,1)
			p.box(-.11,1.54,0,.107,.116,.116,"432a12")
		"bag":
			p.box(0,-.151,0,.282,.36,.22,"994421")
			p.box(0,-.04,0,.3,.063,.23,"f6b561")
		"bouquet":
			p.box(0,.125,0,.075,.417,.063,"207236")
			for i in range(6):
				p.box(cos(i)*.13,.35+sin(i)*.08,.06*cos(i*4),.136,.14,.147,["e9315b","ffcc42","ff9861"][i%3])
	p.finish()
