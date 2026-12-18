extends "res://game/dossier.gd"

func handle(action):
	note=""
	if action=="close_file":
		opened=false
	elif action.begins_with("axis_"):
		axis=int(action.right(1))
		recount()
	elif action.begins_with("source_"):
		source=int(action.right(1))
		recount()
	elif action=="next_file":
		page=mini(page+1,maxi(0,ceili(rows.size()/float(PAGE))-1))
	elif action=="prev_file":
		page=maxi(0,page-1)
	elif action=="copy_file":
		var code=encode()
		if code:
			DisplayServer.clipboard_set(code)
			note="Código copiado. Envie para um amigo que terminou uma estadia."
		else:
			note="Nenhuma viagem com código neste registro."
	elif action=="paste_file":
		note=import_code(DisplayServer.clipboard_get())

func preview(u,b):
	u.box(920,286,614,267,u.INK,u.COPPER)
	u.txt(954,326,"ARQUIVO    /    "+("ESTADIA" if b.has_next() else "CAMPANHA INTEIRA"),16,u.GOLD)
	u.txt(954,374,"Dossiê do maquinista",33,u.BONE,u.title)
	var total=0
	var lost=0
	for s in trips:
		total+=s.census.roll.size()
		lost+=s.dead.size()
	u.txt(954,418,("%d salvos     •     %d mortes     •     %d trechos"%[total-lost,lost,trips.size()]) if trips else "Sem fichas demográficas neste arquivo antigo.",19,u.AQUA if not lost else u.BONE)
	u.btn("dossier",952,454,550,63,"Ver grupos e comparar    Tab",1,20,"compare")

func percent(x,y):
	return "%.1f%%"%(100.0*x/y) if y else "—"

func draw(u):
	u.targets.clear()
	u.draw_rect(Rect2(0,0,1600,900),Color("030b10dc"))
	u.box(69,32,1462,836,u.INK,u.COPPER,12)
	u.txt(111,78,"COOPERATIVA     /     ARQUIVO 041     •     "+("ESTADIA" if u.game.book.has_next() else "CONTRATO COMPLETO"),16,u.GOLD)
	u.txt(108,132,"Dossiê do maquinista",39,u.BONE,u.title)
	u.btn("close_file",1333,58,157,52,"Voltar   Esc",0,17,"back")
	for i in range(3):
		u.btn("source_"+str(i),710+i*200,58,190,52,["Meu registro","Comunidade","Amigo"][i],5 if i==source else 0,18)
	u.line(111,155,1489,155,u.COPPER,2)
	for i in range(FIELDS.size()):
		u.btn("axis_"+str(i),111+i*278,177,266,48,FIELDS[i],1 if axis==i else 0,18)
	if not matched:
		var title="Sem fichas nesta estadia"
		var why="Este contrato começou em uma versão que só registrava os nomes das vítimas."
		if source==1:
			title="Sem viagens da comunidade em comum"
			why="Nenhum servidor configurado. Use os códigos para comparar com um amigo." if not u.game.choices.endpoint else "Não recebemos outras respostas para estes dilemas durante as viagens."
		elif source==2:
			title="Compare com um amigo"
			why="Peça o código do dossiê dele. Copie a mensagem inteira e use «Colar código»."
		u.symbol("compare",800,361,64,u.LILAC)
		u.center(800,451,title,34,u.BONE,u.title)
		u.center(800,507,why,21,u.GRAY)
	else:
		table(u)
	u.line(111,749,1489,749,Color("415657"))
	var info="Cada encontro conta uma vez, inclusive se a via foi liberada. Dados ausentes ficam fora dos destaques."
	if source:
		info="Mesmos dilemas e participantes. Cada trecho tem o mesmo peso. As porcentagens contam viagens."
	if trips.size()<covered:
		info="Cobertura parcial. %d de %d trechos têm fichas. Os trechos antigos ficaram fora do cálculo."%[trips.size(),covered]
	u.txt(112,779,info,16,u.GRAY)
	u.txt(112,827,note if note else "Troque códigos de escolhas com amigos. Sem nomes ou dados de perfil.",17,u.AQUA if note else u.BONE)
	u.btn("copy_file",970,795,250,50,"Copiar meu código",0,17,"order")
	u.btn("paste_file",1232,795,257,50,"Colar código",1,17,"compare")

func table(u):
	var colors=[u.AQUA,u.RED,u.LILAC]
	var headers=["MAIS SALVOS","MAIS MORTES","ENCONTROS    /    %d TRECHOS"%matched]
	var values=[leader("saved"),leader("dead"),"%d salvos    •    %d mortes"%[encounters-deaths,deaths]]
	if source:
		headers=["VIA A     /     VOCÊ  •  "+("COMUNIDADE" if source==1 else "AMIGO"),"ESPERA     /     VOCÊ  •  "+("COMUNIDADE" if source==1 else "AMIGO"),"AMOSTRA EM COMUM"]
		values=[percent(own_a,matched)+"    •    "+percent(peer_a,matched),percent(own_wait,matched)+"    •    "+percent(peer_wait,matched),"%d de %d trechos    •    %d viagens"%[matched,trips.size(),sample]]
	for i in range(3):
		var x=111+i*465
		u.box(x,249,447,97,Color("15282c"),Color("314a4e"),5)
		u.line(x+1,260,x+1,334,colors[i],4)
		u.txt(x+21,281,headers[i],15,colors[i])
		u.txt(x+21,323,values[i],22,u.BONE,null,411)
	u.txt(112,389,FIELDS[axis].to_upper(),16,u.GRAY)
	u.center(530,389,"ENCONTROS",16,u.GRAY)
	u.center(694,389,"SALVOS",16,u.AQUA)
	u.center(841,389,"MORTES",16,u.RED)
	u.txt(955,389,"SOBREVIVÊNCIA",16,u.GRAY)
	u.center(1268,389,"VOCÊ",16,u.GRAY)
	if source:
		u.center(1419,389,"COMUNIDADE" if source==1 else "AMIGO",16,u.LILAC)
	for idx in range(page*PAGE,mini(rows.size(),(page+1)*PAGE)):
		var r=rows[idx]
		var y=429+45*(idx%PAGE)
		var n=r.saved+r.dead
		u.line(111,y-28,1489,y-28,Color("314349"))
		u.txt(112,y,r.label,19,u.BONE,null,342)
		u.center(530,y,n,19,u.GRAY)
		u.center(694,y,r.saved,20,u.AQUA)
		u.center(841,y,r.dead,20,u.RED if r.dead else u.GRAY)
		u.draw_rect(Rect2(955,y-14,231,11),u.RED)
		u.draw_rect(Rect2(955,y-14,231.0*r.saved/n,11),u.AQUA)
		u.center(1268,y,percent(r.saved,n),19,u.BONE)
		if source:
			u.center(1419,y,percent(r.other,n),19,u.LILAC)
	var pages=ceili(rows.size()/float(PAGE))
	var footer="Salvos incluem quem saiu da via a tempo. Uma pessoa pode reaparecer em outro trecho."
	if source:
		footer="Os totais são seus. A última coluna mostra a sobrevivência nas outras viagens."
	u.txt(112,712,footer,17,u.GRAY)
	if pages>1:
		u.btn("prev_file" if page else "",1154,680,91,47,"‹",0 if page else 3,24)
		u.center(1321,710,"%d / %d"%[page+1,pages],18,u.BONE)
		u.btn("next_file" if page+1<pages else "",1397,680,91,47,"›",0 if page+1<pages else 3,24)
