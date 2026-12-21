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
  Nenhuma fonte ainda foi escolhida nesta etapa de documentação —
  **conferir** e registrar antes do primeiro build com fonte embutida.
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
- **Vozes gravadas:** as 12 orações em português gravadas em duas
  vozes (Serena e Forte) e embutidas em `assets/audio/oracoes/`
  (Opus, cerca de 2,8 MB no total). Latim e os perfis Clara/Jovem
  usam a voz do aparelho.
