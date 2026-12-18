# Railcist Roads • Escolha da engine

**Escolha confirmada — Godot 4.6.1, GDScript, PC Windows, mouse e teclado.** Abaixo ficam a comparação inicial e as metas de engenharia. O [guia de continuidade](../AGENTS.md) registra o que já está implementado.

| Questão | Godot | Unreal |
| --- | --- | --- |
| Como mover a composição? | Um [Path3D com PathFollow3D](https://docs.godotengine.org/en/stable/classes/class_pathfollow3d.html) por trecho permite posicionar objetos por distância. | [Splines em Blueprint](https://dev.epicgames.com/documentation/en-us/unreal-engine/blueprint-spline-components-overview-in-unreal-engine) permitem percorrer uma curva e distribuir peças ao longo dela. |
| Onde está o trabalho de design? | Iterar em scripts curtos, cenas e dados dos personagens. | Iterar em Blueprints e nas ferramentas visuais do editor. É uma boa escolha se a equipe já trabalha assim. |
| Como chegar ao visual? | Cenário modular com luz pré-calculada, piso molhado estilizado e poucas luzes móveis. | A mesma estratégia funciona. Testaria a Unreal se a direção mudasse para câmera próxima, cenas cinematográficas e iluminação mais dinâmica. |

O PC consultado tem uma Radeon RX 5700. A [tabela de requisitos da Epic](https://dev.epicgames.com/documentation/en-us/unreal-engine/hardware-and-software-specifications-for-unreal-engine) lista a série RX 6000 ou superior para os recursos avançados de iluminação indicados ali. A Unreal continua sendo opção. Evitaria depender de ray tracing por hardware para reproduzir a atmosfera. Ver também os [modos de iluminação do Lumen](https://dev.epicgames.com/documentation/en-us/unreal-engine/lumen-technical-details-in-unreal-engine).

## Arquitetura mínima proposta

1. **Rede.** Cada ponta de trilho tem posição e direção. Ao confirmar uma peça, conectar as pontas compatíveis e recalcular caminhos até a estação. A grade ajuda a encaixar peças. O trem percorre curvas contínuas. Bloquear a partida se uma rota selecionável terminar no vazio.
2. **Composição.** Guardar a sequência de trechos percorridos. Cada vagão consulta essa sequência à sua distância atrás da locomotiva. A chave fica travada até o último vagão sair. Isso evita cortar caminho nas curvas e dividir o trem entre ramais.
3. **Travessias.** Cada passagem guarda a distância ao longo da linha e o intervalo em que cada pedestre ocupa a via. A previsão de perigo e o resultado usam a mesma simulação em passos fixos. Testar a interseção ao longo de cada passo, inclusive em baixa taxa de quadros.
4. **Moradores.** Separar dados biográficos de horários, destinos e caminhos. Os moradores com quem se pode interagir têm rotinas próprias. Figurantes distantes seguem percursos simples nas calçadas. Para postes, dormentes e objetos repetidos, testar [MultiMesh por setor](https://docs.godotengine.org/en/stable/tutorials/performance/using_multimesh.html) se a medição justificar.
5. **Registro.** No alerta, guardar estado da rede, tempo, pessoas em risco e comandos possíveis. Repetir os poucos desfechos possíveis a partir desse estado para conferir quem poderia ter sido salvo. Identidade demográfica não participa da movimentação nem da escolha de vítimas.

## Mapa e bairro no mesmo relógio

O mapa regional e o bairro são duas cenas com escalas próprias. Uma única simulação guarda o trem, o destino, a posição na rede, os horários, o caixa e os eventos. Cada losango aponta para uma entrada e uma ou mais saídas de uma cena local. As distâncias operacionais vêm dos dados da linha. A maquete regional pode comprimir quilômetros de ferrovia sem alterar a hora de chegada.

Preparar o bairro enquanto o trem se aproxima. Ao entrar em uma emergência, congelar o relógio de toda a rede, alinhar a câmera com o sentido do trem e aguardar a exibição dos controles. Retomar a simulação uma vez. Ao sair, manter a rota e atualizar as estimativas. A visita de inspeção durante o planejamento não dispara o evento.

## Tanque e abastecimento

Guardar o combustível em mililitros inteiros por locomotiva. Cada trecho tem um consumo total por sentido, calculado pela distância e pela subida. Para debitar o avanço de cada passo, usar a diferença entre o consumo acumulado nas posições anterior e atual. A prévia de rota usa a mesma função. Desligar o motor nas esperas. Manter o tanque ao mudar de cena, fechar o mês ou carregar uma partida.

Só iniciar a bomba com a composição parada no posto. Reservar o valor da compra, contar dois minutos de manobra e transferir 10 L por minuto simulado. Registrar apenas o que entrou no tanque e liberar o restante do valor reservado se o jogador interromper. Salvar o progresso da parada. O rádio e a interface podem acelerar a apresentação sem alterar o calendário.

## Testes do primeiro mês

- Entrar e sair do bairro duas vezes não duplica nem a tarifa nem a ocorrência. A mesma viagem sem abrir a câmera local deve ter o mesmo resultado se os comandos forem iguais.
- Trocar a via conserva o destino contratado. Impedir mudança para um trecho sem conexão com o terminal. Apresentar custo e nova previsão antes do comando.
- Uma obra é paga uma vez. Manutenção é mensal. Debitar a tarifa operacional na partida e a gasolina na bomba. Quando a rota mudar, lançar só a diferença de tarifa. O fechamento não repete cobranças.
- Com 60 L no Posto 17, comprar 30 L custa 120 créditos, demora cinco minutos e deixa 10 L em Linhai pelo vale. Salvar e recarregar a meio da parada deve preservar esses totais. Recusar compras acima da capacidade ou do saldo disponível.
- Distinguir chegar à bomba usando a última gota de ficar sem combustível antes dela. No segundo caso, testar a desaceleração, o socorro com caixa vazio e a retomada da viagem.
- Pular a animação deixa o mesmo prazo de decisão. Selecionar o contorno evita a cena da feira. Repetir o mês preserva o calendário inicial e permite testar outro horário.

## Como validar a escolha

Usar o mesmo trecho de 60 segundos com câmera fixa e zoom, um trem com dois vagões, duas passagens, 12 moradores e até 80 figurantes de fundo. Medir a versão exportada a 1080p no PC alvo. A meta inicial é 60 quadros por segundo, ainda sem medição. Registrar quedas ao abrir fichas, acionar desvios e entrar na chuva. Testar também se o mesmo comando no mesmo instante dá o mesmo resultado a 30 e 60 quadros por segundo.

Se houver lentidão, medir separadamente desenho, sombras e simulação antes de reduzir a multidão. Se o problema for legibilidade, testar câmera, escala e contraste antes de reconsiderar a engine.
