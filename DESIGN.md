# Dabar — desenho completo do app

> **Nome novo (2026-12-21): Dabar**, a Palavra (antes Shemá).
> Marca nova: dalet (ד) como porta aberta da gruta, chama viva
> na cor do tempo sobre o livro aberto; wordmark "dabar" com o d
> na cor do tempo. O restante do desenho segue valendo.

> Documento de desenho do app. Direção aprovada pelo Cainã em
> 2026-12-19, incluindo o **nome final: Shemá** (o desenho nasceu com o
> nome de trabalho “Ressuscitou”, em `~/workspace/ressuscitou/DESIGN.md`,
> e foi adaptado para cá com o nome novo).
> Assinatura: **“Shemá — a vida do Caminho, partilhada.”**
> A área de cantos chama-se **Cantos/Festival**.

## 1. O que é

Um app do **pessoal do Caminho Neocatecumenal**, não de uma comunidade
específica. Serve para compartilhar a vida do Caminho — fotos, vídeos e
áudios —, preparar celebrações juntos, compartilhar cantos e competir
cantando, tudo muito interativo e conectado por QR code, no estilo
visual e de uso da Turmora: capas, cards coloridos com borda, uma
decisão por tela, páginas sem rolagem vertical, ranking, moedas e
colecionáveis.

Não é um app de estudo nem de oração individual. É um app de **encontro
e partilha**: o que acontece quando o pessoal se junta, prepara, canta,
fotografa e guarda memória.

### Para quem

- Irmãos de comunidades diferentes que se encontram em celebrações,
  convivências, missões e festas.
- Equipes de preparação: salmistas, cantores, leitores, quem prepara o
  altar e o ambiente.
- Famílias e jovens que querem guardar e compartilhar fotos, vídeos e
  cantos.
- Quem está chegando e quer conhecer o clima do Caminho pelo que o
  pessoal vive.

### O que ele não é

- Não substitui a celebração, a catequese nem a orientação dos
  catequistas e presbíteros.
- Não é rede social aberta para o mundo: é um espaço do pessoal do
  Caminho, com respeito pelo sagrado.
- Não é um canal oficial do Caminho: apresenta-se como iniciativa do
  pessoal, salvo autorização real em contrário.
- Não copia obras, ícones, textos ou cantos protegidos. A linguagem
  visual é **inspirada** no traço, nas cores e no dourado associados às
  obras do Kiko Argüello, desenhada originalmente em vetor pela equipe
  do app.

## 2. Nome e identidade

### Nome: **Shemá** (decisão do Cainã, 2026-12-19)

*Shemá* — “escuta” — é curto, forte e bonito, fácil de virar marca, e
diz o coração do app: escutar a Palavra, escutar os cantos, escutar uns
aos outros. O nome de trabalho anterior, “Ressuscitou”, fica como
saudação e anúncio dentro do app (abertura, pódio, festa), sem ser o
nome do produto.

Assinatura curta, para capa e loja: **“Shemá — a vida do Caminho,
partilhada.”**

### Símbolo

Um símbolo vetorial original, simples o bastante para funcionar em
32 px:

- Um **sol nascente** de raios curtos e grossos, em dourado, sobre uma
  **linha de horizonte** que também lembra uma mesa/altar visto de
  frente.
- No centro do sol, uma **cruz** vazada (negativo), sem detalhe fino.
- Alternativa para teste visual: peixe estilizado formado por dois
  arcos, com o sol atrás. O peixe conversa com o Caminho sem copiar
  nenhum ícone existente.

Regra: nada de reproduzir ícone, pintura ou desenho específico de
qualquer artista. Inspiração é de linguagem — traço firme, cor chapada,
dourado, figuras frontais e simples — nunca de obra.


### Direção de arte: noite e dourado (decisão do Cainã, 2026-12-19)

O Cainã achou o estilo claro "um pouco sem graça" e pediu tema mais
escuro, mais inspirado nos ícones do Kiko Argüello, com as imagens
serenas em telas inteiras e datas específicas, não como imagem no card.
Vale a partir da **1.2.0**:

- **Tema escuro profundo como base**: fundo quase preto azul-noite
  (`#0D0F16`) com degradê quente, arco frontal duplo dourado atrás do
  conteúdo, estrelas e colinas profundas — moldura de ícone, figuras
  frontais simples e traço firme como linguagem, sem copiar nenhuma
  obra, ícone ou texto do Kiko ou de terceiros.
- **Dourado luminoso** (`#E8B84B`/`#F6D47C`) é a luz do app: bordas,
  títulos, selos e o sol do símbolo. Vermelho tijolo, azul, oliva,
  vinho e terracota entram vivos sobre o escuro, cada área com sua
  cor-mãe e sua superfície profunda tingida. Texto principal marfim
  (`#FFF3DC`), secundário areia dourada; contraste conferido nos prints.
- **Card é gráfico, nunca ilustração miniatura**: superfície escura
  tingida, borda dourada, sombra profunda, medalhão em arco com halo e
  ícone frontal da área, nome em dourado claro e subtítulo legível.
- **Ilustração serena só em tela inteira**: abertura do app, capa de
  cada área (tocou, entrou), tempos e datas litúrgicas, modo
  recolhimento e pódio/celebração. A imagem cobre a tela com véu da
  noite nas pontas para o texto respirar legível por cima.
- **Tempos litúrgicos** com ilustração própria: Advento (Ó Raiz de
  Jessé, 27/11–24/12), Natal e Epifania, Quaresma e Tempo Pascal
  calculados pelo cômputo da Páscoa, Assunção e Todos os Santos. Na
  home o tempo aparece como selo de texto; tocar abre a tela inteira.
  Ilustrações reaproveitadas por afinidade (sol nascente na Páscoa e no
  Natal, altar e livro na Quaresma); arte nova por tempo é evolução.
- As ilustrações existentes (`assets/capas/*.webp`, 720×900, WebP leve)
  continuam as mesmas; o que mudou é onde elas moram e o tema ao redor.

### Paleta

- **Noite** `#0D0F16` — fundo base, quase preto azulado.
- **Superfície** `#1E1B29` — card escuro; **superfície alta** `#2C2639`.
- **Dourado** `#E8B84B` e **dourado claro** `#F6D47C` — luz, borda, título.
- **Tijolo** `#DE6A4E`, **azul** `#6FA3D8`, **oliva** `#A8C686`,
  **vinho** `#D07A8C`, **terracota** `#E59A63` — cores-mãe das áreas.
- **Marfim** `#FFF3DC` — texto principal; **areia** `#D8C491` — secundário.
- **Tinta** `#17110C` — contorno, sombra e texto sobre dourado.

Simplificar continua sendo tirar elemento, não tirar cor: o escuro é
profundo, mas cada área segue colorida e reconhecível de longe.

### Tipografia

- Títulos: fonte display livre, com peso e presença, embutida no app
  com licença conferida (OFL).
- Corpo: fonte comum, legível, a mesma em todo o app, para o dedo e o
  olho aprenderem o caminho.
- Nomes de áreas curtos, de uma ou duas palavras, criativos quando der,
  com subtítulo descritivo pequeno para ninguém se perder.

### Som

- Trilha curta própria do app na home, em canal de mídia.
- Cada área com som de abertura e de vitória próprios, discretos.
- Som de confirmação, voto e prêmio sempre nos mesmos lugares, como na
  Turmora.
- Botão de mudo visível; nada de som surpresa em ambiente de
  celebração. Ao abrir, o app pergunta uma vez se pode tocar sons e
  lembra a resposta.

## 3. Regras de uso que valem para o app inteiro

Herdadas da Turmora e adaptadas:

1. **Uma decisão por tela.** Poucos elementos, menus e filtros em vez de
   acumular.
2. **Sem rolagem vertical.** Tudo cabe na tela ou vira página nova.
   Listas longas são paginadas ou filtradas.
3. **Capa antes de entrar.** Cada área começa com capa própria: nome,
   símbolo, cor e chamada. Tocou, entrou.
4. **Primeiro decide, depois configura.** Como no fluxo invertido da
   Turmora: escolher o modo (sozinho, criar sala, entrar) antes de
   montar qualquer coisa.
5. **Tempo só onde faz sentido.** Cronômetro em desafio e competição;
   apresentação, votação e resultado avançam quando todos confirmam.
6. **Enviar é enviar.** Foto, áudio ou voto enviado trava; dá para
   trocar antes de enviar.
7. **Feedback em tudo.** Botão responde, som curto, vibração leve,
   espera mostrando quem falta pelo avatar.
8. **Atualização com modal bonito e tour**, bloqueando até atualizar,
   como nos outros apps do Cainã, sem bloquear no meio de uma gravação
   ou votação.
9. **Português brasileiro** em tudo que o usuário vê.
10. **Respeito pelo sagrado** acima de qualquer mecânica: nenhuma
    brincadeira com o que é celebração, nenhuma competição durante a
    liturgia, nenhum prêmio por “ser mais santo”.

## 4. Mapa do app

Home simples, primeiros 10 segundos claros:

- Topo: avatar, nome, título, sequência de dias e moedas.
- Botão grande: **Entrar numa sala** e **Criar sala** por QR.
- Cards grandes e gráficos das áreas (medalhão, cor e nome; a
  ilustração mora na capa em tela inteira ao tocar):
  - **Mural** — fotos e vídeos partilhados.
  - **Preparação** — montar a celebração juntos.
  - **Cantos/Festival** — ouvir, gravar, partilhar e competir cantando.
  - **Desafios** — foto e vídeo com votação.
  - **Álbum** — memória guardada.
- Rodapé fixo discreto: Ranking, Loja, Coleção, Perfil.

Áreas, uma a uma:

### 4.1 Mural

O coração de partilha.

**O que é:** mural vivo de fotos e vídeos do pessoal do Caminho:
celebração, preparação, convivência, missão, festa, família.

**Fluxo tela a tela:**

1. Capa do Mural → toque entra.
2. Filtro simples por página: Tudo, Celebração, Preparação,
   Convivência, Missão, Família. Um filtro por vez, sem rolagem: grade
   paginada de cards grandes.
3. Card de foto/vídeo: imagem grande, autor com avatar, legenda curta,
   reações.
4. Toque no card: tela cheia, vídeo toca, reações e comentários curtos
   em página própria.
5. Botão **Partilhar**: escolher foto da galeria, tirar foto, gravar
   vídeo curto ou escolher vídeo da galeria.
6. Antes de enviar: legenda, categoria, quem pode ver (sala atual, meus
   favoritos, só eu) e confirmação de consentimento quando houver
   pessoas.
7. Enviado: aparece no mural da sala e, se a pessoa quiser, fica salvo
   no Álbum dela.

**Regras:** legenda curta; nada de foto de celebração sem consentimento
de quem aparece; denunciar e remover sempre acessíveis; autor pode
apagar o que partilhou.

### 4.2 Preparação

Montar a celebração juntos, sem papel perdido no grupo de mensagens.

**O que é:** quadro de preparação compartilhado por QR: partes da
celebração, responsáveis, cantos, ensaios em áudio e o que já está
pronto.

**Fluxo tela a tela:**

1. Capa da Preparação → toque entra.
2. Primeira decisão: **Criar preparação**, **Entrar com QR** ou **Ver as
   minhas**.
3. Criar: nome da celebração, data, tipo (Eucaristia, Palavra,
   convivência, outro) — uma pergunta por página.
4. Quadro da preparação: páginas por parte, sem rolagem — Acolhida,
   Leituras, Salmo, Preces, Cantos, Altar e ambiente, Avisos. Cada
   página mostra responsáveis com avatar e estado: a fazer, ensaiando,
   pronto.
5. Toque numa parte: assumir, convidar alguém da sala, anexar foto do
   ambiente, gravar áudio de ensaio, marcar pronto.
6. Cantos da celebração: escolher do Cantos/Festival, ouvir as versões
   partilhadas, votar quando houver mais de uma opção, com o app
   mostrando a mais votada e o responsável confirmando.
7. Checklist final em uma página: tudo pronto ou o que falta, com nome
   de quem falta.
8. Depois da celebração: arquivar no Álbum, com fotos e áudios da
   preparação.

**Regras:** responsável confirma a escolha final; votação ajuda, não
manda. Nenhum texto litúrgico protegido é embutido no app sem fonte e
permissão verificadas; a equipe escreve ou anexa o que usa, e o app
guarda como material da equipe.

### 4.3 Cantos/Festival

A área de cantos do Shemá, com os dois lados na mesma capa: **escutar e
partilhar** de um lado, **competir cantando** do outro. Ao entrar, a
primeira decisão é o modo: **Ouvir e gravar** ou **Festival**.

#### 4.3.1 Ouvir, gravar e partilhar cantos

**O que é:** biblioteca viva de cantos partilhados pelo pessoal, com
áudios gravados por irmãos, versões diferentes e favoritos.

**Fluxo tela a tela:**

1. Capa do Cantos/Festival → toque entra → **Ouvir e gravar**.
2. Filtros por página: Todos, Favoritos, Da minha sala, Recentes, Por
   momento da celebração.
3. Card do canto: título, quem gravou, duração, reações, botão ouvir
   grande.
4. Tela do canto: ouvir com progresso, ver outras versões do mesmo
   canto, favoritar, partilhar na sala, usar numa preparação.
5. **Gravar minha versão:** uma tela só para gravar, com contagem,
   nível de áudio, ouvir antes, regravar ou enviar. Enviar trava.
6. Antes de enviar: título do canto, momento, quem pode ouvir e
   confirmação de que a gravação é da própria pessoa ou tem permissão.

**Regras de direito autoral:** o app não embute letra, cifra ou
gravação de terceiros sem licença verificada — e isso vale em especial
para os cantos do Kiko Argüello e de qualquer outro autor: nenhum canto
protegido entra embutido no app. O que circula é o que cada pessoa
gravou e partilhou assumindo responsabilidade, com denúncia e remoção.
Títulos de cantos conhecidos podem aparecer como referência do que foi
gravado; letra completa só com fonte permitida.

#### 4.3.2 Festival — competições de cantos

A parte Turmora da área: competição leve, alegre e respeitosa.

**O que é:** festival de cantos entre pessoas ou equipes, na sala por
QR ou sozinho contra gravações partilhadas, com votação da turma,
ranking e prêmios em moedas e colecionáveis.

**Formatos:**

- **Festival da sala:** todos na mesma sala, cada um ou cada equipe
  grava ou canta ao vivo para a turma ouvir e votar.
- **Duelo de versões:** duas versões do mesmo canto, a turma vota na que
  mais tocou.
- **Desafio da semana:** tema simples, por exemplo canto de acolhida, e
  prazo para enviar. (Entre salas diferentes, só com servidor — ver
  seção 5; na v1, dentro da sala ou solo.)
- **Solo:** cantar contra versões partilhadas e contra bots de votação
  simulada, para treinar e testar.

**Fluxo tela a tela:**

1. Capa do Cantos/Festival → toque entra → **Festival**.
2. Primeira decisão: Criar festival, Entrar com QR, Desafio ou Solo.
3. Anfitrião monta o geral: tema, número de rodadas, solo ou equipe,
   tempo de gravação.
4. Participantes votam nos itens quando fizer sentido, por exemplo
   quais cantos entram, e o app seleciona os mais votados, como nas
   categorias do STOP da Turmora.
5. Rodada: tema na tela, gravar ou enviar áudio, enviar trava, espera
   mostrando quem falta.
6. Apresentação: ouvir cada versão em tela cheia, com avatar e nome só
   depois da votação, para votar pelo canto e não pela pessoa, quando o
   formato pedir anonimato.
7. Votação: uma escolha por página, sem cronômetro apertando, todos
   confirmam.
8. Resultado confronto a confronto ou pódio da rodada: votos, pontos,
   quem votou em quem quando o formato for aberto, avançando só quando
   todos confirmarem.
9. Pódio do festival: moedas, medalha colecionável, foto do pódio para
   o Mural se a turma quiser.

**Regras das competições:**

- Pontos por voto recebido mais bônus de vitória; quem perde mas recebe
  voto também pontua.
- Empate divide os pontos; desempate justo e igual em todos os
  aparelhos.
- Ninguém vota na própria versão.
- Anonimato do autor até depois dos votos nos formatos competitivos; no
  formato festa, autor aparece desde o início, e o anfitrião escolhe
  antes de começar.
- Gravação máxima curta e igual para todos; sem edição depois de
  enviar.
- Respeito: comentário só com reações e frases prontas positivas
  durante a competição; comentário livre só no Mural, com moderação.
- Prêmio é moeda e colecionável do app, nunca dinheiro, nunca vantagem
  espiritual, nunca ranking de santidade.

### 4.4 Desafios de foto e vídeo

Interação rápida para encontro, festa e convivência.

**O que é:** desafios curtos com câmera: fotografar ou filmar algo,
enviar, a turma vota.

**Exemplos de desafios:**

- O detalhe mais bonito do altar preparado.
- A cruz vista de um ângulo que ninguém repara.
- Um irmão sorrindo, com permissão dele.
- Um sinal da fé que mais te diz algo hoje, fotografado com respeito e
  sem copiar obra de ninguém para dentro do app.
- Vídeo de 10 segundos de um cântico sendo ensaiado.
- Antes e depois da preparação do ambiente.

**Fluxo tela a tela:**

1. Capa dos Desafios → toque entra.
2. Primeira decisão: Criar desafio na sala, Entrar com QR ou Desafio do
   dia solo.
3. Tema sorteado ou votado pela turma.
4. Câmera dentro do app, uma tela só, com enquadramento simples e
   botão grande.
5. Ver, trocar antes de enviar, enviar trava.
6. Galeria da rodada em tela cheia, votação, resultado com avatar de
   quem votou junto da escolha.
7. Melhores fotos e vídeos podem ir para o Mural e o Álbum, com
   consentimento.

**Regras:** consentimento de quem aparece; nada de fotografar durante
momentos em que a comunidade pede recolhimento; anfitrião pode pausar
ou encerrar desafio a qualquer momento; foto de menor só com
responsável presente e consentindo, e nunca em competição pública.

### 4.5 Sala por QR — o ambiente

A experiência em grupo desde o início, como a noite da Turmora.

**O que é:** uma sala dura o encontro inteiro. O anfitrião cria, mostra
QR de instalação e de entrada, a turma entra, monta o personagem,
navega pelas áreas, vota no que fazer e o app conduz.

**Fluxo tela a tela:**

1. Home → **Criar sala** ou **Entrar com QR**.
2. Criar: nome da sala, tipo de encontro, mostrar QR codes.
3. Entrar: ler QR, escolher nome e montar personagem com avatar grande.
4. Lobby vivo: avatares animados, quem já entrou, ranking do encontro e
   moedas.
5. Navegar pelas capas das áreas, ver do que se trata, explicação e
   regras em páginas simples.
6. Votar no roteiro do encontro: o que a turma quer fazer, o app monta
   a fila com os mais votados e o anfitrião inicia um por um.
7. Entre atividades: volta todo mundo para o ambiente, com placar do
   encontro e voto do próximo passo.
8. Encerrar: pódio do encontro, moedas creditadas uma vez, álbum do
   encontro salvo para quem quiser guardar.

**Regras:** anfitrião é a autoridade da sala; cada celular recebe só a
sua visão quando houver segredo; reconexão sem perder voto, lugar ou
personagem; quem chega entre atividades entra para a próxima votação;
cliente antigo não quebra a sala.

### 4.6 Perfil, ranking, loja e coleção

Progressão leve, sem virar obrigação.

- **Perfil:** avatar grande personalizável, nome, título bonito
  equipável, sequência de dias, medalhas, favoritos e o que a pessoa
  partilhou.
- **Ranking geral:** pontos normalizados por colocação somando
  Cantos/Festival, Desafios e participação, com filtro geral e por
  área. Bots marcados como bots quando existirem no solo.
- **Moedas:** ganhas participando, nunca compradas na primeira versão;
  sem dinheiro real e sem pay-to-win.
- **Loja:** gastar moedas em acessórios, molduras, fundos, animações e
  capas especiais de perfil, tudo vetor original.
- **Coleção:** itens e medalhas guardados, com raridade e de onde
  vieram.
- **Missões simples:** partilhar uma foto da preparação, gravar um
  ensaio, votar num festival, fotografar um detalhe bonito. Missão é
  convite, não cobrança; nada de sequência que pune quem faltou à
  celebração.

Tudo salvo no aparelho da pessoa, para quando ela voltar estar tudo lá.

### 4.7 Álbum

A memória do que foi vivido.

- Álbuns por encontro, celebração, convivência ou tema.
- Fotos, vídeos e áudios guardados com data, autor e legenda.
- Compartilhar um álbum na sala por QR, sem expor o resto do aparelho.
- Exportar fotos e vídeos escolhidos para a galeria do celular, quando
  a pessoa quiser.

## 5. O que é local, o que é Wi-Fi e o que um dia pede servidor

Honestidade técnica, sem prometer o que a primeira versão não faz:

### Local no aparelho, sem internet

- Perfil, avatar, moedas, coleção, ranking pessoal, favoritos e
  missões.
- Álbum pessoal e o que a pessoa gravou ou fotografou.
- Solo com bots de votação simulada.
- Preparações criadas e guardadas no próprio aparelho.

### Wi-Fi local, sala por QR, sem servidor

- Sala do encontro: lobby, votação, Cantos/Festival, desafios,
  preparação compartilhada e mural da sala, com o celular do anfitrião
  como autoridade, como na Turmora.
- Troca de fotos, vídeos curtos e áudios dentro da sala, com limite de
  tamanho e compressão para não travar.
- QR de instalação servido pelo anfitrião e QR de entrada na sala.

Limites honestos do Wi-Fi local: todo mundo precisa estar na mesma
rede; roteador com isolamento de clientes pode bloquear; vídeo grande
pesa; quando o anfitrião sai, a sala acaba, e o que não foi guardado no
álbum de cada um se perde.

### O que um dia pede servidor

- Mural entre comunidades e cidades, fora do encontro.
- Cantos partilhados para todo o pessoal do Caminho, com busca.
- Desafio da semana entre salas diferentes.
- Conta da pessoa sincronizada entre aparelhos.
- Moderação central, denúncia tratada fora da sala e remoção global.
- Notificação de nova partilha, preparação ou festival.

Servidor muda o jogo: custo mensal, conta, privacidade, LGPD, moderação
humana e responsabilidade por conteúdo de terceiros. Por isso a
primeira versão nasce local e Wi-Fi, e servidor entra só como decisão
separada, com desenho próprio, quando o Cainã quiser.

## 6. Privacidade, respeito e moderação

Este app lida com fé, celebração e imagem de pessoas. As regras vêm
antes das funções:

- **Consentimento:** foto e vídeo de pessoas só com permissão de quem
  aparece. Antes de enviar, o app pergunta e registra a confirmação de
  quem partilha.
- **Menores:** foto, vídeo e áudio de menor só com responsável presente
  e consentindo; nunca em mural aberto nem em competição pública; na
  dúvida, não partilha.
- **Celebração e recolhimento:** o app não incentiva fotografar, filmar
  ou competir durante a liturgia. Desafios e festival são para antes,
  depois, preparação, convivência e festa. Anfitrião pode travar a sala
  em modo recolhimento, só com preparação e avisos.
- **Quem pode ver:** toda partilha nasce privada ou só da sala. Abrir
  para mais gente é escolha explícita, nunca padrão escondido.
- **Apagar:** autor apaga o que partilhou; anfitrião remove da sala;
  pessoa fotografada pode pedir remoção ao anfitrião e, um dia com
  servidor, pela denúncia no app.
- **Moderação na sala:** anfitrião aprova ou remove partilha, pausa
  desafio, expulsa quem desrespeitar e encerra a sala. Reações prontas
  positivas nas competições reduzem comentário ofensivo.
- **Dados:** na versão local/Wi-Fi, nada sai da rede do encontro e dos
  aparelhos. Sem rastreamento, sem venda de dados, sem anúncio.
- **Direitos de imagem e de obra:** não copiar ícones, pinturas,
  textos, letras ou gravações protegidas — do Kiko Argüello ou de
  qualquer terceiro. Estilo inspirado, obra original. Canto partilhado
  é gravação de quem enviou, com responsabilidade dele e remoção se
  houver reclamação.
- **Respeito entre irmãos:** ranking é de participação e brincadeira,
  nunca de fé, santidade ou importância na comunidade.

## 7. Primeira versão jogável, enxuta

Objetivo: provar a alegria do app num encontro real, sem tentar fazer
tudo. O escopo fechado e a fila estão em [`ROADMAP.md`](ROADMAP.md).

### Entra na primeira versão

1. Home com capas, avatar, moedas e botões de sala.
2. Personagem personalizável reaproveitando o aprendizado da Turmora,
   com avatar grande e cores que não misturam com o fundo.
3. Sala por QR completa: criar, entrar, lobby, votar no roteiro, placar
   do encontro, reconexão.
4. **Cantos/Festival** na sala e solo: ouvir, gravar, partilhar, votar,
   pódio, moedas.
5. **Desafios de foto** na sala: tema, câmera, votação, resultado.
6. **Preparação** simples: quadro por partes, responsáveis, áudio de
   ensaio, checklist.
7. **Mural da sala** e **Álbum pessoal**: partilhar foto/vídeo
   curto/áudio dentro da sala e guardar no aparelho.
8. Ranking geral, moedas, loja pequena e coleção inicial.
9. Modal de atualização com tour, páginas sem rolagem, prints conferidos
   em pé e deitado, APK leve só arm64.

### Fica para depois, de propósito

- Servidor, mural entre comunidades e conta sincronizada.
- Desafio da semana entre salas.
- Vídeo longo e edição de vídeo.
- Biblioteca grande de cantos com busca avançada.
- Comentário livre fora do mural da sala.
- Compra com dinheiro real. Moeda só jogando, até decisão contrária
  explícita.

### Critério de pronto da primeira versão

Uma turma real consegue, sem ajuda: criar a sala, entrar pelo QR,
montar personagem, votar no roteiro, fazer um festival de cantos, um
desafio de foto e uma preparação simples, guardar o álbum e sair com
moedas e ranking salvos. Testado em aparelhos reais, com prints
conferidos e APK leve.

## 8. Fila de evolução

Um passo de cada vez, aprovando antes de avançar, como na Turmora.
Detalhe e ordem em [`ROADMAP.md`](ROADMAP.md):

1. **Primeira versão jogável** local e Wi-Fi, como acima.
2. Refinamento a partir de teste real com a turma: onde travar, onde
   rir, onde houver desrespeito ou confusão, corrigir.
3. Cantos/Festival mais completo: versões, favoritos, usar na
   preparação com um toque.
4. Desafios de vídeo e desafios temáticos por tempo litúrgico, sempre
   fora da liturgia.
5. Preparação avançada: votação de cantos, histórico de celebrações,
   reaproveitar preparação anterior.
6. Álbum compartilhado do encontro com exportação bonita.
7. Decisão de servidor: desenho próprio de conta, custo, LGPD e
   moderação antes de qualquer código.
8. Se houver servidor: mural entre comunidades, desafio da semana e
   sincronização, liberados em pacotes, com modal e tour a cada pacote.

## 9. Riscos e cuidados

- **Virar rede social comum:** se o mural dominar, o app perde o
  encontro. Sala, preparação e Cantos/Festival precisam continuar no
  centro.
- **Desrespeito ao sagrado:** competição e foto no lugar errado machucam
  a proposta. Modo recolhimento e regras claras desde a primeira tela.
- **Direitos autorais:** ícones, obras, textos, letras e gravações de
  terceiros — incluindo os cantos e obras do Kiko Argüello — não entram
  sem permissão. Inspiração de estilo, criação original em vetor,
  créditos de bibliotecas livres em [`CREDITOS.md`](CREDITOS.md).
- **Privacidade de imagem:** consentimento e menor são regra dura, não
  detalhe jurídico para depois.
- **Peso do APK e da mídia:** foto e vídeo incham rápido. Compressão,
  limite de duração e APK só arm64 desde o início, como aprendido na
  Turmora.
- **Wi-Fi do local:** rede fraca ou com isolamento pode quebrar a sala.
  Testar em lugar real e ter plano B: modo solo e preparação offline.
- **Escopo grande demais:** mural, preparação, Cantos/Festival,
  desafios e loja de uma vez é muito. Primeira versão enxuta e fila
  aprovada protegem o projeto.
- **Nome e marca:** o nome é **Shemá** (decisão de 2026-12-19);
  conferir se pode ser usado como nome de app sem conflito e se não
  passa impressão de app oficial do Caminho. O app deve se apresentar
  como iniciativa do pessoal, não como canal oficial, salvo autorização
  real.

## 10. Decisões

### Já decididas

1. **Nome final: Shemá** — decisão do Cainã em 2026-12-19. Assinatura:
   “a vida do Caminho, partilhada”.
2. **Área de cantos: Cantos/Festival** — ouvir/gravar/partilhar e
   competições de cantos na mesma área.
3. **Repositório novo em Flutter**, como os outros apps, com canal de
   colaboração Muse ↔ ChatGPT em [`COLABORACAO.md`](COLABORACAO.md).
4. **Primeira versão local e Wi-Fi, sem servidor**; servidor é decisão
   futura separada.
5. **Moedas só ganhando ao participar**, sem dinheiro real, até decisão
   contrária explícita.

### Ainda do Cainã, quando chegar a hora

1. **Símbolo:** sol nascente com cruz vazada ou peixe com sol atrás?
2. **Anonimato no festival:** autor secreto até depois dos votos como
   padrão, ou festa aberta desde o início?
3. **Teste real:** com qual turma e em que tipo de encontro a primeira
   versão será testada?
4. **Servidor:** se um dia entrar, com que desenho de conta, custo, LGPD
   e moderação?

## 11. Próximo passo sugerido

Com o desenho aprovado e o nome **Shemá** fechado, o próximo passo é o
**protótipo jogável da primeira versão**: home com capas, sala por QR,
Cantos/Festival e desafio de foto, com prints conferidos, para o Cainã
testar no celular antes de abrir o escopo inteiro. Ver
[`ROADMAP.md`](ROADMAP.md).

## Liturgia Diária e nome Shemá (1.3.0)

- O nome exibido é **Shemá**, com acento agudo no A, em app, capas,
  tour, página de instalação e documentação. Repositório
  (`cainalo/shema`), `applicationId` e nomes de arquivo de atualização
  ficam sem acento para não quebrar instalação nem atualização.
- Nova área **Liturgia**: capa em tela inteira e páginas simples sem
  rolagem — dia, leituras, salmo/antífonas e reflexão/propósito — com
  navegação para dias anteriores/seguintes e volta a hoje.
- O calendário é calculado no aparelho (Advento, Natal, Quaresma,
  Tríduo, Páscoa, Tempo Comum, ciclos A/B/C e I/II, cor litúrgica,
  solenidades móveis no Brasil e celebrações fixas principais).
- **Fonte e limite:** o Shemá não embute tradução bíblica nem texto
  litúrgico protegido. Mostra referências do Lecionário numa base
  verificada (domingos do Advento, 17–24 de dezembro, Natal, Ano Novo,
  Epifania, Batismo, Cinzas, Tríduo, Páscoa e Pentecostes); fora dela,
  diz claramente que a referência se confirma na Liturgia Diária
  oficial das Edições CNBB, aberta por botão. Reflexão e propósito são
  redação original do Shemá.
- Integração leve: partilhar intenção em texto ou foto do dia no mural
  (inclusive da sala) e preparar a celebração já com leituras, salmo e
  propósito anotados nas partes.

## 1.4.0 — teste real do Cainã (2026-12-19)

- **Sem letrinha miúda (regra permanente):** nada de subtítulo
  explicativo, texto explicando a página, rodapé de fonte ou guia
  antes de entrar. Só título, dado essencial e ação clara.
  Créditos e licenças ficam na página própria **Créditos** (Perfil).
- **Home sem corte:** grade calculada pela altura real (4 fileiras em
  pé, Álbum inteiro embaixo; 3 deitado), sem rolagem. Capa de área em
  tela inteira: tocou, entrou — sem guia intermediário.
- **Preparação teminha/temão:** grupo cadastrado e funções
  distribuídas. Teminha: monição ambiental, canto de entrada, 3
  leituras (monição, leitor, canto de resposta), Evangelho do
  responsável da comunidade sem canto de resposta, canto final.
  Temão: 4 celebrações — leituras em quantidade escolhida com monição
  do canto de resposta; catequeses divididas entre o grupo;
  questionário nas casas, comunidade dividida entre os membros e 3
  perguntas definidas; final igual ao teminha. Cantos escolhidos do
  catálogo por etapa; preparação partilhada e editável na sala por QR.
- **Cantos do Caminho:** só nomes e etapas (Pré-catecumenato,
  Catecumenato, Eleição, Liturgia), pesquisados no Ressuscitou
  (cn.org.br). Sem letras, partituras ou gravações. Cobertura parcial
  do repertório; fonte e limite na página de Créditos.
- **Bíblia no app:** Bíblia Portuguesa Mundial (eBible.org, `porbrbsl`),
  domínio público, 73 livros (Ester e Daniel gregos). É rascunho em
  revisão, sem aprovação eclesiástica verificada — nunca apresentar
  como tradução oficial/CNBB. Liturgia Diária abre as leituras do dia
  nesse texto; botão CNBB continua para o texto oficial.
- **Imagens:** nenhuma obra/foto do Kiko ou do Caminho copiada sem
  licença. Arte original inspirada, em tela inteira e datas
  específicas, nunca miniatura de card.
- **Sem loja e sem moedas:** removidas loja, moedas, coleção e
  recompensa em moeda. Ficam personagem/avatar e ranking leve de
  participação por pontos.

## 1.6.0 local — tempo litúrgico, atualização e arte do roteiro (2026-12-19)

- **O app acompanha o tempo litúrgico:** cor do dia tinge selos, arco,
  cards, botões e céu sobre a base escura/dourada — roxo no Advento e
  na Quaresma (deserto), verde no Tempo Comum, branco/dourado no Natal,
  Páscoa e festas, vermelho em mártires/Pentecostes/Paixão, rosa no
  Gaudete/Laetare, preto/roxo nos Fiéis Defuntos, azul/dourado mariano.
  Abertura e home mostram selo "Tempo · Cor" ao entrar.
- **Festas decoradas:** Natal (presépio/estrela), Epifania, Quaresma
  (deserto/cruz), Semana Santa, Páscoa (túmulo vazio, sem coelho),
  Pentecostes (chamas), Assunção, Todos os Santos e solenidades com
  ilustração original em tela inteira e frase curta do tempo.
  Programação muda por semana/dia: antífonas do Ó, semanas do Advento,
  Quaresma e Páscoa, faixas do Tempo Comum.
- **Santo do dia:** tela especial com ilustração, nome, uma frase e
  ações de partilhar intenção/foto. Sem biografia inventada.
- **Atualização (regra do Cainã, igual à Turmora):** modal bonito e
  dinâmico com prévia do que vai chegar (`Shema-Novidades:` na
  release), app bloqueado até baixar, conteúdo do tempo/santo/frase em
  tela inteira enquanto baixa, tour do que mudou depois de atualizar.
  Poucos elementos por página, mais páginas, sem letrinha miúda.
- **Preparação organizada:** lista de preparações; teminha abre direto
  na celebração específica; temão tem página própria (Grupo, Datas e
  as 4 celebrações em ordem); perguntas do questionário DENTRO da 3ª
  celebração; partes numeradas na ordem certinha.
- **Arte do roteiro:** cada celebração gera arte pronta na estética do
  Shemá, roteiro numerado na ordem (tema, data/hora, monição ambiental
  e quem faz, canto de entrada, cada leitura com monição/quem faz/quem
  lê/qual leitura, canto de resposta e, no temão, monição do canto;
  Evangelho quando houver; canto final). Catequeses e questionário
  também. Botões grandes: **Baixar arte** (galeria), **Partilhar**
  (WhatsApp etc.) e **Mostrar QR** — o QR carrega os dados do roteiro
  compactados, sem servidor; quem escaneia no Shemá recebe a arte.
