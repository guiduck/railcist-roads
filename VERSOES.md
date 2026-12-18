# Railcist Roads · Histórico

| Ordem | Versão | O que mudou |
| --- | --- | --- |
| Atual | [Demo v0.2.0 · Dossiê do maquinista](https://github.com/guiduck/railcist-roads/releases/tag/v0.2.0) | Resultados por grupo, comparação com amigos por código e transições entre a mesa de projetos e a operação do T17. |
| Anterior | [Demo v0.1.0 · Ruas](https://github.com/guiduck/railcist-roads/releases/tag/v0.1.0) | Primeira distribuição em ZIP, com versão na janela, guia de teste e avisos do Godot. Inclui a campanha inteira do protótipo 17. |
| 17 | [17 · Ruas](https://github.com/guiduck/railcist-roads/tree/prototipo-17-ruas) | Ruas de comércio, interiores, bonde noturno e lembranças para a família. |
| 16 | Passeio | Praça a pé, favores e descontos. |
| 15 | Atlas | Rede editável entre países e cidades intermediárias. |
| 14 | Regiões | Estadias, transferências e lojas. |

Os protótipos 01 a 17 foram numerados pela ordem de geração dos executáveis. Só existe um retrato do código anterior à primeira demo, o de Ruas. A pasta local `build/historico` guarda os binários antigos com seus logs e um índice `VERSOES.csv` com data e SHA-256. As capturas antigas estão em `build/capturas`. Essas pastas ficam fora do Git.

## Jogar e compartilhar

No computador de desenvolvimento, abra o executável em `DEMO-ATUAL/JOGAR`. Para enviar aos amigos, compartilhe apenas o ZIP em `DEMO-ATUAL` ou [a versão mais recente no GitHub](https://github.com/guiduck/railcist-roads/releases/latest). Na página da versão, escolha o pacote **Windows-x64.zip**. Os arquivos “Source code” servem para desenvolvimento.

## Como empacotar

Use Python 3.10 ou superior, Godot 4.6.1 e os modelos de exportação Windows da mesma versão. Na raiz do projeto, execute no PowerShell

```powershell
$godot = Join-Path $env:LOCALAPPDATA 'Programs\Godot\4.6.1-stable\Godot_v4.6.1-stable_win64_console.exe'
python -B tools/demo.py $godot
```

O script exporta em pasta temporária, empacota o executável com o guia e as licenças, extrai e inicia uma cópia sem salvar. O arquivo SHA256.txt permite conferir o ZIP. As licenças do Godot e de seus componentes se aplicam ao motor e às respectivas bibliotecas.

Antes da próxima distribuição, arquive os arquivos da demo atual em uma pasta de versão em `build/historico` e mantenha o arquivo oculto `.gdignore` em `DEMO-ATUAL`. Atualize `config/version` em `project.godot`, o README e esta tabela. Use um novo número para cada pacote publicado. Publique o ZIP e o SHA256.txt em uma Release com a tag correspondente. Preserve as versões anteriores.
