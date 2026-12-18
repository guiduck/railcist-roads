# Railcist Roads

*Estratégia ferroviária 3D e escolhas morais · Plano de design*

O título original de trabalho era Desvio 17. A bifurcação e o posto conservam o número. Para o escopo da versão que já pode ser jogada, consulte o [guia do projeto](AGENTS.md).

**No primeiro dia do mês, você economizou 3.000 créditos passando a linha pelo mercado. Agora são 18h42 e o mercado ainda está aberto.**

![Mapa regional do terceiro mês com o T17 a caminho de Linhai](planejamento/mapa-regional.png)

## Duas escalas, uma ferrovia

No **mapa regional**, o jogador une países fictícios, arrasta trilhos, fecha contratos e escolhe o horário de cada partida. A câmera quase vertical mostra o relevo e o custo de contorná-lo. Selecionar o T17 ilumina o trajeto inteiro até Linhai. O destino fica marcado mesmo com a câmera longe do trem. Um losango indica cada chave de desvio.

Ao selecionar uma chave ou receber um alerta, a câmera **desce ao bairro**. O relógio para durante a transição. A mesma composição surge na mesma direção, com a rota já escolhida. O som do mapa dá lugar ao pregão dos vendedores. Os quatro segundos de decisão só começam quando os dois ramais estão visíveis. Se a passagem estiver livre, a viagem segue no mapa.

[Campanha, orçamento mensal, eventos religiosos e calendário das cidades](planejamento/campanha.md)

## A última bomba antes da feira

![Posto 17 à beira do canal](planejamento/posto-17.png)

O T17 chega ao posto com **60 litros**. Para ir pelo mercado, precisa de 40. Para contornar o bairro, precisa de 80. No rádio, alguém avisa que a feira ainda não desmontou. Com os dois caminhos construídos, uma parada de cinco minutos e 120 créditos em gasolina deixam o contorno disponível com 10 litros de reserva. Se seguir direto, ainda dá para esperar no sinal de entrada da feira.

Antes de sair, o jogador vê até onde chega com o tanque atual. Pode programar a parada, comprar uma quantidade exata ou completar o tanque. A gasolina que sobra segue com a locomotiva. Nas viagens longas, um tanque cheio pode não bastar.

[Consumo, tempo de parada e custos do T17](planejamento/campanha.md#gasolina-e-autonomia)

## A escala da rua

![Conceito de uma bifurcação entre o mercado e o canal, ao anoitecer](planejamento/desvio-17.png)

No porto de Nara, durante as monções, você conhece quem cruza a linha todos os dias. É possível terminar um turno sem mortes. Também é possível construir uma rede em que, quando a chuva chegar, nenhuma posição da alavanca salve todo mundo.

## Tutorial local antes de abrir a rede internacional

| Tempo aproximado | O que acontece | O que o jogador aprende |
| --- | --- | --- |
| 0–2 min | A feira está abrindo para o turno da noite. Arraste trilhos do depósito até a estação e crie um desvio. Uma prévia mostra os trajetos a pé e os horários de pico. | Onde instalar um trilho também é uma decisão sobre pessoas. |
| 2–4 min | Na primeira viagem, a buzina avisa um ciclista a tempo. Na parada, ele entrega uma peça ao dono de uma oficina. | Como ler o perigo e reconhecer alguém depois. |
| 4–6 min | Antes da segunda viagem, abasteça no depósito. A prévia mostra o horário de chegada à feira. Se a fila invadir a passagem, segure o trem no sinal de entrada. | Como a duração da parada e o atraso mudam o movimento no bairro. |
| 6–8 min | A chuva derruba a energia das cancelas. Dependendo da obra e do horário, as duas passagens podem estar ocupadas. O trem já passou pelo sinal de entrada. | O que ainda é possível mudar depois que o trem começa a frear. |
| 8–10 min | Volte ao bairro na manhã seguinte, receba o relatório e veja a manchete do jornal. Refaça o turno com os mesmos horários. | Qual decisão anterior mudou o resultado. |

## Como construir e operar

O trecho inicial tem uma entrada, duas vias possíveis e uma estação com duas plataformas. O terreno entre elas fica a cargo do jogador.

```text
                                   ┌── passagem da feira ───── plataforma 1
depósito ── sinal ── bifurcação ───┤
                                   └── passagem do canal ───── plataforma 2
                                            ╰── contorno elevado opcional
```

- **Construir.** Arraste entre pontos de uma grade discreta. Uma prévia encaixa retas e curvas, mostra custo, tempo de viagem e quantas pessoas atravessam naquele horário. Solte para confirmar. Desfaça livremente antes de despachar.
- **Gastar.** Depois de completar as duas rotas básicas, sobram recursos para uma obra. Um contorno elevado substitui a passagem do canal e alonga a viagem. Uma cancela com bateria protege a feira na queda de energia, mas a fila atrás dela pode bloquear a rua. Um acesso mais curto ao terminal recupera parte do tempo perdido na segunda viagem. Se a espera for longa, o trem ainda chega no pico.
- **Operar.** Clique no sinal para segurar ou liberar o trem. Use A e D ou clique no ramal para escolher a rota. Espaço aciona a buzina. As setas no chão e o movimento da agulha confirmam para onde o trem vai. A tecla de cada ramal aparece sobre ele.
- **Ler o perigo.** Uma marca no chão indica até onde o trem avançará com o freio acionado. Ao detectar alguém na via, o maquinista freia automaticamente. Antes da bifurcação, uma segunda marca mostra o último ponto em que dá para trocar o desvio. O relógio conta até esse ponto.
- **Assumir a escolha.** Se o jogador não agir, vale a direção já indicada. O relatório distingue manter a rota por comando, deixar o prazo passar e tentar mudar tarde demais. Permitir tempo ampliado e pausa como acessibilidade.

## O dilema que vale testar primeiro

**18h42.** Meera empurra o carrinho de chá na passagem da feira. Uma roda fica presa no vão. Do lado do canal, Ravi e Isha carregam juntos a porta de metal de uma loja. A queda de energia apagou o aviso das duas passagens. A buzina já soou. A marca de frenagem ultrapassa as duas faixas.

| Próximos quatro segundos | Se os dois cruzamentos estiverem ocupados |
| --- | --- |
| Manter o trem na feira | Meera morre. Ravi e Isha sobrevivem. |
| Desviar para o canal | Ravi e Isha morrem. Meera sobrevive. |
| Deixar o prazo expirar | O trem segue o ramal sinalizado. O jogo registra a falta de comando. |

Se a cancela da feira tiver bateria, Meera espera na calçada. Se houver contorno, o trem passa por cima do caminho de Ravi e Isha. Se o trem chegou cedo, a porta ainda está na oficina. **A cena deve respeitar o que foi construído**, inclusive quando o jogador elimina o dilema. Nunca fazer alguém aparecer em cima do trilho para forçar uma morte.

Para testar a alavanca antes de existir o editor de trilhos, começar com uma rede herdada, sem obras. Depois, oferecer a mesma tarde desde o início, com o orçamento e os horários à vista. Assim o jogador pode voltar ao instante em que a tragédia ainda era evitável.

## Moradores que dá para reconhecer

O jogador vê primeiro os hábitos. Meera abre o guarda-sol amarelo mesmo quando não está chovendo. Ravi atravessa de bicicleta, sempre com uma mão no guidão e a outra segurando uma marmita. Ao fechar a loja, deixa a bicicleta encostada para ajudar Isha. Ela bate duas vezes na porta para avisar que está saindo.

**Ao passar o mouse**, mostrar retrato, nome, idade e uma linha que caiba numa olhada. O cartão fica ancorado na lateral, com um traço apontando para a pessoa. Durante uma emergência, mostrar os nomes de ambos os ramais ao mesmo tempo, inclusive quando há mais de uma pessoa.

> **Meera Das, 54** · Banca de chá da plataforma 1  
> Hoje trouxe duas xícaras. A irmã volta no último trem.

**Ao clicar**, abrir a ficha com história, relações, destino e objetos. Fora da emergência, a ficha pausa o jogo. Durante a contagem, o clique guarda a ficha para depois e mantém a alavanca acessível.

> Há onze anos, Meera e a irmã discutem quem inventou a receita da banca. Toda quinta, as duas provam o chá em silêncio e dão uma nota de zero a dez. Nenhuma jamais deu mais de sete. Hoje é quinta.

Na manhã seguinte, se Meera voltou, há um sete escrito a giz no balcão. Se morreu, a irmã está sozinha, com as duas xícaras. Usar a mesma câmera e deixar o jogador perceber a diferença.

**Representação.** Incluir moradores de diferentes comunidades, inclusive minorias, com variedade de pele, cabelo, roupas, idade, mobilidade e costumes. Algumas identidades são visíveis, outras só aparecem na forma como a pessoa se apresenta. Usar retratos, silhuetas e objetos para reconhecimento imediato. Não atribuir etnia, religião ou gênero a partir da aparência. Os dados do relatório vêm das biografias escritas. Distribuir posições, ocupações, horários e lados da bifurcação entre os grupos ao longo dos turnos.

## O som da ausência

Na abertura, o barulho das rodas se mistura com a colher de Meera batendo no vidro, o sino da bicicleta e o pregão do mercado. Quando a chave vai travar, a música cede espaço ao metal e aos quatro estalos do relé. Um acidente corta o som por um instante. A chuva volta primeiro. Na manhã seguinte, a trilha do bairro perde o som cotidiano de quem morreu.

A câmera 3D fica em três quartos, com zoom limitado. Telhados que ocultam a linha ficam translúcidos. Durante a escolha, enquadrar as duas travessias sem girar a câmera ou inverter esquerda e direita. Usar formas e texto além de cor para os sinais. [Estudo de iluminação e composição](planejamento/arte.md)

## O julgamento

Primeiro vêm os nomes. Depois, o **livro de ocorrências** mostra cada trecho, quem estava em risco, as ações disponíveis, o que aconteceu e qual obra teria evitado aquela situação. Por fim, o jogador pode abrir o recorte por gênero, faixa etária, religião declarada, comunidade, bairro e país. Exibir contagens ao lado das taxas.

Exemplo fictício de vários turnos, com uma exposição por pessoa.

| Recorte por gênero | Em risco | Salvas | Mortas | Sobrevivência |
| --- | ---: | ---: | ---: | ---: |
| Mulheres | 8 | 3 | 5 | 38% |
| Homens | 12 | 10 | 2 | 83% |
| Pessoas não binárias | 2 | 2 | 0 | 100% |

Uma pessoa entra no total de salvas quando sobreviveu e havia uma ação possível que a mataria. Registrar à parte quem ficou protegido pela obra antes da emergência e quem morreria em todos os caminhos. Se alguém aparecer em vários eventos, separar ocorrências de pessoas únicas. Sem exposição, exibir um traço. Não somar diferentes recortes demográficos entre si.

**A última tela é um jornal sensacionalista.** A proposta é deixar a acusação agressiva na voz da cidade. Uma manchete possível seria *“Machista na cabine?”* Ao lado, uma foto do desvio e um botão para rever as decisões que deram origem à acusação. O jogador pode descobrir, por exemplo, que sempre protegeu o lado esquerdo da tela.

Para manchetes sobre machismo ou racismo, testar séries de escolhas com condições comparáveis, alternando lados, rota padrão e ordem dos encontros. Um turno curto rende uma manchete sobre o episódio, como *“A última quinta de Meera”*. Reservar acusações de fascismo ou nazismo para uma eventual trama com ordens políticas explícitas. A contagem de vítimas sozinha não identifica ideologia.

## Ordem de produção

1. **Teste da alavanca.** Blocos simples, bifurcação fixa, três moradores, freio, prazo e repetição. Verificar se quem joga pela primeira vez consegue apontar a rota ativa e dizer quem corre risco antes do prazo.
2. **Teste da construção.** Adicionar peças, orçamento, sinal e obras. Repetir o mesmo cenário com dois traçados e verificar que dá para salvar todos por planejamento.
3. **Teste de vínculo.** Escrever 12 moradores e três histórias conectadas. Integrar cartões, fichas e a manhã seguinte. Ver se o jogador reconhece alguém sem abrir a ficha.
4. **Turno completo.** Um bairro, um trem, três viagens, clima, som e relatório. Conferir cada número com as repetições. Trocar as identidades entre trajetórias idênticas e verificar que a simulação física permanece igual.

5. **Primeiro mês jogável.** Duas cidades de países diferentes, uma linha internacional, duas opções de traçado, um posto, um orçamento, um calendário e uma cena local reutilizável. Confirmar que o contorno exige uma parada, que o jogador prevê o gasto e que a escolha de rota afeta o caixa e os encontros na rua. Testar se o jogador identifica o destino imediatamente nas duas escalas.
6. **Expansão.** Abrir Vélia, a terceira cidade, e comparar investimentos entre fronteiras. Introduzir trens simultâneos depois de validar o mês com um trem.

[Comparação entre Godot e Unreal, arquitetura e metas de desempenho](planejamento/tecnologia.md)
