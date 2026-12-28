# Créditos e licenças — Shemá

**Shemá — a vida do Caminho, partilhada.**

O Shemá é construído com bibliotecas livres. Este arquivo lista as
bibliotecas usadas ou previstas para a v1, para que serve cada uma e a
licença típica de cada uma.

> **Conferir antes de cada release:** as licenças abaixo são as típicas
> de cada pacote no pub.dev, registradas de memória de projeto. Onde
> está marcado **conferir**, a licença exata (e a versão em uso) ainda
> precisa ser confirmada no pub.dev/`pubspec.lock` e no arquivo LICENSE
> do pacote antes de publicar qualquer build. Biblioteca nova só entra
> com licença livre conferida e linha nova neste arquivo. Repositório
> público: só CC0, CC BY creditado, MIT/BSD/Apache e OFL para fontes;
> kit pago ou de licença duvidosa serve só como referência, sem commitar
> arquivo.

## Bibliotecas

| Biblioteca | Para que serve no Shemá | Licença típica | Estado |
|---|---|---|---|
| [Flutter](https://flutter.dev) (SDK, inclui Dart) | Base do app: interface, animação e build Android | BSD 3-Clause | conferir versão em uso |
| `audioplayers` | Tocar trilhas, sons de interface e os áudios de cantos/ensaios, em canal de mídia | MIT | conferir |
| `qr_flutter` | Gerar os QR codes de instalação e de entrada na sala | BSD 3-Clause | conferir |
| `mobile_scanner` | Ler QR code pela câmera para entrar na sala | MIT | conferir |
| `shared_preferences` | Salvar no aparelho perfil, moedas, coleção, favoritos e preferências | BSD 3-Clause | conferir |
| `path_provider` | Pastas do aparelho para álbum, gravações e arquivos do app | BSD 3-Clause | conferir |
| `image_picker` | Escolher foto/vídeo da galeria (Mural, Desafios, Álbum, ficha do canto) | BSD 3-Clause | conferir |
| `camera` | Câmera do próprio Shemá para escanear a ficha do canto: prévia ao vivo, moldura, detecção de bordas e captura dentro do app | BSD 3-Clause | conferir |
| `record` | Gravar áudio: minha versão de canto, ensaio da preparação, festival | MIT | conferir |
| `video_player` | Tocar vídeos curtos do Mural, dos Desafios e do Álbum | BSD 3-Clause | conferir |
| `web_socket_channel` | Comunicação em tempo real da sala por QR na Wi-Fi local (anfitrião como autoridade) | BSD 3-Clause | conferir |
| `package_info_plus` | Versão do app instalada, para o modal de atualização e o tour | BSD 3-Clause | conferir |
| `confetti` | Confete de pódio, prêmio e celebração de resultado | MIT | conferir |
| `flutter_local_notifications` | Aviso local no aparelho quando a celebração estiver chegando (1 dia e 2h antes) | BSD 3-Clause | LICENSE do pacote conferido em 2026-12-19 |
| `timezone` | Fusos para agendar os avisos locais | BSD 3-Clause | LICENSE do pacote conferido em 2026-12-19 |
| `wakelock_plus` | Tela acesa na leitura da parte durante a celebração | BSD 3-Clause | LICENSE do pacote conferido em 2026-12-19 |
| `workmanager` | Checagem periódica de atualização com o app fechado (a cada 6 horas, só com internet) | MIT | LICENSE do pacote conferido em 2026-12-25 |

Observações:

- Pacotes oficiais da equipe Flutter/Dart (`shared_preferences`,
  `path_provider`, `image_picker`, `camera`, `video_player`,
  `web_socket_channel` e o próprio Flutter) costumam ser BSD 3-Clause;
  pacotes da comunidade (`audioplayers`, `mobile_scanner`, `record`,
  `confetti`) costumam ser MIT; `qr_flutter` e `package_info_plus`
  costumam ser BSD 3-Clause. **Tudo isso é o típico, não o conferido:**
  vale a licença do arquivo LICENSE da versão travada no
  `pubspec.lock` no momento da release.
- Dependências transitivas também têm licença: ao fechar uma release,
  conferir a árvore inteira (`flutter pub deps`) e acrescentar aqui
  qualquer pacote que exija atribuição.
- Se alguma licença exigir texto de atribuição dentro do app, ele entra
  numa tela “Créditos” acessível pelo Perfil, gerada a partir deste
  arquivo.

## Fontes, arte e som

- **Fontes:** só fontes livres embutidas com licença conferida (OFL ou
  equivalente), registradas aqui com nome e licença quando entrarem.
  Embutidas em base64 em `assets/fontes_b64/` (subset latino, para caber no APK) e carregadas em tempo de execução:
  - **Noto Serif** (ShemaSerif) — SIL Open Font License 1.1 (OFL).
  - Fontes do Studio de cartões, todas **SIL Open Font License 1.1
    (OFL)**, via Google Fonts, conferidas em 2026-12-24:
    Playfair Display, Great Vibes, Dancing Script,
    Mountains of Christmas, Cinzel, Cormorant Garamond, Quicksand,
    Oswald e Montserrat.
- **Arte:** símbolo, capas, avatares, acessórios, molduras e fundos são
  **vetor original** da equipe do app. A linguagem visual é inspirada
  no traço, nas cores e no dourado associados às obras do Kiko
  Argüello, sem copiar ícone, pintura, desenho ou qualquer obra dele ou
  de terceiros.
- **Textos e cantos:** nenhum texto, letra, cifra ou gravação protegida
  — do Kiko Argüello ou de qualquer autor — é embutido no app. O que
  circula é o que cada pessoa gravar, fotografar e partilhar assumindo
  responsabilidade, com denúncia e remoção.
- **Sons e trilhas:** próprios do app ou de biblioteca livre com licença
  conferida e crédito registrado aqui quando entrarem.

## Como atualizar este arquivo

1. Ao adicionar, trocar ou remover biblioteca, fonte ou asset de
   terceiro, atualizar a tabela no mesmo commit.
2. Antes de cada release, conferir licença e versão de cada linha no
   pub.dev e no `pubspec.lock`, trocando “conferir” pela licença
   confirmada e a data da conferência.
3. Registrar a conferência também no [`COLABORACAO.md`](COLABORACAO.md),
   na mensagem da entrega.

## 1.4.0 — Bíblia, cantos e imagens

- **Bíblia:** Bíblia Portuguesa Mundial, eBible.org (`porbrbsl`),
  domínio público, pacote USFM convertido por
  `tool/converter_biblia.py` para `assets/biblia/bpm.json.gz`.
  Cobertura de 73 livros católicos (Ester grego e Daniel grego).
  Limite: rascunho ainda em revisão, sem aprovação eclesiástica
  verificável; não é tradução oficial nem Lecionário/CNBB.
- **Cantos do Caminho:** apenas nomes e etapas pesquisados no
  Ressuscitou, portal do Caminho Neocatecumenal no Brasil
  (cn.org.br). Cantos de autoria de Kiko Argüello, direitos
  reservados: nenhuma letra, partitura, cifra ou gravação no app.
  Cobertura parcial (páginas públicas conferidas), não repertório
  completo oficial.
- **Imagens:** nenhuma obra, ícone, pintura ou foto do Kiko Argüello
  ou do Caminho é copiada. Ilustrações originais do Shemá, inspiradas
  na linguagem iconográfica, em telas inteiras e datas específicas.
- **Sons:** trilha e efeitos originais sintetizados
  (`tool/gerar_sons.py`), canal de mídia. Som de moeda removido junto
  com loja/moedas.
- **Ilustrações das festas (1.6.0):** Natal, Páscoa, Quaresma e
  Pentecostes são ilustrações originais geradas para o Shemá, sem
  copiar obra, ícone ou foto de terceiros.
- **Fonte da arte do roteiro:** Noto Serif Bold e Bold Italic
  (Google, SIL Open Font License 1.1), em `assets/fontes/`.
- **Ficha do canto escaneada (1.7.0):** transcrição no aparelho com
  Google ML Kit Text Recognition (plugin MIT; modelo latino do ML
  Kit) e tratamento de imagem com a biblioteca `image` (MIT). A
  ficha escaneada e a transcrição ficam só no celular da pessoa,
  nunca no repositório.

## 2.11.0 — Avatares vivos e vozes gravadas

- **Avatares vivos:** oito retratos originais gerados para o Shemá em
  estilo de ícone 2D (fundo dourado, contorno forte, auréola),
  inspirados só na linguagem dos ícones do Caminho; nenhuma obra do
  Kiko Argüello é copiada. Em `assets/avatares/`, com movimento no app.
- **Vozes gravadas:** Serena (feminina profunda) e Forte
  (masculina profunda) leem todas as orações e o terço inteiro —
  oferecimento, Angelus, mistérios, leituras dos mistérios e
  encerramento — em português e em latim, um narrador só por
  perfil, sem voz do aparelho no meio. Embutidas em
  `assets/audio/oracoes_b64/` (Opus em base64, como os avatares).
  As intenções anotadas pela pessoa são texto dinâmico: o narrador
  anuncia "Intenções" e o texto fica para ela rezar.

## 2.12.0/2.13.0/2.14.0 — Comentários e cantos na Bíblia

- **Comentários por versículo:** 845 comentários sobre passagens dos
  73 livros (toda a Bíblia, nas passagens centrais),
  cobrindo 5.574 versículos, em `lib/comentarios_biblia.dart`. São
  **redação própria do Shemá**, fiéis à tradição da Igreja, assinados
  na folha do versículo como "Comentário do Shemá" — nenhum texto
  copiado de obra protegida e nenhuma frase atribuída a santo ou
  Padre. A estrutura guarda autor e fonte por comentário para as
  próximas levas (outros livros e, um dia, comentários patrísticos em
  tradução de domínio público, sempre com a fonte registrada aqui
  antes de entrar).
- **Canto ↔ passagem:** 112 dos 242 cantos do catálogo ligados à
  passagem de onde nasceram (116 ligações; Ave Maria e outros têm
  mais de uma), em `lib/cantos_biblia.dart`. Só citações conhecidas
  e conferíveis — o título do canto é o começo do salmo/passagem ou
  a passagem é a que o canto canta (Magnificat Lc 1,46-55, Shemá
  Israel Dt 6,4-9, O Senhor é meu pastor Sl 23...). Canto sem
  citação segura fica sem ligação até a ficha dele confirmar a
  referência. Nenhuma letra, partitura ou gravação nova: só a
  citação bíblica, fato verificável. Numeração dos Salmos como na
  Bíblia embutida (hebraica).
- **Ícones dos versículos:** chama sobre o livro aberto (comentário)
  e nota musical (canto), vetor original em
  `lib/icones_versiculo.dart`, na linguagem da marca Shemá.

## 2.18.0 — Cartões das intenções

- **Imagens das categorias:** oito ilustrações originais geradas para
  o Shemá em estilo de ícone 2D dourado sobre fundo escuro — Família,
  Saúde, Fé e conversão, Trabalho e estudos, Comunidade, Gratidão,
  Almas e Paz e proteção — em `assets/intencoes/`, cerca de 1,1 MB
  no total. Nenhuma obra, ícone, pintura ou foto de terceiros é
  copiada.

## 2.20.0 (teste local) — Fundo de caverna e Aparecida dos stories

- **Fundo do app:** ilustração original gerada para o projeto
  (story 1 do Cainã, 2026-12-21), recortada sem o texto do
  story e escurecida na entrada da caverna, em
  `assets/fundo/caverna.webp`. Nenhuma obra de terceiros.
- **Ícone de Nossa Senhora do terço:** ilustração original
  gerada para o projeto (story 4 do Cainã, 2026-12-21),
  recortada com fundo transparente em
  `assets/fundo/aparecida.png`. O vetor original anterior fica
  de reserva no código.
- **Marca Dabar e launcher icon:** vetor original em código
  (`lib/marca.dart`) e PNGs gerados do mesmo desenho.

## Martirológio — imagens dos santos

Pinturas clássicas em domínio público, via Wikimedia Commons,
conferidas visualmente (santo certo, sem marca d'água), em
`assets/santos_b64/`:

- São Francisco de Assis — Ludovico Cigoli, São Francisco em
  oração (séc. XVI-XVII).
- Santo Antônio de Pádua — Bartolomé Esteban Murillo, A visão de
  Santo Antônio de Pádua (séc. XVII).
- Santo Agostinho — Philippe de Champaigne, Santo Agostinho
  (séc. XVII).
- São Tomás de Aquino — Carlo Crivelli, São Tomás de Aquino
  (séc. XV).
- São João Câncio — Tadeusz Kuntze, O milagre de São João
  Câncio (c. 1767), Museu Nacional de Cracóvia. As cenas dos
  stories dele (bom dia, aula, rua, noite) são imagens geradas
  das características pesquisadas, não pintura antiga.
- Santo Estêvão — Carlo Crivelli, Santo Estêvão (1476),
  National Gallery, Londres.
- São João Evangelista — Domenichino, São João Evangelista
  (1621–1629), National Gallery, Londres.
- Cenas dos stories dos santos (João Câncio, Estêvão, João
  Evangelista, Santos Inocentes, Tomás Becket, Félix I e
  Silvestre I) são imagens geradas das características
  pesquisadas de cada um, não pintura antiga.

Histórias e fatos dos santos são redação própria a partir de
fontes confiáveis (calendário CNBB, Vatican News, Martirológio
Romano como referência de nome/data, sem copiar o texto).
Controle de cobertura em `MARTIROLOGIO.md`.

## Terço — pinturas dos 20 mistérios

Pinturas clássicas em domínio público, via Wikimedia Commons,
conferidas visualmente (mistério certo, sem marca d'água), em
`assets/misterios_b64/`:

- Gozosos: Anunciação — Leonardo da Vinci, 1472; Visitação —
  Pontormo, 1528–29; Nascimento — Sandro Botticelli, Natividade
  Mística, 1500; Apresentação no Templo — Andrea Mantegna,
  c. 1454; Encontro no Templo — Simone Martini, 1342.
- Luminosos: Batismo — Piero della Francesca, depois de 1451;
  Bodas de Caná — Paolo Veronese, 1562–63; Anúncio do Reino —
  Carl Bloch, Sermão da Montanha, 1877; Transfiguração — Rafael,
  1516–20; Instituição da Eucaristia — Leonardo da Vinci, A
  Última Ceia, 1495–98.
- Dolorosos: Agonia no Horto — Giovanni Bellini, c. 1458–1460;
  Flagelação — Caravaggio, Cristo na coluna, c. 1607; Coroação
  de Espinhos — Caravaggio, 1602–1604; Caminho do Calvário —
  Rafael, Spasimo, c. 1516; Crucificação — Diego Velázquez,
  c. 1632.
- Gloriosos: Ressurreição — Piero della Francesca, 1463–1465;
  Ascensão — Rembrandt van Rijn, 1636; Pentecostes — El Greco,
  c. 1600; Assunção de Maria — Ticiano, Assunta dos Frari,
  1516–1518; Coroação de Maria — Diego Velázquez, 1635–1636.
