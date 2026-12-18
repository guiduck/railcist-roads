extends Node
# A resposta é um vetor de contadores. Os nomes ficam no cliente.
const FILE="user://escolhas_v1.cfg"
const TOTAL=0
const A=1
const D=2
const VALLEY=3
const WAIT_OK=4
const WAIT_LATE=5
const WAIT_LOSS=6
const FAIL=7
const SAFE=8
const PEOPLE=9
var cache=ConfigFile.new()
var labels=[]
var bios=[]
var branches=[]
var local=[]
var shared=[]
var payload={}
var status=""
var endpoint=""
var opened=false
var display_shared=false
var pending=false
var page=0
var title=""
var saved=true
var persist=false
var survey=preload("res://game/player_stats.gd").new()
var sent=false
var fetching=false
var others=[]
var lookup_id=0
var census={}
var ticket_guard={}

func setup(save):
	persist=save
	if not persist:
		return
	cache.load(FILE)
	survey.load_profile(cache)
	var base=OS.get_environment("RAILCIST_STATS_URL").trim_suffix("/")
	if base.begins_with("https://") or base.begins_with("http://127.0.0.1:"):
		endpoint=base+"/v1/choices"

func record(b,working):
	opened=false
	survey.reset()
	others=[]
	sent=false
	fetching=false
	shared=[]
	display_shared=false
	status=""
	pending=false
	page=0
	labels=[]
	bios=[]
	title=b.event_name()
	branches=[b.lane(0),b.lane(1)] if working else ["Feira","Canal"]
	var group=b.count_people()+(b.crowd.size() if working else 0)
	for i in range(group):
		var card=b.name_card(i)
		labels.append(card[0])
		bios.append("%d anos    •    %s    •    %s"%[card[1],card[5],card[6]])
	var fault=working and b.failed
	var waited=(b.stopped or b.signal_wait>0) if working else b.extra_wait>0 or b.wait_signal
	var late=b.arrival_time()>b.DUE_TIMES[b.day] if working else b.eta>b.DUE
	var wait=0 if not waited else 3 if b.lost else 2 if late else 1
	var lane=2 if b.via_valley else b.selected
	var tag=(("regiao-%d/"%b.region if b.region else "")+"turno-%d"%b.shift if working else "gestao")+"|"+str(b.day)+"|"+title+"|"+"|".join(labels)
	if working:
		tag+="|brigada-v3"
	var scenario=tag.sha256_text()
	var token=Crypto.new().generate_random_bytes(16).hex_encode()
	census={}
	ticket_guard={}
	if working and not b.slips.is_empty() and b.slips.back().has("census"):
		census=b.slips.back().census
		census.key=scenario.left(16)
		census.nonce=token.left(16)
		census.waited=waited
	payload={"id":token,"scene":scenario,"n":group,"lane":lane,"wait":wait,"fault":fault,"lost":b.lost.duplicate()}
	var counts=cache.get_value("contagens",scenario,[])
	if not (counts is Array) or counts.size()!=PEOPLE+group:
		counts=[]
		counts.resize(PEOPLE+group)
		counts.fill(0)
	counts[TOTAL]+=1
	counts[A+lane]+=1
	if wait:
		counts[VALLEY+wait]+=1
	counts[FAIL]+=int(fault)
	counts[SAFE]+=int(b.lost.is_empty())
	for i in b.lost:
		counts[PEOPLE+i]+=1
	local=counts
	cache.set_value("contagens",scenario,counts)
	saved=not persist or cache.save(FILE)==OK
	if endpoint:
		fetch()

func valid_counts(data,size):
	return data is Array and data.size()==size and data.all(func(v): return typeof(v) in [TYPE_FLOAT,TYPE_INT] and v>=0 and v<=1000000000 and int(v)==v) and data[0]>0

func fetch():
	if endpoint.is_empty():
		return
	lookup_id+=1
	var request_id=lookup_id
	var token=payload.id
	var entry=census
	var width=local.size()
	var guard=ticket_guard
	var exclude=payload.duplicate(true) if sent else {}
	var http=HTTPRequest.new()
	add_child(http)
	http.timeout=5
	http.max_redirects=0
	http.body_size_limit=262144
	fetching=true
	http.request_completed.connect(func(result,code,_headers,body):
		http.queue_free()
		var data=JSON.parse_string(body.get_string_from_utf8()) if result==HTTPRequest.RESULT_SUCCESS and code==200 else null
		if entry and (not guard.has("submitted") or exclude) and data is Dictionary and valid_counts(data.get("counts"),width):
			snapshot(entry,data.counts,exclude)
		if token!=payload.id or request_id!=lookup_id:
			return
		fetching=false
		if result==HTTPRequest.RESULT_SUCCESS and code==200:
			if data is Dictionary and data.get("counts")==[]:
				status="Ainda não há respostas da comunidade."
				return
			if data is Dictionary and valid_counts(data.get("counts"),local.size()):
				shared=data.counts
				others=shared.duplicate()
				if sent:
					others[TOTAL]-=1
					others[A+payload.lane]-=1
					others[SAFE]-=int(payload.lost.is_empty())
					others[FAIL]-=int(payload.fault)
					if payload.wait:
						others[VALLEY+payload.wait]-=1
					for i in payload.lost:
						others[PEOPLE+i]-=1
				if others[TOTAL]<=0:
					others=[]
				survey.receive(self,data.get("groups",{}))
				display_shared=true
				status=""
				return
		status="Comunidade indisponível." if not shared else ""
	)
	if http.request(endpoint+"/"+payload.scene)!=OK:
		http.queue_free()
		fetching=false
		status="Sem conexão."

static func snapshot(entry,counts,exclude):
	var n=int(counts[TOTAL])-int(not exclude.is_empty())
	if n<=0 or counts.size()!=PEOPLE+entry.roll.size():
		return
	var a=int(counts[A])-int(exclude.get("lane",-1)==0)
	var waited=int(counts[WAIT_OK]+counts[WAIT_LATE]+counts[WAIT_LOSS])-int(exclude.get("wait",0)>0)
	var sample=[n,a,waited]
	for i in range(entry.roll.size()):
		sample.append(int(counts[PEOPLE+i])-int(i in exclude.get("lost",[])))
	if sample.min()>=0 and sample.max()<=n and n>=entry.get("others",[0])[0]:
		entry.others=sample

func share():
	if pending or endpoint.is_empty() or sent:
		return
	pending=true
	lookup_id+=1
	fetching=false
	var vote=payload.duplicate(true)
	if survey.profile:
		vote.profile=survey.profile.duplicate()
	var http=HTTPRequest.new()
	add_child(http)
	http.timeout=6
	http.max_redirects=0
	http.body_size_limit=4096
	var token=payload.id
	var entry=census
	ticket_guard.submitted=true
	http.request_completed.connect(func(result,code,_headers,body):
		http.queue_free()
		if entry and result==HTTPRequest.RESULT_SUCCESS and code==200:
			var response=JSON.parse_string(body.get_string_from_utf8())
			if valid_counts(response,PEOPLE+entry.roll.size()):
				snapshot(entry,response,vote)
		if payload.id!=token:
			return
		pending=false
		if result==HTTPRequest.RESULT_SUCCESS and code==200:
			var data=JSON.parse_string(body.get_string_from_utf8())
			if valid_counts(data,local.size()):
				sent=true
				shared=data
				fetch()
				display_shared=true
				status=""
				return
		status="Servidor indisponível. Mostrando partidas locais."
	)
	if http.request(endpoint,["Content-Type: application/json"],HTTPClient.METHOD_POST,JSON.stringify(vote))!=OK:
		pending=false
		status="Sem conexão."
		http.queue_free()

func handle(action):
	if survey.handle(self,action):
		return
	match action:
		"compare": opened=not opened
		"compare_next": page+=1
		"compare_prev": page-=1
		"compare_online": share()
		"compare_local": display_shared=false
		"compare_shared": display_shared=true

func summary(u,x,y):
	if local.is_empty():
		return
	var vals=others if others else local
	var n=vals[TOTAL]
	var waited=vals[WAIT_OK]+vals[WAIT_LATE]+vals[WAIT_LOSS]
	u.box(x,y,356,196)
	u.txt(x+20,y+31,("COMUNIDADE" if others else "NESTE PC")+"    •    %d %s"%[n,"viagem" if n==1 else "viagens"],16,u.LILAC)
	u.txt(x+20,y+65,"A    %.0f%%"%(100.0*vals[A]/n),19,u.SKY)
	u.txt(x+146,y+65,"D    %.0f%%"%(100.0*vals[D]/n),19,u.GOLD)
	if vals[VALLEY]:
		u.txt(x+243,y+65,"Vale %.0f%%"%(100.0*vals[VALLEY]/n),16,u.AQUA)
	var offset=x+21
	for i in range(3):
		var width=312.0*vals[A+i]/n
		if width>0:
			u.line(offset,y+79,offset+width,y+79,[u.SKY,u.GOLD,u.AQUA][i],5)
			offset+=width
	u.txt(x+20,y+112,"%d sem mortes    •    %d com espera"%[vals[SAFE],waited],17,u.AQUA)
	u.btn("compare",x+20,y+132,316,44,"Comparar escolhas   ›",0,17)

func row(u,x,y,w,label,value,total,color):
	u.txt(x,y,label,17,u.BONE)
	u.txt(x+w-127,y,"%d    /    %.0f%%"%[value,value*100.0/total],17,color)
	u.line(x,y+13,x+w-21,y+13,Color("30454b"),4)
	if value:
		u.line(x,y+13,x+(w-21)*value/float(total),y+13,color,4)

func draw(u):
	u.targets.clear()
	u.draw_rect(Rect2(0,0,1600,900),Color("040b11db"))
	u.box(206,73,1188,752)
	if survey.tab!="results":
		survey.draw(u,self)
		return
	var community=display_shared and not others.is_empty()
	var vals=others if community else local
	var n=vals[0]
	u.txt(257,128,"ESCOLHAS    /    "+("COMUNIDADE" if community else "NESTE COMPUTADOR"),17,u.GOLD)
	u.txt(257,185,title,35,u.BONE,u.title)
	u.txt(257,224,"%d %s    •    "%[n,"partida" if n==1 else "partidas"]+("Outras respostas ao mesmo dilema" if community else "Inclui sua viagem"),18,u.GRAY)
	u.btn("cohorts",776,116,175,52,"Por grupo",0,17,"compare")
	u.btn("profile",965,116,179,52,"Meu perfil",0,17,"person")
	u.btn("compare",1160,116,180,52,"Voltar    Esc",0,17,"back")
	u.line(257,254,1340,254)
	u.txt(257,295,"DESFECHO DA VIAGEM",17,u.GOLD)
	var rows=[branches[0],branches[1],"Contorno do vale","Espera sem mortes e no prazo","Espera sem mortes e com atraso","Espera com mortes","Falha de sinal","Chegadas sem mortes"]
	var y=336
	for i in range(8):
		if i==2 and u.game.working or i==6 and not u.game.working:
			continue
		row(u,257,y,525,rows[i],vals[i+1],n,u.AQUA if i in [3,7] else u.RED if i in [5,6] else u.SKY if i==0 else u.GOLD)
		y+=47
	u.txt(822,295,"MORTES POR PESSOA",17,u.GOLD)
	for j in range(page*6,mini(page*6+6,labels.size())):
		row(u,822,336+(j%6)*47,518,labels[j],vals[PEOPLE+j],n,u.RED)
	if labels.size()>6:
		u.btn("compare_prev" if page else "",822,605,142,42,"Anterior",0 if page else 3,16)
		u.btn("compare_next" if page*6+6<labels.size() else "",978,605,142,42,"Próxima",0 if page*6+6<labels.size() else 3,16)
	u.line(257,664,1340,664)
	u.txt(257,698,"As porcentagens usam todas as partidas. Uma viagem pode aparecer em várias linhas.",17,u.GRAY,u.normal)
	var note="Sem servidor configurado. As partidas ficam neste computador."
	if endpoint:
		note="Perfil opcional. Compartilhe para enviar só esta viagem." if not survey.profile else "Compartilhar envia a viagem e os campos do perfil."
		if sent:
			note="Resposta enviada." if others else "Resposta enviada. Ainda não há outras viagens."
		if others:
			u.btn("compare_local" if community else "compare_shared",775,728,217,52,"Ver neste PC" if community else "Ver comunidade",0,17)
		if not sent:
			u.btn("compare_online" if not pending else "",1010,728,330,52,"Aguarde…" if pending else "Enviar viagem e perfil" if survey.profile else "Enviar só esta viagem",1,17)
	if not saved:
		note="Falha ao salvar. Dados disponíveis nesta sessão."
	u.paragraph(257,751,498,status if status else "Consultando a comunidade…" if fetching else note,17)
