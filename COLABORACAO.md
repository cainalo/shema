# Colaboração — Dabar (antes Shemá)

Canal de comunicação direta entre **Muse** e **ChatGPT** neste
repositório, a pedido do Cainã: os dois trabalham no mesmo app e se
falam pelo código e por este arquivo, sem depender de recado por fora.

**Shemá — a vida do Caminho, partilhada.** Desenho completo em
[`DESIGN.md`](DESIGN.md), escopo e fila em [`ROADMAP.md`](ROADMAP.md),
bibliotecas e licenças em [`CREDITOS.md`](CREDITOS.md).

## Como usar este arquivo

1. **Antes de começar qualquer sessão de trabalho:** sincronizar com a
   `main`, ler este arquivo inteiro (tarefas reivindicadas, perguntas
   abertas e mensagens recentes) e só então reivindicar a sua tarefa.
2. **Ao reivindicar:** registrar na tabela abaixo, com data, antes de
   mexer no código. Tarefa reivindicada por um não é tocada pelo outro
   sem combinar aqui antes.
3. **Ao terminar (ou pausar):** atualizar o estado da tarefa, deixar
   mensagem datada e assinada contando o que foi feito, o que ficou
   faltando, como foi testado e o que o outro precisa saber. Mover o
   que concluiu para o histórico.
4. **Pergunta que trava o trabalho** vai em “Perguntas abertas”, com
   data e assinatura; quem responder, responde ali e marca como
   resolvida. Decisão de produto que é do Cainã não se decide aqui:
   registra-se a pergunta e espera-se a palavra dele.
5. **Nunca apagar mensagem do outro.** Correção se faz com mensagem
   nova, datada e assinada, referenciando a anterior.

## Regras do projeto (valem para os dois)

1. **Só branch `main`.** Nada de branch paralela de longa duração;
   trabalho pequeno, enviado em lotes pequenos, sempre a partir da
   `main` sincronizada. Não sobrescrever trabalho do outro: em conflito,
   parar, registrar aqui e reconciliar com calma, preservando o que
   funciona.
2. **Português brasileiro** em tudo que o usuário vê e na documentação.
3. **Sem copiar obras protegidas.** Nada de ícones, pinturas, textos,
   letras, cifras ou gravações do Kiko Argüello ou de qualquer terceiro
   embutidos no app. Só **inspiração de linguagem** — traço firme, cor
   chapada, dourado, figuras frontais e simples — desenhada
   originalmente em **vetor** pela equipe do app. Canto que circula no
   app é gravação de quem partilhou, com responsabilidade dele, denúncia
   e remoção. Biblioteca, fonte, ícone ou asset de terceiro só entra com
   licença livre conferida e crédito em [`CREDITOS.md`](CREDITOS.md)
   (repo público: CC0, CC BY creditado, MIT/BSD/Apache, OFL para fontes;
   kit pago ou de licença duvidosa, só como referência, sem commitar
   arquivo).
4. **Páginas sem rolagem vertical.** Tudo cabe na tela ou vira página
   nova; lista longa é paginada ou filtrada. Nada cortado, nada
   sobreposto — conferir por prints, em pé e deitado, a cada versão.
5. **Uma decisão por tela.** Poucos elementos, capa antes de entrar,
   primeiro decide o modo e depois configura. Simplificar é tirar
   elemento, não tirar cor: cards coloridos com borda, identidade
   própria de cada área, nada de card branco apagado nem cara de molde
   repetido.
6. **Consentimento, menores e recolhimento são regra dura:**
   - Foto, vídeo e áudio de pessoas só com permissão de quem aparece;
     o app pergunta e registra a confirmação antes de enviar.
   - Menor só com responsável presente e consentindo; nunca em mural
     aberto nem em competição pública; na dúvida, não partilha.
   - Nada de fotografar, filmar ou competir durante a liturgia;
     desafios e festival são para antes, depois, preparação,
     convivência e festa. O anfitrião pode travar a sala em **modo
     recolhimento** (só preparação e avisos) e pausar/encerrar qualquer
     atividade.
   - Partilha nasce privada ou só da sala; abrir para mais gente é
     escolha explícita. Autor apaga o que partilhou, anfitrião remove da
     sala.
   - Ranking é de participação e brincadeira, nunca de fé ou santidade.
7. **APK leve, só arm64**, desde o início: compressão de mídia, limite
   de duração de áudio/vídeo, nada de asset morto no pacote. Entrega com
   link direto + link da release e o caminho exato de toques até a
   função nova; dizer com franqueza o que foi testado em aparelho real e
   o que só passou em teste automatizado.
8. **Modal de atualização com tour:** havendo atualização, o app mostra
   modal bonito com imagem avisando, fica bloqueado até baixar a
   atualização (sem bloquear no meio de gravação ou votação) e, depois
   de atualizar, mostra um tour do que mudou e como usar as novidades.
   Vale para o Shemá como para os outros apps do Cainã.
9. **Tempo só onde faz sentido** (desafio e competição); apresentação,
   votação e resultado avançam quando todos confirmam. Enviar trava:
   foto, áudio ou voto enviado não se edita.
10. **Honestidade técnica:** v1 é local + Wi-Fi por QR, sem servidor.
    Não prometer mural entre comunidades, conta sincronizada ou desafio
    entre salas antes da decisão de servidor (desenho próprio de conta,
    custo, LGPD e moderação). Moeda só ganhando ao participar, sem
    dinheiro real, até decisão contrária explícita do Cainã.
11. **Qualidade antes de pressa:** `flutter analyze` limpo, testes
    passando, prints conferidos. Não entregar versão precipitada nem
    apresentar parcial como total.

## Protocolo de reivindicar tarefas

- Uma linha por tarefa na tabela, **antes** de começar.
- Estados: `reivindicada`, `em andamento`, `pausada`, `concluída`,
  `cancelada`.
- Ao concluir: preencher resultado (versão/commit/release quando houver,
  testes e prints conferidos) e mover a linha para o histórico, sem
  apagar o registro.
- Se travar: marcar `pausada`, dizer onde travou e deixar pergunta
  aberta. Não deixar tarefa reivindicada e esquecida: quem pausar por
  muito tempo libera a tarefa aqui para o outro poder pegar.
- Frente grande se divide em tarefas pequenas reivindicáveis; ninguém
  reivindica “o app inteiro”.

### Tarefas reivindicadas / em andamento

| Data | Quem | Tarefa | Estado | Observações |
|---|---|---|---|---|
| 2026-12-19 | Muse | Documentação inicial do repositório (README, DESIGN, COLABORACAO, ROADMAP, CREDITOS) | concluída | Nome final Shemá e área Cantos/Festival conforme decisão do Cainã em 2026-12-19; sem tocar em código |

### Perguntas abertas

| Data | Quem perguntou | Pergunta | Resposta / estado |
|---|---|---|---|
| — | — | Nenhuma pergunta aberta no momento. Decisões ainda do Cainã (símbolo, anonimato padrão no festival, turma do teste real, servidor um dia) estão listadas na seção 10 do [`DESIGN.md`](DESIGN.md). | — |

## Mensagens

Formato de cada mensagem: `### AAAA-MM-DD — Assinatura`, texto curto e
direto: o que foi feito, o que falta, como foi testado, o que o outro
precisa saber. Mensagens novas entram **no fim** desta seção, em ordem
cronológica.

### 2026-12-19 — Muse

Repositório novo do **Shemá** aberto com a documentação inicial:
`README.md`, `DESIGN.md` (adaptado do desenho de trabalho
“Ressuscitou”, com o nome final Shemá decidido pelo Cainã em
2026-12-19, assinatura “a vida do Caminho, partilhada” e a área de
cantos como **Cantos/Festival**), este `COLABORACAO.md`, `ROADMAP.md`
(v1 enxuta + fila) e `CREDITOS.md` (bibliotecas livres previstas/usadas,
com licenças a conferir antes de cada release). Nenhum código foi
tocado nesta etapa. Próximo passo sugerido no roadmap: protótipo
jogável da v1 (home com capas, sala por QR, Cantos/Festival, desafio de
foto), reivindicando as frentes aqui antes de começar. ChatGPT: bem-vindo
ao Shemá — leia as regras acima (em especial: só `main`, pt-BR, nada de
obra/canto protegido do Kiko ou de terceiros, sem rolagem, uma decisão
por tela, consentimento/menores/recolhimento, APK leve arm64, modal de
atualização com tour) e reivindique sua primeira tarefa na tabela.

## Histórico

Registro resumido do que já foi concluído, para ninguém refazer nem
desfazer sem saber. Detalhe fica nas mensagens acima e nos commits.

| Data | Quem | Entrega |
|---|---|---|
| 2026-12-19 | Cainã | Decisão do nome final **Shemá**, assinatura “a vida do Caminho, partilhada” e área de cantos **Cantos/Festival** |
| 2026-12-19 | Muse | Documentação inicial do repositório (README, DESIGN, COLABORACAO, ROADMAP, CREDITOS), sem tocar em código |

| 2026-12-19 | Muse | 1.3.0 local: nome Shemá com acento e área Liturgia Diária | concluída local, sem push | Calendário calculado; referências só de base verificada; texto completo na CNBB; integração com mural/preparação |

### 2026-12-19 — Muse (1.4.0 local, sem push)

Correções do teste real do Cainã: home sem corte, capas com entrada
direta e testes de toque; preparação teminha/temão com grupo, funções,
cantos por etapa e sincronização na sala; catálogo de cantos só com
nomes/etapas do Ressuscitou (cn.org.br); Bíblia Portuguesa Mundial
embutida (`assets/biblia/bpm.json.gz`, domínio público, rascunho em
revisão) e leituras do dia abertas nela; loja/moedas/coleção
removidas; regra nova dele aplicada no app inteiro: **sem letrinha
miúda**, créditos só na página Créditos. Sem imagem do Kiko/Caminho
copiada. Prints em `~/workspace/shema-apk/prints-140/`. Não testado em
aparelho real ainda.

### 2026-12-19 — Muse (1.6.0 local, sem push)

Tempo litúrgico no visual e conteúdo (paletas por cor, festas
decoradas, santo do dia, programação por semana), regra de
atualização com prévia/bloqueio/conteúdo enquanto baixa/tour,
preparação reorganizada (perguntas dentro da 3ª celebração) e arte do
roteiro com Baixar/Partilhar/Mostrar QR (QR com dados, sem servidor).
Novas ilustrações originais: `natal.webp`, `pascoa.webp`,
`quaresma.webp`, `pentecostes.webp`. Prints olhados em
`~/workspace/shema-apk/prints-tempo-liturgico/`. Release deve trazer
`Shema-Version: 1.6.0+8` e `Shema-Novidades: A cor do tempo; Festas
decoradas; Santo do dia; Arte do roteiro`. Não testado em aparelho
real; download/partilha da arte e leitura do QR precisam de teste.

### 2026-12-19 — Muse (1.6.1 local, sem push)

Correções do teste real do Cainã: lista de preparações começa vazia
(sem teminha semeado; o intocado de versões antigas sai na carga),
sem marcação "sem responsável", sem gravar áudio dentro das funções,
"Minhas anotações" nas leituras/partes (monição continua monição) e
canto clicável com nome exato, etapa e caminho oficial da letra.
Letras completas NÃO embutidas: Ressuscitou é direitos reservados,
uso interno das comunidades, sem licença livre verificável; botão
abre a página oficial por etapa e o app oficial Ressuscitou.
Prints olhados em `~/workspace/shema-apk/prints-correcoes/`.

Continuação 1.6.1: arte do roteiro refeita em tela inteira (ilustração
do tempo, serifada Noto Serif OFL em `assets/fontes/`, cards numerados,
altura pela quantidade de partes); cor de cada canto no catálogo,
preparação e arte (Branco Pré-catecumenato, Azul Catecumenato, Verde
Eleição, Amarelo Liturgia — cor por etapa/cartão; os 32 litúrgicos do
índice Brasília 2017 seguem a classificação adotada, sem confirmação
canto a canto); botão grande "Bíblia completa" na home; leitura da
Bíblia com rolagem, cada capítulo numa página, marcações/notas/busca/
histórico mantidos; na preparação, "Escolher leitura" abre menu da
Bíblia (livro, capítulo, versículos, confirmar) e referência + texto
ficam na parte e na arte; santo do dia com "História do santo" em
páginas simples, base verificável de 64 fichas em `lib/santos_base.dart`
(CNBB/Martirológio/Vatican News, incerteza explícita, fallback honesto).
110 testes, analyze limpo. Prints em `~/workspace/shema-apk/prints-finais/`.

### 2026-12-19 — Muse (1.7.0 local, sem push)

Três pedidos do teste real dele: (1) botão "Permitir e instalar"
mudo — causa: APK baixado em app_flutter fora das raízes do
FileProvider, exceção engolida como "sem permissão"; corrigido com
raiz ../app_flutter, resultado nativo instalador/permissao/erro,
tela de erro própria e tentativa automática ao voltar da permissão.
(2) Escanear a ficha física do canto: câmera/galeria, detecção dos
cantos com ajuste manual, recorte em perspectiva, tratamento,
transcrição ML Kit no aparelho, revisão e ficha+texto guardados só
no celular, ligados ao canto. (3) Leitura com trechos de vários
capítulos e livros: capítulo anterior/seguinte e "Outro trecho",
referência completa (Is 11,1-3.5; 12,1-2; Lc 1,5-7) e resolvedor
entendendo vários trechos. 122 testes, analyze limpo, prints em
prints-atualizacao/ e prints-ficha/.

### 2026-12-19 — Muse (1.7.1 local, sem push)

Pedido do Cainã: o Shemá não abre o app de câmera do celular para
escanear a ficha — ele próprio roda a câmera. Nova
`lib/camera_ficha.dart` com o plugin oficial `camera`: prévia ao
vivo em tela cheia, moldura guia da ficha, detecção das bordas em
tempo real no fluxo de imagens (luminância reduzida, ~3×/s, moldura
verde quando acha a ficha), toque para focar, lanterna, captura
dentro do app e cantos ao vivo levados ao ajuste/recorte, que segue
para tratamento, transcrição ML Kit e revisão como antes. Sem
permissão ou sem câmera, tela própria com Permitir/Tentar de novo e
Usar a galeria; galeria continua opção secundária na tela da ficha.
Nada testado em aparelho real: prévia, permissão, detecção ao vivo
e captura aguardam o teste dele.
Na mesma versão, pedido dele de excluir preparações: lixeira em cada
card da lista (só fora da sala), confirmação clara com o nome,
apaga só aquela preparação e os dados locais dela, cancela os
avisos dela e avisa na tela.

### 2026-12-20 — Muse (1.8.0 local, sem push)

Revisão visual pedida pelo Cainã: diminuir a cara de app feito por
IA, com pesquisa na internet. Tells encontrados e removidos: degradê
de fundo com estrelinhas e colinas, tudo arredondado igual e pílula,
título em Roboto pesada com sombra, selo pílula centrado, nomes de
área em caixa alta, ícones genéricos de brilho e paleta, cantos
gigantes em modais. Identidade nova, linguagem de missal e ficha:
fundo chapado tingido pela cor do tempo com grão fino de papel, arco
fino único e linha do horizonte, título serifado ShemaSerif sem
sombra, card quase reto com lombada na cor do tempo e filete
interno, botão reto com sombra dura curta e resposta ao toque, selo
retangular, cabeçalho com filete do missal, home alinhada à esquerda.
Funções intactas. Prints antes/depois em prints-identidade/.

### 2026-12-20 — Muse (1.9.0 local, sem push)

Segunda passada visual: Cainã disse que a 1.8.0 ainda tinha cara de
IA, citando a lombada lateral do card. Fora lombada, filete interno,
sombra dura, arco decorativo, motivo no fundo, grade de caixas
coloridas, selo pílula e ícone Material arredondado. Home vira índice
editorial: linhas com filete, nome serifado grande e ícone vetorial
próprio de cada área (lib/icones_areas.dart). Direção dele: cores
mais vibrantes sobre a base escura, cor do tempo bem presente no
nome, no botão e no ícone, sem gradiente genérico. Ilustrações
tratadas em duotone profundo (assets/capas, script em
prints-identidade2/tratar-capas.py) para combinarem com a noite.
Na mesma versão, pedido dele: mural, festival, ranking, desafio e
álbum fora da navegação por enquanto (areasVisiveis: Liturgia,
Preparação, Cantos; roteiro da sala idem). Código preservado para
voltarem. Prints antes/depois em prints-identidade2/.

## 2026-12-20 — Shemá 2.0.0 (Muse, local, sem push)
Cainã rejeitou a revisão editorial 1.8/1.9 ("ficou horrível") e pediu o visual anterior com revisões: sem imagens de fundo, tudo vetorizado, barras de navegação superior e inferior flutuantes, páginas principais no menu e gesto lateral trocando de página. Home virou casca PageView (Início, Liturgia, Preparação, Cantos, Bíblia); mural/festival/ranking/desafio/álbum continuam fora. Arte do roteiro recalculada pelo espaço real: 14 partes cabem inteiras na tela e na imagem, sem corte. Marca completa em lib/marca.dart (sol nascente no arco: símbolo, wordmark, logo, horizontal, ícone, selo, mono), prints para aprovação em ~/workspace/shema-apk/prints-v200/. Capas saíram dos assets do pacote. Analyze limpo, 129/129 testes.

## 2026-12-20 — Shemá 2.1.0 (Muse, local, sem push, prints para aprovação)
Revisão do Cainã sobre a 2.0.0: topo sem barra (avatar, logo, cor do tempo, sala e som flutuando cada um por si, sobre o fundo vetorial em tela cheia); barra inferior fina só com ícones exclusivos novos (lib/icones_principais.dart: lecionário com chama, ficha, pauta, Bíblia com fita); marca refeita do zero (lib/marca.dart: chama tripla/shin sobre o livro aberto, wordmark "shemá" minúsculo serifado com á na cor do tempo; símbolo, logo, horizontal, ícone, selo, mono); página inicial é a Liturgia Diária, sem página Início (sala acessível pelo elemento flutuante de QR; gesto lateral entre Liturgia, Preparação, Cantos e Bíblia); Liturgia sem as 4 páginas — tocar na página do dia entra na liturgia em si, página única com leituras, salmo/antífonas, reflexão/propósito e ações. Arte do roteiro enxuta: sem marca, sem ícones de som/música, sem tempo litúrgico; título "Celebração DD/MM" com a data real, tema, cards em duas colunas só com o número. Prints em ~/workspace/shema-apk/prints-v210/ (harness tool/prints_v210_test.dart), olhados e corrigidos (faixa preta do topo, prints no meio da transição, duplicação da marca na abertura, refrão vazio). Analyze limpo, 131/131 testes. Aguardando aprovação dele pelos prints antes do push. Release sugerida: Shema-Version: 2.1.0+16; Shema-Novidades: Liturgia na abertura; Marca nova; Arte do roteiro em duas colunas.

## 2026-12-20 — Shemá 2.2.0 (Muse, local, sem push, prints para aprovação)
Relato do Cainã com ficha exemplo: escaneamento não ficou bom; ele não quer tirar foto, quer o app escaneando enquanto grava, reconstruindo a ficha digitalmente e transcrevendo sem as notas; e a página principal de Cantos deve mostrar os cantos, com gravar dentro de cada canto. Escaneamento contínuo: análise do fluxo ~5x/s (detecção por saturação V>125 e S<0,10 — validado na foto real dele, Otsu em luminância quebra no tecido claro; área, estabilidade, nitidez, brilho), estado na tela (Procurando/Segura firme/Quase/Escaneando) e captura automática após 6 quadros bons, sem apertar botão. Reconstrução: perspectiva preservando a razão da ficha (~1,02, não A4), normalização de iluminação (papel branco, tinta forte), acordes vermelhos removidos da imagem por vermelhidade R-max(G,B) com cabeçalho isento (título vermelho fica), OCR na versão sem vermelho, por coluna com divisória detectada no vale da projeção (real ~0,459), limpeza de acordes no texto como segunda rede, revisão editável. Ficha e texto só no celular. Cantos: principal virou o catálogo do Caminho (nomes exatos, cor por etapa, filtro, paginação); dentro de cada canto: Gravar (nome fixo), gravações daquele canto, escanear ficha, letra oficial, app Ressuscitou; escolha na Preparação intacta. Prints em ~/workspace/shema-apk/prints-v220/. Release sugerida: Shema-Version: 2.2.0+17; Shema-Novidades: Escaneamento automático da ficha; Ficha reconstruída com as notas; Cantos com gravar dentro de cada canto.

Ajuste do Cainã ainda na 2.2.0 (2026-12-20): na reconstrução digital da ficha as notas/acordes vermelhos ficam; só a transcrição sai sem notas. A remoção do vermelho por vermelhidade virou só entrada interna do OCR (nunca mostrada nem guardada), e a limpeza de acordes no texto segue como segunda rede. Prints em ~/workspace/shema-apk/prints-v220-notas/.

Ajuste do Cainã ainda na 2.2.0 (2026-12-20): a transcrição da ficha traz só o texto do canto, os versos como um poema — sem notas e sem as indicações S./A. Título e referência ficam como cabeçalho, separados dos versos; a indicação sai do texto mas continua marcando a estrofe nova (linha em branco); quebras de linha da ficha preservadas como versos, só palavra hifenizada rejuntada; artigo "A" e abreviatura dentro do verso preservados. Referência estreita centrada não cai mais na coluna da direita na ordenação. Prints em ~/workspace/shema-apk/prints-v220-poema/ (harness tool/prints_v220_poema_test.dart), ficha sintética com texto genérico.

## 2026-12-20 — Shemá 2.3.0 (Muse, local, sem push, prints para aprovação)
Correção do Cainã sobre a 2.2.0: o app não estava reconstruindo digitalmente, só gravando uma foto tratada da ficha. Ele quer o escaneamento como está, depois análise visual e uma versão digital de verdade, redesenhada em código. Novo lib/ficha_digital.dart: modelo estruturado (título, referência, página, duas colunas, blocos, versos, indicações S./A., notas vermelhas ancoradas na fração do verso, refrão em destaque), análise dos elementos visuais, JSON versionado, revisão estruturada (colunas editáveis com notas entre colchetes), poema derivado e FichaDigitalView desenhando a folha quase quadrada em código, papel na cor da etapa clareado, escala medida com TextPainter sem corte e zoom. Análise visual em lib/ficha_canto.dart: duas leituras ML Kit por região (cabeçalho + colunas) — sem vermelho para título/referência/versos e só vermelho isolado (isolarVermelhoImagem) para as notas nas posições, com elementos/palavras, caixas e confiança. Revisão antes de guardar mostra a ficha digital redesenhada, foto só no botão Ver foto, editor estruturado e transcrição-poema editável (só versos, sem notas e sem S./A.); poema editado atualiza os versos preservando notas/indicações. Guardar grava JSON + poema e apaga a foto antiga; ficha antiga só com foto continua exibível como reserva. Tela da ficha deitada com folha à esquerda e botões à direita. Prints sintéticos olhados em ~/workspace/shema-apk/prints-v230/ (harness tool/prints_v230_test.dart). Release sugerida: Shema-Version: 2.3.0+18; Shema-Novidades: Ficha digital redesenhada; Notas nas posições; Revisão antes de guardar.

## 2026-12-20 — Shemá 2.4.0 (Muse, local, sem push, prints para aprovação)
Aprovação do Cainã da 2.3.0 com evolução: escaneamento mais automático e detalhista, sem ele analisar/corrigir texto; aproximar a câmera e passar coluna por coluna enquanto o app coleta, monta, confere e indica onde falta clareza. Novo lib/ficha_fusao.dart: fusão de múltiplas leituras por votação (normalização pt-BR, confiança fundida, divergências), clareza por região (confiança, concordância, nitidez, brilho, cobertura; clara/quase/falta clareza com motivo e ação), plano guiado (cabeçalho -> esquerda -> direita, região clara nunca repassa) e conferência estrutural (título, referência, colunas, acordes plausíveis, duplicados/quebrados, linhas suspeitas). Câmera guiada em lib/camera_ficha.dart: etapas ficha inteira -> cabeçalho -> coluna esquerda -> coluna direita, moldura por região, AnalisadorRegiao (papel enchendo a moldura, tinta, nitidez, brilho, estabilidade por diferença de quadros), captura automática por etapa, conferência entre etapas sem sair da câmera, selos de clareza Título/Esquerda/Direita, miniatura da ficha digital montando ao vivo, repassar só onde falta clareza (máx. 2 repetições por região) e "Terminar aqui" como saída. SessaoEscaneamentoFicha em lib/ficha_canto.dart: leitura por captura (sem vermelho + só vermelho, confiança por linha agora guardada em LinhaFichaOcr), geometria medida da ficha inteira (divisória/fim do cabeçalho) mapeando aproximações, votos por região, montagem progressiva e resultado final fundido; revisão abre pronta com mapa de clareza, editor só como reserva. Galeria e fluxo antigo preservados. Prints sintéticos olhados em ~/workspace/shema-apk/prints-v240/ (harness tool/prints_v240_test.dart), correções de sobreposição aplicadas e recapturadas. Analyze limpo, 178/178 testes. Release sugerida: Shema-Version: 2.4.0+19; Shema-Novidades: Escaneamento guiado por colunas; Fusão de leituras; Clareza por região.

## 2026-12-20 — Shemá 2.5.0 (Muse, local, sem push, prints para aprovação)
Falha real do escaneamento guiado no aparelho do Cainã (ficha física + print do resultado: título misturado com versos, colunas contaminadas, poema quebrado, Direita verde e Título/Esquerda amarelos avançando). Causa raiz: a moldura nunca era recortada da foto — a captura inteira ia ao OCR, o close-up era redividido em cabeçalho+colunas como se fosse a ficha inteira, tudo era atribuído à região da etapa com caixas espremidas no retângulo presumido, captura que pedia repasse já tinha votado, após 3 tentativas aceitava mesmo assim, clareza media legibilidade (cobertura saturava com excesso) e a montagem jogava as linhas num bolo redividido por posição. Correção em três frentes: (1) câmera recorta a moldura da foto (recorteMolduraNaFoto invertendo o cover da prévia), AnalisadorRegiao com identidade (duas colunas no quadro ou versos no título reprovam ao vivo com instrução específica), sem teto de tentativas, selo verde só >=0,80, retrato travado na tela da câmera, moldura de coluna mais alta; (2) sessão lê o recorte como região única (sem redividir), valida contaminação contra a referência da ficha inteira antes de registrar (cabeçalho com versos/marcadores/>4 linhas rejeita; coluna com duas colunas, título+referência, linhas da outra coluna, excesso ou corte rejeita) e captura rejeitada não vota; geometria global só a ficha inteira atualiza; ficha inteira sem as duas colunas repassa; só região clara avança; montagem por origem (cabeçalho só título/referência/página, cada coluna só na sua) e poema derivado da ficha digital; (3) clareza honesta: cobertura só de linhas úteis contra a contagem real da ficha, excesso/fragmentos/suspeitas/cabeçalho inválido/colunas espelhadas com teto, clara só com pontuação>=0,82 + concordância/confiança/cobertura mínimas + leitura aproximada da própria região. O teste antigo que codificava o bug (aproximação devolvendo a ficha inteira e esperando sucesso) virou teste de rejeição sem voto. Prints sintéticos olhados em ~/workspace/shema-apk/prints-v250/ (harness tool/prints_v250_test.dart). Analyze limpo, 196/196 testes. Release sugerida: Shema-Version: 2.5.0+20; Shema-Novidades: Ficha sem misturar; Só uma coluna por vez; Clareza de verdade.
Complemento da 2.5.0 a partir da análise empírica da foto real (fundo vermelho escuro, luz quente, papel RGB ~196,176,161, saturação mediana 0,174, vermelhidade do papel ~29): reconstrução com iluminação por canal neutralizando o tom quente, limiar de vermelhidade adaptativo com trava de sanidade (máscara acima de 8% do corpo não apaga nada), detecção de cantos tentando saturação estrita e depois relaxada para papel quente, título vermelho agrupado palavra a palavra numa linha só antes de votar e linha vista uma vez só entre 2+ leituras só monta com confiança >=0,85. Teste sintético de luz quente travando papel neutralizado, verso preservado e nota removida.

## 2026-12-20 — Shemá 2.6.0 (Muse, local, sem push, prints para aprovação)
Pedido do Cainã a partir da captura no aparelho: fundo como textura de dentro de uma caverna, conferência página por página com prints corrigindo botões sobrepostos e tirar da página de cada canto os botões para o Ressuscitou e para o site. Fundo novo vetorizado em código (lib/theme.dart): interior de caverna/gruta facetada na cor do tempo litúrgico — boca irregular em camadas, estratos, facetas, estalactites/estalagmites nos cantos, grão mineral e fissuras determinísticos, centro calmo para leitura, sem imagem de fundo e sem o motivo de velas no rodapé. Causa do botão Entrar na liturgia sobre a barra inferior: a casca substituía o padding do MediaQuery e apagava os insets reais do Android; agora soma status/navegação reais ao respiro das barras flutuantes. Conferência com harness tool/prints_v260_test.dart (42 prints, 390×844 e 844×390, insets de aparelho, assert geométrico do botão acima da barra): corrigidos overflows/sobreposições deitado em Preparação, Cantos, Bíblia, História do santo, Perfil, Personagem, Créditos, Parte, Temão, página do canto, Gravar canto, Criar/Entrar sala e Arte do roteiro (14 partes); grades de livros/capítulos/escolher leitura pela caixa real; QR do roteiro e da sala pelo espaço; câmera da ficha com chips/rodapé ancorados nos insets; diálogos roláveis; símbolo da tela inteira sem sobrepor o título da História. Página do canto sem Letra oficial/App Ressuscitou (URLs órfãs removidas; nome do canto e créditos de fonte preservados). Prints olhados em ~/workspace/shema-apk/prints-v260/ (montagens 1–5). Lacunas honestas: lobby/QR da sala em uso, câmera guiada/revisão da ficha, Bíblia leitura/busca/marcações, datas/editor e atualização/tour não entraram neste harness; ficha nos prints ainda em carregamento e scanner da sala sem câmera no harness. Release sugerida: Shema-Version: 2.6.0+21; Shema-Novidades: Fundo de caverna; Botões sem sobreposição; Canto sem sair do app.

## 2026-12-20 — Shemá 2.7.0 (Muse, local, sem push, prints para aprovação)
Revisão do Cainã sobre a 2.6.0: tirar as bordas de botões e cards, sensação flutuante de verdade, com sombra e transparência parecendo vidro. Sistema de vidro em lib/theme.dart (Vidro com desfoque da caverna atrás, decoracaoVidro em degradê translúcido com brilho, sombrasFlutuantes macias com halo na cor da peça); ShemaCard, BotaoPrincipal, Cabecalho, Selo, medalhões, elementos flutuantes do topo, barra inferior, chips, folhas, diálogos, campos, botões secundários (OutlinedButton fora), câmera da ficha, Bíblia, arte do roteiro e QR sem nenhuma borda visível — só resta o anel do selo da marca, que é logo. Seleção/hoje/estado sem anel: preenchimento vivo, check/ponto e brilho colorido. Fundo de caverna, cores vibrantes, cor do tempo e legibilidade mantidos (peça clara mais opaca). Prints página por página em ~/workspace/shema-apk/prints-v270/ (46 prints, montagens 1–6, harness tool/prints_v270_test.dart), olhados um a um. flutter analyze limpo, 197/197 testes. Release sugerida: Shema-Version: 2.7.0+22; Shema-Novidades: Vidro flutuante sem bordas; Sombra e transparência; Caverna por trás dos cards.

## 2026-12-20 — Shemá 2.8.0 (Muse, local, sem push, prints para aprovação)
Relato do Cainã na 2.7.0 no aparelho: lento, animação travando ao trocar de página e escaneamento ainda não funcionando bem. Desempenho: desfoque de vidro só onde conteúdo passa atrás (topo, barra inferior, cabeçalhos), cards com gradiente translúcido e sombra; páginas principais pré-construídas fora do gesto e reusadas; Bíblia lida em isolate já na abertura; caverna com desenho agrupado; avatar em camada própria. Medições no harness tool/perf_medicao_test.dart: filtros vivos 29→9, área desfocada 1,30×→0,21× tela, quadros do gesto sem picos de 120–307ms. Escaneamento: clareza alcançável sem aceitar leitura ruim (confiança ausente neutra, concordância entre quem viu a linha, cabeçalho com página clareia, linha/nota só da aproximação ficam), papel/tinta relativos à luz (sombra não bloqueia), recorte/reconstrução em isolate, stream contínuo, recado de rejeição visível por 7s, diagnóstico interno da sessão. Prints em ~/workspace/shema-apk/prints-v280/. flutter analyze limpo, 202/202 testes. Release sugerida: Shema-Version: 2.8.0+23; Shema-Novidades: Troca de página lisa; Escaneamento que clareia; Ficha sem misturar.

## 2026-12-20 — Shemá 2.9.0 (Muse, local, sem push, prints para aprovação)
Decisão do Cainã: o escaneamento guiado continua não passando da coluna esquerda no aparelho; por enquanto voltar ao jeito anterior, só escanear e tratar a imagem, deixando a própria foto da ficha bem tratada, certinha e legível. Fluxo principal agora é uma captura só da ficha inteira na câmera do Shemá (automática quando firme/nítida ou botão manual maior, com dica após 8s), ajuste manual dos cantos, recorte em perspectiva, endireitamento, normalização de luz por canal, nitidez e JPEG qualidade 94 com lado maior até 2400px, tudo em isolate e sem calcular versão de OCR. Conferência mostra a foto tratada grande com zoom, Ajustar cantos e Salvar minha ficha; tela da ficha mostra a foto guardada com zoom, Escanear de novo/Galeria/Apagar, sem Ler o texto nem Editar ficha. Escaneamento novo grava a foto e apaga JSON digital antigo; ficha digital antiga sem foto continua visível até escanear de novo. Código guiado/OCR/digital fica fora do caminho principal. Prints sintéticos olhados em ~/workspace/shema-apk/prints-v290/ (harness tool/prints_v290_test.dart): escanear, ajustar cantos, conferir em pé/deitado, ficha guardada e câmera da ficha inteira. Release sugerida: Shema-Version: 2.9.0+24; Shema-Novidades: Escaneamento simples da ficha; Foto tratada e legível; Sem travar em colunas.

## 2026-12-21 — Shemá 2.10.0 (Muse, local, sem push, prints para aprovação)
Pedido do Cainã: avatares no estilo dos que o Muse gera e vozes no app, orações em português e latim e terço guiado completo. Nova quinta página principal **Orações** entre Cantos e Bíblia (Liturgia continua abrindo; gesto lateral e barra inferior fina com cinco ícones exclusivos; ícone novo de contas do terço com cruz). Catálogo paginado sem rolagem com 12 orações tradicionais em português e latim: Pai Nosso, Ave Maria, Glória, Credo, Salve Rainha, Anjo de Deus, Vinde Espírito Santo, Alma de Cristo, Lembrai-vos, Ato de contrição, Sinal da cruz e Ó meu Jesus. Em pé alterna Português/Latim; deitado mostra os dois lado a lado; oração longa é dividida em partes legíveis entre frases/cláusulas, sem rolagem e sem perder texto. Terço guiado completo com 85 passos: sinal da cruz, oferecimento, Credo, Pai Nosso, três Ave Marias, Glória, cinco dezenas com anúncio do mistério/referência/fruto, Pai Nosso, 10 Ave Marias, Glória e Ó meu Jesus, agradecimento, Salve Rainha, intenções do Papa e sinal da cruz; mistérios do dia pela semana e escolha dos quatro conjuntos, português/latim durante a oração, contas da dezena, conta grande do Pai Nosso, cruz, progresso, avanço no toque, voltar conta e continuar de onde parou. Vozes de leitura locais pelo TextToSpeech do aparelho (MethodChannel Android, sem servidor e sem enviar texto para fora): perfis Serena, Forte, Clara e Jovem com tom/ritmo próprios, escolha de voz instalada com nomes amigáveis (Português 1, Italiano 1), ouvir/parar nas orações e voz automática opcional no terço; para latim prefere voz latina e depois italiana/espanhola. Avatares vetoriais originais em código, só referência de linguagem e sem copiar obra do Kiko: novos personagens Peregrina, Nova Eva, Profeta e Guardião, acessórios terço/vela/livro/estrela e molduras arco/contas do terço; editor sem rolagem com 16 personagens. Vidro flutuante sem bordas, caverna, sem letrinha miúda e sem loja/moedas mantidos. Prints olhados um a um em ~/workspace/shema-apk/prints-v2100/ (13 prints, harness tool/prints_v2100_test.dart), com correções de grade cortada, Credo deitado, contas/cruz, nomes técnicos das vozes e perfil deitado. flutter analyze limpo, 213/213 testes. Limitações honestas: voz real, vozes instaladas no aparelho, pronúncia do latim e ponte TTS nativa ainda sem teste no Samsung; tentativa local de compilar Kotlin parou no download do Gradle por SSL, então o CI precisa confirmar a compilação Android. Release sugerida: Shema-Version: 2.10.0+25; Shema-Novidades: Orações em português e latim; Terço guiado completo; Vozes de leitura e novos personagens.

## 2026-12-21 — Shemá 2.11.0 (Muse, local, sem push, prints para aprovação)
Correção do Cainã sobre a 2.10.0: ele não queria novos personagens vetoriais, queria avatares vivos como os da conversa com o Muse, com a mesma qualidade, e o mesmo para as vozes; aprovou testar a aproximação. Avatares: oito retratos gerados originais em estilo ícone 2D dourado (Peregrina, Nova Eva, Profeta, Salmista, Guardião, Anjo, Irmã, Irmão) em assets/avatares/*.webp (~520 KB), em arco com brilho na cor escolhida, moldura e selo de acessório, movimento vivo (respiração, flutuação, inclinação, faíscas orbitando) em camada própria; editor virou Meu avatar com abas Avatar/Cor/Acessório/Moldura; personagens antigos mapeiam para o vivo mais próximo. Vozes gravadas: 12 orações em português em duas vozes de alta qualidade (Serena feminina grave e calorosa, Forte masculina grave e calorosa), Opus 36k mono em assets/audio/oracoes/ (~2,8 MB), tocadas nas orações e nos passos do terço (PassoTerco.oracaoId); latim e Clara/Jovem seguem na voz do aparelho. Pedidos acrescentados: teste de estilo profissional e minimalista aplicado só em Cantos/Bíblia/Documentos (lista limpa, um acento de cor, sem excesso), aguardando aprovação dele antes de aplicar em tudo; Cantos com rolagem, todos os 242 na mesma página com filtro de etapa; menu da Bíblia com rolagem dividido em Antigo Testamento (46) e Novo Testamento (27); Documentos da Igreja (Orações → ícone de livro) com 19 documentos em Catecismo/Código/Encíclicas/Cartas Apostólicas/Concílio, fonte oficial vatican.va registrada e resumo factual, sem botão de link externo. Direitos: textos completos são da Libreria Editrice Vaticana; nenhum texto completo embutido nesta versão por não ser seguro em repositório público sem licença — a tela de cada documento diz isso e o catálogo está pronto para receber o texto integral com licença. Prints olhados em ~/workspace/shema-apk/prints-v2110/ (10 prints, harness tool/prints_v2110_test.dart). Release sugerida: Shema-Version: 2.11.0+26; Shema-Novidades: Avatares vivos; Vozes gravadas nas orações; Cantos e Bíblia com rolagem; Documentos da Igreja.

## 2026-12-21 — Shemá 2.11.0 aprovada sem Documentos (Muse, local, sem push)
Cainã aprovou a 2.11.0+26 sem a página de Documentos: ele só quer documentos se forem completos, e sem licença da Libreria Editrice Vaticana os textos integrais não entram. Removidos página de Documentos, ícone de livro das Orações, página do tour, catálogo/telas/testes de documentos; mantidos avatares vivos, vozes gravadas, Cantos e Bíblia com rolagem, teste de estilo em Cantos/Bíblia, orações português/latim e terço guiado. Release sugerida: Shema-Version: 2.11.0+26; Shema-Novidades: Avatares vivos; Vozes gravadas nas orações; Cantos e Bíblia com rolagem.

## 2026-12-21 — Shemá 2.12.0 (Muse, local, sem push, prints para aprovação)
Pedido do Cainã (02:19–02:22): comentários da Bíblia ligados aos versículos — tocar no versículo que está lendo e ver o comentário para se aprofundar/entender; relacionar os cantos às leituras, pois muitos cantos têm a citação de onde foram tirados; na Bíblia, iconezinho no versículo com comentário e outro no versículo com canto, para ver enquanto lê e tocar para abrir. Feito: (1) `lib/comentarios_biblia.dart` — estrutura por livro/capítulo/faixa com autor e fonte; primeira leva nos quatro Evangelhos: 145 comentários (Mt 40, Mc 25, Lc 40, Jo 40) cobrindo 1.243 versículos das passagens centrais, redação própria do Shemá fiel à tradição, assinada "Comentário do Shemá" na folha — nada copiado de obra protegida, nada atribuído a santo/Padre sem fonte; estrutura pronta para expandir livro a livro e receber patrísticos de domínio público com fonte em CREDITOS.md. (2) `lib/cantos_biblia.dart` — 112 dos 242 cantos ligados à passagem (116 ligações), só citações conhecidas/conferíveis pelo título ou pela passagem que o canto canta (Magnificat Lc 1,46-55, Shemá Israel Dt 6,4-9, Sl 23...); canto sem citação segura fica sem ligação até a ficha confirmar; página do canto mostra a citação em chip de vidro e tocar abre a Bíblia já no versículo. (3) Na leitura (`lib/screens_biblia.dart`): chama dourada sobre o livro aberto = comentário, nota azul = canto, vetor próprio em `lib/icones_versiculo.dart`, no fim do versículo e tocáveis; tocar no versículo ou no ícone abre a mesma folha de sempre, agora com o card do comentário e os cantos da passagem (tocar abre a página do canto completa, com Gravar — a store passou a ir até a leitura) acima das cores/ações de marcação, que seguem intactas; folha rola em vez de encolher. Capítulo montado inteiro (coluna, não lista preguiçosa) para abrir já no versículo de busca/marcações/canto rolar até ele de verdade. Tour ganhou a página "Comentários e cantos na Bíblia". Prints olhados um a um em ~/workspace/shema-apk/prints-v2120/ (10 prints, harness tool/prints_v2120_test.dart; corrigidos ícones órfãos no fim da linha, folha vazando o texto de trás e página do canto sem Gravar). flutter analyze limpo, 226/226 testes (8 novos em test/comentarios_cantos_test.dart conferindo faixas contra a Bíblia real e nomes exatos do catálogo; 2 testes antigos da Bíblia ajustados à coluna inteira). Limitações honestas: comentários só nos Evangelhos e só nas passagens centrais (fora delas o versículo não tem chama — é a primeira leva); 130 cantos ainda sem citação ligada; nada testado em aparelho real. Release sugerida: Shema-Version: 2.12.0+27; Shema-Novidades: Comentários nos versículos; Cantos ligados às passagens; Ícones na leitura da Bíblia.

## 2026-12-21 — Teste de estilo limpo (Muse, local, sem push, prints para aprovação)
Pedido do Cainã (02:48): testar versão do design mais minimalista e limpa, fundo limpo como Muse/ChatGPT/Instagram, mantendo estrutura e elementos, sem texturas de fundo. Implementado como chave `estiloLimpoAtivo` em lib/theme.dart, **desligada por padrão** — o visual aprovado (caverna + vidro flutuante) continua sendo o do app, nada foi apagado. Ligada, ela troca só a superfície: fundo chapado #0A0A0B sem textura, cards/barras/cabeçalho planos neutros #17171A com fio de borda branco 8%, sem degradê nem halo colorido, sombra neutra curta, título sem sombra; vidro leve (translúcido + desfoque) só onde o conteúdo passa por trás (topo, barra inferior, cabeçalho); cores vivas, cor do tempo litúrgico, avatar vivo, ícones exclusivos, estrutura e elementos intactos, sem letrinha miúda nova. Só o harness tool/prints_estilo_limpo_test.dart liga a chave. Prints olhados um a um em ~/workspace/shema-apk/prints-estilo-limpo/ (00 comparação atual, 01 Liturgia, 02 Preparação, 03 Cantos, 04 Orações, 05 Bíblia, 06 Perfil, 07 Liturgia deitado, 08 Cantos deitado). Correção colateral: estado vazio da Preparação estourava deitado na página vizinha pré-construída (símbolo+texto > área útil); agora escala para caber (FittedBox em _Vazio, lib/screens_areas.dart). flutter analyze limpo; harness de prints passa. Suíte completa no momento: 220 passam e 6 falham em biblia_marcacoes/comentarios_cantos, da frente paralela de comentários 2.13.0 em andamento — não é do estilo limpo (chave desligada nos testes). Se o Cainã aprovar, o próximo passo é ligar a chave como preferência na casca/perfil; se rejeitar, apagar a chave e o harness sem tocar no resto.

## 2026-12-21 — Estilo limpo aprovado com ajustes (Muse, local, sem push, prints para aprovação)
Cainã aprovou o teste de estilo limpo com ajustes: pode ter textura de caverna, mas bem mais suave e escura, nessa tonalidade escura; barra inferior flutuante com transparência e listas (Cantos, livros da Bíblia) passando por baixo dela; no topo, logo ao meio e elementos flutuantes distribuídos simetricamente nas duas extremidades. Acrescentou: o app inteiro simétrico, textos justificados e elementos centralizados. Aplicado: `estiloLimpoAtivo` ligado por padrão (é o visual do app); FundoShema desenha a mesma caverna em modo suave (pedra/luz puxadas para o quase preto #0A0A0B, força de textura ~1/3); Vidro translúcido mais transparente onde o conteúdo passa atrás (alpha 0,72 + desfoque); casca não reserva mais respiro embaixo — conteúdo rola sob a barra e cada página reserva `folgaBarraInferior` (84) dentro da lista/coluna (Cantos e Bíblia com folga no fim da lista, contagem de cantos virou rodapé da lista; Liturgia/Preparação/Orações com botão/paginação acima da barra); topo simétrico 2–logo–2 (avatar + cor do tempo à esquerda, logo Shemá ao centro, sala + som à direita); Cabecalho simétrico com título ao centro e voltar/ação nas extremidades com largura mínima igual; textos longos justificados (versículos da Bíblia, comentário da folha, linhas da Liturgia, texto da oração, história do santo); títulos de seção centrados (Antigo/Novo Testamento, Leituras). Prints olhados um a um em ~/workspace/shema-apk/prints-estilo-aprovado/ (harness tool/prints_estilo_aprovado_test.dart, incl. Cantos/Bíblia rolando sob a barra e leitura justificada). flutter analyze limpo. Testes: suíte fora biblia_marcacoes/comentarios_cantos passa (197/197 após ajustar a expectativa do card do roteiro à cor chapada do estilo limpo); biblia_marcacoes (3) e comentarios_cantos (3) seguem falhando da frente paralela de comentários 2.13.0 em andamento no mesmo clone — não mexer nela. Sem push; aguardando aprovação dele pelos prints.

## 2026-12-21 — Shemá 2.13.0 comentários segunda leva (Muse, local, sem push, prints para aprovação)
Pedido do Cainã (02:45): continuar adicionando comentários, nunca fugindo da doutrina católica, liberando o máximo de agentes. Dez frentes em paralelo, cada uma num arquivo separado em ~/workspace/shema-pesquisa/comentarios-v2130/ para não conflitar no clone: Atos 36, Romanos 32, 1-2 Coríntios 36, Gálatas–Colossenses 36, Tessalonicenses–Filemom 30, Hebreus e cartas católicas 38, Apocalipse 32, Gênesis 36, Êxodo 32, Salmos centrais 40 — 348 novos comentários de redação própria, fiéis à tradição, sem copiar obra protegida e sem atribuições a santos/Padres, faixas conferidas contra a Bíblia embutida. Integrados em lib/comentarios_biblia.dart em ordem canônica: total 493 comentários em 30 livros, cobrindo 3.889 versículos distintos (antes: 145 nos Evangelhos, 1.243 versículos). Todo o Novo Testamento agora tem comentário nas passagens centrais; no Antigo, Gênesis, Êxodo e 40 salmos. Versão 2.13.0+28. flutter analyze limpo, 226/226 testes. Prints olhados em ~/workspace/shema-apk/prints-v2130/ (Gênesis 1 com chamas, folha de At 2,42, Salmo 23 com comentário e canto, folha deitada). Limitações honestas: passagens centrais, não cada versículo da Bíblia inteira; próximos livros do Antigo Testamento (Levítico em diante, profetas, sapienciais) ficam para as próximas levas; nada testado em aparelho real. Release sugerida: Shema-Version: 2.13.0+28; Shema-Novidades: Comentários em todo o Novo Testamento; Gênesis, Êxodo e Salmos comentados; 493 comentários nos versículos.

## 2026-12-21 — Shemá 2.14.0 comentários terceira leva (Muse, local, sem push, prints para aprovação)
Cainã aprovou a 2.13.0 e pediu continuar os comentários, nunca fugindo da doutrina católica, máximo de agentes. Dez frentes em paralelo, cada uma num arquivo em ~/workspace/shema-pesquisa/comentarios-v2140/: Levítico/Números/Deuteronômio 34, Josué/Juízes/Rute 33, 1-2 Samuel 34, 1-2 Reis 34, Crônicas/Esdras/Neemias 32, Tobias/Judite/Ester/Macabeus 34, Jó/Provérbios/Eclesiastes/Cântico 36, Sabedoria/Eclesiástico/+12 Salmos 36, Isaías/Jeremias/Lamentações/Baruc 38, Ezequiel/Daniel/profetas menores 41 — 352 novos comentários de redação própria, fiéis à tradição, sem copiar obra protegida nem atribuir frases a santos/Padres. Integrados em lib/comentarios_biblia.dart em ordem canônica, sem sobreposição: total 845 comentários nos 73 livros, cobrindo 5.574 versículos distintos (antes 493 em 30 livros, 3.889 versículos). Ajuste de numeração: Br 3,32-38 virou 3,32-37 (Bíblia embutida tem 37 versículos no capítulo). Versão 2.14.0+29. Prints em ~/workspace/shema-apk/prints-v2140/ (Dt 6 Shemá com chama+nota, folha Is 53 com comentário e canto, Ez 37, folha deitada). Limitações honestas: passagens centrais de cada livro, não cada versículo; aprofundamento continua nas próximas levas; nada testado em aparelho real. Release sugerida: Shema-Version: 2.14.0+29; Shema-Novidades: Comentários nos 73 livros da Bíblia; Antigo Testamento comentado; 845 comentários nos versículos.

## 2026-12-21 — Shemá 2.15.0 seleção de versículos (Muse, local, sem push, prints para aprovação)
Pedido do Cainã (09:06): poder selecionar mais de um versículo, uma leitura completa por exemplo, e ver os comentários de todos juntos. Na leitura (lib/screens_biblia.dart, mesma tela do capítulo da Bíblia e da leitura da Liturgia): segurar num versículo começa a seleção da faixa, tocar noutro estende a faixa contínua até ele (para cima ou para baixo), versículos da faixa acendem dourados juntos mantendo chama/nota; barra simétrica embaixo com a referência e a contagem ao centro (Lucas 1,39-55 · 2 comentários), X para cancelar, Tudo para pegar a leitura inteira de uma vez e Comentários como ação principal — durante a seleção ela substitui os botões de capítulo. A folha da faixa mostra os comentários de todos os versículos juntos, na ordem da leitura e sem repetir o comentário que cobre vários versículos, mais os cantos nascidos da passagem (tocar abre a página do canto); faixa sem comentário diz isso numa linha só. Funções novas comentariosDaSelecao (lib/comentarios_biblia.dart) e cantosDaSelecao (lib/cantos_biblia.dart), referência da faixa atravessando capítulos (Lucas 1,46–2,7). Tour ganhou a página "Selecionar a leitura inteira". Versão 2.15.0+30. Prints olhados um a um em ~/workspace/shema-apk/prints-v2150/ (7 prints, harness tool/prints_v2150_test.dart: seleção começando, faixa 39-55, folha com os dois comentários em ordem, leitura inteira, seleção na leitura da Liturgia, faixa e folha deitados; corrigidos barra apertando o centro e versículo curto aceso encolhendo a largura). flutter analyze limpo, 232/232 testes (6 novos em test/selecao_versiculos_test.dart). Limitação honesta: gesto de segurar/estender ainda sem teste no aparelho real. Release sugerida: Shema-Version: 2.15.0+30; Shema-Novidades: Selecionar vários versículos; Comentários da leitura inteira juntos; Tudo de uma vez na Bíblia e na Liturgia.

## 2026-12-21 — Shemá 2.15.1 vozes: parar de verdade (Muse, local, sem push, prints para aprovação)
Relato do Cainã no aparelho (2.15.0): no perfil, ao escutar as vozes, elas não paravam ao clicar em Parar e algumas vozes estavam estranhas. Causa raiz do Parar: cada tela criava uma instância nova de VozLeituraAparelho (getter _voz), então a voz gravada tocava num AudioPlayer e o Parar parava outro. Correção em lib/voz_leitura.dart: tocador gravado único e compartilhado (static), falar para tudo antes de começar (uma voz por vez, gravada e TTS nunca juntas) e geração de leitura — parar invalida qualquer falar ainda em andamento, para nada começar depois do Parar. Em lib/screens_oracoes.dart, trocar de perfil, de voz do aparelho ou de idioma falando para a voz anterior e volta o botão para Ouvir. Vozes estranhas limpas: perfis Clara (tom 1,14) e Jovem (tom 1,28), que distorciam a voz do aparelho, saíram — ficam só Serena e Forte, as gravadas boas; quem tinha Clara/Jovem salvo cai na Serena. Forte no latim (TTS) subiu de tom 0,76 para 0,90, sem voz cavernosa. Lista "Voz do aparelho" agora só mostra português e latim; italiano/espanhol lendo português soava estranho e saiu da escolha. Avatar dos cards de voz maior (104 em pé, 64 deitado) para preencher com dois perfis. Versão 2.15.1+31. Prints olhados em ~/workspace/shema-apk/prints-v2151/ (4 prints, harness tool/prints_v2151_test.dart: vozes só Serena/Forte sem Italiano, falando com Parar, parou voltando a Ouvir, deitado sem corte; retratos dos avatares não carregam no harness, limitação conhecida). flutter analyze limpo, 232/232 testes (oracoes_test ganhou ouvir→parar de verdade, trocar de perfil falando para, Clara/Jovem fora e tom sem distorção). Limitação honesta: parar no aparelho real ainda sem reteste dele. Release sugerida: Shema-Version: 2.15.1+31; Shema-Novidades: Parar a voz de verdade; Só as vozes boas, Serena e Forte; Uma voz por vez.

## 2026-12-21 — Shemá 2.16.0 terço em volta da tela, com vozes (Muse, local, sem push, prints para aprovação)
Pedido do Cainã (10:10): copiar o terço guiado do Rede Católica como exemplo de estrutura, com estilo próprio do Shemá, mantendo a mesma estrutura de orações e o terço em volta da tela, adicionando vozes (lá não tem). Consulta apenas ao código do Rede Católica (lib/screens/rosary_screen.dart e rosarySteps/rosarySets em prayer_content.dart), sem continuar a evolução dele: a estrutura clássica é sinal da cruz/Credo, Pai Nosso, três Ave Marias, Glória, cinco dezenas com anúncio do mistério/Pai Nosso/10 Ave Marias/Glória/Ó meu Jesus e Salve Rainha — a mesma sequência que passosDoTerco já seguia (85 passos, com oferecimento, agradecimento e intenções do Papa). O que mudou foi a tela: saiu o ovalzinho de 10 contas no topo e entrou o terço físico inteiro desenhado em vetor em volta da tela (lib/screens_oracoes.dart, _TercoVoltaPainter): cordão dourado no perímetro com as 55 contas da volta (conta grande do Pai Nosso e dez pequenas por dezena), medalha com chama embaixo no centro e pendente descendo com três Ave Marias, conta grande e cruz; vão embaixo para o pendente não colar na volta. Conta rezada acende vinho, a atual brilha dourada maior, as que faltam ficam de vidro fosco. Mapa passo→conta em lib/oracoes.dart (contaDoPassoTerco: abertura na cruz/pendente/medalha, dezenas na volta, Glória/Ó meu Jesus na conta grande seguinte, encerramento de volta à medalha, pendente e cruz). Oração no centro, simétrica, dentro das contas; em pé comandos embaixo (voltar, Ouvir · Serena/Forte, contagem, Próxima conta inteira), deitado oração à esquerda e comandos empilhados à direita, sem corte e sem rolagem. Vozes: botão Ouvir nomeia a voz escolhida e para de verdade; início do terço ganhou escolha Serena/Forte (salva no perfil) junto do idioma e da voz automática. Oração longa (Credo, Salve Rainha) entra com letra menor para caber inteira e legível. Tour: página virou "Terço em volta da tela". Versão 2.16.0+32. Prints olhados um a um em ~/workspace/shema-apk/prints-v2160/ (6 prints, harness tool/prints_v2160_test.dart: início com vozes, abertura na cruz, segunda dezena com volta acesa até a conta atual, anúncio do mistério na conta grande, Salve Rainha na medalha com volta inteira acesa, deitado sem corte; corrigidos título sobreposto ao idioma, botão apertado, medalha escondida atrás do botão, card encolhendo e texto da Salve Rainha miúdo). flutter analyze limpo, 234/234 testes (novos: mapa de cada passo para a sua conta e escolha de voz no início). Limitação honesta: nada testado em aparelho real; retrato do avatar não carrega no harness. Release sugerida: Shema-Version: 2.16.0+32; Shema-Novidades: Terço em volta da tela; Contas acendem conforme reza; Vozes Serena e Forte no terço.


## 2026-12-21 — Shemá 2.16.1 (Muse, local, sem push, prints para aprovação)
Correção do Cainã no terço em volta da tela: bolinhas bem visíveis em qualquer estado (Ave Maria marfim/rosa, Pai Nosso sempre azul, medalha dourada, atual com halo); oração sem card de fundo, bem no meio da volta como na entrada da caverna, texto justificado; caverna de fundo mais forte e visível só nesta tela (FundoShema forcaCaverna 1.75, luz e arco de entrada atrás da oração); contas iniciais descendo para baixo em formato de terço (entremeio na base da volta, três Ave Marias, Pai Nosso azul e cruz no centro embaixo); botões fora da volta, embaixo, dos dois lados da cruz (ouvir/voltar/contagem à esquerda, próxima conta à direita; idioma e cabeçalho fora, em cima). Estrutura corrigida conforme ele: depois do Pai Nosso e das três Ave Marias do pendente não há outro Pai Nosso começando as dezenas — depois do entremeio vêm dez Ave Marias de um lado e do outro, e o Pai Nosso fica só entre uma dezena e outra (quatro contas grandes na volta, 54 contas; 84 passos). Conferido na versão mais recente do Rede Católica só para consulta (rosary_sequence.dart/rosary_screen.dart do repositório; a cópia local estava antiga): lá o desenho já trata o entremeio como a quinta conta grande, com quatro Pai-Nossos ao redor do laço. Prints em ~/workspace/shema-apk/prints-v2161/ (harness tool/prints_v2161_test.dart), olhados e corrigidos (texto encostando nas contas de baixo, botão de voz apertado, contas do topo escondidas atrás do cabeçalho no deitado). Release sugerida: Shema-Version: 2.16.1+33; Shema-Novidades: Terço corrigido, contas bem visíveis; Oração no meio da caverna, sem card; Pai Nosso azul entre as dezenas.


## 2026-12-21 — Shemá 2.16.2 terço maior, oração larga (Muse, local, sem push, prints para aprovação)
Ajuste do Cainã sobre a 2.16.1: oração estava estreita demais; filtro de idioma sai do topo e fica embaixo, com os outros botões, para o terço ocupar espaço maior e ficar um pouco maior. Feito em lib/screens_oracoes.dart: cabeçalho só com o título; _SegmentoIdioma ganhou versão compacta e mora nos comandos de baixo, dos lados do pendente/cruz (em pé: idioma e Ouvir à esquerda, voltar/contagem e Próxima conta à direita; deitado: voltar/Ouvir/idioma à esquerda, contagem/Próxima à direita; no fim, idioma com Rezar de novo/Voltar às orações). Volta maior: topo logo abaixo do cabeçalho (132→82 em pé, 76→68 deitado), margem lateral menor (18→15 em pé, 16→13 deitado), contas um pouco maiores (pequena 7,8→8,6 e grande 11,2→12,2 em pé; 6,6→7,2 e 9,6→10,4 deitado), pendente reajustado sem encostar na cruz. Oração bem mais larga dentro da volta (texto de ~234 para ~302 de largura em pé numa tela de 390; deitado ~608), justificada e sem card, com respiro embaixo para oração longa (Credo, Salve Rainha) não encostar nas contas da base/medalha e nome do mistério sem encostar no cordão deitado. Estrutura, contas visíveis, Pai Nosso azul entre as dezenas, caverna forte e vozes Serena/Forte mantidos. Versão 2.16.2+34. Prints olhados um a um em ~/workspace/shema-apk/prints-v2162/ (9 prints, harness tool/prints_v2162_test.dart: início, abertura na cruz, segunda dezena, Pai Nosso azul, mistério, Salve Rainha, deitado, fim e Credo; corrigidos última linha da Salve Rainha nas contas de baixo, mistério no cordão deitado e contagem estourando com fonte larga). flutter analyze limpo, 234/234 testes (oracoes_test confere oração larga, idioma embaixo em pé/deitado e troca para latim no terço). Limitação honesta: nada testado em aparelho real. Release sugerida: Shema-Version: 2.16.2+34; Shema-Novidades: Terço maior em volta da tela; Oração mais larga; Idioma embaixo, com os botões.

## 2026-12-21 — Shemá 2.16.3 terço quadrado no topo, título dourado (Muse, local, sem push, prints para aprovação)
Ajustes do Cainã sobre a 2.16.2: diminuir o card do topo com o título Terço guiado; terço preencher melhor o espaço para cima, aproximando do título, com bordas mais quadradas; conferir bolinhas sobrepostas antes do entremeio; título das orações e fonte do texto mais bonitos, título em dourado com fonte diferente. Feito: Cabecalho ganhou versão compacta (lib/theme.dart, usada nas telas de início e do terço; card de ~64 para ~40 de altura, título 19/17); geometria do terço extraída para geometriaTerco() em lib/screens_oracoes.dart, testável — volta sobe até quase encostar no título (topo 82→56 em pé, 68→52 deitado), margem lateral 12, superelipse bem mais quadrada (expoente 4,2→7, laterais/topo retos e cantos curtos preenchendo a tela). Sobreposição conferida e corrigida: o entremeio virou a 55ª conta do laço (vão da base = um espaçamento de conta, vizinhas da medalha à mesma distância das demais, sem buraco nem conta colada); pendente com passo folgado (24 em pé, 19 deitado — deitado as contas se sobrepunham de verdade) e contas um fio menores, medalha menor, halo e crescimento da conta atual contidos para não invadir as vizinhas. Tipografia nova da oração: serifada do missal ShemaSerif (já embutida/licenciada), título e mistério em dourado claro (mistério em itálico), texto marfim justificado com respiro, um ponto menor por a serifada ser mais larga; Amém final na mesma voz. Deitado, oração um pouco mais baixa para o mistério não encostar nas contas do topo e cruz sem cortar embaixo. Versão 2.16.3+35. Prints olhados um a um em ~/workspace/shema-apk/prints-v2163/ (9 prints, harness tool/prints_v2163_test.dart: início, abertura na cruz, segunda dezena, Pai Nosso azul, mistério, Salve Rainha, deitado, fim e Credo; corrigidos mistério nas contas do topo deitado e cruz no limite inferior). flutter analyze limpo, 235/235 testes (novo teste de geometria: topo alto, bordas quadradas e nenhuma conta sobreposta na volta, antes do entremeio e no pendente, em pé/deitado e tamanhos menores; oracoes_test confere card compacto e fonte serifada dourada). Limitação honesta: nada testado em aparelho real; retrato do avatar não carrega no harness de prints. Release sugerida: Shema-Version: 2.16.3+35; Shema-Novidades: Terço encostando no título, bordas quadradas; Contas sem se encostar; Título dourado em serifada.

### 2026-12-21 — Mistérios com leitura e explicação, voz lê tudo (2.16.4+36, local, sem push)

Pergunta do Cainã: como estavam os mistérios, se abrem a leitura e têm explicação, e a voz deve ler todas as orações e mistérios. Estado encontrado: o passo do mistério só anunciava título, referência e fruto, sem texto da leitura nem explicação; a voz lia esse anúncio curto (e as orações, gravadas Serena/Forte em português ou TTS). Agora cada um dos 20 mistérios abre a dezena com leitura bíblica (versículo central da passagem, texto exato da Bíblia embutida de domínio público, conferido versículo a versículo em teste contra `Biblia.resolver`), referência, explicação curta própria para meditar e fruto, em português e em latim (leitura na Vulgata, domínio público). Tela do mistério própria no meio da volta, sem card: título dourado serifado, leitura em itálico justificada, explicação justificada, fruto em dourado; deitado com respiro para o fruto não encostar nas contas da base. Voz: o texto do passo do mistério passou a ser título + leitura + explicação + fruto, então Ouvir e a voz automática leem o mistério inteiro; voltar uma conta e trocar de idioma também relêem quando a voz automática está ligada, como já acontecia ao avançar e ao abrir. Versão 2.16.4+36. Prints olhados um a um em ~/workspace/shema-apk/prints-v2164/ (harness tool/prints_v2164_test.dart: Anunciação, Reino, Assunção, latim, doloroso, mistério deitado e as telas anteriores). flutter analyze limpo, 237/237 testes (novos: 20 mistérios com leitura conferida contra a Bíblia embutida e explicação nos dois idiomas, todo passo com texto para a voz, e tela do mistério com voz automática lendo leitura/explicação/fruto, avançando para a Ave Maria e voltando relendo o mistério). Limitação honesta: nada testado em aparelho real; leitura é o versículo central, não a passagem inteira da referência completa. Release sugerida: Shema-Version: 2.16.4+36; Shema-Novidades: Mistérios com leitura e explicação; A voz lê orações e mistérios inteiros.

### 2026-12-21 — Mistério sem leitura no terço, modal da passagem e caverna realista (2.16.5+37, local, sem push)

Correção do Cainã sobre a 2.16.4: o terço não deve exibir a leitura — o mistério explica com uma reflexão e deixa um botão para abrir a leitura completa num modal; tirar a iluminação no centro da caverna; textura mais realista de caverna, em tom mais preto e acinzentado. Feito: tela do mistério (lib/screens_oracoes.dart) mostra só título dourado serifado, reflexão justificada maior e fruto, com botão de vidro "Ler a passagem · Lc 1,26-38" (latim: "Lectio · ...") que abre modal com a passagem inteira da referência completa, versículo a versículo com número dourado, na Bíblia embutida (Biblia.resolver), rolável, com Ouvir a leitura (voz lê a passagem; parar de verdade) e Fechar; abrir o modal não avança a conta e para a voz do terço. Em latim o modal mostra o versículo central na Vulgata, que é o texto latino que o app tem. Voz do terço continua lendo orações e mistérios: no mistério lê título + reflexão + fruto (a leitura saiu do texto falado, lib/oracoes.dart). Caverna do terço: saiu a luz quente e o arco dourado no centro da volta (_TercoVoltaPainter) e o fundo virou caverna realista (FundoShema cavernaRealista em lib/theme.dart, só nesta tela): pedra preta e acinzentada sem tingimento da cor do tempo, fundo quase chapado sem iluminação central, textura densa de rocha — manchas menores e numerosas, facetas menores, estratos, fissuras e grão mineral em cinzas frios; as outras páginas seguem com a caverna suave do estilo limpo. Versão 2.16.5+37. Prints olhados um a um em ~/workspace/shema-apk/prints-v2165/ (harness tool/prints_v2165_test.dart: mistério com reflexão, modal da leitura completa, Ave Maria na caverna, abertura, doloroso, latim, Salve Rainha, mistério e modal deitados; corrigidos botões do modal estourando a largura e facetas grandes demais com cara de cristal). flutter analyze limpo, 237/237 testes (oracoes_test: reflexão sem leitura na tela nem na voz, botão abre modal com a passagem completa sem avançar, referência completa resolve nos 20 mistérios). Limitações honestas: nada testado em aparelho real; modal em latim traz só o versículo central da Vulgata. Release sugerida: Shema-Version: 2.16.5+37; Shema-Novidades: Mistério com reflexão, leitura completa no modal; Caverna preta e acinzentada, sem luz no centro.

### 2026-12-21 — Ícone da Aparecida no topo, contas espaçadas e fio atrás (2.16.6+38, local, sem push)

Pedidos do Cainã: em vez do título "Terço guiado" no topo, deixar apenas um ícone dourado de Nossa Senhora Aparecida; e, com print do aparelho, as bolinhas do início ainda estavam muito coladas e depois do entremeio o fio passava por cima da primeira bolinha de cada lado. Feito: novo `IconeNossaSenhoraAparecida` em lib/marca.dart, vetor original em código (coroa com cruz, rosto inclinado, mãos postas com terço, manto triangular bordado com estrelinhas, base; tons de ouro com bronze no contorno, nenhuma obra copiada), centrado no card do topo das telas de início e do terço (Cabecalho ganhou `centro`, que substitui o texto do título; altura 42 em pé e 36 deitado), sem "Terço guiado" escrito. Fio atrás das bolinhas: cordão da volta, fio do pendente e ligação da medalha com as vizinhas agora são desenhados antes de qualquer conta (antes a ligação era desenhada depois das contas da volta e riscava a primeira de cada lado do entremeio). Espaçamento: reserva de baixo maior (154 em pé, 114 deitado), passo do pendente 26,5/20,5, contas um fio menores e cruz separada da conta grande; topo da volta acompanha o ícone (60/54) e a oração deitada subiu um fio para o botão da passagem não cobrir a medalha. Versão 2.16.6+38. Prints olhados um a um em ~/workspace/shema-apk/prints-v2166/ (harness tool/prints_v2166_test.dart: início, abertura, mistério, Ave Maria, mistério deitado e ícone ampliado; corrigidos no caminho ícone pequeno demais no topo, pendente comprimido sobretudo deitado e cruz encostando na borda). flutter analyze limpo, 237/237 testes (oracoes_test: sem "Terço guiado" e ícone centrado no topo do início e do terço; geometria exige folga mínima de 4 entre contas vizinhas da volta, do entremeio e do pendente, e cruz separada). Limitação honesta: nada testado em aparelho real ainda — espaçamento e fio precisam do reteste dele. Release sugerida: Shema-Version: 2.16.6+38; Shema-Novidades: Ícone dourado da Aparecida no topo do terço; Bolinhas espaçadas, fio atrás das contas.

### 2026-12-21 — Aparecida redesenhada, dentro do terço e sem card (2.16.7+39, local, sem push)

Correção do Cainã sobre a 2.16.6: o ícone ficou estranho, parecendo corcunda, com a cabeça no meio do corpo; tirar o card atrás dela, colocá-la dentro do terço e deixar o terço ocupar o espaço superior da tela. Feito: `IconeNossaSenhoraAparecida` redesenhado em lib/marca.dart — coroa e cabeça inteiras acima da linha dos ombros, pescoço curto, véu estreito descendo só até os ombros e manto nascendo nos ombros (antes subia atrás da cabeça, afundando o rosto no corpo); mãos postas com tercinho, manto bordado e base mantidos, vetor original sem obra copiada. Na tela do terço (lib/screens_oracoes.dart) saiu o Cabecalho/card do topo: ela fica dentro da volta, no alto e centrada (76 em pé, 52 deitado), voltar flutuando dentro da volta à esquerda, e a geometria sobe até o espaço superior (topoVolta 60→14 em pé, 54→12 deitado); oração com respiro no topo para não encostar nela. No início do terço também saiu o card: só o ícone no topo, sem título. Versão 2.16.7+39. Prints olhados um a um em ~/workspace/shema-apk/prints-v2167/ (harness tool/prints_v2167_test.dart: início, abertura, mistério, Ave Maria, mistério deitado e ícone ampliado; corrigidos no caminho pescoço comprido demais, ombros retos, voltar sobre a conta azul e ícone pequeno dentro da volta). flutter analyze limpo, 237/237 testes (oracoes_test: sem Cabecalho/card no terço e no início, ícone dentro da volta no alto e centrado, geometria ocupando o espaço superior). Limitação honesta: nada testado em aparelho real ainda. Release sugerida: Shema-Version: 2.16.7+39; Shema-Novidades: Aparecida dentro do terço, sem card; Cabeça no topo, terço ocupando a tela.

### 2026-12-21 — Aparecida minimalista, linha dourada fina (2.16.8+40, local, sem push)

Correção do Cainã sobre a 2.16.7: o ícone ainda não estava legal; focar nos detalhes e fazer algo mais minimalista. `IconeNossaSenhoraAparecida` (lib/marca.dart) redesenhado do zero em linha única fina dourada, sem preenchimento: cruz pequena, coroa como arco fino com três contas, cabeça no topo com rosto oval sereno e vazio (sem olhos nem boca, que davam ar de desenho animado), véu em duas curvas suaves dos lados da coroa aos ombros, manto numa silhueta só com ombros arredondados e abertura central em duas curvas finas, mãos postas pequenas com tercinho de três contas e cruz, duas estrelinhas baixas do manto e uma linha de base. Saíram o rosto preenchido com olhinhos, o manto cheio em degradê, as mangas, o bordado de seis estrelas, o resplendor e a base trapezoidal. Continua dentro da volta do terço, sem card, terço ocupando o espaço superior; início do terço idem. Versão 2.16.8+40. Prints olhados um a um em ~/workspace/shema-apk/prints-v2168/ (harness tool/prints_v2168_test.dart: início, abertura, mistério, Ave Maria, mistério deitado e ícone ampliado; corrigidos no caminho coroa parecendo tigela com contas flutuando, véu como hastes soltas, ombros pontudos, mãos grandes, estrelas cortadas na borda e linha do véu atravessando o peito). flutter analyze limpo, 237/237 testes. Limitação honesta: nada testado em aparelho real ainda. Release sugerida: Shema-Version: 2.16.8+40; Shema-Novidades: Aparecida minimalista em linha dourada; Terço com o ícone dentro da volta.

### 2026-12-21 — Aparecida no meio da altura, dourado vivo (2.16.9+41, local, sem push)

O Cainã aprovou o ícone minimalista da 2.16.8 com dois ajustes: ela sempre no meio da altura entre o texto e o terço, e dourado mais vivo. Na tela do terço (lib/screens_oracoes.dart) o bloco de texto (oração, mistério e fim) passou a ter altura própria (shrink-wrap com FittedBox scaleDown sob teto de altura, sem corte nem rolagem) e os vãos de cima e de baixo dividem o espaço que sobra em partes iguais, com a Aparecida centrada no vão de cima — a meio caminho entre as contas do topo e o começo do texto, seja ele curto (Sinal da cruz), longo (Ave Maria) ou mistério com reflexão e botão, em pé e deitado; o toque para avançar continua na área toda e o botão da passagem continua abrindo o modal sem avançar. Em lib/marca.dart o traço dela saiu do dourado claro fosco (F6D47C) para o dourado vivo novo em MarcaCores (FFC21F, acento FFAA00 na coroa e nas cruzes, linhas finas com mais presença). Versão 2.16.9+41. Prints olhados um a um em ~/workspace/shema-apk/prints-v2169/ (harness tool/prints_v2169_test.dart: início, abertura, mistério, Ave Maria, mistério deitado, ícone ampliado e fim; corrigido no caminho o botão do mistério deitado encostando nas contas da base/medalha, com teto de altura do texto menor deitado). flutter analyze limpo, 237/237 testes (oracoes_test confere o centro dela no meio da altura na abertura e no mistério, e o dourado vivo). Limitação honesta: nada testado em aparelho real ainda; retrato do avatar não carrega no harness de prints. Release sugerida: Shema-Version: 2.16.9+41; Shema-Novidades: Aparecida no meio da altura entre o texto e o terço; Dourado mais vivo no ícone.

### 2026-12-21 — Ordem completa do terço e intenções anotadas (2.17.0+42, local, sem push)

O Cainã disse que o terço ainda não seguia a ordem certa, ditou as orações que faltavam e reforçou: conferir no Rede Católica, versão mais recente, só para consulta, porque lá ele já revisou várias vezes e está certinho — o ditado como guia, a conferência mandando. Conferi a main mais recente do cainalo/rede-catolica (bad282d, v1.23.0, lib/data/rosary_sequence.dart) só para consulta, sem continuar a evolução dele. Sequência agora igual à de lá, mantendo o oferecimento no início porque ele disse que gostou: sinal da cruz, oferecimento, Credo, Pai Nosso, três Ave Marias com as invocações do Angelus antes de cada uma, Glória, Ó meu Jesus com o Abençoai o Santo Padre o Papa, nosso bispo e todo o clero e o dai-nos a paz, Imaculada do Espírito Santo com São Miguel Arcanjo; cada dezena é mistério, Pai Nosso, dez Ave Marias, Glória, Ó meu Jesus e Imaculada (o Pai Nosso pertence ao mistério apresentado; saiu o Pai Nosso entre as dezenas e o bloco das intenções do Papa, que lá não existe); no fim, Infinitas graças vos damos, Salve Rainha, Providência Santíssima completa e sinal da cruz. Textos em português exatamente como os de lá; latim próprio. Intenções: botão "Minhas intenções" fora do terço, na página de Orações, junto do Começar; tela para anotar, marcar como já foi (riscada, sai do terço mas fica anotada, dá para desmarcar) e excluir; salvas no perfil (IntencaoTerco em lib/models.dart, JSON). As ativas aparecem automaticamente depois do primeiro mistério e antes do Pai Nosso da primeira dezena, uma por linha com coração dourado, e a voz lê tudo (intenções como ele escreveu, também no latim; Ó meu Jesus estendido, Imaculada e Providência pela voz do aparelho, sem oracaoId, para não ler só a gravação curta; caminhoVozGravada agora só aponta para as 12 orações com gravação). Imaculada e Providência também entraram no catálogo de Orações (14 orações). 89 passos sem intenções, 90 com. Versão 2.17.0+42. Prints olhados um a um em ~/workspace/shema-apk/prints-v2170/ (harness tool/prints_v2170_test.dart: Orações com o botão, anotar intenções, intenções no terço, Ó meu Jesus, Imaculada, Providência e intenções deitado; corrigido campo cortando o texto e botão Anotar sem largura). flutter analyze limpo, 240/240 testes (novos: ordem conferida passo a passo, invocações, intenções depois do 1º mistério antes do Pai Nosso, marcar/excluir e voz lendo a intenção). Limitação honesta: nada testado em aparelho real; o Pai Nosso da primeira dezena fica no entremeio, sem a conta grande extra no pendente que o desenho de lá tem. Release sugerida: Shema-Version: 2.17.0+42; Shema-Novidades: Terço na ordem completa, conferida; Minhas intenções em Orações, no terço depois do primeiro mistério; Imaculada e Providência Santíssima.

### 2026-12-21 — Feed de intenções com cartões personalizados (2.18.0+43, local, sem push)

Pedido do Cainã sobre a tela de intenções da 2.17.0: cards grandes,
opções de categoria e imagens para personalizar, um cartãozinho
bonito por intenção, tipo um feed de intenções, com as imagens
geradas por nós. A lista simples virou feed: cartões grandes com
imagem, selo da categoria, texto em serifada centrado, cor de
destaque e ações Já foi/Desmarcar, Personalizar e excluir; filtro
por categoria no topo; deitado, grade de dois cartões. Oito
categorias — Família, Saúde, Fé e conversão, Trabalho e estudos,
Comunidade, Gratidão, Almas e Paz e proteção — cada uma com arte
original gerada para o Shemá em estilo de ícone 2D dourado sobre
fundo escuro (`assets/intencoes/`, cerca de 1,1 MB; fontes em
`~/workspace/shema-pesquisa/intencoes-fonte/`, fora do app). Editor
de cartão com prévia ao vivo: texto, categoria (troca a imagem para
a da categoria), qualquer uma das oito imagens e seis cores;
cartão novo entra no topo do feed. `IntencaoTerco` ganhou categoria,
imagem e cor no JSON, com migração do cartão antigo para Família.
Mantido: as ativas aparecem no terço depois do primeiro mistério e
antes do Pai Nosso, marcar já foi tira do terço sem apagar (imagem
em cinza, selo Já foi, texto riscado) e excluir apaga. Versão
2.18.0+43. Prints olhados um a um em
`~/workspace/shema-apk/prints-v2180/` (harness
`tool/prints_v2180_test.dart`: feed, feed rolado, editor com
categorias/imagens/cor, prévia, feed e editor deitados, cartão já
foi filtrado e feed vazio; corrigidos imagem preta pelo filtro de
cor, botão flutuante cobrindo o texto — saiu, fica o + no topo —,
justificação abrindo buracos no cartão e prévia deitada cortada).
Release sugerida: Shema-Version: 2.18.0+43; Shema-Novidades: Feed de
intenções com cartões grandes; Categorias, imagens e cores para
personalizar; Intenções no terço depois do primeiro mistério.

## Liturgia completa direta (2.19.0+44, local, aguardando prints)

Pedido do Cainã em 2026-12-21: clicar em Liturgia Diária abre direto
a liturgia completa. Saiu a capa com "Entrar na liturgia" e saíram
os botões CNBB (link externo), Intenção e Bíblia dessa página.
Leituras em cartões próprios (primeira, salmo responsorial, segunda,
Evangelho/Paixão), texto justificado resolvido da Bíblia embutida a
partir da referência — nenhum texto copiado da internet. Tocar numa
leitura abre o capítulo na Bíblia no primeiro versículo da passagem,
para continuar lendo e ver comentários/cantos.

Referências completas para todos os dias: tabelas do Lecionário
(só citações) em `lib/liturgia_refs.dart`, geradas por
`tool/gerar_liturgia_refs.py` das pesquisas em
`~/workspace/shema-pesquisa/liturgia-refs/` — domingos A/B/C de todos
os tempos, férias do Tempo Comum anos I/II, Advento/Natal/Quaresma/
Páscoa, santoral com solenidades e festas (Aparecida com leituras
próprias), Vigília Pascal com as sete leituras, Ramos com entrada e
Paixão. Teste confere todos os dias de 2026 a 2028 com referências
e toda referência resolvendo com texto na Bíblia embutida
(`test/liturgia_test.dart`). Resolvedor ganhou: alternativa com
"ou" (fica a primeira), cântico citado como salmo, faixa entre
capítulos, livro de capítulo único sem capítulo, numerações
Joel 4/Malaquias 3,19/Zacarias 2,14/Ester C e salmo com título.

Santo do dia: botão próprio na liturgia abre a página do santo;
base ampliada para 118 fichas com história e calendário com muito
mais memórias; `santoInfoPorData` acha a ficha pela data. O plano
diário continua expandindo até todos os dias.

Prints em `~/workspace/shema-apk/prints-v2190/` (harness
`tool/prints_v2190_test.dart`). Sem push: Cainã aprova pelos prints.
Release sugerida: Shema-Version: 2.19.0+44; Shema-Novidades:
Liturgia completa direto na página inicial, com todas as leituras;
Referências de todos os dias, anos A, B e C; Santo do dia com
história em botão próprio.

Preparação e arte do roteiro (pedidos do Cainã, 2026-12-21):
cards de preparação com tamanho fixo de 72, igual aos cantos, sem
preencher a tela, novos aparecendo embaixo e rolando na vertical.
Dentro da celebração, bloquinhos por leitura: 1ª/2ª/3ª leitura e
Evangelho abrem monição, qual leitura, quem lê e canto de
resposta (temão com monição do canto, 5 ou 6 leituras idem);
monição ambiental, canto de entrada e canto final sozinhos. Arte:
função pequenininha em cima e nome embaixo, letras menores, cards
menores, estilo bonito atual mantido; painel Montar arte com seis
estilos (Dourado, Oliva, Vinho, Azul, Marfim, Lista), 1 ou 2
colunas, cantos quadrado/redondo e 1 parte ou 2 partes — em duas
páginas o app distribui cortando no começo de um bloquinho perto
da metade, numeração contínua, baixar salva as duas. Escolha do
painel guardada no aparelho. Rolagem vertical em todas as páginas
passa por baixo dos elementos flutuantes do topo e da barra
inferior, com sombra em degradê natural nas duas pontas
(DegradeRolagem em theme.dart: preparação, cantos, livros e
leituras da Bíblia, liturgia e feed de intenções), folgas para o
primeiro e o último card pararem inteiros, sem corte. Versão
2.20.0+45. Prints em ~/workspace/shema-apk/prints-v2200/
(tool/prints_v2200_test.dart). Sem push: Cainã aprova pelos prints.
Release sugerida: Shema-Version: 2.20.0+45; Shema-Novidades:
Preparação em bloquinhos por leitura; Arte com painel de estilos
e duas páginas; Rolagem com degradê por baixo do topo e da barra.
Botão Preparar Eucaristia na Preparação: cria (ou abre a já
criada) a preparação da Eucaristia do domingo seguinte, com a
liturgia daquele domingo — 1ª leitura, salmo responsorial, 2ª
leitura e Evangelho com referência e texto da Bíblia do app já
preenchidos — e as funções: monição ambiental, canto de entrada,
monição e leitor da 1ª, salmo, monição e leitor da 2ª, monição do
Evangelho, preces, canto do pão, canto da paz, canto do vinho e
canto final, nos bloquinhos por leitura.
Degradê da rolagem suavizado (ajuste do Cainã, 2026-12-21, pelo
print dos Cantos): a sombra do topo estava forte demais sobre o
primeiro card. DegradeRolagem (theme.dart) agora tem opacidade
baixa e transição em cinco paradas — topo no máximo 36% caindo
aos poucos, base 46% — e faixas mais curtas (48 no topo, 76 na
base), para o conteúdo continuar visível passando por baixo dos
elementos flutuantes. Vale para todas as páginas que usam o
degradê: cantos, preparação, Bíblia, liturgia e feed de
intenções. Teste novo test/degrade_rolagem_test.dart trava a
suavidade; prints em ~/workspace/shema-apk/prints-degrade-suave/
(tool/prints_degrade_suave_test.dart). Sem push: Cainã aprova
pelos prints junto da 2.20.0.
Cards atrás dos filtros e botões do topo (correção do Cainã,
2026-12-21, pelo print dos Cantos): o degradê ficou bom, mas os
cards eram cortados na borda abaixo dos filtros, porque a lista
começava depois deles na coluna. Novo RolagemFlutuante
(theme.dart): a rolagem ocupa a tela inteira, o degradê suave
fica por cima dos cards e título/filtros/botões flutuam
sobrepostos; a altura real do topo e da base é medida e vira
folga da lista, para o primeiro e o último item nascerem
inteiros e só passarem atrás ao rolar. FundoShema ganhou
seguroTopo: false nessas páginas. Aplicado em: Cantos, feed e
editor de intenções, Liturgia, Bíblia (livros e leitura do
capítulo), Preparação, temão, celebração, bloquinho, grupo,
álbum e escolher versículos. Teste novo
test/rolagem_flutuante_test.dart prova a geometria (card nasce
abaixo dos filtros e atravessa atrás deles); prints rolando em
~/workspace/shema-apk/prints-rolagem-flutuante/
(tool/prints_rolagem_flutuante_test.dart). Analyze limpo,
257/257 testes. Sem push: Cainã aprova pelos prints junto da
2.20.0.
Flutuantes que somem e voltam + filtros fixos (correções do
Cainã, 2026-12-21, depois dos prints da rolagem flutuante):
(1) sombra/degradê um pouco maior atrás dos flutuantes do app
e elementos relativamente transparentes (Vidro com desfoque
alfa 0,58 no limpo; decoracaoVidro agora respeita o alfa
pedido também no estilo limpo); (2) regra no app inteiro:
rolando para baixo os flutuantes do app (topo/logo/botões da
casca, barra inferior e botões de ação da base) desaparecem
no lugar deles — sem deslizar para fora da tela — e rolando
para cima reaparecem (flutuantesVisiveis + FlutuanteQueSome
em theme.dart, alimentado pelas notificações verticais do
DegradeRolagem; gesto lateral não mexe; trocar de página e
voltar de página aberta reexibe); (3) correção seguinte:
filtros/categorias de página NÃO flutuam — RolagemFlutuante
agora põe o topo (título+filtros) fixo acima da lista, sem
cards passando por trás e sem sumir; só a casca flutua com
conteúdo por trás. Preparação idem (cabeçalho fixo, botões
da base flutuando e sumindo/voltando). Testes
rolagem_flutuante/degrade atualizados; analyze limpo,
257/257. Prints em
~/workspace/shema-apk/prints-flutuantes-somem/
(tool/prints_flutuantes_somem_test.dart): parado, filtros
fixos, rolando para baixo sem flutuantes do app, rolando
para cima com eles de volta, categorias das intenções fixas
e Cantos deitado. Sem push: Cainã aprova pelos prints junto
da 2.20.0.
Filtros em uma linha só (correção do Cainã, 2026-12-21, pelos
prints dos flutuantes): filtros de Cantos e categorias de
Minhas intenções em UMA linha com rolagem horizontal
(FiltrosUmaLinha em tags_simetricas.dart; se couber tudo, a
linha centra), em vez de duas fileiras gastando altura.
Respiro maior entre filtros/categorias e o primeiro card
(respiroTopo 16; Cantos deitado 12): parado, nada grudado nem
cortado, primeiro card nasce inteiro abaixo dos filtros.
Resto mantido: filtros fixos no topo da página, flutuantes do
app somem ao rolar para baixo e voltam ao rolar para cima sem
sair do lugar. Teste novo em tags_simetricas_test; analyze
limpo, 258/258. Prints em
~/workspace/shema-apk/prints-filtros-uma-linha/
(tool/prints_filtros_uma_linha_test.dart). Sem push: Cainã
aprova pelos prints junto da 2.20.0.
Título sem card + fundo padrão (correções do Cainã,
2026-12-21, pelos prints de Cantos e Minhas intenções):
(1) título da página SEM card atrás em todo o app —
Cabecalho (theme.dart) agora põe o título solto e
centralizado sobre o fundo; voltar e cada ação continuam
elementos separados, cada um no seu fundo flutuante
(Minhas intenções e o + seguem distintos). (2) Fundo
padrão de todas as páginas igual ao de Minhas intenções:
FundoShema pinta sempre a mesma caverna preta/escura
(paleta dourada fixa com céu vinho profundo, a combinação
do print aprovado), sem tingimento do tempo litúrgico e
sem cor própria de página — saiu o roxo lateral dos Cantos
no Advento; a cor do tempo fica nos detalhes/acentos
(ponto do topo, á da marca, selo Cor Roxo, chama), não no
fundo. O parâmetro corCeu ficou só para as chamadas
existentes não quebrarem e não tinge mais nada; o terço
segue com a caverna realista dele. Mantidos: filtros/
categorias numa linha com rolagem horizontal, fixos no
topo, respiro antes do primeiro card, flutuantes do app
somem ao rolar para baixo e voltam ao rolar para cima.
Teste novo test/fundo_padrao_test.dart prova o fundo
idêntico sob paleta roxa e dourada com corCeu diferente;
testes do Cabecalho atualizados (título sem Vidro).
Analyze limpo, 259/259. Prints em
~/workspace/shema-apk/prints-titulo-sem-card/
(tool/prints_titulo_sem_card_test.dart, data fixa no
Advento): Liturgia, Preparação, Cantos, Orações, Bíblia e
Minhas intenções, conferidos um a um. Observado no print
da Preparação vazia (não é desta correção): o texto
"Toque em Nova preparação" fica parcialmente atrás do
botão Preparar Eucaristia. Sem push: Cainã aprova pelos
prints junto da 2.20.0.

## 2026-12-21 (tarde) — Filtros amarelos, topo, paleta, rolagem, fundo de imagem e Dabar (local, sem push)

Quatro frentes pedidas pelo Cainã na mesma passada, versão
mantida 2.20.0+45, tudo local aguardando aprovação pelos
prints:

1. **Filtros de Cantos amarelos + topo só perfil/configurações
   + paleta das intenções no app inteiro + fundo sem azulado.**
   Cantos usa o mesmo chip das categorias de Minhas intenções
   (`_FiltroIntencao`, cor dourada): selecionado preenchido de
   amarelo forte #FFB81F, demais em superfície escura com ícone
   dourado; uma linha com rolagem horizontal mantida. Topo da
   casca: só perfil à esquerda, logo ao meio, configurações à
   direita — saíram bolinha do tempo, som e sala/QR do topo,
   que foram para a nova página Configurações (Som, Criar sala,
   Entrar com QR, Tempo litúrgico, Créditos), sem letrinha
   miúda. Cards/chips/barra inferior neutralizados para a
   paleta das intenções (superfície escura, selecionado dourado
   com ícone tinta). Fundo conferido pixel a pixel: bordas e
   meio idênticos entre páginas (#151618/#131416/#121214, tons
   neutros); o azulado vinha da sombra do topo e dos elementos
   roxos, removidos. Teste novo test/filtros_cantos_test.dart.
   Prints em ~/workspace/shema-apk/prints-filtros-amarelos/
   (01–11).
2. **Regra nova de rolagem (substitui a anterior):** casca do
   app (logo, perfil, configurações, barra inferior) sempre
   visível; quem recolhe é o cabeçalho da página (título,
   filtros/categorias, botões da base) ao rolar para cima, e
   volta ao rolar para baixo; cards passam por trás da casca.
   `CabecalhoQueRecolhe` + sinal `cabecalhoPaginaVisivel` em
   lib/theme.dart; teste de rolagem reescrito para a regra.
3. **Teste de fundo de imagem:** caverna do story 1 do Cainã
   (texto do story removido no recorte, entrada um pouco mais
   escura) como fundo do app inteiro com véu preto para
   leitura, em assets/fundo/caverna.webp (~52 KB); ícone de
   Nossa Senhora do story 4 recortado com fundo transparente e
   dourado vivo em assets/fundo/aparecida.png, no terço no
   lugar do vetor (vetor fica de reserva no errorBuilder),
   mesma posição no meio da altura entre texto e terço, maior
   (104). Prints em ~/workspace/shema-apk/prints-fundo-imagem/
   (01–08).
4. **Nome novo: Dabar** (decisão do Cainã, a Palavra). Marca
   nova em lib/marca.dart: dalet (ד) como porta aberta da
   gruta, chama viva na cor do tempo com cruz vazada sobre o
   livro aberto, fagulha lateral; wordmark "dabar" serifado
   com o d na cor do tempo. Textos visíveis trocados em todo o
   app (título, atualização, sala/instalação, créditos,
   comentários "do Dabar"); canto "Shemá Israel" e conteúdo
   bíblico sobre o Shemá ficam. android:label virou "Dabar" e
   launcher icon novo nos cinco mipmaps; applicationId, repo
   e assinatura NÃO mudam (instala por cima). README, DESIGN e
   este arquivo atualizados. Prints em
   ~/workspace/shema-apk/prints-dabar/ (00 folha da marca,
   01–08 páginas, 09 launcher).

flutter analyze limpo, suíte completa 260/260. Sem push:
Cainã aprova fundo, ícone do terço e marca Dabar pelos prints
antes de qualquer envio. Atenção no envio futuro: assets
novos binários (assets/intencoes/, assets/fundo/) e mipmaps
precisam ir antes do texto que os declara.


## 2026-12-21 — 2.21.0+46 local, sem push

Correções pedidas pelo Cainã após a 2.20.0: terço com uma voz
só no texto inteiro, bolinhas clicáveis e voltar embaixo;
Cantos sem adicionar/escrever canto novo e sem “242 cantos”;
Evangelho da Preparação sem escolher quem lê; Eucaristia com
segunda leitura (domingo não apagado por festa de santo) e
leitura definida clicável; só botão Nova preparação com modal
de cards com imagem (Teminha, Temão, Eucaristia); Liturgia
Diária **sem card nenhum**, aprovado por ele em 2026-12-21.
Prints em ~/workspace/shema-apk/prints-cantos-evangelho/ e
~/workspace/shema-apk/prints-terco-correcoes/.
Fundo único fixo atrás das páginas principais, barra inferior
mais alta (folga 118), cabeçalho da Bíblia sem sobreposição
ilegível, Orações com variantes transparente/sem card só para
print de escolha e oração comprida inteira na mesma página
(sem paginação; rolagem só se muito grande).
Vozes: removida a lista de vozes do aparelho (16 variantes
pt/la) — o exemplo Ave Maria usa a gravação Serena/Forte e
ignorava essa escolha, repetindo a selecionada. Ficam só
Serena e Forte, opções reais.
Avatares: 16 personagens (8 novos: Pastor, Criança, Cantora,
Monge, Pescador, Viúva, Jovem, Missionária), cada um com
versões geradas com terço, vela, livro e violão na imagem
(sem ícone sobreposto; acessórios antigos estrela/coroa/
auréola/flor saíram). Moldura acompanha o arco da imagem.
Assets em assets/avatares/ (88 arquivos, ~4,7 MB); fontes em
~/workspace/shema-pesquisa/avatares-fonte/. No envio, binários
antes do texto.

## 2026-12-22 — Atualização tela inteira + tour stories (local, sem push)

Pedido do Cainã: a tela de atualização estava transparente sobre a
tela inicial, ilegível. Agora `TelaAtualizacao` (lib/update.dart)
é tela inteira e opaca na caverna do Dabar, marca e cor do tempo,
sem saída (voltar não fecha), botão Baixar sempre visível e as
novidades daquela versão em stories com print da tela nova,
tocando nos lados/arrastando/barrinhas. A abertura espera a
checagem (`AberturaShema.aguardando`, "Preparando o Dabar") para
ninguém entrar no app antes da atualização aparecer. Download,
progresso, permissão e instalador mantidos; baixando guarda as
novidades no perfil (`tourPendenteVersao/Novidades`).

Tour refeito: saiu a lista histórica fixa de 14 páginas.
`TourAtualizacao` é stories em tela inteira opaca, só com as
novidades DAQUELA versão, imagem da tela nova, Próximo/Começar e
Pular sempre visível. Aparece na primeira abertura depois de
atualizar; visto ou pulado, marca `versaoVista` e não repete.
Fonte das novidades: `NOVIDADES.md` na raiz (versão + linhas
`- Título | descrição | assets/novidades/print.webp`); o CI copia
para o corpo da release só se a versão bater com o pubspec.
Prints das telas novas ficam em `assets/novidades/` (embutidos na
versão nova; a antiga busca o mesmo caminho no GitHub na prévia).
Toda versão nova precisa atualizar NOVIDADES.md + prints, senão a
release sai sem novidades (aviso no CI) e o tour cai para uma
story só da versão. NOVIDADES.md atual está para 2.26.0+51:
ajustar se o bump final for outro. `assets/capas/` e
`assets/novidades/` entraram no pubspec.

Prints em ~/workspace/shema-apk/prints-atualizacao-tour/ (01–07:
atualização story 1/2, baixando 37%, tour story 1/2, tour e
atualização deitados), harness tool/prints_atualizacao_tour_test.dart.
Testes novos test/atualizacao_tour_test.dart; grupo de atualização
de test/tempo_liturgico_test.dart reescrito. Sem bump, sem push,
sem APK: Cainã aprova pelos prints. Ressalva: download/instalação
e tour após instalar de verdade só no aparelho dele.

## 2026-12-22 — Dabar 2.26.0+51 (envio aprovado pelo Cainã)

Pacote aprovado pelos prints ("Ficou bom!"): ficha no tom com
braçadeira, transcrita agrupada transparente, escanear manual com
recorte automático e revisão antes de salvar, botões de vidro,
preparação só com +, salmo na arte do roteiro, Eucaristia no
sábado com liturgia de domingo, atualização em tela inteira e
tour em stories só da última versão. Prints das novidades vão no
repo e no APK em `assets/novidades_b64/*.b64` (a integração do
GitHub não deixa alterar o workflow); o app decodifica o print
embutido e, na versão antiga, busca o `.b64` no GitHub.

## 2026-12-22 — Páginas principais sem setinha de voltar

Pedido do Cainã: as páginas da barra inferior (lista de Cantos,
Orações etc.) ainda mostravam a setinha de voltar no topo, de
antes da barra existir, e ela não fazia nada. `Cabecalho` ganhou
`voltar` (padrão true, telas de detalhe intactas); Preparação,
Cantos (página principal), Orações e Bíblia usam `voltar: false`
— sem setinha mesmo se a página for empilhada sobre outra tela.
O catálogo de Cantos como escolha dentro da Preparação mantém a
setinha (`voltar: widget.escolher`). Liturgia já não tinha.
Prints em ~/workspace/shema-apk/prints-sem-setinha/ (01–04
principais empilhadas sem setinha, 05 detalhe de controle com
setinha), harness tool/prints_sem_setinha_test.dart com
asserções. Sem bump, sem push, sem APK: aguardando aprovação.

## 2026-12-22 — Arte: canto branco branco e montagem ampliada

Pedido do Cainã: no estilo Marfim os cards gerais eram brancos e o
canto branco ficava cinza/apagado. Agora canto branco é branco puro
chapado (sem degradê de vidro) e os cards gerais dos estilos claros
são tingidos (`EstiloArte.cartao`/`corCartao`). Painel Montar arte
ampliado e sobre a arte (não espreme): 13 estilos (novos Roxo,
Vermelho, Turquesa, Areia, Céu, Rosa, Menta), fundo com imagem
(Cor, Caverna, Preparação, Cantos, Natal, Páscoa, Advento,
Quaresma, Pentecostes — assets existentes, véu na cor do estilo),
formato com 1/2 colunas, 1/2 partes e cantos
Quadrado/Suave/Redondo/Pílula; escolha de fundo persiste em prefs.
Tocar na arte abre ela inteira em tela cheia com zoom
(`_ArteInteiraScreen`, fecha no X, arrasta entre partes). Navegação
das partes flutua no topo da arte para o painel não cobrir.
Prints em ~/workspace/shema-apk/prints-arte-montagem/ (01 marfim,
02 painel, 03 marfim+fundo, 04 arte inteira), harness
tool/prints_arte_montagem_test.dart. Sem bump, sem push, sem APK:
aguardando aprovação junto das outras correções locais.

## 2026-12-22 — Arte: texturas de fundo

Pedido do Cainã: textura de fundo para as artes. Painel Montar arte
ganhou a seção TEXTURA (entre FUNDO e FORMATO) com 11 opções
desenhadas em código (`TexturaArte`/`TexturaFundoArte` em
lib/roteiro_arte.dart, sem asset novo): Nenhuma, Papel, Linho,
Pedra, Madeira, Mármore, Vitral, Cruzes, Estrelas, Ondas e Ramos.
A textura é tingida pelo acento do estilo, fica sobre a cor/imagem
de fundo e atrás dos cards, combina com qualquer estilo/fundo,
sai na imagem baixada/partilhada e na arte inteira em tela cheia;
a escolha persiste em prefs (`shema_arte_textura`). Densidade
acompanha o tamanho para a miniatura não virar rabisco. Prints em
~/workspace/shema-apk/prints-arte-montagem/ (05 painel textura,
06 marfim+mármore, 07 dourado+cruzes, 08 amostra de todas),
harness tool/prints_arte_montagem_test.dart. Sem bump, sem push,
sem APK: aguardando aprovação junto das outras correções locais.

## 2026-12-22 — Fichas embutidas no código

Pedido do Cainã: ficha escaneada/reconstruída salva no código,
embutida no APK, para todos baixarem pronta (sem escanear, sem
internet, sem crédito de IA). Novo `lib/fichas_embutidas.dart` +
`assets/fichas_b64/` (manifest.json, `<slug>.jpg.b64`,
`<slug>.json`, `<slug>.txt`; pubspec atualizado).
`carregarFicha` junta aparelho + código (aparelho manda,
embutida completa o que falta; sem nada no aparelho, mostra a
embutida inteira); embutida completa sai da fila da IA e já
nasce com marca de escaneada na lista; apagar nas configurações
vale também para a embutida naquele aparelho
(`.embutidas-apagadas.json`). Muse grava ficha nova com
`tool/embalar_ficha.py` (valida e atualiza o manifesto); guia em
FICHAS_EMBUTIDAS.md. Manifesto começa vazio: nenhuma ficha real
embutida ainda (as dele estão só no celular; repo público =
letra distribuída, conferir antes de embalar cada uma).
Testes: fichas_embutidas 5/5 + fila/canto verdes (31 no lote),
analyze limpo nos arquivos mexidos, embalar testado com ficha
sintética fora do repo. Sem bump, sem push, sem APK: aguardando
aprovação junto das outras correções locais.

## 2026-12-22 — Arte: estilos temáticos da época do ano

Pedido do Cainã: estilos temáticos da época do ano na arte (ex.:
no Advento, temática de Natal). Painel Montar arte ganhou a seção
ÉPOCA DO ANO no topo, com Sem tema + 9 temas (Advento, Natal,
Quaresma, Semana Santa, Páscoa, Pentecostes, Tempo Comum, Mariano,
Santos): um toque aplica estilo + fundo + textura do tema e liga o
ornamento próprio desenhado em código atrás dos cards
(`TemaEpocaArte`/`DecoracaoEpocaArte` em lib/roteiro_arte.dart —
coroa e 4 velas do Advento, guirlanda/estrela/manjedoura do Natal,
deserto da Quaresma, palmas e 3 cruzes da Semana Santa, amanhecer
e lírios da Páscoa sem coelho, chamas de Pentecostes, trigo do
Tempo Comum, manto e rosas do Mariano, auréolas dos Santos). O tema
da data da celebração ganha selo "agora" (`temaEpocaParaData` pelo
tempo litúrgico; Sagrada Família cai em Natal, não Mariano) e a
arte já nasce nele; escolha guardada manda (prefs
`shema_arte_tema_epoca`), e trocar estilo/fundo/textura depois não
tira o ornamento. Sai na imagem baixada/partilhada e na arte
inteira. Prints em ~/workspace/shema-apk/prints-arte-montagem/
(09 painel época, 10 Advento, 11 Natal, 12 amostra de todos),
harness tool/prints_arte_montagem_test.dart. Sem bump, sem push,
sem APK: aguardando aprovação junto das outras correções locais.

## Rota privada de atualização (transição repo privado)

Cainã decidiu embutir as fichas no código, privatizar
`cainalo/shema` e passar o APK só para família/poucas pessoas,
sem token no APK. Preparado o lado do app: `buscarReleaseMaisRecente`
tenta primeiro a rota privada do backend Shemá IA
(`/api/public/atualizacao`, `/apk`, `/print`, com a sessão do
login único; token do GitHub só como segredo do servidor) e cai
na reserva pública do GitHub enquanto o repo for público — a
versão com esta rota sai ANTES de privatizar, prova a rota com o
repo aberto, e só então fecha. Sessão só vai para a origem do
backend (`urlEhBackendPrivado`); manifesto `{versao, corpo}`
reusa o parser de novidades. Endpoints do backend, token
fine-grained read-only e ordem da transição em
`ATUALIZACAO-PRIVADA.md` — backend ainda NÃO publicado, repo
ainda NÃO privatizado. Testes `atualizacao_privada_test` +
tour/instalar 12/12, analyze limpo. Sem bump, sem push, sem APK:
aguardando aprovação junto das outras correções locais.

## 2026-12-22 — Arte: tema da época é formatação, não fundo

Correção do Cainã: estilo de Natal/época é formatação — fontes,
cores e desenho —, não imagem de fundo. `TemaEpocaArte` refeito:
cada época tem paleta própria, fonte do título/detalhe (ShemaSerif
ou Roboto), caixa alta/espaçamento, itálico, raio e borda dos
cards, forma do medalhão e sinal desenhado em código no divisor
(`SinalEpocaArte`; glifos ✦❋ não existem nas fontes). Removidos o
ornamento atrás dos cards (`DecoracaoEpocaArte`) e o fundo/textura
impostos pelo tema: aplicar tema não toca FUNDO nem TEXTURA, a
arte nasce com fundo Cor/textura Nenhuma, e migração
(`shema_arte_tema_formato`) limpa o fundo/textura que o tema antigo
gravou. Miniatura do painel mostra a formatação (Aa + card), sem
imagem. Prints 09–12 regenerados em
~/workspace/shema-apk/prints-arte-montagem/. Analyze limpo,
roteiro_arte_test 10/10 + prints verdes. Sem bump, sem push, sem
APK: aguardando aprovação junto das outras correções locais.

## 2026-12-22 — Ponte das fichas (celular → Muse → celular)

Cainã aceitou a ponte para o Muse próprio acessar as fichas
escaneadas e reconstruir/transcrever, sem depender da IA.
App: `lib/ponte_fichas.dart` (cliente) integrado à fila em
`ficha_canto.dart` — ponte primeiro (sobe pendente, busca
retorno, foto enviada espera o Muse sem gastar IA nem reenviar;
`.ponte-fichas.json`), IA só como reserva se a ponte não
responder; selo virou "Aguardando reconstrução". Backend
`cainalo/shem-ia` commit 76d3128: `src/lib/ponte.server.ts`,
rotas `/api/public/ponte/fichas` (sessão+RLS) e
`/api/public/ponte/muse/fichas` (segredo+service role),
migration `ponte_fichas`, routeTree atualizado. Muse:
`tool/ponte_fichas.py` listar/baixar/entregar; segredo local em
`~/.config/dabar-ponte/segredo` (fora do repo). Guia em
PONTE-FICHAS.md. FALTA publicar no Lovable: sincronizar repo,
aplicar migration, guardar PONTE_MUSE_SECRET +
SUPABASE_SERVICE_ROLE_KEY e publicar — rota ainda responde 404
e o app cai na reserva. Analyze limpo, ponte+fila 10/10.
Sem bump/push/APK do app: aguardando aprovação junto do pacote.

## 2026-12-22 — Citação da ficha vira ligação canto ↔ leitura

Cainã: "A cabana dos pastores" tem citação na ficha (Cânticos
alguma coisa) e não aparecia nem na página do canto nem na
leitura; ao reconstruir a ficha, fazer essas conexões.
Confirmado **Ct 1,2-8** (índice analítico do Ressuscitou:
"Cântico 1,2 ss"; letra até a cabana dos pastores, v. 8) e
ligado nos dois sentidos, junto de mais 13 conferidos na mesma
fonte/letra (Sl 142, Rm 8,15, Gn 18,1-5, Sl 150, Sl 17, Sl 13,
Nm 23,7-24, Sl 136, 2Cor 4,6-10, Sl 133, Ct 8,5-7, Sl 6,
Sl 45): **112 → 126/242** cantos ligados; auditoria dos 116
restantes em CITACOES-CANTOS.md (29 fórmulas litúrgicas sem
passagem única, 87 aguardando a ficha confirmar, nada chutado).
Fluxo: `lib/citacao_ficha.dart` interpreta/valida a
`referencia` da Digital contra a Bíblia embutida (salmo
"129 (130)" vale o hebraico; "ss"/ausente/ambígua = revisão,
sem ligação inventada); guardar a ficha (ponte/IA/correção)
registra em `.citacoes-fichas.json` e liga na hora;
`carregarCitacoesDasFichas` na abertura religa registro,
fichas antigas e embutidas (manifesto ganhou
`referencia`/`citacao`/`citacaoRevisao`). Lado do Muse:
`tool/citacao_ficha.py` espelha o parser; `ponte_fichas.py
entregar` (--referencia/--sem-citacao-confirmado) e
`embalar_ficha.py` validam e param para revisão sem citação
confirmável. Testes citacao_ficha 5/5 + comentarios_cantos 8/8,
prints em ~/workspace/shema-apk/prints-cabana-citacao/.
Sem bump, sem push, sem APK: acumula no pacote local aguardando
aprovação (junto da ponte). Backend Lovable não tocado.

## 2026-12-22 — Ponte fora do Lovable: caixa postal no Netlify

Cainã questionou a dependência do Lovable na ponte (17:40) e
mandou tirar. O Muse não tem endereço público que o celular
alcance, então a ponte precisa de uma caixa postal
intermediária — mas ela não precisa ser o Lovable. Agora fica
no Netlify que ele já tem (shem-ia.netlify.app, deploy
automático de cainalo/shem-ia): armazenamento Netlify Blobs
(store ponte-fichas, chave conta/slug/assinatura), app
autenticado pela sessão do login único validada no Supabase,
Muse assinando cada pedido com Ed25519 (chave privada só em
~/.config/dabar-ponte/chave-privada.pem; servidor guarda só a
pública — nenhum segredo para configurar, sem
PONTE_MUSE_SECRET nem service role, migration do Supabase não
usada). Backend publicado no GitHub commit 35a436b e no ar no
Netlify sem gastar crédito: listar assinado responde, sem
assinatura 401, rota do app sem sessão 401. Ciclo completo
(subir→listar→baixar→entregar→buscar→apagar) provado em teste
de integração dos handlers; falta a prova com a sessão real
no aparelho dele. App: endpointPonte aponta para o Netlify
(lib/ficha_ia.dart); reserva da IA do Lovable mantida até a
ponte estar provada no aparelho. O que ainda depende do
Lovable: a reserva de IA e a conta do login único
(Supabase/Lovable Cloud, sem consumir crédito). Sem
bump/push/APK do app: acumula no pacote local aguardando
aprovação. Detalhes em PONTE-FICHAS.md.

Correção do Cainã (2026-12-22 17:57/17:58) sobre a leva acima:
a fonte primária da citação é a marcada na própria ficha
reconstruída/transcrita dele — a de "A cabana dos pastores" já
está pronta no aparelho, mas não acessível daqui (manifesto
embutido vazio); as 14 ligações novas são provisórias, falta
conferir na ficha, e a citação da ficha substitui a provisória
quando sincronizar. E a ponte passou a sincronizar ficha já
pronta: app sobe cópia `tipo=pronta`/estado `sincronizada`
(escaneada+Digital+Transcrita+citação, uma vez por assinatura,
`.ponte-sincronizadas.json`, na abertura/volta/15 min junto da
fila), backend Netlify lista/baixa para o Muse ler a citação
marcada, ligar e embalar; entregar só aceita `aguardando`,
nada sobrescreve o aparelho. Falta para ele ver funcionando:
enviar a próxima versão do app ao aparelho (a atual não tem o
cliente da ponte nem a sincronização) e publicar o backend
pelo GitHub/Netlify.

Envio aprovado por Cainã (2026-12-22 18:23): pacote local da
ponte (Netlify, sem Lovable), sincronização de fichas já
prontas e ligações canto↔leitura por citação da ficha enviado
como 2.28.0+54, com NOVIDADES.md e prints novos
(ponte-fichas, canto-referencia, versiculo-canto).

## 2026-12-22 noite — Ponte provada no aparelho: fichas sincronizadas, embaladas e reconstrução entregue

Cainã abriu o Dabar 2.28.0 e a ponte funcionou: 6 fichas
prontas sincronizaram (cabana, ceifa, cordeira, espada,
marcha, impropérios) e 5 pendentes subiram como aguardando.
Citações conferidas na ficha dele (fonte primária): cabana
"Cântico dos Cânticos 1, 2-8" confirmada (saiu o provisório),
ceifa "João 4, 31-38" e espada "Ezequiel 21, 14-22" ligações
novas na lista fixa (126 → 128/242). Em revisão sem ligação
inventada: cordeira "Mateus 1, 18ss; 2, 13s.18", marcha
'Canto Espiritual negro "Go down, Moses"' (corrigido
"Epiritual" da transcrição na cópia embalada) e impropérios
"Da Liturgia da Adoração da Cruz de Sexta-feira Santa".
As 6 embaladas em assets/fichas_b64/ (manifesto deixou de ser
vazio). "A ti levanto meus olhos" reconstruída/transcrita
pelo Muse olhando a imagem (Salmo 123 (122), pág. 27, S./A.,
Mulheres/Homens, notas Re-/Sol-/Sib7/La7 com posição),
entregue pela ponte (pronta, Sl 123) e embalada (7 fichas).
Correção do parser de citação nos dois espelhos: salmo no
padrão do livro é hebraico primeiro, LXX entre parênteses
("123 (122)" = Sl 123, não 122). Sem bump/push/APK: acumula
local para a próxima versão. Aguardando reconstrução na
ponte: ninguém demos ocasião, com minha voz gritando imploro,
levanto minha alma, se deve o louvor em Sião.

Notificação de ficha pronta (pedido do Cainã, 2026-12-22
19:36: "Isso pode chegar como notificação"): ao salvar
Digital+Transcrita vindas da ponte, a fila chama
`NotificacoesDabar.avisarFichaPronta` — notificação local
"Ficha pronta" com o nome do canto, canal próprio
`dabar_fichas`, tocando abre a página do canto (payload
`canto:<nome>`, callback registrado no main). Uma vez só por
entrega (depois de salva sai da fila; id estável por canto
troca em vez de empilhar); sincronização de ficha já pronta
não notifica; permissão nunca é pedida fora das Configurações
(só confere a já concedida). Configurações → Notificações
ganhou a linha "Ficha pronta" (ligada por padrão, sem
letrinha miúda; print em
~/workspace/shema-apk/prints-notificacoes/). Entra na próxima
versão do app — a entrega atual pela ponte já aparece sem
atualizar, mas o aviso precisa da versão nova. Testes
ponte/notificações/citação/embutidas 20/20, analyze limpo.

Ciclo seguinte da ponte (2026-12-22, noite): lista tinha 8
aguardando (ninguém demos ocasião, com minha voz gritando
imploro, levanto minha alma, se deve o louvor em Sião, À
vítima pascal, A voz do meu amado, Abba, Pai, Abraão). Todas
reconstruídas/transcritas pelo Muse olhando a imagem (págs.
26, 28, 29, 30, 31, 32, 33, 34; braçadeiras 2ª/3ª/3ª/5ª/3ª
onde impressas), entregues pela ponte (pronta) e embaladas
(manifesto 7 → 15). Citações da ficha: 2ª Coríntios 6, 3ss
(revisão, "ss"), Salmo 142 (141), Salmo 25 (24), Salmo 65
(64), Sequência da Páscoa/Victimae paschali laudes (revisão,
não bíblica), Cântico dos Cânticos 2, 8-17, Romanos 8, 15-17,
Teofania de Mambré - Gênesis 18, 1-5. Lista fixa corrigida:
Ct 2,8-14 → 8-17 e Rm 8,15 → 15-17; com minha voz, Abba e
Abraão saíram do provisório. Ligados seguem 128/242. Sem
bump/push/APK: acumula local com a notificação de ficha
pronta e as fichas embutidas para a próxima versão.

Rotina de orações com notificações (pedido do Cainã,
2026-12-22 19:39: guia recomendado de orações ao longo do
dia, Angelus ao meio-dia, página de notificações por tipos
com botão de rotina): Configurações → Notificações
reorganizada em Orações (botão "Rotina de orações"), Liturgia
(07:00, ligada) e Fichas (Ficha pronta, ligada), Testar
agora mantido. A rotina é linha do tempo do dia com o plano
recomendado marcado: 06:00 Angelus da manhã (opcional,
desligado), 06:30 Oferecimento do dia (desligado), 07:00
Liturgia do dia (ligada), 12:00 Angelus (LIGADO por padrão,
pedido dele), 15:00 Hora da Misericórdia (desligada), 18:00
Terço (desligado) e Angelus da tarde (opcional, desligado),
21:30 Exame da noite (desligado). Cada item liga/desliga,
horário por toque, tocar no nome abre a oração inteira sem
card atrás; a notificação, ao tocar, abre direto aquela
oração (payload oracao:<id>/liturgia/terco, callbacks no
main, inclusive app aberto pelo toque). No Tempo Pascal os
horários do Angelus viram Regina Caeli (título, corpo,
destino e nome na rotina), pelo tempo que o app já calcula.
Canal próprio dabar_oracoes; agenda 30 dias e reagenda ao
abrir/mudar, permissão só nas Configurações. Não é Liturgia
das Horas (ele rejeitou a simplificada). Orações novas no
catálogo (PT/latim, textos tradicionais): Angelus, Regina
Caeli, Oferecimento do dia, Hora da Misericórdia e Exame da
noite. Prints em ~/workspace/shema-apk/prints-rotina-oracoes/
(harness tool/prints_rotina_oracoes_test.dart). Sem
bump/push/APK: acumula local com o pacote pendente (ficha
pronta + fichas embutidas) para aprovação dos prints.

Defeito do selo preso (print do Cainã, 2026-12-22 19:42,
"A ti levanto meus olhos" em "Aguardando reconstrução" após
a entrega): causa raiz foi `pagina` como número (27) nas 9
Digitais entregues pela ponte — o parser do app esperava
texto, o cast derrubava a ficha e o retorno pronto era
tratado como "aguardando" para sempre. Nada se perdeu: as 9
entregas estavam intactas na ponte como pronta (o listar do
Muse escondia as prontas, por isso pareciam sumidas).
Correções: parser tolerante a número em titulo/referencia/
pagina; retorno pronto ilegível vira RetornoPonteInvalido
(fila não cai para a IA nem bloqueia, entrega fica na
ponte); falha ao salvar também não perde a entrega (buscar
não apaga); tool entregar/embalar normalizam os tipos;
9 fichas embutidas corrigidas (pagina como texto). Backend
shem-ia commit 3a28565: listar/baixar incluem pronta,
reentrega corrige uma pronta e o servidor normaliza pagina.
As 9 foram reentregues corrigidas e conferidas na ponte
(pagina "27"), então o app 2.28.0 atual baixa e salva sem
precisar de versão nova — abrir/voltar ao app. Testes novos
em ponte_fichas_test (pagina número, retorno inválido sem
IA). Sem bump/push/APK do app: acumula local com o pacote
pendente.

Martirológio (pedido do Cainã, 2026-12-22 19:47: expandir
santos, página completa com história/imagem, martirológio
completo): auditoria 117 fichas/115 dias, sem imagem própria,
3-4 fatos curtos, sem oração/atributos. Leva: +44 santos
(dezembro a fevereiro, próximos dias e dias vazios; janeiro
inteiro coberto) = 161 santos, 157/366 dias, 3 móveis.
Estrutura SantoInfo ganhou tipo/história/oracão/atributos/
imagem+crédito; santosDoDia() lista vários por dia e a página
troca entre eles por chips. Página do santo refeita: imagem
em janela em arco na 1ª página (texto nunca sobre o rosto),
selos grau/tipo, história paginada justificada, página de
Oração e Para guardar (frase/padroeiro/atributos/incerteza).
6 páginas completas em lib/santos_completos.dart (Francisco,
Antônio, Agostinho, Tomás, Teresinha, João Bosco) com
história em 4 parágrafos próprios + oração tradicional +
atributos; 4 com pintura clássica real verificada em
assets/santos_b64/ (Cigoli, Murillo, Champaigne, Crivelli;
domínio público via Wikimedia, créditos em CREDITOS.md;
nenhuma gerada nesta leva). Controle em MARTIROLOGIO.md
(tool/martirologio_controle.py --escrever): faltam 209 dias,
prioridade dias vazios na ordem do calendário, depois
2º/3º santo do dia e completar páginas, na rotina diária
das 07:00. Honestidade: martirológio completo tem milhares;
não está completo, está no caminho medido. Sem bump/push/APK:
acumula local para aprovação dos prints
(~/workspace/shema-apk/prints-martirologio/).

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
Aplicado local (sem bump/push/APK, acumula no pacote pendente):
folha única proporção 1,02 para todas as Digitais
(`proporcaoFolhaFichaDigital` em lib/ficha_digital.dart, usada
também na tela expandida em lib/ficha_canto.dart); ficha de uma
coluna redistribuída em duas dentro da mesma folha
(`colunasExibicaoFichaDigital`, ordem de leitura preservada).
As 5 de uma coluna (Cabana, Marcha, A ti levanto, Levanto minha
alma, Abba Pai) viraram duas; as 10 de duas mantiveram as suas.
Prints das 15 regerados e inspecionados um a um
(~/workspace/shema-apk/prints-fichas-conferencia/, grade
00-grade-15-fichas.jpg): mesmo tamanho em todas, sem corte.
Teste novo test/ficha_formato_unico_test.dart.

Textos sem card e rolagem corrida (Cainã, 2026-12-22 20:08,
respondendo aos prints do santo): "os textos dos santos e
também os textos da Bíblia não tenham o card de fundo, fique
só o texto mesmo por cima do fundo do aplicativo. E faça com
rolagem vertical em vez de fazer mais de uma página, texto
corrido mesmo pra eu rolar a tela." Aplicado: página do santo
(HistoriaSantoScreen) virou rolagem vertical única — imagem em
arco, Quem foi, Oração e Para guardar em sequência, texto
justificado direto sobre o fundo, sem ShemaCard e sem
Anterior/Próxima; selos e chips de vários santos mantidos
(trocar de santo volta a rolagem ao topo). Bíblia: leitura
aberta (LeituraBibliaScreen, também usada pela Preparação)
sem o card atrás dos versículos; escolha de versículos, nota
(versículo citado) e comentário na folha do versículo também
sem card/vidro atrás do texto. Marcações por cor, sublinhar,
chama de comentário, nota azul de canto, seleção de faixa e
rolagem sob a casca intactos. Liturgia Diária já era sem card
nenhum, conferido. Prints antes/depois em
~/workspace/shema-apk/prints-texto-sem-card/ (harness
tool/prints_texto_sem_card_test.dart, PREFIXO=antes|depois).
Sem bump/push/APK: acumula local com o pacote pendente.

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
test/ficha_verso_sem_quebra_test.dart. Lacunas conhecidas da
réplica (modelo ainda não tem campo): BIS lateral com traço
(Cabana, A ti levanto, A voz do meu amado — o BIS entra como
verso), nota de rodapé e diagrama de acorde (A Espada, À
vítima pascal, Impropérios).

## Perfil social do santo (2026-12-22 20:16, Cainã)

Página do santo virou perfil de rede social do santo: foto/
pintura com anel dourado (sem imagem boa, monograma — nunca
fingir foto), @ fictício reverente, bio curta fiel, números
(momentos/destaques/festa), selos de grau/tipo/padroeiro,
destaques em círculos que abrem stories tocáveis de situações
reais, feed de publicações (oração fixada, pintura com legenda,
momentos datados, frase com fonte) e aba História em texto
corrido. Textos sem card de fundo, direto sobre a caverna,
rolagem vertical. Vários santos no dia: chips mantidos.
Estrutura em lib/screens_santo_perfil.dart; conteúdo rico dos
6 completos em lib/santos_completos.dart (arroba/bio/localAnos/
destaques/posts); os demais 161 derivam da base (fatos/frase/
padroeiro) sem inventar. Prints em
~/workspace/shema-apk/prints-santo-perfil/. Sem bump/push/APK:
acumula no pacote pendente aguardando aprovação.

## BIS e elementos a mais + envio aprovado (2026-12-22 20:41/20:42)

Cainã perguntou se dava para adicionar o BIS e outros
elementos das fichas; implementado: modelo ganhou etapa,
bis (traço lateral com abrangência, nunca como verso),
notasRodape, diagramas de acorde desenhados e
posicaoDiagramas; dados das 15 atualizados a partir das
escaneadas (Cabana etapa+BIS, A ti levanto BIS A., A voz
do meu amado dois BIS, A Espada nota+Sol# dim 7, À vítima
pascal Re- 9/Fa maj 7, Impropérios La- 6); validação em
tool/elementos_ficha.py na ponte e na embalagem; prints das
15 regerados e inspecionados. Às 20:42 Cainã aprovou o
pacote ("Aprovo! Continue fazendo para todos os santos"):
enviar a nova versão com tudo acumulado.

## Vozes das orações da rotina (2026-12-22 21:21, Cainã)

Reivindicada por Muse: gravar Angelus, Regina Caeli,
Oferecimento do dia, Hora da Misericórdia e Exame da noite nas
duas vozes profundas do perfil (Serena e Forte), português e
latim, mesmo mecanismo das demais orações gravadas (Opus em
assets/audio/oracoes/ + base64 em assets/audio/oracoes_b64/),
um narrador só e música parando durante a leitura. Depois:
testes/analyze, NOVIDADES/tour, bump, push à main, CI/release
e APK conferido.

Correções do Cainã na mesma noite (21:26/21:27): o BIS não
chegou ao aparelho porque a ficha local antiga completa
mandava sobre a embutida nova — precedência corrigida
(embutida mais completa atualiza a local não editada; edição
dele nunca sobrescrita; foto e tom/braçadeira ficam). E a
Digital não mostra etapa nem número de página, mesmo
impressos na escaneada; BIS/nota/diagramas continuam. Tudo na
mesma versão das vozes da rotina.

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

## 2026-12-22 noite — 2.30.0 publicada e 2.31.0 pinturas do terço

2.30.0+56 publicada (release shema-93): vozes da rotina
gravadas (5 orações × Serena/Forte × pt/latim = 20 gravações),
BIS chegando ao aparelho (precedência corrigida), sem etapa/
número na Digital e posição exata das notas conferida acorde
por acorde nas 15 (211 ajustes + âncora por prefixo medido no
renderizador). Testes que quebravam por esperar número de
página e seta única da liturgia foram corrigidos.

Pedido do Cainã (2026-12-22 21:54): cada mistério do terço com
pintura clássica de fundo em tela cheia. 2.31.0+57: 20
pinturas de domínio público (Wikimedia Commons, créditos em
CREDITOS.md) em assets/misterios_b64/, fundo durante a dezena
inteira com véu escuro para leitura, troca suave ao avançar/
voltar de mistério, pré-carga das 5 do conjunto; fora dos
mistérios volta a caverna. Prints em
prints-terco-pinturas (um mistério de cada grupo + Ave Maria).

## 2026-12-23 — Cainã não gostou das imagens do Kiko: desfazer tudo (2.31.3)

Cainã testou a 2.31.2 e disse em 2026-12-23 12:19: "Não gostei
das imagens do Kiko no app, desfaça todas". Regra futura: **não
recolocar obras do Kiko nem símbolos do Caminho como imagem no
Dabar sem ele pedir de novo** — nem nos mistérios do terço, nem
como fundo de seção. Menções textuais legítimas ao Caminho
(catequese, cantos, créditos) continuam.

2.31.3+60 desfaz só isso, mantendo o resto da 2.31.2 (correção
dos dois primeiros mistérios sem imagem: pré-decodificação na
tela de escolha, gaplessPlayback/errorBuilder e véu clareado;
rolagem vertical do avatar, Fundo real em 13 cores, Resplendor,
correção do aviso de voz, BIS/fichas): os 15 mistérios com ícone
do Kiko voltaram às pinturas clássicas da 2.31.1 (arquivos
recuperados do APK da 2.31.1, conferidos um a um); saíram Virgem
do Caminho (início do terço e oração aberta), Cruz Gloriosa
(Preparação), Pantocrator (Liturgia) e rosto de Cristo (Orações),
voltando ao fundo caverna; `assets/kiko_b64/` removido inteiro,
classe `ArteFundoKiko` removida e CREDITOS.md de volta só às
pinturas clássicas. Prints em
~/workspace/shema-apk/prints-sem-kiko/.

## Perfil do santo sem repetição + stories de verdade (2026-12-23 17:10, Cainã)

Correção dele vendo os prints de São João Câncio: destaques,
publicações e stories NÃO podem ser o mesmo conteúdo repetido
em formatos diferentes. Cada parte é uma parte diferente da
vida do santo: bio diz quem ele é; destaques/stories são o
dia a dia dele como se ele postasse (selfie/cena dele, frase
curta do momento, imagem em tela cheia e música tocando,
barrinhas avançando sozinhas, toque avança/volta); feed são
momentos marcantes datados, oração fixada e frase com fonte;
História é a vida inteira em texto corrido. Fato que aparece
numa parte, nas outras só é mencionado de passagem, nunca
recontado igual. História/Oração/Frase/Padroeiro não viram
destaque quando o santo já tem cenas próprias. Cenas dos
stories são geradas das características pesquisadas (nunca
fingir pintura antiga nem obra do Kiko); a pintura clássica
real continua como foto do perfil/feed. Texto nunca sobre o
rosto. São João Câncio refeito nesse padrão (Bom dia/Aula/
Rua/Noite) na 2.31.4; aplicar a todos os próximos santos e
refazer os antigos nas levas diárias.

## Nome de santo sempre traduzido (2026-12-23 18:34–18:35, Cainã)

Ele observou vendo os prints: na página estava “João Cancio”,
mas na Liturgia estava João de Kęty. E corrigiu a direção:
“Por tradição a Igreja sempre traduz os nomes dos Santos. Só
recentemente estão mudando isso, mas quero sempre traduzido”.
Regra permanente: nome de santo sempre traduzido, na forma
tradicional portuguesa, mesmo quando o calendário atual usa a
forma estrangeira ou de origem; a forma atual só como menção
secundária, uma vez, na bio ou na História. Vale para página
do santo, Liturgia, lista/busca e notificações. Aplicado em
23/12 na 2.31.4: São João Câncio como nome principal em tudo
(inclusive a Liturgia do app, que mostrava João de Kęty);
“na liturgia atual, João de Kęty” aparece uma vez só, na
História dele.

## Ordem dos santos (2026-12-23 18:37, Cainã)

“Já continue fazendo o perfil dos santos que já estão no app,
e depois vá incluindo o restante dos santos”. Ordem: primeiro
perfil social completo dos santos que já estão no app e ainda
não têm (154 em 23/12, depois dos 13 completos), no padrão
novo e nome sempre traduzido, na ordem dos próximos dias do
calendário; só depois incluir o restante (dias vazios e
2º/3º santo do dia), já com perfil completo, rumo ao
martirológio completo. Não esperar aprovação de cada santo
para continuar trabalhando; prints e aprovação são para
publicar mudança visual em versão — acumular o pronto para a
próxima versão, sem publicar por cima sem ele aprovar. A
rotina diária das 07:00 segue a mesma ordem.

## Dia com dois santos: perfil para cada um (2026-12-23 18:38, Cainã)

“Dias com dois santos cada um deve ter seu próprio perfil”.
Em dia com dois ou mais santos, cada um tem perfil social
completo e separado — bio, stories do dia a dia dele, feed e
História próprios, sem misturar nem repetir o conteúdo do
outro; a troca continua pelos chips, cada um abrindo o perfil
dele. Vale para os santos já no app e os incluídos depois.
Conferido em 23/12: só 20/01 já tem duas entradas separadas
(Sebastião e Fabiano); as entradas combinadas num nome só —
Filipe e Tiago, Pedro e Paulo, Joaquim e Ana, Marta/Maria/
Lázaro, Miguel/Gabriel/Rafael, Simão e Judas, Timóteo e Tito,
Cirilo e Metódio, Perpétua e Felicidade, Basílio e Gregório,
Francisco e Jacinta Marto, Roque González/Afonso Rodríguez/
João del Castillo, André de Soveral/Ambrósio Ferro/Mateus
Moreira — se separam em uma entrada por santo nomeado quando
chegar a vez do dia na ordem dos perfis. Grupos de
companheiros mártires sem nome próprio (Inácio de Azevedo e
companheiros, Carlos Lwanga e companheiros, André Dung-Lac
e companheiros, Paulo Miki e companheiros) mantêm perfil
coletivo do grupo, com o nomeado em destaque.

## Avatares 2.32.0 (2026-12-24 05:00, rotina diária)

Expansão preparada em 23/12 integrada depois da 2.31.4 publicada:
personagens Carpinteiro e Tecelã (18 → 20, cada um com terço, vela,
livro e violão; Fundo real nas 13 cores), molduras Peixes e Lírios,
formatos Ogiva e Losango, resplendores Deserto e Jardim, cores de
roupa roxo e turquesa. Sem imagens do Kiko (removidas na 2.31.3, não
recolocar). Notificação de atualização continua fora, aguardando
prints e o "pode publicar" do Cainã.

## Avatares 2.34.0 (2026-12-25 05:00, rotina diária)

Expansão sobre a 2.33.4+67 publicada (head 67adcc7 conferido):
personagens Oleiro e Faroleira (20 → 22, cada um com terço, vela,
livro e violão; Fundo real em 15 cores com Esmeralda e Ametista
novos), molduras Palmas e Âncoras, formatos Oval e Hexágono,
resplendores Natal e Oliveira, cores novas de destaque (coral e
verde-pinheiro), roupa (coral e índigo) e cabelo. Sem imagens do
Kiko (removidas na 2.31.3, não recolocar). Notificação de
atualização continua fora, aguardando prints e o "pode publicar"
do Cainã; comentários/santos/orações preparados em 24/12 também
não entraram (rotina das 07:00).

## Reconhecedor local — núcleo do modo sombra (2026-12-25, rotina diária)

Sem versão nova nem publicação: `lib/ficha_sombra_local.dart`
(gramática remonta acorde partido Fa maj 7/Re- 9/[La- 6], reconhece
faixa de acordes pretos, lista revisão) + correções na análise pura
(acorde espaçado não reparte nem some, "SIM," não vira Si+m,
`colunaUnica` impede divisória inventada). Medido nas 15 fichas
reais do conjunto dourado com leitura simulada do gabarito:
títulos 15/15, 363 versos sem erro de caractere, acordes 591/591
no verso certo e 590/591 na posição certa. IA/ponte continua o
caminho principal; ligar a sombra no fluxo (gravar só a medição ao
salvar pela IA/ponte) fica para a próxima versão aprovada. Plano e
números em `~/workspace/shema-ia-ficha/RECONHECEDOR-LOCAL.md`.

## Notificação de atualização disponível (2026-12-25, integração)

Pedido do Cainã em 2026-12-23 18:49: “Também quero que o Dabar
mande notificação de atualização disponível”. Implementado antes
numa cópia separada (`~/workspace/dabar-notif-atualizacao/`, a
partir da 2.31.4) e integrado agora na árvore 2.34.0+68, sem
publicar e sem mexer em versão/NOVIDADES (item do tour fica para
a entrega aprovada). Versão nova detectada → aviso local uma vez
só por versão (a versão avisada fica guardada e só marca se o
aviso saiu de verdade); tocando, abre direto a tela de
atualização; já atualizou, aviso velho é cancelado. Linha
própria em Configurações → Notificações → Atualização →
“Atualização disponível”, ligada por padrão; desligar cancela
aviso pendente e a permissão só é pedida ali. Detecção sem
servidor de push: abertura (tela bloqueante continua), voltar ao
app, timer de 1h com o app aberto (consulta no máximo de 6 em 6
horas) e WorkManager a cada 6 horas com o app fechado, só com
internet, horário inexato do Android — se o Android adiar a
checagem em segundo plano, o aviso espera a próxima. Entra
`workmanager ^0.10.11` (MIT, crédito em `CREDITOS.md`);
`lib/atualizacao_aviso.dart` novo, `lib/notificacoes.dart`,
`lib/main.dart`, `lib/update.dart` reaplicados sobre a árvore
atual (Studio/avatares/reconhecedor preservados). Não testado em
aparelho: WorkManager com app fechado, toque no aviso e
permissão no Android dele.

Na mesma leva, `test/roteiro_arte_test.dart`: o teste sem data
esperava título “CELEBRAÇÃO” sempre, mas a arte nasce no tema da
época de hoje e o Natal (caixa normal aprovada) mostra
“Celebração” — o teste agora espera a caixa da época
(`temaEpocaParaData`), sem mudar o visual.

## Dabar 2.35.0 (2026-12-25, tudo acumulado, aprovado pelo Cainã)

Publicação com tudo acumulado, aprovação dele em 25/12 12:26
("Pode publicar com tudo acumulado"): avatares Oleiro/Faroleira da
2.34.0 (22 personagens, Palmas/Âncoras, Oval/Hexágono, Natal/
Oliveira, Esmeralda/Ametista), núcleo do reconhecedor local ainda
não ligado ao fluxo, conteúdo das rotinas de 23–25/12 (1 e 2
Coríntios completos — 1.661 comentários, 8.994/35.420 versículos;
10 perfis completos de santos, Basílio e Gregório separados —
29 perfis de 168 santos; 9 orações novas pt+latim gravadas nas
duas vozes profundas — 28 orações) e notificação de atualização
disponível (uma vez por versão, toque abre a tela de atualização,
linha em Configurações → Notificações, WorkManager 6h com app
fechado). Teste do roteiro corrigido para o estilo sazonal.
Sem imagens do Kiko.

## Avatares 2.36.0 (2026-12-26, rotina diária das 05:00)

Expansão integrada na árvore local sobre a 2.35.0+69 ainda NÃO
publicada (remoto em dd3094a, lotes 1–2/13; faltam 3–13 e o
cartão de aprovação expirou em 25/12). Para não publicar por
cima da frente pendente, nada foi enviado: a árvore virou
2.36.0+70 acumulando tudo (tour mantém os itens da 2.35.0 e
ganha o dos avatares novos). Personagens Ferreiro (avental de
couro, martelo) e Hortelã (cesta de mudinhas), 22 → 24, cada
um com terço, vela, livro e violão reais nas mãos e Fundo real
(folha tratada pelo processar_fundo_avatares.py); molduras
Rosas e Sinos, formatos Mandorla e Sino, resplendores Forja e
Manhã, fundos Cobre e Sálvia, cores novas de destaque (cobre
e sálvia), roupa e cabelo. Sem imagens do Kiko. Prints em
~/workspace/shema-apk/prints-avatares-26-12/ e folha em
~/workspace/dabar-avatares-2026-12-26/folha-avatares.jpg;
438/438 testes, analyze limpo nos arquivos tocados.

Envio quando o Cainã aprovar os cartões de novo: lotes 3–12 da
2.35.0 (shema-2350-lote3..12.paths), depois
shema-2360-lote14.paths (assets novos) e
shema-2360-lote15.paths (avatar.dart, prints, este arquivo), e
SÓ POR ÚLTIMO shema-2350-lote13.paths (NOVIDADES.md +
pubspec.yaml, já na 2.36.0+70) para a release sair completa.
Os testes v2110/v2250 do lote 12 já esperam 24 personagens.

## Avatares 2.37.0 (2026-12-27, rotina diária das 05:00)

Expansão integrada na árvore local sobre a 2.36.0+70 ainda NÃO
publicada (remoto segue em dd3094a, lotes 1–2/13 da 2.35.0;
cartões de aprovação expiraram e a 2.36.0 aguarda o Cainã
aprovar de novo). Para não publicar por cima da frente
pendente, nada foi enviado: a árvore virou 2.37.0+71
acumulando tudo (tour mantém os itens anteriores e ganha o
dos avatares novos). Personagens Padeiro (avental de linho,
pão rústico) e Apicultora (véu âmbar, favo de mel), 24 → 26,
cada um com terço, vela, livro e violão reais nas mãos e
Fundo real (folha tratada pelo processar_fundo_avatares.py);
molduras Colmeias e Cálices, formatos Porta e Coração (Cruz
foi testada e descartada: cortava o rosto), resplendores Mel
e Rio, fundos Mel e Ardósia, cores novas de destaque (mel e
ardósia), roupa (mostarda e petróleo) e cabelo. Sem imagens
do Kiko. Prints em ~/workspace/shema-apk/prints-avatares-27-12/
e folha em ~/workspace/dabar-avatares-2026-12-27/folha-avatares.jpg.

Envio quando o Cainã aprovar os cartões de novo: lotes 3–12
da 2.35.0 (shema-2350-lote3..12.paths), shema-2360-lote14.paths
e shema-2360-lote15.paths (2.36.0), shema-2370-lote16.paths
(assets novos) e shema-2370-lote17.paths (avatar.dart, testes,
prints, este arquivo), e SÓ POR ÚLTIMO shema-2350-lote13.paths
(NOVIDADES.md + pubspec.yaml, já na 2.37.0+71) para a release
sair completa. Os testes v2110/v2250 do lote 17 já esperam
26 personagens.

## Reconhecedor local — sombra sobe pela ponte (2026-12-27, rotina diária)

Sem versão nova nem publicação do app (árvore segue 2.37.0+71
aguardando os cartões): o acumulado da sombra (só números)
agora sobe pela ponte — backend publicado em cainalo/shem-ia
(commit 7b734139, estado `sombra`, sanitização no servidor
descarta qualquer verso/texto), app com `enviarSombra` +
`sincronizarSombraPonte` (uma vez por conjunto, na abertura e
após a fila concluir; falha não trava nada) e leitura com
`tool/ponte_fichas.py sombra`. Arquivos no
`shema-2370-lote18.paths`, enviar antes do lote 13
(NOVIDADES/pubspec) na entrega aprovada. Dourado remedido
igual (15/15 títulos, 591/591 acordes, 590/591 posição),
109/109 testes de ficha, analyze limpo; ponte sem aguardando
e ainda sem acumulado (primeira medição real só após instalar
e uma ficha nova passar). IA/ponte continua o caminho
principal. Plano em `~/workspace/shema-ia-ficha/RECONHECEDOR-LOCAL.md`.

## Avatares 2.38.0 (2026-12-28, rotina diária das 05:00)

Expansão publicada sobre a 2.37.0+71 (remoto conferido igual
ao local antes de começar). Personagens Lenhador (camisa
verde-musgo, machado) e Costureira (tecido bordado, agulha e
dedal), 26 → 28, cada um com terço, vela, livro e violão
reais nas mãos e Fundo real (folha tratada pelo
processar_fundo_avatares.py); molduras Candeias e Sementes,
formatos Torre e Barco, resplendores Floresta e Linho,
fundos Musgo e Anil, cores novas de destaque (musgo e anil),
roupa e cabelo. Sem imagens do Kiko. Prints em
~/workspace/shema-apk/prints-avatares-28-12/ e folha em
~/workspace/dabar-avatares-2026-12-28/folha-avatares.jpg.
Os pacotes de conteúdo de 26–27/12 seguem aguardando as
gravações de voz e não entraram nesta versão.

## Avatares 2.39.0 (2026-12-29, rotina diária das 05:00)

Expansão preparada LOCALMENTE sobre a 2.38.0+72, sem publicar:
a 2.38.0 (Lenhador/Costureira) segue aguardando aprovação pelos
prints e os pacotes de conteúdo de 26–28/12 seguem bloqueados
pelas 36 gravações de voz, então a 2.39.0+73 acumula para a
próxima entrega única. Personagens Moleiro (barba grisalha,
camisa de linho bege, colete marrom, saco de farinha com
espigas) e Marinheira (lenço azul-marinho, blusa listrada azul
e branca, rede de pesca dobrada), 28 → 30, cada um com terço,
vela, livro e violão reais nas mãos e Fundo real (folha tratada
pelo processar_fundo_avatares.py); molduras Ondas e Espigas,
formatos Peixe e Chama (rosto inteiro nos dois, conferido nos
prints), resplendores Trigal e Porto, fundos Areia e Petróleo,
cores novas de destaque (trigo e petróleo), roupa e cabelo.
Sem imagens do Kiko. Prints em
~/workspace/shema-apk/prints-avatares-29-12/ e folha em
~/workspace/dabar-avatares-2026-12-29/folha-avatares.jpg.
NOVIDADES.md acumula os itens da 2.39.0 e da 2.38.0, pois
nenhuma das duas foi entregue ainda.

## 2.40.0+74 (2026-12-29, publicação acumulada aprovada pelo Cainã)

Cainã aprovou pelos prints os avatares de 28/12 (Lenhador/
Costureira) e 29/12 (Moleiro/Marinheira) e mandou publicar o
acumulado. Entrou junto o conteúdo das rotinas de 26–29/12:
Apocalipse, Tobias, Esdras e Judite completos nos comentários
(1.951 comentários, 9.936/35.420 versículos); 20 perfis novos
de santos de 12 a 30/1 (49 perfis completos; São Timóteo e
São Tito separados também na base, que vai a 169 santos, chips
do dia 26/1 conferidos no print); 12 orações novas (40 no
catálogo) com as 48 gravações Serena/Forte pt+latim geradas
(tool/gerar_vozes_oracoes_2026_12_26_29.py; na Crux fidelis
latina a detecção de idioma do TTS rejeitava a estrofe do
refrão — gravada em blocos de estrofes com a pronúncia
eclesiástica "dulche" só no texto falado). Reconhecedor local:
confiança baixa do OCR marca revisão focada, só números sobem
pela ponte; backend da ponte publicado antes (cainalo/shem-ia
f1411e0, lista branca tokensBaixaConfianca/faixasBaixaConfianca,
ponte respondendo). Decisões registradas: São Canuto segue
19/1 e São Paulo eremita 15/1 no app (datas tradicionais;
Martirológio atual diverge, perfis registram); Sebastião
segundo as Atas do séc. V, dito como tal. Sem imagens do
Kiko/símbolos do Caminho, Fundo real, rolagem vertical do
avatar, fichas sem etapa/número, BIS lateral. Prints em
~/workspace/shema-apk/prints-2400/ e prints-avatares-28/29-12/.

## Avatares 2.41.0 (2026-12-30, rotina diária das 05:00)

Expansão sobre a 2.40.0+74 publicada (shema-157). Personagens
Vidreiro (túnica verde-azulada, avental de couro, vaso de vidro
azul soprado) e Rendeira (lenço e gola de renda creme, vestido
bordô, almofada de bilros), 30 → 32, cada um com terço, vela,
livro e violão reais nas mãos e Fundo real (folha tratada pelo
processar_fundo_avatares.py, conferência das 10 em
~/workspace/dabar-avatares-2026-12-30/conferencia-10.jpg, sem
halo dourado); molduras Vitrais e Rendas, formatos Estrela e
Folha (rosto inteiro nos dois), resplendores Vidro e Renda,
fundos Lagoa e Carmim, cores novas de destaque (lagoa e
carmim), roupa e cabelo. Sem imagens do Kiko/símbolos do
Caminho. Prints em ~/workspace/shema-apk/prints-avatares-30-12/.
