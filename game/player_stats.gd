extends RefCounted
const FIELDS=["gender","nation","age"]
const NAMES=["Gênero","Nacionalidade","Faixa etária"]
const GENDER={"woman":"Mulher","man":"Homem","nonbinary":"Não binário","other":"Outro"}
const AGES=["under18","18-24","25-34","35-44","45-54","55-64","65+"]
const COUNTRIES=["BR","PT","AR","US","MX","ES"]
var profile={}
var draft={}
var tab="results"
var groups={}
var field=0
var page=0
var typing=false
var chosen=[]
var subpage=0

func reset():
	tab="results"
	typing=false
	groups={}
	page=0
	field=0

func valid(k,v):
	if not v is String:
		return false
	match k:
		"gender": return GENDER.has(v)
		"age": return AGES.has(v)
		"nation": return v.length()==2 and v.unicode_at(0) in range(65,91) and v.unicode_at(1) in range(65,91)
	return false

func load_profile(cache):
	profile={}
	for k in FIELDS:
		var v=cache.get_value("perfil",k,"")
		if valid(k,v):
			profile[k]=v

func receive(c,data):
	groups={}
	if not data is Dictionary:
		return
	for k in FIELDS:
		var buckets=data.get(k,{})
		if not buckets is Dictionary:
			continue
		for v in buckets:
			var counts=buckets[v]
			if valid(k,v) and c.valid_counts(counts,c.labels.size()+1) and counts[0]>=5:
				if not groups.has(k):
					groups[k]=[]
				groups[k].append([v,counts.map(func(count): return int(count))])
	for k in groups:
		groups[k].sort_custom(func(a,b): return a[1][0]>b[1][0])

func key(e):
	if not typing or tab!="profile":
		return
	var code=draft.get("nation","")
	if e.keycode==KEY_BACKSPACE:
		code=code.left(maxi(0,code.length()-1))
	elif e.keycode>=KEY_A and e.keycode<=KEY_Z:
		code=("" if code.length()==2 else code)+String.chr(e.keycode)
	elif e.keycode==KEY_ENTER:
		typing=false
	draft.nation=code

func handle(c,action):
	if action=="profile":
		draft=profile.duplicate()
		typing=false
		tab="profile"
		return true
	if action=="cohorts":
		tab="groups"
		page=0
		return true
	if tab=="results":
		return false
	if action in ["compare","return_stats"]:
		tab="groups" if tab=="victims" else "results"
		typing=false
	elif action=="other_country":
		typing=true
		draft.nation=""
	elif action.begins_with("set_"):
		var bits=action.split("_")
		var k=bits[1]
		var v=bits[2]
		typing=false
		if draft.get(k)==v:
			draft.erase(k)
		elif valid(k,v):
			draft[k]=v
	elif action in ["save_profile","erase_profile"]:
		if action=="erase_profile":
			draft={}
		profile={}
		if c.cache.has_section("perfil"):
			c.cache.erase_section("perfil")
		for k in draft:
			if valid(k,draft[k]):
				profile[k]=draft[k]
				c.cache.set_value("perfil",k,draft[k])
		c.saved=not c.persist or c.cache.save(c.FILE)==OK
		typing=false
		tab="results"
	elif action.begins_with("field_"):
		field=int(action.right(1))
		page=0
	elif action.begins_with("bucket_"):
		chosen=groups[FIELDS[field]][int(action.trim_prefix("bucket_"))]
		subpage=0
		tab="victims"
	elif action=="more_people":
		subpage+=1
	elif action=="less_people":
		subpage=maxi(0,subpage-1)
	elif action=="more_groups":
		page+=1
	elif action=="less_groups":
		page=maxi(0,page-1)
	return true

func label(v):
	return GENDER.get(v,"Até 17" if v=="under18" else v)

func option(u,k,v,x,y,w):
	u.btn("set_"+k+"_"+v,x,y,w,47,label(v),5 if draft.get(k)==v else 0,17)

func draw(u,c):
	u.txt(257,130,"MESMO DILEMA    /    "+c.title.to_upper(),16,u.LILAC)
	u.btn("return_stats",1126,110,212,47,"Voltar    Esc",0,17,"back")
	if tab=="victims":
		var n=chosen[1][0]
		u.txt(257,191,NAMES[field]+"    /    "+label(chosen[0]),30,u.BONE,u.title)
		u.txt(257,234,"Comunidade   •   %d viagens    /    As porcentagens usam o total deste grupo."%n,17,u.GRAY)
		u.txt(257,295,"MORADOR",17,u.GOLD)
		u.txt(602,295,"FICHA",17,u.GOLD)
		u.txt(1120,295,"MORTES",17,u.GOLD)
		for j in range(subpage*7,mini(subpage*7+7,c.labels.size())):
			var y=346+(j%7)*48
			var total=chosen[1][1+j]
			u.txt(257,y,c.labels[j],18)
			u.txt(602,y,c.bios[j],17,u.GRAY)
			u.txt(1120,y,"%d    /    %.0f%%"%[total,100*total/n],18,u.RED if total else u.AQUA)
		if c.labels.size()>7:
			u.btn("less_people" if subpage else "",963,714,166,48,"Anterior",0 if subpage else 3,17)
			u.btn("more_people" if subpage*7+7<c.labels.size() else "",1150,714,166,48,"Próxima",0 if subpage*7+7<c.labels.size() else 3,17)
		return
	if tab=="profile":
		u.txt(257,188,"Meu perfil opcional",35,u.BONE,u.title)
		u.txt(257,227,"Deixe em branco o que preferir. Clique de novo em uma opção para desmarcar.",18,u.GRAY,u.normal)
		u.txt(257,286,"GÊNERO",16,u.GOLD)
		for j in range(4):
			option(u,"gender",GENDER.keys()[j],257+244*j,304,227)
		u.txt(257,395,"NACIONALIDADE    /    SIGLA DO PAÍS",16,u.GOLD)
		for j in range(COUNTRIES.size()):
			option(u,"nation",COUNTRIES[j],257+110*j,411,98)
		var code=draft.get("nation","")
		var custom=typing or code!="" and not COUNTRIES.has(code)
		u.btn("other_country",917,411,300,47,("Outra sigla    "+code+"__".substr(code.length())) if custom else "Outra    •    digite 2 letras",5 if custom else 0,17)
		u.txt(257,505,"FAIXA ETÁRIA    /    ANOS",16,u.GOLD)
		for j in range(AGES.size()):
			option(u,"age",AGES[j],257+139*j,521,127)
		u.line(257,600,1340,600)
		u.paragraph(257,639,1036,"Salvar guarda o perfil neste computador. Só os campos escolhidos seguem com a viagem se você clicar em Enviar viagem e perfil. Apagar aqui não desfaz envios anteriores.",18)
		u.btn("erase_profile",257,723,255,55,"Apagar perfil local",0,17)
		u.btn("save_profile" if code.length()!=1 else "",929,723,407,55,"Salvar neste PC" if code.length()!=1 else "Complete a sigla do país",2 if code.length()!=1 else 3,18)
		return
	u.txt(257,187,"Respostas por grupo",34,u.BONE,u.title)
	u.txt(257,225,"Comunidade   •   Cada grupo inclui apenas viagens com o campo informado, inclusive a sua se enviada.",17,u.GRAY,u.normal)
	for j in range(3):
		u.btn("field_"+str(j),257+291*j,254,276,46,NAMES[j],1 if j==field else 0,18)
	var rows=groups.get(FIELDS[field],[])
	if rows.is_empty():
		u.txt(257,413,"Sem dados suficientes para este recorte." if c.endpoint else "Comunidade sem servidor configurado.",24,u.BONE,u.title)
		u.paragraph(257,463,870,"Para aparecer aqui, um grupo precisa de cinco viagens compartilhadas no mesmo dilema. As partidas locais ficam separadas.",19)
	else:
		for pair in [[257,"GRUPO"],[491,"VIAGENS"],[622,"MORTES"],[747,"POR VIAGEM"],[924,"VÍTIMA MAIS FREQUENTE"]]:
			u.txt(pair[0],357,pair[1],16,u.GOLD)
		for j in range(page*6,mini(page*6+6,rows.size())):
			var y=405+(j%6)*45
			var counts=rows[j][1]
			var deaths=counts.slice(1)
			var total=deaths.reduce(func(a,b): return a+b,0)
			var top=deaths.max()
			var name=c.labels[deaths.find(top)] if top>0 else "Sem mortes"
			if top>0 and deaths.count(top)>1:
				name+=" e mais %d"%(deaths.count(top)-1)
			u.btn("bucket_"+str(j),257,y-28,186,37,label(rows[j][0])+"    ›",0,17)
			u.txt(491,y,str(int(counts[0])),18,u.SKY)
			u.txt(622,y,str(int(total)),18,u.RED if top else u.AQUA)
			u.txt(747,y,"%.2f"%(float(total)/counts[0]),18)
			u.txt(924,y,name+("  (%d)"%top if top else ""),17)
		if rows.size()>6:
			u.btn("less_groups" if page else "",1030,670,142,40,"Anterior",0 if page else 3,16)
			u.btn("more_groups" if page*6+6<rows.size() else "",1184,670,142,40,"Próxima",0 if page*6+6<rows.size() else 3,16)
	u.line(257,723,1340,723)
	u.txt(257,765,"Clique no grupo para ver cada morador. Mínimo de 5 viagens. Uma pessoa pode jogar várias vezes.",17,u.GRAY,u.normal)
