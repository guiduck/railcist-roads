extends RefCounted
# Cidade -> estilo, endereço, trio de lojas, moradores e uma memória do lugar.
# As duas pontas de cada concessão são cidades-base em noites alternadas.
const TOWNS={
	"Nara":[0,"Rua das Mangueiras",[0,1,2],"Dina Neco Mira","O pessoal amarra fitas nas mangueiras. Cada fita é um trem que voltou inteiro."],
	"Linhai":[1,"Alameda das Lanternas",[3,4,5],"Tami Jin Lin","De manhã o canal leva as lanternas apagadas. Meu pai recolhe as de papel azul."],
	"Candeia":[2,"Vila das Caldeiras",[6,7,8],"Jairo Zuleica Tadeu","O sino da fábrica rachou na guerra. O último turno agora sai pelo apito do T17."],
	"Alto":[3,"Passo dos Sinos",[9,5,1],"Irene Bento Ofélia","A neve cobriu os degraus. Os sinos é que me guiaram de volta."],
	"Belmonte":[4,"Largo do Observatório",[4,10,7],"Ivo Olívia Marisa","O vigia dizia que dava para ver o futuro daqui. Eu só via meu irmão na plataforma."],
	"Costa":[5,"Cais das Redes",[11,2,3],"Tomé Celina Amira","Quando a maré sobe, os barcos ficam na altura da janela da cozinha."],
	"Jade":[1,"Pátio do Vidro",[4,1,6],"Min Iná Tiago","A luz verde das janelas vem de garrafas derretidas depois da enchente."],
	"Porto Ipê":[5,"Rua das Barcas",[2,11,5],"Omar Dora Rui","As flores dos ipês caem nos barcos. A barqueira chama isso de pedágio."],
	"Salina":[5,"Doca do Sal",[11,0,9],"Joel Maia Anaís","O sal seco faz o chão brilhar mesmo depois que apagam os postes."],
	"Bambu":[1,"Travessa das Flautas",[8,3,1],"Liu Nina Lino","Dá para reconhecer o vento sul pelo som das flautas na janela."],
	"Cedro":[2,"Largo do Relógio",[7,6,5],"Hugo Júlia Isaac","O relógio da praça ainda marca a hora da primeira greve."],
	"Anil":[0,"Beco dos Tintureiros",[1,10,0],"Janete Izabel Fátima","No sábado, o canal ficava azul de tanta roupa nova no varal."],
	"Forja":[2,"Rua do Martelo",[6,0,11],"Osvaldo Yuri Gil","O portão da escola foi feito com as rodas do primeiro trem."],
	"Pedra":[4,"Escada de Granito",[10,6,9],"Noel Sofia Dário","Meu avô talhou os degraus e deixou as iniciais no último."],
	"Argila":[0,"Bairro dos Fornos",[0,9,1],"Cila Elisa Clara","Os meninos ainda escrevem recados nas telhas antes de secar."],
	"Névoa":[3,"Ladeira da Bruma",[5,7,3],"Valdemar Irina Noa","De madrugada a neblina esconde até o outro lado do balcão."],
	"Pontal":[5,"Rua do Faroleiro",[11,10,8],"Cristina Iara Alex","O faroleiro deixa a janela acesa para a filha que trabalha no último barco."],
	"Lago":[4,"Margem do Espelho",[3,10,2],"Nair Vítor Ravi","Um dia vi dois trens no lago. Só um deles fez barulho."],
	"Gelo":[3,"Praça dos Patins",[6,9,4],"Félix Vera Isa","Antes da ponte, atravessávamos o rio de patins."],
	"Pinhal":[3,"Ronda dos Pinheiros",[9,8,0],"Iuri Luz Nori","Cada família planta um pinheiro quando nasce uma criança."],
	"Mina":[2,"Galeria do Carvão",[7,8,10],"Igor Nélia Davi","O coral dos mineiros ensaia no túnel. A última nota dura um minuto."],
	"Luar":[4,"Pátio da Lua",[10,3,7],"Bela André Sara","A praça tem doze pedras brancas. A sombra da torre conta os meses."],
	"Passo":[3,"Rua dos Trenós",[9,11,6],"Heitor Milena Rute","O carteiro treinou os cães para achar as casas soterradas."],
	"Vento":[4,"Mirante dos Cataventos",[8,4,6],"Gael Mário Vilma","Quando os cataventos param, a neve está chegando."],
	"Monte":[3,"Ladeira dos Casacos",[1,9,5],"Célio Estela Ada","Penduramos casacos no corrimão para quem vem de longe."],
	"Rios":[4,"Largo das Duas Pontes",[2,5,10],"Tainá Caio Tito","As duas pontes são iguais. As crianças pintaram uma de amarelo."],
	"Borda":[3,"Mirante da Divisa",[4,7,9],"Sílvia Marcelo Nico","Um dos bancos da praça fica do outro lado da fronteira."],
	"Aço":[2,"Pátio dos Guindastes",[6,11,8],"Bruno Luís Mimi","O guindaste torto é o primeiro desenho que toda criança daqui faz."],
	"Ponte":[2,"Arcos do Viaduto",[7,5,2],"Otávio Vivian Jaime","Embaixo do arco mais alto tem uma orquestra de operários."],
	"Silo":[0,"Rua das Colheitas",[0,9,6],"Dora Irene Olavo","No verão o chão fica dourado de tanto grão perdido na descarga."],
	"Porto":[5,"Doca dos Emigrantes",[11,4,0],"Rita Adélia Nilo","Minha mala ainda tem a etiqueta do navio em que cheguei."],
	"Jardim":[0,"Alameda das Dálias",[1,2,5],"Lúcia Roni Dalila","O canteiro da praça já foi um vagão de carga."],
	"Cais":[5,"Beco das Velas",[3,11,1],"Lua Ciro Paloma","Cada vela remendada conta quantos invernos o barco aguentou."],
	"Lima":[0,"Rua das Laranjeiras",[2,0,8],"Ivana León Ravi","Quando venta para o norte a estação inteira cheira a laranja."],
	"Estrela":[1,"Largo dos Cometas",[4,3,10],"Sol Noemi Saulo","A escola inventou um céu de papel para as noites de chuva."],
	"Mata":[0,"Trilha das Folhas",[5,1,9],"João Lina Abel","O primeiro maquinista plantou as árvores que agora escondem a estação."]
}
# Nome da loja, letreiro, atividade, lembrança, história e reação em casa.
const PLACES=[
	["Padaria","PAO","Assar uma broa","broa de milho","A primeira fornada vai para os motoristas do turno da madrugada. Quer pôr as mãos na massa?","Lia    “Se eu partir a broa em três, você come com a gente?”"],
	["Ateliê","ATELIE","Estampar um lenço","lenço estampado","Escolho uma cor por estação. Ainda tenho tinta para uma última estampa.","Ana    “Ela amarrou o lenço no travesseiro. Disse que agora é a bandeira da família.”"],
	["Floricultura","FLORES","Montar um ramo","ramo de flores","Guardei as menores. São as únicas que cabem na janela de um quarto de pensão.","Lia    “Posso secar as flores dentro do seu livro de horários?”"],
	["Casa de chá","CHA","Preparar uma infusão","chá de folhas","Minha mãe me ensinou a esperar o segundo apito da chaleira. O primeiro é só para acordar.","Ana    “Vou guardar a última xícara pra quando você voltar amanhã.”"],
	["Estúdio","FOTO","Revelar uma foto","fotografia da rua","O vidro treme quando o trem passa. Repare como os faróis viram riscos de luz no negativo.","Lia    “Achei a nossa janela na foto! Aquela luzinha, ali no canto.”"],
	["Livraria","LIVROS","Imprimir um conto","conto ilustrado","Faltou papel. Usei o verso dos horários antigos para imprimir uma história de aventuras.","Lia    “O trem da história passa na nossa rua. Lê mais uma página?”"],
	["Oficina","OFICINA","Montar um trenzinho","trem de lata","Essas sobras de metal iam para o forno. Já fiz duas rodas. Quer encaixar as outras?","Lia    “Ele faz o mesmo barulho do seu! Vou montar uma estação embaixo da cama.”"],
	["Rádio","RADIO","Gravar uma mensagem","fita de voz","Tenho alguns segundos de fita antes do boletim. Diga alguma coisa que sua família possa ouvir amanhã.","Ana    “A Lia voltou a fita cinco vezes só pra ouvir você dando boa-noite.”"],
	["Discos","DISCOS","Escolher um disco","disco de valsa","O lado A está riscado. No lado B tem uma valsa que o pessoal dançava na plataforma.","Ana    “Tirei as malas do caminho. Ainda cabe uma dança nesse quarto.”"],
	["Malharia","MALHAS","Tecer um cachecol","cachecol de lã","Sobrou um novelo da encomenda dos guardas. Segura essa ponta e eu te ensino o primeiro ponto.","Lia    “Se a gente sentar bem perto, o cachecol esquenta nós dois.”"],
	["Observatório","LUNETA","Traçar as estrelas","mapa do céu","À noite eu apago as luzes da cúpula e copio o desenho do céu no papel. Quer tentar?","Lia    “Liguei as estrelas com o lápis. Virou uma ferrovia!”"],
	["Estaleiro","BARCOS","Talhar um barquinho","barquinho de madeira","Meu primeiro barco foi feito de uma caixa de sardinhas. Hoje tenho um pedaço de cedro pra você.","Lia    “Ele atravessou a bacia inteira sem afundar!”"]
]
const REUNIONS=[
	"A broa chegou quentinha? A de hoje vai com erva-doce. O padeiro da manhã finalmente me deu a receita.",
	"Reconheci sua estampa num retalho que sobrou. Fiz um bolso novo no avental com ele.",
	"As flores duram mais se trocar a água antes de dormir. Minha avó punha uma moeda no vaso.",
	"Conseguiu esperar o segundo apito? Eu quase nunca consigo depois de um turno comprido.",
	"Revelei mais uma foto da rua. Dessa vez dá pra ver seu rosto na janela da cabine.",
	"Escrevi outra página daquele conto. O maquinista descobriu uma estação que só aparece na chuva.",
	"E as rodas do trenzinho? Se começarem a chiar, traz aqui que eu dou um jeito.",
	"Ainda lembro da sua voz no microfone. Naquela noite até o operador ficou com saudade de casa.",
	"Chegaram mais discos do salão da estação. Se ouvir aquela valsa na rua, sou eu ensaiando.",
	"Terminei um par de luvas com a lã do seu cachecol. Vou dar pro guarda do turno da madrugada.",
	"Guarda aquele mapa. Daqui a seis meses as mesmas estrelas vão estar do outro lado do céu.",
	"Seu barquinho já fez a primeira viagem? Meu próximo projeto é uma ponte pra atravessar a bacia."
]
const STYLES=[
	["Mercado das Palmeiras","Rua do Pomar","Travessa dos Tecidos","934627","344e3b","edaa47","45404a"],
	["Praça das Lanternas","Arco de Jade","Beco do Canal","9e332b","195254","ff7251","313e49"],
	["Largo dos Operários","Rua dos Rebites","Viela do Vapor","85452e","273846","ff9744","41393b"],
	["Praça dos Pinheiros","Rua da Geada","Rampa do Sino","365764","553947","a1e2fd","536270"],
	["Mirante da Lua","Rua das Cúpulas","Travessa do Céu","38416e","186272","deaf77","3c415b"],
	["Praça do Farol","Rua das Âncoras","Rampa do Peixe","216777","79443a","8ee3d9","354752"]
]
var city:String
var style:int
var theme:Array
var row:Array
var places=[]
var owners=[]
var doors=[]

func setup(name):
	city=name
	row=TOWNS[city]
	style=row[0]
	theme=STYLES[style]
	var offset=[0,-2,2,1,-1,0][style]
	for i in range(3):
		places.append(PLACES[row[2][i]])
		owners.append(row[3].split(" ")[i])
		doors.append(Vector2((i-1)*[19,18,21,17,20,19][style]+offset,-25.0))
