# Citações dos cantos — auditoria 2026-12-22

Pedido do Cainã: com a ficha reconstruída, ver as leituras que
o canto refere — referência na página do canto e nota do canto
na leitura — e fazer essas ligações também no trabalho de
reconstrução da ficha.

## Estado

- Catálogo: 242 cantos.
- Ligados antes desta leva: 112. Depois: **126**; com a ponte
  provada no aparelho na noite de 2026-12-22, **128** (114 sem
  ligação na lista fixa; a ficha reconstruída de cada um pode
  ligar sozinha pela citação impressa, ver abaixo).
- Correção do Cainã (2026-12-22 17:57): a fonte primária da
  ligação é a citação marcada na própria ficha
  reconstruída/transcrita dele. A leva abaixo veio de fonte
  externa (índice analítico do Ressuscitou + letra pública
  batendo com a Bíblia embutida) e é **provisória, falta
  conferir na ficha** de cada canto — exceto as confirmadas
  pela ponte em 2026-12-22 à noite (ver abaixo). Quando a
  ficha sincronizar pela ponte, a citação marcada nela manda
  e substitui a provisória.
- **Ponte provada no aparelho (2026-12-22 19:35):** 6 fichas
  prontas sincronizaram e 1 pendente subiu. Citações marcadas
  conferidas na ficha dele: A cabana dos pastores "Cântico
  dos Cânticos 1, 2-8" (**confirmada**, saiu o provisório),
  A ceifa das nações "João 4, 31-38" e A Espada "Ezequiel
  21, 14-22" (**ligações novas**, 126 → 128). Em revisão, sem
  ligação inventada: A cordeira de Deus "Mateus 1, 18ss; 2,
  13s.18" (ambígua, "ss"), A marcha é dura 'Canto Espiritual
  negro "Go down, Moses"' e Impropérios "Da Liturgia da
  Adoração da Cruz de Sexta-feira Santa" (não bíblicas;
  Impropérios mantém a ligação anterior Mq 6,3-5 da lista
  fixa). As 6 foram embaladas no código
  (`assets/fichas_b64/`, manifesto com 6 fichas; as 3 em
  revisão com `citacaoRevisao`). Erro de transcrição corrigido
  na cópia embalada da marcha: "Epiritual" → "Espiritual",
  como está impresso na ficha.
- **"A ti levanto meus olhos" reconstruída pelo Muse** pela
  ponte: ficha marca "Salmo 123 (122)" (pág. 27). O parser
  lia o número entre parênteses e ligaria Sl 122, errado — o
  texto é o Salmo 123 hebraico (4 versículos). Corrigido nos
  dois espelhos (`lib/citacao_ficha.dart`,
  `tool/citacao_ficha.py`): no padrão do livro o hebraico vem
  primeiro e a LXX entre parênteses. Entregue pela ponte
  (estado pronta, citação Sl 123 ligada nos dois sentidos) e
  embalada no código (manifesto com 7 fichas). Ainda
  aguardando reconstrução na ponte: A ninguém demos ocasião
  de tropeço, A Ti, Senhor, com minha voz gritando imploro,
  A Ti, Senhor levanto minha alma e A Ti, Senhor, se deve o
  louvor em Sião.
- **Ciclo seguinte da ponte (2026-12-22, noite):** a lista
  tinha crescido — 8 aguardando (as 4 acima + À vítima
  pascal, A voz do meu amado, Abba, Pai e Abraão). Todas
  reconstruídas/transcritas pelo Muse olhando a imagem,
  entregues pela ponte (estado pronta, app baixa e salva
  sozinho) e embaladas no código (manifesto: 7 → 15 fichas).
  Citações marcadas na ficha: ninguém demos "2ª Coríntios 6,
  3ss" (**revisão**, "ss" sem fim definido; a ligação 2Cor
  6,3-10 que aparece no app é da lista fixa anterior, não da
  ficha), com minha voz "Salmo 142 (141)" → Sl 142, levanto
  minha alma "Salmo 25 (24)" → Sl 25, louvor em Sião "Salmo
  65 (64)" → Sl 65, vítima pascal "Sequência da Páscoa -
  Hino lat. Victimae paschali laudes" (**revisão**, não
  bíblica), voz do meu amado "Cântico dos Cânticos 2, 8-17"
  → Ct 2,8-17 (lista fixa corrigida, era 8-14), Abba, Pai
  "Romanos 8, 15-17" → Rm 8,15-17 (lista fixa corrigida, era
  só o v. 15) e Abraão "Teofania de Mambré - Gênesis 18, 1-5"
  → Gn 18,1-5. Com minha voz, Abba e Abraão deixaram de ser
  provisórios. Contagem de cantos ligados segue **128/242**
  (os 6 ligáveis já estavam na lista fixa; ninguém demos e
  vítima pascal ficaram em revisão sem ligação nova).
- Leva nova provisória: A cabana dos pastores
  **Ct 1,2-8** (o índice traz "Cântico 1,2 ss" e a letra vai
  até "junto às tendas/cabana dos pastores", v. 8), A Ti,
  Senhor, com minha voz gritando imploro Sl 142, Abba, Pai
  Rm 8,15-17 (confirmado na ficha), Abraão Gn 18,1-5
  (confirmado na ficha), Aleluia! Louvai o Senhor Sl 150,
  Ao despertar Sl 17, Até quando? Sl 13, Balaão Nm 23,7-24,
  Graças a Iahweh Sl 136, O mesmo Deus 2Cor 4,6-10, Olhai que
  estupendo Sl 133, Quem é esta que sobe do deserto Ct 8,5-7,
  Senhor, não me corrijas na tua cólera Sl 6, Tu és formoso
  Sl 45.

## Como a ligação nasce da ficha (sem edição manual)

1. Reconstruir/transcrever (ponte do Muse ou IA) inclui ler a
   citação marcada na ficha e gravá-la em `referencia` na
   Digital. Ficha já pronta no aparelho sincroniza cópia pela
   ponte (estado `sincronizada`, sem retorno que sobrescreva)
   para o Muse ler a citação marcada, ligar e embalar. `tool/ponte_fichas.py entregar` valida livro/
   capítulo/versículos contra a Bíblia embutida
   (`tool/citacao_ficha.py`); ausente/ilegível/ambígua para a
   entrega para revisão, só segue com
   `--sem-citacao-confirmado`.
2. No aparelho, guardar a ficha registra a ligação
   (`.citacoes-fichas.json`) e ela aparece nos dois sentidos:
   referência clicável na página do canto, nota azul no
   versículo. Na abertura, `carregarCitacoesDasFichas` religa
   registro salvo, fichas reconstruídas antes desta função e
   fichas embutidas (referência do manifesto).
3. Embalar no código (`tool/embalar_ficha.py`) valida igual e
   grava `referencia`/`citacao` no manifesto; sem citação
   confirmável marca `citacaoRevisao`.
4. Citação que não valida nunca vira ligação inventada: fica
   registrada como pendência (`citacoesFichasEmRevisao`).

## Sem ligação na lista fixa (114)

### Sem passagem única conhecida na fonte (29)

Fórmulas e peças litúrgicas (salmodias, prefácios, orações
eucarísticas, antífonas, ladainhas...): não nascem de uma
passagem só; só ligam se a ficha trouxer citação impressa.

- Salmodias Para As Laudes
- Salmodia Vi
- Salmodia Para O Rosário
- Salmodia Para O Evangelho
- Prefácio Para O Tempo Pascal
- Prefácio Para O Advento E Natal
- Celebração Penitencial
- Amém, amém, amém
- Aleluia interleccional (I)
- Aleluia interleccional (II)
- Aleluia interleccional (III)
- Aleluia pascal
- Anáfora do sal
- Antífona - versículo antes do Evangelho (I)
- Antífona - versículo antes do Evangelho (II)
- Bênção da água
- Benção penitencial
- Credo
- Hino das laudes de Pentecostes
- Ladainha penitencial I
- Ladainha penitencial II
- Oração Eucarística II (Prefácio)
- Oração Eucarística II (Relato da instituição + Aclamação)
- Oração Eucarística II (Doxologia quando o “Memorial e a oferenda” faz-se recitada)
- Oração Eucarística II (Memorial, etc. até o final)
- Oração Eucarística IV
- Orações Universais
- Pregão Pascal
- Te Deum

### Aguardando a ficha confirmar (84)

Hinos, antífonas marianas, cantos de Kiko/Carmen e salmos cuja
faixa exata não deu para confirmar com segurança nesta leva
(ex.: título que aparece em dois salmos, passagem provável sem
a citação impressa conferida). Nada chutado: cada um liga
quando a ficha dele for reconstruída e a citação impressa
entrar pelo fluxo acima, ou numa leva futura com fonte.
(A cordeira de Deus e A marcha é dura saíram desta lista em
2026-12-22: a ficha sincronizou e a citação marcada não é
ligável — ambígua/não bíblica, registrada em revisão acima.
À vítima pascal saiu pelo mesmo motivo na mesma noite: ficha
reconstruída pela ponte, citação é a Sequência da Páscoa,
não bíblica, em revisão.)

- Alegria, Nasceu O Salvador
- Aleluia! Bendizei o Senhor
- Aleluia! Já chegou o reino
- Babilônia criminal
- Bendito seja Deus
- Bendito sejas, Senhor
- Cantai A Deus
- Carmen 63
- Chegue à tua presença meu clamor
- Como ovelha que vê
- Cristo É A Luz
- Dayenu
- Dia de repouso
- É paciente
- Eis-me aqui que venho em breve
- Em meio a multidão
- Em uma noite escura
- Encontraram-se dois anjos
- Estão rotas minhas ataduras
- Estendo minhas mãos
- Estou chamando-Te
- Evenu Shalom alehem
- Felicidade para o homem
- Feliz o homem
- Filhas de Jerusalém
- Gritai jubilosos
- Hino a Cristo luz
- Hino da Ascensão
- Hino da Páscoa
- Hino do Advento
- Ide e anunciai a meus irmãos
- Já vem o meu Deus
- Jerusalém reconstruída
- Leva-me ao céu
- Louvai o Senhor
- Maria, casa da benção
- Maria de Jasna Göra
- Maria, Mãe da Igreja
- Maria, Mãe do caminho ardente
- Maria, pequena Maria
- Maria, pomba incorrupta
- Misericórdia minha, misericórdia
- Não está aqui, ressuscitou
- O combate escatológico
- Ó Jesus, meu amor
- O lagareiro
- O néscio pensa que Deus não existe
- O Senhor anuncia uma notícia
- Os meninos de Belém
- Para ti morada santa
- Pentecostes
- Por que esta noite é diferente
- Que estupendo, que alegria
- Quero andar
- Quero cantar
- Ressuscitou
- Resurrexit
- Salve Rainha
- Salve Rainha dos céus
- Senhor, ajuda-me a não duvidar de Ti
- Sequência De Corpus Christi
- Sermão da montanha
- Shlom-lej Mariam
- Só a só
- Tu cobriste de vergonha a morte
- Tu que és fiel
- Uri, uri, uri urá
- Vamos já, pastores
- Vem, Espírito Santo
- Vem, Filho do homem
- Vem o Senhor
- Veni Creator
- Virgem da maravilha
- Vivei alegres
- Como o impulso que sente a ira
- Eis que o nosso espelho é o Senhor
- Hino à cruz gloriosa
- Jacó
- Tu és a minha esperança, Senhor
- Onde Te Escondeste, Amado
- Suba O Esposo Ao Lenho Do Seu Tálamo
- A pomba voou
