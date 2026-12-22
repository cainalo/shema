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
