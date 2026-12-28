# Ponte das fichas — celular → Muse → celular

Decisão do Cainã (2026-12-22): o Muse próprio acessa as fichas
escaneadas, reconstrói/transcreve e devolve, sem depender dos
créditos da IA. A IA continua só como reserva.

Correção do Cainã (2026-12-22 17:40): **a ponte não depende do
Lovable**. O Muse não tem endereço público que o celular
alcance, então precisa de uma "caixa postal" intermediária —
mas ela fica no Netlify que ele já tem
(`https://shem-ia.netlify.app`, deploy automático do repo
`cainalo/shem-ia`), sem crédito e sem conta nova. Publicada e
testada em 2026-12-22 (commit `35a436b` do backend).

## Como funciona

1. Ficha escaneada salva e pendente (sem Digital e sem
   Transcrita) entra na fila automática como antes.
2. A fila tenta **primeiro a ponte**: sobe a foto tratada para a
   caixa postal no Netlify
   (`POST https://shem-ia.netlify.app/api/public/ponte/fichas`,
   sessão do login único) e busca o retorno
   (`GET …/api/public/ponte/fichas?slug=&assinatura=`).
   Foto já enviada e ainda sem retorno **espera o Muse** — não
   gasta crédito de IA por ela, nem reenvia a mesma foto
   (`.ponte-fichas.json` guarda slug → assinatura).
3. **Ficha já pronta no aparelho também sincroniza** (Cainã,
   2026-12-22 17:58: "A cabana dos pastores" já está
   reconstruída/transcrita e nunca subiria como pendente): na
   abertura/volta/15 min, o app sobe cópia (escaneada, Digital,
   Transcrita e citação marcada) com `tipo=pronta`, estado
   `sincronizada`, uma vez por assinatura do conjunto
   (`.ponte-sincronizadas.json`). É só leitura para o Muse ler
   a citação marcada — fonte primária da ligação —, ligar
   canto ↔ leitura e embalar; **nenhum retorno sobrescreve a
   ficha do aparelho** (entregar só aceita `aguardando`).
4. O Muse lista/baixa as aguardando e devolve a reconstrução
   com `tool/ponte_fichas.py` (listar / baixar / entregar).
   O retorno é Digital + Transcrita **no formato do próprio
   app**, sem perda de posição de nota. Reconstruir inclui a
   **citação bíblica impressa na ficha** (Cainã, 2026-12-22):
   gravar em `referencia` na Digital (ou `--referencia
   "Ct 1,2-8"` na entrega). A entrega valida livro/capítulo/
   versículos contra a Bíblia embutida (`tool/citacao_ficha.py`)
   e o app transforma em ligação canto ↔ leitura nos dois
   sentidos sozinho — referência na página do canto, nota azul
   no versículo. Citação ausente/ilegível/ambígua para a
   entrega para revisão; só segue com
   `--sem-citacao-confirmado`, registrado, sem inventar.
5. Na próxima abertura/volta ao app (e a cada 15 min aberto), a
   fila busca o retorno e salva na página do canto sozinha,
   avisando "Ficha reconstruída: …". Foto trocada no meio não é
   sobrescrita (assinatura confere).
6. Depois de entregar (ou baixar uma sincronizada), embalar a ficha no código
   (`tool/embalar_ficha.py`, ver FICHAS_EMBUTIDAS.md) para quem
   baixar o app já receber pronta.
7. Ponte indisponível (sem internet, sem sessão): cai para a
   reserva da IA, com a fila e a espera por créditos de antes.
   A reserva só sai quando a ponte estiver provada no aparelho.

## Backend (cainalo/shem-ia, hospedado no Netlify)

- `src/lib/ponte.server.ts` + rotas
  `src/routes/api/public/ponte/fichas.ts` (app: sessão do login
  único validada no Supabase; a ficha fica sob o id da conta,
  cada conta só alcança as próprias) e
  `.../ponte/muse/fichas.ts` (Muse: cada pedido assinado com
  Ed25519; o servidor guarda só a chave pública do Muse).
- Armazenamento: **Netlify Blobs**, store `ponte-fichas`, uma
  ficha por chave `<conta>/<slug>/<assinatura>` (imagem em
  base64, estado aguardando/pronta/sincronizada, digital,
  poema, referencia). A
  migration `ponte_fichas` do Supabase **não é mais usada** —
  não precisa aplicar nada no Lovable.
- **Nenhum segredo para configurar no servidor**: a chave
  privada do Muse vive só em
  `~/.config/dabar-ponte/chave-privada.pem`; nada de
  `PONTE_MUSE_SECRET` nem `SUPABASE_SERVICE_ROLE_KEY`. As únicas
  variáveis que o Netlify já tinha são as do Supabase
  (`SUPABASE_URL`/`SUPABASE_PUBLISHABLE_KEY`, para validar a
  sessão).
- Publicar: push no GitHub (`cainalo/shem-ia`, main) — o
  Netlify republica sozinho. Sem gastar crédito do Lovable.

## O que ainda depende do Lovable hoje

- **Reserva de IA** (`/api/public/reconstruir` no Lovable, chave
  gerenciada lá): só entra se a ponte não responder. Com a
  ponte provada no aparelho, dá para desligar a reserva.
- **Conta do login único** (Supabase/Lovable Cloud): a sessão
  que autentica o app na ponte e na reserva. Dispensar de vez
  pede migrar as contas para um Supabase próprio (ou outra
  autenticação) — decisão futura, sem pressa: não consome
  crédito de IA.

## Rotina do Muse

Verificar a ponte todo dia (junto da rotina do reconhecedor
local): `python3 tool/ponte_fichas.py listar`; para cada uma,
baixar, reconstruir/transcrever olhando a imagem com fidelidade
(título, referência — a citação marcada na ficha, fonte
primária da ligação canto ↔ leitura —, duas colunas, S./A.,
notas vermelhas com posição), entregar e embalar no código na
próxima versão. Sincronizada já vem pronta: baixar grava
Digital/Transcrita, confere a citação marcada e embala.
Auditoria das citações em CITACOES-CANTOS.md.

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

## Etapa e número de página fora da Digital (2026-12-22 21:27)

Decisão do Cainã: a Digital NÃO mostra o cabeçalho de etapa
(ex.: "PRÉ-CATECUMENATO") nem o número da página/ficha, mesmo
impressos na escaneada. BIS, nota de rodapé e diagramas de
acorde continuam como na original. Vale para reconstrução pela
ponte, IA e embalagem: etapa/página podem ficar nos dados,
mas o renderizador nunca os desenha na folha.

## Embutida mais completa atualiza a local (2026-12-22 21:26)

O BIS não chegou ao aparelho porque a ficha local antiga e
completa mandava sobre a embutida nova. Regra atual: embutida
mais completa (BIS/nota/diagrama/referência) atualiza a
Digital/Transcrita local antiga com os mesmos versos; foto
escaneada local e tom/braçadeira ficam; ficha corrigida por
ele (`.editadas.json` ou versos diferentes) nunca é
sobrescrita.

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

## Sombra do reconhecedor local sobe pela ponte (2026-12-27)

O acumulado da medição em sombra (`.sombra-local.json`, só
números, nenhum verso/foto) sobe como `tipo=sombra`, slug
`sombra-local`, estado `sombra` — uma vez por conjunto
(`.ponte-sombra.json` no aparelho), na abertura e logo depois
de a fila concluir a ficha que gerou a medição. O servidor
sanitiza: só campos numéricos conhecidos entram. Leitura do
Muse: `python3 tool/ponte_fichas.py sombra` (resumo contra o
critério de troca do plano). Nada volta para o aparelho.
Backend publicado em 2026-12-27 (commit `7b734139`); o lado do
app vai na próxima versão aprovada.
