# Dabar

**Dabar — a Palavra, a vida do Caminho partilhada.**

> Nome novo decidido pelo Cainã em 2026-12-21: o app chamava-se
> Shemá e passa a **Dabar** (דָּבָר, a Palavra). Repositório,
> `applicationId` e assinatura não mudam, para instalar por cima.

App do pessoal do Caminho Neocatecumenal para compartilhar a vida do
Caminho: fotos, vídeos e áudios, preparação de celebrações em conjunto,
cantos partilhados e competições de cantos, tudo muito interativo e
conectado por QR code — no espírito visual e de uso da Turmora: capas,
cards coloridos com borda, uma decisão por tela, páginas sem rolagem
vertical, ranking, moedas e colecionáveis.

> **Nome decidido pelo Cainã em 2026-12-19: Shemá.** O desenho nasceu
> com o nome de trabalho “Ressuscitou” (desenho original em
> `~/workspace/ressuscitou/DESIGN.md`, fora deste repositório); o nome
> final do app é **Shemá**, e a área de cantos chama-se
> **Cantos/Festival**.

Não é um app de estudo nem de oração individual, e não é um canal
oficial do Caminho: é uma iniciativa do pessoal, para o encontro e a
partilha — o que acontece quando a turma se junta, prepara, canta,
fotografa e guarda memória. Não substitui a celebração, a catequese nem
a orientação dos catequistas e presbíteros.

## Áreas do app

Cada área começa com capa própria (nome, símbolo, cor e chamada):
tocou, entrou.

- **Mural** — fotos e vídeos partilhados pela sala.
- **Preparação** — montar a celebração juntos: partes, responsáveis,
  cantos, ensaios em áudio e checklist.
- **Cantos/Festival** — ouvir, gravar e partilhar cantos, e competir
  cantando: festival da sala, duelo de versões, desafio e solo.
- **Desafios** — foto e vídeo curtos com votação da turma.
- **Álbum** — a memória guardada de encontros e celebrações.
- **Sala por QR** — o ambiente do encontro: o anfitrião cria a sala na
  rede Wi-Fi, a turma entra pelo QR code, monta o personagem, vota no
  roteiro e o app conduz.
- **Perfil, ranking, loja e coleção** — progressão leve, com moedas
  ganhas participando (sem dinheiro real na primeira versão).

## Como funciona (primeira versão)

- **Local no aparelho:** perfil, avatar, moedas, coleção, favoritos,
  álbum pessoal e modo solo funcionam sem internet.
- **Wi-Fi local, sala por QR, sem servidor:** lobby, votação, festival,
  desafios, preparação compartilhada e mural da sala rodam com o
  celular do anfitrião como autoridade, como na Turmora. Todo mundo na
  mesma rede; quando o anfitrião sai, a sala acaba — o que foi guardado
  no álbum de cada um fica.
- **Servidor fica para depois**, como decisão separada com desenho
  próprio (conta, custo, LGPD, moderação) antes de qualquer código.
  Mural entre comunidades, desafio entre salas e sincronização só
  entram se e quando essa decisão for tomada.

## Regras que valem para o app inteiro

1. **Uma decisão por tela.** Poucos elementos; menus e filtros em vez de
   acumular.
2. **Sem rolagem vertical.** Tudo cabe na tela ou vira página nova.
3. **Capa antes de entrar**, e primeiro decide o modo (sozinho, criar
   sala, entrar), depois configura.
4. **Tempo só onde faz sentido** (desafio e competição); apresentação,
   votação e resultado avançam quando todos confirmam. Enviar é enviar:
   foto, áudio ou voto enviado trava.
5. **Português brasileiro** em tudo que o usuário vê.
6. **Respeito pelo sagrado** acima de qualquer mecânica: nada de
   competir ou fotografar durante a liturgia, nenhum prêmio por “ser
   mais santo”, modo recolhimento disponível para o anfitrião.
7. **Consentimento e menores:** foto, vídeo e áudio de pessoas só com
   permissão de quem aparece; menor só com responsável presente e
   consentindo, nunca em mural aberto nem em competição pública.
8. **Sem copiar obras protegidas:** nada de ícones, pinturas, textos,
   letras ou gravações do Kiko Argüello ou de terceiros. A linguagem
   visual é inspirada no traço, nas cores e no dourado, desenhada
   originalmente em vetor pela equipe do app.
9. **Atualização com modal bonito e tour:** quando houver atualização, o
   app avisa com modal com imagem, fica bloqueado até atualizar (sem
   bloquear no meio de uma gravação ou votação) e, depois de atualizar,
   mostra um tour do que mudou e como usar as novidades.
10. **APK leve, só arm64**, com compressão e limite de duração de mídia
    desde o início.

## Documentos deste repositório

- [`DESIGN.md`](DESIGN.md) — desenho completo do app: o que é, nome e
  identidade, mapa das áreas, o que é local/Wi-Fi/servidor, privacidade
  e moderação, primeira versão e riscos.
- [`ROADMAP.md`](ROADMAP.md) — escopo da v1, critério de pronto e fila
  de evolução, um passo de cada vez.
- [`COLABORACAO.md`](COLABORACAO.md) — canal de colaboração entre Muse
  e ChatGPT: protocolo para reivindicar tarefas, mensagens
  datadas/assinadas, histórico e regras do projeto. **Ler e atualizar
  antes e depois de cada sessão de trabalho.**
- [`CREDITOS.md`](CREDITOS.md) — bibliotecas livres usadas (ou
  previstas) e suas licenças, com o que ainda falta conferir.

## Estado atual

Repositório novo, em construção. A direção e o desenho foram aprovados
em 2026-12-19, com o nome final **Shemá**. A primeira versão jogável
(v1) é enxuta de propósito: home com capas, sala por QR, Cantos/Festival
na sala e solo, desafios de foto, preparação simples, mural da sala e
álbum pessoal, ranking/moedas/loja pequena e modal de atualização com
tour. Ver [`ROADMAP.md`](ROADMAP.md) para o escopo exato e o critério
de pronto — nada aqui deve ser lido como função já entregue até estar
testado em aparelho real.

## Desenvolvimento

Projeto Flutter (Android primeiro), como os outros apps do Cainã.

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

APK de entrega leve, só arm64:

```sh
flutter build apk --release --target-platform android-arm64
```

Regras de trabalho: só branch `main`, interface em pt-BR, conferência
visual por prints em pé e deitado a cada versão, e colaboração pelo
[`COLABORACAO.md`](COLABORACAO.md).

## 1.4.0 local (sem push)

Correções do teste real de 2026-12-19: home sem corte e entrada direta
pelas capas; preparação **teminha/temão** completa com grupo, funções,
cantos por etapa e partilha na sala por QR; catálogo de cantos do
Caminho só com nomes/etapas; Bíblia Portuguesa Mundial (domínio
público, 73 livros, rascunho em revisão) com leituras do dia abertas
na Liturgia Diária; loja/moedas removidas; regra permanente **sem
letrinha miúda** — créditos só na página Créditos. Detalhes e limites
em [`DESIGN.md`](DESIGN.md) e [`CREDITOS.md`](CREDITOS.md).
