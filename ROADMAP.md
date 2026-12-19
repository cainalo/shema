# Roadmap — Shemá

**Shemá — a vida do Caminho, partilhada.**

Plano de construção do app: primeira versão (v1) enxuta e jogável num
encontro real, e a fila de evolução depois dela, um passo de cada vez,
aprovando antes de avançar — como na Turmora. Desenho completo em
[`DESIGN.md`](DESIGN.md); colaboração Muse ↔ ChatGPT em
[`COLABORACAO.md`](COLABORACAO.md) (reivindicar a frente lá antes de
começar).

Regras que atravessam todas as fases: só `main`, pt-BR, páginas sem
rolagem vertical, uma decisão por tela, capa antes de entrar,
consentimento/menores/recolhimento como regra dura, nada de obra, texto
ou canto protegido do Kiko Argüello ou de terceiros (só inspiração de
linguagem em vetor original), APK leve só arm64, modal de atualização
com tour a cada pacote, prints conferidos em pé e deitado, e entrega com
caminho exato de toques até a função nova.

## v1 — primeira versão jogável

Objetivo: provar a alegria do app num encontro real, sem tentar fazer
tudo. Local no aparelho + sala por QR na Wi-Fi, **sem servidor**.

### Entra na v1

1. **Base e identidade**
   - Home com capas das áreas, avatar, nome, título, moedas e botões
     **Criar sala** / **Entrar numa sala**.
   - Personagem personalizável com avatar grande e cores que não
     misturam com o fundo, reaproveitando o aprendizado da Turmora.
   - Paleta, tipografia livre (OFL conferida), símbolo vetorial original
     e som próprio em canal de mídia, com mudo visível.
2. **Sala por QR (o ambiente)**
   - Criar sala, QR de instalação e QR de entrada, lobby vivo com
     avatares, montar personagem ao entrar.
   - Votar no roteiro do encontro; o app monta a fila com os mais
     votados e o anfitrião inicia um por um.
   - Placar do encontro, reconexão sem perder voto/lugar/personagem,
     cliente antigo sem quebrar a sala, modo recolhimento do anfitrião.
3. **Cantos/Festival**
   - Ouvir, gravar minha versão (contagem, nível de áudio, ouvir antes,
     regravar ou enviar — enviar trava), partilhar na sala, favoritar.
   - Festival na sala e solo (bots de votação simulada): tema, rodadas,
     gravar, apresentação, votação com todos confirmando, resultado e
     pódio com moedas e medalha colecionável.
   - Nenhum canto, letra ou gravação protegida embutida: só o que cada
     pessoa gravar e partilhar, com denúncia e remoção.
4. **Desafios de foto na sala**
   - Tema sorteado ou votado, câmera numa tela só, ver/trocar antes de
     enviar, enviar trava, galeria da rodada, votação e resultado com
     avatar de quem votou junto da escolha.
   - Consentimento de quem aparece; menor nunca em competição pública;
     anfitrião pausa/encerra quando quiser.
5. **Preparação simples**
   - Criar/entrar com QR/ver as minhas; quadro por partes em páginas sem
     rolagem (Acolhida, Leituras, Salmo, Preces, Cantos, Altar e
     ambiente, Avisos), responsáveis com avatar, estado a
     fazer/ensaiando/pronto, áudio de ensaio, checklist final.
6. **Mural da sala e Álbum pessoal**
   - Partilhar foto/vídeo curto/áudio dentro da sala, com legenda,
     categoria, quem pode ver e confirmação de consentimento.
   - Guardar no álbum pessoal, com data, autor e legenda; autor apaga o
     que partilhou, anfitrião remove da sala.
7. **Progressão leve**
   - Ranking geral (pontos normalizados, filtro por área, bots marcados
     como bots), moedas ganhas participando, loja pequena e coleção
     inicial, tudo salvo no aparelho.
8. **Entrega**
   - Modal de atualização com imagem e tour do que mudou, bloqueando até
     atualizar sem interromper gravação ou votação.
   - APK leve só arm64, `flutter analyze` limpo, testes passando, prints
     conferidos em pé e deitado, entrega por link direto + release com o
     caminho exato de toques.

### Não entra na v1 (de propósito)

- Servidor, mural entre comunidades/cidades e conta sincronizada.
- Desafio da semana entre salas diferentes.
- Vídeo longo e edição de vídeo; desafios de vídeo ficam para a fila.
- Biblioteca grande de cantos com busca avançada.
- Comentário livre fora do mural da sala.
- Compra com dinheiro real: moeda só jogando, até decisão contrária
  explícita do Cainã.

### Critério de pronto da v1

Uma turma real consegue, sem ajuda: criar a sala, entrar pelo QR, montar
personagem, votar no roteiro, fazer um festival de cantos, um desafio
de foto e uma preparação simples, guardar o álbum e sair com moedas e
ranking salvos. Testado em aparelhos reais, com prints conferidos e APK
leve. Enquanto isso não acontecer, a v1 não está pronta — teste
automatizado não substitui aparelho real, e a entrega diz com franqueza
o que foi e o que não foi testado.

### Ordem sugerida de construção da v1

1. Base: home com capas, personagem, perfil/moedas salvos no aparelho.
2. Sala por QR: criar/entrar, lobby, votação de roteiro, reconexão.
3. Cantos/Festival solo primeiro (gravar, ouvir, votar com bots), depois
   na sala.
4. Desafios de foto na sala.
5. Preparação simples.
6. Mural da sala + Álbum pessoal.
7. Ranking, loja pequena, coleção e missões simples.
8. Modal de atualização com tour, polimento visual por prints, APK
   arm64 e teste com turma real.

## Fila depois da v1

Um passo de cada vez, com aprovação do Cainã antes de avançar e pacote
de atualização com modal + tour a cada entrega:

1. **Refinamento pelo teste real** — corrigir onde a turma travar, onde
   houver confusão ou risco de desrespeito; só depois abrir escopo novo.
2. **Cantos/Festival mais completo** — versões do mesmo canto lado a
   lado, favoritos melhores, usar canto na preparação com um toque,
   duelo de versões e formatos novos de festival.
3. **Desafios de vídeo** e desafios temáticos por tempo litúrgico,
   sempre fora da liturgia e com as mesmas regras de consentimento,
   menores e recolhimento.
4. **Preparação avançada** — votação de cantos com seleção automática
   dos mais votados, histórico de celebrações, reaproveitar preparação
   anterior, arquivar no álbum com fotos e áudios.
5. **Álbum do encontro** compartilhado por QR, com exportação bonita
   para a galeria de quem quiser guardar.
6. **Progressão e personalização** — mais acessórios, molduras, fundos e
   animações vetoriais originais na loja/coleção, missões e títulos,
   sempre sem dinheiro real até decisão contrária.
7. **Decisão de servidor** — só como desenho próprio e aprovado antes de
   qualquer código: conta, custo mensal, LGPD, privacidade, moderação
   humana e responsabilidade por conteúdo de terceiros.
8. **Se houver servidor**, liberado em pacotes: mural entre comunidades,
   cantos partilhados com busca, desafio da semana entre salas,
   sincronização entre aparelhos, denúncia com remoção global e
   notificações — cada pacote com modal de atualização e tour.

## Decisões que destravam o caminho

- **Já decididas (2026-12-19):** nome **Shemá**, assinatura “a vida do
  Caminho, partilhada”, área **Cantos/Festival**, v1 local + Wi-Fi sem
  servidor, moedas sem dinheiro real.
- **Quando chegar a hora, do Cainã:** símbolo final (sol nascente com
  cruz vazada ou peixe com sol atrás), anonimato padrão no festival,
  turma e tipo de encontro do teste real da v1, e um dia a decisão de
  servidor.

## 1.3.0 — Shemá e Liturgia Diária

- Nome exibido corrigido para **Shemá** em todo o app e docs.
- Área Liturgia Diária com calendário calculado, referências
  verificadas onde há base, fonte oficial da CNBB para o texto
  completo, reflexão/propósito originais e integração com mural e
  preparação. Evolução futura: ampliar a base verificada de
  referências sem embutir texto protegido sem licença.

## 1.4.0 local — teste real (2026-12-19)

- Home sem corte em tamanhos reais e deitado; capa entra direto, sem
  guia; toque testado em todas as áreas.
- Preparação teminha/temão completa, grupo e funções, cantos por
  etapa, sala por QR.
- Bíblia BPM embutida (73 livros, domínio público, rascunho em
  revisão) e leituras do dia na Liturgia Diária.
- Loja/moedas removidas; sem letrinha miúda no app inteiro.
- Pendente: teste em aparelho real com a turma; ampliar base
  verificada de referências litúrgicas; completar etapas paginadas do
  catálogo de cantos só com fonte conferida.

## 1.6.0 local — tempo litúrgico e arte do roteiro (2026-12-19)

- Cor do tempo no app inteiro, festas decoradas, santo do dia,
  programação por semana/dia.
- Atualização com prévia, bloqueio, conteúdo enquanto baixa e tour.
- Preparação reorganizada; arte do roteiro com baixar/partilhar/QR.
- Pendente: teste em aparelho real (QR do roteiro, galeria, WhatsApp,
  atualização); ampliar programação de solenidades e santos só com
  fonte conferida.
