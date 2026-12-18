extends RefCounted
const NOTES=[
	["Anota o preço das frutas num caderno que era da mãe.","Quer montar uma banca coberta para os dias de chuva."],
	["Aprendeu a cantar ouvindo os ensaios pela janela.","Prepara um concerto para ajudar a reformar o salão."],
	["Organiza uma estante de trocas perto da passagem.","Reúne livros para a nova biblioteca do bairro."],
	["Guarda bilhetes antigos dentro dos romances.","Sonha abrir um clube de leitura no vagão das seis."],
	["Mede o vento com uma fita presa ao pulso.","Está testando um novo desenho de pipa para o festival."],
	["Sabe reconhecer os maquinistas só pelo apito.","Quer recuperar o jardim que havia atrás do posto."],
	["Costura retalhos das barracas em dias de folga.","Vai expor uma colcha com as cores da cidade."],
	["Ajuda a encontrar lares para bichos resgatados.","Organiza uma campanha de adoção na estação."],
	["Grava os sons dos trens e transforma os ritmos em música.","Prepara uma apresentação para o sarau da estação."],
	["Decora cada atalho do bairro por causa das entregas.","Defende um abrigo para ciclistas junto ao mercado."],
	["Cultiva mudas em latas de chá reutilizadas.","Quer plantar flores ao longo da linha."],
	["Conhece as histórias de quando a linha era de madeira.","Participa de um projeto de memória ferroviária."]
]
const HOBBIES=["desenhar fachadas","jogar dominó","andar de bicicleta","cuidar de suculentas","colecionar selos","fotografar trens","dançar no cais","ler histórias policiais","cozinhar para os amigos"]
const ADDRESSES=["Rua das Palmeiras","Travessa do Chá","Rua do Canal","Largo da Feira","Alameda das Flores","Rua dos Trilhos","Beco da Luz"]
const FAMILY_AGES=[31,36,28,34,39,32]
func describe(n,i):
	var r=n.residents[i]
	var data=n.story(i)
	var home=ADDRESSES[(i*5)%7]+", "+str(3+(i*13)%181)
	var age=20+(i*17+4)%47
	var note=""
	var goal=""
	var stats=""
	if r.has("special"):
		note=data[6]
		if r.family:
			age=FAMILY_AGES[r.slot]
			goal="Atravessa para o outro lado do canal depois do chá." if r.get("assigned",false) else "Dá a volta na praça perto da casa de chá, longe das cancelas."
			stats="Passeio em família"
		else:
			goal="Leva um dos cartazes." if r.sign else "Caminha junto ao grupo."
			stats="Manifestação   ·   "+data[5]
	elif r.pet:
		age=1+i%13
		note=["Dorme nas caixas vazias da feira e corre atrás de folhas.","Reconhece o sino do vendedor de chá e vem pedir carinho.","Adora correr ao lado das bicicletas dos entregadores."][i%3]
		goal="O pessoal da feira mantém um pote de água ao lado da banca."
		stats="Encontros no bairro   ·   %d"%r.visits
	else:
		if r.circle==11:
			age=62+i%24
		note=NOTES[r.circle][0]
		goal=NOTES[r.circle][1]
		stats="Gosta de "+HOBBIES[i%HOBBIES.size()]+"."
	if not r.has("special"):
		var origin=r.route[0]
		var town="Desvio 17"
		var best=35.0
		var area=n.get_parent().region
		for stop in [[n.rails.stops[0],"Nara"],[n.rails.end_point,"Linhai"],[area.NORTH,"Vélia"],[n.rails.depot_point,"Posto 17"]]:
			if origin.distance_to(stop[0])<best:
				best=origin.distance_to(stop[0])
				town=stop[1]
		for k in range(area.hamlets.size()):
			if origin.distance_to(area.hamlets[k])<best:
				best=origin.distance_to(area.hamlets[k])
				town=area.design.TOWNS[k]
		home+="   ·   "+town
	return [age,home,note,goal,stats]
