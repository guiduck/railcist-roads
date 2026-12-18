extends RefCounted
# Uma ocorrência por pessoa escalada para a decisão. Nenhum dado entra na física.
const FIELDS=["Gênero","Religião","Faixa etária","Profissão","Região"]
const PAGE=6
var opened=false
var trips=[]
var axis=0
var source=0
var page=0
var rows=[]
var encounters=0
var deaths=0
var covered=0
var matched=0
var sample=0
var own_wait=0
var peer_wait=0.0
var own_a=0
var peer_a=0.0
var friend={}
var note=""

static func capture(b):
	var roll=[]
	var mask=0
	for i in range(b.count_people()+b.crowd.size()):
		var card=b.name_card(i)
		var age=card[1]
		var band="Até 24 anos" if age<25 else "25 a 34" if age<35 else "35 a 44" if age<45 else "45 a 54" if age<55 else "55 a 64" if age<65 else "65 ou mais"
		# Idades de figurantes são valores de animação, não dados biográficos.
		if i>=b.count_people():
			band="Não informada"
		var faith="Cristianismo" if card[6] in ["Cristã","Cristão"] else card[6]
		roll.append([card[5],faith,band,card[2] if card[2] else "Não informada"])
		if i in b.lost:
			mask|=1<<i
	return {"roll":roll,"mask":mask,"region":b.REGIONS[b.region][0]}

func prepare(b):
	trips=b.summary_trips().filter(func(s): return s.has("census"))
	covered=b.summary_trips().size()
	friend={}
	note=""
	axis=0
	source=0
	opened=false
	recount()

func recount():
	page=0
	encounters=0
	deaths=0
	matched=0
	sample=0
	own_wait=0
	peer_wait=0
	own_a=0
	peer_a=0
	var groups={}
	for s in trips:
		var c=s.census
		var peer=c.get("others",[]) if source==1 else friend.get(c.get("key",""),[]) if source==2 else []
		if source and not peer:
			continue
		matched+=1
		if source:
			sample+=peer[0]
			own_wait+=int(c.waited)
			own_a+=int(s.lane==0)
			peer_wait+=float(peer[2])/peer[0]
			peer_a+=float(peer[1])/peer[0]
		for i in range(c.roll.size()):
			var label=c.region if axis==4 else c.roll[i][axis]
			if not groups.has(label):
				groups[label]={"label":label,"saved":0,"dead":0,"other":0.0}
			var row=groups[label]
			encounters+=1
			if c.mask & (1<<i):
				row.dead+=1
				deaths+=1
			else:
				row.saved+=1
			if source:
				row.other+=1.0-float(peer[3+i])/peer[0]
	rows=groups.values()
	rows.sort_custom(func(a,b):
		if a.dead!=b.dead:
			return a.dead>b.dead
		return a.saved>b.saved if a.saved!=b.saved else a.label<b.label)

func leader(key):
	var highest=0
	var names=[]
	for row in rows:
		if row.label in ["Não informado","Não informada","Não declarada"] or row[key]<=0:
			continue
		if row[key]>highest:
			names.clear()
			highest=row[key]
		if row[key]==highest:
			names.append(row.label)
	if not highest:
		return "Nenhum registro"
	var who=names[0] if names.size()==1 else "%d grupos empatados"%names.size()
	return "%s    ·    %d"%[who,highest]

# Código portátil sem nomes, perfis, texto ou objetos serializados.
# 8 bytes da chave da situação, 4 de resultados e um de via/espera por trecho.
func encode():
	var raw=PackedByteArray()
	for s in trips:
		var c=s.census
		if not c.has("key"):
			continue
		if raw.is_empty():
			raw.append_array(c.nonce.hex_decode())
		raw.append_array(c.key.hex_decode())
		var offset=raw.size()
		raw.resize(offset+5)
		raw.encode_u32(offset,c.mask)
		raw[offset+4]=s.lane+2*int(c.waited)
	if not raw:
		return ""
	var data=Marshalls.raw_to_base64(raw)
	return "T17-"+data+"-"+data.sha256_text().left(8)

func import_code(text):
	var code=text.strip_edges()
	if code.length()>1500 or not code.begins_with("T17-") or code.count("-")!=2:
		return "Código inválido. Copie a mensagem inteira a partir de T17."
	var packed=code.get_slice("-",1)
	if packed.sha256_text().left(8)!=code.get_slice("-",2):
		return "Código incompleto ou alterado."
	var raw=Marshalls.base64_to_raw(packed)
	if raw.size()<21 or (raw.size()-8)%13 or raw.size()>1048:
		return "Tamanho de código inválido."
	var by_key={}
	for s in trips:
		if s.census.has("key"):
			by_key[s.census.key]=s.census
			if s.census.nonce==raw.slice(0,8).hex_encode():
				return "Esse código é do seu próprio registro."
	var incoming={}
	for offset in range(8,raw.size(),13):
		var key=raw.slice(offset,offset+8).hex_encode()
		if not by_key.has(key):
			continue
		var n=by_key[key].roll.size()
		var mask=raw.decode_u32(offset+8)
		var flags=raw[offset+12]
		if flags>3 or mask>>n or incoming.has(key):
			return "Resultados incompatíveis."
		var peer=[1,1-(flags&1),flags>>1]
		for i in range(n):
			peer.append((mask>>i)&1)
		incoming[key]=peer
	if not incoming:
		return "Vocês ainda não têm dilemas em comum."
	friend=incoming
	source=2
	recount()
	return "Código lido. Comparando somente situações em comum."
