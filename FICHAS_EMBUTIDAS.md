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
