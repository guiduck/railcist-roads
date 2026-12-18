extends RefCounted
# O ofício determina o figurino. Não lê gênero, religião, conduta ou pontuação.
const STREETS=[
	["feira","cozinha","turista","florista","estudante","entrega","musica","punk"],
	["marujo","pesca","doca","foto","marujo","pesca","executivo","entrega"],
	["fabrica","mecanica","punk","ferrovia","fabrica","executivo","musica","obra"],
	["estudante","foto","livros","ferrovia","cozinha","florista","artista","turista"]]
const JOBS={
	"Banca de chá":"feira","Feirante":"feira","Florista":"florista","Jardineiro":"florista",
	"Cozinheiro":"cozinha","Cozinheira":"cozinha","Garçonete":"feira","Garçom":"feira",
	"Barqueiro":"marujo","Entregador":"entrega","Metalúrgica":"fabrica","Mecânica":"mecanica",
	"Aprendiz":"obra","Encanadora":"mecanica","Marceneiro":"mecanica","Diretor da pedreira":"executivo",
	"Bibliotecária":"livros","Livreiro":"livros","Professora":"livros","Professor":"livros",
	"Ilustradora":"artista","Músico":"musica","Fotógrafo":"foto","Estudante":"estudante",
	"Locador":"executivo","Agente funerária":"executivo","Zelador":"ferrovia","Vigia":"ferrovia",
	"Maquinista":"ferrovia","Bilheteira":"ferrovia","Enfermeira":"saude","Monitora":"estudante",
	"Costureira":"artista","Pianista":"executivo","Regente do coral":"executivo"}
const COATS={"marujo":"eddbb8","pesca":"dda125","fabrica":"c45a27","obra":"387790","doca":"17697c","ferrovia":"21405d","mecanica":"216a77","punk":"322633","cozinha":"eee2c9","executivo":"344359","saude":"d4efdb","turista":"228689"}
const INK="1d2637"
const IVORY="ffedc6"
const WINE="ad2532"
const GOLD="ffc247"

static func outfit(role,c,coat):
	match role:
		"marujo","artista":
			for j in range(4):
				c.box(0,.07+j*.108,0,.462,.05,.385,INK if role=="marujo" else IVORY)
			c.box(0,.48,0,.48,.088,.38,WINE)
			c.box(.038,.36,.206,.1,.22,.057,WINE)
		"obra","doca","fabrica","mecanica":
			c.box(0,.17,0,.474,.41,.4,"194363" if role=="mecanica" else coat)
			for s in [-1,1]:
				c.box(.132*s,.317,0,.081,.51,.419,IVORY if role!="mecanica" else "b77936")
			c.box(0,.082,0,.5,.081,.416,GOLD if role!="mecanica" else "643824")
			c.box(-.22,.054,.092,.14,.19,.24,"6d3d25")
		"feira","cozinha","florista":
			c.box(0,.21,.204,.36,.43,.052,IVORY if role!="cozinha" else "ae3737")
			c.box(0,-.018,.205,.48,.27,.058,IVORY if role!="cozinha" else "ae3737")
			c.box(0,.045,.242,.262,.143,.046,"a65331" if role!="florista" else "37805e")
			c.box(0,.496,0,.51,.082,.392,WINE)
		"turista","foto":
			for s in [-1,1]:
				c.box(.15*s,.409,.191,.063,.319,.068,INK)
			c.box(0,.234,.226,.373,.21,.15,INK)
			c.box(-.11,.353,.218,.121,.068,.081,IVORY)
			c.box(0,.22,.312,.16,.16,.079,"b0cbd2")
			c.box(0,.22,.369,.111,.111,.044,INK)
		"executivo","ferrovia","saude":
			for j in range(4):
				c.box(0,.499-.058*j,.196,.255-.057*j,.062,.035,IVORY)
			c.box(0,.305,.23,.068,.371,.047,WINE if role!="ferrovia" else GOLD)
			c.box(.126,.35,.215,.126,.081,.05,GOLD if role=="ferrovia" else IVORY)
			c.box(0,-.047,0,.48,.144,.389,coat)
		"estudante","entrega","musica","livros":
			var pack="d76d26" if role=="entrega" else "773427" if role=="livros" else "20607d"
			c.box(0,.213,-.322,.46,.57,.267,pack)
			c.box(0,.102,-.483,.353,.23,.131,pack)
			c.box(0,.196,-.554,.347,.048,.012,GOLD)
			for s in [-1,1]:
				c.box(.169*s,.334,.207,.072,.463,.068,pack)
			if role=="musica":
				c.box(.16,.09,-.56,.35,.61,.21,"bd6324")
				c.box(.16,.583,-.56,.103,.71,.102,"603929")
				c.box(.16,.978,-.56,.18,.23,.139,GOLD)
		"punk","pesca":
			c.box(0,.09,0,.47,.3,.39,coat)
			c.box(0,.468,0,.511,.134,.418,INK)
			for j in range(5):
				c.box(-.167+j*.084,.459,.225,.043,.047,.047,"edce95")
			c.box(0,.032,0,.49,.07,.411,"c64e31" if role=="punk" else "654121")

static func hat(h,role,coat,hair,variant):
	match role:
		"feira","turista","florista","pesca":
			var straw=GOLD if role=="pesca" else "e6b566"
			h.box(0,.464,0,.89,.065,.621,straw)
			h.box(0,.472,0,.678,.076,.82,straw)
			h.box(0,.576,0,.55,.222,.534,straw)
			h.box(0,.539,0,.578,.069,.555,WINE if role!="pesca" else INK)
			if role=="florista":
				for j in range(5):
					h.box(.223+.091*cos(j*1.25),.561+.091*sin(j*1.25),.314,.1,.097,.065,"e64374")
				h.box(.223,.564,.338,.091,.088,.067,GOLD)
		"marujo","ferrovia","executivo","artista","livros":
			var cap={"marujo":IVORY,"ferrovia":INK,"executivo":"4b3740","artista":"bb3037","livros":"64344d"}[role]
			h.box(0,.46,0,.527,.14,.492,INK)
			h.box(-.069 if role in ["artista","livros"] else 0,.574,-.014,.629,.156,.562,cap)
			if role=="executivo":
				h.box(0,.449,0,.72,.061,.66,cap)
				h.box(0,.53,0,.64,.068,.58,"b08059")
			elif role in ["artista","livros"]:
				h.box(-.18,.68,0,.077,.104,.071,cap)
			else:
				h.box(0,.42,.299,.451,.056,.218,INK)
				h.box(0,.529,.277,.108,.125,.05,GOLD)
		"fabrica","doca","obra","entrega","mecanica":
			var helmet={"doca":"fb7929","obra":IVORY,"entrega":"c63036","mecanica":"388697","fabrica":GOLD}[role]
			for j in range(4):
				var w=.612-j*.054
				h.box(0,.446+j*.067,-.021,w,.087,w,helmet)
			h.box(0,.425,.218,.645,.064,.348,helmet)
			h.box(0,.639,0,.098,.124,.471,helmet)
			if role in ["fabrica","mecanica"]:
				h.box(0,.36,.278,.488,.143,.102,INK)
				for s in [-1,1]:
					h.box(.12*s,.358,.335,.16,.087,.037,"94c9c7")
		"cozinha","saude":
			h.box(0,.501,0,.536,.187,.515,IVORY)
			if role=="cozinha":
				for x in [-1,0,1]:
					h.box(x*.211,.685,0,.24,.29-.095*abs(x),.57,"fff1d8")
			else:
				h.box(0,.515,.267,.14,.053,.04,"257b65")
		"punk":
			for j in range(6):
				h.box(0,.57+.021*j,-.244+j*.088,.154,.21+.044*(j%3),.09,"ef3b81" if variant%2 else "32dfcd")
			for s in [-1,1]:
				h.box(.245*s,.206,0,.058,.087,.085,GOLD)
		"musica","estudante","foto":
			h.box(0,.574,0,.582,.066,.11,INK)
			for s in [-1,1]:
				h.box(.27*s,.419,0,.072,.344,.122,INK)
				h.box(.287*s,.267,0,.135,.244,.216,INK)
				h.box(.362*s,.274,0,.036,.15,.136,GOLD if role=="musica" else coat)
	if role in ["pesca","marujo","doca"] and variant%2:
		h.box(0,.061,.188,.407,.161,.135,hair)
		h.box(0,-.031,.179,.27,.064,.104,hair)
	if role in ["turista","livros","executivo","foto"]:
		h.box(0,.235,.252,.486,.052,.041,INK)
		for s in [-1,1]:
			h.box(.113*s,.226,.251,.193,.141,.063,INK)
			h.box(.113*s,.226,.289,.138,.087,.034,"9fc7c7" if role=="livros" else "405061")
