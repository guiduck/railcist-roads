# Railcist Roads • Direção de arte

![Estudo de luz e escala da estação](desvio-17.png)

Estudo de atmosfera gerado com a ferramenta integrada de geração de imagens. A cena serve de referência para luz, composição e escala. Na versão jogável, as faixas de pedestres precisam cruzar os dois trilhos de cada ramal de ponta a ponta. As cancelas ficam nas duas calçadas. O jogador deve conseguir traçar o caminho das rodas com o olhar.

## O que preservar na passagem para 3D

- A locomotiva tem o peso de um brinquedo de metal. O trem puxa os vagões com uma pequena folga entre engates. O farol varre a fachada antes da curva.
- A chuva aparece nos toldos, nas poças e sob as luzes. Evitar cobrir a câmera de gotas. Reservar o vermelho mais luminoso para a sinalização.
- Formas em blocos, superfícies foscas e quinas bem marcadas. Usar detalhe miúdo nos limites do mapa e poucas formas grandes na área de decisão.
- A cidade começa a noite cheia de pequenas rotinas. Quando alguém falta, deixar um lugar vazio no mesmo enquadramento. Evitar efeitos de sangue ou pontuação no impacto.

## Posto 17 · O escuro como parte da composição

![A locomotiva parada à beira do canal, sob a chuva](posto-17.png)

Estudo do abastecimento à noite, gerado com a ferramenta integrada de geração de imagens usando a bifurcação original como referência. Aplicar esta direção ao conjunto do jogo, inclusive às telas de gestão.

- **Onde o olhar descansa.** Luz de mel no balcão e nas janelas dos vagões. Cada lugar habitado tem uma pequena rotina visível. Aqui, o atendente enxuga o mesmo pedaço do balcão toda vez que o trem para.
- **Onde o olhar procura.** Deixar grandes áreas em azul-petróleo profundo. Os reflexos no canal terminam antes da névoa. O jogador consegue seguir os trilhos até o sinal, mas não vê o que existe depois dele.
- **Onde o olhar decide.** Uma luminária recorta a bomba, a mangueira e a capa amarela. Um único ponto rubi marca o sinal fechado. O painel de abastecimento ocupa a área escura do canal, com fundo de esmalte, números marfim e um ponteiro de latão. Garantir leitura também com brilho baixo e sem depender da cor.
- **O que muda no retorno.** O motor desliga e a chuva no telhado fica mais próxima. O rádio toca baixo. Se houve um acidente, a programação é interrompida pela leitura dos nomes. A bomba continua contando os litros, no mesmo ritmo. Manter a câmera parada durante a notícia.

## Mapa regional

![Mapa com o T17 em trânsito entre Nara e Linhai](mapa-regional.png)

Estudo gerado com a ferramenta integrada de geração de imagens a partir da cena local. Manter a mesma locomotiva, os reflexos quentes e as sombras azuladas. A câmera do jogo pode subir ainda mais até a vista de planta. Fazer os nomes e as setas em uma camada de interface para manter o tamanho das letras durante o zoom.

A composição mostra um instante depois da escolha. Na aproximação, o losango fica à frente do trem. Depois que o último vagão passa, apagar o brilho do losango e indicar que a chave está bloqueada para aquela viagem.

## Estudos de fundo descartados

As duas edições foram geradas com a ferramenta integrada de geração de imagens. O criador pediu modelos 3D e um mundo simulado. Estes estudos ficam arquivados em planejamento. A versão jogável constrói todos os cenários com geometria no Godot.

### Mapa sem interface

[Abrir o estudo do mapa](map.png)

```text
Use case: game environment plate, landscape widescreen 16:9, full bleed. Edit this original miniature voxel railway map image for use as the background of an actual interactive game. Preserve the camera, positions of the three cities, all the light and architecture, river, land shapes, palette and detailed tactile voxel style as closely as possible. Remove ALL overlay elements: lettering, black panels, station nameplates, gold lines, icons, arrows, destination pin, HUD, every single letter and digit. Reconstruct the land, buildings and water naturally behind them. Remove the little train too. Keep both railway lines that connect the northern snowy town to the other two stations intact. Across the bottom half of the image between the left (southwest tropical port) and right (eastern lantern city) stations, remove the lower cross-country railway line and the small spur line completely, leaving space for the player to build their own railroad between the two stations over mostly grass and rivers. Keep the two lower stations with their illuminated buildings in exactly the same places. Tiny clusters of lit-up market stalls in the grass halfway between the lower stations. No train anywhere. No text, UI or gold highlights whatsoever. The result is a clean beautiful playable map at dusk.
```

### Praça sem trilhos

[Abrir o estudo da praça](plaza.png)

```text
Use case: background art for a 3D game, widescreen 16:9 full bleed. Edit this railway junction still into a clean empty background plate for real 3D gameplay. Preserve THIS exact original orthographic camera angle, voxel style and scale, moody lighting, footpaths along the edges, rain, warm glowing windows, market stalls, dense urban buildings on both sides and the crowds at the left and right margins. We will place the moving locomotive, the people in danger and ALL railroad infrastructure in the engine later.
Remove completely the entire locomotive and all the carriages, ALL railway tracks, sleepers, crossing stripes, signals, barriers, and lever. Remove the little central isolated signal cabin too. Clear ALL figures, people and objects out of the center. It should now be an open broad dark rain-soaked urban plaza with generous negative space. Leave a continuous empty stretch from the entire lower left corner of the image, through the middle, then keep open from here to the top center and into the upper right, now covered in wet deep blue-black asphalt instead of the tracks. Fine voxel textures of subtly varying dark wet cobblestones and glossy puddles with restrained amber, ruby and cool blue reflections on the empty ground. No new structures in this space. Keep lots of life, tiny market stalls, pedestrians with umbrellas, and buildings framing the shot at the far LEFT and far RIGHT edges and the BOTTOM RIGHT corner. Empty dark center is essential. No watermarks, no text, no interface, no border, no rails anywhere, no vehicles in the middle.
```

## Prompt final do Posto 17

```text
Use case: stylized-concept
Asset type: landscape 16:9 atmospheric in-game art direction still, no UI, for an original 3D railway strategy game.
Image 1 is the approved style reference for the city and train. Preserve its meticulous small-scale voxel construction, sense of size, orthographic isometric camera, oxblood red locomotive and teal passenger coaches. Create a new location on this very same line, after nightfall. The little refueling stop by a dark river in steady monsoon rain, on the outskirts of a fictional South Asian city. A quiet, very intimate oasis, at once inviting and subtly disturbing. Restrained, exquisite miniature craft.
Composition: full bleed, high three-quarter view looking down. A SINGLE railway track clearly crosses diagonally from lower left to upper right. Stopped on it in the center is the same red locomotive, nose pointing upper right, two teal passenger cars trailing off lower left edge with ivory window lights. Its wheels sit precisely on both rails. Central focal point on the near side: a small chunky voxel attendant in a saffron raincoat standing beside a beautiful vintage enamel petrol pump. An obvious thick black flexible hose loops FROM the pump TO the fuel port on the side of the locomotive, visible silhouetted against the light on wet concrete. A riveted horizontal storage tank with a ladder set back beside the platform. A small cozy glazed station office and a tea counter beneath a weathered corrugated canopy to the right, two steaming cups on the counter, a single empty stool, an old radio. A little hand-painted enamel sign reading only "17". No cars, no road. 
Art direction: quiet asymmetric pools of honey-colored lamplight under the eaves, a tungsten lamp over the fuel pump. Rich near-black petrol-blue shadows with carefully readable details. Soft warm reflections on rails and rain-dimpled puddles. One ruby signal and a faint red glint in the distance. Above the train, a calm, near-black wide canal reflecting a few apartment lights and balconies along the far bank, silhouetted palms and utility wires. The track disappears into dense cold mist at upper right. Leave stretches of darkness and visual silence. A genuinely cozy pause in an unsettling world. Everything is tactile small cube geometry, sculpted stepped edges, finely modeled tiny props and block people like the reference, atmospheric lighting. No horror clichés, monsters, blood, neon glow, large text, other lettering, logo, panels, or watermark.
```

## Prompt final do mapa

```text
Use case: ui-mockup
Image 1 is a material, lighting and art-direction reference for the local view of an original voxel railway strategy game. Create a completely new scene, the matching WORLD MAP view of this game. Landscape widescreen 16:9 polished premium PC strategy game screenshot in Portuguese. Full bleed map, no monitor. View from VERY HIGH overhead, looking nearly straight DOWN, orthographic, about 78 degrees downward from horizontal. No horizon, no sky. A tiny entire international railway network in one legible playable screen, a meticulously crafted miniature continent in chunky voxel blocks with stepped relief and inky blue water. Keep the moody dusk, amber lights, rich deep petrol greens and red toy trains from the reference. Tiny but exquisite, intricately varied handcrafted details. Avoid clutter, give the geographic areas natural breathing room.
Geography: THREE distinct miniature cities spaced widely apart, connected by real physical curving steel rails and illuminated railway bridges. Bottom left: dense warm South Asian monsoon port with flat roofs and market awnings, one waterfront terminus. Mid-right: eastern river city with grey tiled courtyard roofs, red lanterns, tall apartments, stepped rice terraces. Across the north at upper center: snow-dusted northern industrial town with red brick factory chimneys and cozy timber houses in snowy pine forest. Rugged mountain pass between them. A winding river to the sea. Natural transitions. There is one continuous railway triangle, each pair connected. 
Make the route across the lower half from the southwest port to the eastern city the primary visual focus. A tiny oxblood locomotive with teal carriages is going east on it. Overlay one restrained bright golden navigation line with small right-facing chevrons tracing this rail from the port to the eastern city. One small amber diamond with a switch icon on this route midway is the player's decision point. A dimmer alternative track detours around the valley then rejoins. Other tracks recede subtly. 
Typeset crisp, restrained diegetic transit map UI in warm ivory uppercase condensed sans-serif on very small charcoal enamel plaques with fine brass edges, no oversized panels. Label the three stations exactly once each, directly above their cities: "NARA" at lower left, "LINHAI" on the right with a prominent gold destination pin, "VÉLIA" in the snowy north. At top left a single horizontal dark strip reading "MÊS 03   |   SALDO  12.000". At bottom center a slim dark train ticket panel with a small train icon and exact text "T17    NARA  →  LINHAI    18:42". No other text. No title, no logo, no flags or real borders, no watermark, no close-up people. Aim for an inviting yet haunting tabletop model, with clarity of a real management simulation, calm dark corners and precise atmospheric light.
```

## Prompt final da cena local

```text
Use case: stylized-concept
Asset type: wide landscape visual development still for an original 3D railway strategy game, no UI.
Primary request: A macabre little model railway in the middle of a thriving, densely built fictional South Asian city during monsoon blue hour. A brilliantly art-directed, tactile, playable isometric voxel diorama, full bleed. A small dark oxblood diesel locomotive with one glowing ivory headlight and two weathered teal passenger carriages comes from the bottom left heading toward one very clear Y-shaped rail switch in the center. Both branches continue forward, one to upper center and the other toward the right. A striped foot crossing with lowered counterweight gates across each branch, tiny distinctive adult voxel townspeople waiting or walking at the crossings, red signal lamps, an adult with a lemon yellow umbrella, another with a sea-green bicycle. No one is hurt.
Scene: crowd the outer edges with layers of inhabited concrete flats, rooftop water tanks, balconies with laundry, tangled telegraph wires, warm food stalls under patched canvas awnings, market crowds and a stopped rickshaw. Give the central rail junction breathing room. Wet dark sleepers, steel rails, puddles, thin rain, ruby reflections. Small lighted switch cabin. A flock of black crows.
Style: deliberate chunky voxel geometry even for characters and locomotive, visible stepped silhouettes, intricate hand-placed pixel details, soft cinematic global illumination, deep inky blue-green shadows and pools of sodium amber light, a hint of fog. Beautiful and deeply uneasy, like an expensive miniature photographed in a dark room. High three-quarter orthographic overhead camera, map-like clarity, crisp focus on both crossings, no horizon. The train and people must be large enough to read. Avoid photorealism, excessive blur, neon futurism, fantasy, gore, caricatures, typography, logos, watermarks and borders.
```
