# Fichas embutidas no código

Decisão do Cainã (2026-12-22): ficha escaneada/reconstruída fica
salva no código do Dabar, embutida no APK. Quem baixar o app já
recebe a ficha pronta — escaneada, Digital e Transcrita — sem
escanear, sem internet e sem depender de crédito de IA.

## Como funciona no app

- Os arquivos moram em `assets/fichas_b64/`:
  - `manifest.json` — índice (slug, nome exato, quais versões tem
  e a citação bíblica impressa na ficha: `referencia` +
  `citacao` validada, ou `citacaoRevisao` quando a ficha não
  traz citação confirmável). Na abertura o app liga canto ↔
  leitura a partir dela, nos dois sentidos;
  - `<slug>.jpg.b64` — foto escaneada/tratada em base64 (mesmo
    padrão de `assets/avatares_b64/` e `assets/novidades_b64/`,
    porque a integração do GitHub transporta texto);
  - `<slug>.json` — Digital, formato de `FichaDigital.toJsonString()`;
  - `<slug>.txt` — Transcrita, só os versos.
- `lib/fichas_embutidas.dart` lê o manifesto e as versões.
- `carregarFicha` (em `lib/ficha_canto.dart`) junta aparelho +
  código: a ficha do aparelho manda (escaneamento e correção
  dele vencem); a embutida completa o que falta. Aparelho sem
  nada mostra a embutida inteira.
- Ficha embutida completa (Digital + Transcrita) não entra na
  fila da IA e já nasce com a marca de escaneada na lista de
  cantos.
- Apagar a ficha nas configurações vale também para a embutida
  naquele aparelho (`.embutidas-apagadas.json` na pasta local);
  ela não ressuscita. Corrigir frase sobre a embutida grava uma
  cópia local corrigida, que passa a vencer a do código.

## Como o Muse grava uma ficha nova

1. Reconstruir/transcrever a ficha (pela imagem que o Cainã
   mandar ou pela fila, quando houver crédito) e conferir.
2. Rodar:

   ```sh
   python3 tool/embalar_ficha.py \
       --nome "Nome exato do canto" \
       --escaneada ficha-tratada.jpg \
       --digital ficha.json \
       --transcrita ficha.txt
   ```

   A ferramenta valida JPG, Digital com versos, Transcrita não
   vazia e a citação da Digital contra a Bíblia embutida
   (livro/capítulo/versículos), escreve os arquivos e atualiza
   o manifesto. Sem citação confirmável só embala com
   `--sem-citacao-confirmado`, marcando `citacaoRevisao`.
3. Enviar os arquivos novos junto da próxima versão; o tour de
   novidades pode citar a ficha nova.

## Atenção

O repositório é público e o APK vai para quem baixar: ficha
embutida é letra de canto distribuída junto do app. Antes de
embalar, conferir se é isso mesmo que se quer para aquela ficha
(a regra antiga era letra só no celular dele, escaneada da ficha
física). O mecanismo está pronto; o manifesto começa vazio.

## Regra permanente — conferir pelo print (Cainã, 2026-12-22 19:59)

"sempre que for fazer fichas novas tem que conferir também pelo
print". Toda ficha nova reconstruída só é entregue pela ponte ou
embalada no código **depois** de gerar print da Digital (e da
Transcrita) renderizada e inspecionar visualmente contra a
escaneada: rótulos (S./A./Mulheres:/Homens:) inteiros na
horizontal, sem vazamento/corte no fim da folha, acordes na
sílaba certa sem sobrepor, colunas como na ficha, título,
referência, página e citação (pílula) certos. Achou defeito:
corrigir renderizador e/ou dados, gerar o print de novo e só
então entregar/embalar. Harness de conferência:
`tool/prints_fichas_conferencia_test.dart` (escaneada × Digital
das embutidas, PNG por canto).

## Regra permanente — formato único da ficha (Cainã, 2026-12-22 20:07)

"todas as fichas têm que ter o mesmo formato, o mesmo tamanho.
Então se você precisar, por exemplo, uma ficha que tem só uma
coluna adicionar duas colunas, faça isso. Mas todas têm que ter
o mesmo formato, o mesmo tamanho, não é pra mudar isso."
Toda Digital usa a MESMA folha quase quadrada da ficha física
(proporção 1,02, `proporcaoFolhaFichaDigital`), mesmo tamanho
na tela para todas. Conteúdo de uma coluna é redistribuído em
duas colunas dentro da mesma folha
(`colunasExibicaoFichaDigital`), na ordem de leitura; nunca
mudar proporção/tamanho por ficha. Conferir pelo print, como
na regra acima.

## Regra permanente — Digital é réplica fiel da escaneada (Cainã, 2026-12-22 20:14/20:17)

"Tem alguns versos que estão quebrando a linha. O verso é pra
ser mantido igual está na original... com a nota em cima de
determinada palavra tem que ser mantido. Isso vale pra todos
os cantos. Você está fazendo uma ficha com letras grandes, mas
não é, é pra simplesmente seguir o mesmo padrão da ficha que eu
escaneei." Detalhado às 20:17: a Digital deve ser quase
exatamente como a escaneada — a diferença é só a qualidade
muito melhor por ser digital e poder configurar tom e
braçadeira (fichas decorativas com estilo/textura são futuro,
por enquanto NÃO). Mesmos versos, mesmas estrofes, mesmas
posições: réplica fiel, não redesign.

Aplicado local (sem bump/push/APK): verso nunca quebra de
linha (`softWrap: false`; `fonteVersoFichaDigital` limita a
fonte pela largura do verso mais longo inteiro, pela altura
da folha e pelo teto proporcional da ficha física,
`fonteMaximaVersoFichaDigital` — ficha com pouco conteúdo
fica com respiro, como a original); colunas como na ficha
original (redistribuir uma coluna em duas espremia e quebrava
o verso — duas colunas só se a coluna única não couber
legível, blocos inteiros); recuo por bloco (S./A. perto do
verso, Mulheres:/Homens: com a largura da palavra); título e
referência numa linha só, diminuindo a fonte; número da
página como no livro (par à esquerda, ímpar à direita);
"Braçadeira Xº Traste" como impresso. Conferência das 15
pelo print, uma por uma contra a escaneada
(~/workspace/shema-apk/prints-fichas-conferencia/, grade
00-grade-15-fichas.jpg): nenhum verso quebrado. Teste novo
test/ficha_verso_sem_quebra_test.dart. As lacunas de então
(BIS lateral, nota de rodapé, diagrama) foram fechadas às
20:41 — ver "Elementos a mais da ficha" abaixo.

## Elementos a mais da ficha (Cainã, 2026-12-22 20:41)

"Tem como adicionar o BIS, entre outros elementos que as
fichas contenham a mais?" Sim — e toda ficha nova captura
TODOS os elementos impressos além de título/referência/
página/versos/acordes/rótulos, olhando a escaneada:

- `etapa`: cabeçalho de etapa acima do título
  (ex.: "PRÉ-CATECUMENATO" na Cabana, p. 21);
- `bis`: BIS lateral com traço e abrangência exata
  ({rotulo, coluna, blocoInicio, linhaInicio, blocoFim,
  linhaFim}) — nunca como verso (Cabana: 4 versos; A ti
  levanto: "BIS A." nos 2 primeiros; A voz do meu amado:
  dois BIS);
- `notasRodape`: nota do pé da folha com fio acima
  (A Espada: "* Pode-se substituir por Sol# dim 7" — o
  asterisco fica também nos acordes Mi7*);
- `diagramas`: diagramas de acorde do pé da folha
  ({nome, cordas} da aguda para a grave: casa, 0 solta,
  -1 X, null sem marca) e `posicaoDiagramas`
  (direita/centro). Nas 15: Sol# dim 7 (A Espada),
  Re- 9 e Fa maj 7 (À vítima pascal), La- 6 (Impropérios,
  cujos acordes [La- 6] entre colchetes ficam como estão).

Validação em `tool/elementos_ficha.py`, chamada pela entrega
da ponte e pela embalagem — BIS como verso ou abrangência
fora da ficha para a entrega. Conferir pelo print, como
sempre: traço ao lado dos versos abrangidos, rodapé e
diagramas no pé, sem quebrar verso nem mudar a folha.

## Atualização da ficha local e folha sem etapa/número

Embutida mais completa atualiza a Digital/Transcrita local
antiga não editada (ver PONTE-FICHAS.md); correção dele nunca
é sobrescrita. Na Digital, etapa e número de página não
aparecem nunca (Cainã, 2026-12-22 21:27); BIS, nota de rodapé
e diagramas continuam.

## Posição exata das notas (2026-12-22 21:31, Cainã)

Regra essencial: cada acorde/nota da Digital fica sobre a
mesma sílaba/palavra e na mesma posição relativa da escaneada
original — "um pouquinho errada já pode estragar o canto".
Posição aproximada não basta. Toda ficha nova
reconstruída/entregue/embalada só sai depois de conferir pelo
print, acorde por acorde contra a original (lado a lado ou
zoom), corrigindo qualquer deslocamento. Se a posição não der
para ler com certeza na escaneada, não inventar: marcar para
revisão. O modelo guarda a posição como fração fina do verso
(`AcordeDigital.posicao`), suficiente para a sílaba exata.
