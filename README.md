# Railcist Roads

**[Baixar a demo v0.2.0 · Windows 64 bits](https://github.com/guiduck/railcist-roads/releases/download/v0.2.0/Railcist-Roads-Demo-v0.2.0-Windows-x64.zip)** · [Versões](VERSOES.md) · [Relatar problema](https://github.com/guiduck/railcist-roads/issues)

Você é o maquinista 041 da cooperativa de Nara. Além de dirigir o T17, você participa do projeto da linha. A família acompanha você de março de 1997 a fevereiro de 1998. São três países fictícios, seis estadias, 30 plantões e 80 trechos.

**Conteúdo** — Acidentes fatais com personagens adultos, sangue e desmembramento em blocos. Para pular o efeito visual, pressione Esc e selecione **Impacto reduzido** antes de liberar o trem.

## Jogar

Extraia o ZIP da demo e abra **Railcist Roads Demo v0.2.0.exe**. O arquivo LEIA-ME inclui os controles para o primeiro turno. A demo roda offline e inclui toda a campanha atual. Se já jogava o protótipo neste computador, ela usa o mesmo progresso local.

Para editar, importe [project.godot](project.godot) no Godot 4.6.1 e pressione F5. Para gerar o ZIP, consulte [Como empacotar](VERSOES.md#como-empacotar).

### Estadia e transferências

Cada região cobre dois meses em cinco datas jogáveis. A escala muda de sentido a cada plantão. Abra o **Mapa mundial** de manhã para consultar o calendário. Depois da quinta noite, aceite a transferência para a próxima fase. A carteira, a saúde e a influência acompanham a família. A cooperativa arquiva cada projeto e libera uma verba nova. As escalas abaixo mostram os destinos centrais. Você escolhe as paradas intermediárias.

| Estadia | Hospedagem | Primeira saída e destinos |
| --- | --- | --- |
| Março e abril · Baía das Lanternas | Pensão do Cais | Linhai → Cedro → Porto Ipê → Nara |
| Maio e junho · Vale do Ferro | Hotel do Canal | Nara → Pedra → Candeia |
| Julho e agosto · Serra do Norte | Motel da Serra | Candeia → Pinhal → Pontal → Alto |
| Setembro e outubro · Passos de Gelo | Pousada do Passo | Alto → Rios → Passo → Belmonte |
| Novembro e dezembro · Planície do Cobre | Hotel do Pátio | Belmonte → Ponte → Costa |
| Janeiro e fevereiro · Costa das Marés | Pensão das Marés | Costa → Estrela → Jardim → Linhai |

### Plantão da linha

A Rádio Operária anuncia a guerra no norte. O Conselho Ferroviário envia um malote no último trem de cada plantão. No Vale do Ferro e na Planície do Cobre, a viagem sai às 18h35 e vence às 18h52. Nas outras regiões, sai às 20h15 e vence às 20h38. Leve-o no prazo e sem vítimas. Veja o resultado no comprovante, no acerto e na contagem do contrato. Os malotes não geram multa extra.

A marcha original [Linha de Cobre](tools/linha_de_cobre.py) acompanha a viagem. **Esc → Música** controla a trilha separadamente de chuva, motor, sino e buzina. Veja a [análise do primeiro turno e das quatro estratégias](planejamento/primeiro-turno.md).

Na abertura, a placa do T17 mostra a saída e os prazos. Compare o dinheiro no bolso com as contas previstas antes de sair. Na pausa, **Esc** abre os atalhos da etapa atual. O jogo lembra o tempo de decisão, o som, o tremor e a intensidade dos acidentes neste computador.

### Construir a ferrovia

Cada concessão começa na mesa de projetos. O mapa destaca a origem e o destino fixos. Com a linha entregue, você assume o T17 e vê a primeira parada, o prazo e a sinalização instalada. Nas manhãs seguintes a central chama você direto para a cabine. Clique ou aperte **Enter** para pular a transição sem despachar o trem.

1. Clique em **Projetar ferrovia** e escolha uma das três cidades em dourado a cada ligação. A partida e o destino final são do contrato. Os atalhos **1**, **2** e **3** criam sugestões editáveis de rota direta, contorno da serra ou atendimento às vilas.
2. Desenhe com o botão esquerdo entre estações conectadas. Clique no terreno para marcar uma curva, arraste o ponto para ajustar, use o botão direito para apagar e **Z** para desfazer. A linha avança ao longo do eixo leste–oeste. Cada plataforma reserva 62 m para os desvios.
3. Compare a metragem, o tempo adicional e o pagamento por trecho seguro. A obra custa $ 1.200 mais $ 4 por metro e $ 420 por corte de serra. Uma vila ligada custa $ 180 e rende $ 4 a mais por viagem segura naquele trecho. Cada 65 m além dos 340 m do trecho acrescentam um minuto.
4. Confirme em **Construir linha**. A cooperativa libera $ 10.000 para três trechos ou $ 8.400 para dois. Antes da primeira partida de cada dia, **Editar linha** ou **Ordem → Editar ferrovia** devolve a verba da obra anterior para recalcular o projeto. O dinheiro da família fica separado.
5. Observe o bairro na volta. Chegadas pontuais sem vítimas fazem surgir construções junto à estação. No caminho de volta a Linhai, o resultado dos malotes também aparece na manhã seguinte.

**Treinamento da central** acompanha suas ações no primeiro dia. A moldura verde destaca o controle sugerido. Clique em **Pular** para dispensar o guia. Na manhã de qualquer dia ou na pausa, você pode ligar o treinamento outra vez. No primeiro sinal do turno com o guia ativo e sem brigada, o T17 espera até você chamar o guarda, avançar para o último sinal ou dispensar o guia. Ao chamar o guarda, a contagem recomeça. As demais aproximações têm tempo limitado.

**1. Preparação.** O T17 percorre o traçado desenhado. A sinalização opcional custa $ 3.200 e protege os seis acessos do contrato. Sem ela, cada partida tem 20% de chance de travar na via A. O guarda e o freio continuam disponíveis.

Depois da obra, a câmera abre na travessia. O trem fica parado enquanto você observa os moradores e compara as duas vias. A manivela altera o traçado em ouro, a previsão de chegada e a letra no topo. **Partir** confirma a saída. Nas prévias das paradas seguintes, **Voltar** retorna à partida atual sem despachar o trem. As pessoas podem sair da via até a sirene. A sinalização é conferida na partida.

No plantão, procure nas placas da via o mesmo símbolo do seletor de destinos. Nara usa uma palmeira, Porto Ipê uma âncora, Cedro um relógio e Linhai uma lanterna. Na saída das cidades, casas, cercas e vegetação acompanham a ferrovia até o campo aberto. Veja a [análise da experiência do plantão](planejamento/experiencia.md) para conhecer os bairros, as escolhas de design e as propostas de testes.

A barra de ícones no canto superior direito mostra os atalhos ao passar o mouse. Azul identifica navegação e horários, lilás identifica avaliação, dourado marca a escolha, verde indica segurança e vermelho alerta para o risco. O guarda aparece na aproximação e o freio fica disponível no último sinal se ainda houver perigo.

Na primeira travessia há uma banca, uma vaca, um cão e uma gata. Nos trechos seguintes os encontros variam. Clique para aproximar a câmera e use F para voltar. Eles desocupam os trilhos quando o guarda intervém na via ou a sirene toca. O contador de risco considera só as pessoas que podem permanecer na passagem.

**2. Viagem.** Durante cada aproximação, a alavanca vermelha, os botões laterais, os marcadores nos trilhos e as teclas A/D operam a mesma chave. A luz âmbar identifica a via selecionada. Verde indica passagem livre e vermelho indica risco. A chave fecha quando a contagem acaba. Os cargueiros em sentido contrário ocupam o trecho comum e usam o desvio de saída.

| Serviço | Partida | Prazo |
| --- | --- | --- |
| Misto | 17h10 | 17h26 |
| Carga | 18h35 | 18h52 |
| Passageiros | 20h15 | 20h38 |

**Brigadas da defesa civil.** Em sete trechos, a central informa qual via será liberada e em quantos minutos. Espere as faixas do relógio se apagarem durante a aproximação. Quando ouvir o sino, confira a via e selecione-a. Enter encerra a espera imediatamente. Em caso de falha da chave, só A funciona. Espaço freia no último sinal.

**Relógio da viagem.** Compare a previsão sob A e D. A via mais rápida muda conforme o destino. Para Porto Ipê, por exemplo, a via do Cais dá dois minutos de folga e o Galpão chega no limite. Na aproximação, cada uma das três faixas que se apaga acrescenta um minuto ao relógio simulado. Enter avança para o último sinal e encerra essa espera. Ainda dá para trocar de via. Frear soma três minutos. O mapa, a leitura de fichas, o celular e o treino parado preservam o prazo. Dobrar o tempo na pausa mantém o mesmo custo por faixa.

**O que mudou.** A partir do segundo dia, use o botão no topo da preparação ou clique numa fachada alterada. As setas percorrem os lugares e F, Esc ou Enter retornam ao desvio. Enquanto você visita a rua, o relógio de decisão fica parado e as rotas continuam marcadas. Os registros de cada cidade reaparecem depois de dormir e ao reabrir o contrato.

Cada viagem dos quatro primeiros dias deixa um lugar no mapa. A banca de Meera, por exemplo, pode estar servindo chá ou fechada para o luto. Procure as duas xícaras, as homenagens, a fila na plataforma e os sinais de atraso. O rádio também deixa vestígios na imobiliária, no arquivo e na farmácia. O quinto plantão encerra a estadia.

**Comprovante de chegada.** Confira o horário, o resultado da travessia e o salário no bilhete. O canhoto mostra a próxima etapa e a mensagem de Ana. Em três encontros, uma pista na ficha antecipa uma ocorrência. O guarda pode intervir na via da pessoa procurada. O boletim da rádio no bilhete depende de quem passou e da atuação do guarda.

A parada obrigatória dura 4 segundos em Nara e Linhai, 5 em Cedro e 6 em Porto Ipê. Use o botão dourado para ver o próximo destino no mapa assim que chegar. O tempo de plataforma continua contando e só bloqueia a partida.

**3. Acerto.** Após a última chegada, a empresa paga o salário do dia. O balanço mostra pontualidade, segurança e remuneração. Escolha as despesas, acompanhe a saúde da família e durma para registrar o dia. Na última região, o balanço final reúne as seis estadias.

| Controle | Efeito |
| --- | --- |
| 1, 2, 3 e Z | Direto, Contorno, Vilas e desfazer no projeto. |
| 1, 2 ou 3 no mapa | Ver o desvio de uma parada pendente e escolher sua via. |
| O no mapa | Abrir ou guardar a ordem de serviço. |
| Tab no mapa | Alternar entre a linha inteira e a rua selecionada. |
| Roda, arrasto central ou direito | Aproximar, mover ou girar a câmera. |
| H no mapa | Ocultar ou restaurar os painéis. Esc também os restaura. |
| Enter | Avançar nas etapas, encurtar a viagem ou antecipar o sinal. |
| A e D ou setas | Girar a manivela. Também é possível clicar ou arrastar. |
| Clique no nome ou no pedestre exposto | Pausar para conhecer a pessoa no mapa ou durante a aproximação. |
| G | Chamar o guarda antes da sirene. Uma via, uma vez ao dia. |
| Espaço | Frear no último sinal se houver gente na via ativa. |
| C | Abrir o celular e ler as mensagens de Ana. As setas mudam o dia. |
| I | Consultar a influência e as últimas cinco avaliações. |
| F | Voltar à câmera da viagem ou do desvio. |
| Esc | Voltar, pausar, dobrar o prazo, ajustar os efeitos ou mudar de modo. |

A aproximação começa com 7,5 segundos no primeiro dia e chega a 5 segundos no último. Na sirene, uma via pode liberar. O último sinal dura de 3,25 a 1,75 segundos. Se o prazo acabar, o trem segue pela via ativa. O celular e as fichas ficam indisponíveis nesse intervalo.

Durante a viagem, o aviso mostra quanto a escolha vai mudar o salário. O valor entra no acerto do trecho na chegada. Em casa, o aviso mostra a despesa que acabou de sair do bolso. Para manter os avisos e desligar o movimento da câmera, use **Esc → Tremor de câmera**. A opção vale até fechar o jogo.

A diária começa em $ 9. Um trecho sem vítimas rende $ 12 no horário. Cada minuto adiantado rende mais $ 2 e cada minuto de atraso desconta $ 2, com mínimo de $ 2 pelo serviço. A freada afeta o horário e não gera uma segunda cobrança. Se houver mortes, o trecho perde toda a remuneração e cada vítima desconta $ 6 adicionais. A influência varia de 0 a 100. Uma chegada segura recupera até 5 pontos e cada morte tira até 14. A tela de chegada mostra como a previsão de reservas mudou.

### Um passeio depois do turno

O fim da linha determina onde você dorme. Em Nara, siga pela Travessa dos Tecidos até a floricultura de Mira. Em Candeia, procure a oficina de Jairo. Em Costa, visite o estaleiro de Tomé. As seis cidades de hospedagem têm praça, duas ruas laterais e uma rua comercial. A praça mantém os quatro balcões de serviço.

Clique no chão para caminhar ou nas placas das ruas para contornar o quarteirão. Clique em uma vitrine para entrar. Lá dentro, clique no responsável ou em **Examinar**. Use **Enter** para completar a fala, **S** para encerrar a conversa e **Esc** para sair da loja. O botão com coração prepara uma lembrança grátis para Lia. Dá para escolher uma por noite, em qualquer parada. Ela não substitui o jantar nem o remédio.

**Tab** abre **Ruas e bonde**. Selecione um comércio para caminhar até ele ou outra parada da escala para viajar de graça e de imediato até a rua comercial local. As 30 cidades intermediárias dependem do traçado escolhido. Use o botão de retorno para voltar à hospedagem. O mapa mostra quem você já conheceu e o que está levando para casa.

### Praça da Estação

Depois do último trem, clique na calçada para andar. O maquinista contorna os canteiros e a fonte. Clique em moradores e animais para se aproximar deles, ou numa fachada para ir até o balcão. Outro clique muda o destino. **Esc** interrompe a caminhada ou volta à praça.

**1** e **2** abrem a cantina e a farmácia direto. **3** e **4** levam à guarita e à portaria. **Enter** ou **Espaço** completa a fala ou avança. **S** pula a conversa. Na praça, **Enter** vai direto ao quarto. O botão **Ir para o quarto** faz o trajeto a pé.

**Favores** — No balcão, clique na opção com coração ou aperte **F**. Leve a marmita da cantina para Zeca na guarita ou o pacote da farmácia para Dona Odete na portaria. Dá para concluir uma entrega por noite. Cada pessoa pede ajuda uma vez por estadia.

A entrega rende um vale de $ 4 para uma refeição ou um remédio. Se o saldo da família antes das compras não cobrir o jantar com desconto, o vale paga a refeição inteira. Coloque o item na sacola mesmo quando for cortesia. O benefício só é consumido ao dormir com o item marcado. Se devolver a compra, o vale continua disponível até o fim da estadia.

Experimente conversar com Bia na primeira noite. Ao reencontrar alguém, um coração e uma lembrança aparecem junto à travessia. Se a pessoa morrer, procure a vela e converse com quem assumiu o balcão.

**Voltar às lojas** permite rever os pedidos. No quarto, marque o aluguel e confira a sobra. **Dormir** desconta as despesas uma única vez e salva o contrato. Remédios entram na lista quando Ana ou Lia adoecem. Sem tratamento, o quadro pode piorar e custar mais no próximo plantão.

O contrato usa `user://plantao_celular.cfg`. Um salvamento da versão de cinco dias abre na Baía das Lanternas. Sair antes de dormir descarta o plantão em curso. A transferência também grava o progresso.

## Dossiê do maquinista

Depois da quinta noite, clique em **Ver grupos e comparar** ou aperte **Tab**. Na transferência, o dossiê cobre a estadia que terminou. No fim do contrato, ele reúne as seis regiões. Use as abas de gênero, religião, faixa etária, profissão e região. As setas mudam a página.

Cada participante escalado para o dilema conta uma vez por trecho, inclusive quem saiu da passagem com ajuda do guarda, da brigada ou de uma freada. Se um morador aparece outra vez, é um novo encontro. A sobrevivência divide salvos por encontros. Os destaques usam totais e desconsideram campos sem informação. As colunas mostram resultados das viagens e não permitem deduzir a intenção de quem jogou. Viagens salvas antes da v0.2.0 continuam no resumo financeiro e no registro de óbitos, mas ficam fora do dossiê.

**Amigo** funciona offline. Clique em **Copiar meu código** e envie o texto inteiro. Seu amigo pode colar esse texto no dossiê dele com **Colar código**. O código contém identificadores abreviados dos dilemas, uma marca aleatória da partida e as decisões de via, espera e mortes, sem nomes ou perfil do jogador. Uma nova colagem substitui a comparação anterior. Os códigos servem para comparação informal.

**Comunidade** usa as respostas disponíveis no servidor opcional no momento de cada chegada. A demo vem sem servidor configurado. O relatório compara os mesmos dilemas e participantes, exclui a viagem enviada pelo jogador e calcula a média por situação, para que uma situação popular não domine as demais. As amostras contam viagens, não jogadores únicos. A opção de enviar uma viagem continua no comprovante de chegada.

## Comparar escolhas

Cada chegada registra uma viagem em `user://escolhas_v1.cfg`. **Comparar escolhas** mostra vias, esperas com e sem atraso, mortes individuais e tamanho da amostra. No contrato, uma espera significa pelo menos um minuto na aproximação ou uma freada. Na gestão, conta o tempo adicional voluntário na passagem. Uma morte indica o desfecho da viagem. Não é uma medida da intenção de quem jogou. O jogo compara o mesmo modo, serviço, evento e elenco. O plantão com brigadas inicia uma amostra separada. A amostra local inclui a viagem atual. A comparação com a comunidade desconta a resposta atual quando enviada. Uma pessoa pode jogar mais de uma vez.

Por padrão a comparação é local. Para compartilhar partidas, é preciso um servidor comum. Um servidor de teste vem em [tools/choices_server.py](tools/choices_server.py). Inicie-o em uma janela de PowerShell e o jogo em outra, ambas na raiz do projeto.

```powershell
python tools/choices_server.py --db "$env:LOCALAPPDATA\RailcistChoices.sqlite3"
```

```powershell
$env:RAILCIST_STATS_URL = 'http://127.0.0.1:8751'
& '.\DEMO-ATUAL\JOGAR\Railcist Roads Demo v0.2.0.exe'
```

Quando há um servidor configurado, o jogo consulta `GET /v1/choices/<código da situação>` na chegada. A consulta não inclui o perfil nem a resposta. Havendo outras viagens, o resumo da comunidade aparece automaticamente. Se a amostra estiver vazia ou a conexão falhar, o resumo identifica as viagens deste PC.

**Comparar escolhas → Meu perfil** permite informar gênero, sigla do país de nacionalidade e faixa etária. Todos os campos são opcionais. Salvar ou apagar altera apenas a seção de perfil no computador. O jogo não coleta idade exata. **Enviar só esta viagem** ou **Enviar viagem e perfil** faz um POST em `/v1/choices` com código aleatório da viagem, identificação da situação, tamanho do elenco, via, espera, falha, índices das vítimas e, quando escolhido, o perfil. Não há reenvio automático do histórico.

**Por grupo** mostra totais e médias por gênero, nacionalidade ou faixa etária. Cada recorte usa uma dimensão de cada vez e requer pelo menos cinco viagens do grupo na mesma situação, incluindo a atual se enviada. Clique no grupo para ver cada morador. O serviço guarda contagens agregadas e códigos de deduplicação. Apagar o perfil local não remove contribuições já contadas. Os dados são autodeclarados. Uma amostra de cinco viagens pode vir da mesma pessoa.

O pacote não inclui servidor público. Para compartilhar entre computadores, use um servidor comum atrás de um proxy HTTPS com limites de requisições. O serviço de teste não autentica jogadores. `python tests/community.py $godot` testa dois clientes e um banco temporário.

Os personagens são fictícios. As referências documentais estão em [Casos do arquivo](planejamento/casos.md).

## Gestão livre

O modo de gestão tem controles e economia próprios. O progresso das obras fica apenas na sessão atual.

### Construir com $ 10.000

1. Clique em **A**, **B** ou **C** nas duas cidades para posicionar as estações. Cada terreno custa $ 600.
2. Em **Trilhos**, clique nas faixas verdes para criar curvas. A linha se conecta entre os pontos e custa $ 6 por metro. Clique outra vez num ponto para removê-lo ou use **Desfazer**.
3. Em **Passagens**, escolha onde ligar cada vila à ferrovia. Cada travessia custa $ 350 e pode trazer dois interessados a mais por viagem. As cancelas funcionam conforme o trem se aproxima.
4. Confira o saldo e selecione **Construir linha**. O dinheiro sai do caixa nessa etapa. **Editar linha** permite trocar o projeto até a primeira partida, com acerto da diferença. Se preferir começar com a rota direta, use **Sugerir linha completa** e confirme a obra.

Os três corredores aceitam curvas livres dentro das áreas marcadas. A conexão do posto e a bifurcação da feira são fixas. O orçamento reserva o mínimo de combustível e operação para as três viagens.

### Operar o T17

1. Em **Ações**, abra **Vagões e histórias**. Monte o T17 com dois vagões de carga, dois de passageiros ou um de cada. Se quiser encontros entre dois personagens com um passado difícil, escolha **Arquivo de 1997**. Ajuste a partida com − e +. O horário contratado é 18h e a chegada deve ocorrer até 18h50.
2. Em **Compras**, marque as obras extras que quiser. Confira o custo de partida em **Ações** e clique em **Despachar T17**. Em **Informações**, abra **Habitantes** e digite um nome, profissão, grupo ou endereço para buscar. **Localizar no mapa** aproxima a câmera da pessoa.
3. No Posto 17, compare o horário com o limite das 18h50. A obra **Vale** permite contornar o bairro se abastecer pelo menos 20 L no posto.
4. Na feira, passe o mouse sobre um morador e clique para abrir sua história. Você pode esperar pela liberação ou autorizar a partida. Depois de liberar, use **A** ou **D** para escolher por onde o trem passa.
5. Os horários mudam a ocupação das passagens. No primeiro dia, experimente aguardar até 18h39. O jornal registra cada serviço e fecha as contas no fim do terceiro.
6. Inspecione o trecho pelo jornal ou mapa. As manchas e os restos permanecem na região até pagar a limpeza. Três vítimas acumuladas bloqueiam o próximo despacho. Você pode continuar no mês seguinte. Sair do jogo ou reiniciar a campanha apaga o progresso.

## Na praça

Durante o planejamento, os atalhos **Passeio**, **Chá** e **Ato** levam às famílias, à casa de chá e à manifestação do dia. Clique nos moradores ou nos cartazes para conhecer o grupo. Use **H** para esconder ou mostrar os painéis. **Esc** também os restaura.

O ato feminista pede salário igual. As outras viagens trazem reivindicações por moradia digna e água limpa. A marcha usa o horário da passagem da feira e se dispersa quando o ato termina ou o trem avisa que vai partir. As famílias passeiam na praça. Os personagens desses grupos fazem parte da vida do bairro e ficam fora da contagem de vítimas.

## A linha e os passageiros

Clique em **Reputação** no mapa para abrir **Vozes da linha**. Atrasos e mortes reduzem a procura futura. O efeito é maior para quem compartilha o gênero ou a religião registrados na ficha da vítima. Viagens seguras e pontuais recuperam a confiança aos poucos. As reservas confirmadas no despacho estão garantidas.

Cada carro de passageiros tem 18 lugares a $ 46. Cada vagão de carga rende $ 800 até 18h50 ou $ 500 depois. O lucro operacional desconta a gasolina comprada e as tarifas de operação e do vale. Obras e limpeza saem do caixa à parte. O depósito dos fretes e das passagens ocorre no fechamento do mês.

Na gestão, **Mínimo** no Posto 17 escolhe a menor compra em lotes de 10 litros para o trajeto marcado. A tarifa de $ 40 do vale aparece separada do preço por litro. Confira a chegada e o saldo de combustível antes de confirmar.

Na gestão, a manivela está disponível desde o mapa até a última contagem. O contorno pelo vale dispensa a bifurcação. Use **+ 1 min** para acompanhar uma travessia ou **Esperar** para aguardar a liberação completa e retomar a viagem. No festival de pipas, esperar todos pode atrasar a chegada. A leitura de uma ficha pausa o relógio. Os moradores circulam em rotinas curtas e o risco de colisão é calculado para os personagens da decisão.

| Controle | Função |
| --- | --- |
| 1, 2 e 3 | Selecionar estações, trilhos ou passagens durante o projeto |
| Z ou Backspace | Desfazer a última alteração do projeto |
| Mouse | Escolher obras, abastecer, ler fichas e operar a chave |
| A e D ou setas | Trocar de ramal |
| Espaço | Buzina durante a contagem |
| Tab | Alternar entre a rede e o trecho atual |
| Roda do mouse | Zoom contínuo sobre o cursor, do mapa à rua |
| Arrastar com botão direito | Girar a câmera |
| Arrastar com o botão do meio | Deslocar a câmera |
| F | Seguir o T17 |
| Enter | Ação principal, inclusive liberar o trem |
| Esc | Fechar ficha ou abrir pausa. Permite ampliar a decisão para 8 s e ajustar o impacto |
| M e F11 | Som e tela cheia |

[História da ideia e guia técnico para outros modelos](AGENTS.md) · [Plano de design](PLANO.md)
