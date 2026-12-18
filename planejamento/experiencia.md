# Railcist Roads • Leitura da viagem

## Identidade da cooperativa de Nara

O ciclo começa no quarto. O maquinista vê o que falta em casa, compara as vias, decide quanto esperar e leva o resultado do trabalho de volta à mesa. O prazo muda o valor do serviço. A noite transforma a diferença em uma escolha de contas. No dia seguinte o bairro e a família registram o que aconteceu.

| Ponto de atenção | Decisão de projeto | Como observar |
| --- | --- | --- |
| Início | Reservar a esquerda para a família e a direita para o quarto e a linha. A saída e os três limites usam as estações do dia real. | Conferir a inversão do itinerário depois de dormir. |
| Identificação | A locomotiva vinho usa a placa T17. C12, C14 e C16 têm pintura azul e matrículas próprias. As flâmulas repetem os símbolos das cidades. | Comparar a composição que parte com o cargueiro no sentido contrário. |
| Escolha | O círculo cheio marca a via selecionada na rua e na manivela. Uma seta aponta para o horário correspondente. O cartão da via ativa ganha uma borda. | Alternar A e D, conferir horário, risco e valor, inclusive sem depender das cores. |
| Tempo | O mostrador circular mede segundos reais. As faixas da chegada e o total de espera registram minutos da simulação. | Abrir uma ficha e dobrar o tempo na pausa. Nenhuma das ações deve consumir um minuto simulado. |
| Acerto | Mostrar o total marcado e a sobra antes de dormir. A família pode receber uma seleção parcial ou todas as contas. | Marcar todas, retirar uma e comparar o dinheiro antes e depois do sono. |
| Gestão livre | Separar custo por litro, tarifa e previsão. A confirmação informa o bloqueio quando falta combustível ou reserva. | No vale, alternar entre mínimo e tanque cheio e conferir tempo e lucro. |

### Cores e materiais

O âmbar marca o comando principal e a via escolhida. A cor menta indica proteção ou cobertura, o coral indica risco ou perda e o azul identifica navegação. Letras, ícones e valores reforçam esses estados. A chapa escura usa cantos de latão. O papel fica reservado à ordem e ao comprovante. Na rua, a gradação quente diminui ao longo dos três serviços. O tratamento é aplicado ao mundo antes de desenhar a interface.

A revisão combina testes automatizados e inspeção de capturas do Godot. A legibilidade em uma primeira partida ainda precisa de observação com jogadores.

## O que o jogador precisa perceber

A preparação deve permitir comparar o caminho e as pessoas antes da partida. A aproximação exige uma escolha rápida. Na plataforma, o jogador deve conseguir explicar por que ganhou ou perdeu dinheiro e para onde vai agora.

| Momento | Problema observado nas capturas | Mudança no plantão |
| --- | --- | --- |
| Identificar a cidade | A mesma sequência de vitrines, lanternas e plataformas se repetia nas quatro paradas. | A silhueta da cobertura, o comércio e as roupas dos pedestres mudam juntos. |
| Escolher a via | Era preciso mover a chave para descobrir a previsão de cada lado. | Os dois horários ficam visíveis sob A e D. O lado mais rápido varia com a cidade. |
| Aproximar o T17 | A contagem até o sinal parecia independente do prazo de entrega. | Três segmentos esvaziam durante a aproximação. Chegada, prazo e remuneração ficam lado a lado. |
| Frear | Um valor fixo ocultava a diferença entre entrar cedo e tarde na estação. | Antes de frear, o controle mostra o horário e o valor após a parada. |
| Entender o fim do trecho | O próximo destino, a comparação e o SMS disputavam a atenção com o resultado. | O bilhete traz a chegada e os efeitos da escolha. A ação dourada no canhoto leva à próxima etapa. |
| Entender um limite | O histórico podia indicar perda de 14 pontos com a influência já em zero. | O bilhete informa a variação efetiva. No piso explica que a influência já estava zerada. Uma única viagem local não aparece como consenso. |

## Leitura da cidade sem consultar as placas

| Bairro | Silhueta e rua | Pessoas que ajudam a contar a história |
| --- | --- | --- |
| Palmeiras, Nara | Arcos, paredes pigmentadas, toldos de tecido e mesas de café | Feirantes, floristas, turistas e entregadores |
| Barcas, Porto Ipê | Empenas azuis, boias, entrepostos e cargas amarradas | Marinheiros, pescadores, trabalhadores do cais e fotógrafos |
| Fundição, Cedro | Tijolo, telhado serrilhado, tubulação e chaminés | Mecânicos, metalúrgicos, pessoal da ferrovia e músicos |
| Lanternas, Linhai | Galerias de alturas diferentes, telhas em camadas e jardins iluminados | Estudantes, livreiros, artistas e cozinheiros |

Os modelos usam roupas e acessórios para sugerir ofícios e estilos individuais. O figurino não revela se a pessoa tem antecedentes ou planos criminosos. O roteiro dá pistas nas fichas e confirma o que ocorreu pelo rádio.

## Quando a linha volta ao bairro

A partir do segundo dia, o jogador pode ler a rua pela janela do T17 ou abrir **O que mudou** durante a preparação. A câmera segue dentro do mesmo mundo. A visita começa na alteração mais recente da cidade selecionada quando ela já recebeu uma viagem. As setas percorrem todos os locais. A data no alto identifica o serviço que causou a mudança.

| Escolha ou resultado | O que procurar |
| --- | --- |
| Meera atravessou a salvo | As duas xícaras soltando vapor diante da banca aberta |
| Meera morreu | Porta baixada, xícaras no passeio e uma vela por vítima |
| Trem atrasado sem vítimas | Encomendas ou malas aguardando a próxima conexão |
| Guarda enviado à via de Bento | Livros do arquivo disponíveis para consulta em Linhai |
| Bento chegou ao arquivo sem intervenção | Alvenaria queimada, fita de isolamento e pastas entre os escombros |
| Carga recuperada em Cedro | Farmácia com atendimento e prateleiras abastecidas |

A duração das decisões foi ampliada em 25%. No primeiro dia, o jogador tem 7,5 segundos na aproximação e 3,25 segundos no último sinal. A duração de cada faixa acompanha o tempo disponível. As três juntas ainda representam três minutos simulados.

## Verificação e limites

A revisão usou capturas do Godot e testes programados. Ainda falta observar pessoas jogando pela primeira vez. A simulação usa minutos de jogo por faixa da aproximação. A curva desenhada pelo jogador não altera a margem contratual de cada via. As notícias são três situações escritas à mão com três desfechos cada. A história registra a notícia, sem uma simulação policial contínua.

| Cenário de teste | Resultado esperado |
| --- | --- |
| Porto Ipê pelo Cais, sem espera e sem vítimas | Dois minutos de folga e $ 16 pelo trecho. |
| Porto Ipê pelo Galpão, após duas faixas e sem vítimas | Dois minutos de atraso e $ 8 pelo trecho. |
| Mesmo caso com freada | Mais três minutos, cinco de atraso no total e $ 2 pelo trecho. |
| Olga Sá na passagem, salário inicial de $ 9 e influência em zero | Uma morte, multa de $ 6, salário de $ 3 e influência sem mudança. |
| Guarda na via da denúncia | O boletim identifica a intervenção. A remuneração segue a regra normal do trecho. |

## Próxima sessão com jogadores

1. Mostrar cada bairro por cinco segundos, cobrindo os nomes das estações. Pedir que a pessoa identifique a cidade e diga o detalhe que usou. Registrar quais pares ela confunde.
2. Em Porto Ipê, pedir uma previsão de qual via chega primeiro. Deixar o jogador esperar uma faixa, abrir uma ficha e explicar o que mudou.
3. Na chegada, pedir o valor recebido, o motivo, a influência e o próximo destino. Observar se a pessoa procura uma dessas respostas no painel errado.
4. Comparar um plantão com e sem tutorial. Registrar se a pessoa entende que Enter encerra a espera e que a manivela continua disponível até o fim do último sinal.

## Próximos experimentos, em ordem sugerida

1. **Passageiros recorrentes.** Escolher dois passageiros por dia e mostrá-los embarcando e descendo. Se o trem atrasar, um pode perder a última barca e reaparecer no saguão do hotel. Usar a previsão e os modelos já existentes.
2. **Rotinas após o retorno.** Acompanhar a recuperação dos imóveis por alguns dias. Se o arquivo queimou, os funcionários poderiam seguir a pé até um endereço provisório e voltar após os reparos.
3. **Contratos com janelas diferentes.** Uma entrega de remédios tem urgência. Um serviço escolar valoriza regularidade e travessias seguras. Apresentar a condição no mesmo lugar da previsão de pagamento.
4. **Encontros com cargueiros.** Sinalizar na própria via quando um trem contrário reservar o trecho. Só aplicar um custo de espera quando o bloqueio puder ser previsto na preparação. Conferir se o atraso atribuído ao jogador é evitável.
