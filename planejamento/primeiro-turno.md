# Um plantão no T17

## A escolha que o tutorial escondeu

No primeiro turno, paguei pela sinalização, usei o guarda em Cedro e mantive o Galpão marcado na segunda viagem. Quando a sirene tocou, o treinamento mandou frear. A via do Cais, a poucos centímetros do botão destacado, tinha acabado de ficar livre. Frear salvou todos, mas custou cinco minutos em relação à troca de via. Foi a diferença entre receber $ 6 e $ 16.

| Parada | Primeiro percurso | Repetição com o novo guia |
| --- | --- | --- |
| Cedro | Guarda no Relógio, 17h25, $ 14 | Mesma decisão, $ 14 |
| Porto Ipê | Freio no Galpão, 18h55, $ 6 | Troca para o Cais, 18h50, $ 16 |
| Nara | Freio na Escola, 20h41, $ 6 | Um minuto de espera pela brigada no Mercado, 20h38, $ 12 |
| Com a diária de $ 9 | **$ 35, uma chegada no prazo** | **$ 51, três chegadas no prazo** |

Ambos os percursos terminaram sem vítimas. A diferença de $ 16 veio de duas escolhas. O jogador ainda pode frear. Se houver uma via livre e a chave estiver funcionando, o guia mostra a tecla, o nome, o horário e o valor daquela opção. O freio continua disponível até o sinal fechar.

As duas passagens foram feitas com eventos de mouse e teclado no Godot, em um contrato novo sem salvamento. O roteiro parte da sugestão de obra e avança algumas animações. As capturas registram o que apareceu na tela. É uma inspeção guiada por quem conhece as regras. O tempo de execução do roteiro não mede a velocidade de compreensão de um jogador novo.

## O que se repete ao longo dos cinco dias

A manivela oferece uma boa resposta imediata. A via muda de cor, a previsão se move e o som confirma o gesto. A parte mais fraca era a espera. A sirene revelava a mesma via livre independentemente de quantas faixas tivessem passado. Avançar imediatamente dava a mesma informação e economizava salário.

A nova versão coloca uma brigada em 7 dos 15 trechos. Ela anuncia uma via e um prazo, retira os moradores quando chega a hora e toca o sino. O jogador pode gastar tempo ali, guardar o agente para uma denúncia posterior ou avançar cedo e assumir o risco. A liberação anunciada precisa acontecer antes de encerrar a aproximação. Uma falha da chave continua restringindo a via.

### Teste de quatro rotinas

O roteiro [rotinas.gd](../tests/rotinas.gd) usa o livro da campanha com sinalização instalada, $ 6 iniciais, três serviços por dia e pagamentos na ordem aluguel, jantar, remédio de Lia e remédio de Ana. Todas as rotinas evitam acidentes. O teste cobre horário e orçamento. Não simula hesitação, leitura de fichas nem habilidade motora.

| Rotina | No prazo | Freadas | Malotes no prazo | Contas em aberto acumuladas | Saldo final |
| --- | ---: | ---: | ---: | ---: | ---: |
| Manter a via inicial, avançar e frear se preciso | 1/15 | 14 | 0/5 | 0 | $ 9 |
| Usar o guarda na primeira viagem e repetir o freio nas demais | 5/15 | 10 | 0/5 | 0 | $ 33 |
| Usar o guarda na primeira, deixar o relógio correr nas três e frear se preciso | 0/15 | 9 | 0/5 | 8 | $ 8 |
| Escolher a via rápida, aproveitar a brigada e trocar para a via livre | 12/15 | 1 | 3/5 | 0 | $ 97 |

A última rotina é uma heurística. Pode valer a pena guardar o agente para o malote. As quatro terminam com 100 de influência porque a campanha recupera pontos por segurança. O atraso afeta o salário e as entregas. A gestão livre usa outra regra.

**Conclusão de equilíbrio.** Com o freio usado cedo e os sinais protegidos, é possível manter a família e ignorar a maior parte das vias. No outro extremo, oito contas ficam abertas se o jogador interpreta o fim da contagem como a hora certa de agir. A primeira versão do tutorial precisava ensinar quanto custa esperar e quando compensa. Reduzir o tempo de resposta agravaria a dificuldade de leitura.

## O que mudou na ambientação

A Rádio Operária acompanha cinco dias de uma guerra fictícia em março de 1997. O Conselho Ferroviário requisita o T17. Os postes das estações e dos bairros têm alto-falantes, sacos de areia e estandartes. No quarto, o boletim oficial divide a cena com o orçamento e as notícias da família.

No último trem viaja um malote. O comprovante registra a entrega no prazo, em atraso ou a retenção por acidente. Em noites sem vítimas, a rádio conta o que ocorreu com os vales de pão, a lista de abrigos, as cartas do front, a chave do armazém ou a ordem de trégua. Em noites com vítimas, os nomes têm prioridade. Esses desfechos são narrativos e aparecem na contagem final. Não há multa extra nem alteração física dos bairros pelos malotes.

A peça original **Linha de Cobre** usa 32 compassos de 6/8. Uma linha de metais e palhetas acompanha a manhã. A percussão e o baixo crescem na viagem e recuam no desvio. Depois de um acidente a chegada fica quase em silêncio. À noite volta a música do rádio do quarto. A pausa permite desligar a trilha sem perder avisos, chuva e motor.

## Próximos testes de design

1. **Fazer a construção importar depois da compra.** No traçado sugerido, os $ 10.000 cobrem $ 5.340 da linha, $ 3.200 de sinalização e até as três passagens de $ 350. Sobram $ 410. A decisão de infraestrutura perde força. Testaria oferecer uma equipe para melhorar uma das três passagens antes do segundo dia. Na volta, a fila e o fluxo de pedestres teriam que mostrar onde o jogador investiu.
2. **Dar continuidade ao malote.** Se os vales chegarem tarde, encontrar a fila na padaria na manhã seguinte. Se chegarem cedo, reconhecer um dos moradores levando pão para casa. O efeito deve ser visível na rua sem exigir leitura do relatório.
3. **Dar uma escolha à família.** Quando o salário estiver garantido, permitir usar tempo de intervalo para telefonar para Ana ou consultar o rádio da próxima região. Testar se a pessoa lembra o conteúdo e muda a estratégia. Preservar a leitura gratuita das fichas e das mensagens essenciais.
4. **Escutar a trilha por 15 viagens.** O arranjo muda com o estado, mas o tema dura 48 segundos. Testar uma segunda melodia nos dias 3 e 4, seguida de uma reprise lenta no último dia. Conferir se o sino continua identificável em caixas pequenas.

Para a próxima sessão humana, observar se a pessoa distingue os dois caixas, descreve o que muda ao apertar Enter, percebe o Cais liberado sem ajuda, consegue reservar o guarda e se lembra de quem dependia do malote. Medir primeiro qual decisão ela tomou e só depois pedir que explique o motivo.
