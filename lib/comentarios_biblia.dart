/// Comentários ligados aos versículos: tocar num versículo com a
/// chama acesa abre o comentário daquela passagem, para se aprofundar
/// e entender o que se está lendo.
///
/// Primeira leva (2.12.0): os quatro Evangelhos. Segunda leva
/// (2.13.0): Gênesis, Êxodo, Salmos centrais e todo o Novo
/// Testamento além dos Evangelhos, nas passagens centrais.
/// Terceira leva (2.14.0): todos os livros restantes do Antigo
/// Testamento — Levítico a Malaquias, deuterocanônicos,
/// sapienciais e profetas — e mais Salmos, nas passagens
/// centrais. Agora os 73 livros têm comentário. Os textos são redação própria do Shemá, fiéis à tradição
/// da Igreja, e a folha do versículo diz isso com todas as letras
/// ("Comentário do Shemá") — nada copiado de obra protegida, nada
/// atribuído a santo ou Padre sem fonte. A estrutura guarda autor e
/// fonte por comentário para as próximas levas entrarem livro a livro
/// (Atos, cartas, Salmos...) e, um dia, comentários patrísticos em
/// tradução de domínio público, sempre com a fonte registrada em
/// CREDITOS.md.
library;

/// Um comentário sobre uma passagem (versículo único ou faixa).
class ComentarioVersiculo {
  const ComentarioVersiculo({
    required this.livro,
    required this.capitulo,
    required this.inicio,
    required this.fim,
    required this.titulo,
    required this.texto,
    this.autor = 'Comentário do Shemá',
    this.fonte = 'Redação do Shemá, na tradição da Igreja',
  });

  /// Código do livro na Bíblia do app (MAT, MRK, LUK, JHN...).
  final String livro;
  final int capitulo;

  /// Faixa de versículos comentada (inclusive).
  final int inicio;
  final int fim;

  /// Título curto da passagem: "Deus conosco", "O filho pródigo".
  final String titulo;
  final String texto;

  /// Quem assina o comentário, como se mostra na folha do versículo.
  final String autor;

  /// De onde o texto vem (redação própria ou obra de domínio
  /// público), registrado também em CREDITOS.md.
  final String fonte;

  bool contem(String livroCodigo, int capituloVersiculo, int versiculo) =>
      livro == livroCodigo &&
      capitulo == capituloVersiculo &&
      versiculo >= inicio &&
      versiculo <= fim;

  /// "Mt 5,1-12" ou "Jo 8,12".
  String get referencia {
    final abrev = abreviaturaDoLivro(livro);
    return inicio == fim
        ? '$abrev $capitulo,$inicio'
        : '$abrev $capitulo,$inicio-$fim';
  }
}

/// Abreviatura de exibição pelo código do livro da Bíblia do app.
String abreviaturaDoLivro(String codigo) => switch (codigo) {
  'GEN' => 'Gn',
  'EXO' => 'Ex',
  'LEV' => 'Lv',
  'NUM' => 'Nm',
  'DEU' => 'Dt',
  'JOS' => 'Js',
  'JDG' => 'Jz',
  'RUT' => 'Rt',
  '1SA' => '1Sm',
  '2SA' => '2Sm',
  '1KI' => '1Rs',
  '2KI' => '2Rs',
  '1CH' => '1Cr',
  '2CH' => '2Cr',
  'EZR' => 'Esd',
  'NEH' => 'Ne',
  'TOB' => 'Tb',
  'JDT' => 'Jt',
  'ESG' => 'Est',
  '1MA' => '1Mc',
  '2MA' => '2Mc',
  'JOB' => 'Jó',
  'PSA' => 'Sl',
  'PRO' => 'Pr',
  'ECC' => 'Ecl',
  'SNG' => 'Ct',
  'WIS' => 'Sb',
  'SIR' => 'Eclo',
  'ISA' => 'Is',
  'JER' => 'Jr',
  'LAM' => 'Lm',
  'BAR' => 'Br',
  'EZK' => 'Ez',
  'DAG' => 'Dn',
  'HOS' => 'Os',
  'JOL' => 'Jl',
  'AMO' => 'Am',
  'OBA' => 'Ab',
  'JON' => 'Jn',
  'MIC' => 'Mq',
  'NAM' => 'Na',
  'HAB' => 'Hab',
  'ZEP' => 'Sf',
  'HAG' => 'Ag',
  'ZEC' => 'Zc',
  'MAL' => 'Ml',
  'MAT' => 'Mt',
  'MRK' => 'Mc',
  'LUK' => 'Lc',
  'JHN' => 'Jo',
  'ACT' => 'At',
  'ROM' => 'Rm',
  '1CO' => '1Cor',
  '2CO' => '2Cor',
  'GAL' => 'Gl',
  'EPH' => 'Ef',
  'PHP' => 'Fl',
  'COL' => 'Cl',
  '1TH' => '1Ts',
  '2TH' => '2Ts',
  '1TI' => '1Tm',
  '2TI' => '2Tm',
  'TIT' => 'Tt',
  'PHM' => 'Fm',
  'HEB' => 'Hb',
  'JAS' => 'Tg',
  '1PE' => '1Pd',
  '2PE' => '2Pd',
  '1JN' => '1Jo',
  '2JN' => '2Jo',
  '3JN' => '3Jo',
  'JUD' => 'Jd',
  'REV' => 'Ap',
  _ => codigo,
};

/// Os comentários embutidos, livro a livro. Cresce a cada leva sem
/// mudar a estrutura: basta acrescentar entradas aqui.
const comentariosBiblia = <ComentarioVersiculo>[
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 1,
    inicio: 1,
    fim: 5,
    titulo: 'No princípio, Deus cria',
    texto:
        'No princípio, Deus cria os céus e a terra e faz '
        'surgir a luz com a sua palavra. A fé católica '
        'confessa que tudo depende dele, não do acaso nem de '
        'forças rivais, e que a criação nasce boa das suas '
        'mãos. O Espírito que paira sobre as águas já anuncia '
        'a vida que Deus comunica. Contemplar o mundo é '
        'reconhecer um dom e cuidar dele com gratidão.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 1,
    inicio: 26,
    fim: 31,
    titulo: 'Imagem de Deus',
    texto:
        'Homem e mulher são criados à imagem e semelhança de '
        'Deus, com igual dignidade, chamados a viver em '
        'comunhão e a guardar a terra sem a destruir. O '
        'domínio confiado por Deus é responsabilidade de quem '
        'cuida, não licença para explorar. Ao ver tudo quanto '
        'fez, Deus declara que é muito bom: a vida humana é '
        'dom precioso desde a origem.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 2,
    inicio: 1,
    fim: 3,
    titulo: 'O descanso abençoado',
    texto:
        'Deus conclui a obra e abençoa o sétimo dia, '
        'santificando o descanso. O repouso não é prêmio por '
        'produzir, mas parte da ordem boa da criação: parar, '
        'louvar e reconhecer que a vida é dom antes de ser '
        'tarefa. Para os cristãos, o domingo celebra a '
        'ressurreição de Cristo e renova essa confiança, '
        'libertando o coração da escravidão do trabalho sem '
        'fim.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 2,
    inicio: 7,
    fim: 17,
    titulo: 'Fôlego de vida',
    texto:
        'Deus forma o homem do pó da terra e sopra nele o '
        'fôlego de vida: somos criatura frágil e, ao mesmo '
        'tempo, chamados a uma relação pessoal com ele. No '
        'jardim, o trabalho de cultivar e guardar faz parte '
        'da vocação humana. O limite dado por Deus não é '
        'capricho, mas proteção da liberdade, para que a '
        'criatura não se coloque no lugar do Criador.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 2,
    inicio: 18,
    fim: 24,
    titulo: 'Uma só carne',
    texto:
        'Não é bom que o homem esteja só: Deus cria a mulher '
        'como ajuda correspondente, carne da sua carne, em '
        'igualdade e reciprocidade. Deixar pai e mãe e '
        'unir-se à esposa, tornando-se uma só carne, revela o '
        'matrimônio como aliança de amor fiel e aberto à '
        'vida. A nudez sem vergonha mostra a harmonia '
        'original, dom que a graça de Cristo restaura e '
        'eleva.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 3,
    inicio: 1,
    fim: 7,
    titulo: 'A queda',
    texto:
        'A serpente semeia a desconfiança: apresenta Deus '
        'como quem nega e esconde, e promete ser como Deus '
        'sem Deus. Ao desobedecer, o homem e a mulher perdem '
        'a harmonia, conhecem a vergonha e passam a '
        'esconder-se. É o pecado original, ferida que marca '
        'toda a humanidade e inclina ao mal. A história '
        'mostra que a liberdade, afastada da verdade, '
        'escraviza em vez de libertar.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 3,
    inicio: 8,
    fim: 15,
    titulo: 'A primeira promessa',
    texto:
        'Depois da queda, Deus procura o homem: onde estás? '
        'Ele julga o pecado, mas não abandona a criatura. Na '
        'sentença contra a serpente brilha a primeira '
        'promessa de salvação: a descendência da mulher '
        'ferirá a cabeça do mal, ainda que ferida no '
        'calcanhar. A tradição lê aqui, com sobriedade, o '
        'anúncio do Salvador que vencerá o pecado e a morte.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 3,
    inicio: 21,
    fim: 24,
    titulo: 'Vestes e saída do jardim',
    texto:
        'Antes da saída do jardim, Deus veste o homem e a '
        'mulher com túnicas de pele: mesmo na consequência do '
        'pecado, ele cuida dos seus filhos. A expulsão e os '
        'querubins guardando o caminho da árvore da vida '
        'mostram que o paraíso não se retoma por esforço '
        'próprio. Será preciso que Deus mesmo reabra o '
        'caminho, o que ele fará em Cristo.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 4,
    inicio: 1,
    fim: 12,
    titulo: 'Onde está o teu irmão?',
    texto:
        'Caim e Abel oferecem sacrifícios, mas o coração de '
        'Caim se fecha na inveja contra o irmão. Deus o '
        'adverte a dominar o pecado que espreita à porta; '
        'mesmo assim, ele mata Abel. À pergunta onde está o '
        'teu irmão, responde com evasiva, mas o sangue clama '
        'da terra. Somos guardas uns dos outros: a fé '
        'verdadeira protege a vida do irmão.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 6,
    inicio: 13,
    fim: 22,
    titulo: 'A arca de Noé',
    texto:
        'Diante da violência que enche a terra, Deus manda '
        'Noé construir a arca e salvar sua família e os '
        'animais. Noé obedece e faz tudo como Deus lhe '
        'ordena, confiando numa palavra que ainda não vê '
        'cumprida. A arca guarda a vida no meio do juízo '
        'sobre o mal. A fé, aqui, é obediência perseverante '
        'que prepara o futuro enquanto o mundo segue '
        'distraído.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 8,
    inicio: 20,
    fim: 22,
    titulo: 'O altar de Noé',
    texto:
        'Ao sair da arca, o primeiro gesto de Noé é levantar '
        'um altar e oferecer um sacrifício de gratidão. Deus '
        'acolhe a oferta e promete não amaldiçoar de novo a '
        'terra por causa do homem, apesar da inclinação do '
        'coração humano ao mal desde a juventude. A '
        'misericórdia precede qualquer mérito: a história '
        'recomeça sustentada pela paciência de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 9,
    inicio: 8,
    fim: 17,
    titulo: 'A aliança e o arco',
    texto:
        'Deus estabelece aliança com Noé, seus descendentes e '
        'todos os seres vivos, prometendo nunca mais destruir '
        'a terra pelas águas do dilúvio. O arco nas nuvens é '
        'sinal dessa promessa gratuita, que alcança toda a '
        'criação. Antes de qualquer lei, há um Deus que se '
        'compromete com a vida. Cuidar da criação e defender '
        'a vida humana responde a essa aliança.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 11,
    inicio: 1,
    fim: 9,
    titulo: 'A torre de Babel',
    texto:
        'Em Babel, os homens querem construir uma torre que '
        'chegue ao céu e fazer um nome para si, por medo de '
        'se dispersarem. O projeto nasce do orgulho e da '
        'autossuficiência, e termina em confusão e dispersão. '
        'Deus não teme o progresso humano; ele desmascara a '
        'pretensão de salvar-se sozinho. A unidade verdadeira '
        'não nasce da soberba, mas do dom do Espírito.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 12,
    inicio: 1,
    fim: 9,
    titulo: 'A chamada de Abraão',
    texto:
        'Deus chama Abrão a deixar terra, parentela e casa do '
        'pai para ir à terra que ele mostrará, prometendo '
        'fazê-lo grande nação e bênção para todas as famílias '
        'da terra. Abrão parte sem mapa, confiando só na '
        'palavra, e levanta altares pelo caminho. A fé começa '
        'como partida: sair da segurança conhecida para viver '
        'da promessa de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 13,
    inicio: 8,
    fim: 18,
    titulo: 'Ceder e confiar',
    texto:
        'Para evitar conflito, Abrão deixa Ló escolher '
        'primeiro a terra e fica com o que restar. Quem '
        'confia na promessa não precisa disputar nem '
        'agarrar-se: pode ceder. Depois da separação, Deus '
        'renova a promessa da terra e da descendência como o '
        'pó da terra, e Abrão responde com um altar. A '
        'generosidade de quem crê abre espaço para Deus agir.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 14,
    inicio: 18,
    fim: 20,
    titulo: 'Melquisedeque',
    texto:
        'Melquisedeque, rei de Salém e sacerdote do Deus '
        'Altíssimo, traz pão e vinho, abençoa Abrão e recebe '
        'dele o dízimo. A figura misteriosa, rei e sacerdote '
        'ao mesmo tempo, será lembrada pela tradição como '
        'imagem de Cristo, sacerdote eterno, e a sua oferta '
        'de pão e vinho antecipa, em figura, o dom '
        'eucarístico. A bênção vem de Deus, não da força das '
        'armas.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 15,
    inicio: 1,
    fim: 6,
    titulo: 'A fé de Abraão',
    texto:
        'Abrão, velho e sem filhos, pergunta a Deus pela '
        'promessa. O Senhor o leva para fora, mostra as '
        'estrelas e garante uma descendência incontável. '
        'Abrão crê, e isso lhe é creditado como justiça. A fé '
        'não é otimismo nem mérito próprio: é apoiar-se na '
        'palavra de Deus contra toda evidência contrária. É '
        'essa fé confiante que a Escritura celebra em Abraão.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 17,
    inicio: 1,
    fim: 8,
    titulo: 'Aliança e nome novo',
    texto:
        'Deus se apresenta a Abrão como o Todo-Poderoso, pede '
        'que ande em sua presença e seja íntegro, e muda o '
        'seu nome para Abraão, pai de multidão. A aliança é '
        'dom e compromisso: Deus promete ser o Deus dele e da '
        'sua descendência para sempre. O nome novo marca uma '
        'identidade nova, recebida da promessa e vivida na '
        'obediência confiante.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 18,
    inicio: 1,
    fim: 15,
    titulo: 'Hospitalidade em Mambré',
    texto:
        'Junto aos carvalhos de Mambré, Abraão acolhe três '
        'visitantes com generosa hospitalidade, sem saber que '
        'acolhe o próprio Senhor. À promessa de um filho, '
        'Sara ri por dentro, pois ambos são velhos; Deus '
        'pergunta se há algo difícil para ele. A '
        'hospitalidade abre a casa à visita de Deus, e a '
        'promessa impossível lembra que a vida nasce da '
        'graça.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 18,
    inicio: 22,
    fim: 33,
    titulo: 'Abraão intercede',
    texto:
        'Diante do anúncio do juízo sobre Sodoma, Abraão '
        'intercede com ousadia e humildade, pedindo que o '
        'justo não pereça com o ímpio e descendo de cinquenta '
        'até dez justos. Deus escuta cada pedido sem se '
        'cansar. A oração de intercessão entra no coração de '
        'Deus, que não deseja a morte do pecador. Rezar pelos '
        'outros é participar da sua misericórdia.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 21,
    inicio: 1,
    fim: 7,
    titulo: 'O nascimento de Isaac',
    texto:
        'O Senhor visita Sara como havia prometido, e ela dá '
        'à luz Isaac na velhice de Abraão. O nome do menino '
        'guarda o riso: Deus fez Sara rir, e quem ouvir rirá '
        'com ela. O filho da promessa não nasce da força '
        'humana, mas da fidelidade de Deus à sua palavra. A '
        'alegria de Sara ensina a esperar contra toda '
        'esperança.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 21,
    inicio: 14,
    fim: 21,
    titulo: 'Deus ouve Ismael',
    texto:
        'Agar, expulsa para o deserto com o menino Ismael, '
        'chora quando a água acaba e afasta-se para não ver o '
        'filho morrer. Deus ouve o choro do menino, chama '
        'Agar pelo nome, abre-lhe os olhos para um poço e '
        'promete fazer de Ismael uma grande nação. Deus '
        'escuta também os esquecidos e abandonados: ninguém '
        'está fora do seu olhar.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 22,
    inicio: 1,
    fim: 19,
    titulo: 'Deus proverá',
    texto:
        'Deus pede a Abraão o filho da promessa, e ele '
        'obedece subindo o monte, dizendo que Deus proverá o '
        'cordeiro. No momento decisivo, o anjo detém a sua '
        'mão e um carneiro é oferecido no lugar de Isaac. A '
        'prova revela uma fé que entrega tudo e recebe tudo '
        'de volta. A tradição vê aqui uma figura do Pai que '
        'não poupará o próprio Filho.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 25,
    inicio: 29,
    fim: 34,
    titulo: 'Um prato de lentilhas',
    texto:
        'Esaú, faminto, vende a primogenitura a Jacó por um '
        'prato de lentilhas e despreza assim a bênção '
        'recebida. O texto não elogia a esperteza de Jacó, '
        'mas expõe a leveza de quem troca um dom grande por '
        'uma satisfação imediata. Quantas vezes fazemos o '
        'mesmo, vendendo a graça, a família ou a consciência '
        'pelo apetite do momento.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 27,
    inicio: 18,
    fim: 29,
    titulo: 'A bênção e o engano',
    texto:
        'Jacó, disfarçado, recebe de Isaac a bênção destinada '
        'a Esaú. A cena mistura promessa de Deus e engano '
        'humano: a eleição de Jacó não aprova a mentira, e '
        'ele colherá anos de fuga e de ser enganado também. '
        'Deus escreve a história da salvação mesmo com '
        'instrumentos falhos, sem chamar bem ao mal. A bênção '
        'recebida pede uma vida à altura.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 28,
    inicio: 10,
    fim: 22,
    titulo: 'A escada de Betel',
    texto:
        'Fugindo de Esaú, Jacó dorme com uma pedra por '
        'travesseiro e sonha com uma escada entre a terra e o '
        'céu, com anjos subindo e descendo. Deus renova a '
        'promessa feita a Abraão e garante: estou contigo e '
        'te guardarei por onde fores. Jacó acorda e reconhece '
        'a casa de Deus naquele lugar pobre. Deus acompanha '
        'também quem foge e recomeça.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 29,
    inicio: 31,
    fim: 35,
    titulo: 'Deus vê Lia',
    texto:
        'Lia, a esposa não amada, é vista pelo Senhor, que '
        'lhe concede filhos enquanto Raquel é estéril. Nos '
        'nomes das crianças ela confessa a sua dor e a sua '
        'esperança, até chegar a Judá e dizer: desta vez '
        'louvarei o Senhor. Deus olha para quem é posto de '
        'lado e transforma o pranto em louvor. Nenhuma vida '
        'rejeitada é invisível para ele.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 32,
    inicio: 24,
    fim: 31,
    titulo: 'A luta e o nome novo',
    texto:
        'Sozinho junto ao Jaboque, Jacó luta até o amanhecer '
        'e não solta o adversário misterioso sem receber a '
        'bênção. Sai mancando e com nome novo: Israel, porque '
        'lutou com Deus e com os homens. A fé madura passa '
        'por noites de combate, em que Deus fere e abençoa ao '
        'mesmo tempo. Quem persevera na luta sai '
        'transformado, ainda que marcado.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 33,
    inicio: 1,
    fim: 11,
    titulo: 'O abraço de Esaú',
    texto:
        'Jacó reencontra Esaú esperando vingança, mas o irmão '
        'corre ao seu encontro, abraça-o, beija-o e chora com '
        'ele. Jacó reconhece que ver o rosto de Esaú foi como '
        'ver o rosto de Deus, de tanta benevolência recebida. '
        'A reconciliação cura uma história de engano e medo. '
        'Perdoar e ser perdoado devolve aos irmãos o rosto um '
        'do outro.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 37,
    inicio: 18,
    fim: 28,
    titulo: 'José vendido',
    texto:
        'Os irmãos de José, movidos pelo ciúme dos sonhos e '
        'da preferência do pai, jogam-no numa cisterna e o '
        'vendem a mercadores a caminho do Egito. O mal parece '
        'vencer e o justo desaparece da casa do pai. Mas a '
        'história não termina na cisterna: Deus acompanha '
        'José no exílio e prepara, por caminhos tortos, a '
        'salvação de toda a família.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 39,
    inicio: 7,
    fim: 23,
    titulo: 'Fidelidade na tentação',
    texto:
        'Na casa de Potifar, José resiste dia após dia à '
        'sedução da mulher do seu senhor, dizendo que não '
        'pode pecar contra Deus, e foge deixando o manto. A '
        'fidelidade custa-lhe a prisão por uma acusação '
        'falsa, mas o Senhor está com ele também ali. Fugir '
        'da ocasião de pecado é sabedoria: a pureza guarda o '
        'coração para a missão.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 41,
    inicio: 25,
    fim: 36,
    titulo: 'Sabedoria e previdência',
    texto:
        'José interpreta os sonhos do faraó reconhecendo que '
        'Deus anuncia anos de abundância e de fome, e propõe '
        'guardar o trigo nos tempos bons para sustentar o '
        'povo nos maus. A sabedoria que vem de Deus une '
        'discernimento e previdência prática. Administrar bem '
        'os dons recebidos, pensando nos outros e no futuro, '
        'também é forma de servir.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 44,
    inicio: 18,
    fim: 34,
    titulo: 'Judá se oferece',
    texto:
        'Judá, que um dia propôs vender José, agora se '
        'oferece como escravo no lugar de Benjamim para não '
        'ver a dor do pai. É a conversão de um coração: quem '
        'antes sacrificou o irmão agora se sacrifica por ele. '
        'Deus transforma as pessoas por dentro, e a família '
        'começa a se refazer quando alguém assume a '
        'responsabilidade e se entrega pelos outros.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 45,
    inicio: 1,
    fim: 15,
    titulo: 'Eu sou José',
    texto:
        'José não se contém, manda sair todos e se dá a '
        'conhecer aos irmãos chorando: eu sou José. Em vez de '
        'vingança, consola-os dizendo que Deus o enviou '
        'adiante para preservar a vida da família. Depois '
        'abraça Benjamim e beija todos os irmãos. O perdão de '
        'José mostra que a providência de Deus pode tirar bem '
        'até do mal sofrido.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 49,
    inicio: 8,
    fim: 12,
    titulo: 'O cetro de Judá',
    texto:
        'Na bênção final, Jacó anuncia que o cetro não se '
        'apartará de Judá até que venha aquele a quem ele '
        'pertence, a quem os povos obedecerão. A imagem do '
        'leão e da videira abundante aponta para um rei '
        'futuro da tribo de Judá. A tradição cristã lê aqui '
        'uma promessa que se cumpre em Cristo, o Leão de Judá '
        'e rei dos povos.',
  ),
  ComentarioVersiculo(
    livro: 'GEN',
    capitulo: 50,
    inicio: 19,
    fim: 26,
    titulo: 'Deus transformou em bem',
    texto:
        'Depois da morte de Jacó, José tranquiliza os irmãos: '
        'vós pensastes o mal contra mim, mas Deus o '
        'transformou em bem, para conservar a vida de muitos. '
        'Ele os sustenta e lhes fala ao coração. Ao morrer, '
        'pede que levem seus ossos quando Deus visitar o '
        'povo. Gênesis termina em esperança: a promessa '
        'continua e Deus cumprirá a sua palavra.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 1,
    inicio: 8,
    fim: 14,
    titulo: 'A opressão no Egito',
    texto:
        'Um novo faraó, que não conhecia José, transforma o medo em '
        'política: escraviza Israel e tenta esmagar sua vida com '
        'trabalhos forçados. O Êxodo começa mostrando que Deus não '
        'é indiferente à injustiça. Antes de qualquer milagre, ele '
        'vê um povo oprimido e prepara a libertação. A história da '
        'salvação nasce também do grito de quem sofre.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 1,
    inicio: 15,
    fim: 21,
    titulo: 'As parteiras que temeram a Deus',
    texto:
        'Sifrá e Puá recebem ordem de matar os meninos hebreus ao '
        'nascer, mas temem a Deus e deixam as crianças viver. Duas '
        'mulheres simples desobedecem a um poder injusto e protegem '
        'a vida. Deus abençoa sua coragem. Nem toda ordem deve ser '
        'cumprida: quando uma lei manda fazer o mal, a consciência '
        'fiel sabe dizer não.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 2,
    inicio: 1,
    fim: 10,
    titulo: 'Salvo das águas',
    texto:
        'Uma mãe hebreia esconde o filho e depois o confia às águas '
        'do Nilo num cesto, enquanto a irmã vigia de longe. A filha '
        'do faraó acolhe a criança e, sem saber, devolve Moisés à '
        'própria mãe para ser amamentado. Deus prepara o libertador '
        'dentro da casa do opressor, servindo-se da ternura e da '
        'coragem de mulheres.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 2,
    inicio: 23,
    fim: 25,
    titulo: 'Deus ouve o gemido',
    texto:
        'Morto o rei do Egito, Israel continua gemendo sob a '
        'escravidão e clama. O texto diz que Deus ouviu, lembrou-se '
        'da aliança com Abraão, Isaac e Jacó, olhou para os filhos '
        'de Israel e os conheceu. A oração do povo sofredor não cai '
        'no vazio. Deus conhece a dor por dentro e começa a agir.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 3,
    inicio: 1,
    fim: 6,
    titulo: 'A sarça ardente',
    texto:
        'No deserto, Moisés vê uma sarça que arde sem se consumir e '
        'escuta: tira as sandálias, porque o lugar é santo. Deus se '
        'revela como o Deus de Abraão, de Isaac e de Jacó, e Moisés '
        'cobre o rosto. Diante do mistério, a primeira atitude não '
        'é dominar, mas adorar com reverência e escutar.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 3,
    inicio: 7,
    fim: 12,
    titulo: 'Eu estarei contigo',
    texto:
        'Deus diz que viu a aflição do povo, ouviu seu clamor e '
        'desceu para libertá-lo. Então envia Moisés ao faraó. À '
        'pergunta quem sou eu, responde com uma promessa: eu '
        'estarei contigo. A vocação não nasce da segurança de ser '
        'capaz, mas da presença de Deus, que chama pessoas frágeis '
        'para uma missão maior que elas.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 3,
    inicio: 13,
    fim: 15,
    titulo: 'Eu sou o que sou',
    texto:
        'Moisés pergunta o nome de Deus e recebe uma resposta '
        'misteriosa: Eu sou o que sou. Deus não é um ídolo que se '
        'manipula nem uma força vaga; é o Vivente, fiel às '
        'promessas feitas aos patriarcas. Conhecer seu nome é '
        'entrar em relação de confiança e adoração, sabendo que ele '
        'é, e estará com seu povo.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 4,
    inicio: 10,
    fim: 17,
    titulo: 'A boca de Moisés',
    texto:
        'Moisés resiste: não sabe falar bem e pede que Deus envie '
        'outro. Deus não retira o chamado; promete estar com sua '
        'boca e lhe dá Arão como companheiro e porta-voz. Nossas '
        'limitações não são a última palavra. Deus costuma '
        'responder às objeções não eliminando toda fraqueza, mas '
        'dando graça, ajuda e irmãos para caminhar junto.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 6,
    inicio: 2,
    fim: 9,
    titulo: 'Eu vos libertarei',
    texto:
        'Deus renova a promessa: eu sou o Senhor, vos tirarei da '
        'escravidão, vos resgatarei e vos tomarei como meu povo. '
        'Israel, porém, não escuta, esmagado pela angústia e pelo '
        'trabalho duro. A palavra de Deus precede a nossa força de '
        'acolhê-la. Mesmo quando o coração não consegue crer, ele '
        'permanece fiel à aliança.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 7,
    inicio: 14,
    fim: 25,
    titulo: 'O coração endurecido',
    texto:
        'O Nilo, fonte de vida do Egito, torna-se sangue, e o faraó '
        'endurece o coração diante do sinal. As pragas não são '
        'espetáculo: são juízo sobre um poder que escraviza e se '
        'julga dono da vida. Deus confronta a dureza humana para '
        'libertar os oprimidos. Quem se fecha à verdade acaba cego '
        'até diante do evidente.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 10,
    inicio: 21,
    fim: 29,
    titulo: 'Trevas sobre o Egito',
    texto:
        'Trevas espessas cobrem o Egito por três dias, enquanto '
        'Israel tem luz onde habita. O faraó tenta negociar uma '
        'libertação pela metade, mas Moisés não aceita deixar '
        'ninguém nem nada para trás. A liberdade que Deus quer é '
        'inteira. Também nós, por vezes, queremos sair da '
        'escravidão sem soltar tudo o que nos prende.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 12,
    inicio: 1,
    fim: 14,
    titulo: 'O cordeiro da Páscoa',
    texto:
        'Na noite da saída, cada família imola um cordeiro sem '
        'defeito, marca as portas com seu sangue e come às pressas, '
        'de cintos apertados e cajado na mão. A Páscoa de Israel é '
        'memorial da libertação e figura da Páscoa de Cristo, o '
        'Cordeiro que se entrega por nós. Deus salva e põe seu povo '
        'a caminho.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 12,
    inicio: 21,
    fim: 28,
    titulo: 'Contar aos filhos',
    texto:
        'Moisés manda aplicar o sangue do cordeiro nas portas e '
        'guardar esse rito como memorial perpétuo. Quando os filhos '
        'perguntarem o sentido da celebração, os pais contarão como '
        'o Senhor passou e poupou suas casas. A fé se transmite '
        'assim: celebrando, recordando e narrando às novas gerações '
        'o que Deus fez, para que também elas confiem.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 12,
    inicio: 31,
    fim: 42,
    titulo: 'A noite da saída',
    texto:
        'Naquela noite, o faraó manda Israel partir, e o povo sai '
        'às pressas, com a massa ainda sem fermentar. É noite de '
        'vigília para o Senhor, que tira seu povo da casa da '
        'escravidão. A libertação não é fuga sem rumo: é passagem '
        'conduzida por Deus, que depois a Igreja celebrará na '
        'vigília pascal de Cristo.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 13,
    inicio: 17,
    fim: 22,
    titulo: 'Coluna de nuvem e fogo',
    texto:
        'Deus não conduz Israel pelo caminho mais curto, mas pelo '
        'deserto, e vai à frente numa coluna de nuvem de dia e de '
        'fogo de noite, para guiar e iluminar. O povo não caminha '
        'sozinho nem às cegas. Também na vida cristã, Deus conduz '
        'por etapas, às vezes por desvios que protegem e amadurecem '
        'a fé.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 14,
    inicio: 10,
    fim: 14,
    titulo: 'Não tenhais medo',
    texto:
        'Com o mar à frente e o exército do faraó atrás, Israel '
        'grita de medo e quer voltar à escravidão. Moisés responde: '
        'não tenhais medo, ficai firmes e vede a salvação do '
        'Senhor. A fé não nega o perigo, mas recusa o pânico e a '
        'nostalgia das correntes. Deus luta pelo seu povo quando '
        'ele já não vê saída.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 14,
    inicio: 21,
    fim: 31,
    titulo: 'A passagem do mar',
    texto:
        'Durante a noite, um forte vento abre caminho no meio do '
        'mar, e Israel atravessa a pé enxuto rumo à liberdade, '
        'enquanto as águas se fecham sobre o exército egípcio. O '
        'povo vê a grande obra do Senhor e crê nele e em Moisés. A '
        'tradição da Igreja lê essa passagem também como figura do '
        'batismo, que nos liberta do pecado.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 15,
    inicio: 1,
    fim: 18,
    titulo: 'O cântico de Moisés',
    texto:
        'Depois da passagem, Moisés e Israel cantam: minha força e '
        'meu canto é o Senhor, ele foi minha salvação. O cântico '
        'termina olhando para o futuro, para o santuário e para o '
        'reinado eterno de Deus. Quem foi libertado aprende a '
        'louvar. A liturgia nasce da memória agradecida do que Deus '
        'fez e da esperança no que fará.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 16,
    inicio: 4,
    fim: 21,
    titulo: 'O maná no deserto',
    texto:
        'No deserto, Deus faz chover pão do céu e cada um recolhe a '
        'porção de cada dia; quem tenta acumular, vê o maná '
        'apodrecer. O dom ensina confiança e medida: Deus sustenta '
        'hoje e pede que não vivamos na ansiedade de garantir tudo. '
        'Esse pão do deserto prepara o coração para o verdadeiro '
        'pão do céu, Cristo.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 17,
    inicio: 1,
    fim: 7,
    titulo: 'Água da rocha',
    texto:
        'Sem água, o povo discute com Moisés e põe Deus à prova: o '
        'Senhor está no meio de nós ou não? Moisés clama, fere a '
        'rocha e a água jorra para todos beberem. Deus responde à '
        'murmuração com dom, sem deixar de nomear a dureza daquele '
        'lugar. Ele continua presente e providente mesmo quando '
        'nossa fé vacila.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 19,
    inicio: 3,
    fim: 9,
    titulo: 'Reino de sacerdotes',
    texto:
        'No Sinai, Deus recorda que carregou Israel como sobre asas '
        'de águia e propõe a aliança: se escutardes minha voz, '
        'sereis minha propriedade, reino de sacerdotes e nação '
        'santa. Antes de dar mandamentos, Deus oferece relação. A '
        'eleição não é privilégio para se fechar, mas missão de '
        'testemunhar Deus diante de todos os povos.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 19,
    inicio: 16,
    fim: 20,
    titulo: 'Deus desce ao monte',
    texto:
        'Trovões, relâmpagos, nuvem espessa e som forte de trombeta '
        'anunciam a descida do Senhor ao Sinai, e todo o povo '
        'treme. A santidade de Deus não é familiaridade leviana: '
        'ele se aproxima, mas permanece mistério que se adora com '
        'reverência. Moisés sobe ao encontro. Na nova aliança, '
        'Cristo nos aproxima de Deus sem apagar sua majestade.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 20,
    inicio: 1,
    fim: 17,
    titulo: 'Os dez mandamentos',
    texto:
        'Antes das proibições, Deus se apresenta: eu sou o Senhor '
        'teu Deus, que te tirei da escravidão. O Decálogo nasce da '
        'libertação e permanece lei moral para todos: adorar só a '
        'Deus, guardar o sábado, honrar os pais, não matar, não '
        'adulterar, não roubar, não mentir, não cobiçar. Cristo não '
        'aboliu esses mandamentos; levou-os à plenitude do amor.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 22,
    inicio: 21,
    fim: 27,
    titulo: 'Não oprimir o estrangeiro',
    texto:
        'Israel não deve oprimir o estrangeiro, a viúva nem o '
        'órfão, porque também foi estrangeiro no Egito, e Deus '
        'escuta o clamor dos pobres. A memória da escravidão vira '
        'critério de justiça: quem foi libertado não pode virar '
        'opressor. A aliança com Deus se verifica no trato com os '
        'mais fracos e indefesos.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 24,
    inicio: 3,
    fim: 8,
    titulo: 'O sangue da aliança',
    texto:
        'Moisés lê o livro da aliança, o povo promete obedecer e o '
        'sangue dos sacrifícios é aspergido sobre o altar e sobre o '
        'povo. Deus e Israel ficam ligados por um vínculo selado em '
        'sangue. Na última ceia, Cristo falará do seu sangue, '
        'sangue da nova e eterna aliança, derramado para o perdão '
        'dos pecados.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 24,
    inicio: 9,
    fim: 18,
    titulo: 'Ver Deus e comer',
    texto:
        'Moisés, Arão e os setenta anciãos sobem, veem o Deus de '
        'Israel e comem e bebem na sua presença, sem serem '
        'atingidos. Depois Moisés entra na nuvem e permanece '
        'quarenta dias no monte. A aliança culmina em comunhão e '
        'intimidade com Deus. A oração cristã também sobe, escuta e '
        'desce para servir ao povo.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 25,
    inicio: 8,
    fim: 22,
    titulo: 'Um santuário no meio do povo',
    texto:
        'Deus manda fazer um santuário para armar sua tenda no meio '
        'de Israel, com a arca da aliança e o propiciatório, de '
        'onde falará a Moisés. O Deus que libertou quer habitar '
        'junto ao povo, não ficar distante. Essa presença prepara o '
        'Emanuel, Deus conosco, e a morada de Deus entre os homens '
        'na eternidade.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 29,
    inicio: 38,
    fim: 46,
    titulo: 'Habitarei no meio deles',
    texto:
        'Dois cordeiros são oferecidos cada dia, de manhã e à '
        'tarde, em sacrifício contínuo, e Deus promete encontrar-se '
        'com Israel e habitar no meio dele. O culto diário mantém '
        'viva a aliança e ensina que a presença de Deus é dom a '
        'acolher com fidelidade. Assim saberão que eu sou o Senhor, '
        'que os tirei do Egito.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 32,
    inicio: 1,
    fim: 14,
    titulo: 'O bezerro de ouro',
    texto:
        'Enquanto Moisés demora no monte, o povo faz um bezerro de '
        'ouro e o adora como deus que o tirou do Egito. É a troca '
        'do Deus vivo por uma imagem fabricada, feita à nossa '
        'medida. Moisés intercede e Deus desiste do castigo '
        'anunciado. A idolatria continua sendo fabricar deuses '
        'controláveis em vez de adorar o Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 33,
    inicio: 12,
    fim: 23,
    titulo: 'Mostra-me a tua glória',
    texto:
        'Moisés pede que a presença de Deus caminhe com o povo, '
        'pois sem ela não vale a pena subir. Depois ousa pedir: '
        'mostra-me a tua glória. Deus o coloca na fenda da rocha e '
        'passa proclamando sua bondade, mas ninguém pode ver sua '
        'face e viver. Conhecemos Deus de verdade, mas sempre como '
        'mistério maior que nós.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 34,
    inicio: 5,
    fim: 10,
    titulo: 'Misericordioso e fiel',
    texto:
        'Após o pecado do bezerro, Deus proclama seu nome diante de '
        'Moisés: misericordioso e clemente, lento para a ira, rico '
        'em amor e fidelidade, que perdoa a iniquidade sem deixar o '
        'mal sem resposta. Moisés se prostra e pede que o Senhor '
        'caminhe no meio de um povo de dura cerviz. A aliança '
        'recomeça pela misericórdia.',
  ),
  ComentarioVersiculo(
    livro: 'EXO',
    capitulo: 40,
    inicio: 34,
    fim: 38,
    titulo: 'A glória enche a tenda',
    texto:
        'Terminada a obra, a nuvem cobre a Tenda do Encontro e a '
        'glória do Senhor enche o tabernáculo, de modo que Moisés '
        'nem consegue entrar. De dia a nuvem e de noite o fogo '
        'guiam todas as jornadas de Israel. O Êxodo termina com '
        'Deus habitando no meio do povo e conduzindo seu caminho, '
        'imagem da Igreja peregrina.',
  ),
  ComentarioVersiculo(
    livro: 'LEV',
    capitulo: 1,
    inicio: 3,
    fim: 4,
    titulo: 'A oferta voluntária',
    texto:
        'O holocausto era apresentado livremente diante do Senhor, com um animal sem defeito e com a imposição da mão do ofertante sobre a vítima. '
        'Esse gesto exprimia entrega, expiação e desejo de reconciliação, ensinando Israel que a aproximação de Deus pede dom sincero e não aparência. '
        'A tradição cristã reconhece nesses sacrifícios uma figura preparatória do sacrifício único de Cristo, Cordeiro sem mancha. '
        'Nele, a oferta perfeita não se repete, mas o fiel aprende a unir sua vida, suas renúncias e sua oração à entrega do Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'LEV',
    capitulo: 10,
    inicio: 1,
    fim: 3,
    titulo: 'Santidade no culto',
    texto:
        'Nadabe e Abiú oferecem um fogo estranho, não prescrito pelo Senhor, e a narrativa sublinha que Deus deve ser santificado por aqueles que se aproximam dele. '
        'O episódio não apresenta um Deus caprichoso, mas revela a gravidade do culto: o sagrado não pode ser manipulado segundo a vontade humana. '
        'Quem serve no santuário é chamado à reverência, à obediência e à pureza de intenção. '
        'Para a vida cristã, a lição permanece: a liturgia é dom recebido da Igreja, e a verdadeira devoção une fervor, humildade e fidelidade.',
  ),
  ComentarioVersiculo(
    livro: 'LEV',
    capitulo: 11,
    inicio: 44,
    fim: 45,
    titulo: 'Sede santos',
    texto:
        'As normas sobre alimentos puros e impuros educavam Israel para distinguir, discernir e viver separado para Deus no meio dos povos. '
        'O fundamento não é apenas ritual: o Senhor que libertou Israel do Egito pede um povo santo porque ele mesmo é santo. '
        'A pureza exterior apontava para uma conversão mais profunda do coração, das escolhas e dos costumes. '
        'Em Cristo, a santidade alcança sua plenitude e se torna participação na vida divina, vivida na caridade, na verdade e na pureza moral.',
  ),
  ComentarioVersiculo(
    livro: 'LEV',
    capitulo: 16,
    inicio: 20,
    fim: 22,
    titulo: 'O bode expiatório',
    texto:
        'No Dia da Expiação, Aarão impõe as mãos sobre o bode vivo, confessa sobre ele as iniquidades de Israel e o envia ao deserto carregando os pecados do povo. '
        'O rito tornava visível uma verdade profunda: o pecado afasta de Deus e precisa ser removido para que a aliança seja restaurada. '
        'A Igreja lê essa figura à luz de Cristo, que assume sobre si os pecados da humanidade e os leva para longe pela sua cruz. '
        'A reconciliação verdadeira nasce desse dom e pede arrependimento sincero.',
  ),
  ComentarioVersiculo(
    livro: 'LEV',
    capitulo: 17,
    inicio: 11,
    fim: 11,
    titulo: 'O sangue e a vida',
    texto:
        'A Escritura afirma que a vida da carne está no sangue e que o sangue, posto sobre o altar, realiza a expiação pela vida do ofertante. '
        'Por isso o sangue não era tratado como alimento comum: pertencia ao âmbito sagrado da vida que vem de Deus. '
        'Essa linguagem prepara a compreensão do sangue de Cristo, derramado para a remissão dos pecados e para a nova aliança. '
        'Na Eucaristia, o fiel não recebe um símbolo vazio, mas participa sacramentalmente da vida entregue do Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'LEV',
    capitulo: 19,
    inicio: 2,
    fim: 2,
    titulo: 'Santos como o Senhor',
    texto:
        'O mandamento de ser santo resume todo o chamado de Levítico e o dirige a toda a assembleia, não apenas aos sacerdotes. '
        'A santidade bíblica não é perfeccionismo nem fuga do mundo: é pertencer a Deus e refletir seu caráter na família, no trabalho e na justiça. '
        'O capítulo inteiro liga culto e vida moral, mostrando que não há adoração verdadeira separada da honestidade e da misericórdia. '
        'Jesus retoma esse horizonte ao chamar os discípulos à perfeição do amor do Pai.',
  ),
  ComentarioVersiculo(
    livro: 'LEV',
    capitulo: 19,
    inicio: 18,
    fim: 18,
    titulo: 'Amarás o teu próximo',
    texto:
        'No coração da Lei da santidade, Deus proíbe a vingança e o rancor e ordena amar o próximo como a si mesmo. '
        'O amor aqui não é sentimento passageiro, mas decisão concreta de não guardar ódio, de corrigir com verdade e de buscar o bem do outro. '
        'Jesus coloca esse mandamento ao lado do amor a Deus como síntese de toda a Lei e dos Profetas. '
        'A caridade cristã nasce dessa raiz e se alarga até o inimigo, porque Deus ama primeiro e sem medida.',
  ),
  ComentarioVersiculo(
    livro: 'LEV',
    capitulo: 19,
    inicio: 33,
    fim: 34,
    titulo: 'Amar o estrangeiro',
    texto:
        'Israel é ordenado a não oprimir o estrangeiro que vive em sua terra, mas a amá-lo como a si mesmo, lembrando que também foi estrangeiro no Egito. '
        'A memória da libertação torna-se fundamento da justiça: quem foi acolhido por Deus não pode fechar o coração ao vulnerável. '
        'A santidade pedida por Levítico inclui, portanto, proteção concreta, igualdade diante da lei e hospitalidade. '
        'Para o cristão, reconhecer Cristo no próximo necessitado prolonga esse mandamento e impede uma fé indiferente ao sofrimento alheio.',
  ),
  ComentarioVersiculo(
    livro: 'LEV',
    capitulo: 25,
    inicio: 8,
    fim: 10,
    titulo: 'O ano jubilar',
    texto:
        'Depois de sete semanas de anos, Israel devia santificar o quinquagésimo ano e proclamar a liberdade em toda a terra. '
        'No jubileu, cada um voltava à sua propriedade e à sua família, de modo que dívidas e escravidões não se tornassem definitivas. '
        'Essa instituição ensinava que a liberdade é dom de Deus e que a ordem social deve impedir a opressão permanente dos pobres. '
        'Jesus anuncia sua missão como tempo de graça e libertação, levando o jubileu ao seu cumprimento espiritual e universal.',
  ),
  ComentarioVersiculo(
    livro: 'LEV',
    capitulo: 25,
    inicio: 23,
    fim: 23,
    titulo: 'A terra é do Senhor',
    texto:
        'A terra prometida não podia ser vendida para sempre, porque ela pertence ao Senhor e Israel nela vive como estrangeiro e hóspede. '
        'Esse princípio limita a cobiça e lembra que os bens criados são administrados, não possuídos de modo absoluto e egoísta. '
        'A propriedade deve servir à vida das famílias e ao bem comum, sem excluir os pobres da herança recebida. '
        'A doutrina social católica recolhe essa intuição ao afirmar a destinação universal dos bens e a responsabilidade solidária de quem possui.',
  ),
  ComentarioVersiculo(
    livro: 'LEV',
    capitulo: 26,
    inicio: 11,
    fim: 12,
    titulo: 'Deus habita no meio do povo',
    texto:
        'A promessa central da aliança é a presença de Deus: ele coloca sua morada no meio de Israel, caminha com o povo e o reconhece como seu. '
        'As bênçãos da obediência não são prêmios externos, mas fruto de uma comunhão restaurada com o Senhor libertador. '
        'Essa promessa atravessa toda a Escritura e encontra plenitude em Cristo, Deus conosco, e no Espírito que habita na Igreja. '
        'A vida cristã é, por isso, caminhar na presença de Deus, deixando que sua proximidade transforme desejos, decisões e relações.',
  ),
  ComentarioVersiculo(
    livro: 'NUM',
    capitulo: 6,
    inicio: 24,
    fim: 26,
    titulo: 'A bênção sacerdotal',
    texto:
        'A bênção confiada a Aarão e aos seus filhos pede que o Senhor abençoe, guarde, faça resplandecer o rosto e conceda paz ao seu povo. '
        'Não é fórmula mágica, mas palavra eficaz porque vem do próprio Deus, que coloca seu nome sobre Israel. '
        'O rosto luminoso do Senhor exprime favor, proximidade e vida, enquanto a paz resume a plenitude dos bens da aliança. '
        'A Igreja continua a abençoar em nome do Pai, do Filho e do Espírito Santo, reconhecendo que toda graça desce da Trindade.',
  ),
  ComentarioVersiculo(
    livro: 'NUM',
    capitulo: 11,
    inicio: 16,
    fim: 17,
    titulo: 'Setenta anciãos',
    texto:
        'Diante do peso de conduzir um povo que murmura, Moisés recebe a ordem de reunir setenta anciãos para partilhar com ele o encargo. '
        'Deus toma do espírito que está sobre Moisés e o distribui, mostrando que a missão não depende de um homem isolado. '
        'A autoridade na aliança é serviço sustentado pelo Espírito e exercido em comunhão, não domínio pessoal. '
        'A vida da Igreja recolhe esse ensinamento na corresponsabilidade dos ministérios, sempre ordenados à unidade e ao bem do povo de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'NUM',
    capitulo: 11,
    inicio: 29,
    fim: 29,
    titulo: 'Quem dera todo o povo profetizasse',
    texto:
        'Quando Eldade e Medade profetizam no acampamento, Josué quer impedi-los, mas Moisés responde com largueza de coração. '
        'Ele deseja que todo o povo do Senhor seja profeta e receba o Espírito, sem ciúme do próprio ministério. '
        'Essa palavra antecipa a efusão do Espírito Santo, que distribui dons para a edificação comum e não para rivalidade. '
        'O verdadeiro pastor alegra-se com a ação de Deus nos outros e discerne os carismas pela fidelidade, pela caridade e pela comunhão.',
  ),
  ComentarioVersiculo(
    livro: 'NUM',
    capitulo: 14,
    inicio: 6,
    fim: 9,
    titulo: 'Não tenhais medo',
    texto:
        'Josué e Calebe rasgam as vestes diante da incredulidade do povo e afirmam que a terra prometida é muito boa. '
        'Contra o relatório do medo, eles recordam que o Senhor está com Israel e que sua proteção vale mais que a força dos adversários. '
        'A fé não nega os obstáculos, mas os interpreta à luz da promessa e da fidelidade de Deus. '
        'Também hoje, a coragem cristã nasce da confiança de que o Senhor acompanha sua Igreja e não abandona quem caminha na obediência.',
  ),
  ComentarioVersiculo(
    livro: 'NUM',
    capitulo: 17,
    inicio: 8,
    fim: 8,
    titulo: 'A vara que floresce',
    texto:
        'A vara de Aarão, colocada diante do testemunho, brota, floresce e produz amêndoas, sinal de que Deus escolheu o sacerdócio levítico. '
        'Depois das rebeliões, o sinal pacifica a disputa e mostra que o ministério sagrado nasce de eleição divina, não de ambição humana. '
        'A vida que surge da madeira seca também evoca, para a leitura cristã, a fecundidade que Deus faz nascer onde parece haver apenas morte. '
        'Cristo, sacerdote eterno, é a plenitude desse sacerdócio e fonte de vida para o povo.',
  ),
  ComentarioVersiculo(
    livro: 'NUM',
    capitulo: 20,
    inicio: 10,
    fim: 12,
    titulo: 'As águas de Meribá',
    texto:
        'Em Meribá, diante da sede e da murmuração, Moisés fere a rocha em vez de falar a ela como o Senhor ordenara. '
        'A água jorra para o povo, mas Moisés e Aarão ouvem que, por não terem confiado plenamente, não introduzirão a assembleia na terra. '
        'O episódio ensina que até os grandes servos de Deus permanecem responsáveis por obedecer e santificar o nome do Senhor diante dos outros. '
        'A graça não dispensa a conversão contínua de quem exerce autoridade.',
  ),
  ComentarioVersiculo(
    livro: 'NUM',
    capitulo: 21,
    inicio: 8,
    fim: 9,
    titulo: 'A serpente de bronze',
    texto:
        'Ferido pelas serpentes, o povo reconhece o pecado e Moisés intercede; então Deus manda levantar uma serpente de bronze sobre um poste. '
        'Quem olhava para ela, depois de picado, permanecia vivo, aprendendo a confiar na palavra e no sinal dados pelo Senhor. '
        'Jesus interpreta essa figura em relação à própria cruz: como Moisés levantou a serpente no deserto, assim o Filho do Homem deve ser levantado. '
        'A salvação vem de olhar com fé para Cristo crucificado e ressuscitado.',
  ),
  ComentarioVersiculo(
    livro: 'NUM',
    capitulo: 23,
    inicio: 19,
    fim: 19,
    titulo: 'Deus não mente',
    texto:
        'Balaão, chamado para amaldiçoar Israel, é obrigado a reconhecer que Deus não é homem para mentir nem filho de homem para se arrepender. '
        'A bênção pronunciada sobre o povo não pode ser revertida por interesse, medo ou poder humano, porque a palavra divina é fiel. '
        'Essa certeza sustenta a esperança bíblica: as promessas de Deus não dependem das oscilações das criaturas. '
        'Em Cristo, todas as promessas encontram seu sim, e a fé repousa na verdade imutável do Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'NUM',
    capitulo: 24,
    inicio: 17,
    fim: 17,
    titulo: 'Uma estrela de Jacó',
    texto:
        'No oráculo de Balaão surge a imagem de uma estrela que sai de Jacó e de um cetro que se levanta de Israel. '
        'A profecia, pronunciada por um vidente estrangeiro, aponta para um rei futuro que trará vitória e ordem ao povo da promessa. '
        'A tradição cristã leu essa palavra à luz de Cristo, luz das nações e rei de justiça e de paz. '
        'Deus pode fazer até uma boca adversária anunciar, sem o compreender plenamente, o desígnio que conduz à salvação.',
  ),
  ComentarioVersiculo(
    livro: 'NUM',
    capitulo: 27,
    inicio: 18,
    fim: 20,
    titulo: 'Josué, sucessor de Moisés',
    texto:
        'Sabendo que não entrará na terra, Moisés pede um pastor para a assembleia e Deus indica Josué, homem em quem está o espírito. '
        'Moisés impõe as mãos sobre ele diante de toda a comunidade e lhe transmite parte de sua autoridade. '
        'A sucessão ordenada protege o povo de ficar como rebanho sem pastor e mostra que a missão continua além da vida de um líder. '
        'Na Igreja, a transmissão do ministério apostólico guarda essa mesma lógica de continuidade, serviço e comunhão.',
  ),
  ComentarioVersiculo(
    livro: 'NUM',
    capitulo: 35,
    inicio: 11,
    fim: 12,
    titulo: 'Cidades de refúgio',
    texto:
        'As cidades de refúgio ofereciam proteção a quem tivesse matado alguém sem intenção, até que a comunidade julgasse o caso. '
        'Essa lei limitava a vingança do sangue e introduzia discernimento entre homicídio voluntário e acidente, defendendo a vida e a justiça. '
        'Mesmo numa sociedade antiga, a palavra de Deus educa contra a retaliação imediata e a favor de um juízo justo. '
        'O respeito pela vida humana, a presunção de inocência e a misericórdia encontram aqui uma raiz bíblica importante.',
  ),
  ComentarioVersiculo(
    livro: 'DEU',
    capitulo: 4,
    inicio: 29,
    fim: 31,
    titulo: 'Buscar a Deus de todo o coração',
    texto:
        'Mesmo anunciando o exílio como consequência da idolatria, Moisés abre uma porta de esperança: de lá, Israel buscará o Senhor e o encontrará. '
        'A condição é procurá-lo de todo o coração e de toda a alma, porque Deus é misericordioso e não esquece a aliança jurada aos pais. '
        'A conversão nunca é inútil, pois a fidelidade divina é maior que a infidelidade humana quando há arrependimento sincero. '
        'Essa palavra sustenta a penitência cristã e a confiança de que Deus acolhe quem volta para ele.',
  ),
  ComentarioVersiculo(
    livro: 'DEU',
    capitulo: 5,
    inicio: 12,
    fim: 15,
    titulo: 'O sábado da libertação',
    texto:
        'O mandamento do sábado, em Deuteronômio, é fundamentado na memória do êxodo: Israel foi escravo no Egito e o Senhor o libertou com mão forte. '
        'Por isso o descanso alcança filhos, servos, animais e o estrangeiro, impedindo que a liberdade de uns se construa sobre a exaustão de outros. '
        'Guardar o dia santo é confessar que a vida não depende só do trabalho e que Deus é o verdadeiro libertador. '
        'Para os cristãos, o domingo celebra essa libertação na ressurreição de Cristo.',
  ),
  ComentarioVersiculo(
    livro: 'DEU',
    capitulo: 6,
    inicio: 4,
    fim: 5,
    titulo: 'Ouve, Israel',
    texto:
        'O Shemá é a confissão central de Israel: o Senhor é o único Deus e deve ser amado de todo o coração, de toda a alma e com todas as forças. '
        'Antes de ser ordem, é escuta; a fé começa por acolher a palavra e reconhecer que não há outro senhor sobre a vida. '
        'Jesus confirma esse como o maior mandamento e o une ao amor ao próximo, sem separar adoração e caridade. '
        'Amar a Deus totalmente ordena afetos, inteligência, vontade e bens para o seu verdadeiro fim.',
  ),
  ComentarioVersiculo(
    livro: 'DEU',
    capitulo: 6,
    inicio: 6,
    fim: 9,
    titulo: 'A palavra no coração e na casa',
    texto:
        'As palavras do Senhor devem permanecer no coração e ser ensinadas aos filhos em casa e no caminho, ao deitar e ao levantar. '
        'A fé de Israel não é compartimento isolado, mas memória viva que atravessa o cotidiano, as conversas, os sinais e as portas da casa. '
        'Essa pedagogia protege contra o esquecimento e forma gerações capazes de reconhecer o Deus que as libertou. '
        'A família cristã recolhe esse chamado ao transmitir a fé com palavra, exemplo, oração e participação na vida da Igreja.',
  ),
  ComentarioVersiculo(
    livro: 'DEU',
    capitulo: 7,
    inicio: 7,
    fim: 8,
    titulo: 'Escolhidos por amor',
    texto:
        'Moisés desfaz qualquer orgulho nacional: Israel não foi escolhido por ser o mais numeroso, pois era o menor entre os povos. '
        'A eleição nasce do amor do Senhor e da fidelidade ao juramento feito aos patriarcas, manifestada na libertação da escravidão. '
        'A graça precede o mérito e impede que a aliança seja entendida como conquista humana. '
        'Também a vida cristã começa por dom gratuito: Deus ama primeiro, chama, redime e só então pede resposta fiel e agradecida.',
  ),
  ComentarioVersiculo(
    livro: 'DEU',
    capitulo: 8,
    inicio: 2,
    fim: 3,
    titulo: 'Nem só de pão vive o homem',
    texto:
        'O caminho do deserto é relido como pedagogia: Deus humilhou, provou e alimentou Israel com o maná para ensinar dependência e confiança. '
        'A lição é que o homem não vive só de pão, mas de toda palavra que sai da boca do Senhor. '
        'Jesus cita essa palavra ao vencer a tentação no deserto, recusando reduzir a vida às necessidades materiais e ao poder. '
        'O alimento corporal é necessário, mas só a palavra de Deus dá sentido, direção e vida plena ao coração humano.',
  ),
  ComentarioVersiculo(
    livro: 'DEU',
    capitulo: 10,
    inicio: 12,
    fim: 13,
    titulo: 'O que o Senhor pede',
    texto:
        'Moisés resume a exigência da aliança em temer o Senhor, andar nos seus caminhos, amá-lo e servi-lo de todo o coração e de toda a alma. '
        'Os mandamentos são dados para o bem do povo, não como peso arbitrário imposto por um Deus distante. '
        'Temor aqui é reverência filial diante da santidade divina, unida ao amor e à obediência confiante. '
        'A moral cristã conserva essa unidade: a lei de Deus orienta a liberdade para a verdade, para a justiça e para a felicidade verdadeira.',
  ),
  ComentarioVersiculo(
    livro: 'DEU',
    capitulo: 18,
    inicio: 15,
    fim: 18,
    titulo: 'Um profeta como Moisés',
    texto:
        'Deus promete suscitar, do meio dos irmãos, um profeta como Moisés, pondo suas palavras na boca dele para que fale tudo o que lhe for ordenado. '
        'Israel deverá escutá-lo, porque a mediação profética protege o povo do medo diante da voz divina e o conduz na verdade. '
        'A fé cristã reconhece em Jesus o profeta definitivo e mais que profeta: o Filho que revela plenamente o Pai. '
        'Escutar Cristo é, portanto, acolher a palavra última de Deus com obediência e confiança.',
  ),
  ComentarioVersiculo(
    livro: 'DEU',
    capitulo: 26,
    inicio: 5,
    fim: 9,
    titulo: 'O credo das primícias',
    texto:
        'Ao apresentar as primícias, o israelita professa a história da salvação: o pai era arameu errante, desceu ao Egito, foi oprimido e clamou ao Senhor. '
        'Deus ouviu, libertou com sinais e prodígios e conduziu o povo a uma terra que mana leite e mel. '
        'A oferta dos primeiros frutos nasce dessa memória agradecida e reconhece que a terra e seus bens são dom. '
        'A Eucaristia cristã também é ação de graças pela história da salvação cumprida em Cristo e oferecida ao Pai.',
  ),
  ComentarioVersiculo(
    livro: 'DEU',
    capitulo: 30,
    inicio: 11,
    fim: 14,
    titulo: 'A palavra está perto de ti',
    texto:
        'O mandamento de Deus não está no céu nem além do mar, a ponto de ser inacessível; a palavra está muito perto, na boca e no coração. '
        'Moisés corrige a desculpa de que obedecer seria impossível e mostra que a aliança pode ser vivida na existência concreta. '
        'A proximidade da palavra não elimina o esforço, mas revela que Deus já se aproximou e capacita o povo para a resposta. '
        'Em Cristo, a Palavra se fez carne e habita entre nós, tornando ainda mais próxima a salvação.',
  ),
  ComentarioVersiculo(
    livro: 'DEU',
    capitulo: 30,
    inicio: 19,
    fim: 20,
    titulo: 'Escolhe a vida',
    texto:
        'Diante de Israel são postos a vida e a morte, a bênção e a maldição, e Moisés exorta o povo a escolher a vida. '
        'Escolher a vida significa amar o Senhor, escutar sua voz e apegar-se a ele, fonte dos dias e da permanência na terra prometida. '
        'Deus respeita a liberdade humana, mas não a deixa sem direção: mostra o caminho e chama à decisão responsável. '
        'A conversão cristã renova essa escolha cada dia, rejeitando o pecado e abraçando a vida nova em Cristo.',
  ),
  ComentarioVersiculo(
    livro: 'DEU',
    capitulo: 34,
    inicio: 10,
    fim: 12,
    titulo: 'Moisés, profeta sem igual',
    texto:
        'O livro termina reconhecendo que nunca mais se levantou em Israel um profeta como Moisés, a quem o Senhor conhecia face a face. '
        'Sua grandeza está nos sinais, na intercessão e na fidelidade com que conduziu o povo até as portas da promessa, sem nela entrar. '
        'A morte de Moisés fora da terra lembra que nenhum mediador humano esgota o desígnio de Deus. '
        'Cristo, maior que Moisés, introduz definitivamente o povo na herança eterna e revela o Pai com autoridade de Filho.',
  ),
  ComentarioVersiculo(
    livro: 'JOS',
    capitulo: 1,
    inicio: 5,
    fim: 9,
    titulo: 'Sê forte e corajoso',
    texto:
        'Deus não promete a Josué uma vida sem combate, mas a sua presença fiel em cada passo da missão. '
        'A coragem pedida nasce da escuta da Lei e da certeza de que o Senhor não abandona quem ele chama. '
        'Para o cristão, essa palavra sustenta a perseverança: a força não vem de nós mesmos, mas da graça que acompanha a obediência. '
        'Quem medita a Palavra dia e noite aprende a agir sem medo, porque sabe em quem colocou a confiança.',
  ),
  ComentarioVersiculo(
    livro: 'JOS',
    capitulo: 2,
    inicio: 8,
    fim: 11,
    titulo: 'A fé de Raab',
    texto:
        'Raab, mulher de Jericó e fora do povo da aliança, reconhece que o Senhor é Deus no céu e na terra. '
        'A sua confissão mostra que a fé verdadeira pode nascer onde menos se espera, quando o coração se abre à verdade. '
        'Deus acolhe quem se volta para ele, sem ficar preso ao passado nem à origem da pessoa. '
        'Na genealogia de Jesus, Raab aparece como sinal de que a misericórdia prepara, desde longe, a salvação de todos os povos.',
  ),
  ComentarioVersiculo(
    livro: 'JOS',
    capitulo: 3,
    inicio: 13,
    fim: 17,
    titulo: 'A travessia do Jordão',
    texto:
        'A arca da aliança entra primeiro nas águas, e só então o Jordão se abre para o povo passar. '
        'Não é a força de Israel que vence o rio, mas a presença de Deus que vai à frente dos seus. '
        'A cena recorda a passagem do mar e anuncia que o Senhor conduz o seu povo em cada nova etapa. '
        'Na vida cristã, o batismo é essa travessia: passamos da escravidão do pecado para a liberdade dos filhos de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'JOS',
    capitulo: 4,
    inicio: 19,
    fim: 24,
    titulo: 'As pedras da memória',
    texto:
        'As doze pedras levantadas em Guilgal não são um monumento ao orgulho, mas um sinal para as gerações futuras. '
        'Quando os filhos perguntarem o sentido daquelas pedras, os pais contarão o que Deus fez pelo seu povo. '
        'A fé vive de memória agradecida: quem esquece os benefícios recebidos facilmente perde a confiança nas provações. '
        'A Igreja guarda essa mesma memória na liturgia, onde cada geração aprende de novo as maravilhas do Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'JOS',
    capitulo: 5,
    inicio: 13,
    fim: 15,
    titulo: 'O comandante do exército do Senhor',
    texto:
        'Diante de Jericó, Josué descobre que a batalha não é dele: há um comandante que vem da parte de Deus. '
        'A pergunta sobre de que lado ele está recebe uma resposta que o coloca no seu lugar, como servo e não dono da guerra. '
        'Tirar as sandálias diante da terra santa ensina reverência antes de qualquer estratégia ou conquista. '
        'Também nós precisamos reconhecer que Deus não é instrumento dos nossos planos; somos nós que devemos entrar nos planos dele.',
  ),
  ComentarioVersiculo(
    livro: 'JOS',
    capitulo: 6,
    inicio: 16,
    fim: 20,
    titulo: 'A queda de Jericó',
    texto:
        'Jericó cai depois de dias de procissão, trombetas e silêncio obediente, não por uma tática militar comum. '
        'O relato sublinha que a terra é dom de Deus e que a vitória pertence ao Senhor, não à vaidade dos vencedores. '
        'Ao mesmo tempo, a violência da conquista pertence a um tempo antigo e não pode ser lida como modelo para os cristãos. '
        'Em Cristo, a muralha que deve cair é a do pecado e da divisão, vencida pela cruz e não pelas armas.',
  ),
  ComentarioVersiculo(
    livro: 'JOS',
    capitulo: 7,
    inicio: 10,
    fim: 12,
    titulo: 'O pecado escondido',
    texto:
        'A derrota diante de Ai revela que o pecado de Acã, escondido na tenda, feriu todo o povo. '
        'Deus não aceita uma aliança de aparências: enquanto o mal permanecer oculto e não confessado, a comunidade perde a força. '
        'Este episódio ensina a seriedade do exame de consciência e a necessidade de reparar o mal cometido. '
        'No sacramento da reconciliação, o cristão traz à luz o que estava escondido e recebe de volta a paz e a comunhão.',
  ),
  ComentarioVersiculo(
    livro: 'JOS',
    capitulo: 10,
    inicio: 12,
    fim: 14,
    titulo: 'O sol sobre Gabaon',
    texto:
        'A oração de Josué em plena batalha mostra uma confiança rara: ele pede a Deus o tempo necessário para cumprir a missão. '
        'O texto celebra sobretudo que o Senhor escuta a voz de um homem e luta pelo seu povo. '
        'Não precisamos transformar o relato em lição de astronomia para acolher a sua verdade principal, que é a fidelidade de Deus. '
        'Quem reza com fé aprende que o tempo também está nas mãos do Senhor e pode servir aos seus desígnios de salvação.',
  ),
  ComentarioVersiculo(
    livro: 'JOS',
    capitulo: 14,
    inicio: 10,
    fim: 12,
    titulo: 'Caleb, fiel até o fim',
    texto:
        'Caleb, já idoso, recorda a promessa recebida na juventude e pede a montanha que lhe fora prometida. '
        'A sua força não é apenas vigor do corpo, mas constância de quem seguiu o Senhor sem se desviar. '
        'Enquanto muitos desanimaram diante dos gigantes, Caleb guardou a palavra de Deus durante décadas de deserto. '
        'A perseverança dos santos nasce dessa memória fiel: quem crê na promessa não se aposenta da esperança nem na velhice.',
  ),
  ComentarioVersiculo(
    livro: 'JOS',
    capitulo: 21,
    inicio: 43,
    fim: 45,
    titulo: 'Nenhuma promessa falhou',
    texto:
        'O balanço final da conquista é uma confissão de fé: Deus deu a terra, deu descanso e cumpriu cada palavra prometida. '
        'Israel não pode gabar-se como se tivesse vencido sozinho; tudo é lido como dom recebido da fidelidade do Senhor. '
        'Essa certeza sustenta também a esperança cristã, porque o Deus que cumpriu as promessas antigas cumpre as novas em Cristo. '
        'Olhar para trás com gratidão ajuda a confiar no futuro, mesmo quando a promessa ainda parece distante.',
  ),
  ComentarioVersiculo(
    livro: 'JOS',
    capitulo: 23,
    inicio: 14,
    fim: 16,
    titulo: 'Fidelidade e advertência',
    texto:
        'Nas palavras de despedida, Josué junta gratidão e aviso: Deus foi fiel, mas o povo pode perder o dom se abandonar a aliança. '
        'A terra recebida não é posse garantida para sempre, independentemente da vida moral e da adoração verdadeira. '
        'A Escritura não separa bênção e responsabilidade; o dom pede resposta, e a infidelidade tem consequências reais. '
        'Para nós, a advertência permanece: a graça recebida no batismo deve ser guardada com vigilância, oração e caridade.',
  ),
  ComentarioVersiculo(
    livro: 'JOS',
    capitulo: 24,
    inicio: 14,
    fim: 15,
    titulo: 'Escolhei hoje a quem servir',
    texto:
        'Em Siquém, Josué coloca o povo diante de uma decisão livre: servir aos deuses antigos ou servir ao Senhor. '
        'A aliança não é herança automática nem costume vazio; ela pede uma escolha pessoal, renovada em cada geração. '
        'Ao declarar que ele e a sua casa servirão ao Senhor, Josué dá o exemplo antes de exigir dos outros. '
        'A fé cristã também amadurece quando deixa de ser apenas tradição recebida e se torna adesão consciente e alegre a Cristo.',
  ),
  ComentarioVersiculo(
    livro: 'JDG',
    capitulo: 2,
    inicio: 16,
    fim: 19,
    titulo: 'O ciclo dos juízes',
    texto:
        'O livro dos Juízes mostra um ciclo repetido: o povo abandona Deus, cai sob opressão, clama por socorro e é libertado. '
        'A misericórdia do Senhor aparece maior que a teimosia de Israel, pois ele suscita libertadores mesmo depois de tantas recaídas. '
        'Mas a libertação não basta quando o coração não se converte; por isso o ciclo recomeça ainda pior. '
        'A história ensina que precisamos não só de alívio nas crises, mas de uma conversão profunda e duradoura.',
  ),
  ComentarioVersiculo(
    livro: 'JDG',
    capitulo: 3,
    inicio: 9,
    fim: 11,
    titulo: 'Otniel e o descanso da terra',
    texto:
        'Quando Israel clama, Deus levanta Otniel, sobre quem vem o Espírito do Senhor para libertar o povo. '
        'O primeiro juiz já mostra o padrão do livro: a salvação nasce da iniciativa de Deus, não do mérito dos oprimidos. '
        'O descanso que se segue é fruto dessa intervenção e deve ser vivido em fidelidade, não em esquecimento. '
        'Também na nossa vida, os tempos de paz são dom para crescer no bem, e não licença para voltar aos ídolos antigos.',
  ),
  ComentarioVersiculo(
    livro: 'JDG',
    capitulo: 4,
    inicio: 4,
    fim: 9,
    titulo: 'Débora, profetisa e juíza',
    texto:
        'Débora julga Israel e transmite a palavra de Deus a Baraque, chamando-o à confiança na promessa do Senhor. '
        'A sua presença mostra que Deus distribui os seus dons com liberdade e pode falar por quem ele escolhe. '
        'Baraque hesita e quer a companhia da profetisa; a vitória virá, mas a glória não será só dele. '
        'A Igreja reconhece com gratidão o serviço das mulheres que, ao longo da história, guardaram e anunciaram a fé com coragem.',
  ),
  ComentarioVersiculo(
    livro: 'JDG',
    capitulo: 6,
    inicio: 11,
    fim: 16,
    titulo: 'O chamado de Gedeão',
    texto:
        'Gedeão é encontrado escondido, malhando o trigo com medo dos madianitas, e mesmo assim é chamado de homem valente. '
        'Deus não espera que sejamos fortes para nos chamar; ele promete a sua presença e, com ela, transforma o medroso em libertador. '
        'As objeções de Gedeão sobre a sua família pobre recebem uma só resposta: eu estarei contigo. '
        'Toda vocação cristã repousa nessa certeza, porque a obra é de Deus e a nossa parte é confiar e obedecer.',
  ),
  ComentarioVersiculo(
    livro: 'JDG',
    capitulo: 6,
    inicio: 36,
    fim: 40,
    titulo: 'O sinal do velo de lã',
    texto:
        'Gedeão pede um sinal, e depois outro, porque a missão é grande e a sua fé ainda é frágil. '
        'Deus condescende com a fraqueza do seu servo e confirma a palavra dada, sem o humilhar pela hesitação. '
        'O episódio não autoriza transformar a oração em exigência de provas a cada passo, como se Deus devesse obedecer-nos. '
        'Ensina antes que o Senhor é paciente com quem procura sinceramente discernir a sua vontade para servir melhor.',
  ),
  ComentarioVersiculo(
    livro: 'JDG',
    capitulo: 7,
    inicio: 2,
    fim: 7,
    titulo: 'Trezentos homens',
    texto:
        'Deus reduz o exército de Gedeão para que Israel não se glorie dizendo que venceu pela própria força. '
        'Os trezentos que ficam mostram que a vitória do povo de Deus não depende de números, armas ou prestígio. '
        'A lição atravessa toda a Escritura: o Senhor escolhe o que é pequeno para manifestar o seu poder e a sua graça. '
        'Na Igreja, a fecundidade não se mede só por estatísticas, mas pela fidelidade humilde de quem confia no Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'JDG',
    capitulo: 8,
    inicio: 22,
    fim: 23,
    titulo: 'O Senhor reinará sobre vós',
    texto:
        'Depois da vitória, os israelitas querem fazer de Gedeão e dos seus filhos uma dinastia de reis. '
        'Gedeão recusa e recorda a verdade central da aliança: é o Senhor quem reina sobre o seu povo. '
        'A tentação de transformar um libertador em dono do povo acompanha toda a história e também ameaça a Igreja. '
        'Nenhum pastor, líder ou santo ocupa o lugar de Cristo; todos servem apontando para o único Rei e Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'JDG',
    capitulo: 11,
    inicio: 30,
    fim: 35,
    titulo: 'O voto precipitado de Jefté',
    texto:
        'O voto de Jefté nasce do desejo de vitória, mas é feito com precipitação e traz uma dor terrível à sua casa. '
        'O texto não apresenta esse voto como modelo a imitar; ele mostra como palavras levianas diante de Deus podem ferir os inocentes. '
        'Deus não precisa de promessas temerárias nem se compraz com o sofrimento de quem não tem culpa. '
        'A lição é de prudência e reverência: rezar com confiança, sim, mas sem tentar comprar a graça com juramentos imprudentes.',
  ),
  ComentarioVersiculo(
    livro: 'JDG',
    capitulo: 13,
    inicio: 2,
    fim: 5,
    titulo: 'O anúncio do nascimento de Sansão',
    texto:
        'A mulher estéril de Manoá recebe a visita do anjo e a promessa de um filho consagrado a Deus desde o ventre. '
        'Como em outros nascimentos anunciados na Escritura, a vida nova é dom gratuito que rompe a esterilidade humana. '
        'Sansão será nazireu, separado para uma missão de libertação, ainda que a sua história venha a ser marcada por quedas. '
        'Deus prepara os seus instrumentos antes que eles possam merecer qualquer coisa; a consagração é graça que pede resposta fiel.',
  ),
  ComentarioVersiculo(
    livro: 'JDG',
    capitulo: 15,
    inicio: 14,
    fim: 16,
    titulo: 'A força de Sansão',
    texto:
        'Amarrado e entregue aos filisteus, Sansão é tomado pelo Espírito do Senhor e rompe as cordas como fios queimados. '
        'A força extraordinária não é talento pessoal para exibição, mas dom ligado à consagração e à missão de libertar Israel. '
        'Quando o dom é usado com vaidade e vingança, ele se desgasta e prepara a queda do próprio herói. '
        'Os carismas recebidos de Deus pedem humildade e pureza de intenção, para servirem aos outros e não ao orgulho.',
  ),
  ComentarioVersiculo(
    livro: 'JDG',
    capitulo: 16,
    inicio: 17,
    fim: 21,
    titulo: 'A queda de Sansão',
    texto:
        'Sansão revela o segredo da sua consagração a Dalila e acorda sem saber que o Senhor se tinha retirado dele. '
        'A cena é das mais tristes da Escritura: o homem forte torna-se cego e prisioneiro, moendo no cárcere dos inimigos. '
        'O pecado repetido e brincado enfraquece a alma até que a pessoa já não percebe a perda da graça. '
        'A vigilância sobre as ocasiões de pecado não é medo exagerado; é cuidado com um tesouro que pode ser perdido.',
  ),
  ComentarioVersiculo(
    livro: 'JDG',
    capitulo: 16,
    inicio: 28,
    fim: 30,
    titulo: 'A última oração de Sansão',
    texto:
        'Cego e humilhado entre as colunas do templo de Dagon, Sansão volta-se finalmente para Deus em oração. '
        'Ele pede força uma última vez, reconhecendo que ela nunca foi sua, mas sempre dom do Senhor. '
        'A sua morte derruba o templo dos filisteus e completa, de modo trágico, a libertação que a sua vida desordenada adiou. '
        'Mesmo no fim, a misericórdia escuta quem se volta para Deus; nunca é tarde para clamar com arrependimento sincero.',
  ),
  ComentarioVersiculo(
    livro: 'JDG',
    capitulo: 21,
    inicio: 25,
    fim: 25,
    titulo: 'Cada um fazia o que lhe parecia bem',
    texto:
        'A última frase do livro resume a desordem de um tempo sem rei e sem referência comum à vontade de Deus. '
        'Quando cada um faz apenas o que lhe parece bem, a liberdade vira capricho e a comunidade se desfaz em violência. '
        'O diagnóstico continua atual: sem verdade que nos una e sem autoridade legítima, o mais forte impõe a sua vontade. '
        'Cristo, o Rei verdadeiro, não escraviza; ele ordena a liberdade para o bem e reúne os dispersos na caridade.',
  ),
  ComentarioVersiculo(
    livro: 'RUT',
    capitulo: 1,
    inicio: 16,
    fim: 17,
    titulo: 'Onde fores, irei',
    texto:
        'Rute, viúva e estrangeira, recusa abandonar Noemi e liga o seu destino ao destino da sogra. '
        'A sua declaração une lealdade humana e fé: o teu povo será o meu povo, e o teu Deus será o meu Deus. '
        'Não é um sentimento passageiro, mas uma aliança selada com juramento diante do Senhor. '
        'O amor fiel que permanece na pobreza e no luto é uma das imagens mais belas da caridade que a Escritura nos oferece.',
  ),
  ComentarioVersiculo(
    livro: 'RUT',
    capitulo: 1,
    inicio: 20,
    fim: 21,
    titulo: 'Chamai-me Mara',
    texto:
        'Noemi volta a Belém de mãos vazias e pede que a chamem Mara, amarga, porque a vida a feriu profundamente. '
        'A Escritura não esconde a dor dos justos nem obriga os que sofrem a fingir uma alegria que não sentem. '
        'Ao mesmo tempo, o livro inteiro mostrará que Deus ainda não terminou a história de Noemi. '
        'Na provação, podemos apresentar a Deus a nossa amargura com sinceridade, sem perder a esperança de que ele prepara um futuro.',
  ),
  ComentarioVersiculo(
    livro: 'RUT',
    capitulo: 2,
    inicio: 11,
    fim: 12,
    titulo: 'Sob as asas do Senhor',
    texto:
        'Booz reconhece o bem que Rute fez a Noemi e abençoa a jovem estrangeira que buscou refúgio no Deus de Israel. '
        'A imagem das asas exprime proteção e ternura: quem se confia ao Senhor encontra abrigo, mesmo vindo de longe. '
        'A recompensa pedida para Rute não é salário calculado, mas bênção generosa de quem vê o coração. '
        'Deus não esquece nenhum ato de lealdade escondido; a caridade feita no silêncio é conhecida e guardada por ele.',
  ),
  ComentarioVersiculo(
    livro: 'RUT',
    capitulo: 2,
    inicio: 20,
    fim: 20,
    titulo: 'Um dos nossos resgatadores',
    texto:
        'Ao ouvir o nome de Booz, Noemi percebe que Deus não abandonou a sua bondade para com os vivos e para com os mortos. '
        'Booz é parente com direito de resgate, alguém que pode restaurar a família caída na pobreza e sem descendência. '
        'A esperança renasce por um caminho concreto: a providência de Deus costuma agir através de pessoas e de deveres cumpridos. '
        'Na figura do resgatador, a fé cristã entrevê Cristo, que nos resgata da dívida do pecado e nos devolve à casa do Pai.',
  ),
  ComentarioVersiculo(
    livro: 'RUT',
    capitulo: 3,
    inicio: 9,
    fim: 11,
    titulo: 'Estende o teu manto sobre mim',
    texto:
        'Na eira, Rute pede a Booz que a tome sob a sua proteção, invocando o seu direito de resgatador. '
        'O gesto é ousado, mas o texto o apresenta com pureza e respeito mútuo, sem sombra de desonra. '
        'Booz louva a lealdade de Rute, que não buscou interesses próprios, mas o bem da casa de Noemi. '
        'A virtude verdadeira une coragem e pudor: sabe pedir com confiança e agir sem manchar a própria dignidade.',
  ),
  ComentarioVersiculo(
    livro: 'RUT',
    capitulo: 4,
    inicio: 11,
    fim: 12,
    titulo: 'A bênção das testemunhas',
    texto:
        'Diante dos anciãos, o povo abençoa Rute comparando-a a Raquel e a Lia, mães do povo de Israel. '
        'A estrangeira moabita é acolhida plenamente na história da aliança, sem que a sua origem seja obstáculo. '
        'A bênção recorda também a casa de Peres, ligando a pequena história de uma família ao grande desígnio de Deus. '
        'Na Igreja, ninguém é estranho quando entra pela fé e pelo amor; todos são chamados a fazer parte do mesmo povo.',
  ),
  ComentarioVersiculo(
    livro: 'RUT',
    capitulo: 4,
    inicio: 13,
    fim: 15,
    titulo: 'Nasce Obede',
    texto:
        'O filho de Rute e Booz é colocado nos braços de Noemi, e as vizinhas celebram o resgatador que Deus lhe deu. '
        'A mulher que se chamou amarga volta a conhecer a alegria, não porque esqueceu os mortos, mas porque a vida recomeçou. '
        'O louvor das mulheres reconhece em Rute um tesouro maior que muitos filhos, por causa da sua lealdade. '
        'Deus consola os que choram com dons que não apagam o passado, mas abrem um futuro cheio de sentido.',
  ),
  ComentarioVersiculo(
    livro: 'RUT',
    capitulo: 4,
    inicio: 17,
    fim: 22,
    titulo: 'Da lealdade de Rute ao rei Davi',
    texto:
        'A genealogia final revela o alcance escondido da história: Obede será pai de Jessé, e Jessé, pai do rei Davi. '
        'Da fidelidade de uma viúva estrangeira e da generosidade de Booz nasce a linhagem de onde virá o Messias. '
        'Deus escreve a história da salvação com pessoas simples, em aldeias pequenas, longe dos palácios e dos exércitos. '
        'No Evangelho, Rute entra na genealogia de Jesus, sinal de que a graça acolhe todos os povos no plano de Deus.',
  ),
  ComentarioVersiculo(
    livro: '1SA',
    capitulo: 1,
    inicio: 9,
    fim: 18,
    titulo: 'Ana derrama a alma diante de Deus',
    texto:
        'Ana reza sem esconder a dor: chora, faz um voto e permanece diante do Senhor mesmo quando Eli interpreta mal o seu silêncio. A sua oração não é uma fórmula para forçar Deus, mas confiança de quem entrega o desejo mais profundo e aceita ser conduzida. Antes de receber o filho, ela já sai com o rosto mudado, porque quem se abandona em Deus encontra paz mesmo antes de ver a resposta.',
  ),
  ComentarioVersiculo(
    livro: '1SA',
    capitulo: 1,
    inicio: 26,
    fim: 28,
    titulo: 'O filho recebido e devolvido',
    texto:
        'Ana reconhece que Samuel é dom, não posse. Por isso o entrega ao serviço do Senhor no santuário, cumprindo o voto feito na aflição. A fé católica aprende aqui que todo bem recebido pede gratidão e oferta: filhos, talentos, tempo e vida não são guardados com egoísmo, mas colocados a serviço de Deus e dos irmãos. Quem devolve a Deus o que recebeu não perde; participa da sua obra.',
  ),
  ComentarioVersiculo(
    livro: '1SA',
    capitulo: 2,
    inicio: 1,
    fim: 10,
    titulo: 'O cântico de Ana',
    texto:
        'O cântico de Ana celebra o Deus que derruba os orgulhosos e levanta os humildes, sacia os famintos e guarda os passos dos fiéis. Não é vingança pessoal, mas leitura da história à luz da justiça divina. A Igreja ouve neste hino uma preparação para o Magnificat de Maria: o Senhor continua a olhar para os pequenos e a realizar grandes coisas por meio dos que confiam nele.',
  ),
  ComentarioVersiculo(
    livro: '1SA',
    capitulo: 3,
    inicio: 4,
    fim: 10,
    titulo: 'Fala, Senhor, teu servo escuta',
    texto:
        'Samuel ainda não conhecia a voz do Senhor e precisou da ajuda de Eli para discernir. A vocação nasce assim: Deus chama, a pessoa aprende a escutar e responde com disponibilidade. A frase final, Fala, Senhor, porque teu servo escuta, resume a atitude de todo discípulo. Antes de anunciar a palavra aos outros, é preciso deixar que ela julgue, console e oriente a própria vida.',
  ),
  ComentarioVersiculo(
    livro: '1SA',
    capitulo: 3,
    inicio: 19,
    fim: 21,
    titulo: 'Samuel cresce e Deus está com ele',
    texto:
        'O crescimento de Samuel não é apenas idade, mas fidelidade: nenhuma das palavras que anuncia cai por terra, porque ele não fala por vaidade nem por interesse. Todo Israel reconhece nele um profeta do Senhor. A autoridade espiritual verdadeira nasce da intimidade com Deus e da obediência perseverante. Quem escuta o Senhor no escondimento torna-se, no tempo certo, sinal de esperança para o povo inteiro.',
  ),
  ComentarioVersiculo(
    livro: '1SA',
    capitulo: 7,
    inicio: 5,
    fim: 12,
    titulo: 'Ebenézer, até aqui o Senhor ajudou',
    texto:
        'Em Masfa, Israel confessa os pecados, jejua e pede a intercessão de Samuel; depois, diante dos filisteus, o Senhor intervém e o povo vence. Samuel ergue uma pedra e a chama Ebenézer, para que a memória da ajuda divina não se apague. A conversão abre caminho para a libertação, e a gratidão transforma a vitória em memorial. Recordar o que Deus fez fortalece a confiança para o que ainda virá.',
  ),
  ComentarioVersiculo(
    livro: '1SA',
    capitulo: 8,
    inicio: 4,
    fim: 9,
    titulo: 'O pedido de um rei como os outros',
    texto:
        'Os anciãos pedem um rei para serem como as outras nações, e Deus mostra a Samuel que a rejeição atinge primeiro o próprio Senhor, verdadeiro Rei de Israel. O desejo de segurança não é mau em si, mas torna-se idolatria quando troca a confiança em Deus por imitação do mundo. A passagem adverte contra buscar soluções que prometem força, mas afastam o coração da aliança e da obediência.',
  ),
  ComentarioVersiculo(
    livro: '1SA',
    capitulo: 10,
    inicio: 1,
    fim: 9,
    titulo: 'Saul ungido e transformado',
    texto:
        'Samuel unge Saul e anuncia sinais que confirmam a escolha divina; o Espírito do Senhor vem sobre ele e o seu coração é mudado. A unção não é honra vazia, mas missão: quem recebe um encargo de Deus recebe também a graça necessária para cumpri-lo. Contudo, o dom pede resposta livre e perseverante. A história de Saul mostrará que começar bem não basta; é preciso permanecer fiel.',
  ),
  ComentarioVersiculo(
    livro: '1SA',
    capitulo: 13,
    inicio: 13,
    fim: 14,
    titulo: 'Um homem segundo o coração de Deus',
    texto:
        'Saul oferece o sacrifício por medo e impaciência, sem esperar Samuel, e ouve que o seu reino não permanecerá. Deus procurará um homem segundo o seu coração, expressão que apontará para Davi e, em plenitude, para Cristo, o Rei obediente. O episódio ensina que gestos religiosos sem obediência não agradam ao Senhor. A pressa de controlar tudo pode destruir justamente aquilo que se queria salvar.',
  ),
  ComentarioVersiculo(
    livro: '1SA',
    capitulo: 15,
    inicio: 22,
    fim: 23,
    titulo: 'Obedecer vale mais que o sacrifício',
    texto:
        'Samuel desmascara a desobediência de Saul, que poupou o melhor do despojo sob pretexto de oferecer sacrifícios. Para Deus, culto e vida não se separam: não há oferta que compense um coração rebelde. A Igreja recorda esta palavra ao unir liturgia e conversão, Eucaristia e caridade. Quem participa dos mistérios sagrados é chamado a deixar que a obediência transforme escolhas, relações e uso dos bens.',
  ),
  ComentarioVersiculo(
    livro: '1SA',
    capitulo: 16,
    inicio: 7,
    fim: 13,
    titulo: 'Deus vê o coração e unge Davi',
    texto:
        'Diante dos filhos de Jessé, Samuel aprende que o homem vê a aparência, mas o Senhor vê o coração. O menor, esquecido no campo com as ovelhas, é chamado e ungido, e o Espírito do Senhor vem sobre Davi. Deus não se prende a prestígio, idade ou força visível. A eleição divina prepara, a partir de um pastor humilde, a linhagem da qual nascerá o Messias.',
  ),
  ComentarioVersiculo(
    livro: '1SA',
    capitulo: 16,
    inicio: 14,
    fim: 23,
    titulo: 'A harpa de Davi consola Saul',
    texto:
        'Quando o espírito mau atormenta Saul, Davi toca a harpa e o rei encontra alívio. A música, dom de Deus, torna-se serviço humilde e remédio para um coração perturbado. Davi entra na corte não por ambição, mas por ser chamado a ajudar justamente aquele que mais tarde o perseguirá. A passagem valoriza a arte posta a serviço da paz e a fidelidade silenciosa nos lugares pequenos.',
  ),
  ComentarioVersiculo(
    livro: '1SA',
    capitulo: 17,
    inicio: 40,
    fim: 47,
    titulo: 'Davi enfrenta Golias em nome do Senhor',
    texto:
        'Davi recusa a armadura de Saul e avança com o cajado, a funda e cinco pedras, declarando que vem em nome do Senhor dos exércitos. A vitória não nasce da força do gigante nem da habilidade isolada do pastor, mas da confiança em Deus que defende o seu povo. A fé não dispensa meios humanos simples; ela os assume sem idolatrá-los e age com coragem.',
  ),
  ComentarioVersiculo(
    livro: '1SA',
    capitulo: 18,
    inicio: 1,
    fim: 4,
    titulo: 'A amizade de Jônatas e Davi',
    texto:
        'A alma de Jônatas se liga à de Davi e ele o ama como a si mesmo, entregando-lhe manto, armadura e armas. Num ambiente de inveja e disputa pelo trono, Jônatas escolhe a amizade verdadeira em vez da ambição. A amizade cristã alegra-se com o bem do outro, renuncia a privilégios e permanece leal mesmo quando isso custa. É um dom que prepara para a caridade perfeita.',
  ),
  ComentarioVersiculo(
    livro: '1SA',
    capitulo: 20,
    inicio: 12,
    fim: 17,
    titulo: 'Aliança de amizade diante do Senhor',
    texto:
        'Jônatas promete proteger Davi e pede que, no futuro, a misericórdia alcance também a sua casa. Os dois fazem aliança diante do Senhor, mostrando que a amizade deles não é apenas sentimento, mas compromisso sagrado. Jônatas sabe que Davi será rei e, em vez de rivalizar, submete o próprio interesse ao plano de Deus. Amar de verdade inclui querer o bem do amigo acima do próprio prestígio.',
  ),
  ComentarioVersiculo(
    livro: '1SA',
    capitulo: 24,
    inicio: 4,
    fim: 7,
    titulo: 'Davi poupa a vida de Saul',
    texto:
        'Na caverna, Davi poderia matar Saul, que o perseguia injustamente, mas corta apenas a ponta do manto e depois se arrepende até disso. Ele se recusa a levantar a mão contra o ungido do Senhor e entrega o julgamento a Deus. A passagem ensina a renunciar à vingança mesmo quando a oportunidade parece favorável. A justiça de Deus não precisa da nossa violência para se cumprir.',
  ),
  ComentarioVersiculo(
    livro: '1SA',
    capitulo: 25,
    inicio: 23,
    fim: 31,
    titulo: 'Abigail detém Davi com prudência',
    texto:
        'Abigail vai ao encontro de Davi irado, prostra-se, assume a culpa da casa e pede que ele não derrame sangue inocente nem se vingue por si mesmo. A sua palavra sábia e humilde salva vidas e preserva Davi de um pecado que pesaria sobre o seu futuro reino. Deus usa muitas vezes uma intervenção prudente e corajosa para impedir o mal e reconduzir ao caminho da paz.',
  ),
  ComentarioVersiculo(
    livro: '2SA',
    capitulo: 1,
    inicio: 17,
    fim: 27,
    titulo: 'O lamento de Davi por Saul e Jônatas',
    texto:
        'Davi compõe um lamento por Saul, que o perseguiu, e por Jônatas, seu amigo fiel. Em vez de celebrar a queda do rival, ele honra a memória dos caídos e chora a perda de Israel. O perdão verdadeiro não apaga a verdade, mas recusa alegrar-se com a desgraça alheia. A dor pela amizade perdida mostra um coração capaz de gratidão, luto e misericórdia mesmo depois da injustiça sofrida.',
  ),
  ComentarioVersiculo(
    livro: '2SA',
    capitulo: 5,
    inicio: 1,
    fim: 5,
    titulo: 'Davi rei de todo Israel',
    texto:
        'As tribos reconhecem Davi como pastor e chefe, fazem aliança com ele em Hebron e o ungem rei sobre todo Israel. A promessa feita quando ele ainda cuidava das ovelhas cumpre-se depois de anos de espera, fuga e provação. Deus conduz a história com paciência e prepara a unidade do povo em torno do rei escolhido. A fidelidade no tempo escondido precede a missão pública.',
  ),
  ComentarioVersiculo(
    livro: '2SA',
    capitulo: 6,
    inicio: 14,
    fim: 22,
    titulo: 'Davi dança diante da arca',
    texto:
        'Davi dança com todas as forças diante da arca do Senhor, vestindo apenas um efod de linho, e responde a Micol que se humilhará ainda mais diante de Deus. A alegria do rei não busca aparência nem dignidade mundana, mas celebra a presença divina no meio do povo. O culto verdadeiro une reverência e júbilo, e não teme parecer pequeno aos olhos de quem só valoriza prestígio.',
  ),
  ComentarioVersiculo(
    livro: '2SA',
    capitulo: 7,
    inicio: 1,
    fim: 5,
    titulo: 'Davi quer construir uma casa para Deus',
    texto:
        'Instalado no seu palácio de cedro, Davi percebe a diferença entre a sua morada e a tenda onde repousa a arca, e deseja construir uma casa para o Senhor. O desejo é generoso, mas Deus revelará que é ele quem construirá uma casa para Davi, isto é, uma descendência duradoura. Antes de fazermos algo por Deus, precisamos reconhecer que toda iniciativa de salvação começa nele e na sua graça.',
  ),
  ComentarioVersiculo(
    livro: '2SA',
    capitulo: 7,
    inicio: 12,
    fim: 16,
    titulo: 'A casa de Davi e a promessa messiânica',
    texto:
        'Deus promete a Davi um descendente cujo reino será estabelecido para sempre: a sua casa e o seu trono permanecerão diante do Senhor. A aliança davídica ultrapassa Salomão e aponta para Jesus Cristo, Filho de Davi, cujo reino não terá fim. A Igreja lê esta promessa como fundamento da esperança messiânica: Deus é fiel às suas palavras e conduz a história até o Salvador nascido da linhagem de Davi.',
  ),
  ComentarioVersiculo(
    livro: '2SA',
    capitulo: 7,
    inicio: 18,
    fim: 22,
    titulo: 'Quem sou eu, Senhor Deus',
    texto:
        'Diante da promessa, Davi senta-se diante do Senhor e pergunta quem é ele e o que é a sua casa para receber tamanho favor. A oração nasce do espanto diante da graça gratuita: Deus não age por merecimento humano, mas por amor e fidelidade à sua palavra. A humildade de Davi ensina a receber os dons sem orgulho e a responder com louvor, confiança e obediência renovada.',
  ),
  ComentarioVersiculo(
    livro: '2SA',
    capitulo: 9,
    inicio: 6,
    fim: 13,
    titulo: 'Misericórdia para com Mefibosete',
    texto:
        'Por amor a Jônatas, Davi procura um sobrevivente da casa de Saul e acolhe Mefibosete, coxo dos dois pés, devolvendo-lhe as terras e dando-lhe lugar permanente à mesa do rei. A misericórdia aqui é concreta: restaura dignidade, sustento e comunhão a quem se considerava um cão morto. Assim age Deus conosco, e assim a caridade cristã deve agir com os fracos e esquecidos.',
  ),
  ComentarioVersiculo(
    livro: '2SA',
    capitulo: 11,
    inicio: 2,
    fim: 5,
    titulo: 'A queda de Davi com Betsabeia',
    texto:
        'No tempo em que os reis saíam para a guerra, Davi fica em Jerusalém, vê Betsabeia, manda buscá-la e comete adultério. A passagem não enfeita o pecado do rei escolhido: mostra como o olhar sem guarda, o poder sem freio e a ociosidade abrem caminho para a queda. Nem os grandes santos estão isentos de vigilância. A Escritura conta a verdade para que aprendamos a fugir das ocasiões de pecado.',
  ),
  ComentarioVersiculo(
    livro: '2SA',
    capitulo: 12,
    inicio: 7,
    fim: 13,
    titulo: 'Tu és esse homem',
    texto:
        'Natã conta a parábola da ovelhinha e depois aponta para Davi: tu és esse homem. O rei, que condenara o rico da história, reconhece o próprio pecado e confessa sem desculpas: pequei contra o Senhor. Natã anuncia o perdão, embora as consequências permaneçam. A correção fraterna verdadeira desperta a consciência, e o arrependimento sincero abre a porta da misericórdia de Deus.',
  ),
  ComentarioVersiculo(
    livro: '2SA',
    capitulo: 12,
    inicio: 15,
    fim: 23,
    titulo: 'Davi jejua, chora e depois adora',
    texto:
        'Enquanto a criança vive, Davi jejua, prostra-se e suplica; quando ela morre, levanta-se, lava-se e entra na casa do Senhor para adorar. A sua atitude une súplica intensa e abandono confiante: ele faz tudo o que pode na oração, mas aceita o mistério da vontade divina sem revolta. A fé não elimina a dor da perda, mas impede que ela se transforme em desespero.',
  ),
  ComentarioVersiculo(
    livro: '2SA',
    capitulo: 15,
    inicio: 25,
    fim: 26,
    titulo: 'Entregar-se à vontade de Deus na fuga',
    texto:
        'Fugindo de Absalão, Davi manda a arca de volta a Jerusalém e declara que, se achar graça aos olhos do Senhor, ele o fará voltar; se não, que Deus faça dele o que lhe parecer bem. O rei não usa o sagrado como amuleto para garantir vitória. A confiança verdadeira entrega a Deus o resultado, mesmo na humilhação, e continua a agir com prudência sem perder a paz.',
  ),
  ComentarioVersiculo(
    livro: '2SA',
    capitulo: 18,
    inicio: 31,
    fim: 33,
    titulo: 'O choro de Davi por Absalão',
    texto:
        'Ao saber da morte de Absalão, Davi sobe ao quarto sobre a porta e chora, desejando ter morrido em lugar do filho rebelde. A vitória militar torna-se luto de pai. A passagem revela o coração de Davi e, ao mesmo tempo, o drama de uma família ferida por pecados e omissões anteriores. O amor paterno que sofre pelo filho perdido faz pensar no amor de Deus pelos pecadores.',
  ),
  ComentarioVersiculo(
    livro: '2SA',
    capitulo: 19,
    inicio: 19,
    fim: 23,
    titulo: 'Davi perdoa Simei no regresso',
    texto:
        'Simei, que amaldiçoara Davi durante a fuga, prostra-se e pede perdão quando o rei regressa vitorioso. Contra o desejo de vingança dos seus homens, Davi jura que ele não morrerá naquele dia de restauração. Perdoar quando se tem poder para punir é sinal de grandeza e de coração reconciliado. A misericórdia recebida de Deus deve transbordar em misericórdia para com quem nos ofendeu.',
  ),
  ComentarioVersiculo(
    livro: '2SA',
    capitulo: 22,
    inicio: 2,
    fim: 4,
    titulo: 'O Senhor é a minha rocha',
    texto:
        'No cântico de ação de graças, Davi chama o Senhor de rocha, fortaleza, libertador, escudo e refúgio. Depois de perseguições, guerras e quedas, ele reconhece que a salvação veio de Deus e não da própria força. A oração de louvor recolhe a história inteira e a devolve a Deus em gratidão. Quem aprende a dizer isto na provação encontra um fundamento que nenhuma tempestade abala.',
  ),
  ComentarioVersiculo(
    livro: '2SA',
    capitulo: 23,
    inicio: 1,
    fim: 5,
    titulo: 'Aliança eterna nas últimas palavras de Davi',
    texto:
        'Nas suas últimas palavras, Davi confessa que Deus fez com ele uma aliança eterna, ordenada e segura, embora a sua casa não esteja perfeita diante do Senhor. A esperança final não repousa na perfeição do rei, mas na fidelidade divina que fará germinar a salvação. É um testamento de confiança: Deus cumpre o que promete e transforma uma história marcada por pecado em caminho de redenção.',
  ),
  ComentarioVersiculo(
    livro: '2SA',
    capitulo: 24,
    inicio: 10,
    fim: 14,
    titulo: 'Cair nas mãos do Senhor',
    texto:
        'Depois do recenseamento feito por orgulho, o coração de Davi o acusa e ele confessa ter pecado gravemente. Diante das opções de castigo, escolhe cair nas mãos do Senhor, porque as suas misericórdias são grandes, e não nas mãos dos homens. O arrependimento verdadeiro não foge das consequências, mas confia que até a correção divina é atravessada por amor e compaixão.',
  ),
  ComentarioVersiculo(
    livro: '2SA',
    capitulo: 24,
    inicio: 17,
    fim: 25,
    titulo: 'Uma oferta que custe alguma coisa',
    texto:
        'Davi intercede pelo povo, compra a eira de Araúna e recusa oferecer ao Senhor um holocausto que nada lhe custe. No altar erguido ali, a praga cessa. A passagem ensina que o culto autêntico envolve entrega real, não restos sem valor, e que a intercessão do pastor pelo povo tem força diante de Deus. A generosidade no sacrifício prepara o coração para a oferta perfeita de Cristo.',
  ),
  ComentarioVersiculo(
    livro: '1KI',
    capitulo: 2,
    inicio: 1,
    fim: 4,
    titulo: 'A herança de Davi',
    texto:
        'Antes de morrer, Davi não entrega a Salomão apenas um trono, mas um caminho: guardar os mandamentos e andar diante de Deus com fidelidade. A promessa feita à casa de Davi não dispensa a obediência; pelo contrário, pede um coração inteiro. '
        'Também para nós, a fé recebida dos que vieram antes não é um título de posse, e sim uma responsabilidade viva, que se confirma nas escolhas de cada dia.',
  ),
  ComentarioVersiculo(
    livro: '1KI',
    capitulo: 3,
    inicio: 5,
    fim: 14,
    titulo: 'Um coração que escuta',
    texto:
        'Em Gabaon, Salomão poderia pedir riqueza, vida longa ou vitória sobre os inimigos, mas pede sabedoria para governar o povo de Deus e discernir o bem do mal. Esse pedido agrada ao Senhor porque nasce da humildade de quem reconhece os próprios limites. '
        'A verdadeira sabedoria não é acumular respostas, e sim escutar Deus antes de decidir, para servir às pessoas com justiça e não usar o poder em benefício próprio.',
  ),
  ComentarioVersiculo(
    livro: '1KI',
    capitulo: 3,
    inicio: 16,
    fim: 28,
    titulo: 'A justiça que revela o amor',
    texto:
        'Diante das duas mulheres que disputam a criança, Salomão não decide pela aparência nem pela força das palavras. A proposta extrema revela quem prefere perder a razão a ver o filho morto, e assim a verdade aparece. '
        'A justiça verdadeira protege a vida, sobretudo a dos pequenos e indefesos. Quem julga com sabedoria não busca vencer uma discussão, mas descobrir onde está o amor que se sacrifica verdadeiramente pelo outro, sem hesitar.',
  ),
  ComentarioVersiculo(
    livro: '1KI',
    capitulo: 6,
    inicio: 11,
    fim: 13,
    titulo: 'Deus habita no meio do povo',
    texto:
        'Enquanto o Templo é construído, Deus recorda a Salomão que a sua presença não depende de pedras, ouro ou grandeza. Se o rei e o povo andarem nos seus caminhos, Ele habitará no meio de Israel e não o abandonará. '
        'O lugar santo é sinal de uma aliança viva. Também as nossas igrejas e casas de oração só cumprem a sua missão quando conduzem à obediência, à caridade e à conversão do coração.',
  ),
  ComentarioVersiculo(
    livro: '1KI',
    capitulo: 8,
    inicio: 22,
    fim: 30,
    titulo: 'A oração da dedicação',
    texto:
        'Na dedicação do Templo, Salomão reconhece que nem o céu pode conter Deus, quanto mais uma casa construída por mãos humanas. Mesmo assim, pede que o Senhor escute a oração feita naquele lugar, perdoe o seu povo e atenda quem O invoca. '
        'É uma oração de humildade e confiança: Deus é maior que todos os nossos templos, mas aproxima-se de nós e ouve quem se volta para Ele com sinceridade.',
  ),
  ComentarioVersiculo(
    livro: '1KI',
    capitulo: 8,
    inicio: 54,
    fim: 61,
    titulo: 'Coração inteiro para o Senhor',
    texto:
        'Depois de orar de joelhos, Salomão abençoa a assembleia e pede que Deus incline os corações para andar nos seus caminhos. A festa da dedicação não termina em emoção passageira, mas num compromisso: ser inteiramente do Senhor. '
        'A liturgia autêntica envia o povo de volta à vida transformado. Quem celebra bem não guarda a graça como lembrança bonita, mas deixa que ela ordene os pensamentos, as palavras e as obras.',
  ),
  ComentarioVersiculo(
    livro: '1KI',
    capitulo: 9,
    inicio: 1,
    fim: 9,
    titulo: 'Bênção e responsabilidade',
    texto:
        'Deus aparece novamente a Salomão e confirma a sua promessa, mas também adverte: se Israel abandonar a aliança e servir a outros deuses, até o Templo magnífico se tornará sinal de ruína. A eleição não é privilégio sem exigência. '
        'Receber muito de Deus pede fidelidade proporcional. A passagem convida a examinar onde colocamos a confiança, pois nenhum lugar sagrado substitui um coração convertido e obediente à Palavra, todos os dias.',
  ),
  ComentarioVersiculo(
    livro: '1KI',
    capitulo: 10,
    inicio: 1,
    fim: 9,
    titulo: 'A rainha que veio escutar',
    texto:
        'A rainha de Sabá vem de longe para provar a sabedoria de Salomão e, ao ver a ordem da sua casa e ouvir as suas respostas, bendiz o Deus de Israel. A sabedoria verdadeira atrai e faz reconhecer a fonte de todo bem. '
        'Quem vive com coerência torna-se testemunha sem precisar de propaganda. A nossa vida, quando é ordenada por Deus, pode despertar nos outros o desejo de conhecer o Senhor.',
  ),
  ComentarioVersiculo(
    livro: '1KI',
    capitulo: 11,
    inicio: 1,
    fim: 8,
    titulo: 'O coração dividido de Salomão',
    texto:
        'O rei que pedira um coração que escuta deixa-se arrastar por alianças e afetos que o afastam do Senhor, chegando a construir lugares de culto para deuses estrangeiros. A queda não acontece de uma vez, mas por concessões repetidas. '
        'Esta página é um aviso sério: dons grandes não dispensam vigilância. Sem oração e fidelidade diária, até quem começou bem pode dividir o coração e perder a liberdade interior que Deus lhe dera.',
  ),
  ComentarioVersiculo(
    livro: '1KI',
    capitulo: 11,
    inicio: 31,
    fim: 38,
    titulo: 'O reino será dividido',
    texto:
        'Pelo profeta Aías, Deus anuncia a Jeroboão que o reino será rasgado por causa da infidelidade de Salomão, mas preserva uma parte por amor a Davi e a Jerusalém. O juízo é real, porém não apaga a promessa. '
        'Deus corrige sem deixar de ser fiel. Mesmo quando as consequências do pecado aparecem na história, Ele continua a abrir caminho para um futuro, chamando cada geração a voltar-se para Ele com todo o coração.',
  ),
  ComentarioVersiculo(
    livro: '1KI',
    capitulo: 12,
    inicio: 16,
    fim: 20,
    titulo: 'A divisão do reino',
    texto:
        'Roboão rejeita o conselho dos anciãos, responde ao povo com dureza e vê dez tribos afastarem-se, ficando o reino dividido entre Israel, ao norte, e Judá, ao sul. A soberba de quem governa rompe a unidade. '
        'A passagem mostra que autoridade sem escuta gera divisão nas famílias, nas comunidades e na Igreja. Servir, dialogar e aliviar os fardos dos outros é caminho de unidade; endurecer o coração afasta as pessoas.',
  ),
  ComentarioVersiculo(
    livro: '1KI',
    capitulo: 17,
    inicio: 8,
    fim: 16,
    titulo: 'A viúva de Sarepta',
    texto:
        'Na seca, Elias é enviado a uma viúva pobre de Sarepta, que só tem um punhado de farinha e um pouco de azeite. Ao partilhar primeiro com o profeta, ela vê a farinha e o azeite não se acabarem. '
        'Deus sustenta quem confia e partilha mesmo na escassez. A generosidade dos pobres ensina que a segurança verdadeira não está em acumular, mas em entregar a Deus o pouco que temos.',
  ),
  ComentarioVersiculo(
    livro: '1KI',
    capitulo: 18,
    inicio: 20,
    fim: 24,
    titulo: 'Até quando coxeareis?',
    texto:
        'No monte Carmelo, Elias pergunta ao povo até quando ficará coxeando entre dois lados: se o Senhor é Deus, é preciso segui-Lo; se Baal é deus, que o sigam. O povo cala, preso entre a aliança e a idolatria. '
        'A fé não convive bem com um coração dividido. Deus pede uma decisão clara, não por capricho, mas porque só Ele pode dar vida; os ídolos prometem muito e nada entregam.',
  ),
  ComentarioVersiculo(
    livro: '1KI',
    capitulo: 18,
    inicio: 36,
    fim: 39,
    titulo: 'O fogo no Carmelo',
    texto:
        'À hora do sacrifício, Elias ora de modo simples: pede que se saiba que o Senhor é Deus em Israel e que Ele converte os corações. O fogo cai, consome o holocausto e o povo proclama que o Senhor é Deus. '
        'O milagre não serve para exaltar o profeta, mas para reconduzir o povo à aliança. A verdadeira ação de Deus liberta da idolatria e devolve ao coração a sua unidade.',
  ),
  ComentarioVersiculo(
    livro: '1KI',
    capitulo: 19,
    inicio: 11,
    fim: 13,
    titulo: 'A brisa suave',
    texto:
        'Elias, cansado e com medo, refugia-se no Horeb. Deus não estava no vento forte, nem no terremoto, nem no fogo, mas numa brisa suave; então o profeta cobre o rosto e sai para escutar. '
        'O Senhor também nos fala muitas vezes sem ruído, na oração silenciosa e na Palavra acolhida com atenção. Quem aprende a fazer silêncio descobre que Deus não abandona os seus servos na provação nem na noite escura.',
  ),
  ComentarioVersiculo(
    livro: '1KI',
    capitulo: 19,
    inicio: 19,
    fim: 21,
    titulo: 'A vocação de Eliseu',
    texto:
        'Elias lança o manto sobre Eliseu, que lavrava a terra, e este deixa os bois, despede-se dos pais e segue o profeta para o servir. A vocação interrompe a rotina e pede uma resposta pronta e generosa. '
        'Seguir o chamado de Deus implica deixar seguranças e aprender com paciência, servindo antes de liderar. Eliseu começa como discípulo; é assim que Deus prepara quem depois enviará em missão ao seu povo.',
  ),
  ComentarioVersiculo(
    livro: '1KI',
    capitulo: 21,
    inicio: 17,
    fim: 24,
    titulo: 'A vinha de Nabot',
    texto:
        'Depois do assassinato de Nabot para tomar a sua vinha, Elias anuncia a Acab o juízo de Deus: o sangue inocente clama e o rei não escapará às consequências da injustiça. Nenhum poder está acima da lei de Deus. '
        'A passagem defende a dignidade dos pequenos contra a cobiça dos poderosos. Converter-se exige também reparar o mal feito e respeitar os bens, a honra e a vida do próximo, sem exceção.',
  ),
  ComentarioVersiculo(
    livro: '2KI',
    capitulo: 2,
    inicio: 9,
    fim: 14,
    titulo: 'O manto de Elias',
    texto:
        'Antes de Elias ser arrebatado, Eliseu pede uma porção dobrada do seu espírito, desejando continuar a missão do mestre. Ao recolher o manto caído e ferir as águas do Jordão, ele atravessa e o povo reconhece que Deus continua presente. '
        'A missão não morre com quem a começou. Deus levanta novos servos em cada geração, e o discípulo fiel recebe a herança não como troféu, mas como serviço ao povo.',
  ),
  ComentarioVersiculo(
    livro: '2KI',
    capitulo: 4,
    inicio: 1,
    fim: 7,
    titulo: 'O azeite da viúva',
    texto:
        'Uma viúva endividada, ameaçada de perder os filhos para os credores, recebe de Eliseu uma palavra inesperada: encher de azeite todas as vasilhas que conseguir reunir. O pouco que ela tinha torna-se suficiente para pagar a dívida e viver. '
        'Deus age a partir do que colocamos nas suas mãos e com a colaboração da comunidade, que empresta as vasilhas. A providência divina não humilha os pobres; devolve-lhes dignidade e futuro.',
  ),
  ComentarioVersiculo(
    livro: '2KI',
    capitulo: 4,
    inicio: 32,
    fim: 37,
    titulo: 'O filho da sunamita',
    texto:
        'Eliseu entra no quarto onde jaz o filho morto da sunamita, fecha a porta e ora ao Senhor, deitando-se sobre a criança até que ela espirre e abra os olhos. A mãe recebe o filho vivo e prostra-se em gratidão. '
        'O profeta não confia em técnicas, mas na oração perseverante. Deus, senhor da vida, escuta quem intercede com fé e compaixão por quem sofre a perda mais dolorosa que uma mãe pode sofrer.',
  ),
  ComentarioVersiculo(
    livro: '2KI',
    capitulo: 5,
    inicio: 9,
    fim: 14,
    titulo: 'Naamã no Jordão',
    texto:
        'Naamã, chefe do exército da Síria e leproso, esperava um gesto espetacular de Eliseu, mas recebe uma ordem simples: banhar-se sete vezes no Jordão. Depois de resistir por orgulho, obedece e fica purificado. '
        'Deus cura muitas vezes por caminhos humildes, que pedem confiança e obediência. Quem aceita descer do próprio orgulho descobre que a graça não se compra nem se impõe; recebe-se com gratidão, como dom gratuito de Deus que restaura a vida e devolve a pessoa à comunidade.',
  ),
  ComentarioVersiculo(
    livro: '2KI',
    capitulo: 6,
    inicio: 15,
    fim: 17,
    titulo: 'Abre os seus olhos, Senhor',
    texto:
        'Cercado pelo exército inimigo em Dotã, o servo de Eliseu entra em pânico. O profeta ora para que Deus lhe abra os olhos, e ele vê o monte cheio de cavalos e carros de fogo ao redor de Eliseu. '
        'A fé não nega o perigo, mas enxerga uma presença maior que o perigo. Pedir a Deus olhos abertos ajuda a não viver dominado pelo medo e a confiar na sua proteção.',
  ),
  ComentarioVersiculo(
    livro: '2KI',
    capitulo: 17,
    inicio: 7,
    fim: 18,
    titulo: 'A queda de Samaria',
    texto:
        'O relato explica a queda do reino do norte como fruto de longa infidelidade: Israel serviu a outros deuses, imitou as nações vizinhas e rejeitou os avisos dos profetas, até ser deportado pela Assíria. '
        'Não foi um acidente sem causa, mas o fim de um caminho de endurecimento. A passagem adverte contra acostumar-se ao pecado e ignorar quem nos chama à conversão enquanto ainda há tempo para mudar de vida.',
  ),
  ComentarioVersiculo(
    livro: '2KI',
    capitulo: 18,
    inicio: 3,
    fim: 7,
    titulo: 'A fidelidade de Ezequias',
    texto:
        'Ezequias faz o que é reto aos olhos do Senhor, remove os lugares altos, quebra os ídolos e confia em Deus como nenhum rei de Judá antes dele, guardando os mandamentos dados a Moisés. '
        'A reforma verdadeira começa por retirar o que ocupa o lugar de Deus. A confiança de Ezequias não é discurso: traduz-se em decisões concretas que purificam o culto e a vida inteira do povo de Judá.',
  ),
  ComentarioVersiculo(
    livro: '2KI',
    capitulo: 19,
    inicio: 14,
    fim: 19,
    titulo: 'Ezequias estende a carta',
    texto:
        'Ao receber a carta ameaçadora do rei da Assíria, Ezequias sobe ao Templo e estende-a diante do Senhor, reconhecendo que só Ele é Deus sobre todos os reinos da terra e pedindo a salvação de Jerusalém. '
        'É uma imagem bela de oração: levar a Deus, sem disfarces, a ameaça concreta que nos assusta. Quem coloca a própria causa nas mãos do Senhor encontra força para não ceder ao medo nem ao desespero.',
  ),
  ComentarioVersiculo(
    livro: '2KI',
    capitulo: 19,
    inicio: 32,
    fim: 36,
    titulo: 'Jerusalém é poupada',
    texto:
        'Deus promete defender Jerusalém por amor a si mesmo e a Davi, seu servo; o exército assírio é ferido durante a noite e Senaquerib volta para a sua terra. A cidade é salva sem que Judá vença pela própria força. '
        'A libertação é dom, não mérito. A passagem ensina a confiar que Deus guarda o seu povo e cumpre as promessas, mesmo quando a situação parece sem qualquer saída humana visível.',
  ),
  ComentarioVersiculo(
    livro: '2KI',
    capitulo: 20,
    inicio: 1,
    fim: 6,
    titulo: 'A oração de Ezequias doente',
    texto:
        'Doente de morte, Ezequias vira o rosto para a parede e ora com lágrimas, recordando a sua fidelidade. Deus escuta, vê as lágrimas e acrescenta quinze anos à sua vida, prometendo ainda defender a cidade. '
        'A oração sincera, mesmo entre lágrimas, é acolhida pelo Senhor. Nem sempre a resposta é a que imaginamos, mas ninguém que clama a Deus fica sem ser ouvido por Ele, que conhece cada lágrima e responde no tempo certo.',
  ),
  ComentarioVersiculo(
    livro: '2KI',
    capitulo: 21,
    inicio: 1,
    fim: 9,
    titulo: 'A infidelidade de Manassés',
    texto:
        'Manassés desfaz a reforma do pai: reconstrói os lugares altos, levanta altares a Baal e coloca ídolos até dentro do Templo, arrastando Judá para o mal. O contraste com Ezequias mostra como uma geração pode perder o que outra construiu. '
        'A fé não se herda automaticamente; cada pessoa e cada geração precisam escolher de novo o Senhor. Sem vigilância, o mal volta a ocupar os lugares de onde tinha sido expulso.',
  ),
  ComentarioVersiculo(
    livro: '2KI',
    capitulo: 22,
    inicio: 8,
    fim: 13,
    titulo: 'O Livro da Lei é encontrado',
    texto:
        'Durante as obras no Templo, o sacerdote Helcias encontra o Livro da Lei, que é lido diante do rei Josias. Ao ouvir as palavras, o rei rasga as vestes e manda consultar o Senhor, reconhecendo a infidelidade do povo. '
        'A Palavra de Deus, quando redescoberta, primeiro fere e depois cura: mostra o pecado, mas também abre o caminho da conversão. Deixar-se interpelar pela Escritura é o começo de toda reforma.',
  ),
  ComentarioVersiculo(
    livro: '2KI',
    capitulo: 23,
    inicio: 1,
    fim: 3,
    titulo: 'Josias renova a aliança',
    texto:
        'Josias reúne anciãos, sacerdotes, profetas e todo o povo, lê diante deles o Livro da Aliança e, junto à coluna, compromete-se a seguir o Senhor de todo o coração, e o povo adere à aliança. '
        'A conversão pessoal do rei torna-se renovação de toda a comunidade. Escutar juntos a Palavra e responder juntos fortalece a fé, porque ninguém se converte sozinho por muito tempo, sem apoio dos irmãos na fé e na caminhada.',
  ),
  ComentarioVersiculo(
    livro: '2KI',
    capitulo: 23,
    inicio: 21,
    fim: 25,
    titulo: 'A Páscoa de Josias',
    texto:
        'Josias ordena celebrar a Páscoa conforme o Livro da Aliança, e o relato diz que não houve Páscoa como aquela desde os dias dos juízes; nenhum rei se voltou para o Senhor como ele, de todo o coração. '
        'Celebrar a Páscoa é recordar que Deus liberta o seu povo. Quando a festa nasce da conversão e da escuta da Palavra, ela renova a identidade e a esperança de todo o povo reunido.',
  ),
  ComentarioVersiculo(
    livro: '2KI',
    capitulo: 24,
    inicio: 10,
    fim: 16,
    titulo: 'O exílio de Joaquim',
    texto:
        'Nabucodonosor cerca Jerusalém, o rei Joaquim rende-se e é deportado para a Babilônia com a corte, os artesãos e os tesouros do Templo, ficando apenas a gente pobre da terra. Começa o tempo doloroso do exílio. '
        'Mesmo no castigo, Deus não abandona o seu povo: no exílio, Israel aprenderá a buscar o Senhor sem templo nem rei, descobrindo que a sua presença acompanha os deportados também na terra estrangeira, longe de casa.',
  ),
  ComentarioVersiculo(
    livro: '2KI',
    capitulo: 25,
    inicio: 1,
    fim: 7,
    titulo: 'A queda de Jerusalém',
    texto:
        'Após longo cerco e fome, os babilônios abrem brecha nas muralhas; Sedecias foge, é capturado, vê os filhos mortos e é levado cego para a Babilônia. Jerusalém e o Templo caem, como os profetas tinham anunciado. '
        'É o ponto mais baixo da história de Judá, fruto de anos de infidelidade e de recusar a conversão. A passagem convida a levar a sério os avisos de Deus antes que seja tarde.',
  ),
  ComentarioVersiculo(
    livro: '2KI',
    capitulo: 25,
    inicio: 27,
    fim: 30,
    titulo: 'Um sinal de esperança',
    texto:
        'O livro termina com Joaquim, rei exilado, libertado da prisão na Babilônia, recebendo lugar à mesa do rei e sustento diário até ao fim da vida. É um sinal pequeno, mas real, de que a história não acabou. '
        'Deus preserva uma esperança mesmo no exílio, preparando o regresso futuro. Quando tudo parece perdido, Ele já está a guardar a semente de um novo começo para o seu povo escolhido, para sempre.',
  ),
  ComentarioVersiculo(
    livro: '1CH',
    capitulo: 16,
    inicio: 8,
    fim: 11,
    titulo: 'Buscar o Senhor sem cessar',
    texto:
        'O louvor diante da arca começa chamando Israel a dar graças, invocar o nome do Senhor e anunciar suas obras. A memória das maravilhas de Deus alimenta a fé, porque quem recorda o que Ele fez aprende a confiar '
        'no que ainda fará. Buscar a face do Senhor sem cessar não é ansiedade, mas perseverança: colocar Deus no centro da vida, voltar a Ele na alegria e na prova, e deixar que o coração se alegre em sua presença.',
  ),
  ComentarioVersiculo(
    livro: '1CH',
    capitulo: 17,
    inicio: 11,
    fim: 14,
    titulo: 'Uma casa para sempre',
    texto:
        'Davi queria construir uma casa para Deus, mas o Senhor promete construir a casa de Davi. A descendência do rei receberá um reino firme, e Deus será pai para esse filho. A promessa ultrapassa Salomão e aponta para Cristo, '
        'filho de Davi, cujo reino não terá fim. A fé católica lê aqui a fidelidade de Deus à aliança: Ele não abandona seu povo, mas conduz a história até o Messias, em quem todas as promessas encontram seu sim.',
  ),
  ComentarioVersiculo(
    livro: '1CH',
    capitulo: 17,
    inicio: 23,
    fim: 27,
    titulo: 'A oração confiante de Davi',
    texto:
        'Davi não se apoia em seus méritos, mas na palavra que Deus pronunciou. Ele pede que a promessa se cumpra para que o nome do Senhor seja engrandecido e sua casa permaneça abençoada. Esta é a oração humilde de '
        'quem sabe que tudo é dom: Deus falou primeiro, e o homem responde com confiança. Também nós rezamos assim quando apresentamos ao Pai suas promessas, não para impor nossa vontade, mas para descansar em sua fidelidade e buscar sua glória.',
  ),
  ComentarioVersiculo(
    livro: '1CH',
    capitulo: 21,
    inicio: 8,
    fim: 10,
    titulo: 'Confessar o pecado',
    texto:
        'Depois do recenseamento feito por orgulho e confiança nos números, Davi reconhece: pequei gravemente. A conversão começa quando deixamos de justificar o erro e o confessamos diante de Deus, pedindo que Ele afaste a culpa. O rei não foge '
        'das consequências, mas se entrega à misericórdia do Senhor. No sacramento da reconciliação, a Igreja continua esse caminho: exame sincero, dor pelo pecado, confissão e propósito de vida nova, porque Deus perdoa quem volta a Ele com coração contrito.',
  ),
  ComentarioVersiculo(
    livro: '1CH',
    capitulo: 22,
    inicio: 12,
    fim: 13,
    titulo: 'Sabedoria para guardar a Lei',
    texto:
        'Davi pede para Salomão discernimento e entendimento, para que guarde a lei do Senhor e governe Israel com retidão. A verdadeira prosperidade não está apenas em construir o Templo, mas em obedecer aos mandamentos com coragem e '
        'sem medo. Quem exerce autoridade, na família, no trabalho ou na comunidade, precisa dessa sabedoria que vem de Deus: inteligência iluminada pela fé, coração dócil à sua palavra e firmeza para fazer o bem mesmo quando custa.',
  ),
  ComentarioVersiculo(
    livro: '1CH',
    capitulo: 28,
    inicio: 9,
    fim: 10,
    titulo: 'Conhecer o Deus de teu pai',
    texto:
        'Davi exorta Salomão a conhecer o Deus de seu pai e servi-lo de coração íntegro e alma generosa. Deus sonda os corações e conhece os pensamentos; não basta uma religião exterior. Quem O busca, encontra; quem O abandona, afasta-se da '
        'vida. A fé recebida dos pais precisa tornar-se escolha pessoal, sustentada pela oração, pelos sacramentos e pela obediência diária. Assim, a missão confiada a cada um pode ser cumprida com coragem, sem dividir o coração entre Deus e os ídolos.',
  ),
  ComentarioVersiculo(
    livro: '1CH',
    capitulo: 28,
    inicio: 20,
    fim: 21,
    titulo: 'Coragem, não temas',
    texto:
        'Diante da obra imensa do Templo, Davi anima Salomão: sê forte e corajoso, não temas nem te apavores, porque o Senhor estará contigo. Deus não abandona quem Ele chama, e coloca ao nosso lado pessoas que ajudam na missão. A '
        'coragem cristã não é ausência de medo, mas confiança de que Deus sustenta a obra que Ele mesmo inspirou. Quando a tarefa parece maior que nossas forças, a resposta é trabalhar com fidelidade, sabendo que o Senhor completa o que começa.',
  ),
  ComentarioVersiculo(
    livro: '1CH',
    capitulo: 29,
    inicio: 10,
    fim: 13,
    titulo: 'Tudo vem de Ti',
    texto:
        'Na oração de louvor, Davi reconhece que a grandeza, o poder, a glória e a majestade pertencem ao Senhor, e que tudo o que existe no céu e na terra é dele. Por isso, as ofertas para o Templo não '
        'são uma perda, mas a devolução agradecida do que primeiro recebemos. Esta verdade liberta da avareza e do orgulho: somos administradores dos dons de Deus, chamados a colocá-los a serviço de sua casa, dos pobres e da missão da Igreja.',
  ),
  ComentarioVersiculo(
    livro: '2CH',
    capitulo: 5,
    inicio: 13,
    fim: 14,
    titulo: 'A glória enche a casa',
    texto:
        'Quando os cantores e músicos louvam a uma só voz a bondade e a misericórdia do Senhor, a nuvem da glória enche o Templo e os sacerdotes não conseguem permanecer em pé. Deus habita no louvor de seu povo e '
        'manifesta sua presença onde há unidade, reverência e gratidão. Na liturgia da Igreja, especialmente na Eucaristia, o Senhor continua presente de modo real e misterioso. Aproximamo-nos, por isso, com adoração, silêncio interior e coração reconciliado, reconhecendo que Ele é santo.',
  ),
  ComentarioVersiculo(
    livro: '2CH',
    capitulo: 6,
    inicio: 18,
    fim: 21,
    titulo: 'O céu não Te pode conter',
    texto:
        'Salomão sabe que nem o céu dos céus pode conter Deus, e muito menos a casa que ele construiu. Mesmo assim, pede que o Senhor escute a oração feita neste lugar e perdoe seu povo. O Templo não aprisiona Deus; '
        'é sinal de sua aliança e lugar onde Israel aprende a voltar-se para Ele. Também nossas igrejas são casas de oração: nelas, a comunidade se reúne, escuta a palavra, celebra os sacramentos e intercede pelo mundo, confiante na misericórdia divina.',
  ),
  ComentarioVersiculo(
    livro: '2CH',
    capitulo: 7,
    inicio: 1,
    fim: 3,
    titulo: 'O fogo da dedicação',
    texto:
        'Ao terminar a oração de Salomão, o fogo desce do céu, consome os sacrifícios e a glória do Senhor enche a casa. O povo se prostra e louva a Deus, porque Ele é bom e sua misericórdia dura para sempre. '
        'A dedicação do Templo mostra que toda obra humana só encontra sentido quando Deus a acolhe e santifica. Na vida cristã, oferecemos nosso trabalho, nossas famílias e nossos projetos ao Senhor, pedindo que seu Espírito os purifique e os torne fecundos.',
  ),
  ComentarioVersiculo(
    livro: '2CH',
    capitulo: 7,
    inicio: 12,
    fim: 15,
    titulo: 'Se meu povo se humilhar',
    texto:
        'Deus promete escutar quando seu povo se humilhar, orar, buscar sua face e se converter dos maus caminhos; então Ele perdoará o pecado e curará a terra. A conversão verdadeira une humildade, oração e mudança concreta de vida. Não basta '
        'pedir bênçãos mantendo o coração preso ao mal. Na Quaresma e em toda a vida, a Igreja nos chama a esse retorno: jejum, esmola, reconciliação e escuta da palavra, para que a misericórdia de Deus renove pessoas, famílias e comunidades.',
  ),
  ComentarioVersiculo(
    livro: '2CH',
    capitulo: 20,
    inicio: 15,
    fim: 17,
    titulo: 'A batalha é de Deus',
    texto:
        'Diante de um exército muito maior, Josafá e Judá recebem uma palavra de consolo: não temais, porque a batalha não é vossa, mas de Deus. Eles devem tomar posição e ver a salvação do Senhor. A confiança não dispensa '
        'a presença e a obediência, mas reconhece que a vitória final vem de Deus. Nas lutas contra o pecado, o medo e as provações, o cristão permanece firme na oração e nos sacramentos, sabendo que Cristo já venceu o mal.',
  ),
  ComentarioVersiculo(
    livro: '2CH',
    capitulo: 30,
    inicio: 8,
    fim: 9,
    titulo: 'Voltai ao Senhor',
    texto:
        'Ezequias convida todo Israel a não endurecer a cerviz como os pais, mas a voltar ao Senhor e celebrar a Páscoa. Quem se converte encontra um Deus clemente e misericordioso, que não desvia o rosto de quem retorna. O convite atravessa '
        'as divisões do povo e alcança também os afastados. A Igreja faz o mesmo quando chama os fiéis à Eucaristia e à reconciliação: ninguém está longe demais para a misericórdia, desde que aceite levantar-se e voltar para a casa do Pai.',
  ),
  ComentarioVersiculo(
    livro: '2CH',
    capitulo: 32,
    inicio: 7,
    fim: 8,
    titulo: 'Conosco está o Senhor',
    texto:
        'Cercado pela ameaça assíria, Ezequias anima o povo: sede fortes e corajosos, não temais o rei da Assíria nem a multidão que o acompanha, porque conosco há um maior do que com ele. O inimigo conta apenas com um braço '
        'de carne; Israel conta com o Senhor, que ajuda e luta por seu povo. A fé não nega o perigo, mas o olha à luz da presença de Deus. Essa confiança sustenta a perseverança quando as forças humanas parecem insuficientes.',
  ),
  ComentarioVersiculo(
    livro: '2CH',
    capitulo: 34,
    inicio: 31,
    fim: 32,
    titulo: 'A aliança de Josias',
    texto:
        'Depois de escutar o livro da Lei encontrado no Templo, Josias faz aliança diante do Senhor, comprometendo-se a segui-lo de todo o coração e de toda a alma, e faz o povo aderir a essa aliança. A palavra de '
        'Deus, quando acolhida, não fica em emoção passageira: gera compromisso, reforma de vida e responsabilidade comum. Também hoje, escutar a Escritura na Igreja deve conduzir à conversão pessoal e a comunidades que vivem o Evangelho com coerência e alegria.',
  ),
  ComentarioVersiculo(
    livro: 'EZR',
    capitulo: 1,
    inicio: 2,
    fim: 4,
    titulo: 'O retorno do exílio',
    texto:
        'Ciro, rei da Pérsia, reconhece que o Senhor lhe deu os reinos da terra e o encarregou de reconstruir sua casa em Jerusalém. Quem pertence ao povo de Deus pode subir, e os vizinhos devem ajudar com prata, ouro, bens '
        'e ofertas. Deus conduz a história mesmo por meio de governantes estrangeiros e abre caminho para o retorno dos exilados. A esperança cristã aprende aqui que nenhuma noite é definitiva: o Senhor pode levantar seu povo e recomeçar a obra.',
  ),
  ComentarioVersiculo(
    livro: 'EZR',
    capitulo: 3,
    inicio: 10,
    fim: 11,
    titulo: 'Os alicerces do Templo',
    texto:
        'Quando os construtores lançam os alicerces do Templo, os sacerdotes com trombetas e os levitas com címbalos louvam ao Senhor, porque Ele é bom e sua misericórdia sobre Israel dura para sempre. Todo o povo grita de alegria. Recomeçar '
        'depois da ruína exige fé: os alicerces ainda são pequenos, mas já são motivo de louvor. Assim também a vida espiritual se reconstrói passo a passo, com gratidão pelo que Deus já fez e confiança no que Ele ainda completará.',
  ),
  ComentarioVersiculo(
    livro: 'EZR',
    capitulo: 3,
    inicio: 12,
    fim: 13,
    titulo: 'Choro e alegria juntos',
    texto:
        'Muitos sacerdotes, levitas e chefes idosos, que tinham visto o primeiro Templo, choram em voz alta ao ver os novos alicerces, enquanto outros gritam de alegria, de modo que mal se distingue um som do outro. Deus acolhe tanto a '
        'saudade pelo que se perdeu quanto a alegria pelo recomeço. A fé não precisa fingir que a dor não existe. Ela coloca lágrimas e esperança nas mãos do Senhor, que transforma ruínas em caminho de vida nova para seu povo.',
  ),
  ComentarioVersiculo(
    livro: 'EZR',
    capitulo: 6,
    inicio: 16,
    fim: 17,
    titulo: 'A dedicação da casa de Deus',
    texto:
        'Os filhos de Israel, sacerdotes e levitas celebram com alegria a dedicação da casa de Deus, oferecendo sacrifícios em ação de graças. Depois de anos de interrupções e oposição, o Templo reconstruído é entregue ao Senhor. A perseverança na '
        'obra de Deus nem sempre é rápida, mas Ele sustenta quem não desiste. Na Igreja, cada comunidade viva é casa espiritual edificada sobre Cristo; por isso celebramos, agradecemos e renovamos o compromisso de ser pedras vivas no edifício de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'EZR',
    capitulo: 7,
    inicio: 9,
    fim: 10,
    titulo: 'O coração de Esdras',
    texto:
        'Esdras chega a Jerusalém porque a boa mão de Deus estava sobre ele. Antes disso, ele tinha disposto o coração para estudar a lei do Senhor, praticá-la e ensiná-la em Israel. Esta ordem é preciosa: primeiro escutar e '
        'viver a palavra, depois ensiná-la aos outros. Quem serve na catequese, na família ou na comunidade precisa dessa preparação interior, feita de oração, estudo e coerência. A mão de Deus acompanha quem busca sua vontade com sinceridade e perseverança.',
  ),
  ComentarioVersiculo(
    livro: 'EZR',
    capitulo: 8,
    inicio: 21,
    fim: 23,
    titulo: 'Jejum para o caminho',
    texto:
        'Antes de partir para Jerusalém, Esdras proclama um jejum junto ao rio, para humilhar-se diante de Deus e pedir caminho seguro para o grupo, as crianças e os bens. Ele confia que a mão do Senhor protege quem O busca. '
        'O jejum cristão não é exibição nem barganha, mas oração feita com o corpo: reconhece nossa pobreza, fortalece a confiança e abre espaço para Deus. Nas decisões importantes, unir oração, jejum e prudência ajuda a caminhar sob a proteção divina.',
  ),
  ComentarioVersiculo(
    livro: 'EZR',
    capitulo: 9,
    inicio: 6,
    fim: 9,
    titulo: 'Vergonha e misericórdia',
    texto:
        'Esdras confessa com vergonha os pecados do povo, reconhecendo que as iniquidades cresceram até o céu. Ao mesmo tempo, recorda que Deus, em sua graça, deixou um resto, deu um lugar seguro em seu santuário e não abandonou os '
        'exilados na servidão. A confissão verdadeira olha para o pecado sem desespero, porque também contempla a misericórdia já recebida. Assim rezamos pela Igreja e por nossas comunidades: com dor pelo mal, gratidão pela graça e desejo sincero de reparação.',
  ),
  ComentarioVersiculo(
    livro: 'EZR',
    capitulo: 10,
    inicio: 10,
    fim: 12,
    titulo: 'Confessar e fazer sua vontade',
    texto:
        'Esdras chama o povo a confessar sua culpa diante do Senhor e a fazer a vontade dele, afastando-se do que o conduziu à infidelidade. A assembleia responde em voz alta que fará conforme a palavra. A conversão precisa tornar-se decisão '
        'pública e concreta, não apenas sentimento. Quando uma comunidade reconhece seus erros, pede perdão e muda de rumo, Deus renova a aliança. O caminho pode ser exigente, mas a obediência à palavra abre espaço para a cura e para a vida.',
  ),
  ComentarioVersiculo(
    livro: 'NEH',
    capitulo: 1,
    inicio: 5,
    fim: 7,
    titulo: 'A oração de Neemias',
    texto:
        'Ao saber da miséria de Jerusalém, Neemias chora, jejua e ora ao Deus do céu, grande e temível, que guarda a aliança e a misericórdia com os que O amam. Ele confessa os pecados dos filhos de Israel e '
        'também os de sua casa, sem se colocar acima do povo. Toda obra de reconstrução começa assim: compaixão pela realidade, oração perseverante e confissão humilde. Antes de agir, Neemias coloca a cidade e o próprio coração nas mãos do Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'NEH',
    capitulo: 2,
    inicio: 17,
    fim: 18,
    titulo: 'Levantemo-nos e edifiquemos',
    texto:
        'Neemias mostra ao povo a desolação de Jerusalém e os convida a reconstruir o muro, para que não sejam mais objeto de opróbrio. Ele conta como a boa mão de Deus estava sobre ele e as palavras do rei, '
        'e o povo responde com ânimo: levantemo-nos e edifiquemos. A esperança se torna trabalho comum quando alguém testemunha a ação de Deus e convoca os outros. Na Igreja, reconstruir famílias, comunidades e obras de caridade pede essa mesma coragem partilhada.',
  ),
  ComentarioVersiculo(
    livro: 'NEH',
    capitulo: 4,
    inicio: 6,
    fim: 7,
    titulo: 'Coração para trabalhar',
    texto:
        'O muro é reconstruído até a metade porque o povo tinha coração para trabalhar, mesmo quando os adversários se irritam ao ver o progresso e as brechas começarem a fechar-se. A obra de Deus avança quando cada um faz sua '
        'parte com ânimo, sem deixar que a oposição roube a perseverança. Nem sempre vemos a construção inteira pronta; basta fechar a brecha que nos cabe hoje. Com oração, vigilância e trabalho fiel, o Senhor sustenta a edificação de seu povo.',
  ),
  ComentarioVersiculo(
    livro: 'NEH',
    capitulo: 5,
    inicio: 14,
    fim: 15,
    titulo: 'Autoridade sem explorar',
    texto:
        'Neemias recorda que, durante seu governo, não comeu o pão do governador nem pesou sobre o povo, ao contrário dos governadores anteriores, que oprimiam e cobravam pesadamente. Ele agiu assim por temor de Deus. A autoridade verdadeira serve, não '
        'explora; protege os pobres em vez de enriquecer à custa deles. Este exemplo interpela quem tem responsabilidade na Igreja, na família e na sociedade: governar, ensinar e cuidar devem ser feitos com justiça, desinteresse e reverência diante do Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'NEH',
    capitulo: 6,
    inicio: 15,
    fim: 16,
    titulo: 'O muro concluído',
    texto:
        'O muro de Jerusalém fica pronto em cinquenta e dois dias, e os adversários reconhecem que aquela obra foi feita com a ajuda de Deus. O que parecia impossível para um povo pobre e cercado de oposição torna-se sinal da '
        'presença do Senhor. A conclusão da obra não é motivo de vanglória, mas de testemunho: até os de fora percebem a mão divina. Quando Deus ajuda, a perseverança humilde vence o desânimo e a cidade volta a ter segurança e dignidade.',
  ),
  ComentarioVersiculo(
    livro: 'NEH',
    capitulo: 8,
    inicio: 8,
    fim: 10,
    titulo: 'A alegria do Senhor',
    texto:
        'Esdras e os levitas leem o livro da Lei de modo claro, explicando o sentido para que o povo compreenda. Ao ouvir a palavra, muitos choram, mas Neemias os convida a não se entristecer: este dia é consagrado '
        'ao Senhor, e a alegria do Senhor é a vossa força. Devem comer, beber e repartir com quem nada preparou. A palavra que convence do pecado também consola e envia à caridade; a alegria de Deus fortalece para recomeçar.',
  ),
  ComentarioVersiculo(
    livro: 'NEH',
    capitulo: 9,
    inicio: 17,
    fim: 19,
    titulo: 'Deus pronto a perdoar',
    texto:
        'Na grande oração de confissão, o povo recorda que os pais foram rebeldes e endureceram a cerviz, mas Deus é um Deus de perdão, clemente e misericordioso, lento para a ira e rico em bondade, que não os abandonou nem '
        'mesmo diante do bezerro de ouro. No deserto, a coluna de nuvem e de fogo continuou guiando Israel. A memória da misericórdia sustenta a conversão: por mais grave que seja a infidelidade, o Senhor permanece fiel e pronto a acolher.',
  ),
  ComentarioVersiculo(
    livro: 'NEH',
    capitulo: 12,
    inicio: 42,
    fim: 43,
    titulo: 'Alegria na dedicação dos muros',
    texto:
        'Na dedicação dos muros, os cantores fazem ouvir sua voz, oferecem-se grandes sacrifícios e o povo se alegra, porque Deus lhe dera grande alegria; mulheres e crianças também participam, e o júbilo de Jerusalém é ouvido de longe. A '
        'reconstrução termina em festa e ação de graças, não em orgulho. Toda obra concluída com a ajuda de Deus deve tornar-se louvor partilhado por toda a comunidade, para que a alegria do Senhor seja testemunho diante da cidade inteira.',
  ),
  ComentarioVersiculo(
    livro: 'TOB',
    capitulo: 1,
    inicio: 16,
    fim: 20,
    titulo: 'Sepultar os mortos no exílio',
    texto:
        'Longe da terra prometida e sob vigilância de um rei violento, Tobit continua a fazer o bem que a Lei ensina, sobretudo sepultando os israelitas mortos e abandonados. A sua fidelidade não depende de segurança, reconhecimento ou recompensa imediata, pois nasce do temor de Deus e da compaixão pelo próximo. Quando a perseguição lhe tira os bens, percebe-se que a justiça praticada em segredo vale mais do que a prosperidade. A Igreja reconhece aqui uma obra de misericórdia corporal que honra a dignidade da pessoa mesmo depois da morte.',
  ),
  ComentarioVersiculo(
    livro: 'TOB',
    capitulo: 3,
    inicio: 11,
    fim: 17,
    titulo: 'Duas orações ouvidas no céu',
    texto:
        'Sara reza depois de anos de humilhação e de luto, sem transformar a dor em revolta contra Deus. A sua súplica é sincera, reconhece a inocência, entrega a própria vida ao Senhor e pede que a vergonha seja afastada. O texto mostra que a oração de Tobit e a de Sara chegam juntas diante da glória de Deus, e Rafael é enviado para curar ambos. Nenhuma lágrima fiel é inútil: Deus ouve no seu tempo, prepara a resposta por caminhos discretos e transforma sofrimento em libertação e alegria.',
  ),
  ComentarioVersiculo(
    livro: 'TOB',
    capitulo: 4,
    inicio: 5,
    fim: 11,
    titulo: 'A esmola que guarda da treva',
    texto:
        'Antes da viagem, Tobit ensina ao filho que a riqueza verdadeira se mede pela justiça, pela misericórdia e pela esmola feita conforme as posses de cada um. Quem tem muito deve dar muito, quem tem pouco não deve temer partilhar do pouco, porque Deus vê a intenção e não apenas a quantia. A esmola não compra o céu como um negócio, mas liberta o coração da avareza, socorre o pobre e acumula um tesouro diante de Deus. Assim, a fé de Tobit une oração, honestidade e caridade concreta.',
  ),
  ComentarioVersiculo(
    livro: 'TOB',
    capitulo: 8,
    inicio: 5,
    fim: 9,
    titulo: 'O matrimônio começado em oração',
    texto:
        'Na noite das bodas, Tobias e Sara não começam a vida comum apenas pelo desejo ou pelo medo do passado, mas levantam-se para rezar juntos e pedir a misericórdia de Deus. Tobias reconhece que Sara lhe é dada como esposa segundo a vontade divina e declara que a recebe não por paixão desordenada, mas com retidão e verdade. O matrimônio aparece como aliança santa, aberta à bênção, à fidelidade e à vida. Quando os esposos colocam Deus no centro, o amor torna-se mais puro, paciente e capaz de vencer o mal.',
  ),
  ComentarioVersiculo(
    livro: 'TOB',
    capitulo: 11,
    inicio: 7,
    fim: 15,
    titulo: 'Os olhos de Tobit se abrem',
    texto:
        'O regresso de Tobias traz a cura preparada ao longo de toda a viagem: o fel do peixe, aplicado segundo a palavra de Rafael, devolve a vista a Tobit. O pai que chorara na cegueira abraça o filho, bendiz a Deus e reconhece que a sua misericórdia o alcançou. A cena une gratidão familiar e louvor público, porque o dom recebido não deve ficar escondido. Deus cura também as cegueiras interiores quando acolhemos a sua orientação, obedecemos com confiança e aprendemos a ver a vida como graça.',
  ),
  ComentarioVersiculo(
    livro: 'TOB',
    capitulo: 12,
    inicio: 8,
    fim: 15,
    titulo: 'Oração, jejum e esmola',
    texto:
        'Rafael revela que a oração acompanhada de jejum e esmola é melhor do que ajuntar tesouros com injustiça. As três práticas corrigem o coração por inteiro: a oração eleva a Deus, o jejum disciplina os desejos e a esmola abre as mãos ao necessitado. O anjo também mostra que apresentava diante de Deus as súplicas de Tobit e Sara, sinal do cuidado celeste pela vida dos fiéis. A doutrina católica vê aqui a comunhão entre céu e terra, sem substituir Cristo, único mediador, mas participando da sua intercessão.',
  ),
  ComentarioVersiculo(
    livro: 'TOB',
    capitulo: 13,
    inicio: 1,
    fim: 8,
    titulo: 'Bendito seja Deus para sempre',
    texto:
        'Depois da cura, Tobit transforma a experiência pessoal em hino de louvor ao Deus que castiga e tem misericórdia, que fere e cura, e que conduz o seu povo mesmo no exílio. A gratidão não fica presa ao benefício recebido, mas alarga-se até Jerusalém e à esperança de restauração de Israel. Quem foi socorrido por Deus é chamado a anunciá-lo diante dos outros, para que também eles se convertam de todo o coração. A oração de ação de graças educa a memória, vence o esquecimento e renova a confiança nas promessas divinas.',
  ),
  ComentarioVersiculo(
    livro: 'JDT',
    capitulo: 4,
    inicio: 9,
    fim: 15,
    titulo: 'Israel clama com jejum e cinza',
    texto:
        'Diante do exército de Holofernes, Israel não confia apenas em muralhas ou armas, mas reúne-se em oração, jejum, saco e cinza, com os sacerdotes prostrados diante do altar. O povo reconhece a gravidade do perigo e volta-se para Deus como comunidade, incluindo crianças, mulheres e anciãos. A penitência comum mostra que a crise exterior também pede conversão interior e humildade. Quando uma nação, uma família ou uma pessoa se reconhece necessitada, a súplica sincera abre espaço para a ação salvadora de Deus, que escuta o clamor dos humildes.',
  ),
  ComentarioVersiculo(
    livro: 'JDT',
    capitulo: 5,
    inicio: 17,
    fim: 21,
    titulo: 'Aquior adverte Holofernes',
    texto:
        'Aquior explica a Holofernes que a força de Israel não está no número de soldados, mas na fidelidade ao Deus que o protege enquanto o povo não peca. Se Israel permanecer justo, nenhum império o vencerá; se se afastar da Lei, tornar-se-á vulnerável. A advertência é incómoda para o orgulho militar, porque coloca a história sob o juízo de Deus e não apenas sob a lógica do poder. Também hoje, a segurança verdadeira nasce da retidão e da confiança no Senhor, enquanto a injustiça corrói por dentro qualquer grandeza aparente.',
  ),
  ComentarioVersiculo(
    livro: 'JDT',
    capitulo: 8,
    inicio: 11,
    fim: 17,
    titulo: 'Não ponhais Deus à prova',
    texto:
        'Judite repreende os anciãos por marcarem um prazo para Deus salvar Betúlia, como se o Senhor pudesse ser pressionado por ultimatos humanos. A fé verdadeira suplica com perseverança, mas não impõe condições nem confunde esperança com exigência. Deus pode socorrer nos dias que quer, e também pode permitir a provação para purificar o coração do povo. A viúva ensina que a paciência confiante é mais forte do que o desespero apressado. Quem crê deve fazer a sua parte, rezar sem cessar e deixar a Deus o modo e o tempo da salvação.',
  ),
  ComentarioVersiculo(
    livro: 'JDT',
    capitulo: 9,
    inicio: 11,
    fim: 14,
    titulo: 'A força de Deus está nos humildes',
    texto:
        'Na sua oração, Judite confessa que o poder de Deus não se apoia na multidão dos guerreiros nem na força dos cavalos, mas se manifesta em favor dos humildes, dos fracos e dos desesperados. Ela reconhece a própria pequenez e pede que o Senhor desfaça a soberba do inimigo pela mão de uma mulher. Esta súplica antecipa o modo constante de Deus agir na Escritura, escolhendo instrumentos pobres para confundir os orgulhosos. A humildade não é fraqueza resignada, mas confiança total naquele que levanta os abatidos e derruba os tronos da arrogância.',
  ),
  ComentarioVersiculo(
    livro: 'JDT',
    capitulo: 10,
    inicio: 10,
    fim: 16,
    titulo: 'Judite sai ao encontro do perigo',
    texto:
        'Judite deixa Betúlia acompanhada apenas pela sua serva, depois de ser abençoada pelos anciãos que reconhecem nela sabedoria e temor de Deus. A sua beleza e compostura não são vaidade, mas parte de uma missão assumida com coragem e discernimento para salvar o povo. Ela avança para o campo inimigo sabendo que a vida está em risco e que só Deus pode dar êxito ao plano. A coragem cristã não é imprudência nem busca de glória pessoal, mas obediência confiante quando o bem dos outros exige sacrifício e presença decidida.',
  ),
  ComentarioVersiculo(
    livro: 'JDT',
    capitulo: 13,
    inicio: 6,
    fim: 10,
    titulo: 'A cabeça de Holofernes',
    texto:
        'Sozinha na tenda, Judite reza mais uma vez antes de agir e atribui a Deus a força para cumprir a libertação de Israel. O golpe contra Holofernes põe fim à ameaça que oprimia Betúlia e desorganiza o exército invasor, mostrando que a tirania pode cair quando Deus suscita um instrumento fiel. O texto não celebra a violência por si mesma, mas a salvação de um povo cercado e destinado à escravidão. Judite regressa sem procurar honra própria, e a vitória é reconhecida como obra do Senhor que defende os humildes.',
  ),
  ComentarioVersiculo(
    livro: 'JDT',
    capitulo: 16,
    inicio: 13,
    fim: 17,
    titulo: 'Cântico ao Deus que quebra as guerras',
    texto:
        'No cântico final, Judite proclama que Deus quebra as guerras, recebe o louvor do seu povo e é grande em força sem que ninguém resista à sua voz. A vitória não é atribuída à astúcia humana, mas ao Senhor que fez tremer os montes e protegeu os que o temem. O hino também recorda o juízo sobre os ímpios, para que a libertação não seja confundida com impunidade do mal. A Igreja canta com Judite a confiança de que Deus continua a defender os pequenos e a conduzir a história para a justiça.',
  ),
  ComentarioVersiculo(
    livro: 'ESG',
    capitulo: 2,
    inicio: 15,
    fim: 18,
    titulo: 'Ester torna-se rainha',
    texto:
        'Ester é escolhida entre muitas jovens e recebe a coroa, mas a sua elevação no palácio não apaga a origem humilde nem o vínculo com Mardoqueu e com o seu povo. A providência de Deus trabalha também através de circunstâncias aparentemente comuns, preparando com antecedência a pessoa que servirá num momento decisivo. Ester não procura ostentação, mantém discrição sobre a sua identidade e guarda obediência ao conselho recebido. O texto ensina a reconhecer que posições, talentos e oportunidades são dons a administrar com responsabilidade, sobretudo quando podem proteger vidas ameaçadas.',
  ),
  ComentarioVersiculo(
    livro: 'ESG',
    capitulo: 3,
    inicio: 8,
    fim: 13,
    titulo: 'O decreto contra os judeus',
    texto:
        'Amã transforma o ressentimento pessoal contra Mardoqueu num plano de extermínio contra todo o povo judeu, usando mentira, dinheiro e a autoridade do rei. O decreto revela como o ódio, quando ganha poder político, procura legitimar-se com linguagem de ordem e segurança. Ester mostra que a injustiça raramente se apresenta como mal puro; disfarça-se de necessidade pública para esconder interesses e preconceitos. Diante de leis injustas, a fé não autoriza indiferença, mas pede coragem, verdade e defesa dos inocentes, mesmo quando o perigo parece organizado e irreversível.',
  ),
  ComentarioVersiculo(
    livro: 'ESG',
    capitulo: 4,
    inicio: 13,
    fim: 17,
    titulo: 'Se eu perecer, perecerei',
    texto:
        'Mardoqueu faz Ester compreender que o palácio não a isenta da sorte do seu povo e que talvez ela tenha chegado à realeza exatamente para aquela hora. Ester responde pedindo jejum comum e decide apresentar-se ao rei, mesmo contra a lei, aceitando o risco de morte. A sua frase de entrega não é fatalismo, mas confiança depois da oração e do discernimento. Deus muitas vezes coloca cada pessoa num lugar concreto para servir, e a omissão por medo pode custar vidas. A coragem fiel nasce da intercessão e da disponibilidade para se oferecer.',
  ),
  ComentarioVersiculo(
    livro: 'ESG',
    capitulo: 6,
    inicio: 10,
    fim: 13,
    titulo: 'Mardoqueu honrado por Amã',
    texto:
        'Numa reviravolta providencial, o rei manda Amã honrar publicamente Mardoqueu, justamente o homem que ele pretendia enforcar. A cena desmascara a soberba de quem já se via exaltado e mostra como Deus pode inverter situações sem ruído, usando até a insónia de um rei e a leitura de um registo antigo. Amã regressa humilhado e pressente a própria queda, porque a injustiça começa a voltar-se contra quem a preparou. O episódio consola os perseguidos: a verdade esquecida pode ser lembrada no tempo certo, e a honra dos justos não depende dos seus inimigos.',
  ),
  ComentarioVersiculo(
    livro: 'ESG',
    capitulo: 7,
    inicio: 3,
    fim: 10,
    titulo: 'Ester denuncia Amã no banquete',
    texto:
        'No segundo banquete, Ester finalmente revela a sua identidade e denuncia Amã como o inimigo que vendeu o seu povo à destruição. A palavra dita no momento oportuno, depois de oração, jejum e prudência, desmonta a intriga e expõe o culpado diante do rei. Amã cai na própria armadilha e é enforcado na forca preparada para Mardoqueu. O texto valoriza a coragem de falar quando o silêncio protegeria apenas a própria segurança. A verdade, unida à intercessão e ao discernimento do tempo, pode salvar uma comunidade inteira da injustiça.',
  ),
  ComentarioVersiculo(
    livro: 'ESG',
    capitulo: 9,
    inicio: 20,
    fim: 28,
    titulo: 'A festa de Purim',
    texto:
        'Mardoqueu institui os dias de Purim para que Israel recorde anualmente como a tristeza se transformou em alegria e o luto em festa. A memória da libertação deve ser celebrada com banquetes, partilha de alimentos e presentes aos pobres, para que a gratidão não fique só em palavras. Recordar o que Deus fez fortalece as gerações futuras contra o medo e o esquecimento. Também a vida cristã precisa de memória agradecida: quem reconhece os livramentos recebidos aprende a confiar, a festejar com os outros e a socorrer quem ainda vive sob ameaça.',
  ),
  ComentarioVersiculo(
    livro: '1MA',
    capitulo: 1,
    inicio: 54,
    fim: 64,
    titulo: 'A abominação no Templo',
    texto:
        'Antíoco profana o Templo, impõe cultos estranhos, queima os livros da Lei e persegue quem permanece fiel à aliança, incluindo mulheres e crianças. Muitos em Israel preferem morrer a comer alimentos impuros ou profanar o sábado, mostrando que a fé não é um ornamento negociável conforme a pressão do império. A passagem denuncia a violência de quem quer uniformizar consciências e apagar a identidade religiosa de um povo. Para os cristãos, a fidelidade pode exigir resistência pacífica e firme, sem ódio, quando o poder pretende ocupar o lugar que só pertence a Deus.',
  ),
  ComentarioVersiculo(
    livro: '1MA',
    capitulo: 2,
    inicio: 15,
    fim: 28,
    titulo: 'Matatias levanta-se em Modin',
    texto:
        'Em Modin, Matatias recusa sacrificar aos ídolos, mesmo com promessas de honra e riqueza, e declara que ele e os seus filhos permanecerão fiéis à aliança dos pais. O seu gesto marca o início da resistência macabeia contra a helenização forçada e a apostasia promovida pelo rei. A cena é dura e pertence a um contexto de perseguição extrema, mas o centro está na recusa de trocar Deus por vantagens. A fé verdadeira não se vende por segurança nem por prestígio, e por vezes começa numa família que decide não ceder.',
  ),
  ComentarioVersiculo(
    livro: '1MA',
    capitulo: 3,
    inicio: 16,
    fim: 24,
    titulo: 'A vitória não depende do número',
    texto:
        'Diante de um exército muito maior, Judas Macabeu anima os seus homens lembrando que a vitória não depende da multidão, mas da força que vem do céu. Eles lutam pela vida, pela Lei e pelo Templo, enquanto os inimigos combatem por orgulho e ganância. A confiança em Deus não dispensa preparação nem coragem, mas impede que o medo tenha a última palavra. Também nas lutas espirituais e nas causas justas, o cristão não mede a esperança apenas pelos recursos visíveis, porque Deus pode agir através de poucos que permanecem fiéis.',
  ),
  ComentarioVersiculo(
    livro: '1MA',
    capitulo: 4,
    inicio: 52,
    fim: 59,
    titulo: 'A dedicação do altar',
    texto:
        'Depois de purificar o Templo, Judas e os seus irmãos erguem um novo altar, oferecem sacrifícios e celebram a dedicação durante oito dias, com cânticos, harpas e alegria de todo o povo. A festa nasce da memória de que Deus libertou Israel da vergonha e restaurou o culto profanado. Não basta vencer o inimigo exterior; é preciso reconstruir o lugar da oração e renovar a aliança no coração da comunidade. A liturgia bem celebrada cura a memória, reúne o povo e proclama que a santidade de Deus é mais forte do que a profanação.',
  ),
  ComentarioVersiculo(
    livro: '1MA',
    capitulo: 6,
    inicio: 43,
    fim: 46,
    titulo: 'Eleazar entrega a vida pelo povo',
    texto:
        'Eleazar vê um elefante ricamente adornado, pensa que nele vai o rei e lança-se no meio da batalha para o atingir, sabendo que morrerá esmagado pelo animal. O texto apresenta o seu gesto como entrega para salvar o povo e alcançar um nome honrado entre os seus. Mesmo quando um plano não produz o resultado esperado, o sacrifício por amor aos irmãos conserva valor diante de Deus e da comunidade. A coragem cristã não busca a morte por vaidade, mas aceita perder a própria vida quando isso serve ao bem e à fidelidade.',
  ),
  ComentarioVersiculo(
    livro: '1MA',
    capitulo: 9,
    inicio: 10,
    fim: 22,
    titulo: 'A morte de Judas Macabeu',
    texto:
        'Cercado por forças superiores, Judas recusa fugir e prefere morrer lutando a manchar a sua honra e abandonar os seus homens. Cai em batalha, é recolhido pelos irmãos e sepultado com grande luto em Modin, enquanto Israel chora o libertador. A sua morte mostra que nem os heróis da fé estão livres da fragilidade humana e que a obra de Deus continua para além de uma só pessoa. A memória agradecida dos que se sacrificaram deve gerar responsabilidade nos vivos, para que a liberdade conquistada não seja desperdiçada por medo ou divisão.',
  ),
  ComentarioVersiculo(
    livro: '1MA',
    capitulo: 14,
    inicio: 4,
    fim: 15,
    titulo: 'A paz nos dias de Simão',
    texto:
        'Sob Simão, a terra goza de paz, os campos são cultivados, os anciãos sentam-se nas praças e os jovens vestem-se com esplendor, sinais de uma vida comum finalmente restaurada. Simão fortalece cidades, protege o Templo, socorre os humildes e busca a Lei, unindo governo justo e cuidado religioso. A passagem recorda que a liberdade não é apenas ausência de inimigos, mas florescimento ordenado de famílias, trabalho, culto e justiça. A autoridade é abençoada quando serve o bem comum, defende os fracos e cria condições para que o povo viva em segurança e gratidão.',
  ),
  ComentarioVersiculo(
    livro: '2MA',
    capitulo: 3,
    inicio: 24,
    fim: 34,
    titulo: 'Heliodoro detido no Templo',
    texto:
        'Heliodoro entra no Templo para confiscar o tesouro guardado para viúvas e órfãos, mas é detido por uma manifestação do poder de Deus e cai como morto. O sumo sacerdote Onias reza por ele, e a sua vida é restituída, para que reconheça a grandeza do Senhor e anuncie o que viu. Deus defende o lugar santo e também os pobres cujos bens ali estavam depositados. A misericórdia para com o agressor arrependido mostra que o juízo divino não procura apenas punir, mas converter o coração e restabelecer a reverência.',
  ),
  ComentarioVersiculo(
    livro: '2MA',
    capitulo: 6,
    inicio: 18,
    fim: 31,
    titulo: 'Eleazar, modelo de fidelidade',
    texto:
        'Eleazar, já idoso e respeitado, recusa comer carne proibida e também recusa fingir que a come, para não escandalizar os jovens nem manchar uma vida inteira de fidelidade. Prefere morrer com honra a sobreviver com hipocrisia, deixando um exemplo de virtude para as gerações seguintes. O seu martírio ensina que a coerência vale mais do que a própria vida e que os mais velhos têm responsabilidade pelo testemunho que transmitem. A Igreja venera esta firmeza serena, que não procura a morte, mas não aceita negar a Lei de Deus.',
  ),
  ComentarioVersiculo(
    livro: '2MA',
    capitulo: 7,
    inicio: 9,
    fim: 14,
    titulo: 'O Rei do mundo nos ressuscitará',
    texto:
        'Os filhos da mãe mártir confessam que o Rei do mundo os ressuscitará para a vida eterna, porque morrem por causa das leis de Deus. A esperança da ressurreição corporal sustenta a coragem diante da tortura e afirma que o corpo entregue por fidelidade não será esquecido pelo Criador. Eles não veem a morte como fim, mas como passagem para a recompensa prometida aos justos. A fé católica reconhece aqui um anúncio luminoso da ressurreição final, plenamente revelada em Cristo, que venceu a morte e dará vida aos que nele permanecem.',
  ),
  ComentarioVersiculo(
    livro: '2MA',
    capitulo: 7,
    inicio: 20,
    fim: 23,
    titulo: 'A mãe que exorta os filhos',
    texto:
        'A mãe dos sete filhos assiste ao martírio sem se deixar vencer pelo desespero e exorta cada um a permanecer fiel, lembrando que Deus, criador do céu e da terra, devolverá a vida e o espírito a quem os entrega por amor às suas leis. A sua força nasce da esperança na ressurreição e da certeza de que os filhos pertencem primeiro a Deus. Ela não ama menos por os encorajar; ama com verdade, preferindo a vida eterna deles a uma sobrevivência comprada pela apostasia. É um testemunho materno de fé, coragem e confiança.',
  ),
  ComentarioVersiculo(
    livro: '2MA',
    capitulo: 9,
    inicio: 11,
    fim: 18,
    titulo: 'Antíoco reconhece a própria soberba',
    texto:
        'Ferido por uma doença dolorosa e humilhante, Antíoco começa a reconhecer que um mortal não deve igualar-se a Deus nem perseguir o seu povo com arrogância. Promete libertar Jerusalém, tratar os judeus como cidadãos e até fazer-se judeu, mas a sua conversão nasce tarde, sob o peso do sofrimento e sem reparar todo o mal causado. A passagem adverte contra adiar o arrependimento até que a dor obrigue a olhar para a verdade. Deus pode tocar até os soberbos, mas a conversão sincera pede humildade, reparação e mudança real de vida.',
  ),
  ComentarioVersiculo(
    livro: '2MA',
    capitulo: 12,
    inicio: 38,
    fim: 45,
    titulo: 'Oração pelos soldados mortos',
    texto:
        'Ao recolher os corpos dos soldados caídos, Judas descobre objetos idolátricos escondidos e reconhece que esse pecado contribuiu para a morte deles. Em vez de os abandonar ao juízo, recolhe uma oferta, envia-a a Jerusalém para um sacrifício expiatório e reza para que o pecado seja perdoado. O texto louva este gesto porque Judas pensava na ressurreição: se não esperasse que os mortos ressuscitassem, seria inútil rezar por eles. A Igreja encontra aqui um fundamento bíblico da oração pelos defuntos e da esperança na misericórdia de Deus para além da morte.',
  ),
  ComentarioVersiculo(
    livro: '2MA',
    capitulo: 15,
    inicio: 11,
    fim: 16,
    titulo: 'Jeremias reza pelo povo',
    texto:
        'Antes da batalha contra Nicanor, Judas conta um sonho em que Onias e o profeta Jeremias, já falecidos, rezam pelo povo judeu, e Jeremias entrega a Judas uma espada de ouro como dom de Deus. A visão anima os soldados, porque mostra que os justos que partiram continuam unidos ao povo na intercessão. A fé católica reconhece aqui a comunhão dos santos: os que vivem junto de Deus não estão separados da Igreja na terra, mas intercedem por ela em Cristo. A confiança na oração dos santos fortalece a coragem e a esperança.',
  ),
  ComentarioVersiculo(
    livro: 'JOB',
    capitulo: 1,
    inicio: 20,
    fim: 22,
    titulo: 'Nu saí do ventre de minha mãe',
    texto:
        'Jó rasga o manto e prostra-se em terra, mas não amaldiçoa a Deus. A sua dor é verdadeira, sem fingimento, e mesmo assim reconhece que tudo recebeu como dom e que nada possui de modo absoluto. '
        'A passagem não ensina resignação fria diante da perda, nem diz que o sofrimento seja bom em si. Ensina a adorar no meio do luto, sem transformar os bens, a família ou a própria vida em ídolos intocáveis.',
  ),
  ComentarioVersiculo(
    livro: 'JOB',
    capitulo: 2,
    inicio: 9,
    fim: 10,
    titulo: 'Receber o bem e também o mal',
    texto:
        'Ferido no corpo e sentado entre cinzas, Jó recusa a saída do desespero: amaldiçoar a Deus e morrer. A sua resposta não explica a origem do mal nem resolve o mistério da providência, mas guarda a fidelidade quando já não há vantagem visível em ser justo. '
        'Para a fé católica, Deus não é autor do mal moral; permite provações dentro de um desígnio que ultrapassa a nossa medida, sem abandonar quem sofre.',
  ),
  ComentarioVersiculo(
    livro: 'JOB',
    capitulo: 14,
    inicio: 1,
    fim: 6,
    titulo: 'A brevidade da vida humana',
    texto:
        'Jó descreve a existência como flor que se abre e murcha, sombra que passa sem permanecer. Não é desprezo pela vida, mas lamento de quem sente a fragilidade do corpo e o peso do juízo. '
        'A Escritura acolhe essa queixa honesta e não obriga o sofredor a sorrir. Ao mesmo tempo, a brevidade dos dias convida a não adiar a conversão nem a desperdiçar o tempo presente, dom breve e precioso.',
  ),
  ComentarioVersiculo(
    livro: 'JOB',
    capitulo: 19,
    inicio: 25,
    fim: 27,
    titulo: 'Meu Redentor vive',
    texto:
        'No auge da humilhação, Jó confessa que o seu Redentor vive e que, mesmo consumida a pele, verá a Deus com os próprios olhos. A esperança já não depende da reputação, da saúde ou da compreensão dos amigos, mas de um Defensor vivo que fará justiça. '
        'A tradição cristã lê estas palavras em direção à ressurreição: em Cristo, Deus não apenas consola o justo sofredor, mas vence a morte e restaura a pessoa inteira.',
  ),
  ComentarioVersiculo(
    livro: 'JOB',
    capitulo: 28,
    inicio: 20,
    fim: 28,
    titulo: 'Onde se encontra a sabedoria',
    texto:
        'O poema percorre minas, mares e tesouros para concluir que a sabedoria não se compra nem se extrai como metal precioso. Só Deus conhece o seu caminho, porque vê os confins da terra e ordenou todas as coisas. '
        'Ao homem cabe o temor do Senhor e o afastamento do mal. Sabedoria, portanto, não é acumular explicações sobre o sofrimento, mas viver retamente diante de Deus, mesmo quando o porquê permanece oculto.',
  ),
  ComentarioVersiculo(
    livro: 'JOB',
    capitulo: 38,
    inicio: 1,
    fim: 7,
    titulo: 'Deus fala do meio da tempestade',
    texto:
        'Deus responde a Jó, mas não com a explicação que ele e os amigos esperavam. Pergunta onde Jó estava quando a terra foi fundada e quem lançou as suas medidas, enquanto os astros e os filhos de Deus cantavam. '
        'A resposta desloca o olhar: o mundo é maior, mais antigo e mais bem ordenado do que a dor de um homem consegue abarcar. Não humilha o sofredor; recoloca-o diante do Criador, cuja sabedoria sustenta tudo.',
  ),
  ComentarioVersiculo(
    livro: 'JOB',
    capitulo: 40,
    inicio: 3,
    fim: 5,
    titulo: 'Ponho a mão sobre a boca',
    texto:
        'Diante da grandeza de Deus, Jó reconhece a própria pequenez e decide calar. Não se trata de medo servil nem de renunciar à verdade da sua inocência, que o livro inteiro defendeu contra as acusações dos amigos. '
        'É o silêncio de quem percebeu que falou além do que conhecia. Há momentos em que a oração madura deixa de exigir respostas e aprende a escutar, confiando que Deus é justo mesmo sem prestar contas.',
  ),
  ComentarioVersiculo(
    livro: 'JOB',
    capitulo: 42,
    inicio: 1,
    fim: 6,
    titulo: 'Agora os meus olhos te veem',
    texto:
        'Jó confessa que antes conhecia Deus de ouvir falar, mas agora os seus olhos o veem, e por isso se arrepende no pó e na cinza. O encontro não apaga as perguntas nem devolve de imediato o que foi perdido; transforma a relação. '
        'A fé deixa de ser apenas doutrina sobre Deus e torna-se presença conhecida no sofrimento. Quem atravessa a prova sem perder a verdade pode sair dela mais humilde e mais próximo do Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'JOB',
    capitulo: 42,
    inicio: 10,
    fim: 13,
    titulo: 'A restauração de Jó',
    texto:
        'Depois de interceder pelos amigos que o acusaram, Jó recebe de novo bens, família e honra. A restauração não é um pagamento mecânico pela paciência, como se Deus devesse prosperidade a quem sofre bem. '
        'É sinal de que a última palavra não pertence à ruína e de que a misericórdia pode reabrir o futuro. Os filhos que nascem não substituem os que morreram, mas mostram que a vida, ferida, continua a ser dom de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 1,
    inicio: 1,
    fim: 6,
    titulo: 'Árvore junto às águas',
    texto:
        'O salmista abre o saltério com dois caminhos: o de quem '
        'medita a palavra de Deus dia e noite, como árvore '
        'plantada junto às águas, e o de quem se deixa levar pelo '
        'conselho do mal, como palha ao vento. A felicidade não é '
        'sorte, mas raiz: quem se alimenta da Lei do Senhor '
        'frutifica no tempo certo e permanece.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 2,
    inicio: 1,
    fim: 12,
    titulo: 'O Filho e as nações',
    texto:
        'As nações se agitam contra Deus e contra o seu ungido, '
        'mas o Senhor, que reina nos céus, não se perturba e '
        'oferece refúgio a quem se volta para o Filho. A Igreja '
        'lê este salmo à luz de Cristo Rei, rejeitado pelos '
        'poderosos e exaltado pelo Pai. Nele aprendemos que '
        'nenhum poder humano é definitivo e que a confiança vence '
        'o medo.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 4,
    inicio: 1,
    fim: 8,
    titulo: 'Em paz me deito e durmo',
    texto:
        'Este salmo da noite começa com um clamor e termina em repouso: o salmista, cercado de adversários que amam a vaidade e buscam a mentira, pede que Deus ouça a sua oração e faça brilhar sobre ele a luz do seu rosto. A alegria que Deus põe no coração é maior do que a abundância do trigo e do vinho. Por isso, em paz me deito e logo adormeço, porque só o Senhor o faz habitar em segurança. É a oração de quem entrega a noite a Deus.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 8,
    inicio: 1,
    fim: 9,
    titulo: 'Majestade e pequenez',
    texto:
        'Diante da lua e das estrelas, o salmista se espanta: '
        'quem é o homem para que Deus dele se lembre? E, no '
        'entanto, o Senhor o coroou de glória e lhe confiou a '
        'criação. O louvor começa na admiração e gera '
        'responsabilidade: cuidar da terra e reconhecer, em cada '
        'pessoa, uma dignidade recebida, não conquistada. Até a '
        'boca das crianças anuncia a majestade divina.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 13,
    inicio: 1,
    fim: 6,
    titulo: 'Até quando, Senhor?',
    texto:
        'Até quando, Senhor? é oração de quem sofre e sente Deus '
        'distante, sem deixar de chamá-lo pelo nome. O salmista '
        'expõe a dor, pede luz para os olhos e, antes de ver a '
        'resposta, decide confiar e cantar. A Igreja reza assim '
        'nas noites longas: o lamento sincero não é falta de fé, '
        'mas fé que se recusa a calar diante de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 15,
    inicio: 1,
    fim: 5,
    titulo: 'Quem habitará na tua tenda?',
    texto:
        'Senhor, quem habitará na tua tenda e quem morará no teu santo monte? A resposta desenha um retrato moral completo: quem anda em integridade, pratica a justiça, fala a verdade no coração, não difama com a língua, não faz mal ao próximo, despreza o ímpio e honra os que temem ao Senhor. Nem o juramento que custa nem o dinheiro emprestado sem usura ficam de fora. Quem assim procede jamais será abalado. A intimidade com Deus passa pela justiça concreta com o irmão.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 16,
    inicio: 8,
    fim: 11,
    titulo: 'O caminho da vida',
    texto:
        'Com o Senhor sempre diante dos olhos, o salmista não se '
        'abala: o coração se alegra e o corpo repousa seguro, '
        'porque Deus não abandona os seus à corrupção. Os '
        'apóstolos leram estas palavras à luz da ressurreição de '
        'Cristo. Para nós, são promessa de vida plena: na '
        'presença de Deus há alegria inteira, e o caminho da vida '
        'passa pela confiança de cada dia.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 19,
    inicio: 1,
    fim: 14,
    titulo: 'Os céus e a Palavra',
    texto:
        'Os céus proclamam a glória de Deus sem palavras, e a sua '
        'Lei restaura a alma com palavras mais doces que o mel. '
        'Criação e Escritura se completam: uma desperta o louvor, '
        'outra ilumina os olhos e corrige o coração. O salmo '
        'termina pedindo que pensamentos e palavras sejam '
        'agradáveis ao Senhor. Contemplar o mundo e escutar a '
        'Palavra formam um só caminho de oração.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 22,
    inicio: 1,
    fim: 31,
    titulo: 'Do abandono ao louvor',
    texto:
        'Jesus rezou o início deste salmo na cruz, unindo-se à '
        'dor de quem se sente abandonado. O salmista descreve o '
        'sofrimento do justo cercado e humilhado, mas a oração '
        'não termina no grito: ela se abre ao louvor na '
        'assembleia e à confiança de que Deus escuta o pobre. Com '
        'Cristo sofredor e vitorioso, a Igreja aprende a '
        'atravessar a noite sem perder a esperança.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 23,
    inicio: 1,
    fim: 6,
    titulo: 'O Senhor é meu pastor',
    texto:
        'O Senhor é pastor que conduz a águas tranquilas, '
        'restaura a alma e caminha conosco pelo vale escuro, sem '
        'nos deixar sozinhos. Sua vara e seu cajado consolam; sua '
        'mesa é posta mesmo diante dos adversários. A Igreja '
        'reconhece aqui Cristo, o Bom Pastor, e o banquete que '
        'ele prepara. Bondade e misericórdia nos acompanham, até '
        'habitarmos a casa do Senhor para sempre.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 24,
    inicio: 1,
    fim: 10,
    titulo: 'O Rei da glória',
    texto:
        'Do Senhor é a terra e tudo o que nela existe; por isso, '
        'subir ao seu monte pede mãos limpas e coração puro. As '
        'portas antigas são convidadas a se abrir para o Rei da '
        'glória, forte e vitorioso. A Igreja reza este salmo como '
        'entrada na presença de Deus: não se aproxima dele por '
        'direito próprio, mas acolhendo o Rei que vem ao nosso '
        'encontro.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 25,
    inicio: 1,
    fim: 7,
    titulo: 'Mostra-me os teus caminhos',
    texto:
        'A ti, Senhor, elevo a minha alma: o salmista pede para não ser envergonhado, que os inimigos não triunfem sobre ele e que Deus lhe mostre os seus caminhos e lhe ensine as suas veredas. Guia-me na tua verdade e ensina-me, porque tu és o Deus da minha salvação e em ti espero todo o dia. Ao mesmo tempo suplica: lembra-te das tuas misericórdias e não te lembres dos pecados da minha mocidade. Discernimento e perdão caminham juntos na vida de quem procura a vontade de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 27,
    inicio: 1,
    fim: 14,
    titulo: 'Luz e salvação',
    texto:
        'O Senhor é luz, salvação e fortaleza: diante dele, o '
        'medo perde a última palavra. O salmista deseja uma só '
        'coisa, habitar na casa do Senhor e contemplar a sua '
        'beleza, e termina esperando com coragem. A confiança não '
        'nega os adversários nem as falsas acusações; ela se '
        'apoia em Deus, que acolhe quem pai e mãe abandonaram, e '
        'ensina o coração a esperar.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 31,
    inicio: 1,
    fim: 8,
    titulo: 'Nas tuas mãos',
    texto:
        'Em meio a armadilhas e angústia, o salmista se refugia '
        'em Deus, rocha e fortaleza, e entrega nas mãos dele o '
        'próprio espírito. Jesus fez suas estas palavras ao '
        'morrer, transformando-as em entrega filial ao Pai. Rezar '
        'este salmo é aprender a confiar quando não controlamos '
        'nada: os nossos dias estão nas mãos de Deus, e o seu '
        'amor leal não nos envergonha.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 32,
    inicio: 1,
    fim: 5,
    titulo: 'Bem-aventurado o perdoado',
    texto:
        'Bem-aventurado aquele cuja transgressão é perdoada e cujo pecado é coberto: este salmo celebra a alegria de quem foi reconciliado com Deus. Enquanto o salmista se calava, os ossos envelheciam e a mão de Deus pesava sobre ele dia e noite; mas, ao confessar o pecado sem encobrir a iniquidade, recebeu o perdão. A confissão sincera, que a Igreja vive no sacramento da Penitência, não humilha o homem: liberta-o do peso de esconder-se e devolve-lhe a bem-aventurança dos de coração reto.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 33,
    inicio: 1,
    fim: 11,
    titulo: 'A palavra que cria',
    texto:
        'O louvor convém aos retos, porque a palavra do Senhor é '
        'verdadeira e tudo o que ele faz é fiel. Por sua palavra '
        'foram feitos os céus; ele reúne as águas e frustra os '
        'planos que se opõem à vida. Feliz o povo cujo Deus é o '
        'Senhor. A Igreja canta este salmo com instrumentos e '
        'coração novo, reconhecendo que a criação inteira nasce '
        'de um amor que não engana.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 34,
    inicio: 1,
    fim: 10,
    titulo: 'Provai e vede',
    texto:
        'Bendizer o Senhor em todo o tempo é a decisão de quem '
        'foi ouvido no clamor e liberto dos medos. O pobre clamou '
        'e Deus escutou; por isso o salmista convida: provai e '
        'vede como o Senhor é bom. A Igreja canta estas palavras '
        'também junto à mesa eucarística, onde Cristo se dá como '
        'alimento. Quem nele se refugia descobre, na experiência, '
        'uma bondade que nenhum discurso substitui.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 40,
    inicio: 1,
    fim: 10,
    titulo: 'Eis que venho',
    texto:
        'Quem espera com paciência é tirado do poço e posto sobre '
        'a rocha, com um cântico novo nos lábios. Deus não se '
        'agrada de sacrifícios vazios, mas de ouvidos abertos e '
        'de um coração que diz: eis que venho fazer a tua '
        'vontade. A Igreja escuta aqui a obediência de Cristo e '
        'aprende que a verdadeira oferta é a vida entregue, '
        'anunciando a justiça sem esconder a misericórdia.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 42,
    inicio: 1,
    fim: 11,
    titulo: 'Sede de Deus',
    texto:
        'Como a corça procura as correntes de água, a alma do '
        'salmista tem sede de Deus, enquanto lágrimas e perguntas '
        'o cercam: onde está o teu Deus? Ele recorda as festas na '
        'casa do Senhor e fala ao próprio coração abatido, '
        'mandando-o esperar. A saudade de Deus não é vazio sem '
        'sentido; é desejo que aponta para a fonte e sustenta a '
        'esperança na noite.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 46,
    inicio: 1,
    fim: 11,
    titulo: 'Deus é nosso refúgio',
    texto:
        'Deus é refúgio e fortaleza, socorro presente na '
        'angústia, mesmo se a terra tremer e os montes caírem no '
        'mar. Um rio alegra a cidade de Deus, e o Senhor dos '
        'Exércitos está conosco. No meio das guerras e dos '
        'ruídos, ele ordena: aquietai-vos e sabei que eu sou '
        'Deus. A paz cristã não é fuga do mundo, mas confiança em '
        'quem reina acima do caos.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 50,
    inicio: 8,
    fim: 15,
    titulo: 'Sacrifício de louvor',
    texto:
        'Deus declara que não repreende o povo pelos sacrifícios, mas recorda que tudo lhe pertence: os animais dos bosques, o gado dos montes, as aves dos céus. Se tivesse fome, não o diria, porque o mundo é seu. O que ele pede é outro culto: oferece a Deus sacrifício de louvor, cumpre os votos ao Altíssimo e invoca-me no dia da angústia, e eu te livrarei e tu me glorificarás. O verdadeiro culto nasce de um coração agradecido e confiante, não de uma troca interessada.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 51,
    inicio: 1,
    fim: 17,
    titulo: 'Um coração puro',
    texto:
        'Este é o grande salmo da misericórdia: o pecador não se '
        'desculpa, reconhece a falta e pede a Deus um coração '
        'puro e um espírito novo. Não bastam sacrifícios '
        'exteriores; o Senhor acolhe o coração contrito e '
        'humilhado e devolve a alegria da salvação. A Igreja o '
        'reza na penitência e na Quaresma, certa de que só Deus '
        'pode criar de novo quem se deixou destruir pelo pecado.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 62,
    inicio: 1,
    fim: 8,
    titulo: 'Só em Deus o repouso',
    texto:
        'Só em Deus a alma repousa em silêncio, porque dele vem a '
        'salvação; ele é rocha, fortaleza e refúgio que não '
        'vacila. O salmista adverte contra confiar na violência, '
        'na mentira ou nas riquezas que crescem. Despejar o '
        'coração diante de Deus, em todo o tempo, é o caminho da '
        'serenidade: o poder pertence a Deus, e o seu amor leal '
        'sustenta quem nele espera.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 63,
    inicio: 1,
    fim: 8,
    titulo: 'Sede na madrugada',
    texto:
        'De madrugada, em terra árida, o salmista busca a Deus '
        'com sede e fome, porque o seu amor vale mais que a vida. '
        'No santuário contemplou a glória do Senhor e, mesmo '
        'longe, recorda-o no leito e medita nas vigílias da '
        'noite. A alma se apega a Deus e a sua mão direita a '
        'sustenta. Quem reza assim descobre louvor antes mesmo de '
        'o dia clarear.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 65,
    inicio: 9,
    fim: 13,
    titulo: 'A terra que Deus visita',
    texto:
        'Tu visitas a terra e a regas, enriquecendo-a grandemente: o salmo celebra a providência de Deus na criação, que prepara o trigo, rega os sulcos, amolece a terra com chuvas e abençoa os seus frutos. Deus coroa o ano com a sua bondade, os pastos do deserto reverdecem, as colinas se cingem de alegria e os vales se cobrem de trigo, a ponto de tudo gritar e cantar de júbilo. A colheita é lida como visita de Deus, e a gratidão transforma o trabalho em louvor.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 73,
    inicio: 23,
    fim: 28,
    titulo: 'Deus é a minha porção',
    texto:
        'Depois de quase tropeçar ao ver a prosperidade dos ímpios, o salmista chega à confissão final: contudo, estou sempre contigo, tu me seguras pela mão direita e me guias com o teu conselho. Quem tenho eu no céu senão a ti? E na terra nada desejo além de ti. Ainda que a carne e o coração desfaleçam, Deus é a força do meu coração e a minha porção para sempre. A fé madura descobre que Deus não é meio para outros bens: ele é o bem.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 84,
    inicio: 1,
    fim: 12,
    titulo: 'As moradas do Senhor',
    texto:
        'Como são amáveis as moradas do Senhor: o salmista inveja '
        'até o pardal que faz ninho junto aos altares e declara '
        'que um dia nos átrios de Deus vale mais que mil. Felizes '
        'os peregrinos que, atravessando o vale árido, o '
        'transformam em fonte e vão de força em força. A Igreja '
        'reconhece aqui o desejo da casa de Deus e do encontro '
        'com ele na liturgia.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 85,
    inicio: 8,
    fim: 13,
    titulo: 'Misericórdia e verdade se encontram',
    texto:
        'Escutarei o que Deus, o Senhor, disser, porque ele fala de paz ao seu povo e aos seus santos: este salmo anuncia uma salvação próxima de quem o teme, para que a glória habite na terra. Então a misericórdia e a verdade se encontrarão, a justiça e a paz se beijarão; a verdade brotará da terra e a justiça olhará do céu. A Igreja contempla aqui o mistério de Cristo, em quem misericórdia e justiça não se anulam, mas se abraçam para reconciliar o homem com Deus.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 90,
    inicio: 1,
    fim: 17,
    titulo: 'Contar os nossos dias',
    texto:
        'Senhor, tu foste a nossa morada de geração em geração: '
        'diante da eternidade de Deus, a vida humana passa como a '
        'erva que floresce de manhã e murcha à tarde. Por isso o '
        'salmista pede: ensina-nos a contar os nossos dias, para '
        'alcançarmos um coração sábio. Reconhecer a brevidade não '
        'gera desespero, mas gratidão; e o favor de Deus confirma '
        'a obra das nossas mãos.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 91,
    inicio: 1,
    fim: 16,
    titulo: 'À sombra do Altíssimo',
    texto:
        'Quem habita à sombra do Altíssimo encontra refúgio, '
        'escudo e a companhia dos anjos que guardam os seus '
        'caminhos. Este salmo não é amuleto nem promessa de vida '
        'sem dor; é confiança de quem fez do Senhor a sua morada. '
        'Deus promete estar com o justo na angústia, livrá-lo e '
        'mostrar-lhe a salvação. Rezar com fé é descansar nessa '
        'presença, sem tentar a Deus.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 95,
    inicio: 1,
    fim: 11,
    titulo: 'Hoje, escutai a sua voz',
    texto:
        'Vinde, cantemos ao Senhor, rocha da nossa salvação, e '
        'prostremo-nos diante dele, nosso Criador e Pastor. Este '
        'salmo abre a oração da Igreja como convite diário ao '
        'louvor, mas traz também uma advertência: hoje, se '
        'ouvirdes a sua voz, não endureçais o coração. Adorar e '
        'escutar andam juntos; quem louva de verdade deixa a '
        'Palavra corrigir a vida e conduzir ao descanso de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 100,
    inicio: 1,
    fim: 5,
    titulo: 'Servir com alegria',
    texto:
        'Aclamai o Senhor com júbilo, servi-o com alegria e '
        'entrai por suas portas com ações de graças. Somos o seu '
        'povo e ovelhas do seu pasto, feitos por ele e não por '
        'nós mesmos. O motivo do louvor é simples e imenso: o '
        'Senhor é bom, o seu amor dura para sempre e a sua '
        'fidelidade atravessa as gerações. Gratidão assim '
        'transforma o serviço em festa.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 103,
    inicio: 1,
    fim: 14,
    titulo: 'Não esqueças os benefícios',
    texto:
        'Bendiz, ó minha alma, ao Senhor, e não esqueças nenhum '
        'dos seus benefícios: ele perdoa, cura, resgata e coroa '
        'de amor e misericórdia. Como um pai se compadece dos '
        'filhos, assim Deus se compadece de quem o teme, pois '
        'conhece a nossa fragilidade e lembra que somos pó. O seu '
        'amor, porém, é de eternidade a eternidade. Recordar os '
        'dons recebidos cura a ingratidão e renova o louvor.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 104,
    inicio: 24,
    fim: 30,
    titulo: 'Envias o teu Espírito',
    texto:
        'Quão numerosas são as tuas obras, Senhor: fizeste todas com sabedoria e a terra está cheia das tuas criaturas, do mar imenso aos navios e ao Leviatã que nele brinca. Todos esperam de ti o alimento a seu tempo; quando lhes dás, eles recolhem, e quando abres a mão, saciam-se de bens. Se escondes o rosto, perturbam-se; se lhes tiras o fôlego, morrem e voltam ao pó. Envias o teu Espírito e são criados, e renovas a face da terra. A criação vive suspensa do dom contínuo de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 110,
    inicio: 1,
    fim: 7,
    titulo: 'Sacerdote para sempre',
    texto:
        'O Senhor diz ao meu Senhor: senta-te à minha direita. A '
        'Igreja lê este salmo em Cristo ressuscitado, exaltado '
        'junto ao Pai e sacerdote para sempre segundo a ordem de '
        'Melquisedeque. Nele se unem realeza e sacerdócio: ele '
        'reina servindo e intercede por nós, oferecendo-se como '
        'dom. Rezar este salmo é contemplar Cristo glorioso e '
        'confiar que nenhum inimigo, nem a morte, tem a palavra '
        'final.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 116,
    inicio: 12,
    fim: 19,
    titulo: 'O cálice da salvação',
    texto:
        'Que darei ao Senhor por todos os benefícios que me fez? '
        'O salmista, liberto da morte e das lágrimas, responde '
        'tomando o cálice da salvação e invocando o nome do '
        'Senhor diante de todo o povo. A gratidão cristã não paga '
        'a Deus, porque tudo é graça; ela se torna oferta de '
        'louvor e vida entregue. Preciosa aos olhos do Senhor é a '
        'morte dos seus fiéis.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 117,
    inicio: 1,
    fim: 2,
    titulo: 'Louvor de todos os povos',
    texto:
        'O salmo mais curto é um convite universal: louvai o '
        'Senhor, todas as nações, porque grande é o seu amor para '
        'conosco e a sua fidelidade dura para sempre. Israel não '
        'guarda Deus para si; anuncia-o a todos os povos. A '
        'Igreja missionária encontra aqui o seu canto: a '
        'misericórdia recebida se torna louvor partilhado, até '
        'que toda a terra reconheça o Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 118,
    inicio: 22,
    fim: 29,
    titulo: 'A pedra angular',
    texto:
        'A pedra rejeitada pelos construtores tornou-se a pedra '
        'angular: a Igreja reconhece nestas palavras Cristo '
        'crucificado e ressuscitado, rejeitado pelos homens e '
        'exaltado por Deus. Este é o dia que o Senhor fez, dia de '
        'alegria e de hosana ao que vem em seu nome. Rezar este '
        'salmo, sobretudo no domingo de Páscoa, é agradecer '
        'porque o amor de Deus dura para sempre.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 121,
    inicio: 1,
    fim: 8,
    titulo: 'O guarda não dorme',
    texto:
        'Levanto os olhos para os montes: de onde virá o meu '
        'socorro? O socorro vem do Senhor, que fez o céu e a '
        'terra e não dorme nem cochila enquanto guarda o seu '
        'povo. Ele é sombra à nossa direita, de dia e de noite, e '
        'guarda a nossa saída e a nossa entrada. Para o peregrino '
        'cansado, este salmo é companhia segura em cada caminho.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 122,
    inicio: 1,
    fim: 9,
    titulo: 'Alegrei-me ao ir à casa do Senhor',
    texto:
        'Alegrei-me quando me disseram: vamos à casa do Senhor. Este cântico de peregrinação celebra a chegada a Jerusalém, cidade bem edificada e compacta, para onde sobem as tribos do povo de Deus para louvar o seu nome. Diante da cidade, o peregrino pede a paz dentro dos seus muros e prosperidade nos seus palácios, por amor dos irmãos e dos amigos e por amor da casa do Senhor. A alegria de subir ao templo e o desejo de paz para a cidade pertencem à mesma oração.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 126,
    inicio: 1,
    fim: 6,
    titulo: 'Semear em lágrimas',
    texto:
        'Quando o Senhor restaurou a sorte do seu povo, parecia '
        'um sonho: a boca se encheu de riso e a língua de cantos. '
        'Mas a alegria da colheita passa pela semeadura em '
        'lágrimas de quem sai levando a semente. Deus fez grandes '
        'coisas, e continua fazendo. Este salmo ensina a esperar '
        'sem desistir de semear o bem, certos de que a dor de '
        'hoje não é a última palavra.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 127,
    inicio: 1,
    fim: 5,
    titulo: 'A casa que Deus edifica',
    texto:
        'Se o Senhor não edifica a casa, em vão trabalham os '
        'construtores; se ele não guarda a cidade, em vão vigia a '
        'sentinela. O salmo não despreza o trabalho, mas cura a '
        'ansiedade de quem se levanta cedo e dorme tarde como se '
        'tudo dependesse só dele. Filhos, família e futuro são '
        'dom de Deus: recebê-los com gratidão é o alicerce de uma '
        'casa feliz.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 128,
    inicio: 1,
    fim: 6,
    titulo: 'A mesa da família',
    texto:
        'Bem-aventurado todo aquele que teme ao Senhor e anda nos seus caminhos: comerá do trabalho das suas mãos, será feliz e tudo lhe irá bem. A esposa será como videira frutífera no interior da casa e os filhos como plantas de oliveira ao redor da mesa. Assim será abençoado o homem que teme ao Senhor, que de Sião o abençoará para ver o bem de Jerusalém e os filhos dos seus filhos. O salmo santifica a vida familiar comum: trabalho, mesa, filhos e paz como bênção de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 130,
    inicio: 1,
    fim: 8,
    titulo: 'Das profundezas',
    texto:
        'Das profundezas clamo a ti, Senhor: este salmo '
        'penitencial nasce do fundo da culpa e da dor, mas se '
        'apoia numa certeza, em Deus há perdão. Por isso a alma '
        'espera mais que os vigias pela aurora, certa de que a '
        'manhã chegará. A Igreja o reza pelos vivos e pelos '
        'defuntos, confiando que o Senhor redime o seu povo de '
        'todas as faltas.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 131,
    inicio: 1,
    fim: 3,
    titulo: 'Coração de criança',
    texto:
        'O coração do salmista não se exalta nem busca grandezas '
        'que o ultrapassam; a sua alma repousa tranquila, como '
        'criança saciada nos braços da mãe. É a humildade de quem '
        'conhece os próprios limites e confia sem exigir '
        'explicações de Deus. Este pequeno salmo ensina uma '
        'espiritualidade de infância espiritual: esperar no '
        'Senhor, desde agora e para sempre, com o coração simples '
        'e pacificado.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 133,
    inicio: 1,
    fim: 3,
    titulo: 'Irmãos em união',
    texto:
        'Como é bom e agradável os irmãos viverem unidos: a união '
        'é como óleo perfumado que desce pela barba de Aarão e '
        'como o orvalho que fecunda os montes. Onde há comunhão '
        'verdadeira, ali o Senhor concede a bênção e a vida para '
        'sempre. A Igreja reza este salmo pelas comunidades e '
        'famílias, lembrando que a caridade fraterna é sinal '
        'visível da presença de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 136,
    inicio: 1,
    fim: 26,
    titulo: 'Seu amor dura para sempre',
    texto:
        'A cada verso, a assembleia responde: porque o seu amor '
        'dura para sempre. O salmo percorre a criação, a '
        'libertação do Egito, a travessia do mar, o deserto e o '
        'alimento de toda criatura, lendo toda a história como '
        'obra da misericórdia. Rezar assim educa a memória: nada '
        'do que Deus fez foi acaso, e o louvor se torna profissão '
        'de fé repetida com alegria.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 139,
    inicio: 1,
    fim: 18,
    titulo: 'Conhecido e tecido por Deus',
    texto:
        'Senhor, tu me sondas e me conheces: sabes quando me '
        'sento e me levanto, e nenhum caminho meu te é estranho. '
        'Fui tecido no ventre materno de modo admirável, e os '
        'teus olhos já me viam antes de eu nascer. Este salmo '
        'revela um Deus próximo, que conhece sem esmagar e '
        'acompanha sem abandonar. Diante dele, cada vida é '
        'preciosa desde o início e chamada pelo nome.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 145,
    inicio: 8,
    fim: 21,
    titulo: 'O Reino da misericórdia',
    texto:
        'O Senhor é clemente e misericordioso, lento para a ira e '
        'cheio de amor; o seu Reino é eterno e ele ampara quem '
        'cai e levanta quem está abatido. Os olhos de todos '
        'esperam nele, e ele abre a mão para saciar os viventes. '
        'Perto está o Senhor de quem o invoca com verdade. Louvar '
        'este Rei é confiar que a sua grandeza se mostra '
        'sobretudo na bondade.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 146,
    inicio: 1,
    fim: 10,
    titulo: 'Não confiar nos príncipes',
    texto:
        'Não confieis em príncipes nem em homens, que morrem e '
        'cujos planos perecem com eles. Feliz quem tem por '
        'auxílio o Deus de Jacó, criador do céu e da terra, que '
        'faz justiça aos oprimidos, dá pão aos famintos, liberta '
        'os prisioneiros e ampara órfão, viúva e estrangeiro. '
        'Louvar a Deus é também desejar o mundo que ele deseja, '
        'onde os pequenos são levantados.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 147,
    inicio: 1,
    fim: 11,
    titulo: 'Conta as estrelas e sara os corações',
    texto:
        'Louvai ao Senhor, porque é bom cantar salmos ao nosso Deus: ele edifica Jerusalém, reúne os dispersos de Israel, sara os quebrantados de coração e liga-lhes as feridas. Conta o número das estrelas e chama a todas pelos seus nomes; grande é o nosso Senhor e de grande poder, e o seu entendimento é infinito. O mesmo Deus que sustenta o universo levanta os humildes e se agrada dos que o temem e esperam na sua misericórdia, não na força do cavalo nem nas pernas do homem.',
  ),
  ComentarioVersiculo(
    livro: 'PSA',
    capitulo: 150,
    inicio: 1,
    fim: 6,
    titulo: 'Tudo o que respira louve',
    texto:
        'O saltério termina em festa: louvai a Deus no seu '
        'santuário, com trombeta, harpa, tamborim, cordas, '
        'flautas e címbalos sonoros. Nenhum instrumento é demais '
        'quando o coração reconhece as maravilhas do Senhor. Tudo '
        'o que respira louve o Senhor: a oração de Israel, de '
        'Cristo e da Igreja desemboca em louvor universal, '
        'antecipação da alegria sem fim junto de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'PRO',
    capitulo: 1,
    inicio: 7,
    fim: 7,
    titulo: 'O temor do Senhor é o princípio',
    texto:
        'O livro dos Provérbios abre com a sua chave: o temor do Senhor é o princípio do conhecimento. Temor aqui não é pânico diante de um Deus arbitrário, mas reverência filial de quem reconhece o Criador e leva a sério a sua palavra. '
        'Sem essa raiz, a inteligência torna-se esperteza e a experiência vira orgulho. Com ela, até o saber mais simples ordena-se para o bem, porque começa pela verdade sobre Deus e sobre nós.',
  ),
  ComentarioVersiculo(
    livro: 'PRO',
    capitulo: 2,
    inicio: 1,
    fim: 5,
    titulo: 'Procurar a sabedoria como tesouro',
    texto:
        'A sabedoria deve ser procurada como prata e tesouro escondido: acolhendo as palavras, inclinando o ouvido, chamando pela inteligência e buscando com perseverança. Não cai pronta no colo de quem vive distraído. '
        'O texto promete que esse esforço conduz ao temor do Senhor e ao conhecimento de Deus, mostrando que fé e razão não são rivais. Quem deseja discernir bem precisa de atenção, disciplina e desejo sincero de verdade, não apenas de opiniões rápidas.',
  ),
  ComentarioVersiculo(
    livro: 'PRO',
    capitulo: 3,
    inicio: 5,
    fim: 8,
    titulo: 'Confia no Senhor de todo o coração',
    texto:
        'Confiar no Senhor de todo o coração não significa desprezar a inteligência, mas não fazer dela a medida última de todas as coisas. O provérbio pede reconhecimento de Deus em todos os caminhos, inclusive nas decisões comuns, e promete veredas endireitadas, saúde e vigor. '
        'É uma confiança ativa, que foge do mal e teme ao Senhor. A prudência humana continua necessária, mas purificada pela certeza de que a nossa visão é parcial e a de Deus, inteira.',
  ),
  ComentarioVersiculo(
    livro: 'PRO',
    capitulo: 3,
    inicio: 11,
    fim: 12,
    titulo: 'A correção de um pai',
    texto:
        'A disciplina do Senhor é apresentada como correção de um pai que ama o filho em quem se compraz. Nem todo sofrimento é castigo, como o livro de Jó ensina com força, e seria erro acusar cada pessoa provada de algum pecado escondido. '
        'Mas Deus pode usar também a correção para nos afastar de caminhos destrutivos. Recebê-la sem desprezo nem desânimo é confiar que o Pai educa para a vida, não para a humilhação.',
  ),
  ComentarioVersiculo(
    livro: 'PRO',
    capitulo: 4,
    inicio: 23,
    fim: 27,
    titulo: 'Guarda o teu coração',
    texto:
        'Acima de tudo, guarda o coração, porque dele brotam as fontes da vida. O conselho desce ao concreto: afastar a falsidade da boca, olhar direito, ponderar os passos e não se desviar nem para a direita nem para a esquerda. '
        'A vida moral não nasce só de regras exteriores, mas de um centro interior vigiado. Pensamentos, desejos e afetos desordenados acabam por governar palavras e obras; por isso a conversão começa dentro, com atenção diária.',
  ),
  ComentarioVersiculo(
    livro: 'PRO',
    capitulo: 8,
    inicio: 22,
    fim: 31,
    titulo: 'A sabedoria antes da criação',
    texto:
        'A sabedoria fala como presente junto de Deus antes dos montes, dos mares e da terra, alegrando-se na obra criada e nas delícias com os filhos dos homens. '
        'É linguagem poética de personificação, que revela a ordem inteligente com que Deus fez o mundo e o prazer que ele tem na sua criação. A fé cristã reconhece aqui um anúncio velado do Verbo eterno, por quem tudo foi feito e em quem a sabedoria se fez carne.',
  ),
  ComentarioVersiculo(
    livro: 'PRO',
    capitulo: 15,
    inicio: 1,
    fim: 1,
    titulo: 'A resposta branda',
    texto:
        'A resposta branda desvia o furor, mas a palavra dura suscita a ira. Num único versículo, Provérbios ensina uma arte inteira de convivência: nem toda verdade precisa ser dita com aspereza, e nem todo silêncio é covardia. '
        'A mansidão não enfraquece a justiça; impede que a conversa se torne guerra e mantém aberta a porta da reconciliação. Quem governa a língua nas horas de tensão guarda a paz da casa e da comunidade.',
  ),
  ComentarioVersiculo(
    livro: 'PRO',
    capitulo: 16,
    inicio: 3,
    fim: 3,
    titulo: 'Entrega as tuas obras ao Senhor',
    texto:
        'Entregar as obras ao Senhor não é cruzar os braços à espera de que tudo aconteça sozinho. É trabalhar com diligência e, ao mesmo tempo, confiar a Deus o resultado, os planos e até os imprevistos. '
        'O provérbio liberta da ansiedade de controlar tudo e da preguiça de não fazer nada. Quando a intenção é reta e o esforço é honesto, a pessoa pode descansar: os seus pensamentos serão estabelecidos por quem vê mais longe.',
  ),
  ComentarioVersiculo(
    livro: 'PRO',
    capitulo: 31,
    inicio: 10,
    fim: 31,
    titulo: 'A mulher forte e sábia',
    texto:
        'O poema final celebra uma mulher de valor maior que o das pérolas: trabalha, negocia, provê a casa, estende a mão ao pobre e fala com sabedoria e bondade. '
        'A sua força não é exibição, mas fidelidade quotidiana que sustenta a família e merece louvor às portas da cidade. O retrato honra a dignidade e a capacidade da mulher, e recorda que a beleza passa, mas a mulher que teme ao Senhor permanece digna de honra.',
  ),
  ComentarioVersiculo(
    livro: 'ECC',
    capitulo: 1,
    inicio: 2,
    fim: 3,
    titulo: 'Vaidade das vaidades',
    texto:
        'Vaidade das vaidades, tudo é vaidade: o Eclesiastes começa desmascarando a ilusão de que o trabalho, o prazer ou a riqueza debaixo do sol possam, por si sós, dar sentido último à vida. '
        'Vaidade traduz a ideia de sopro e vapor, algo real mas passageiro, que não se deixa agarrar. Não é um grito de niilismo, e sim o início de uma busca honesta: se tudo passa, onde repousa o coração humano?',
  ),
  ComentarioVersiculo(
    livro: 'ECC',
    capitulo: 1,
    inicio: 9,
    fim: 11,
    titulo: 'Nada de novo debaixo do sol',
    texto:
        'O que foi, isso será; não há nada de novo debaixo do sol, e nem a memória guarda os antigos. O pregador observa os ciclos da natureza e da história e sente o peso da repetição: gerações passam, feitos são esquecidos, a novidade envelhece depressa. '
        'A palavra liberta da obsessão de ser lembrado e da corrida por deixar marca a qualquer custo. O valor de uma vida não depende da fama que sobrevive, mas da verdade com que é vivida.',
  ),
  ComentarioVersiculo(
    livro: 'ECC',
    capitulo: 2,
    inicio: 24,
    fim: 26,
    titulo: 'Comer, beber e gozar do trabalho',
    texto:
        'Depois de provar prazeres, obras e riquezas, o pregador conclui que comer, beber e encontrar alegria no trabalho vêm da mão de Deus. Não é convite ao excesso, mas ao reconhecimento do dom nas coisas simples de cada dia. '
        'Quem recebe a vida como presente não precisa espremer dela uma felicidade absoluta. A gratidão ordena o gozo: o bem presente é saboreado sem idolatria, porque sabemos de quem ele procede e para onde caminhamos.',
  ),
  ComentarioVersiculo(
    livro: 'ECC',
    capitulo: 3,
    inicio: 1,
    fim: 8,
    titulo: 'Há tempo para tudo',
    texto:
        'Para tudo há um tempo debaixo do céu: nascer e morrer, plantar e arrancar, chorar e rir, calar e falar, guerra e paz. O poema ensina a aceitar os ritmos da vida sem tentar forçar cada estação a ser igual à outra. '
        'Há lutos que não devem ser apressados e alegrias que não devem ser adiadas. Discernir o tempo certo é parte da sabedoria, porque nem toda ação boa é boa em qualquer momento.',
  ),
  ComentarioVersiculo(
    livro: 'ECC',
    capitulo: 3,
    inicio: 11,
    fim: 14,
    titulo: 'A eternidade posta no coração',
    texto:
        'Deus fez tudo belo no seu tempo e pôs a eternidade no coração do homem, sem que este consiga abarcar a obra divina do princípio ao fim. É por isso que nenhum bem passageiro nos satisfaz por completo: fomos feitos para mais do que o ciclo debaixo do sol. '
        'A resposta não é desprezar o presente, mas alegrar-se, fazer o bem e temer a Deus, cuja obra permanece para sempre e nada lhe falta nem sobra.',
  ),
  ComentarioVersiculo(
    livro: 'ECC',
    capitulo: 4,
    inicio: 9,
    fim: 12,
    titulo: 'Dois são melhores que um',
    texto:
        'Dois são melhores que um, porque se um cair, o outro o levanta; se dormirem juntos, aquecem-se; e o cordão de três fios não se rompe facilmente. '
        'Contra o isolamento de quem acumula sem ninguém com quem partilhar, o Eclesiastes exalta a amizade, o matrimônio e a vida em comum. A fé cristã acrescenta que Cristo se faz presente onde dois ou três se reúnem em seu nome: ninguém foi feito para caminhar sozinho.',
  ),
  ComentarioVersiculo(
    livro: 'ECC',
    capitulo: 7,
    inicio: 1,
    fim: 4,
    titulo: 'Melhor a casa do luto',
    texto:
        'Melhor um bom nome do que um perfume precioso, e melhor ir à casa do luto do que à casa do banquete, porque ali se vê o fim de todos os homens. '
        'Não é elogio da tristeza, mas da lucidez: diante da morte, as vaidades caem e o coração torna-se sábio. Quem contempla o próprio fim aprende a pesar as escolhas, a reconciliar-se sem demora e a não trocar o essencial pelo aplauso passageiro.',
  ),
  ComentarioVersiculo(
    livro: 'ECC',
    capitulo: 9,
    inicio: 7,
    fim: 10,
    titulo: 'Come o teu pão com alegria',
    texto:
        'Come o teu pão com alegria, bebe o teu vinho de coração contente, goza a vida com a mulher que amas e faze com todas as forças o que a tua mão encontrar. '
        'Depois de tanta vaidade, o pregador não cai no cinismo: acolhe os bens da vida como porção dada por Deus. A alegria simples, o amor fiel e o trabalho empenhado são respostas verdadeiras, ainda que não sejam a resposta última, à brevidade dos dias.',
  ),
  ComentarioVersiculo(
    livro: 'ECC',
    capitulo: 12,
    inicio: 13,
    fim: 14,
    titulo: 'Teme a Deus e guarda os mandamentos',
    texto:
        'O livro termina onde Provérbios começou: teme a Deus e guarda os seus mandamentos, porque isso é o todo do homem e Deus trará a juízo toda obra, mesmo a oculta. '
        'Depois de desmontar as falsas seguranças, o Eclesiastes não deixa o leitor no vazio, mas diante do Senhor que vê o escondido. O sentido da vida não se fabrica debaixo do sol; recebe-se na obediência confiante a Deus, que julga com justiça e misericórdia.',
  ),
  ComentarioVersiculo(
    livro: 'SNG',
    capitulo: 1,
    inicio: 2,
    fim: 4,
    titulo: 'O teu nome é perfume derramado',
    texto:
        'O Cântico abre com o desejo da esposa: que o amado a beije, porque o seu amor é melhor que o vinho e o seu nome é como perfume derramado. A linguagem é a do amor esponsal humano, celebrada sem vergonha como dom bom do Criador. '
        'A tradição da Igreja leu também nestas palavras, com sobriedade, a atração da alma e de todo o povo de Deus pelo Esposo divino, cujo nome salva e cuja presença alegra.',
  ),
  ComentarioVersiculo(
    livro: 'SNG',
    capitulo: 2,
    inicio: 8,
    fim: 13,
    titulo: 'Levanta-te, minha amada, e vem',
    texto:
        'A voz do amado chega saltando pelos montes: o inverno passou, as flores aparecem, as vinhas exalam perfume, levanta-te e vem. É a primavera do amor, tempo de sair do recolhimento e responder ao chamamento. '
        'A leitura espiritual reconheceu aqui o Deus que visita o seu povo e o convida a uma vida nova, como na Páscoa. Quem escuta essa voz não fica fechado no inverno do medo, mas levanta-se e caminha ao encontro.',
  ),
  ComentarioVersiculo(
    livro: 'SNG',
    capitulo: 2,
    inicio: 16,
    fim: 17,
    titulo: 'O meu amado é meu e eu sou dele',
    texto:
        'O meu amado é meu e eu sou dele: a frase resume a pertença mútua e exclusiva do amor esponsal, sem posse egoísta e sem dispersão. Cada um se dá e se recebe por inteiro, e é essa totalidade que torna a aliança forte. '
        'Por isso a Escritura usa o matrimônio como imagem da aliança entre Deus e o seu povo, e a fé cristã vê o seu cumprimento no amor de Cristo pela Igreja, sua Esposa.',
  ),
  ComentarioVersiculo(
    livro: 'SNG',
    capitulo: 3,
    inicio: 1,
    fim: 4,
    titulo: 'Procurei o amado da minha alma',
    texto:
        'Durante a noite, no leito, a esposa procura o amado e não o encontra; levanta-se, percorre a cidade, pergunta aos guardas e, ao encontrá-lo, segura-o e não o deixa ir. '
        'O amor verdadeiro conhece também a ausência, a busca e a perseverança, não apenas o encontro fácil. Na vida de oração, há noites em que Deus parece escondido; o Cântico ensina a procurá-lo sem desistir, até que a presença volte a ser experimentada.',
  ),
  ComentarioVersiculo(
    livro: 'SNG',
    capitulo: 4,
    inicio: 7,
    fim: 10,
    titulo: 'Toda bela és, minha amada',
    texto:
        'O esposo contempla a amada e declara-a toda bela, sem mancha, e confessa que ela lhe roubou o coração com um só olhar. O louvor mostra que o amor esponsal sabe ver a pessoa inteira e alegrar-se com a sua beleza, dom de Deus e não objeto de consumo. '
        'A tradição aplicou estas palavras à Igreja purificada por Cristo e, de modo singular, à Virgem Maria, toda bela pela graça que recebeu.',
  ),
  ComentarioVersiculo(
    livro: 'SNG',
    capitulo: 4,
    inicio: 12,
    fim: 15,
    titulo: 'Jardim fechado, fonte selada',
    texto:
        'A esposa é jardim fechado e fonte selada, cheio de plantas preciosas e águas vivas que descem do Líbano. A imagem fala de uma intimidade guardada, fecunda e não exposta a qualquer um: o amor esponsal floresce na fidelidade e no pudor que protege o dom. '
        'Lida na tradição, a passagem recorda também a vida interior da alma e da Igreja, jardim que Deus cultiva e de onde brota água para os outros.',
  ),
  ComentarioVersiculo(
    livro: 'SNG',
    capitulo: 5,
    inicio: 2,
    fim: 6,
    titulo: 'Abre-me, minha irmã, minha amada',
    texto:
        'O amado bate à porta na noite e pede para entrar, mas a esposa hesita, já despiu a túnica e lavou os pés; quando finalmente abre, ele já se retirou e a alma desfalece de desejo. '
        'A cena adverte contra a demora em responder ao amor que chama: a graça não força a porta, espera a liberdade. Quem ouve a voz do Senhor não deve adiar a abertura do coração, pois o encontro perdido custa lágrimas e busca.',
  ),
  ComentarioVersiculo(
    livro: 'SNG',
    capitulo: 7,
    inicio: 10,
    fim: 13,
    titulo: 'Eu sou do meu amado',
    texto:
        'Eu sou do meu amado e o seu desejo se volta para mim: vem, saiamos ao campo, passemos a noite nas aldeias e vejamos se as vinhas florescem. '
        'Depois da busca e da ausência, o amor amadurece em serenidade e iniciativa partilhada, com frutos novos e antigos guardados para o amado. É imagem de uma vida que, unida a Deus, se torna fecunda e oferece a ele o melhor do que produziu ao longo dos anos.',
  ),
  ComentarioVersiculo(
    livro: 'SNG',
    capitulo: 8,
    inicio: 6,
    fim: 7,
    titulo: 'O amor é forte como a morte',
    texto:
        'Põe-me como selo sobre o teu coração, porque o amor é forte como a morte, as suas chamas são chamas de fogo e as muitas águas não podem apagá-lo, nem os rios afogá-lo. '
        'É o coração do Cântico: o amor verdadeiro não se compra, não se rende à provação e pede permanência total. Para a fé cristã, esse amor encontra a sua medida em Cristo, que amou a Igreja até à morte e venceu a própria morte.',
  ),
  ComentarioVersiculo(
    livro: 'WIS',
    capitulo: 1,
    inicio: 1,
    fim: 7,
    titulo: 'Amar a justiça',
    texto:
        'O livro abre com um apelo aos governantes e a todos os que buscam a verdade: amar a justiça e procurar o Senhor com coração simples. Deus não se deixa encontrar por quem o põe à prova com desconfiança, nem habita num coração dividido pelo pecado. A sabedoria, porém, não é fuga do mundo: ela enche a terra e conhece cada palavra humana. Por isso a vida reta começa por dentro, na retidão da intenção diante de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'WIS',
    capitulo: 1,
    inicio: 13,
    fim: 15,
    titulo: 'Deus não fez a morte',
    texto:
        'Com uma frase luminosa, o autor corrige a ideia de que a morte pertença ao projeto de Deus: ele não a fez, nem se alegra com a perdição dos vivos. Tudo foi criado para existir, e as criaturas do mundo são saudáveis, sem veneno de morte na sua origem. A justiça, por sua vez, é imortal, porque participa da vida do próprio Deus. O cristão lê aqui um anúncio da esperança: a última palavra sobre o homem não é o túmulo, mas a vida.',
  ),
  ComentarioVersiculo(
    livro: 'WIS',
    capitulo: 2,
    inicio: 12,
    fim: 20,
    titulo: 'O justo perseguido',
    texto:
        'Os ímpios armam ciladas ao justo porque a sua vida os incomoda: ele reprova as suas obras, chama-se filho de Deus e confia que o Pai o livrará. Querem prová-lo com insultos e tormentos para ver se Deus vem em seu socorro. A Igreja sempre leu esta página à luz da Paixão de Cristo, o Justo por excelência, zombado na cruz precisamente por confiar no Pai. O texto ensina também que a fidelidade serena desmascara, sem violência, a cegueira de quem vive só para si.',
  ),
  ComentarioVersiculo(
    livro: 'WIS',
    capitulo: 3,
    inicio: 1,
    fim: 9,
    titulo: 'Nas mãos de Deus',
    texto:
        'As almas dos justos estão nas mãos de Deus, e nenhum tormento as tocará: esta é uma das mais belas confissões de fé na vida eterna de todo o Antigo Testamento. Aos olhos dos insensatos, os justos pareceram morrer e a sua partida foi tida por desgraça, mas eles estão em paz. Provados como o ouro no crisol, serão acolhidos como oferta agradável e resplandecerão no tempo da visita de Deus. A morte, para quem confia, é passagem e não aniquilamento.',
  ),
  ComentarioVersiculo(
    livro: 'WIS',
    capitulo: 4,
    inicio: 7,
    fim: 15,
    titulo: 'Uma vida breve e cheia',
    texto:
        'O justo que morre jovem encontrará repouso, porque a velhice venerável não se mede pelo número de anos, mas pela sabedoria e por uma vida sem mancha. Quem agradou a Deus foi amado por ele e, vivendo entre pecadores, foi retirado antes que a malícia lhe pervertesse o espírito. O texto consola quem chora uma morte precoce e corrige o nosso olhar: diante de Deus, vale mais uma vida curta e fiel do que longos anos vazios de sentido e de amor.',
  ),
  ComentarioVersiculo(
    livro: 'WIS',
    capitulo: 5,
    inicio: 15,
    fim: 20,
    titulo: 'Os justos vivem para sempre',
    texto:
        'Depois da cena do juízo, o autor proclama o destino dos justos: eles vivem para sempre, a sua recompensa está no Senhor e o Altíssimo cuida deles. Receberão das mãos de Deus a coroa da glória e o diadema da beleza, protegidos pela sua destra como por um escudo. As imagens de armadura mostram que a justiça, a santidade e o juízo reto são a verdadeira defesa do homem. A esperança cristã não é um desejo vago, mas confiança numa recompensa preparada por Deus.',
  ),
  ComentarioVersiculo(
    livro: 'WIS',
    capitulo: 6,
    inicio: 12,
    fim: 20,
    titulo: 'A sabedoria se deixa encontrar',
    texto:
        'A sabedoria é radiante e não murcha: deixa-se ver facilmente por quem a ama e encontrar por quem a procura. Ela se antecipa a quem a deseja, senta-se à porta de quem madruga por ela e conduz, passo a passo, da instrução ao amor, do amor à observância das leis e daí à proximidade com Deus. Buscar a sabedoria não é acumular informações, mas deixar-se conduzir até ao Reino. Quem a procura de coração sincero descobre que ela já vinha ao seu encontro.',
  ),
  ComentarioVersiculo(
    livro: 'WIS',
    capitulo: 7,
    inicio: 22,
    fim: 28,
    titulo: 'Reflexo da luz eterna',
    texto:
        'O autor descreve o espírito da sabedoria com uma cascata de atributos: inteligente, santo, único e múltiplo, subtil, penetrante e amante do bem. Ela é emanação do poder de Deus, reflexo da luz eterna, espelho sem mancha da sua atividade e imagem da sua bondade. Nada de impuro a atinge, e ela renova todas as coisas permanecendo em si mesma. Deus ama quem habita com a sabedoria, porque ela torna o homem amigo de Deus e profeta no meio do povo.',
  ),
  ComentarioVersiculo(
    livro: 'WIS',
    capitulo: 8,
    inicio: 7,
    fim: 13,
    titulo: 'As virtudes da sabedoria',
    texto:
        'Quem ama a justiça encontra na sabedoria a mestra das virtudes: ela ensina a temperança e a prudência, a justiça e a fortaleza, que são os bens mais úteis da vida humana. Conhece o passado, conjectura o futuro e compreende os sinais dos tempos, por isso é conselheira segura nas decisões e consolo nas preocupações. O autor decide tomá-la por companheira de vida, certo de que ela lhe dará glória, bom juízo e uma memória que não se apaga. Sem virtude, nenhum sucesso se sustenta.',
  ),
  ComentarioVersiculo(
    livro: 'WIS',
    capitulo: 9,
    inicio: 1,
    fim: 6,
    titulo: 'A oração de Salomão',
    texto:
        'Salomão reconhece que foi criado para governar o mundo com santidade e justiça, mas confessa a própria fraqueza: é homem mortal, formado da terra, e mesmo o mais perfeito entre os homens, sem a sabedoria de Deus, será contado como nada. Por isso pede a sabedoria que assiste ao trono divino, para ser contado entre os filhos de Deus. A oração ensina que nenhum cargo, talento ou experiência dispensa a humildade de pedir a Deus a luz para decidir bem.',
  ),
  ComentarioVersiculo(
    livro: 'WIS',
    capitulo: 11,
    inicio: 23,
    fim: 26,
    titulo: 'Senhor, amigo da vida',
    texto:
        'Deus tem compaixão de todos, porque tudo pode, e fecha os olhos aos pecados dos homens para que se arrependam. Ele ama tudo o que existe e não detesta nada do que fez, pois nada teria subsistido se ele não o tivesse querido. Por isso poupa todas as coisas, porque são suas, ó Senhor, amigo da vida. Esta página sustenta a esperança de quem se sente longe: o Criador não desiste da sua criatura e a sua paciência é convite permanente à conversão.',
  ),
  ComentarioVersiculo(
    livro: 'WIS',
    capitulo: 13,
    inicio: 1,
    fim: 9,
    titulo: 'Da criação ao Criador',
    texto:
        'O autor lamenta os que, contemplando o fogo, o vento, as estrelas e a força das águas, tomaram essas criaturas por deuses. Se ficaram deslumbrados com a sua beleza e poder, deviam ter reconhecido quanto mais belo e poderoso é o Senhor que as criou: pela grandeza e formosura das criaturas conhece-se, por analogia, o seu Autor. A criação é um livro aberto que aponta para Deus. O erro não está em admirar a natureza, mas em parar nela sem subir à fonte.',
  ),
  ComentarioVersiculo(
    livro: 'WIS',
    capitulo: 18,
    inicio: 14,
    fim: 16,
    titulo: 'A Palavra desceu no silêncio',
    texto:
        'No meio de um silêncio profundo, quando a noite ia a meio do seu curso, a Palavra todo-poderosa desceu do céu, do trono real, como guerreiro implacável sobre a terra condenada. O texto recorda a noite da libertação do Egito, mas a Igreja lê nele também a noite do Natal, em que o Verbo eterno desceu em silêncio para salvar, não para destruir. Deus age muitas vezes sem ruído: é no recolhimento e na escuta que a sua Palavra encontra espaço para nascer em nós.',
  ),
  ComentarioVersiculo(
    livro: 'SIR',
    capitulo: 1,
    inicio: 1,
    fim: 10,
    titulo: 'Toda a sabedoria vem do Senhor',
    texto:
        'Toda a sabedoria vem do Senhor e com ele permanece para sempre: assim abre o livro de Sirácida, o Eclesiástico. Quem poderá contar a areia do mar, as gotas da chuva e os dias da eternidade, ou sondar a altura do céu e a profundidade do abismo? A sabedoria foi criada antes de todas as coisas e derramada sobre todas as obras de Deus, sendo repartida a quem o ama. Antes de ser conquista humana, a sabedoria é dom que se recebe com temor e gratidão.',
  ),
  ComentarioVersiculo(
    livro: 'SIR',
    capitulo: 2,
    inicio: 1,
    fim: 6,
    titulo: 'Preparado para a prova',
    texto:
        'Filho, se te apresentas para servir ao Senhor, prepara a tua alma para a prova: é o aviso realista de Sirácida a quem começa o caminho da fé. Endireita o coração, sê constante, não te perturbes no tempo da adversidade e apega-te a Deus sem te afastares, para seres exaltado no fim. Como o ouro é provado no fogo, assim os que agradam a Deus são provados no cadinho da humilhação. A provação não é sinal de abandono, mas parte do amadurecimento de quem confia.',
  ),
  ComentarioVersiculo(
    livro: 'SIR',
    capitulo: 3,
    inicio: 3,
    fim: 16,
    titulo: 'Honrar pai e mãe',
    texto:
        'Quem honra o pai expia os pecados, quem respeita a mãe acumula um tesouro: Sirácida desenvolve o mandamento de honrar pai e mãe com promessas concretas de vida longa, alegria nos filhos e oração ouvida. Honrar é também cuidar na velhice, ser paciente quando a inteligência deles enfraquece e não os envergonhar. Abandonar o pai é blasfémia, e quem irrita a mãe é amaldiçoado pelo Senhor. A piedade filial é escola de gratidão e o primeiro lugar onde se aprende a amar.',
  ),
  ComentarioVersiculo(
    livro: 'SIR',
    capitulo: 4,
    inicio: 1,
    fim: 10,
    titulo: 'Não desviar os olhos do pobre',
    texto:
        'Filho, não prives o pobre do seu sustento nem faças esperar os olhos dos necessitados: a esmola, para Sirácida, é dever de justiça e não gesto opcional. Não entristeças o faminto, não irrites quem já sofre, não desvies o rosto do indigente e responde com mansidão a quem te saúda. Sê como um pai para os órfãos e como um marido para a mãe deles, e serás como filho do Altíssimo. Deus ouve a oração do pobre que amaldiçoa quem o despreza.',
  ),
  ComentarioVersiculo(
    livro: 'SIR',
    capitulo: 6,
    inicio: 14,
    fim: 17,
    titulo: 'Um amigo fiel',
    texto:
        'Um amigo fiel é uma proteção poderosa, e quem o encontra, encontra um tesouro: nada se pode comparar a um amigo fiel, nem o ouro nem a prata pesam o valor da sua lealdade. O amigo fiel é remédio de vida e de imortalidade, e os que temem ao Senhor o encontrarão, porque quem teme ao Senhor orienta bem a sua amizade. A amizade verdadeira nasce da fidelidade a Deus e cresce na constância, na verdade e na presença nos dias difíceis, não só nos dias bons.',
  ),
  ComentarioVersiculo(
    livro: 'SIR',
    capitulo: 10,
    inicio: 12,
    fim: 18,
    titulo: 'O orgulho, princípio do pecado',
    texto:
        'O princípio do orgulho é afastar-se do Senhor e apartar dele o coração: por isso o orgulho é o princípio do pecado, e quem se apega a ele derrama abominação. Deus derrubou tronos de príncipes soberbos e fez sentar em seu lugar os mansos, arrancou as raízes das nações orgulhosas e plantou os humildes. O orgulho não foi criado para os homens, cuja sorte comum é a terra e a cinza. Reconhecer a própria fragilidade é o começo de toda a sabedoria e de toda a conversão.',
  ),
  ComentarioVersiculo(
    livro: 'SIR',
    capitulo: 24,
    inicio: 1,
    fim: 12,
    titulo: 'A sabedoria habita em Israel',
    texto:
        'A sabedoria faz o seu próprio elogio no meio do povo: saiu da boca do Altíssimo, cobriu a terra como névoa, armou a sua tenda nas alturas e percorreu sozinha a abóbada do céu e as profundezas do abismo. Entre todos os povos procurou um lugar de repouso, até que o Criador lhe ordenou: arma a tua tenda em Jacó e recebe a tua herança em Israel. Assim a sabedoria de Deus fez morada na história concreta de um povo, preparando a morada definitiva do Verbo entre nós.',
  ),
  ComentarioVersiculo(
    livro: 'SIR',
    capitulo: 28,
    inicio: 2,
    fim: 7,
    titulo: 'Perdoa ao teu próximo',
    texto:
        'Perdoa a ofensa ao teu próximo, e então, quando orares, os teus pecados serão perdoados: Sirácida liga, séculos antes do Pai-Nosso, o perdão recebido ao perdão concedido. Quem guarda ira contra outro homem, como poderá pedir cura ao Senhor? Quem não tem misericórdia do seu semelhante, como pedirá perdão dos próprios pecados? Lembra-te do fim, deixa de odiar, recorda os mandamentos e a aliança do Altíssimo. Perdoar não é esquecer a justiça, é recusar que o rancor governe o coração.',
  ),
  ComentarioVersiculo(
    livro: 'SIR',
    capitulo: 30,
    inicio: 21,
    fim: 25,
    titulo: 'A alegria do coração',
    texto:
        'Não entregues a tua alma à tristeza nem te atormentes com os teus pensamentos: a alegria do coração é a vida do homem e a sua duração depende dela. Ama a tua alma, consola o teu coração e afasta a tristeza para longe, porque ela já matou muitos e não traz vantagem alguma. A inveja e a ira encurtam os dias, e a preocupação faz envelhecer antes do tempo. Sirácida ensina um cuidado sereno de si mesmo, que a fé cristã completa com a confiança na Providência.',
  ),
  ComentarioVersiculo(
    livro: 'SIR',
    capitulo: 38,
    inicio: 1,
    fim: 8,
    titulo: 'Honrar o médico',
    texto:
        'Honra o médico por causa das suas funções, porque também ele foi criado pelo Senhor: Sirácida une fé e medicina sem oposição. A cura vem do Altíssimo, a ciência do médico eleva a sua cabeça, e o Senhor criou os remédios da terra, que o homem sensato não despreza. Com eles o médico cura e tira a dor, e o farmacêutico prepara as misturas para que as obras de Deus não cessem na terra. Recorrer à medicina e confiar em Deus não são caminhos rivais.',
  ),
  ComentarioVersiculo(
    livro: 'SIR',
    capitulo: 42,
    inicio: 15,
    fim: 25,
    titulo: 'Louvor às obras do Senhor',
    texto:
        'Agora recordarei as obras do Senhor e anunciarei o que vi: o sol que ilumina todas as coisas, o abismo e o coração humano sondados por Deus, o passado e o futuro conhecidos por ele. Todas as obras do Altíssimo são desejáveis, vivem e permanecem para sempre, e todas foram feitas aos pares, uma confirmando o bem da outra. Quem se saciará de contemplar a sua glória? O louvor à criação nasce da atenção demorada: olhar bem o mundo é já começar a adorar.',
  ),
  ComentarioVersiculo(
    livro: 'ISA',
    capitulo: 1,
    inicio: 16,
    fim: 18,
    titulo: 'Lavai-vos e aprendei o bem',
    texto:
        'Deus não se contenta com culto exterior quando a vida permanece injusta: ele manda lavar-se, afastar o mal e aprender a fazer o bem, defendendo o órfão e a viúva. A conversão, portanto, não é apenas sentimento de culpa, mas mudança concreta de conduta e de relações. '
        'Então vem o convite surpreendente: mesmo que os pecados sejam vermelhos como escarlate, podem tornar-se brancos como a neve. A misericórdia não apaga a exigência da justiça; ela a torna possível, porque é Deus quem purifica quem se volta para ele com sinceridade.',
  ),
  ComentarioVersiculo(
    livro: 'ISA',
    capitulo: 6,
    inicio: 1,
    fim: 8,
    titulo: 'Santo, santo, santo',
    texto:
        'Isaías contempla o Senhor entronizado e ouve os serafins proclamarem a sua santidade, enquanto o templo se enche de fumaça e os umbrais tremem. Diante de tanta majestade, o profeta reconhece a própria impureza e a do povo, sem tentar justificar-se nem esconder-se. '
        'A brasa que toca os seus lábios mostra que Deus purifica antes de enviar. Só depois do perdão Isaías pode responder: eis-me aqui, envia-me. A vocação nasce do encontro com o Deus santo, passa pela confissão humilde e desabrocha em disponibilidade para a missão recebida.',
  ),
  ComentarioVersiculo(
    livro: 'ISA',
    capitulo: 7,
    inicio: 13,
    fim: 14,
    titulo: 'Emanuel, Deus conosco',
    texto:
        'Ao rei Acaz, que recusava pedir um sinal, Deus mesmo oferece a promessa: a virgem conceberá e dará à luz um filho chamado Emanuel, Deus conosco. No contexto imediato, o sinal assegurava a Judá que o Senhor não abandonaria o seu povo em meio ao medo. '
        'A fé cristã lê esta palavra em plenitude no nascimento de Jesus, concebido pela Virgem Maria. Emanuel não é apenas um nome bonito, mas a verdade central da encarnação: Deus não salva de longe, ele entra na nossa história e permanece conosco para sempre.',
  ),
  ComentarioVersiculo(
    livro: 'ISA',
    capitulo: 9,
    inicio: 1,
    fim: 6,
    titulo: 'Uma grande luz nas trevas',
    texto:
        'Ao povo que andava nas trevas resplandece uma grande luz, e a alegria volta como no tempo da colheita, porque o jugo da opressão é quebrado. A libertação anunciada não vem de um exército maior, mas do nascimento de uma criança dada por Deus. '
        'Sobre os seus ombros repousa o principado, e ele é chamado Conselheiro admirável, Deus forte, Pai eterno, Príncipe da paz. A Igreja reconhece aqui o anúncio do Messias: o reino de Cristo cresce não pela violência, mas pela justiça e pela paz sem fim.',
  ),
  ComentarioVersiculo(
    livro: 'ISA',
    capitulo: 11,
    inicio: 1,
    fim: 9,
    titulo: 'O rebento de Jessé',
    texto:
        'Do tronco aparentemente morto de Jessé brota um rebento sobre o qual repousa o Espírito do Senhor, com sabedoria, entendimento, conselho, fortaleza, conhecimento e temor de Deus. O rei prometido não julgará pelas aparências, mas defenderá os pobres com justiça e equidade. '
        'A paz que ele traz alcança até a criação: o lobo habita com o cordeiro e ninguém fará mal no monte santo. É a imagem do reino messiânico, onde a reconciliação com Deus restaura também as relações entre os homens e com toda a natureza.',
  ),
  ComentarioVersiculo(
    livro: 'ISA',
    capitulo: 25,
    inicio: 6,
    fim: 9,
    titulo: 'A morte será vencida',
    texto:
        'No monte do Senhor haverá um banquete para todos os povos, com vinhos finos e iguarias abundantes. Deus retirará o véu que cobre as nações, enxugará as lágrimas de todos os rostos e destruirá a morte para sempre, removendo a vergonha do seu povo. '
        'Esta promessa sustenta a esperança cristã na ressurreição e na vida eterna. O banquete final não é fuga do mundo, mas a consumação da salvação: quem esperou no Senhor poderá dizer com alegria que ele é o Deus que salva, e nele exultará.',
  ),
  ComentarioVersiculo(
    livro: 'ISA',
    capitulo: 40,
    inicio: 1,
    fim: 5,
    titulo: 'Consolai o meu povo',
    texto:
        'Depois do anúncio do exílio, abre-se a palavra de consolação: Deus fala ao coração de Jerusalém e declara que o tempo da provação chegou ao fim. Uma voz clama no deserto para preparar o caminho do Senhor, aplainando vales e montanhas diante da sua vinda. '
        'Os evangelhos aplicam esta voz a João Batista, que prepara a chegada de Cristo chamando à conversão. Preparar o caminho continua a ser tarefa de cada cristão: remover o orgulho, corrigir as tortuosidades e deixar que a glória de Deus se manifeste na própria vida.',
  ),
  ComentarioVersiculo(
    livro: 'ISA',
    capitulo: 40,
    inicio: 28,
    fim: 31,
    titulo: 'Forças renovadas em Deus',
    texto:
        'O Senhor, criador dos confins da terra, não se cansa nem se fatiga, e a sua sabedoria é insondável. Ele dá força ao cansado e multiplica o vigor de quem já não tem energia, enquanto até os jovens tropeçam quando confiam apenas em si mesmos. '
        'Os que esperam no Senhor renovam as forças, sobem com asas como águias, correm sem se cansar e caminham sem desfalecer. Esperar em Deus não é passividade, mas confiança perseverante que recebe, dia após dia, a graça necessária para continuar o caminho sem desistir.',
  ),
  ComentarioVersiculo(
    livro: 'ISA',
    capitulo: 42,
    inicio: 1,
    fim: 4,
    titulo: 'O Servo eleito e manso',
    texto:
        'Eis o Servo que Deus sustenta, o seu eleito, no qual ele se compraz e sobre quem derrama o seu Espírito para levar o direito às nações. Ele não gritará nem quebrará a cana rachada, nem apagará o pavio que ainda fumega, mas trará a justiça com fidelidade. '
        'O evangelho de Mateus reconhece estas palavras em Jesus, manso e humilde, que acolhe os fracos sem esmagá-los. A força de Cristo não é a da imposição violenta, mas a da verdade paciente que restaura o que estava quase perdido e não desanima até o fim.',
  ),
  ComentarioVersiculo(
    livro: 'ISA',
    capitulo: 50,
    inicio: 4,
    fim: 9,
    titulo: 'O Servo que escuta e obedece',
    texto:
        'O Servo recebe de Deus uma língua capaz de sustentar os abatidos, porque cada manhã o Senhor desperta o seu ouvido para escutar como discípulo. Ele não se revolta nem recua, mesmo quando oferece as costas aos que o ferem e o rosto aos ultrajes e cusparadas. '
        'A sua confiança está em Deus, que o ajuda e o justifica, por isso ele firma o rosto como pedra. Aqui se desenha a obediência de Cristo na paixão: escutar o Pai, perseverar sem vingança e entregar a própria causa nas mãos daquele que julga com justiça.',
  ),
  ComentarioVersiculo(
    livro: 'ISA',
    capitulo: 52,
    inicio: 13,
    fim: 15,
    titulo: 'O Servo exaltado',
    texto:
        'O Servo agirá com prudência e será elevado, exaltado e posto muito alto, embora o seu aspecto desfigurado tenha causado espanto a muitos. Aquele que parecia sem formosura e desprezado tornar-se-á motivo de assombro para as nações e diante dele os reis fecharão a boca. '
        'É o paradoxo da cruz e da glória: a humilhação de Cristo não é derrota, mas caminho da exaltação. Deus revela a sua vitória não segundo os critérios do poder humano, mas pela entrega obediente que alcança povos que nunca tinham ouvido falar dele.',
  ),
  ComentarioVersiculo(
    livro: 'ISA',
    capitulo: 53,
    inicio: 4,
    fim: 6,
    titulo: 'Ele carregou nossas dores',
    texto:
        'Ele tomou sobre si as nossas enfermidades e carregou as nossas dores, embora o julgássemos castigado por Deus. Foi ferido por causa das nossas transgressões e esmagado pelas nossas iniquidades; o castigo que nos traz a paz caiu sobre ele, e pelas suas chagas fomos curados. '
        'Todos andávamos desgarrados como ovelhas, cada um pelo seu caminho, e o Senhor fez cair sobre ele a iniquidade de todos nós. A Igreja lê aqui o coração do mistério pascal: Cristo, inocente, assume o pecado alheio para reconciliar a humanidade com o Pai.',
  ),
  ComentarioVersiculo(
    livro: 'ISA',
    capitulo: 53,
    inicio: 7,
    fim: 12,
    titulo: 'Como cordeiro levado ao matadouro',
    texto:
        'Maltratado, o Servo não abriu a boca: como cordeiro levado ao matadouro e como ovelha muda diante dos tosquiadores, ele se entregou sem violência e sem engano. Cortado da terra dos vivos, foi sepultado com os ímpios, embora nunca tivesse cometido injustiça alguma. '
        'Contudo, a sua entrega não termina na morte: ele verá a sua descendência, prolongará os seus dias e justificará muitos, carregando as suas culpas e intercedendo pelos transgressores. É a vitória do amor obediente, que transforma o sofrimento inocente em fonte de vida para todos.',
  ),
  ComentarioVersiculo(
    livro: 'ISA',
    capitulo: 55,
    inicio: 1,
    fim: 3,
    titulo: 'Vinde às águas',
    texto:
        'Todos os que têm sede são convidados a vir às águas e a receber de graça vinho e leite, sem dinheiro e sem preço. Deus pergunta por que gastar com o que não sacia e oferece, em troca, o alimento verdadeiro que dá vida à alma. '
        'Inclinai o ouvido e vinde a mim, escutai e vivereis: o Senhor promete uma aliança eterna, as graças firmes concedidas a Davi. A salvação é dom gratuito, mas pede escuta e acolhida; ninguém compra a graça, porém cada um é chamado a recebê-la com fome sincera.',
  ),
  ComentarioVersiculo(
    livro: 'ISA',
    capitulo: 58,
    inicio: 6,
    fim: 9,
    titulo: 'O jejum que Deus quer',
    texto:
        'O jejum agradável a Deus não consiste apenas em inclinar a cabeça e cobrir-se de cinza, mas em soltar as cadeias da injustiça, libertar os oprimidos, repartir o pão com o faminto e acolher em casa o pobre sem teto. '
        'Então a luz romperá como a aurora, a cura florescerá depressa e o Senhor responderá quando o chamarmos: eis-me aqui. A penitência cristã é inseparável da caridade: quem se priva para amar mais a Deus deve tornar-se também mais atento e generoso com o irmão necessitado.',
  ),
  ComentarioVersiculo(
    livro: 'ISA',
    capitulo: 61,
    inicio: 1,
    fim: 3,
    titulo: 'Ungido para anunciar aos pobres',
    texto:
        'O Espírito do Senhor está sobre aquele que ele ungiu para levar a boa nova aos pobres, curar os corações feridos, anunciar liberdade aos cativos e proclamar o ano da graça do Senhor. Aos aflitos de Sião ele dá coroa em vez de cinza e óleo de alegria em vez de luto. '
        'Jesus lê esta passagem na sinagoga de Nazaré e declara que ela se cumpre nele. A missão de Cristo, continuada pela Igreja, é consolar, libertar e restaurar, para que os redimidos sejam chamados carvalhos de justiça, plantação do Senhor para a sua glória.',
  ),
  ComentarioVersiculo(
    livro: 'ISA',
    capitulo: 65,
    inicio: 17,
    fim: 19,
    titulo: 'Novo céu e nova terra',
    texto:
        'Eis que Deus cria novos céus e uma nova terra, de modo que o passado não será mais lembrado nem virá à memória. Jerusalém será criada para a alegria e o seu povo para o gozo, sem que se ouça mais voz de choro ou de clamor. '
        'Esta promessa aponta para a consumação final, quando Deus renovará toda a criação e enxugará definitivamente as lágrimas. A esperança cristã não despreza o mundo presente: ela trabalha por ele, sabendo que o destino último da história é a alegria plena na presença do Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'JER',
    capitulo: 1,
    inicio: 4,
    fim: 10,
    titulo: 'Antes de nascer, eu te conhecia',
    texto:
        'Antes de formar Jeremias no ventre materno, Deus já o conhecia e o consagrava profeta para as nações. O jovem objeta que não sabe falar e que é apenas uma criança, mas o Senhor manda não temer, porque estará com ele para livrá-lo. '
        'Tocando-lhe a boca, Deus põe as suas palavras nos lábios do profeta e o constitui sobre reinos e povos, para arrancar e plantar. A vocação não depende da idade nem da eloquência, mas da iniciativa de Deus e da confiança de quem aceita ser enviado.',
  ),
  ComentarioVersiculo(
    livro: 'JER',
    capitulo: 2,
    inicio: 12,
    fim: 13,
    titulo: 'Fonte de água viva',
    texto:
        'Deus denuncia um duplo mal do seu povo: abandonaram a ele, fonte de água viva, para cavar cisternas rachadas que não retêm a água. A idolatria é apresentada não só como desobediência, mas como troca absurda do bem verdadeiro por substitutos que não saciam. '
        'Também hoje o coração humano procura vida em bens passageiros, poder, prazer ou aprovação, e descobre que eles vazam. A conversão é voltar à fonte: só Deus, conhecido e amado, pode matar a sede profunda de sentido, de amor e de eternidade que habita em nós.',
  ),
  ComentarioVersiculo(
    livro: 'JER',
    capitulo: 7,
    inicio: 3,
    fim: 7,
    titulo: 'Não confieis em palavras enganosas',
    texto:
        'À porta do templo, Jeremias adverte o povo a não confiar na repetição enganosa de que ali está o templo do Senhor, como se o lugar sagrado dispensasse a conversão. Deus pede que emendem os caminhos, pratiquem a justiça e não oprimam o estrangeiro, o órfão e a viúva. '
        'Sem isso, não adianta invocar a casa de Deus enquanto se derrama sangue inocente e se segue outros deuses. A verdadeira religião une culto e vida: a presença de Deus no templo deve transformar a conduta fora dele, na família, no trabalho e na sociedade.',
  ),
  ComentarioVersiculo(
    livro: 'JER',
    capitulo: 17,
    inicio: 7,
    fim: 10,
    titulo: 'Bendito quem confia no Senhor',
    texto:
        'Bendito o homem que confia no Senhor e nele põe a sua esperança: ele é como árvore plantada junto às águas, que estende as raízes para o ribeiro, não teme o calor e continua a dar fruto mesmo no ano da seca. '
        'Em contraste, o coração humano é enganoso e difícil de curar, e só Deus o sonda e conhece os seus pensamentos para retribuir a cada um segundo as suas obras. A confiança em Deus não elimina as provações, mas enraíza a vida numa fonte que a seca não consegue esgotar.',
  ),
  ComentarioVersiculo(
    livro: 'JER',
    capitulo: 18,
    inicio: 1,
    fim: 6,
    titulo: 'O oleiro e o barro',
    texto:
        'Na casa do oleiro, Jeremias vê o vaso estragar-se nas mãos do artesão, que o refaz em outro vaso, conforme lhe parece bem. Então Deus pergunta se não poderá fazer o mesmo com a casa de Israel, pois como o barro está nas mãos do oleiro, assim o povo está nas suas mãos. '
        'A imagem fala da soberania de Deus e também da sua paciência: ele não descarta o barro rachado, mas o trabalha de novo. Deixar-se moldar exige humildade e conversão, confiando que as mãos do Criador sabem formar em nós uma obra melhor do que os nossos planos.',
  ),
  ComentarioVersiculo(
    livro: 'JER',
    capitulo: 20,
    inicio: 7,
    fim: 9,
    titulo: 'Fogo ardente nos ossos',
    texto:
        'Jeremias se queixa a Deus com franqueza dolorosa: seduziste-me e eu me deixei seduzir, e a palavra do Senhor tornou-se para ele motivo de escárnio todos os dias. Cansado de anunciar violência e destruição, ele pensa em não falar mais em nome de Deus. '
        'Mas a palavra torna-se fogo ardente encerrado nos ossos, e ele não consegue contê-la. A oração de lamentação mostra que a fé não elimina a luta interior; quem é chamado por Deus pode apresentar-lhe a própria dor, sem abandonar a missão que recebeu.',
  ),
  ComentarioVersiculo(
    livro: 'JER',
    capitulo: 24,
    inicio: 6,
    fim: 7,
    titulo: 'Um coração para conhecer a Deus',
    texto:
        'Aos exilados levados para a Babilônia, Deus promete olhar com benevolência, trazê-los de volta, edificá-los e plantá-los sem mais os arrancar. Mais do que restaurar a terra, ele lhes dará um coração para conhecê-lo como o Senhor, o seu Deus. '
        'Então eles serão o seu povo e ele será o seu Deus, porque se converterão de todo o coração. O exílio, vivido com fé, torna-se escola de conversão: Deus transforma a provação em caminho de retorno e concede interiormente aquilo que a lei sozinha não conseguia produzir.',
  ),
  ComentarioVersiculo(
    livro: 'JER',
    capitulo: 29,
    inicio: 11,
    fim: 13,
    titulo: 'Planos de paz no exílio',
    texto:
        'Na carta aos exilados, Deus declara conhecer os planos que tem para o seu povo: planos de paz e não de desgraça, para dar-lhes um futuro e uma esperança. Mesmo longe da terra, eles poderão invocá-lo, orar e ser ouvidos por ele. '
        'Procurar-me-eis e me achareis, quando me buscardes de todo o coração. A promessa não anula o tempo da espera nem promete atalhos, mas assegura que Deus não perdeu o controle da história e que a busca sincera, mesmo na provação, jamais fica sem resposta.',
  ),
  ComentarioVersiculo(
    livro: 'JER',
    capitulo: 31,
    inicio: 2,
    fim: 4,
    titulo: 'Amor eterno',
    texto:
        'O Senhor apareceu de longe ao seu povo e declarou: com amor eterno eu te amei, por isso continuo a atrair-te com fidelidade. Depois do deserto e do exílio, Israel será reconstruído como uma jovem que volta a dançar com tamborins entre os que festejam. '
        'O amor de Deus não é reação passageira nem depende do mérito do povo; ele precede, sustenta e restaura. A vida espiritual começa nesta certeza: somos amados antes de responder, e é esse amor fiel que nos atrai à conversão e à alegria.',
  ),
  ComentarioVersiculo(
    livro: 'JER',
    capitulo: 31,
    inicio: 31,
    fim: 34,
    titulo: 'A nova aliança',
    texto:
        'Eis que vêm dias em que o Senhor firmará uma nova aliança, diferente daquela quebrada após a saída do Egito: ele porá a sua lei no íntimo do povo e a escreverá no coração, para que todos o conheçam, do menor ao maior. '
        'E acrescenta a promessa decisiva: perdoarei a sua iniquidade e não me lembrarei mais do seu pecado. Jesus realiza esta aliança no seu sangue, dado na última ceia e na cruz, e o Espírito Santo grava a lei do amor no coração dos batizados.',
  ),
  ComentarioVersiculo(
    livro: 'JER',
    capitulo: 32,
    inicio: 37,
    fim: 40,
    titulo: 'Um só coração e um só caminho',
    texto:
        'Deus promete reunir os dispersos, fazê-los habitar em segurança e ser o seu Deus, enquanto eles serão o seu povo. Ele lhes dará um só coração e um só caminho, para que o temam todos os dias, para o seu bem e o dos seus filhos. '
        'Firmará com eles uma aliança eterna, sem deixar de lhes fazer o bem, e porá o seu temor nos corações para que não se afastem dele. A graça não apenas perdoa o passado: ela dá um coração de carne, cria unidade interior e perseverança e cura a divisão que o pecado produz.',
  ),
  ComentarioVersiculo(
    livro: 'LAM',
    capitulo: 1,
    inicio: 1,
    fim: 3,
    titulo: 'A cidade sentada na solidão',
    texto:
        'Como está sentada solitária a cidade outrora cheia de gente; tornou-se como viúva a que era grande entre as nações. Jerusalém chora amargamente durante a noite, sem ninguém que a console entre todos os que a amavam, e os seus amigos a traíram. '
        'O livro das Lamentações não esconde a dor da destruição nem a disfarça com frases fáceis. A fé bíblica sabe chorar diante de Deus, nomear a perda e reconhecer as próprias culpas, sem que o lamento seja falta de fé, mas caminho de verdade e de súplica.',
  ),
  ComentarioVersiculo(
    livro: 'LAM',
    capitulo: 2,
    inicio: 19,
    fim: 20,
    titulo: 'Derrama o coração como água',
    texto:
        'O profeta exorta Jerusalém a levantar-se e clamar durante a noite, no princípio das vigílias, derramando o coração como água diante do Senhor e erguendo as mãos pela vida dos filhos que desfalecem de fome nas esquinas das ruas. '
        'Depois ele mesmo se volta para Deus e lhe apresenta o sofrimento extremo do povo, perguntando se já houve dor semelhante. A oração nas horas mais escuras não é desistência: é confiar a Deus, com lágrimas e franqueza, aquilo que já não conseguimos carregar sozinhos.',
  ),
  ComentarioVersiculo(
    livro: 'LAM',
    capitulo: 3,
    inicio: 19,
    fim: 24,
    titulo: 'Grande é a tua fidelidade',
    texto:
        'No meio da aflição, o orante recorda o absinto e o fel, e a sua alma se abate dentro dele. Mas é justamente ao trazer à memória a misericórdia do Senhor que renasce a esperança: as suas bondades não acabaram, as suas misericórdias não têm fim e se renovam cada manhã. '
        'Grande é a tua fidelidade, proclama ele, e conclui que o Senhor é a sua porção, por isso nele espera. A fidelidade no luto não nega a dor; ela se apoia na memória do amor de Deus para atravessar a noite sem perder a esperança.',
  ),
  ComentarioVersiculo(
    livro: 'LAM',
    capitulo: 3,
    inicio: 25,
    fim: 33,
    titulo: 'Bom é esperar em silêncio',
    texto:
        'Bom é o Senhor para os que nele esperam e para a alma que o busca; bom é aguardar em silêncio a salvação do Senhor e carregar o jugo com paciência, sentando-se só e calado quando ele o impõe. '
        'Porque o Senhor não rejeita para sempre: se ele aflige, também se compadece segundo a grandeza do seu amor, pois não é de bom grado que humilha e entristece os filhos dos homens. O silêncio confiante não é resignação vazia, mas espera ativa em quem conhece a misericórdia divina.',
  ),
  ComentarioVersiculo(
    livro: 'LAM',
    capitulo: 5,
    inicio: 19,
    fim: 22,
    titulo: 'Restaura-nos, Senhor',
    texto:
        'Tu, Senhor, permaneces eternamente e o teu trono subsiste de geração em geração, confessa o povo ao fim das lamentações. Mesmo sem entender o prolongamento do abandono, ele se volta para Deus e pede: converte-nos a ti e nos converteremos, renova os nossos dias como outrora. '
        'O livro termina sem resposta imediata e até com o temor de uma rejeição total, mas a última palavra é oração. Assim também a nossa fé pode terminar um dia de dor não com explicações, mas com o pedido humilde de restauração dirigido a Deus.',
  ),
  ComentarioVersiculo(
    livro: 'BAR',
    capitulo: 1,
    inicio: 15,
    fim: 18,
    titulo: 'Confessar a justiça de Deus',
    texto:
        'Os exilados confessam que ao Senhor pertence a justiça, enquanto a eles cabe a vergonha no rosto, porque pecaram contra Deus, desobedeceram à sua voz e não caminharam nos mandamentos que ele lhes tinha dado para a vida. '
        'Esta confissão coletiva é o primeiro passo da restauração: em vez de acusar Deus ou culpar apenas os outros, o povo reconhece a própria responsabilidade. A penitência verdadeira começa quando deixamos as desculpas e nomeamos o pecado diante da misericórdia que pode perdoá-lo.',
  ),
  ComentarioVersiculo(
    livro: 'BAR',
    capitulo: 3,
    inicio: 9,
    fim: 14,
    titulo: 'Escuta, Israel, a sabedoria',
    texto:
        'Escuta, Israel, os mandamentos da vida e presta atenção para aprenderes a prudência, pergunta o profeta ao povo envelhecido em terra estrangeira. A causa do exílio é apresentada com clareza: abandonaram a fonte da sabedoria e não andaram pelo caminho de Deus. '
        'Se tivessem seguido esse caminho, habitariam em paz para sempre. Aprender onde está a prudência, a força e a inteligência é aprender também onde estão a vida longa, a luz dos olhos e a paz, porque a sabedoria e a obediência a Deus caminham juntas.',
  ),
  ComentarioVersiculo(
    livro: 'BAR',
    capitulo: 3,
    inicio: 32,
    fim: 37,
    titulo: 'A Sabedoria apareceu na terra',
    texto:
        'Aquele que sabe tudo conhece a sabedoria e a entregou a Jacó, seu servo, e a Israel, seu amado. Ela é o livro dos mandamentos de Deus e a lei que subsiste eternamente: quem a guarda alcança a vida, quem a abandona caminha para a morte. '
        'Depois disso, ela apareceu na terra e conviveu com os homens. A tradição cristã contempla aqui um anúncio da Palavra eterna que se fez carne em Jesus Cristo, sabedoria de Deus encarnada, que veio habitar entre nós para nos conduzir ao Pai.',
  ),
  ComentarioVersiculo(
    livro: 'BAR',
    capitulo: 4,
    inicio: 21,
    fim: 29,
    titulo: 'Coragem, filhos',
    texto:
        'Coragem, filhos, clamai a Deus e ele vos livrará da opressão e da mão dos inimigos, consola Jerusalém aos exilados. Ela reconhece que os viu partir com choro e luto, mas confia que Deus os devolverá com alegria e glória para sempre. '
        'Assim como os corações se desviaram para longe de Deus, agora devem voltar e procurá-lo com empenho redobrado. A consolação bíblica não promete ausência de sofrimento, mas chama à conversão perseverante, certa de que quem salvou uma vez continuará a salvar o seu povo.',
  ),
  ComentarioVersiculo(
    livro: 'BAR',
    capitulo: 5,
    inicio: 1,
    fim: 5,
    titulo: 'Veste a glória de Deus',
    texto:
        'Jerusalém é convidada a despir o vestido do luto e da aflição e a revestir-se para sempre do esplendor da glória que vem de Deus, cobrindo-se com o manto da justiça e pondo na cabeça a coroa da glória do Eterno. '
        'Deus mostrará o seu esplendor a tudo o que existe debaixo do céu, e ela será chamada pelo nome da paz da justiça e da glória da piedade. Levanta-te e olha para o oriente: os filhos dispersos retornam reunidos pela palavra do Santo, cheios de alegria.',
  ),
  ComentarioVersiculo(
    livro: 'EZK',
    capitulo: 1,
    inicio: 26,
    fim: 28,
    titulo: 'A glória sobre o trono',
    texto:
        'No exílio, longe do templo de Jerusalém, Ezequiel contempla a glória do Senhor acima de um trono, cercada de esplendor e de fogo. A visão ensina que Deus não ficou preso a um lugar nem foi vencido pela derrota do seu povo. Ele continua a reinar sobre a história e acompanha os deportados na terra estrangeira. Diante dessa majestade, o profeta cai com o rosto por terra: a adoração começa no reconhecimento humilde de quem Deus é.',
  ),
  ComentarioVersiculo(
    livro: 'EZK',
    capitulo: 3,
    inicio: 17,
    fim: 19,
    titulo: 'Sentinela da casa de Israel',
    texto:
        'Deus constitui Ezequiel como sentinela, encarregado de avisar o povo do perigo que o pecado traz. A responsabilidade do profeta é anunciar com fidelidade, sem suavizar a palavra para agradar nem endurecê-la por conta própria. Quem escuta o aviso e se converte encontra vida; quem o recusa assume as consequências da própria escolha. Também hoje, corrigir um irmão com caridade e verdade é obra de misericórdia, e calar por comodidade pode ser omissão grave.',
  ),
  ComentarioVersiculo(
    livro: 'EZK',
    capitulo: 18,
    inicio: 21,
    fim: 23,
    titulo: 'Deus quer a conversão',
    texto:
        'Contra a ideia de que o passado condena sem remédio, o Senhor afirma que o ímpio que se arrepende e pratica a justiça viverá. Deus declara não ter prazer na morte de quem peca, mas sim em que ele se converta e viva. É um dos textos mais luminosos do Antigo Testamento sobre a misericórdia divina e a responsabilidade pessoal. Ninguém está preso para sempre ao mal que fez: a porta do arrependimento permanece aberta enquanto houver vida.',
  ),
  ComentarioVersiculo(
    livro: 'EZK',
    capitulo: 33,
    inicio: 11,
    fim: 11,
    titulo: 'Não quero a morte do ímpio',
    texto:
        'Com juramento solene, o Senhor repete que não deseja a morte do ímpio, mas a sua conversão e a sua vida. O apelo «convertei-vos, convertei-vos» mostra um Deus que insiste, chama e espera, sem se cansar do pecador. A tradição cristã lê aqui o coração do Pai que Jesus revela nas parábolas da misericórdia. Desesperar da própria salvação seria desconfiar dessa palavra; o caminho certo é voltar-se para Deus com confiança e começar de novo.',
  ),
  ComentarioVersiculo(
    livro: 'EZK',
    capitulo: 34,
    inicio: 11,
    fim: 16,
    titulo: 'Eu mesmo apascentarei as minhas ovelhas',
    texto:
        'Diante dos pastores infiéis que exploraram o rebanho, Deus promete cuidar pessoalmente das suas ovelhas: procurar a perdida, reconduzir a desgarrada, ligar a ferida e fortalecer a fraca. A promessa cumpre-se em Cristo, o Bom Pastor que conhece as suas ovelhas e dá a vida por elas. O texto também julga quem exerce autoridade na Igreja e na sociedade: governar é servir, proteger os fracos e prestar contas a Deus pelo rebanho confiado.',
  ),
  ComentarioVersiculo(
    livro: 'EZK',
    capitulo: 36,
    inicio: 25,
    fim: 27,
    titulo: 'Coração novo',
    texto:
        'O Senhor promete aspergir água pura sobre o seu povo, dar-lhe um coração novo e infundir nele o seu Espírito, tirando o coração de pedra. É a grande profecia da renovação interior, que a Igreja reconhece cumprida no Batismo e na vida da graça. Deus não se contenta com uma reforma exterior: quer transformar a raiz dos desejos, para que a obediência nasça do amor. Quem recebe o Espírito aprende a andar nos caminhos do Senhor com liberdade de filho.',
  ),
  ComentarioVersiculo(
    livro: 'EZK',
    capitulo: 37,
    inicio: 4,
    fim: 10,
    titulo: 'Os ossos secos revivem',
    texto:
        'Num vale cheio de ossos ressequidos, Ezequiel profetiza e vê tendões, carne e pele formarem-se, até que o espírito entra nos corpos e eles se levantam como um grande exército. A imagem anuncia, primeiro, a restauração de Israel após o exílio, quando tudo parecia perdido. A fé cristã lê também aqui um sinal da ressurreição dos mortos e da força do Espírito que vivifica. Para Deus, nenhuma situação é definitiva demais: ele faz brotar vida onde só havia sepultura.',
  ),
  ComentarioVersiculo(
    livro: 'EZK',
    capitulo: 37,
    inicio: 12,
    fim: 14,
    titulo: 'Abrirei os vossos sepulcros',
    texto:
        'O Senhor promete abrir os sepulcros do seu povo, fazê-lo sair deles e pôr nele o seu Espírito, para que viva e reconheça quem o salvou. No contexto, trata-se do regresso do exílio, descrito como uma verdadeira ressurreição nacional. A Igreja, porém, sempre viu nestas palavras um anúncio mais profundo da ressurreição final, realizada em Cristo e prometida aos que nele creem. A esperança cristã não é um desejo vago: apoia-se na palavra fiel de Deus que cumpre o que promete.',
  ),
  ComentarioVersiculo(
    livro: 'EZK',
    capitulo: 47,
    inicio: 1,
    fim: 9,
    titulo: 'O rio que sai do templo',
    texto:
        'Da soleira do templo novo brota um rio que cresce sem afluentes, desce ao vale e torna saudáveis até as águas do mar Morto, fazendo viver tudo por onde passa. É imagem da graça de Deus que se derrama a partir da sua presença e renova a criação inteira. A tradição cristã liga este rio às águas do Batismo e ao rio da vida do Apocalipse. Onde Deus habita, a esterilidade cede lugar à fecundidade e à vida abundante.',
  ),
  ComentarioVersiculo(
    livro: 'DAG',
    capitulo: 1,
    inicio: 8,
    fim: 16,
    titulo: 'Fidelidade na corte estrangeira',
    texto:
        'Jovem deportado para a Babilônia, Daniel decide no coração não se contaminar com a comida do rei e pede, com respeito e firmeza, um regime simples de legumes e água. Deus abençoa a sua fidelidade e a dos companheiros, que aparecem mais saudáveis e sábios que os demais. O episódio ensina que é possível viver num ambiente estranho à fé sem renunciar às próprias convicções. A coerência serena, sem arrogância, costuma abrir portas que a imposição não abre.',
  ),
  ComentarioVersiculo(
    livro: 'DAG',
    capitulo: 2,
    inicio: 44,
    fim: 45,
    titulo: 'O reino que não passará',
    texto:
        'Ao interpretar o sonho da estátua, Daniel anuncia que o Deus do céu suscitará um reino que jamais será destruído e que esmagará os impérios humanos, permanecendo para sempre. A pedra cortada sem mão de homem aponta, na leitura cristã, para Cristo e para o Reino que ele inaugura. Os poderes deste mundo sucedem-se e caem, mas o desígnio de Deus avança com segurança. Esta certeza sustenta os crentes em tempos de instabilidade: a última palavra da história pertence ao Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'DAG',
    capitulo: 3,
    inicio: 16,
    fim: 18,
    titulo: 'Mesmo que ele não nos livre',
    texto:
        'Diante da ameaça da fornalha, os três jovens confessam que Deus pode livrá-los, mas acrescentam: mesmo que não o faça, não adorarão a estátua do rei. É uma das mais belas profissões de fé da Escritura, porque confia em Deus sem lhe impor condições. A fé madura não é uma troca de favores, e sim adesão fiel na alegria e na prova. Os mártires de todos os séculos aprenderam aqui a preferir a verdade à própria vida.',
  ),
  ComentarioVersiculo(
    livro: 'DAG',
    capitulo: 5,
    inicio: 25,
    fim: 28,
    titulo: 'Pesado na balança',
    texto:
        'Durante o banquete sacrílego de Baltasar, uma mão escreve na parede palavras que Daniel interpreta: o reino foi contado, pesado na balança e achado em falta, e será entregue a outros. O episódio adverte contra o orgulho que profana o que é santo e vive como se não houvesse juízo. Deus pesa as obras humanas com justiça perfeita, e nenhuma grandeza terrena escapa ao seu olhar. A sabedoria está em viver cada dia como quem prestará contas ao Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'DAG',
    capitulo: 6,
    inicio: 22,
    fim: 23,
    titulo: 'Deus fechou a boca dos leões',
    texto:
        'Lançado na cova por causa da sua oração fiel, Daniel é protegido pelo anjo de Deus, que fecha a boca dos leões, e sai ileso porque confiou no seu Senhor. O rei pagão reconhece então a inocência do profeta e a grandeza do Deus vivo. A cena tornou-se imagem clássica da providência que guarda os justos no meio do perigo. Nem sempre Deus livra da prova, mas nunca abandona quem nele confia, e a fidelidade silenciosa acaba por dar testemunho diante de todos.',
  ),
  ComentarioVersiculo(
    livro: 'DAG',
    capitulo: 7,
    inicio: 13,
    fim: 14,
    titulo: 'O Filho do Homem',
    texto:
        'Na visão noturna, Daniel contempla alguém como um filho de homem que vem com as nuvens do céu e recebe do Ancião de dias domínio, honra e um reino eterno, servido por todos os povos. Jesus assumirá para si este título, Filho do Homem, unindo a humildade da sua condição humana à glória do juiz e rei universal. O reino de Cristo não se impõe pela violência dos impérios, mas pela verdade e pelo amor que servem até ao fim.',
  ),
  ComentarioVersiculo(
    livro: 'DAG',
    capitulo: 9,
    inicio: 24,
    fim: 27,
    titulo: 'As setenta semanas',
    texto:
        'Em resposta à oração penitente de Daniel, o anjo Gabriel anuncia um tempo determinado para pôr fim à transgressão, expiar a iniquidade e trazer a justiça eterna, com a vinda de um Ungido. A tradição cristã leu tradicionalmente esta profecia em chave messiânica, vendo nela um anúncio do tempo de Cristo e da sua obra redentora. Os números pedem leitura sóbria, sem cálculos curiosos: o centro da mensagem é que Deus conduz a história e cumpre, no seu tempo, a salvação prometida.',
  ),
  ComentarioVersiculo(
    livro: 'DAG',
    capitulo: 12,
    inicio: 2,
    fim: 3,
    titulo: 'Muitos despertarão do pó',
    texto:
        'No fim do livro, Daniel recebe a promessa de que muitos dos que dormem no pó da terra despertarão, uns para a vida eterna e outros para a vergonha, enquanto os sábios brilharão como o firmamento. É um dos textos mais claros do Antigo Testamento sobre a ressurreição dos mortos e o juízo final. A fé cristã recebe esta esperança e a vê confirmada na ressurreição de Cristo, primícia dos que dormem. Viver na justiça é preparar-se para esse amanhecer definitivo.',
  ),
  ComentarioVersiculo(
    livro: 'HOS',
    capitulo: 6,
    inicio: 6,
    fim: 6,
    titulo: 'Misericórdia quero',
    texto:
        'O Senhor declara querer misericórdia e não sacrifício, conhecimento de Deus mais do que holocaustos. Jesus citará esta palavra duas vezes, para ensinar que o culto sem amor ao próximo se torna vazio e até ofensivo. Deus não rejeita a liturgia, mas exige que ela nasça de um coração convertido e se traduza em obras de compaixão. Conhecer a Deus, na linguagem bíblica, é amá-lo e viver segundo a sua vontade, sobretudo no cuidado pelos mais fracos.',
  ),
  ComentarioVersiculo(
    livro: 'HOS',
    capitulo: 11,
    inicio: 1,
    fim: 4,
    titulo: 'Com laços de amor os atraí',
    texto:
        'Deus recorda Israel criança, chamado do Egito, ensinado a andar, curado e atraído com laços de amor e cordas de ternura, como quem ergue um menino ao rosto. O evangelista Mateus aplicará o chamado do Egito a Jesus, novo Israel que recapitula a história do povo. O texto revela um Deus Pai de coração comovido, que não desiste dos filhos mesmo quando eles se afastam. A memória do amor recebido é o melhor remédio contra a ingratidão e o esquecimento espiritual.',
  ),
  ComentarioVersiculo(
    livro: 'JOL',
    capitulo: 1,
    inicio: 13,
    fim: 14,
    titulo: 'Um jejum santo',
    texto:
        'Diante da devastação causada pelos gafanhotos, Joel convoca sacerdotes e povo a vestir luto, jejuar e clamar ao Senhor em assembleia solene. A calamidade é lida como chamado à penitência, e não apenas como azar a lamentar. A Igreja conserva esta sabedoria nas suas liturgias de súplica e nos tempos de jejum e conversão. Quando a comunidade reconhece a sua fragilidade e se volta unida para Deus, a crise torna-se ocasião de graça e de recomeço.',
  ),
  ComentarioVersiculo(
    livro: 'JOL',
    capitulo: 2,
    inicio: 12,
    fim: 13,
    titulo: 'Rasgai o coração',
    texto:
        '«Convertei-vos a mim de todo o coração, com jejum, choro e luto; rasgai o coração e não as vestes», proclama o Senhor por Joel, porque ele é clemente, misericordioso e tardio em irar-se. A Igreja proclama este texto na Quarta-feira de Cinzas, no início da Quaresma, como programa de conversão verdadeira. Deus não se contenta com gestos exteriores: quer a mudança interior que depois se exprime em obras. E quem se volta para ele descobre sempre um Pai pronto a perdoar.',
  ),
  ComentarioVersiculo(
    livro: 'AMO',
    capitulo: 5,
    inicio: 21,
    fim: 24,
    titulo: 'Corra a justiça como um rio',
    texto:
        'Amós denuncia um culto solene que convive com a opressão dos pobres: Deus rejeita festas, ofertas e cânticos quando falta a justiça, e pede que o direito corra como as águas e a justiça como um rio perene. A religião verdadeira não separa adoração e vida social, porque o mesmo Deus que recebe o louvor defende o órfão, a viúva e o estrangeiro. Sem justiça e caridade concretas, a piedade torna-se ruído; com elas, o culto agrada ao Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'AMO',
    capitulo: 9,
    inicio: 11,
    fim: 12,
    titulo: 'A tenda de Davi reerguida',
    texto:
        'Depois de tantas palavras de juízo, Amós termina com uma promessa: Deus reerguerá a tenda caída de Davi, reparará as suas brechas e a levantará como nos dias antigos. Os apóstolos citarão esta profecia no concílio de Jerusalém para mostrar que a entrada dos gentios na Igreja estava anunciada nas Escrituras. A restauração do reino davídico cumpre-se em Cristo, filho de Davi, que reúne judeus e pagãos num só povo. Deus sabe reconstruir o que o pecado arruinou.',
  ),
  ComentarioVersiculo(
    livro: 'OBA',
    capitulo: 1,
    inicio: 3,
    fim: 4,
    titulo: 'A soberba de Edom',
    texto:
        'Abdias anuncia o juízo sobre Edom, que se julgava inexpugnável nas fendas das rochas e dizia no coração: quem me derrubará? O Senhor responde que, mesmo voando alto como a águia e pondo o ninho entre as estrelas, de lá será precipitado. A palavra condena toda a soberba que se apoia na própria segurança e despreza o irmão em desgraça. A humildade reconhece que tudo é dom, e que só Deus é refúgio verdadeiramente seguro para a vida humana.',
  ),
  ComentarioVersiculo(
    livro: 'OBA',
    capitulo: 1,
    inicio: 21,
    fim: 21,
    titulo: 'O reino será do Senhor',
    texto:
        'O pequeno livro de Abdias termina com uma afirmação solene: salvadores subirão ao monte Sião e o reino será do Senhor. Depois do juízo sobre a violência de Edom contra o irmão Jacó, a última palavra não é a vingança humana, mas a soberania de Deus que restabelece a justiça. A esperança cristã reconhece aqui um anúncio do Reino de Cristo, que vencerá definitivamente o mal. Consola saber que a história não termina nas mãos dos violentos, mas nas mãos de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'JON',
    capitulo: 3,
    inicio: 5,
    fim: 10,
    titulo: 'Nínive se converte',
    texto:
        'À pregação de Jonas, os ninivitas creem em Deus, proclamam jejum, vestem-se de saco e o próprio rei desce do trono para fazer penitência, afastando-se da violência. Vendo a conversão sincera, Deus revoga o castigo anunciado, porque o seu desejo é salvar e não destruir. O episódio mostra que nenhum povo está fora do alcance da misericórdia, nem mesmo a capital inimiga de Israel. Jesus apresentará os ninivitas como exemplo de penitência para a sua própria geração.',
  ),
  ComentarioVersiculo(
    livro: 'JON',
    capitulo: 4,
    inicio: 10,
    fim: 11,
    titulo: 'Não hei de ter compaixão?',
    texto:
        'Jonas irrita-se porque Deus perdoou Nínive e entristece-se pela planta que secou, mas não se comove com uma cidade inteira de pessoas e animais. O Senhor corrige o profeta com uma pergunta que encerra o livro e interpela cada leitor: se Jonas teve pena de uma planta, não terá Deus compaixão de tantos homens? A misericórdia divina é mais larga que os nossos ressentimentos e fronteiras. Aprender a alegrar-se com a salvação dos outros é sinal de coração convertido.',
  ),
  ComentarioVersiculo(
    livro: 'MIC',
    capitulo: 5,
    inicio: 1,
    fim: 4,
    titulo: 'Belém, de ti sairá o pastor',
    texto:
        'Miqueias anuncia que de Belém Efrata, pequena entre as aldeias de Judá, sairá aquele que há de reinar em Israel, cujas origens remontam aos dias antigos, e que apascentará o rebanho na força do Senhor. Os escribas citarão esta profecia a Herodes para indicar onde nasceria o Cristo, e o evangelho confirma o seu cumprimento no nascimento de Jesus. Deus escolhe a pequenez de Belém para confundir a grandeza humana: o Salvador vem como pastor humilde, e a sua paz alcança os confins da terra.',
  ),
  ComentarioVersiculo(
    livro: 'MIC',
    capitulo: 6,
    inicio: 8,
    fim: 8,
    titulo: 'Praticar a justiça e amar a misericórdia',
    texto:
        'À pergunta sobre o que Deus espera, Miqueias responde com um resumo luminoso da vida religiosa: praticar a justiça, amar a misericórdia e andar humildemente com o teu Deus. Não se trata de multiplicar ofertas para comprar o favor divino, mas de uma existência inteira orientada pelo bem e pela humildade. Justiça sem misericórdia endurece; misericórdia sem justiça dissolve-se; ambas, vividas diante de Deus, formam o discípulo. É um programa simples de memorizar e exigente de cumprir todos os dias.',
  ),
  ComentarioVersiculo(
    livro: 'NAM',
    capitulo: 1,
    inicio: 2,
    fim: 3,
    titulo: 'Lento para a ira',
    texto:
        'Naum descreve o Senhor como Deus zeloso e vingador contra os adversários, mas ao mesmo tempo lento para a ira e grande em poder, que não deixa impune o culpado. As duas faces pertencem ao mesmo Deus santo: a sua paciência é real e longa, mas a injustiça obstinada não terá a última palavra. Para os oprimidos, isto é consolo; para quem pratica o mal, é aviso sério de conversão enquanto há tempo. A misericórdia de Deus nunca é cumplicidade com o pecado.',
  ),
  ComentarioVersiculo(
    livro: 'NAM',
    capitulo: 1,
    inicio: 7,
    fim: 7,
    titulo: 'Refúgio no dia da angústia',
    texto:
        'No meio de um oráculo contra Nínive, Naum proclama que o Senhor é bom, fortaleza no dia da angústia, e conhece os que nele se refugiam. Deus não é indiferente ao sofrimento dos oprimidos: ele vê, conhece pelo nome e protege quem confia. A mesma justiça que derruba o império violento consola as suas vítimas e lhes devolve a esperança. Em qualquer tribulação, o crente pode repetir esta palavra com confiança, certo de que o Senhor conhece os seus e não os abandona.',
  ),
  ComentarioVersiculo(
    livro: 'HAB',
    capitulo: 2,
    inicio: 4,
    fim: 4,
    titulo: 'O justo viverá pela fé',
    texto:
        'Em contraste com o orgulhoso de alma inchada, Habacuc proclama que o justo viverá pela sua fé, isto é, pela fidelidade confiante em Deus mesmo quando a justiça parece tardar. São Paulo citará esta frase como chave da vida cristã: somos justificados pela fé em Cristo e por ela perseveramos. A fé não é otimismo superficial, mas apoio firme na palavra de Deus no meio da escuridão. Quem crê aprende a esperar o tempo do Senhor sem desistir do bem.',
  ),
  ComentarioVersiculo(
    livro: 'HAB',
    capitulo: 3,
    inicio: 17,
    fim: 19,
    titulo: 'Alegrar-me-ei no Senhor',
    texto:
        'Mesmo que a figueira não floresça, falte o fruto da videira e os campos nada produzam, Habacuc decide alegrar-se no Senhor e exultar no Deus da sua salvação, que lhe dá pés como os da corça. É a alegria da fé madura, que não depende das circunstâncias nem da prosperidade visível. O profeta não nega a escassez, mas coloca a sua confiança acima dela. Este cântico ensina os cristãos a louvar também na provação, certos de que Deus permanece e basta.',
  ),
  ComentarioVersiculo(
    livro: 'ZEP',
    capitulo: 2,
    inicio: 3,
    fim: 3,
    titulo: 'Buscai o Senhor, humildes da terra',
    texto:
        'Sofonias convoca os humildes da terra, que cumprem os preceitos do Senhor, a buscar a justiça e a humildade, para encontrarem abrigo no dia da ira. A salvação não pertence aos poderosos autossuficientes, mas ao resto humilde que confia em Deus e pratica o bem. Jesus proclamará bem-aventurados os pobres de espírito e os mansos, na mesma linha desta profecia. A humildade não é fraqueza: é a verdade sobre nós mesmos diante de Deus, que abre espaço para a sua graça agir.',
  ),
  ComentarioVersiculo(
    livro: 'ZEP',
    capitulo: 3,
    inicio: 17,
    fim: 17,
    titulo: 'Ele se alegrará por ti',
    texto:
        'Sofonias anuncia que o Senhor, Deus poderoso no meio do seu povo, salvará, exultará de alegria por ele, renovará o seu amor e se alegrará com cânticos. É uma das imagens mais ternas da Escritura: Deus não apenas perdoa, mas celebra a salvação dos seus filhos como numa festa. A tradição cristã contempla aqui o amor do Pai revelado em Cristo, que faz festa pelo filho que volta. Saber-se amado assim cura o medo e devolve a coragem de recomeçar.',
  ),
  ComentarioVersiculo(
    livro: 'HAG',
    capitulo: 1,
    inicio: 5,
    fim: 8,
    titulo: 'Considerai os vossos caminhos',
    texto:
        'Ageu interpela os regressados do exílio que construíam as próprias casas enquanto a casa de Deus permanecia em ruínas, e convida-os a considerar os seus caminhos e a subir ao monte para reedificar o templo. O profeta liga a esterilidade dos esforços humanos à desordem das prioridades: quando Deus fica para depois, tudo o resto perde sentido. A palavra continua atual para quem adia a vida espiritual em nome de urgências menores. Pôr Deus em primeiro lugar ordena e fecunda todo o resto.',
  ),
  ComentarioVersiculo(
    livro: 'HAG',
    capitulo: 2,
    inicio: 9,
    fim: 9,
    titulo: 'A glória da casa futura',
    texto:
        'Aos que desanimavam comparando o templo reconstruído com a glória do antigo, Ageu promete que a glória da casa futura será maior que a da primeira, e que ali Deus dará a paz. A tradição cristã vê o cumprimento pleno desta promessa em Cristo, presença definitiva de Deus entre os homens, maior que qualquer templo de pedra. Também as nossas obras modestas, feitas com fidelidade, participam de uma glória que ainda não vemos. Deus não despreza os começos pequenos de quem o serve.',
  ),
  ComentarioVersiculo(
    livro: 'ZEC',
    capitulo: 9,
    inicio: 9,
    fim: 9,
    titulo: 'O rei humilde sobre um jumentinho',
    texto:
        'Zacarias convida a filha de Sião a exultar, porque o seu rei vem justo e salvador, humilde e montado num jumentinho, filho de jumenta. Os evangelhos reconhecem o cumprimento desta profecia na entrada de Jesus em Jerusalém, aclamado pela multidão com ramos e hosanas. O Messias não entra como conquistador violento, mas como rei manso que traz a paz e desarma os carros de guerra. Segui-lo é aprender a sua mansidão e a sua forma de reinar servindo.',
  ),
  ComentarioVersiculo(
    livro: 'ZEC',
    capitulo: 12,
    inicio: 10,
    fim: 10,
    titulo: 'Olharão para aquele que traspassaram',
    texto:
        'Zacarias anuncia que Deus derramará sobre a casa de Davi um espírito de graça e de súplica, e olharão para aquele que traspassaram, chorando por ele como por um filho único. São João cita esta palavra diante de Cristo crucificado, cujo lado foi aberto pela lança. A contemplação do Crucificado, com arrependimento e amor, é fonte de conversão e de vida nova para a Igreja. Quem olha para a cruz com fé descobre ao mesmo tempo a gravidade do pecado e a imensidão do amor que o vence.',
  ),
  ComentarioVersiculo(
    livro: 'MAL',
    capitulo: 1,
    inicio: 11,
    fim: 11,
    titulo: 'Uma oferta pura',
    texto:
        'Malaquias anuncia que, do nascer ao pôr do sol, o nome do Senhor será grande entre as nações e em todo o lugar se oferecerá incenso e uma oferta pura. A leitura tradicional da Igreja viu aqui, com sobriedade, um anúncio do culto universal da nova aliança, centrado no sacrifício de Cristo celebrado entre os povos. Deus não se deixa encerrar num só lugar nem num só povo: o seu desígnio é reunir todas as nações na adoração verdadeira, em espírito e verdade.',
  ),
  ComentarioVersiculo(
    livro: 'MAL',
    capitulo: 3,
    inicio: 1,
    fim: 1,
    titulo: 'Eis que envio o meu mensageiro',
    texto:
        'O Senhor anuncia que enviará o seu mensageiro para preparar o caminho diante dele, e que o Senhor a quem buscam virá de repente ao seu templo. Jesus aplicará esta palavra a João Batista, o precursor que preparou os corações para a vinda do Messias com o batismo de penitência. Deus costuma preparar as suas grandes obras com tempos de conversão e de espera vigilante. Também cada Advento, a Igreja escuta este anúncio e dispõe o coração para acolher o Senhor que vem.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 1,
    inicio: 18,
    fim: 25,
    titulo: 'Deus conosco',
    texto:
        'Mateus mostra que Jesus nasce por obra do Espírito Santo e '
        'recebe o nome que significa Deus salva, cumprindo a promessa '
        'do Emanuel, Deus conosco. José, justo e obediente, acolhe '
        'Maria e o Menino sem compreender tudo. A fé começa assim: '
        'confiar na palavra de Deus e fazer espaço para Cristo na '
        'própria casa.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 2,
    inicio: 1,
    fim: 12,
    titulo: 'A estrela dos magos',
    texto:
        'Os magos vêm de longe guiados por uma estrela e encontram '
        'o Rei não num palácio, mas numa casa simples, com Maria. '
        'Oferecem ouro, incenso e mirra e voltam por outro caminho. '
        'Quem encontra Cristo de verdade não volta igual: muda a '
        'rota, os planos e o coração, e aprende a adorar antes de '
        'pedir.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 3,
    inicio: 13,
    fim: 17,
    titulo: 'O Filho amado',
    texto:
        'Jesus entra nas águas do Jordão e se mistura aos pecadores, '
        'embora não tenha pecado. O céu se abre, o Espírito desce '
        'como pomba e o Pai o declara Filho amado. No batismo '
        'recebemos essa mesma filiação: somos filhos no Filho, '
        'amados antes de qualquer mérito, chamados a viver dessa '
        'graça.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 4,
    inicio: 1,
    fim: 11,
    titulo: 'Vencer a tentação',
    texto:
        'No deserto, Jesus enfrenta as tentações do pão fácil, do '
        'espetáculo e do poder, e responde sempre com a Escritura. '
        'Ele não usa Deus para si, mas confia no Pai. A tentação '
        'costuma propor atalhos; a palavra de Deus, guardada no '
        'coração, ensina a esperar, a servir e a adorar somente '
        'ao Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 4,
    inicio: 18,
    fim: 22,
    titulo: 'Seguir sem demora',
    texto:
        'Junto ao mar da Galileia, Jesus chama Simão, André, Tiago '
        'e João no meio do trabalho, e eles deixam redes e barco '
        'para segui-lo. O chamado não espera o momento perfeito. '
        'Cristo entra na vida comum e faz pescadores de homens: '
        'quem o segue aprende a pescar pessoas para a vida, com '
        'paciência e amor.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 5,
    inicio: 1,
    fim: 12,
    titulo: 'As bem-aventuranças',
    texto:
        'No monte, Jesus declara felizes os pobres de espírito, os '
        'que choram, os mansos, os misericordiosos e os '
        'perseguidos por causa da justiça. É o retrato dele mesmo '
        'e o caminho do Reino. A felicidade cristã não é ausência '
        'de dor, mas a certeza de que Deus está do lado de quem '
        'ama e espera.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 5,
    inicio: 13,
    fim: 16,
    titulo: 'Sal e luz',
    texto:
        'Jesus chama os discípulos de sal da terra e luz do mundo. '
        'O sal dá sabor e conserva; a luz não se esconde, mas '
        'ilumina a casa inteira. A fé não é enfeite privado: '
        'aparece nas obras boas, feitas sem vaidade, para que os '
        'outros vejam e glorifiquem não a nós, mas ao Pai que '
        'está nos céus.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 5,
    inicio: 21,
    fim: 26,
    titulo: 'Reconciliar primeiro',
    texto:
        'Jesus leva o mandamento de não matar até a raiz: a ira, '
        'o insulto e o desprezo já ferem o irmão. Por isso, antes '
        'de apresentar a oferta no altar, é preciso reconciliar-se. '
        'Deus não quer um culto que conviva com o rancor. Pedir '
        'perdão e perdoar depressa é parte verdadeira da oração.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 5,
    inicio: 38,
    fim: 48,
    titulo: 'Amar os inimigos',
    texto:
        'Contra a lei da vingança, Jesus propõe oferecer a outra '
        'face, caminhar a segunda milha e amar até os inimigos, '
        'rezando por quem persegue. Assim somos filhos do Pai, '
        'que faz o sol nascer sobre bons e maus. Amar só quem nos '
        'ama é pouco; o amor cristão vence o mal com o bem.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 6,
    inicio: 5,
    fim: 15,
    titulo: 'O Pai nosso',
    texto:
        'Jesus ensina a rezar sem exibição, na intimidade com o '
        'Pai que vê no segredo. O Pai nosso põe primeiro o nome, '
        'o Reino e a vontade de Deus, e depois o pão, o perdão e '
        'a libertação do mal. Quem reza assim aprende a desejar '
        'o que Deus deseja e a perdoar como foi perdoado.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 6,
    inicio: 19,
    fim: 24,
    titulo: 'Onde está o tesouro',
    texto:
        'Tesouros da terra enferrujam e podem ser roubados; o '
        'tesouro do céu permanece. Onde está o tesouro, aí estará '
        'também o coração, e ninguém pode servir a Deus e ao '
        'dinheiro. Jesus não condena os bens, mas a escravidão a '
        'eles. Generosidade e desapego mantêm o olho luminoso e o '
        'coração livre.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 6,
    inicio: 25,
    fim: 34,
    titulo: 'Confiar na providência',
    texto:
        'Jesus convida a olhar os pássaros do céu e os lírios do '
        'campo: o Pai cuida deles e cuidará muito mais de nós. '
        'A ansiedade não acrescenta um dia à vida. Buscar primeiro '
        'o Reino e a sua justiça ordena as preocupações: trabalhar '
        'com responsabilidade, sem deixar que o medo do amanhã '
        'roube o hoje.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 7,
    inicio: 7,
    fim: 11,
    titulo: 'Pedir com confiança',
    texto:
        'Pedi e recebereis, buscai e achareis, batei e abrir-se-vos-á: '
        'Jesus garante que o Pai dá coisas boas a quem lhe pede, '
        'como um pai que não entrega pedra a quem pede pão. A '
        'oração perseverante não força Deus; ela alarga o coração '
        'para reconhecer e acolher o dom que ele prepara.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 7,
    inicio: 21,
    fim: 27,
    titulo: 'A casa sobre a rocha',
    texto:
        'Não basta dizer Senhor, Senhor; é preciso fazer a vontade '
        'do Pai. Quem ouve as palavras de Jesus e as pratica é '
        'como quem constrói sobre a rocha: vêm chuva, rios e '
        'ventos, e a casa permanece. A fé se prova na obediência '
        'diária, sobretudo nas pequenas escolhas que ninguém vê.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 8,
    inicio: 5,
    fim: 13,
    titulo: 'A fé do centurião',
    texto:
        'Um oficial romano pede por seu servo doente e confessa '
        'que não é digno de receber Jesus em casa: basta uma '
        'palavra. Jesus se admira dessa fé, maior que a encontrada '
        'em Israel, e cura à distância. A Igreja repete essas '
        'palavras antes da comunhão: humildade e confiança abrem '
        'a porta à graça.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 9,
    inicio: 9,
    fim: 13,
    titulo: 'Chamado de Mateus',
    texto:
        'Jesus vê Mateus sentado na coletoria de impostos e diz '
        'apenas: segue-me. Ele se levanta e o segue, e logo Jesus '
        'come com publicanos e pecadores. Aos que criticam, '
        'responde que veio chamar não os justos, mas os pecadores, '
        'e que Deus quer misericórdia, não sacrifício. Ninguém '
        'está fora do alcance desse chamado.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 11,
    inicio: 25,
    fim: 30,
    titulo: 'Vinde a mim',
    texto:
        'Jesus louva o Pai porque revela os mistérios do Reino aos '
        'pequeninos e convida os cansados e sobrecarregados a ir '
        'a ele para encontrar descanso. Seu jugo é suave e seu '
        'fardo é leve, porque ele é manso e humilde de coração. '
        'Aprender com Jesus é trocar o peso da autossuficiência '
        'pela confiança filial.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 13,
    inicio: 3,
    fim: 9,
    titulo: 'O semeador',
    texto:
        'A semente é a palavra do Reino, lançada com generosidade '
        'em toda parte: caminho, pedras, espinhos e terra boa. O '
        'fruto depende do terreno que a acolhe. Jesus não desiste '
        'de semear; cabe a nós preparar o coração, tirar as pedras '
        'e os espinhos das distrações, para que a palavra crie '
        'raiz e dê fruto.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 13,
    inicio: 24,
    fim: 30,
    titulo: 'Trigo e joio',
    texto:
        'No campo do Reino crescem juntos trigo e joio, e o dono '
        'manda esperar a colheita para não arrancar o trigo junto. '
        'Deus é paciente e não julga antes do tempo; a separação '
        'final pertence a ele. A nós cabe crescer como trigo bom, '
        'sem escândalo nem pressa de condenar, confiando na '
        'justiça e na misericórdia do Pai.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 13,
    inicio: 44,
    fim: 46,
    titulo: 'O tesouro escondido',
    texto:
        'Um homem encontra um tesouro escondido no campo e, cheio '
        'de alegria, vende tudo para comprar aquele campo; o '
        'mercador faz o mesmo pela pérola preciosa. O Reino vale '
        'mais que tudo e não se compra com tristeza, mas com '
        'alegria. Quem descobre Cristo percebe que deixar o resto '
        'não é perda, é ganho.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 14,
    inicio: 22,
    fim: 33,
    titulo: 'Jesus sobre as águas',
    texto:
        'De madrugada, Jesus vem ao encontro dos discípulos '
        'caminhando sobre o mar agitado e diz: coragem, sou eu, '
        'não tenhais medo. Pedro caminha sobre as águas enquanto '
        'olha para ele; ao duvidar, começa a afundar e é segurado '
        'pela mão do Senhor. Nas tempestades, a fé é manter os '
        'olhos em Cristo e clamar por socorro.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 15,
    inicio: 21,
    fim: 28,
    titulo: 'A fé da cananeia',
    texto:
        'Uma mulher estrangeira insiste pela filha atormentada e, '
        'mesmo diante do silêncio e de respostas duras, não '
        'desiste: até os cachorrinhos comem das migalhas da mesa. '
        'Jesus elogia sua grande fé e cura a menina. A oração '
        'humilde e perseverante atravessa fronteiras e alcança a '
        'misericórdia de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 16,
    inicio: 13,
    fim: 20,
    titulo: 'Tu és o Cristo',
    texto:
        'Em Cesareia de Filipe, Pedro confessa: tu és o Cristo, o '
        'Filho do Deus vivo. Jesus o chama pedra e promete edificar '
        'sobre ele a sua Igreja, entregando-lhe as chaves do Reino. '
        'A fé da Igreja nasce dessa confissão: Jesus não é apenas '
        'um mestre entre outros, mas o Messias e Senhor da vida.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 16,
    inicio: 24,
    fim: 28,
    titulo: 'Tomar a cruz',
    texto:
        'Quem quiser seguir Jesus deve renunciar a si mesmo, tomar '
        'a sua cruz e segui-lo. Quem guarda a própria vida a '
        'perde; quem a perde por Cristo a encontra. Não se trata '
        'de buscar sofrimento, mas de amar até o fim, sem colocar '
        'nada acima dele, nem mesmo a própria segurança.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 17,
    inicio: 1,
    fim: 9,
    titulo: 'A transfiguração',
    texto:
        'No monte alto, o rosto de Jesus brilha como o sol e suas '
        'roupas ficam brancas como a luz, diante de Moisés e '
        'Elias. A voz do Pai manda: este é meu Filho amado, '
        'escutai-o. A glória antecipa a ressurreição e fortalece '
        'os discípulos para a cruz. Escutar Jesus é o caminho da '
        'vida nova.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 18,
    inicio: 1,
    fim: 5,
    titulo: 'Como as crianças',
    texto:
        'À pergunta sobre quem é o maior no Reino, Jesus coloca '
        'uma criança no meio e diz que é preciso converter-se e '
        'tornar-se como ela. Grandeza, para Deus, é humildade, '
        'confiança e pequenez sem cálculo. Quem acolhe um '
        'pequenino em nome de Jesus acolhe o próprio Jesus.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 18,
    inicio: 21,
    fim: 35,
    titulo: 'Perdoar sem medida',
    texto:
        'Pedro pergunta quantas vezes deve perdoar, e Jesus '
        'responde: setenta vezes sete, ou seja, sempre. A parábola '
        'do servo perdoado de uma dívida imensa, que depois não '
        'perdoa uma dívida pequena, mostra o escândalo de receber '
        'misericórdia sem misericordiar. Quem foi perdoado por Deus '
        'aprende a perdoar de coração.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 19,
    inicio: 16,
    fim: 26,
    titulo: 'O jovem rico',
    texto:
        'Um jovem rico cumpre os mandamentos, mas se afasta triste '
        'quando Jesus lhe pede vender os bens, dar aos pobres e '
        'segui-lo. É mais fácil um camelo passar pelo buraco da '
        'agulha do que um rico entrar no Reino, mas para Deus '
        'tudo é possível. O apego fecha o coração; a graça pode '
        'abri-lo.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 20,
    inicio: 1,
    fim: 16,
    titulo: 'Os operários da vinha',
    texto:
        'O dono da vinha chama operários em horas diferentes e '
        'paga a todos o mesmo salário, provocando a murmuração dos '
        'primeiros. Deus não é injusto: cumpre o combinado e é '
        'generoso com os últimos. A parábola cura a inveja e '
        'ensina que a salvação é dom, não prêmio calculado pelo '
        'tempo de serviço.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 20,
    inicio: 25,
    fim: 28,
    titulo: 'Servir, não dominar',
    texto:
        'Enquanto os discípulos disputam os primeiros lugares, '
        'Jesus inverte a lógica do poder: entre vós não deve ser '
        'assim; quem quiser ser grande seja servo de todos. Ele '
        'mesmo veio não para ser servido, mas para servir e dar a '
        'vida em resgate por muitos. Autoridade cristã é serviço '
        'concreto e humilde.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 21,
    inicio: 1,
    fim: 11,
    titulo: 'Entrada em Jerusalém',
    texto:
        'Jesus entra em Jerusalém montado num jumentinho, aclamado '
        'pela multidão com ramos e hosanas ao Filho de Davi. É um '
        'Rei manso, que vem não com exércitos, mas para dar a '
        'vida. A mesma cidade que o aclama o verá na cruz dias '
        'depois. A fé verdadeira permanece fiel também na hora da '
        'provação.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 22,
    inicio: 34,
    fim: 40,
    titulo: 'O maior mandamento',
    texto:
        'Perguntado sobre o maior mandamento, Jesus resume toda a '
        'Lei e os Profetas: amar a Deus de todo o coração, de toda '
        'a alma e de todo o entendimento, e amar o próximo como a '
        'si mesmo. Não são dois amores rivais: quem ama a Deus de '
        'verdade aprende a amar o irmão.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 24,
    inicio: 36,
    fim: 44,
    titulo: 'Vigiar sempre',
    texto:
        'Ninguém sabe o dia nem a hora da vinda do Filho do Homem, '
        'nem os anjos, mas só o Pai. Como nos dias de Noé, a vida '
        'segue comum e a surpresa chega. Por isso Jesus manda '
        'vigiar e estar preparado. Vigilância cristã não é medo, '
        'mas viver cada dia em graça, fazendo o bem sem adiar.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 25,
    inicio: 1,
    fim: 13,
    titulo: 'As dez virgens',
    texto:
        'Dez virgens esperam o esposo com lâmpadas acesas; cinco '
        'levam óleo de reserva e cinco não. Quando o esposo tarda '
        'e chega à meia-noite, só as prudentes entram para a '
        'festa. O óleo é a fé viva, alimentada na oração e nas '
        'obras. Ninguém pode emprestar a própria preparação na '
        'hora decisiva.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 25,
    inicio: 31,
    fim: 46,
    titulo: 'O juízo final',
    texto:
        'O Filho do Homem separará as nações como o pastor separa '
        'ovelhas e cabritos, e o critério será o amor concreto: '
        'dar de comer, acolher, vestir, visitar. O que fizestes a '
        'um destes meus irmãos mais pequeninos, a mim o fizestes. '
        'Cristo se deixa encontrar nos pobres e sofredores de cada '
        'dia.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 26,
    inicio: 26,
    fim: 30,
    titulo: 'A última ceia',
    texto:
        'Na ceia, Jesus toma o pão e o cálice e diz: isto é o meu '
        'corpo, isto é o meu sangue da aliança, derramado para o '
        'perdão dos pecados. Nasce a Eucaristia, memorial vivo da '
        'sua entrega. Cada missa nos senta a essa mesa: recebemos '
        'Cristo e aprendemos a nos entregar pelos irmãos.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 26,
    inicio: 36,
    fim: 46,
    titulo: 'No Getsêmani',
    texto:
        'No Getsêmani, Jesus sente tristeza mortal e reza: meu Pai, '
        'se for possível, afasta de mim este cálice; contudo, não '
        'seja como eu quero, mas como tu queres. Os discípulos '
        'dormem, mas ele vela e se entrega. A oração na angústia '
        'não elimina a cruz; dá força para abraçá-la com o Pai.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 27,
    inicio: 45,
    fim: 54,
    titulo: 'A morte de Jesus',
    texto:
        'Do meio-dia às três da tarde, trevas cobrem a terra e '
        'Jesus clama o abandono do salmo, entregando o espírito. '
        'O véu do templo se rasga, a terra treme e o centurião '
        'confessa: verdadeiramente este era Filho de Deus. Na cruz, '
        'Deus se revela no amor que se entrega até o fim por nós.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 28,
    inicio: 1,
    fim: 10,
    titulo: 'Ele ressuscitou',
    texto:
        'Ao amanhecer do primeiro dia, as mulheres vão ao túmulo e '
        'ouvem do anjo: não está aqui, ressuscitou. Jesus mesmo '
        'vem ao encontro delas, e elas abraçam seus pés e o '
        'adoram. A ressurreição começa com medo e grande alegria, '
        'e com uma missão: ide anunciar aos irmãos que ele vive.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 28,
    inicio: 16,
    fim: 20,
    titulo: 'Ide e fazei discípulos',
    texto:
        'No monte da Galileia, o Ressuscitado envia os onze a '
        'fazer discípulos de todas as nações, batizando em nome do '
        'Pai, do Filho e do Espírito Santo e ensinando a guardar '
        'seus mandamentos. E promete: eu estou convosco todos os '
        'dias, até o fim do mundo. A missão nasce dessa presença.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 1,
    inicio: 1,
    fim: 8,
    titulo: 'Preparar o caminho',
    texto:
        'Marcos abre o evangelho com João Batista no deserto, '
        'anunciando um batismo de conversão para o perdão dos '
        'pecados e apontando para alguém maior, que batizará com '
        'o Espírito Santo. Toda a gente da Judeia acudia a ele. '
        'Preparar o caminho do Senhor começa por reconhecer o '
        'pecado e deixar Deus endireitar a vida.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 1,
    inicio: 9,
    fim: 13,
    titulo: 'Batismo e deserto',
    texto:
        'Jesus é batizado por João no Jordão, vê o céu rasgar-se e '
        'ouve a voz do Pai: tu és meu Filho amado. Logo o Espírito '
        'o conduz ao deserto, onde é tentado por Satanás entre as '
        'feras, servido pelos anjos. Filho amado e combatente: '
        'assim começa a missão, na graça e na luta.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 1,
    inicio: 14,
    fim: 20,
    titulo: 'O Reino está próximo',
    texto:
        'Depois da prisão de João, Jesus anuncia na Galileia: o '
        'tempo se cumpriu e o Reino de Deus está próximo; '
        'convertei-vos e crede no evangelho. Em seguida chama '
        'pescadores que deixam tudo para segui-lo. Conversão e fé '
        'andam juntas: mudar de vida porque Deus se aproximou em '
        'Cristo.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 1,
    inicio: 29,
    fim: 39,
    titulo: 'Curar e rezar',
    texto:
        'Em Cafarnaum, Jesus cura a sogra de Pedro e, ao cair da '
        'tarde, muitos doentes e endemoninhados. De madrugada, '
        'porém, retira-se para rezar em lugar deserto e depois '
        'parte para anunciar também nas aldeias vizinhas. Ação e '
        'oração se sustentam: quem serve sem rezar se esgota; quem '
        'reza é enviado a servir.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 2,
    inicio: 1,
    fim: 12,
    titulo: 'O paralítico perdoado',
    texto:
        'Quatro homens descem um paralítico pelo telhado até diante '
        'de Jesus, que primeiro lhe perdoa os pecados e depois o '
        'faz levantar-se e andar. A cura visível confirma a '
        'autoridade invisível de perdoar. A fé dos amigos carrega '
        'quem não consegue andar sozinho: a Igreja intercede e '
        'conduz os feridos a Cristo.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 2,
    inicio: 13,
    fim: 17,
    titulo: 'Médico dos pecadores',
    texto:
        'Jesus chama Levi, o cobrador de impostos, e come em sua '
        'casa com publicanos e pecadores, escandalizando os '
        'escribas. Responde que os sãos não precisam de médico, '
        'mas os doentes, e que veio chamar os pecadores. A mesa '
        'de Cristo é lugar de cura e conversão, não de exclusão.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 3,
    inicio: 13,
    fim: 19,
    titulo: 'Os Doze apóstolos',
    texto:
        'No monte, Jesus chama os que ele quis e constitui os '
        'Doze para ficarem com ele e serem enviados a pregar, com '
        'autoridade sobre os demônios. Antes da missão vem a '
        'companhia: estar com Jesus. Todo apostolado nasce dessa '
        'intimidade; quem não permanece com ele, anuncia a si '
        'mesmo em vez do evangelho.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 4,
    inicio: 35,
    fim: 41,
    titulo: 'A tempestade acalmada',
    texto:
        'Na travessia do lago, uma tempestade enche o barco de '
        'água enquanto Jesus dorme na popa. Acordado pelos '
        'discípulos apavorados, ele repreende o vento e o mar, e '
        'vem uma grande calmaria. Por que tendes medo? Ainda não '
        'tendes fé? Cristo está no barco da Igreja e da vida, '
        'mesmo quando parece dormir.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 5,
    inicio: 25,
    fim: 34,
    titulo: 'Tocar com fé',
    texto:
        'Uma mulher que sofria havia doze anos aproxima-se por '
        'trás na multidão e toca o manto de Jesus, certa de que '
        'ficará curada. Ele percebe a força que saiu dele e a '
        'chama de filha: a tua fé te salvou, vai em paz. Tocar '
        'Cristo com fé, também nos sacramentos, cura e devolve a '
        'dignidade.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 6,
    inicio: 30,
    fim: 44,
    titulo: 'Pão para a multidão',
    texto:
        'Diante de uma multidão como ovelhas sem pastor, Jesus '
        'ensina longamente e depois multiplica cinco pães e dois '
        'peixes para alimentar cinco mil homens, com doze cestos '
        'de sobras. Ele manda os discípulos dar de comer ao povo. '
        'O pouco entregue a Cristo, partilhado, torna-se '
        'abundância para todos.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 8,
    inicio: 27,
    fim: 35,
    titulo: 'Confessar e seguir',
    texto:
        'Pedro confessa que Jesus é o Cristo, mas rejeita o '
        'anúncio da paixão e é repreendido: tu não pensas como '
        'Deus, mas como os homens. Seguir o Messias inclui '
        'renunciar a si, tomar a cruz e perder a vida pelo '
        'evangelho para salvá-la. Fé sem cruz vira religião de '
        'conveniência.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 9,
    inicio: 2,
    fim: 10,
    titulo: 'Escutai o Filho',
    texto:
        'No monte, Jesus se transfigura diante de Pedro, Tiago e '
        'João, conversando com Moisés e Elias, e a nuvem traz a '
        'voz do Pai: este é meu Filho amado, escutai-o. Ao descer, '
        'ele anuncia a ressurreição dos mortos. A glória vista no '
        'monte sustenta o caminho da cruz e da escuta obediente.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 9,
    inicio: 33,
    fim: 37,
    titulo: 'O último de todos',
    texto:
        'Os discípulos discutem quem é o maior, e Jesus, sentado, '
        'ensina que quem quiser ser o primeiro seja o último e '
        'servo de todos. Abraça uma criança e diz que quem acolhe '
        'um pequenino em seu nome acolhe a ele e ao Pai. A '
        'grandeza cristã se mede pelo serviço aos menores.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 10,
    inicio: 13,
    fim: 16,
    titulo: 'Deixai vir as crianças',
    texto:
        'Trazem crianças a Jesus e os discípulos as repreendem, '
        'mas ele se indigna: deixai vir a mim as crianças, porque '
        'delas é o Reino de Deus. Quem não acolhe o Reino como '
        'uma criança não entrará nele. Depois as abraça e abençoa. '
        'A fé é confiança simples de filho nos braços do Pai.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 10,
    inicio: 17,
    fim: 27,
    titulo: 'Uma só coisa falta',
    texto:
        'Um homem corre, ajoelha-se e pergunta pela vida eterna; '
        'Jesus olha para ele com amor e pede que venda tudo, dê '
        'aos pobres e o siga. Ele se afasta triste, pois tinha '
        'muitos bens. Para os homens é impossível, mas para Deus '
        'tudo é possível: só a graça liberta o coração apegado.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 10,
    inicio: 35,
    fim: 45,
    titulo: 'O cálice e o serviço',
    texto:
        'Tiago e João pedem os lugares de honra no Reino, e Jesus '
        'fala do cálice que há de beber e do batismo que há de '
        'receber. Entre os discípulos, grande é quem serve, pois '
        'o Filho do Homem veio para servir e dar a vida em resgate '
        'por muitos. Ambição se cura com a cruz e o serviço.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 10,
    inicio: 46,
    fim: 52,
    titulo: 'Bartimeu enxerga',
    texto:
        'À saída de Jericó, o cego Bartimeu grita por Jesus, filho '
        'de Davi, e não se cala diante da multidão. Lança fora o '
        'manto, levanta-se e pede: Mestre, que eu veja. A sua fé '
        'o salva e ele passa a seguir Jesus pelo caminho. Quem '
        'grita com perseverança é ouvido e curado.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 11,
    inicio: 15,
    fim: 19,
    titulo: 'Casa de oração',
    texto:
        'No templo, Jesus expulsa vendedores e cambistas e derruba '
        'as mesas, citando a Escritura: minha casa será chamada '
        'casa de oração para todas as nações, e vós fizestes dela '
        'um covil de ladrões. O zelo pela casa do Pai purifica o '
        'culto de interesses e devolve a oração ao centro.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 12,
    inicio: 28,
    fim: 34,
    titulo: 'Não longe do Reino',
    texto:
        'Um escriba pergunta pelo primeiro mandamento e Jesus '
        'responde com o amor a Deus de todo o coração e o amor ao '
        'próximo como a si mesmo. O escriba concorda que isso vale '
        'mais que holocaustos, e Jesus lhe diz: não estás longe do '
        'Reino de Deus. Amar é o coração de toda a Lei.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 12,
    inicio: 41,
    fim: 44,
    titulo: 'A viúva pobre',
    texto:
        'Sentado diante do cofre do templo, Jesus observa uma '
        'viúva pobre depositar duas moedinhas e declara que ela '
        'deu mais que todos: os ricos deram do que sobrava, ela '
        'deu tudo o que tinha para viver. Deus mede a oferta pelo '
        'coração e pela entrega, não pelo tamanho da quantia.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 13,
    inicio: 32,
    fim: 37,
    titulo: 'Vigiai sempre',
    texto:
        'Quanto ao dia e à hora, ninguém sabe, nem os anjos, nem o '
        'Filho, mas só o Pai. Por isso Jesus repete: vigiai, pois '
        'não sabeis quando o senhor da casa voltará, como servos '
        'encarregados de sua tarefa. A espera cristã é trabalho '
        'fiel e coração acordado, não curiosidade sobre datas.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 14,
    inicio: 22,
    fim: 25,
    titulo: 'Isto é meu corpo',
    texto:
        'Durante a ceia pascal, Jesus toma o pão, abençoa, parte e '
        'dá aos discípulos: tomai, isto é o meu corpo. Depois o '
        'cálice: isto é o meu sangue da aliança, derramado por '
        'muitos. E promete beber o vinho novo no Reino de Deus. A '
        'Eucaristia é entrega presente e esperança do banquete '
        'eterno.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 14,
    inicio: 32,
    fim: 42,
    titulo: 'Abba, Pai',
    texto:
        'No Getsêmani, Jesus se prostra e reza chamando Deus de '
        'Abba, Pai: tudo te é possível, afasta de mim este cálice; '
        'porém, não o que eu quero, mas o que tu queres. Pedro, '
        'Tiago e João dormem, e ele os desperta: vigiai e orai '
        'para não cairdes em tentação. A entrega nasce da oração '
        'filial.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 15,
    inicio: 33,
    fim: 39,
    titulo: 'Filho de Deus na cruz',
    texto:
        'Ao meio-dia, a treva cobre a terra e Jesus clama o '
        'abandono do salmo, dando um grande grito ao expirar. O '
        'véu do templo se rasga de alto a baixo e o centurião que '
        'o vigiava confessa: verdadeiramente este homem era Filho '
        'de Deus. Marcos revela a identidade de Jesus justamente '
        'na cruz.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 16,
    inicio: 1,
    fim: 8,
    titulo: 'O túmulo vazio',
    texto:
        'Maria Madalena, Maria mãe de Tiago e Salomé vão ao túmulo '
        'com aromas e encontram a pedra removida e um jovem de '
        'branco que anuncia: Jesus, o Nazareno crucificado, '
        'ressuscitou, não está aqui. Elas fogem com medo e '
        'espanto. O evangelho termina aberto: cabe ao leitor '
        'anunciar e seguir o Ressuscitado.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 1,
    inicio: 26,
    fim: 38,
    titulo: 'O sim de Maria',
    texto:
        'Em Nazaré, cidade pequena e sem prestígio, o anjo anuncia a '
        'Maria que ela conceberá o Filho do Altíssimo. Ela pergunta, '
        'escuta e se entrega: faça-se em mim segundo a tua palavra. '
        'Deus não força a porta; ele espera um sim livre. A nossa '
        'história com ele também começa assim, escutando e '
        'confiando.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 1,
    inicio: 39,
    fim: 45,
    titulo: 'A visita que alegra',
    texto:
        'Maria parte às pressas para a casa de Isabel, já idosa e '
        'grávida. Ao ouvir a saudação, Isabel sente a criança saltar '
        'de alegria e reconhece nela a mãe do seu Senhor. Quem '
        'carrega Cristo não se fecha em si: vai ao encontro de quem '
        'precisa e leva uma alegria que os outros percebem antes das '
        'palavras.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 1,
    inicio: 46,
    fim: 55,
    titulo: 'O canto dos humildes',
    texto:
        'No Magnificat, Maria louva a Deus que olhou para a sua '
        'pequenez e fez nela grandes coisas. O canto anuncia uma '
        'reviravolta: os soberbos são dispersos, os humildes '
        'elevados, os famintos saciados. É a lógica do Reino, que '
        'Deus cumpre desde Abraão. Louvar assim é aprender a ver o '
        'mundo com os olhos de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 1,
    inicio: 67,
    fim: 79,
    titulo: 'A aurora que visita',
    texto:
        'Zacarias, recuperada a fala, bendiz a Deus pela visita que '
        'liberta o seu povo e anuncia o filho João como precursor do '
        'Senhor. A imagem final é forte: o sol nascente vem visitar '
        'os que jazem nas trevas e guiar os pés no caminho da paz. '
        'Nenhuma noite da nossa vida fica fora dessa visita.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 2,
    inicio: 8,
    fim: 20,
    titulo: 'Boa notícia aos pastores',
    texto:
        'O nascimento do Salvador é anunciado primeiro a pastores, '
        'gente simples que vigiava o rebanho de noite, e não aos '
        'poderosos de Jerusalém. O sinal é uma criança deitada numa '
        'manjedoura. Eles vão, veem, contam o que ouviram e voltam '
        'glorificando a Deus. A boa notícia continua chegando a quem '
        'está desperto e disposto a se pôr a caminho.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 2,
    inicio: 25,
    fim: 35,
    titulo: 'Simeão e a espada',
    texto:
        'Simeão esperava a consolação de Israel e, ao tomar o menino '
        'nos braços, reconhece a salvação preparada para todos os '
        'povos. Mas anuncia também a Maria que uma espada lhe '
        'traspassará a alma. Seguir Jesus traz luz e também dor: a '
        'fé não poupa do sofrimento, mas dá sentido a ele, porque '
        'Deus cumpre o que promete.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 2,
    inicio: 41,
    fim: 52,
    titulo: 'Na casa do Pai',
    texto:
        'Aos doze anos, Jesus fica em Jerusalém entre os mestres, '
        'ouvindo e perguntando, enquanto os pais o procuram aflitos. '
        'À mãe ele responde que devia estar na casa do Pai. Depois '
        'volta com eles e lhes é submisso, crescendo em sabedoria e '
        'graça. Nele, a obediência a Deus e o amor à família não se '
        'opõem: caminham juntos.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 4,
    inicio: 1,
    fim: 13,
    titulo: 'Tentado no deserto',
    texto:
        'Cheio do Espírito Santo, Jesus é conduzido ao deserto e '
        'tentado no pão, no poder e no espetáculo. A cada proposta '
        'responde com a Escritura, recusando atalhos para a missão. '
        'A tentação não é pecado; ceder a ela, sim. Como ele, '
        'vencemos não pela força bruta, mas permanecendo na Palavra '
        'e na confiança no Pai.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 4,
    inicio: 16,
    fim: 21,
    titulo: 'Hoje se cumpriu',
    texto:
        'Na sinagoga de Nazaré, Jesus lê Isaías: o Espírito do '
        'Senhor está sobre mim, para anunciar a boa nova aos pobres '
        'e libertar os cativos. Depois declara: hoje se cumpriu esta '
        'Escritura. A Palavra não é peça de museu; em Jesus ela '
        'acontece agora, e cada vez que a escutamos com fé, esse '
        'hoje se renova para nós.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 5,
    inicio: 1,
    fim: 11,
    titulo: 'Lançar as redes',
    texto:
        'Depois de uma noite sem pescar nada, Pedro obedece à '
        'palavra de Jesus e lança as redes em pleno dia: a pesca é '
        'tão grande que as redes se rompem. Diante do sinal, Pedro '
        'se reconhece pecador, e Jesus o chama a ser pescador de '
        'homens. A vocação nasce assim: da nossa fraqueza entregue à '
        'palavra dele, que faz o impossível.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 5,
    inicio: 27,
    fim: 32,
    titulo: 'Médico dos doentes',
    texto:
        'Jesus chama Levi, cobrador de impostos desprezado pelo '
        'povo, e senta-se à mesa com publicanos e pecadores. Aos que '
        'murmuram, responde que os sãos não precisam de médico, e '
        'sim os doentes: veio chamar pecadores à conversão. Ninguém '
        'está longe demais para ele. O primeiro passo é deixar-se '
        'encontrar, como Levi, que largou tudo e o seguiu.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 6,
    inicio: 20,
    fim: 26,
    titulo: 'Bem-aventurados e ais',
    texto:
        'Lucas apresenta as bem-aventuranças com dureza profética: '
        'bem-aventurados os pobres, os que têm fome, os que choram; '
        'e ai dos ricos, dos fartos, dos que riem agora. Não é '
        'elogio da miséria, mas anúncio de que o Reino pertence a '
        'quem nada tem para se apoiar senão Deus. Onde está o nosso '
        'tesouro, aí está a nossa segurança.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 6,
    inicio: 27,
    fim: 36,
    titulo: 'Amar os inimigos',
    texto:
        'Jesus pede o que parece impossível: amar os inimigos, fazer '
        'o bem a quem nos odeia, emprestar sem esperar retorno. O '
        'fundamento é o Pai, que é bom até para os ingratos e maus. '
        'Ser misericordioso como ele não é sentimento vago, é '
        'decisão concreta de não devolver o mal com o mal. É assim '
        'que nos tornamos filhos do Altíssimo.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 7,
    inicio: 11,
    fim: 17,
    titulo: 'Compaixão em Naim',
    texto:
        'À porta de Naim, Jesus encontra o cortejo do filho único de '
        'uma viúva. Ninguém lhe pede nada; ele vê, compadece-se e '
        'diz: não chores. Toca o caixão e devolve o jovem à mãe. A '
        'compaixão de Deus não espera ser chamada: ela se aproxima '
        'da nossa dor primeiro. E quem recebe essa visita torna-se '
        'testemunha de que Deus visitou o seu povo.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 7,
    inicio: 36,
    fim: 50,
    titulo: 'Muito amou, muito perdoado',
    texto:
        'Na casa do fariseu Simão, uma mulher conhecida como '
        'pecadora lava os pés de Jesus com lágrimas e os unge com '
        'perfume. Jesus conta a parábola dos dois devedores e '
        'declara: os muitos pecados dela foram perdoados, porque ela '
        'muito amou. O perdão recebido gera amor; e é esse amor, não '
        'o julgamento dos outros, que Jesus olha.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 9,
    inicio: 23,
    fim: 27,
    titulo: 'Tomar a cruz cada dia',
    texto:
        'Depois de anunciar a própria paixão, Jesus diz a todos: '
        'quem quer vir após mim, negue-se a si mesmo, tome a sua '
        'cruz cada dia e siga-me. Não é convite ao sofrimento pelo '
        'sofrimento, mas à entrega diária da própria vida. Quem '
        'guarda a vida para si a perde; quem a perde por ele, a '
        'salva. O seguimento é caminho de cada dia.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 9,
    inicio: 28,
    fim: 36,
    titulo: 'Escutai o meu Filho',
    texto:
        'No monte, enquanto orava, o rosto de Jesus se transfigura e '
        'Moisés e Elias falam com ele da sua partida em Jerusalém. '
        'Pedro quer armar tendas e ficar, mas a nuvem cobre todos e '
        'a voz do Pai ordena: este é o meu Filho, o Eleito; '
        'escutai-o. A glória não dispensa a cruz: ela confirma quem '
        'devemos escutar no caminho até ela.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 10,
    inicio: 25,
    fim: 37,
    titulo: 'O próximo é quem socorre',
    texto:
        'À pergunta sobre quem é o próximo, Jesus responde com a '
        'parábola do homem caído na estrada: sacerdote e levita '
        'passam adiante, e um samaritano, estrangeiro desprezado, '
        'para, cuida das feridas e paga a hospedagem. A pergunta '
        'muda de lado: não é quem merece o meu amor, mas de quem eu '
        'me faço próximo. Vai, e faze o mesmo.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 10,
    inicio: 38,
    fim: 42,
    titulo: 'A melhor parte',
    texto:
        'Marta recebe Jesus e se agita com muitos serviços; Maria '
        'senta-se aos pés dele para escutar a palavra. À queixa de '
        'Marta, Jesus responde com carinho: uma só coisa é '
        'necessária, e Maria escolheu a melhor parte. Não é desprezo '
        'pelo serviço, mas ordem do coração: sem escuta, até o bem '
        'que fazemos vira ansiedade e cobrança.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 11,
    inicio: 1,
    fim: 4,
    titulo: 'Ensina-nos a orar',
    texto:
        'Vendo Jesus orar, um discípulo pede: Senhor, ensina-nos a '
        'orar. Ele entrega o Pai-Nosso na forma breve de Lucas: '
        'santificar o nome, pedir o Reino, o pão de cada dia, o '
        'perdão ligado ao perdão que damos e a proteção na tentação. '
        'Orar não é técnica para convencer Deus, é entrar na relação '
        'de filho que ele mesmo nos ensina.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 11,
    inicio: 9,
    fim: 13,
    titulo: 'O Pai dá o Espírito',
    texto:
        'Pedi e recebereis, buscai e achareis, batei e '
        'abrir-se-vos-á. Jesus fundamenta a insistência na bondade '
        'do Pai: se nós, maus, damos coisas boas aos filhos, quanto '
        'mais o Pai do céu dará o Espírito Santo a quem lhe pede. O '
        'maior dom da oração não é uma coisa, é o próprio Espírito, '
        'que nos faz filhos e nos ensina a pedir bem.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 12,
    inicio: 13,
    fim: 21,
    titulo: 'O rico insensato',
    texto:
        'Um homem pede a Jesus que divida uma herança, e ele conta a '
        'parábola do rico que, diante da colheita abundante, só '
        'pensa em celeiros maiores e em gozar a vida. Naquela noite '
        'a vida lhe é pedida. A insensatez não é ter bens, é viver '
        'como se a vida dependesse deles, sem ser rico diante de '
        'Deus nem partilhar com ninguém.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 12,
    inicio: 22,
    fim: 32,
    titulo: 'Não vos preocupeis',
    texto:
        'Jesus manda olhar os corvos e os lírios: Deus alimenta e '
        'veste a criação, quanto mais cuidará dos seus filhos. A '
        'preocupação não acrescenta um dia à vida; o que importa é '
        'buscar o Reino, pois o Pai se compraz em dá-lo ao pequeno '
        'rebanho. Não é descuido com o trabalho, é confiança: o '
        'essencial já nos foi prometido.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 13,
    inicio: 6,
    fim: 9,
    titulo: 'A figueira e a paciência',
    texto:
        'A figueira plantada na vinha há três anos não dá fruto, e o '
        'dono quer cortá-la. O vinhateiro intercede: deixa-a ainda '
        'este ano, vou cavar em volta e adubar. A parábola fala da '
        'paciência de Deus, que não desiste de nós, mas também da '
        'urgência de frutificar. O tempo que recebemos é graça para '
        'converter a vida, não prazo infinito.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 14,
    inicio: 15,
    fim: 24,
    titulo: 'O banquete e os convidados',
    texto:
        'Na parábola do grande banquete, os convidados arranjam '
        'desculpas: um campo, juntas de bois, um casamento. O senhor '
        'manda então chamar pobres, aleijados, cegos e coxos, e '
        'depois quem estiver pelos caminhos, até encher a casa. O '
        'Reino é festa oferecida a todos; o risco é estar ocupado '
        'demais com as próprias coisas para aceitar o convite.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 15,
    inicio: 1,
    fim: 7,
    titulo: 'A ovelha perdida',
    texto:
        'Aos que murmuram porque Jesus acolhe pecadores e come com '
        'eles, ele conta do pastor que deixa as noventa e nove para '
        'buscar a ovelha perdida e, ao encontrá-la, a carrega nos '
        'ombros cheio de alegria. Assim há mais festa no céu por um '
        'pecador que se converte. Ninguém é número descartável para '
        'Deus: cada um é buscado pessoalmente.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 15,
    inicio: 11,
    fim: 24,
    titulo: 'O pai que corre',
    texto:
        'O filho mais novo pede a herança, parte, desperdiça tudo e, '
        'na miséria, decide voltar ensaiando um discurso de servo. O '
        'pai o vê ainda de longe, corre, abraça e manda preparar a '
        'festa: este meu filho estava morto e reviveu. Deus não '
        'espera de braços cruzados; ele corre ao nosso encontro '
        'antes mesmo de terminarmos de pedir perdão.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 15,
    inicio: 25,
    fim: 32,
    titulo: 'O filho mais velho',
    texto:
        'O filho mais velho, que nunca desobedeceu, recusa-se a '
        'entrar na festa e cobra do pai a recompensa que julga '
        'merecer. O pai sai também a suplicar-lhe: filho, tu estás '
        'sempre comigo e tudo o que é meu é teu. É possível estar '
        'dentro de casa e longe do coração do pai. A parábola fica '
        'aberta: entrar ou não, cabe a nós.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 16,
    inicio: 19,
    fim: 31,
    titulo: 'O rico e Lázaro',
    texto:
        'O rico banqueteava-se cada dia enquanto Lázaro, coberto de '
        'chagas, jazia à sua porta desejando migalhas. Depois da '
        'morte, os lugares se invertem, e nem um sinal '
        'extraordinário convenceria quem não escuta Moisés e os '
        'profetas. A parábola denuncia a cegueira de quem tem tudo e '
        'não vê o pobre à porta. A conversão começa enxergando quem '
        'está ao lado.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 17,
    inicio: 11,
    fim: 19,
    titulo: 'Um só voltou para agradecer',
    texto:
        'Dez leprosos são purificados no caminho, mas só um volta '
        'glorificando a Deus e se prostra aos pés de Jesus: e era '
        'samaritano, estrangeiro. Jesus pergunta pelos outros nove e '
        'diz ao que voltou: a tua fé te salvou. Receber a graça é '
        'dom; voltar para agradecer transforma cura em salvação. A '
        'gratidão é a memória do coração que reconhece o Doador.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 18,
    inicio: 9,
    fim: 14,
    titulo: 'O publicano justificado',
    texto:
        'Dois homens sobem ao templo para orar. O fariseu enumera os '
        'próprios méritos e despreza os outros; o publicano, de '
        'longe, bate no peito e só pede: ó Deus, tem piedade de mim, '
        'pecador. É este que volta justificado. Diante de Deus, não '
        'conta o currículo religioso, mas o coração humilde que se '
        'reconhece necessitado de misericórdia.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 18,
    inicio: 35,
    fim: 43,
    titulo: 'Jesus, filho de Davi',
    texto:
        'Perto de Jericó, um cego mendigo ouve que Jesus passa e '
        'grita: Jesus, filho de Davi, tem piedade de mim. Mandam-no '
        'calar, mas ele grita mais alto. Jesus para, pergunta o que '
        'ele quer e lhe devolve a vista: a tua fé te salvou. A '
        'oração perseverante, que não se cala diante dos obstáculos, '
        'faz Jesus parar também no nosso caminho.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 19,
    inicio: 1,
    fim: 10,
    titulo: 'Hoje, em tua casa',
    texto:
        'Zaqueu, chefe dos cobradores de impostos e homem rico, sobe '
        'numa árvore para ver Jesus passar. Jesus levanta os olhos e '
        'se convida: hoje devo ficar em tua casa. Acolhido com '
        'alegria, Zaqueu reparte os bens e restitui o que roubou. A '
        'salvação que entra em casa transforma a vida e o bolso: '
        'quem encontra Jesus aprende a reparar o mal feito.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 19,
    inicio: 28,
    fim: 40,
    titulo: 'Bendito o que vem',
    texto:
        'Jesus entra em Jerusalém montado num jumentinho, e a '
        'multidão dos discípulos estende mantos pelo caminho e louva '
        'a Deus: bendito o rei que vem em nome do Senhor. Aos '
        'fariseus que pedem silêncio, ele responde que, se eles se '
        'calarem, as pedras gritarão. É entrada de rei manso, que '
        'vem não para dominar, mas para entregar a vida.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 22,
    inicio: 14,
    fim: 20,
    titulo: 'Isto é o meu corpo',
    texto:
        'Na última ceia, Jesus toma o pão, dá graças, parte e diz: '
        'isto é o meu corpo, que é dado por vós; fazei isto em '
        'memória de mim. E o cálice: a nova aliança no meu sangue, '
        'derramado por vós. A Eucaristia nasce aqui, como dom e '
        'mandamento: cada missa torna presente esse amor que se '
        'entrega até o fim por nós.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 22,
    inicio: 39,
    fim: 46,
    titulo: 'Não a minha vontade',
    texto:
        'No monte das Oliveiras, Jesus ora em agonia: Pai, se '
        'queres, afasta de mim este cálice; contudo, não se faça a '
        'minha vontade, mas a tua. Um anjo o conforta, e o suor se '
        'torna como gotas de sangue. Ele conhece o medo por dentro e '
        'nos ensina a atravessá-lo orando, não fugindo. Aos '
        'discípulos sonolentos, pede: orai para não cairdes em '
        'tentação.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 23,
    inicio: 33,
    fim: 43,
    titulo: 'Hoje estarás comigo',
    texto:
        'Crucificado entre dois malfeitores, Jesus perdoa os que o '
        'executam e acolhe o ladrão arrependido que só lhe pede: '
        'lembra-te de mim quando vieres no teu Reino. A resposta é '
        'imediata: hoje estarás comigo no paraíso. Nem no último '
        'instante é tarde para se voltar para ele. A misericórdia de '
        'Deus não conhece prazo vencido.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 24,
    inicio: 1,
    fim: 12,
    titulo: 'Ele não está aqui',
    texto:
        'Ao amanhecer do primeiro dia da semana, as mulheres vão ao '
        'túmulo com perfumes e encontram a pedra removida e o corpo '
        'ausente. Dois mensageiros perguntam: por que buscais entre '
        'os mortos aquele que vive? Ele não está aqui, ressuscitou. '
        'Elas anunciam aos apóstolos, que julgam delírio, mas Pedro '
        'corre ao túmulo. A fé na ressurreição começa escutando '
        'testemunhas improváveis.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 24,
    inicio: 13,
    fim: 35,
    titulo: 'Coração ardendo em Emaús',
    texto:
        'Dois discípulos deixam Jerusalém desiludidos, e o '
        'Ressuscitado caminha com eles sem ser reconhecido, '
        'explicando as Escrituras. À mesa, ao partir o pão, os olhos '
        'se abrem: era ele. O coração ardia enquanto ele falava pelo '
        'caminho. É o retrato da nossa fé: a Palavra acende, a '
        'Eucaristia revela, e a missão recomeça na mesma hora, de '
        'volta à comunidade.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 24,
    inicio: 36,
    fim: 49,
    titulo: 'Paz a vós',
    texto:
        'Jesus aparece no meio dos discípulos assustados e diz: paz '
        'a vós. Mostra as mãos e os pés, come diante deles e abre a '
        'inteligência para entenderem as Escrituras. Depois os envia '
        'como testemunhas e promete a força do alto, o Espírito '
        'Santo. O Ressuscitado não guarda a vitória para si: ele a '
        'entrega em missão a quem antes fugiu.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 1,
    inicio: 1,
    fim: 5,
    titulo: 'No princípio, a Palavra',
    texto:
        'João começa antes de Belém: no princípio era a Palavra, e a '
        'Palavra estava com Deus e era Deus. Por ela tudo foi feito, '
        'e nela estava a vida, luz dos homens. A luz brilha nas '
        'trevas, e as trevas não a venceram. Jesus não é um mestre a '
        'mais: é o próprio Deus que vem ao nosso encontro desde a '
        'eternidade.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 1,
    inicio: 9,
    fim: 14,
    titulo: 'A Palavra se fez carne',
    texto:
        'A luz verdadeira veio ao mundo, foi rejeitada pelos seus, '
        'mas a quem a acolhe dá o poder de se tornar filho de Deus. '
        'E a Palavra se fez carne e habitou entre nós, cheia de '
        'graça e de verdade. Deus não nos salva de longe: ele assume '
        'a nossa carne, a nossa história e a nossa fragilidade. Aí '
        'está o coração da fé cristã.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 1,
    inicio: 35,
    fim: 42,
    titulo: 'Vinde e vede',
    texto:
        'João Batista aponta Jesus como o Cordeiro de Deus, e dois '
        'discípulos o seguem. À pergunta sobre onde mora, Jesus '
        'responde: vinde e vede. André, depois de estar com ele, '
        'corre a buscar o irmão Simão: encontramos o Messias. A fé '
        'nasce de um encontro e logo vira anúncio a quem amamos. '
        'Ninguém guarda Jesus só para si.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 2,
    inicio: 1,
    fim: 11,
    titulo: 'Fazei o que ele disser',
    texto:
        'Nas bodas de Caná, falta o vinho e Maria intercede: eles '
        'não têm mais vinho. Aos servos, ela deixa a regra de ouro: '
        'fazei tudo o que ele vos disser. Jesus transforma a água em '
        'vinho excelente, e os discípulos creem nele. O primeiro '
        'sinal acontece numa festa de casamento: Deus quer a nossa '
        'alegria cheia, não pela metade.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 2,
    inicio: 13,
    fim: 22,
    titulo: 'A casa do Pai',
    texto:
        'Jesus expulsa do templo os vendedores e cambistas: não '
        'façais da casa de meu Pai uma casa de comércio. Ao pedido '
        'de um sinal, responde: destruí este templo e em três dias o '
        'levantarei, falando do próprio corpo. O lugar do encontro '
        'com Deus não é um mercado de favores: é a pessoa de Jesus, '
        'morto e ressuscitado por nós.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 3,
    inicio: 1,
    fim: 8,
    titulo: 'Nascer do alto',
    texto:
        'Nicodemos, fariseu e chefe dos judeus, procura Jesus de '
        'noite e ouve algo desconcertante: é preciso nascer do alto, '
        'da água e do Espírito, para entrar no Reino de Deus. O '
        'vento sopra onde quer; assim é quem nasceu do Espírito. A '
        'fé não é apenas melhorar o que somos: é receber uma vida '
        'nova, que só Deus pode gerar em nós.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 3,
    inicio: 14,
    fim: 21,
    titulo: 'Deus amou o mundo',
    texto:
        'Como Moisés levantou a serpente no deserto, assim o Filho '
        'do Homem será levantado, para que quem nele crê tenha a '
        'vida eterna. Deus amou tanto o mundo que deu o seu Filho '
        'único, não para condenar, mas para salvar. A cruz é a '
        'medida desse amor. Diante dela, a decisão é nossa: vir para '
        'a luz ou preferir as trevas.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 4,
    inicio: 19,
    fim: 26,
    titulo: 'Adorar em espírito e verdade',
    texto:
        'A samaritana pergunta onde se deve adorar, neste monte ou '
        'em Jerusalém. Jesus responde que chega a hora em que os '
        'verdadeiros adoradores adorarão o Pai em espírito e '
        'verdade, e se revela a ela: sou eu, o Messias, que falo '
        'contigo. Deus não se deixa prender a um lugar: ele procura '
        'quem o adore com o coração inteiro.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 5,
    inicio: 1,
    fim: 9,
    titulo: 'Levanta-te e anda',
    texto:
        'Junto à piscina de Betesda, um homem doente há trinta e '
        'oito anos espera alguém que o mergulhe na água. Jesus lhe '
        'pergunta: queres ficar curado? E ordena: levanta-te, pega a '
        'tua maca e anda. Na hora ele fica curado. Deus nos alcança '
        'onde a espera já virou resignação, e a palavra dele põe de '
        'pé quem não tinha ninguém.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 6,
    inicio: 1,
    fim: 15,
    titulo: 'Cinco pães e dois peixes',
    texto:
        'Diante da multidão faminta, André apresenta o pouco de um '
        'menino: cinco pães e dois peixes. Jesus dá graças, reparte, '
        'e todos comem à vontade, sobrando ainda doze cestos. O '
        'milagre começa com o pouco entregue nas mãos dele. O que '
        'temos parece nada, mas partilhado com fé se torna alimento '
        'para muitos. E Jesus foge de ser feito rei à força.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 6,
    inicio: 35,
    fim: 40,
    titulo: 'O pão da vida',
    texto:
        'Jesus se apresenta: eu sou o pão da vida; quem vem a mim '
        'não terá fome, e quem crê em mim nunca terá sede. Ele não '
        'veio fazer a própria vontade, mas a do Pai, que quer que '
        'nenhum dos que lhe foram dados se perca. A nossa fome mais '
        'profunda não se sacia com coisas: ela pede uma pessoa, e '
        'essa pessoa é ele.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 6,
    inicio: 51,
    fim: 58,
    titulo: 'Quem come a minha carne',
    texto:
        'Jesus aprofunda o discurso: o pão que ele dará é a sua '
        'carne, para a vida do mundo; quem come a sua carne e bebe o '
        'seu sangue tem a vida eterna e permanece nele. É a promessa '
        'da Eucaristia, escândalo para muitos ouvintes. Deus não se '
        'contenta em nos visitar: ele quer ser nosso alimento e '
        'morar em nós.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 6,
    inicio: 60,
    fim: 69,
    titulo: 'A quem iremos, Senhor',
    texto:
        'O discurso do pão da vida é duro, e muitos discípulos se '
        'afastam. Jesus pergunta aos Doze se também querem ir '
        'embora. Pedro responde por todos: Senhor, a quem iremos? Tu '
        'tens palavras de vida eterna. Seguir Jesus nem sempre é '
        'compreender tudo; é reconhecer que fora dele não há vida '
        'verdadeira e ficar, mesmo sem entender.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 7,
    inicio: 37,
    fim: 39,
    titulo: 'Rios de água viva',
    texto:
        'No último dia da festa, Jesus se levanta e grita: se alguém '
        'tem sede, venha a mim e beba. Do interior de quem crê '
        'correrão rios de água viva. João explica: ele falava do '
        'Espírito, que os crentes receberiam depois da sua '
        'glorificação. A fé não é cisterna fechada: quem recebe o '
        'Espírito torna-se fonte para os outros.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 8,
    inicio: 1,
    fim: 11,
    titulo: 'Nem eu te condeno',
    texto:
        'Trazem a Jesus uma mulher surpreendida em adultério, '
        'esperando a condenação. Ele escreve no chão e diz: quem não '
        'tiver pecado atire a primeira pedra. Um a um, todos se '
        'retiram. À mulher, Jesus declara: nem eu te condeno; vai e '
        'não peques mais. Misericórdia e verdade andam juntas: ele '
        'não aprova o pecado, mas salva a pecadora.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 8,
    inicio: 12,
    fim: 12,
    titulo: 'Luz do mundo',
    texto:
        'Eu sou a luz do mundo; quem me segue não andará nas trevas, '
        'mas terá a luz da vida. Jesus não oferece apenas bons '
        'conselhos para clarear o caminho: ele mesmo é a luz. '
        'Segui-lo é sair da escuridão das escolhas erradas e '
        'enxergar a vida como ela é, com verdade e esperança. Onde '
        'ele entra, nada precisa ficar escondido.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 8,
    inicio: 31,
    fim: 36,
    titulo: 'A verdade liberta',
    texto:
        'Se permanecerdes na minha palavra, sereis verdadeiramente '
        'meus discípulos, conhecereis a verdade e a verdade vos '
        'libertará. Jesus fala de uma escravidão mais funda que a '
        'política: quem comete pecado é escravo do pecado. Só o '
        'Filho pode libertar de verdade. Permanecer na palavra dele '
        'é o caminho diário dessa liberdade que ninguém nos tira.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 9,
    inicio: 35,
    fim: 41,
    titulo: 'Eu creio, Senhor',
    texto:
        'Expulso da sinagoga por defender quem o curou, o cego de '
        'nascença é encontrado por Jesus, que se revela como o Filho '
        'do Homem. Ele responde: eu creio, Senhor, e o adora. Já os '
        'fariseus, que dizem enxergar, permanecem no pecado. Há uma '
        'cegueira pior que a dos olhos: a de quem se julga justo e '
        'não precisa de ninguém.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 10,
    inicio: 1,
    fim: 10,
    titulo: 'Eu sou a porta',
    texto:
        'Jesus se apresenta como a porta das ovelhas: quem entra por '
        'ele será salvo, entrará e sairá e encontrará pastagem. O '
        'ladrão vem para roubar, matar e destruir; ele veio para que '
        'tenhamos vida, e vida em abundância. Nem toda voz que nos '
        'chama quer o nosso bem. A dele se reconhece porque conduz à '
        'vida plena.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 10,
    inicio: 11,
    fim: 18,
    titulo: 'O bom pastor',
    texto:
        'Eu sou o bom pastor: o bom pastor dá a vida pelas ovelhas, '
        'ao contrário do mercenário, que foge diante do lobo. Jesus '
        'conhece as suas ovelhas e é conhecido por elas, e sonha com '
        'um só rebanho e um só pastor. Ninguém tira a vida dele: ele '
        'a entrega livremente. Ser dele é ser conhecido pelo nome e '
        'guardado com amor.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 11,
    inicio: 17,
    fim: 27,
    titulo: 'Eu sou a ressurreição',
    texto:
        'Marta sai ao encontro de Jesus com a dor da morte do irmão: '
        'se estivesses aqui, meu irmão não teria morrido. Jesus lhe '
        'revela: eu sou a ressurreição e a vida; quem crê em mim, '
        'mesmo que morra, viverá. E ela professa a fé: sim, Senhor, '
        'eu creio que tu és o Cristo. A esperança cristã tem rosto e '
        'nome.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 11,
    inicio: 32,
    fim: 44,
    titulo: 'Lázaro, vem para fora',
    texto:
        'Diante do túmulo de Lázaro, Jesus se comove e chora: o '
        'Filho de Deus não é indiferente à nossa dor. Depois, com '
        'voz forte, chama: Lázaro, vem para fora. E manda desatar as '
        'faixas do que voltou à vida. Ele é Senhor também da morte. '
        'E à comunidade cabe ajudar a desamarrar quem ele liberta.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 12,
    inicio: 1,
    fim: 8,
    titulo: 'O perfume de Maria',
    texto:
        'Em Betânia, Maria unge os pés de Jesus com perfume '
        'caríssimo e os enxuga com os cabelos; a casa se enche da '
        'fragrância. Judas critica o desperdício, mas Jesus a '
        'defende: ela guardou isso para o dia da minha sepultura. O '
        'amor verdadeiro não calcula custo. Há gestos que só o '
        'coração entende, e Jesus os recebe com gratidão.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 12,
    inicio: 20,
    fim: 26,
    titulo: 'O grão de trigo',
    texto:
        'Alguns gregos querem ver Jesus, e ele anuncia a sua hora: '
        'se o grão de trigo não cair na terra e morrer, fica só; '
        'mas, se morrer, produz muito fruto. Quem ama a própria vida '
        'a perde; quem a entrega a conserva para a vida eterna. A '
        'fecundidade do Reino passa pela entrega, não pelo acúmulo. '
        'É a lei da cruz e da nossa vida.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 13,
    inicio: 1,
    fim: 15,
    titulo: 'Lavar os pés',
    texto:
        'Sabendo que chegara a sua hora, Jesus se levanta da mesa, '
        'tira o manto e lava os pés dos discípulos, serviço de '
        'escravo. A Pedro, que resiste, diz que sem isso não terá '
        'parte com ele. Depois deixa o exemplo: como eu fiz, fazei '
        'também vós. A grandeza no Reino se mede pela toalha na '
        'cintura, não pelo lugar de honra.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 13,
    inicio: 31,
    fim: 35,
    titulo: 'Um mandamento novo',
    texto:
        'Saído Judas, Jesus entrega o mandamento novo: amai-vos uns '
        'aos outros como eu vos amei. O critério não é mais apenas '
        'amar o próximo como a si mesmo, mas com a medida do amor '
        'dele, que vai até a cruz. Nisto todos reconhecerão os seus '
        'discípulos: não por discursos, mas pelo amor concreto entre '
        'eles. É a nossa identidade.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 14,
    inicio: 1,
    fim: 7,
    titulo: 'Caminho, verdade e vida',
    texto:
        'Não se perturbe o vosso coração: credes em Deus, crede '
        'também em mim. Jesus promete preparar lugar na casa do Pai '
        'e voltar para nos levar consigo. A Tomé, que não sabe o '
        'caminho, ele responde: eu sou o caminho, a verdade e a '
        'vida. Não seguimos um mapa, seguimos uma pessoa. Quem o '
        'conhece, conhece também o Pai.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 14,
    inicio: 15,
    fim: 21,
    titulo: 'Não vos deixarei órfãos',
    texto:
        'Se me amais, guardareis os meus mandamentos, diz Jesus, e '
        'promete outro Defensor, o Espírito da verdade, que estará '
        'conosco para sempre. Não vos deixarei órfãos: voltarei a '
        'vós. Amar Jesus e guardar a sua palavra são a mesma coisa, '
        'e quem o ama é amado pelo Pai, que nele faz morada. Deus '
        'quer habitar em nós.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 14,
    inicio: 25,
    fim: 27,
    titulo: 'Deixo-vos a paz',
    texto:
        'Jesus promete que o Espírito Santo ensinará tudo e '
        'recordará tudo o que ele disse. E deixa a sua herança: '
        'deixo-vos a paz, a minha paz vos dou; não como o mundo a '
        'dá. Não se perturbe nem se acovarde o vosso coração. A paz '
        'dele não é ausência de problemas, é presença dele no meio '
        'deles, guardando o coração.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 15,
    inicio: 1,
    fim: 8,
    titulo: 'Permanecer na videira',
    texto:
        'Eu sou a videira verdadeira e vós, os ramos. Quem permanece '
        'em mim e eu nele, esse dá muito fruto, porque sem mim nada '
        'podeis fazer. O Pai poda o ramo que frutifica, para que '
        'frutifique mais. A vida cristã não é esforço solitário: é '
        'permanecer ligado a Jesus pela oração, pela palavra e pelos '
        'sacramentos, e deixar a seiva dele circular.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 15,
    inicio: 9,
    fim: 17,
    titulo: 'Já não servos, amigos',
    texto:
        'Permanecei no meu amor, pede Jesus, e o mandamento é este: '
        'amai-vos uns aos outros como eu vos amei. Ninguém tem maior '
        'amor do que quem dá a vida pelos amigos. Ele já não nos '
        'chama servos, mas amigos, porque nos deu a conhecer o que '
        'ouviu do Pai. E nos escolheu para dar fruto que permaneça. '
        'A amizade com ele é dom e missão.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 16,
    inicio: 5,
    fim: 15,
    titulo: 'O Espírito da verdade',
    texto:
        'Jesus anuncia que a sua partida é vantagem para os '
        'discípulos: se ele não for, o Defensor não virá. O Espírito '
        'convencerá o mundo do pecado, da justiça e do juízo, e '
        'guiará os discípulos à verdade plena, sem falar por si, mas '
        'anunciando o que ouvir. A Igreja não caminha sozinha nem às '
        'cegas: o Espírito a conduz por dentro.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 17,
    inicio: 20,
    fim: 26,
    titulo: 'Que todos sejam um',
    texto:
        'Na oração sacerdotal, Jesus reza não só pelos discípulos, '
        'mas por todos os que crerão pela palavra deles: que todos '
        'sejam um, como o Pai está nele e ele no Pai, para que o '
        'mundo creia. A unidade dos cristãos não é enfeite: é '
        'condição para o anúncio ser crível. E ele quer que '
        'estejamos com ele onde ele está.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 18,
    inicio: 33,
    fim: 38,
    titulo: 'O que é a verdade',
    texto:
        'Diante de Pilatos, Jesus declara: o meu Reino não é deste '
        'mundo; se fosse, os meus servos lutariam. Ele veio ao mundo '
        'para dar testemunho da verdade, e quem é da verdade escuta '
        'a sua voz. Pilatos pergunta o que é a verdade e sai sem '
        'esperar resposta. A verdade estava diante dele, de pé e '
        'amarrada. Escutá-la exige ficar e olhar.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 19,
    inicio: 25,
    fim: 30,
    titulo: 'Tudo está consumado',
    texto:
        'Junto à cruz estão Maria e o discípulo amado. Jesus os '
        'entrega um ao outro: mulher, eis o teu filho; eis a tua '
        'mãe. Depois diz: tenho sede, recebe o vinagre e declara: '
        'tudo está consumado. Inclinando a cabeça, entrega o '
        'espírito. A obra da salvação se cumpre no amor até o fim, e '
        'Maria nos é dada como mãe nesse momento.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 20,
    inicio: 1,
    fim: 10,
    titulo: 'Viu e acreditou',
    texto:
        'Maria Madalena encontra a pedra removida e corre a avisar '
        'Pedro e o outro discípulo. Eles correm ao túmulo: veem as '
        'faixas no chão e o sudário dobrado à parte. O discípulo '
        'amado viu e acreditou, mesmo sem ainda compreender a '
        'Escritura. A fé pascal nasce de sinais lidos com amor. O '
        'túmulo vazio não é fim da história: é começo.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 20,
    inicio: 11,
    fim: 18,
    titulo: 'Maria, pelo nome',
    texto:
        'Maria Madalena chora junto ao túmulo e confunde Jesus com o '
        'jardineiro, até que ele a chama pelo nome: Maria. Ela se '
        'volta e responde: Raboni, Mestre. Jesus a envia como '
        'primeira testemunha da ressurreição aos irmãos. O '
        'Ressuscitado nos conhece pelo nome e nos envia. Quem o '
        'encontra de verdade não pode guardar a notícia só para si.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 20,
    inicio: 19,
    fim: 23,
    titulo: 'Recebei o Espírito Santo',
    texto:
        'Na tarde do primeiro dia, com as portas fechadas por medo, '
        'Jesus aparece no meio dos discípulos: paz a vós. Mostra as '
        'mãos e o lado, envia-os como o Pai o enviou e sopra sobre '
        'eles: recebei o Espírito Santo. A quem perdoardes os '
        'pecados, serão perdoados. A Igreja nasce do sopro do '
        'Ressuscitado, com missão e poder de perdoar.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 20,
    inicio: 24,
    fim: 29,
    titulo: 'Meu Senhor e meu Deus',
    texto:
        'Tomé não estava presente e exige tocar as chagas para crer. '
        'Oito dias depois, Jesus volta e o convida: põe aqui o dedo '
        'e vê as minhas mãos; não sejas incrédulo, mas crente. Tomé '
        'professa a fé mais alta: meu Senhor e meu Deus. E Jesus '
        'declara bem-aventurados os que creem sem ter visto: somos '
        'nós, sustentados pelo testemunho deles.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 21,
    inicio: 15,
    fim: 19,
    titulo: 'Apascenta as minhas ovelhas',
    texto:
        'Junto ao lago, o Ressuscitado pergunta três vezes a Pedro: '
        'tu me amas? Às três negações correspondem três confissões '
        'de amor, e a cada uma, uma missão: apascenta as minhas '
        'ovelhas. Depois anuncia a morte com que Pedro glorificará a '
        'Deus e renova o chamado: segue-me. A queda não é a última '
        'palavra: o amor confiante recomeça o caminho.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 1,
    inicio: 6,
    fim: 11,
    titulo: 'Testemunhas até os confins',
    texto:
        'Antes de subir ao céu, Jesus não entrega aos apóstolos um '
        'calendário, mas uma missão: receber o Espírito Santo e ser '
        'suas testemunhas até os confins da terra. A Ascensão não é '
        'uma despedida triste, pois o Senhor glorificado continua '
        'presente na Igreja e voltará. Nossa fé olha para o céu sem '
        'fugir da terra: anuncia, serve e espera.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 1,
    inicio: 12,
    fim: 14,
    titulo: 'Com Maria, em oração',
    texto:
        'Depois da Ascensão, os apóstolos voltam ao cenáculo e '
        'perseveram unidos em oração, com Maria, a mãe de Jesus. '
        'Antes de qualquer missão, a Igreja nasce rezando e '
        'esperando o dom prometido. Maria está no meio dos '
        'discípulos como mãe que reúne e sustenta a esperança. '
        'Também nós preparamos as grandes graças com oração '
        'comunitária, perseverante e confiante.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 2,
    inicio: 1,
    fim: 13,
    titulo: 'O Espírito desce',
    texto:
        'No Pentecostes, o Espírito Santo desce sobre a Igreja '
        'reunida, com vento, fogo e línguas que todos entendem. '
        'Deus desfaz a confusão e cria um povo capaz de anunciar '
        'Jesus a todas as nações. O mesmo Espírito recebido no '
        'Batismo e na Confirmação nos dá coragem, unidade e '
        'alegria para testemunhar a fé sem medo.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 2,
    inicio: 42,
    fim: 47,
    titulo: 'A primeira comunidade',
    texto:
        'Os primeiros cristãos perseveravam no ensino dos '
        'apóstolos, na comunhão, na fração do pão e nas orações. '
        'É o retrato vivo da Igreja: Palavra, Eucaristia, '
        'partilha e louvor caminham juntos, e ninguém fica '
        'sozinho nas suas necessidades. Quando vivemos assim, a '
        'comunidade se torna sinal atraente e o Senhor acrescenta '
        'novos irmãos à fé.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 3,
    inicio: 1,
    fim: 10,
    titulo: 'Em nome de Jesus, levanta-te',
    texto:
        'Pedro não tem prata nem ouro, mas oferece o que possui: '
        'a cura em nome de Jesus Cristo. O homem coxo se levanta, '
        'entra no templo e louva a Deus. A Igreja continua a '
        'levantar os caídos pela Palavra, pelos sacramentos e pela '
        'caridade concreta. Quem encontra Cristo não recebe só '
        'ajuda: recupera a dignidade e aprende a louvar.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 4,
    inicio: 23,
    fim: 31,
    titulo: 'Coragem para anunciar',
    texto:
        'Ameaçados pelas autoridades, os discípulos não pedem uma '
        'vida fácil, mas coragem para anunciar a Palavra. Reunidos '
        'em oração, são novamente cheios do Espírito Santo e falam '
        'com firmeza. A Igreja perseguida vence rezando unida, não '
        'respondendo ao mal com mal. Diante do medo, peçamos a '
        'mesma graça: fidelidade serena e coração missionário.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 5,
    inicio: 27,
    fim: 32,
    titulo: 'Obedecer a Deus',
    texto:
        'Diante do tribunal, Pedro afirma que é preciso obedecer '
        'a Deus antes que aos homens, e testemunha a ressurreição '
        'de Jesus, exaltado como Salvador. O Espírito Santo é dado '
        'a quem obedece a Deus. A consciência cristã não se vende '
        'por medo ou conveniência: com respeito e firmeza, escolhe '
        'a verdade e confia na misericórdia do Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 6,
    inicio: 1,
    fim: 7,
    titulo: 'Diáconos para servir',
    texto:
        'Quando surgem queixas na distribuição aos pobres, os '
        'apóstolos escolhem sete homens cheios do Espírito e de '
        'sabedoria, rezam e impõem as mãos sobre eles. Nasce o '
        'serviço dos diáconos, unindo caridade e missão, enquanto '
        'os apóstolos se dedicam à oração e à Palavra. Na Igreja, '
        'cada ministério existe para servir e fazer crescer a '
        'comunidade.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 7,
    inicio: 54,
    fim: 60,
    titulo: 'Estêvão perdoa',
    texto:
        'Estêvão, cheio do Espírito Santo, vê o céu aberto e o '
        'Filho do Homem de pé à direita de Deus. Apedrejado, '
        'entrega o espírito a Jesus e perdoa os que o matam, como '
        'o Mestre na cruz. O primeiro mártir ensina que a fé '
        'verdadeira não guarda ódio: testemunha a verdade e '
        'intercede até pelos perseguidores.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 8,
    inicio: 14,
    fim: 17,
    titulo: 'O dom do Espírito',
    texto:
        'Os samaritanos já tinham recebido a Palavra e o Batismo, '
        'e Pedro e João descem para rezar e impor as mãos sobre '
        'eles, a fim de que recebam o Espírito Santo. A Igreja lê '
        'aqui a graça da Confirmação, que fortalece o batizado '
        'para o testemunho. Deus quer cristãos adultos na fé, '
        'unidos aos apóstolos e cheios do seu Espírito.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 8,
    inicio: 35,
    fim: 39,
    titulo: 'O eunuco batizado',
    texto:
        'Filipe anuncia Jesus a partir da Escritura, e o eunuco '
        'pede o Batismo ao encontrar água no caminho. Desce com '
        'ele, é batizado e segue viagem cheio de alegria. A fé '
        'nasce da escuta da Palavra, pede os sacramentos e muda a '
        'direção da vida. Ninguém está longe demais para Deus: a '
        'estrada deserta também se torna lugar de encontro.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 9,
    inicio: 1,
    fim: 9,
    titulo: 'Saulo cai e se levanta',
    texto:
        'No caminho de Damasco, o perseguidor Saulo é derrubado '
        'pela luz e ouve a voz de Jesus: perseguir os cristãos é '
        'perseguir o próprio Senhor. A graça não destrói Saulo, '
        'mas o converte e o prepara para uma missão nova. Deus '
        'pode transformar até o coração mais fechado; a conversão '
        'começa quando paramos de fugir da sua voz.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 9,
    inicio: 10,
    fim: 19,
    titulo: 'Ananias acolhe Paulo',
    texto:
        'Ananias vence o medo, chama Saulo de irmão, impõe as '
        'mãos sobre ele e o conduz ao Batismo. O antigo '
        'perseguidor recupera a vista, recebe o Espírito Santo e '
        'começa a anunciar Jesus. A conversão pessoal passa '
        'também pela Igreja que acolhe, perdoa e envia. Quantas '
        'vezes Deus nos pede para ser Ananias na vida de alguém.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 10,
    inicio: 34,
    fim: 43,
    titulo: 'Deus não faz acepção',
    texto:
        'Na casa de Cornélio, Pedro reconhece que Deus não faz '
        'acepção de pessoas e anuncia Jesus: sua vida, sua morte '
        'na cruz, sua ressurreição e o perdão dos pecados para '
        'quem nele crê. A salvação é oferecida a todos os povos, '
        'sem excluir ninguém. A Igreja é católica porque o amor '
        'de Cristo quer alcançar cada pessoa e cada cultura.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 10,
    inicio: 44,
    fim: 48,
    titulo: 'O Espírito sobre os pagãos',
    texto:
        'Enquanto Pedro ainda fala, o Espírito Santo desce sobre '
        'os pagãos que escutam a Palavra, e eles são batizados em '
        'nome de Jesus Cristo. Deus vai à frente da Igreja e '
        'derruba as barreiras que os homens levantam. Nosso papel '
        'não é fechar portas, mas reconhecer a ação do Espírito e '
        'acolher quem ele chama à fé e aos sacramentos.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 11,
    inicio: 19,
    fim: 26,
    titulo: 'Cristãos em Antioquia',
    texto:
        'Em Antioquia, a Palavra chega também aos gregos, Barnabé '
        'anima todos a permanecer fiéis ao Senhor e traz Saulo '
        'para ensinar a comunidade. Ali os discípulos são chamados '
        'cristãos pela primeira vez. Ser cristão não é apenas um '
        'nome herdado: é pertencer a Cristo, aprender com a Igreja '
        'e deixar que a vida fale do Evangelho.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 12,
    inicio: 5,
    fim: 11,
    titulo: 'A Igreja reza por Pedro',
    texto:
        'Pedro está preso e acorrentado, mas a Igreja reza '
        'intensamente por ele, e o anjo do Senhor o liberta na '
        'noite anterior ao julgamento. Deus escuta a oração '
        'perseverante do seu povo e cuida de Pedro, fundamento '
        'visível da unidade. Quando intercedemos uns pelos '
        'outros, participamos da providência que abre portas '
        'fechadas e devolve a liberdade.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 13,
    inicio: 1,
    fim: 3,
    titulo: 'Enviados pelo Espírito',
    texto:
        'Em Antioquia, enquanto a comunidade celebra o culto e '
        'jejua, o Espírito Santo separa Barnabé e Saulo para a '
        'missão; depois de rezar, impõem as mãos sobre eles e os '
        'enviam. A missão não nasce de iniciativa isolada, mas da '
        'oração e do envio da Igreja. Todo cristão é enviado, e '
        'ninguém anuncia o Evangelho em nome próprio.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 14,
    inicio: 21,
    fim: 28,
    titulo: 'Presbíteros para as comunidades',
    texto:
        'Paulo e Barnabé voltam às cidades onde anunciaram o '
        'Evangelho, fortalecem os discípulos, exortam à '
        'perseverança e constituem presbíteros em cada comunidade, '
        'com oração e jejum. A fé precisa de pastores e de '
        'estrutura para amadurecer, sobretudo nas tribulações. A '
        'Igreja cuida dos seus filhos também organizando o '
        'serviço e confiando todos ao Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 15,
    inicio: 6,
    fim: 12,
    titulo: 'O Concílio de Jerusalém',
    texto:
        'Reunidos em Jerusalém, os apóstolos e presbíteros '
        'escutam Pedro lembrar que Deus purificou pelo Espírito '
        'os corações dos pagãos mediante a fé. A Igreja discerne '
        'unida, sem impor fardos que escondam a graça de Cristo. '
        'É assim que ela caminha até hoje: escuta a Palavra, '
        'acolhe o testemunho e decide em comunhão, guiada pelo '
        'Espírito Santo.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 15,
    inicio: 28,
    fim: 29,
    titulo: 'Pareceu bem ao Espírito',
    texto:
        'A decisão de Jerusalém é comunicada com palavras que '
        'resumem a vida da Igreja: pareceu bem ao Espírito Santo '
        'e a nós. Nem decisão humana sem Deus, nem espera passiva '
        'sem responsabilidade: o Espírito guia os pastores em '
        'comunhão. Obedecer à Igreja, quando ela ensina na fé, é '
        'caminhar com segurança e guardar a unidade dos irmãos.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 16,
    inicio: 25,
    fim: 34,
    titulo: 'Cânticos na prisão',
    texto:
        'Presos em Filipos, Paulo e Silas rezam e cantam a Deus '
        'no meio da noite, e o terremoto abre as portas sem que '
        'fujam. O carcereiro, tocado, crê no Senhor Jesus e é '
        'batizado com toda a sua casa, cheio de alegria. A fé '
        'verdadeira louva na dor, não se vinga e leva a salvação '
        'à família inteira.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 17,
    inicio: 22,
    fim: 31,
    titulo: 'No Areópago',
    texto:
        'Diante dos filósofos de Atenas, Paulo parte do altar ao '
        'deus desconhecido e anuncia o Criador que dá vida a '
        'todos, chama à conversão e ressuscitou Jesus dos mortos. '
        'A fé dialoga com a cultura sem esconder o essencial: '
        'Cristo ressuscitado e o juízo que vem. Anunciar hoje pede '
        'a mesma inteligência, respeito e coragem apostólica.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 18,
    inicio: 9,
    fim: 11,
    titulo: 'Não tenhas medo',
    texto:
        'Em Corinto, o Senhor encoraja Paulo numa visão: não '
        'tenhas medo, continua a falar, porque tenho um povo '
        'numeroso nesta cidade. Paulo permanece ali ensinando a '
        'Palavra de Deus. Quantas vezes também queremos desistir '
        'diante da oposição; Cristo conhece os corações que nos '
        'esperam e sustenta quem persevera na missão recebida.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 19,
    inicio: 1,
    fim: 7,
    titulo: 'Batizados em nome de Jesus',
    texto:
        'Em Éfeso, Paulo encontra discípulos que só conheciam o '
        'batismo de João; anuncia Jesus, eles são batizados em '
        'seu nome e, com a imposição das mãos, recebem o '
        'Espírito Santo. A fé cristã é dom completo de Cristo, '
        'não apenas boa vontade ou arrependimento. Nos sacramentos '
        'da iniciação, Deus nos faz filhos e nos enche do seu '
        'Espírito.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 20,
    inicio: 7,
    fim: 12,
    titulo: 'A fração do pão no domingo',
    texto:
        'No primeiro dia da semana, os discípulos se reúnem para '
        'a fração do pão e Paulo prolonga o ensinamento até a '
        'noite. É a assembleia dominical da Igreja nascente: '
        'Palavra e Eucaristia no dia do Senhor ressuscitado. O '
        'jovem Êutico, caído e recolhido com vida, lembra que '
        'Cristo restaura quem parece perdido. O domingo é o '
        'coração da semana cristã.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 20,
    inicio: 28,
    fim: 32,
    titulo: 'Cuidai do rebanho',
    texto:
        'Paulo se despede dos presbíteros de Éfeso pedindo que '
        'cuidem de si e de todo o rebanho, pois o Espírito Santo '
        'os constituiu guardiões da Igreja de Deus, adquirida com '
        'o sangue do seu Filho. O ministério pastoral é vigilância '
        'e entrega, não poder para si. Rezemos pelos nossos '
        'padres e bispos, para que guardem a fé com humildade.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 21,
    inicio: 10,
    fim: 14,
    titulo: 'Faça-se a vontade do Senhor',
    texto:
        'O profeta Ágabo anuncia as prisões que esperam Paulo em '
        'Jerusalém, e os irmãos tentam dissuadi-lo. Paulo responde '
        'que está pronto não só para ser preso, mas para morrer '
        'pelo nome do Senhor Jesus, e todos concluem: faça-se a '
        'vontade do Senhor. A obediência a Deus pode custar caro, '
        'mas nunca é caminho de tristeza sem esperança.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 22,
    inicio: 6,
    fim: 16,
    titulo: 'Paulo conta sua conversão',
    texto:
        'Diante do povo, Paulo conta como a luz de Damasco o '
        'cegou e como Ananias lhe anunciou a missão e o Batismo '
        'para lavar os pecados, invocando o nome do Senhor. O '
        'testemunho pessoal, sem esconder o passado, se torna '
        'anúncio da misericórdia. Também a nossa história, tocada '
        'pela graça, pode ajudar outros a encontrar Cristo e a '
        'Igreja.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 23,
    inicio: 11,
    fim: 11,
    titulo: 'Coragem, Paulo',
    texto:
        'Na noite seguinte ao tumulto no tribunal, o Senhor se '
        'coloca ao lado de Paulo e o encoraja: assim como '
        'testemunhaste em Jerusalém, é preciso testemunhar também '
        'em Roma. Jesus não promete livrar o apóstolo de toda '
        'provação, mas garante sua presença e dá sentido ao '
        'caminho. Na prisão e na incerteza, o Senhor continua ao '
        'lado dos seus.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 24,
    inicio: 14,
    fim: 16,
    titulo: 'Esperança na ressurreição',
    texto:
        'Diante do governador Félix, Paulo confessa a fé no Deus '
        'dos seus pais, crê em tudo o que está na Lei e nos '
        'Profetas e espera a ressurreição dos justos e dos '
        'injustos. Por isso procura manter a consciência sem '
        'ofensa diante de Deus e dos homens. A esperança na vida '
        'eterna torna a vida presente mais reta e corajosa.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 25,
    inicio: 10,
    fim: 12,
    titulo: 'Apelo a César',
    texto:
        'Paulo, cidadão romano, apela para César e não aceita ser '
        'entregue a um julgamento injusto. Deus se serve também '
        'dos caminhos humanos e das leis para conduzir o apóstolo '
        'a Roma, centro do império. A providência não dispensa a '
        'prudência: defender os próprios direitos com justiça pode '
        'servir à missão e proteger a verdade.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 26,
    inicio: 16,
    fim: 18,
    titulo: 'Abrir os olhos',
    texto:
        'Diante do rei Agripa, Paulo recorda a missão recebida de '
        'Jesus: abrir os olhos dos povos, para que se convertam '
        'das trevas à luz e recebam o perdão dos pecados e a '
        'herança entre os santificados pela fé. Evangelizar é '
        'ajudar pessoas concretas a sair da escuridão. Ninguém '
        'está condenado a viver longe da luz de Cristo.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 27,
    inicio: 21,
    fim: 26,
    titulo: 'Confiança na tempestade',
    texto:
        'No meio da tempestade, Paulo anima os companheiros de '
        'viagem: o anjo de Deus lhe garantiu que chegará a César '
        'e que todos serão salvos, por isso é preciso ter coragem '
        'e crer na palavra recebida. A fé não nega o perigo, mas '
        'não se entrega ao desespero. Quem confia em Deus também '
        'sustenta os outros na hora difícil.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 28,
    inicio: 23,
    fim: 28,
    titulo: 'A salvação chega aos pagãos',
    texto:
        'Em Roma, Paulo expõe o Reino de Deus a partir de Moisés '
        'e dos Profetas; alguns creem, outros não. Então anuncia '
        'que a salvação de Deus foi enviada aos pagãos, que a '
        'escutarão. A Palavra nunca fica presa à recusa de '
        'alguns: continua a procurar corações abertos. A Igreja '
        'anuncia a todos, sem desanimar diante da incredulidade.',
  ),
  ComentarioVersiculo(
    livro: 'ACT',
    capitulo: 28,
    inicio: 30,
    fim: 31,
    titulo: 'Sem impedimento',
    texto:
        'O livro termina com Paulo em Roma, acolhendo todos os '
        'que o procuram, anunciando o Reino de Deus e ensinando o '
        'Senhor Jesus Cristo com toda a liberdade, sem '
        'impedimento. Atos não tem ponto final porque a missão da '
        'Igreja continua em cada geração. Agora é a nossa vez de '
        'acolher, anunciar e viver o Evangelho com coragem.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 1,
    inicio: 16,
    fim: 17,
    titulo: 'O Evangelho que salva',
    texto:
        'Paulo não se envergonha do Evangelho porque nele Deus age '
        'para salvar judeus e gregos. A justiça de Deus não é '
        'prêmio conquistado por esforço humano: é dom revelado em '
        'Cristo e acolhido pela fé. Essa fé, porém, é viva; recebe '
        'a graça, transforma o coração e se mostra na caridade e na '
        'obediência diária.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 1,
    inicio: 18,
    fim: 25,
    titulo: 'Trocar Deus pela criatura',
    texto:
        'A criação permite reconhecer o poder e a divindade do '
        'Criador, mas o coração humano pode abafar essa verdade. A '
        'idolatria começa quando trocamos Deus por qualquer '
        'criatura: dinheiro, prazer, poder ou a própria imagem. '
        'Paulo mostra que esse desvio obscurece a razão e desordena '
        'a vida. Voltar a adorar o Criador é recuperar a verdade '
        'sobre nós mesmos.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 2,
    inicio: 1,
    fim: 11,
    titulo: 'Juízo sem parcialidade',
    texto:
        'Paulo desmascara quem julga os outros praticando o mesmo '
        'mal. A paciência de Deus não é aprovação do pecado, mas '
        'tempo oferecido para a conversão. No juízo, Deus '
        'retribuirá a cada um segundo as suas obras, sem '
        'parcialidade entre judeu e grego. A graça não anula a '
        'responsabilidade: quem persevera no bem, sustentado por '
        'ela, caminha para a vida eterna.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 2,
    inicio: 17,
    fim: 29,
    titulo: 'Circuncisão do coração',
    texto:
        'Conhecer a Lei e ensinar os outros não basta se a vida '
        'contradiz o que se anuncia. Paulo critica a segurança '
        'apenas exterior: o sinal da aliança sem obediência perde o '
        'sentido. Deus procura a circuncisão do coração, obra do '
        'Espírito, que corta o orgulho e a infidelidade. A fé '
        'verdadeira aparece primeiro na coerência, antes de buscar '
        'louvor dos homens.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 3,
    inicio: 9,
    fim: 20,
    titulo: 'Todos precisam de salvação',
    texto:
        'Judeus e gregos estão todos sob o pecado, diz Paulo, '
        'reunindo palavras da Escritura que mostram a humanidade '
        'ferida na língua, nos passos e no coração. A Lei revela o '
        'pecado, mas não consegue curá-lo sozinha. Reconhecer essa '
        'verdade não é desespero: é o começo da humildade. Só quem '
        'admite a própria doença procura, com confiança, o médico '
        'que é Cristo.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 3,
    inicio: 21,
    fim: 31,
    titulo: 'Justificados pela graça',
    texto:
        'Agora a justiça de Deus se revela em Cristo: todos '
        'pecaram, mas são justificados gratuitamente pela graça, '
        'mediante a redenção no sangue de Jesus. A fé acolhe esse '
        'dom e exclui toda vanglória; não é fé morta ou apenas '
        'ideia, mas confiança que se entrega e opera pela caridade. '
        'Assim a Lei não é anulada: seu sentido se cumpre no amor.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 4,
    inicio: 1,
    fim: 8,
    titulo: 'A fé de Abraão',
    texto:
        'Abraão não apresentou a Deus um salário a cobrar, mas creu '
        'na promessa, e isso lhe foi contado como justiça. Paulo '
        'une Abraão e Davi para mostrar que o perdão é dom, não '
        'compra. A fé católica não despreza as obras; ela sabe que '
        'nenhuma obra anterior obriga Deus. Primeiro vem a graça '
        'que perdoa e regenera; depois, a vida nova frutifica.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 4,
    inicio: 18,
    fim: 25,
    titulo: 'Esperar contra a esperança',
    texto:
        'Diante do corpo envelhecido e do ventre estéril de Sara, '
        'Abraão creu esperando contra toda esperança e deu glória a '
        'Deus. Sua fé não negava a realidade, mas confiava no poder '
        'de quem prometeu. Paulo liga essa fé à nossa: cremos no '
        'Deus que ressuscitou Jesus, entregue por nossos pecados e '
        'ressuscitado para nossa justificação. A esperança cristã '
        'nasce da ressurreição.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 5,
    inicio: 1,
    fim: 11,
    titulo: 'Paz e reconciliação',
    texto:
        'Justificados pela fé, temos paz com Deus e acesso à graça. '
        'Até as tribulações podem produzir perseverança e '
        'esperança, porque o amor de Deus foi derramado em nossos '
        'corações pelo Espírito Santo. A prova maior é esta: Cristo '
        'morreu por nós quando ainda éramos pecadores. '
        'Reconciliados pela sua morte, somos chamados a viver da '
        'sua vida, sem medo e com gratidão.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 5,
    inicio: 12,
    fim: 21,
    titulo: 'Adão e Cristo',
    texto:
        'Por Adão entraram no mundo o pecado e a morte, que atingem '
        'toda a humanidade; por Cristo, novo Adão, a graça '
        'superabunda e traz justificação e vida. O dom é maior que '
        'a queda: onde o pecado abundou, a graça transbordou. '
        'Receber esse dom não é ficar passivo, mas deixar a graça '
        'reinar em nós pela justiça, até a vida eterna.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 6,
    inicio: 1,
    fim: 11,
    titulo: 'Batizados em Cristo',
    texto:
        'Se a graça abunda, podemos continuar no pecado? De modo '
        'nenhum, responde Paulo. No batismo fomos sepultados com '
        'Cristo na morte para viver uma vida nova: o velho homem '
        'foi crucificado e já não somos escravos do pecado. O '
        'batismo regenera de verdade, une a Cristo morto e '
        'ressuscitado. Cada dia, devemos considerar-nos mortos para '
        'o pecado e vivos para Deus.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 6,
    inicio: 12,
    fim: 23,
    titulo: 'Servos da justiça',
    texto:
        'A liberdade cristã não é fazer tudo o que o desejo manda, '
        'mas pertencer a Deus e oferecer os membros como '
        'instrumentos de justiça. Quem se entrega ao pecado volta à '
        'escravidão e colhe a morte; quem, libertado pela graça, '
        'obedece de coração, frutifica em santidade. O salário do '
        'pecado é a morte; a vida eterna é dom gratuito de Deus em '
        'Cristo.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 7,
    inicio: 14,
    fim: 25,
    titulo: 'A luta interior',
    texto:
        'Paulo descreve a experiência de quem quer o bem, mas sente '
        'outra força arrastando para o mal. A Lei é boa e '
        'espiritual, porém a natureza ferida não consegue cumpri-la '
        'sozinha. Esse grito, quem me libertará, não termina em '
        'desespero: a resposta é a graça de Deus por Jesus Cristo. '
        'A luta continua, mas já não lutamos sozinhos nem sem '
        'esperança.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 8,
    inicio: 1,
    fim: 11,
    titulo: 'Viver segundo o Espírito',
    texto:
        'Para os que estão em Cristo já não há condenação, porque o '
        'Espírito da vida liberta da lei do pecado e da morte. Deus '
        'enviou o Filho para condenar o pecado e cumprir em nós a '
        'justiça da Lei. Viver segundo o Espírito é deixar que ele '
        'habite em nós, oriente a mente e prepare até o corpo '
        'mortal para a ressurreição.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 8,
    inicio: 14,
    fim: 27,
    titulo: 'Filhos que esperam',
    texto:
        'Guiados pelo Espírito, somos filhos de Deus e clamamos: '
        'Abba, Pai. Herdeiros com Cristo, participamos também dos '
        'seus sofrimentos, na esperança da glória. Toda a criação '
        'geme como em dores de parto, e nós gememos aguardando a '
        'redenção do corpo. Quando nem sabemos rezar, o próprio '
        'Espírito intercede por nós segundo a vontade de Deus. A '
        'esperança sustenta a espera.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 8,
    inicio: 31,
    fim: 39,
    titulo: 'Nada nos separa',
    texto:
        'Se Deus é por nós, quem será contra nós? Ele não poupou o '
        'próprio Filho e, com ele, nos dá todas as coisas. Cristo '
        'morreu, ressuscitou e intercede por nós; por isso '
        'tribulação, perseguição ou espada não nos separam do seu '
        'amor. Essa certeza não dispensa a fidelidade, mas consola '
        'no combate: em Cristo somos mais que vencedores pelo amor '
        'que nos amou.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 9,
    inicio: 1,
    fim: 5,
    titulo: 'Dor por Israel',
    texto:
        'Paulo abre o coração: sente grande tristeza por seus '
        'irmãos israelitas e chegaria a desejar ser separado de '
        'Cristo por eles. Recorda os dons de Israel: adoção, '
        'glória, alianças, Lei, culto, promessas, patriarcas e, '
        'segundo a carne, o próprio Cristo. A Igreja não esquece '
        'essa raiz. Falar de Israel exige reverência, gratidão e '
        'oração, nunca desprezo.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 9,
    inicio: 25,
    fim: 33,
    titulo: 'A pedra de tropeço',
    texto:
        'Paulo cita Oseias e Isaías para mostrar que Deus chama '
        'também os gentios a serem seu povo e conserva um resto de '
        'Israel. O tropeço acontece quando se busca a justiça como '
        'conquista das próprias obras, e não como dom acolhido pela '
        'fé em Cristo, pedra posta em Sião. Quem nele crê não será '
        'decepcionado: a salvação é graça recebida com humildade.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 10,
    inicio: 5,
    fim: 13,
    titulo: 'Confessar Jesus Senhor',
    texto:
        'A palavra da fé está perto, na boca e no coração: crer que '
        'Deus ressuscitou Jesus e confessá-lo como Senhor. Paulo '
        'não propõe uma fórmula mágica, mas a fé viva da Igreja, '
        'que nasce da escuta, se professa publicamente e se vive no '
        'batismo e na caridade. Judeu ou grego, todo aquele que '
        'invoca o nome do Senhor encontra nele salvação.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 10,
    inicio: 14,
    fim: 17,
    titulo: 'A fé vem da escuta',
    texto:
        'Como invocarão aquele em quem não creram, e como crerão se '
        'ninguém anunciar? Paulo mostra a cadeia da missão: Deus '
        'envia, a Igreja anuncia, as pessoas escutam e a fé nasce. '
        'A fé não é invenção individual; é resposta à palavra '
        'recebida. Por isso anunciar o Evangelho da paz é serviço '
        'essencial, e escutá-lo com o coração aberto é graça a '
        'acolher.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 11,
    inicio: 11,
    fim: 24,
    titulo: 'A oliveira enxertada',
    texto:
        'A queda de parte de Israel abriu caminho para a salvação '
        'dos gentios, mas Paulo proíbe todo orgulho: os gentios são '
        'ramos de oliveira brava enxertados na oliveira boa e '
        'sustentados pela raiz. Permanecer na fé pede humildade e '
        'temor, não superioridade. Deus pode enxertar de novo os '
        'ramos naturais. A história da salvação é obra da '
        'misericórdia, não troféu de ninguém.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 11,
    inicio: 25,
    fim: 36,
    titulo: 'Dons irrevogáveis',
    texto:
        'Paulo fala de um mistério: endurecimento parcial de '
        'Israel, plenitude dos gentios e misericórdia para todos. '
        'Os dons e o chamado de Deus são irrevogáveis, e Israel '
        'continua amado por causa dos patriarcas. Diante de '
        'caminhos tão profundos, a resposta não é curiosidade '
        'soberba, mas adoração: dele, por ele e para ele são todas '
        'as coisas. A ele, a glória para sempre.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 12,
    inicio: 1,
    fim: 8,
    titulo: 'Sacrifício vivo, um só corpo',
    texto:
        'Pelas misericórdias de Deus, Paulo pede que ofereçamos o '
        'corpo como sacrifício vivo e renovemos a mente, sem nos '
        'conformar com este mundo. Em Cristo somos um só corpo, '
        'membros uns dos outros, com dons diferentes segundo a '
        'graça: servir, ensinar, exortar, repartir, presidir e '
        'exercer misericórdia. Nenhum dom é para exibição; todos '
        'existem para edificar a Igreja na caridade.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 12,
    inicio: 9,
    fim: 21,
    titulo: 'Vencer o mal com o bem',
    texto:
        'A caridade cristã é sem hipocrisia: odeia o mal, apega-se '
        'ao bem, honra os outros, persevera na oração, pratica a '
        'hospitalidade e chora com os que choram. Paulo manda '
        'abençoar quem persegue, não pagar mal com mal e alimentar '
        'até o inimigo. Não se deixar vencer pelo mal, mas vencer o '
        'mal com o bem, é o rosto concreto da vida nova.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 13,
    inicio: 1,
    fim: 7,
    titulo: 'Autoridade e consciência',
    texto:
        'Paulo ensina a respeitar as autoridades e a cumprir '
        'deveres como impostos, porque a ordem pública serve ao bem '
        'comum e a consciência importa. Isso não transforma nenhum '
        'governante em deus, nem obriga a obedecer a ordens '
        'injustas contra Deus. A fé forma cidadãos responsáveis: '
        'dão a cada um o que é devido, trabalham pelo bem e mantêm '
        'a consciência livre diante do Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 13,
    inicio: 8,
    fim: 14,
    titulo: 'O amor cumpre a Lei',
    texto:
        'A única dívida permanente é amar o próximo, porque quem '
        'ama cumpriu a Lei: os mandamentos se resumem no amor, que '
        'não faz mal ao outro. Paulo une isso à vigilância: a noite '
        'avança, o dia se aproxima, é hora de despertar, deixar as '
        'obras das trevas e revestir-se de Cristo. A moral cristã é '
        'luz vivida no corpo, nos hábitos e nas relações.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 14,
    inicio: 1,
    fim: 12,
    titulo: 'Acolher sem julgar',
    texto:
        'Diante de questões de comida e dias, Paulo manda acolher o '
        'irmão fraco na fé sem desprezo nem julgamento. Cada um age '
        'diante do Senhor, a quem prestará contas, e Deus pode '
        'sustentar o seu servo. A unidade da Igreja não se constrói '
        'esmagando consciências, mas reconhecendo que, vivendo ou '
        'morrendo, somos do Senhor. A caridade protege a comunhão '
        'também nas diferenças.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 14,
    inicio: 13,
    fim: 23,
    titulo: 'Não escandalizar o irmão',
    texto:
        'Ter razão numa questão de comida não autoriza destruir o '
        'irmão por quem Cristo morreu. O Reino de Deus não é comida '
        'nem bebida, mas justiça, paz e alegria no Espírito Santo. '
        'Paulo pede buscar a paz e a edificação mútua, respeitando '
        'a consciência alheia. A liberdade cristã amadurece quando '
        'sabe renunciar a um direito para não fazer o outro '
        'tropeçar.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 15,
    inicio: 1,
    fim: 7,
    titulo: 'Suportar os fracos',
    texto:
        'Os fortes devem suportar as fraquezas dos fracos e não '
        'agradar a si mesmos, a exemplo de Cristo, que não buscou o '
        'próprio agrado. As Escrituras foram escritas para nosso '
        'ensino e esperança. Paulo deseja uma comunidade unânime, a '
        'uma só voz glorificando a Deus, que acolhe os outros como '
        'Cristo nos acolheu. A força verdadeira se mostra '
        'carregando o irmão.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 15,
    inicio: 8,
    fim: 13,
    titulo: 'Esperança para os gentios',
    texto:
        'Cristo tornou-se servo dos circuncisos para confirmar as '
        'promessas feitas aos pais e, ao mesmo tempo, abrir aos '
        'gentios a glorificação de Deus por sua misericórdia. Paulo '
        'costura citações que mostram judeus e gentios louvando '
        'juntos. Sua oração final resume o desejo: que o Deus da '
        'esperança nos encha de alegria e paz, transbordando pelo '
        'poder do Espírito Santo.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 16,
    inicio: 1,
    fim: 16,
    titulo: 'Uma Igreja de nomes',
    texto:
        'As saudações finais revelam uma Igreja feita de pessoas '
        'concretas: Febe, serva da Igreja de Cencreia; Prisca e '
        'Áquila, que arriscaram a vida; a Igreja reunida na casa '
        'deles; Maria, Trifena, Trifosa e Pérside, que trabalharam '
        'muito no Senhor. Paulo conhece nomes, histórias e '
        'serviços. A fé se vive em comunidade, com gratidão por '
        'quem trabalha, acolhe e persevera.',
  ),
  ComentarioVersiculo(
    livro: 'ROM',
    capitulo: 16,
    inicio: 17,
    fim: 20,
    titulo: 'Vigiar a unidade',
    texto:
        'Paulo encerra com um alerta: afastar-se de quem causa '
        'divisões contrárias à doutrina recebida e engana os '
        'inocentes com palavras suaves. Pede sabedoria para o bem e '
        'inocência para o mal. A promessa consola a comunidade '
        'obediente: o Deus da paz esmagará Satanás debaixo dos pés '
        'dela. Guardar a unidade e a verdade é também caminho de '
        'santidade e de paz.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 1,
    inicio: 18,
    fim: 25,
    titulo: 'A palavra da cruz',
    texto:
        'Para quem busca sinais espetaculares ou sabedoria '
        'humana, Cristo crucificado parece escândalo e loucura. '
        'Para quem crê, porém, a cruz é poder e sabedoria de '
        'Deus: nela o amor vence o pecado sem violência e salva '
        'quem não podia salvar-se. Deus não se impõe pela força; '
        'entrega-se. A fé cristã nasce desse olhar: reconhecer no '
        'Crucificado o Senhor da vida.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 1,
    inicio: 26,
    fim: 31,
    titulo: 'Gloriar-se no Senhor',
    texto:
        'Paulo lembra que a comunidade não foi formada por muitos '
        'poderosos, sábios ou nobres segundo o mundo. Deus '
        'escolhe o que parece fraco e desprezado para confundir o '
        'orgulho humano e mostrar que a salvação é graça, não '
        'mérito. Em Cristo recebemos sabedoria, justiça, '
        'santificação e redenção. Por isso, quem se gloria não '
        'exibe a si mesmo: gloria-se somente no Senhor.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 2,
    inicio: 10,
    fim: 16,
    titulo: 'A mente de Cristo',
    texto:
        'As profundezas de Deus não se alcançam só com '
        'inteligência ou curiosidade: são reveladas pelo Espírito '
        'Santo, que sonda tudo e nos faz conhecer os dons '
        'recebidos gratuitamente. Quem vive segundo o Espírito '
        'aprende a discernir as coisas espirituais e recebe, pela '
        'graça, a mente de Cristo. A vida cristã é deixar-se '
        'guiar por ele, e não apenas acumular informações sobre '
        'Deus.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 3,
    inicio: 5,
    fim: 11,
    titulo: 'Um só fundamento',
    texto:
        'Paulo e Apolo são apenas servos: um planta, outro rega, '
        'mas quem faz crescer é Deus. A Igreja não pertence a '
        'pregadores, grupos ou preferências pessoais, e ninguém '
        'deve apoiar a fé em pessoas. Ministros passam, '
        'comunidades mudam, mas o fundamento permanece um só: '
        'Jesus Cristo. Construir sobre ele, com humildade e '
        'comunhão, é o que dá firmeza à vida cristã.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 3,
    inicio: 16,
    fim: 17,
    titulo: 'Templo de Deus',
    texto:
        'Paulo chama a comunidade de templo de Deus porque o '
        'Espírito Santo habita nela. Não se trata só de um '
        'edifício, mas das pessoas reunidas em Cristo, chamadas a '
        'viver em santidade e unidade. Divisões, desprezo e '
        'escândalo ferem esse templo. Cuidar da Igreja é cuidar '
        'dos irmãos, proteger a comunhão e deixar que Deus seja '
        'honrado no meio do seu povo.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 5,
    inicio: 6,
    fim: 8,
    titulo: 'Cristo, nossa Páscoa',
    texto:
        'Um pouco de fermento leveda toda a massa: o mal tolerado '
        'na comunidade acaba contaminando a todos. Paulo pede '
        'tirar o velho fermento da maldade para celebrar a festa '
        'com sinceridade e verdade, porque Cristo, nossa Páscoa, '
        'já foi imolado. A vida nova recebida no batismo pede '
        'conversão contínua: deixar o pecado para trás e viver '
        'como massa nova, livre e santa.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 6,
    inicio: 15,
    fim: 20,
    titulo: 'O corpo é do Senhor',
    texto:
        'O corpo não é um objeto descartável nem pertence só aos '
        'nossos desejos: é membro de Cristo e templo do Espírito '
        'Santo. Por isso Paulo rejeita a impureza, que usa o '
        'outro e rompe a comunhão com o Senhor. Fomos comprados '
        'por alto preço, o sangue de Cristo. Glorificar a Deus no '
        'corpo é viver a sexualidade, a saúde e as escolhas com '
        'pureza, respeito e gratidão.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 7,
    inicio: 32,
    fim: 35,
    titulo: 'Coração indiviso',
    texto:
        'Paulo apresenta o celibato por causa do Reino como um '
        'dom: quem não se casa pode dedicar-se às coisas do '
        'Senhor com coração menos dividido. Não é desprezo pelo '
        'matrimônio, que é santo, mas um caminho de entrega total '
        'a Deus e ao serviço dos irmãos. Cada vocação, vivida com '
        'fidelidade, é resposta de amor: o essencial é pertencer '
        'ao Senhor sem reservas.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 8,
    inicio: 9,
    fim: 13,
    titulo: 'A liberdade e o irmão',
    texto:
        'Conhecer a verdade não basta se a nossa liberdade faz '
        'tropeçar um irmão mais fraco, por quem Cristo morreu. '
        'Paulo prefere renunciar a um direito legítimo a ferir a '
        'consciência do outro e pecar contra Cristo. A caridade '
        'põe limite à liberdade: antes de perguntar se posso, '
        'pergunto se edifica, se escandaliza, se ajuda o irmão a '
        'permanecer firme na fé.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 9,
    inicio: 19,
    fim: 23,
    titulo: 'Tudo para todos',
    texto:
        'Livre de todos, Paulo faz-se servo de todos para ganhar '
        'o maior número para Cristo: com os judeus, como judeu; '
        'com os fracos, como fraco. Não é fingimento nem mudar o '
        'Evangelho conforme o público, mas aproximar-se de cada '
        'pessoa com respeito para anunciar a mesma salvação. '
        'Evangelizar é sair de si, escutar culturas e feridas, e '
        'tornar-se ponte, nunca barreira.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 10,
    inicio: 16,
    fim: 17,
    titulo: 'Um só pão, um só corpo',
    texto:
        'O cálice da bênção é comunhão com o sangue de Cristo e o '
        'pão partido é comunhão com o seu corpo: na Eucaristia '
        'recebemos realmente o Senhor que se entregou por nós. E '
        'porque há um só pão, nós, sendo muitos, formamos um só '
        'corpo. Comungar não é ato isolado: une-nos a Cristo e '
        'obriga-nos a viver como irmãos, sem divisões nem '
        'indiferença.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 11,
    inicio: 23,
    fim: 26,
    titulo: 'Recebi e vos transmiti',
    texto:
        'Paulo transmite o que recebeu do Senhor: na noite da '
        'traição, Jesus tomou o pão e o cálice e mandou fazer '
        'isto em sua memória. A Igreja guarda fielmente esse '
        'mandato em cada missa, onde o sacrifício da cruz se '
        'torna presente e anunciamos a morte do Senhor até que '
        'ele venha. A Eucaristia é dom recebido, não invenção '
        'nossa: acolhe-se com fé e gratidão.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 11,
    inicio: 27,
    fim: 29,
    titulo: 'Comungar com dignidade',
    texto:
        'Quem come do pão e bebe do cálice indignamente torna-se '
        'culpado em relação ao corpo e ao sangue do Senhor. Por '
        'isso Paulo manda examinar-se antes de comungar e '
        'discernir o corpo de Cristo, presente na Eucaristia e '
        'também nos irmãos. A comunhão pede fé, conversão e, '
        'quando há pecado grave, reconciliação sacramental. '
        'Aproximar-se da mesa santa é graça imensa e '
        'responsabilidade séria.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 12,
    inicio: 4,
    fim: 11,
    titulo: 'Dons do mesmo Espírito',
    texto:
        'Há diversidade de dons, ministérios e atividades, mas é '
        'o mesmo Espírito, o mesmo Senhor e o mesmo Deus que '
        'opera tudo em todos. Sabedoria, fé, cura, profecia e '
        'discernimento são dados para o bem comum, não para '
        'exibição pessoal. Ninguém recebe tudo; cada um recebe '
        'algo para servir. Reconhecer os carismas dos outros, sem '
        'inveja nem competição, faz a Igreja crescer em unidade.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 12,
    inicio: 12,
    fim: 27,
    titulo: 'Muitos membros, um Corpo',
    texto:
        'Como o corpo é um e tem muitos membros, assim também '
        'Cristo: batizados num só Espírito, judeus ou gregos, '
        'escravos ou livres, formamos um só Corpo, a Igreja. '
        'Nenhum membro pode dizer ao outro que não precisa dele; '
        'os mais fracos são necessários e merecem maior honra. Se '
        'um sofre, todos sofrem; se um é honrado, todos se '
        'alegram. Unidade não é uniformidade: é comunhão na '
        'diversidade.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 13,
    inicio: 1,
    fim: 7,
    titulo: 'Sem caridade, nada',
    texto:
        'Línguas, profecia, conhecimento, fé capaz de mover '
        'montanhas e até entregar o corpo: sem caridade, tudo '
        'isso nada vale e nada aproveita. A caridade é paciente e '
        'prestativa, não inveja, não se orgulha, não busca o '
        'próprio interesse, não guarda rancor. Alegra-se com a '
        'verdade e tudo desculpa, crê, espera e suporta. É o '
        'retrato de Cristo e a medida de toda vida cristã.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 13,
    inicio: 8,
    fim: 13,
    titulo: 'O maior é a caridade',
    texto:
        'A caridade nunca passará. Profecias, línguas e '
        'conhecimento são parciais e cessarão quando vier o que é '
        'perfeito; agora vemos como em espelho, de modo confuso, '
        'mas um dia veremos face a face. Permanecem a fé, a '
        'esperança e a caridade, e a maior delas é a caridade, '
        'porque ela já é a vida do céu começada na terra, o amor '
        'que não terá fim.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 14,
    inicio: 26,
    fim: 33,
    titulo: 'Deus de paz e de ordem',
    texto:
        'Na assembleia, cada dom deve servir à edificação de '
        'todos: salmo, ensino, revelação e interpretação têm seu '
        'lugar, com ordem e discernimento. Paulo não apaga os '
        'carismas; ordena-os à caridade e à paz, para que todos '
        'aprendam e sejam consolados. Deus não é Deus de '
        'confusão, mas de paz. Culto verdadeiro une fervor do '
        'Espírito, escuta dos irmãos e reverência.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 15,
    inicio: 3,
    fim: 8,
    titulo: 'Entreguei o que recebi',
    texto:
        'Paulo entrega o coração da fé que ele mesmo recebeu: '
        'Cristo morreu pelos nossos pecados segundo as '
        'Escrituras, foi sepultado, ressuscitou ao terceiro dia e '
        'apareceu a Cefas, aos Doze, a muitos irmãos e por fim ao '
        'próprio Paulo. A ressurreição não é ideia inventada '
        'depois, mas testemunho transmitido desde o início. Nossa '
        'fé apoia-se nesse acontecimento e nessa cadeia fiel de '
        'testemunhas.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 15,
    inicio: 20,
    fim: 28,
    titulo: 'Cristo, as primícias',
    texto:
        'Cristo ressuscitou como primícias dos que adormeceram: a '
        'sua vitória é o começo e a garantia da ressurreição dos '
        'que lhe pertencem. Como em Adão todos morrem, em Cristo '
        'todos serão vivificados, cada um na sua ordem, até que o '
        'último inimigo, a morte, seja destruído e Deus seja tudo '
        'em todos. A esperança cristã não é vaga: tem nome, rosto '
        'e fundamento no Ressuscitado.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 15,
    inicio: 42,
    fim: 49,
    titulo: 'Corpo ressuscitado',
    texto:
        'A ressurreição não é apenas a alma que sobrevive: o '
        'corpo semeado na corrupção ressuscitará incorruptível, '
        'semeado na fraqueza ressuscitará em força, corpo natural '
        'transformado em corpo espiritual. Como trouxemos a '
        'imagem do homem terreno, traremos a imagem do homem '
        'celeste, Cristo. Deus não descarta o corpo que criou e '
        'redimiu; ele o transfigura para a glória. Por isso o '
        'corpo merece respeito já agora.',
  ),
  ComentarioVersiculo(
    livro: '1CO',
    capitulo: 15,
    inicio: 51,
    fim: 57,
    titulo: 'Vitória sobre a morte',
    texto:
        'Eis um mistério: nem todos morreremos, mas todos seremos '
        'transformados, num instante, ao som da trombeta final, e '
        'os mortos ressuscitarão incorruptíveis. Então se '
        'cumprirá a palavra: a morte foi tragada pela vitória. '
        'Onde está, ó morte, a tua vitória? Graças a Deus, que '
        'nos dá a vitória por nosso Senhor Jesus Cristo. Diante '
        'da morte, o cristão chora com esperança, não com '
        'desespero.',
  ),
  ComentarioVersiculo(
    livro: '2CO',
    capitulo: 1,
    inicio: 3,
    fim: 7,
    titulo: 'Deus de toda consolação',
    texto:
        'Bendito seja o Deus e Pai de nosso Senhor Jesus Cristo, '
        'Pai das misericórdias e Deus de toda consolação. Ele nos '
        'consola nas tribulações para que também possamos '
        'consolar os que sofrem, com a mesma consolação recebida. '
        'Os sofrimentos de Cristo transbordam em nós, mas '
        'transborda também o consolo. A dor partilhada na fé não '
        'isola: torna-nos mais capazes de acompanhar, escutar e '
        'sustentar os irmãos.',
  ),
  ComentarioVersiculo(
    livro: '2CO',
    capitulo: 2,
    inicio: 5,
    fim: 11,
    titulo: 'Perdoar e consolar',
    texto:
        'Diante de quem causou tristeza e já foi corrigido, Paulo '
        'pede perdoar e consolar, para que o irmão não seja '
        'consumido por tristeza excessiva, e confirmar-lhe o '
        'amor. A correção na Igreja nunca é vingança: busca '
        'conversão e restauração. Quem não perdoa dá vantagem ao '
        'mal, que se alimenta de rancor e divisão. Perdoar, como '
        'Cristo nos perdoou, fecha a porta ao inimigo e reabre a '
        'comunhão.',
  ),
  ComentarioVersiculo(
    livro: '2CO',
    capitulo: 3,
    inicio: 4,
    fim: 6,
    titulo: 'Nova aliança',
    texto:
        'A confiança de Paulo não vem de si mesmo, mas de Deus, '
        'que o capacitou como ministro da nova aliança: não da '
        'letra que mata, mas do Espírito que vivifica. Não é '
        'desprezo pela Lei, e sim o seu cumprimento em Cristo, '
        'que escreve a vontade de Deus no coração. Ministério '
        'apostólico verdadeiro não se apoia em prestígio humano, '
        'mas na graça que transforma vidas.',
  ),
  ComentarioVersiculo(
    livro: '2CO',
    capitulo: 3,
    inicio: 17,
    fim: 18,
    titulo: 'De glória em glória',
    texto:
        'Onde está o Espírito do Senhor, aí há liberdade: não a '
        'liberdade de fazer qualquer coisa, mas a de filhos '
        'libertados do pecado para amar. Com o rosto descoberto, '
        'contemplando a glória do Senhor, somos transformados na '
        'sua imagem, de glória em glória. A vida cristã é esse '
        'caminho de transformação contínua, pela oração, pelos '
        'sacramentos e pela obediência amorosa, até parecermos '
        'com Cristo.',
  ),
  ComentarioVersiculo(
    livro: '2CO',
    capitulo: 4,
    inicio: 6,
    fim: 10,
    titulo: 'Vasos de barro',
    texto:
        'Deus, que disse brilhe a luz das trevas, fez brilhar em '
        'nossos corações a luz do conhecimento da sua glória no '
        'rosto de Cristo. Esse tesouro, porém, é carregado em '
        'vasos de barro, frágeis e limitados, para que se veja '
        'que a força vem de Deus e não de nós. Atribulados, mas '
        'não esmagados; perseguidos, mas não abandonados: levamos '
        'no corpo a morte de Jesus para que a sua vida se '
        'manifeste.',
  ),
  ComentarioVersiculo(
    livro: '2CO',
    capitulo: 4,
    inicio: 16,
    fim: 18,
    titulo: 'O que é eterno',
    texto:
        'Não desanimamos: ainda que o homem exterior se desgaste, '
        'o interior se renova dia após dia. A tribulação leve e '
        'passageira prepara uma glória eterna e incomparável para '
        'quem fixa os olhos não nas coisas visíveis, que passam, '
        'mas nas invisíveis, que permanecem. Não é fuga da '
        'realidade, mas olhar mais fundo: a vida presente, com '
        'suas dores, não é a última palavra de Deus sobre nós.',
  ),
  ComentarioVersiculo(
    livro: '2CO',
    capitulo: 5,
    inicio: 14,
    fim: 21,
    titulo: 'Nova criatura',
    texto:
        'O amor de Cristo nos impele: um morreu por todos, para '
        'que os que vivem não vivam mais para si, mas para ele. '
        'Quem está em Cristo é nova criatura; o antigo passou e '
        'tudo se fez novo. Deus nos reconciliou consigo por '
        'Cristo e nos confiou o ministério da reconciliação, '
        'fazendo de nós embaixadores que suplicam: '
        'reconciliai-vos com Deus. Aquele que não conheceu pecado '
        'fez-se pecado por nós, para sermos nele justiça de Deus.',
  ),
  ComentarioVersiculo(
    livro: '2CO',
    capitulo: 6,
    inicio: 14,
    fim: 18,
    titulo: 'Templo do Deus vivo',
    texto:
        'Paulo adverte contra alianças que arrastam para longe de '
        'Deus, porque não há comunhão entre luz e trevas nem '
        'acordo entre Cristo e os ídolos. Somos templo do Deus '
        'vivo, que prometeu habitar e andar no meio do seu povo e '
        'ser nosso Pai. Separar-se do mal não é desprezar '
        'pessoas, mas guardar o coração livre para Deus e viver '
        'como filhos e filhas seus, com pureza e confiança.',
  ),
  ComentarioVersiculo(
    livro: '2CO',
    capitulo: 7,
    inicio: 8,
    fim: 10,
    titulo: 'Tristeza que converte',
    texto:
        'Há duas tristezas: a tristeza segundo Deus produz '
        'arrependimento que leva à salvação e não deixa remorso; '
        'a tristeza do mundo produz morte, fechando a pessoa no '
        'desespero ou no orgulho ferido. Paulo alegra-se não por '
        'ter entristecido os coríntios, mas porque a tristeza os '
        'levou à conversão. Reconhecer o pecado com dor sincera, '
        'e não só com vergonha, abre caminho para a misericórdia '
        'e para a vida nova.',
  ),
  ComentarioVersiculo(
    livro: '2CO',
    capitulo: 8,
    inicio: 9,
    fim: 15,
    titulo: 'Rico que se fez pobre',
    texto:
        'Conheceis a graça de nosso Senhor Jesus Cristo: sendo '
        'rico, fez-se pobre por amor de nós, para nos enriquecer '
        'com a sua pobreza. A partilha cristã nasce desse '
        'exemplo: dar conforme o que se tem, com prontidão, para '
        'que haja igualdade e ninguém passe necessidade enquanto '
        'outros têm sobra. Generosidade não é esmola de '
        'superioridade, mas comunhão: hoje a nossa abundância '
        'socorre a falta do irmão, amanhã a dele socorrerá a '
        'nossa.',
  ),
  ComentarioVersiculo(
    livro: '2CO',
    capitulo: 11,
    inicio: 23,
    fim: 29,
    titulo: 'As marcas do apóstolo',
    texto:
        'Ao defender seu ministério, Paulo não exibe títulos, mas '
        'trabalhos, prisões, açoites, naufrágios, fome, frio e a '
        'preocupação diária por todas as igrejas. Quem é fraco '
        'sem que ele também se sinta fraco? O apostolado '
        'verdadeiro carrega as marcas da cruz e um coração de pai '
        'pelos fiéis. Autoridade na Igreja mede-se pela entrega e '
        'pelo cuidado, não pelo brilho pessoal nem pelo poder '
        'sobre os outros.',
  ),
  ComentarioVersiculo(
    livro: '2CO',
    capitulo: 12,
    inicio: 7,
    fim: 10,
    titulo: 'A graça basta',
    texto:
        'Paulo pediu três vezes que o espinho na carne lhe fosse '
        'tirado e ouviu do Senhor: basta-te a minha graça, porque '
        'a força se aperfeiçoa na fraqueza. Por isso ele se '
        'gloria nas fraquezas, injúrias e perseguições por '
        'Cristo: quando sou fraco, então é que sou forte. Deus '
        'nem sempre remove a prova, mas nunca deixa de sustentar. '
        'A fraqueza entregue a ele torna-se lugar da sua força.',
  ),
  ComentarioVersiculo(
    livro: '2CO',
    capitulo: 13,
    inicio: 5,
    fim: 6,
    titulo: 'Examinai-vos',
    texto:
        'Examinai-vos a vós mesmos para ver se estais na fé; '
        'ponde-vos à prova. Não reconheceis que Jesus Cristo está '
        'em vós? O exame de consciência não é olhar ansioso para '
        'si, mas verificar, à luz de Cristo, se a fé se traduz em '
        'vida: oração, caridade, pureza, perdão. Quem se examina '
        'com sinceridade descobre ao mesmo tempo a própria '
        'fraqueza e a presença fiel do Senhor que habita nele.',
  ),
  ComentarioVersiculo(
    livro: '2CO',
    capitulo: 13,
    inicio: 11,
    fim: 14,
    titulo: 'Graça, amor e comunhão',
    texto:
        'Paulo despede-se exortando à alegria, ao '
        'aperfeiçoamento, à unidade de pensamento e à paz, '
        'prometendo que o Deus do amor e da paz estará com eles. '
        'E encerra com a bênção que a Igreja repete na liturgia: '
        'a graça do Senhor Jesus Cristo, o amor de Deus e a '
        'comunhão do Espírito Santo estejam com todos vós. Toda a '
        'vida cristã cabe aqui: graça recebida, amor do Pai e '
        'comunhão no Espírito.',
  ),
  ComentarioVersiculo(
    livro: 'GAL',
    capitulo: 1,
    inicio: 6,
    fim: 10,
    titulo: 'Um só Evangelho',
    texto:
        'Paulo se espanta porque os gálatas se deixam seduzir por '
        'outro anúncio, que não é Evangelho. Cristo entregou-se por '
        'nossos pecados, e nenhuma novidade pode substituir essa '
        'graça. A Igreja guarda fielmente o depósito recebido dos '
        'apóstolos. Quem anuncia deve servir a verdade, não buscar '
        'aplausos, ainda que isso custe incompreensões.',
  ),
  ComentarioVersiculo(
    livro: 'GAL',
    capitulo: 2,
    inicio: 15,
    fim: 21,
    titulo: 'Cristo vive em mim',
    texto:
        'Ninguém se justifica pelas obras da Lei, mas pela fé em '
        'Jesus Cristo, dom gratuito de Deus. Essa fé não é ideia '
        'morta: crucificado com Cristo, Paulo já não vive para si, '
        'pois Cristo vive nele. A graça recebida transforma a vida '
        'e floresce em amor, obediência e boas obras.',
  ),
  ComentarioVersiculo(
    livro: 'GAL',
    capitulo: 3,
    inicio: 23,
    fim: 29,
    titulo: 'Revestidos de Cristo',
    texto:
        'A Lei foi pedagogo até Cristo; pela fé somos filhos de '
        'Deus. Batizados em Cristo, fomos revestidos dele, e já não '
        'há judeu nem grego, escravo nem livre, homem nem mulher, '
        'pois todos somos um só nele. O batismo nos incorpora ao '
        'seu corpo e faz herdeiros da promessa feita a Abraão.',
  ),
  ComentarioVersiculo(
    livro: 'GAL',
    capitulo: 4,
    inicio: 4,
    fim: 7,
    titulo: 'Abba, Pai',
    texto:
        'Na plenitude do tempo, Deus enviou seu Filho, nascido de '
        'mulher e sujeito à Lei, para resgatar os que estavam sob '
        'ela e nos fazer filhos adotivos. O Espírito do Filho clama '
        'em nossos corações: Abba, Pai. Não somos escravos do medo, '
        'mas filhos e herdeiros, amados por graça, chamados à confiança filial.',
  ),
  ComentarioVersiculo(
    livro: 'GAL',
    capitulo: 5,
    inicio: 1,
    fim: 6,
    titulo: 'Fé que opera pela caridade',
    texto:
        'Cristo nos libertou para a liberdade; não devemos voltar '
        'ao jugo da escravidão. Circuncisão ou incircuncisão nada '
        'valem, mas a fé que opera pela caridade. A liberdade '
        'cristã não dispensa o amor: ela o torna possível. Crer de '
        'verdade é deixar a graça agir em obras concretas de caridade fraterna.',
  ),
  ComentarioVersiculo(
    livro: 'GAL',
    capitulo: 5,
    inicio: 13,
    fim: 15,
    titulo: 'Liberdade para servir',
    texto:
        'Fomos chamados à liberdade, mas não para dar ocasião à '
        'carne; pelo amor, devemos servir uns aos outros. Toda a '
        'Lei se cumpre no mandamento de amar o próximo como a si '
        'mesmo. Quem morde e devora o irmão destrói a comunidade. '
        'Liberdade cristã é capacidade de amar e servir.',
  ),
  ComentarioVersiculo(
    livro: 'GAL',
    capitulo: 5,
    inicio: 16,
    fim: 25,
    titulo: 'Frutos do Espírito',
    texto:
        'Andai no Espírito e não satisfareis os desejos da carne. '
        'Às obras da carne, que dividem e escravizam, Paulo opõe o '
        'fruto do Espírito: amor, alegria, paz, paciência, bondade, '
        'fidelidade, mansidão e domínio próprio. Quem pertence a '
        'Cristo crucificou a carne e aprende a viver e andar no '
        'Espírito Santo.',
  ),
  ComentarioVersiculo(
    livro: 'GAL',
    capitulo: 6,
    inicio: 1,
    fim: 5,
    titulo: 'Levar as cargas',
    texto:
        'Se alguém cai em falta, os espirituais devem corrigi-lo '
        'com mansidão, vigiando também sobre si mesmos. Levai as '
        'cargas uns dos outros e assim cumprireis a lei de Cristo. '
        'A correção cristã não humilha nem expõe: levanta, '
        'acompanha e ajuda o irmão a retomar, com esperança, o caminho da graça.',
  ),
  ComentarioVersiculo(
    livro: 'GAL',
    capitulo: 6,
    inicio: 14,
    fim: 18,
    titulo: 'Nova criação',
    texto:
        'Paulo só se gloria na cruz de nosso Senhor Jesus Cristo, '
        'pela qual o mundo está crucificado para ele, e ele para o '
        'mundo. Nem circuncisão nem incircuncisão importam, mas ser '
        'nova criação. Quem segue essa regra recebe paz e '
        'misericórdia. A cruz, escândalo para o mundo, é vida nova '
        'para quem crê.',
  ),
  ComentarioVersiculo(
    livro: 'EPH',
    capitulo: 1,
    inicio: 3,
    fim: 14,
    titulo: 'Abençoados em Cristo',
    texto:
        'Bendito seja Deus, que nos abençoou em Cristo com toda '
        'bênção espiritual. Nele fomos escolhidos, adotados como '
        'filhos, redimidos pelo seu sangue e marcados com o '
        'Espírito Santo prometido. Tudo converge para Cristo, cabeça '
        'de todas as coisas. Nossa vida tem origem e destino nesse '
        'desígnio de amor do Pai.',
  ),
  ComentarioVersiculo(
    livro: 'EPH',
    capitulo: 2,
    inicio: 1,
    fim: 10,
    titulo: 'Salvos pela graça',
    texto:
        'Estávamos mortos em nossos pecados, mas Deus, rico em '
        'misericórdia, nos deu vida com Cristo. Pela graça fomos '
        'salvos, mediante a fé; isso não vem de nós, é dom de Deus. '
        'Somos obra sua, criados em Cristo para as boas obras que '
        'ele preparou. A graça recebida pede resposta fiel.',
  ),
  ComentarioVersiculo(
    livro: 'EPH',
    capitulo: 2,
    inicio: 11,
    fim: 22,
    titulo: 'Um só povo',
    texto:
        'Cristo é nossa paz: derrubou o muro de separação entre '
        'judeus e gentios e, na cruz, reconciliou ambos com Deus em '
        'um só corpo. Já não somos estrangeiros, mas cidadãos dos '
        'santos e membros da família de Deus, edificados sobre os '
        'apóstolos e profetas, tendo Cristo como pedra angular e fundamento seguro.',
  ),
  ComentarioVersiculo(
    livro: 'EPH',
    capitulo: 3,
    inicio: 14,
    fim: 21,
    titulo: 'Cristo habite no coração',
    texto:
        'Paulo dobra os joelhos diante do Pai e pede que os fiéis '
        'sejam fortalecidos pelo Espírito no homem interior, para '
        'que Cristo habite pela fé em seus corações. Arraigados na '
        'caridade, poderão compreender a largura, o comprimento, a '
        'altura e a profundidade do amor de Cristo, que supera todo '
        'conhecimento.',
  ),
  ComentarioVersiculo(
    livro: 'EPH',
    capitulo: 4,
    inicio: 1,
    fim: 6,
    titulo: 'Um só corpo',
    texto:
        'Paulo exorta a andar de modo digno da vocação recebida, '
        'com humildade, mansidão e paciência, suportando-nos uns '
        'aos outros na caridade. Há um só corpo e um só Espírito, '
        'uma só esperança, um só Senhor, uma só fé, um só batismo, '
        'um só Deus e Pai de todos. A unidade é dom e tarefa.',
  ),
  ComentarioVersiculo(
    livro: 'EPH',
    capitulo: 4,
    inicio: 11,
    fim: 16,
    titulo: 'Crescer na caridade',
    texto:
        'Cristo concedeu apóstolos, profetas, evangelistas, pastores '
        'e mestres para aperfeiçoar os santos e edificar seu corpo, '
        'até chegarmos à unidade da fé e à maturidade. Vivendo a '
        'verdade na caridade, crescemos em tudo para Cristo, a '
        'cabeça, de quem todo o corpo recebe vida, crescimento e coesão na caridade fraterna.',
  ),
  ComentarioVersiculo(
    livro: 'EPH',
    capitulo: 5,
    inicio: 8,
    fim: 14,
    titulo: 'Filhos da luz',
    texto:
        'Outrora éreis trevas, agora sois luz no Senhor: andai como '
        'filhos da luz. O fruto da luz consiste em bondade, justiça '
        'e verdade. Não devemos participar das obras infrutuosas '
        'das trevas, mas reprová-las. Desperta, tu que dormes, e '
        'levanta-te dentre os mortos: Cristo te iluminará com sua luz pascal e vitoriosa.',
  ),
  ComentarioVersiculo(
    livro: 'EPH',
    capitulo: 5,
    inicio: 21,
    fim: 33,
    titulo: 'Grande mistério',
    texto:
        'O amor dos esposos é imagem do amor de Cristo pela Igreja: '
        'ele se entregou por ela para santificá-la e apresentá-la '
        'gloriosa, sem mancha. Paulo chama isso grande mistério em '
        'relação a Cristo e à Igreja. No matrimônio sacramental, os '
        'esposos se amam com entrega fiel, fecunda, indissolúvel e santificadora, à imagem de Cristo.',
  ),
  ComentarioVersiculo(
    livro: 'EPH',
    capitulo: 6,
    inicio: 10,
    fim: 18,
    titulo: 'Armadura de Deus',
    texto:
        'Fortalecei-vos no Senhor e revesti-vos da armadura de '
        'Deus, para resistir às ciladas do diabo. Cinturão da '
        'verdade, couraça da justiça, calçado do Evangelho da paz, '
        'escudo da fé, capacete da salvação e espada do Espírito, '
        'que é a palavra de Deus. Tudo sustentado pela oração '
        'perseverante, em espírito, por todos os santos.',
  ),
  ComentarioVersiculo(
    livro: 'PHP',
    capitulo: 1,
    inicio: 3,
    fim: 11,
    titulo: 'Obra que Deus completa',
    texto:
        'Paulo agradece a Deus pelos filipenses e reza por eles com '
        'alegria, certo de que aquele que começou neles a boa obra '
        'a levará a termo até o dia de Cristo Jesus. Pede que sua '
        'caridade cresça em conhecimento e discernimento, cheios do '
        'fruto da justiça para glória e louvor de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'PHP',
    capitulo: 1,
    inicio: 21,
    fim: 26,
    titulo: 'Viver é Cristo',
    texto:
        'Para mim, viver é Cristo e morrer é lucro, confessa Paulo '
        'preso. Ele deseja partir e estar com Cristo, mas aceita '
        'permanecer para o progresso e a alegria da fé dos irmãos. '
        'A vida cristã encontra sentido em Cristo; nem a prisão nem '
        'a morte têm a última palavra sobre quem nele confia.',
  ),
  ComentarioVersiculo(
    livro: 'PHP',
    capitulo: 2,
    inicio: 1,
    fim: 11,
    titulo: 'Humildade de Cristo',
    texto:
        'Tende em vós os mesmos sentimentos de Cristo Jesus: sendo '
        'Deus, não se apegou à sua condição divina, mas esvaziou-se, '
        'tomou forma de servo e obedeceu até a morte de cruz. Por '
        'isso Deus o exaltou e lhe deu o nome acima de todo nome. '
        'A humildade é o caminho da glória.',
  ),
  ComentarioVersiculo(
    livro: 'PHP',
    capitulo: 2,
    inicio: 12,
    fim: 16,
    titulo: 'Deus opera em nós',
    texto:
        'Trabalhai na vossa salvação com temor e tremor, pois é '
        'Deus quem opera em vós o querer e o realizar, segundo sua '
        'benevolência. A graça não anula nosso esforço; ela o '
        'sustenta. Sem murmurações, brilhamos como luzeiros no mundo, '
        'apegados à palavra da vida, no meio de uma geração torta.',
  ),
  ComentarioVersiculo(
    livro: 'PHP',
    capitulo: 3,
    inicio: 7,
    fim: 14,
    titulo: 'Conhecer Cristo',
    texto:
        'Paulo considera perda tudo o que antes era ganho, diante da '
        'excelência do conhecimento de Cristo Jesus. Quer conhecê-lo, '
        'ao poder de sua ressurreição e à comunhão de seus '
        'sofrimentos, conformando-se à sua morte para alcançar a ressurreição. Esquecendo o que '
        'fica para trás, avança para o prêmio da vocação celeste.',
  ),
  ComentarioVersiculo(
    livro: 'PHP',
    capitulo: 3,
    inicio: 20,
    fim: 21,
    titulo: 'Cidadãos do céu',
    texto:
        'Nossa cidadania está nos céus, de onde esperamos o Salvador, '
        'o Senhor Jesus Cristo. Ele transformará nosso corpo humilde, '
        'tornando-o semelhante ao seu corpo glorioso, pelo poder de '
        'sujeitar a si todas as coisas. A esperança cristã não '
        'despreza o corpo: espera sua glorificação plena na ressurreição final dos mortos.',
  ),
  ComentarioVersiculo(
    livro: 'PHP',
    capitulo: 4,
    inicio: 4,
    fim: 7,
    titulo: 'Alegria e paz',
    texto:
        'Alegrai-vos sempre no Senhor; outra vez digo: alegrai-vos. '
        'Não vos inquieteis com nada, mas apresentai a Deus vossos '
        'pedidos pela oração e súplica, com ação de graças. E a paz '
        'de Deus, que supera todo entendimento, guardará vossos '
        'corações e pensamentos em Cristo Jesus, mesmo nas provas e tribulações da vida.',
  ),
  ComentarioVersiculo(
    livro: 'PHP',
    capitulo: 4,
    inicio: 8,
    fim: 9,
    titulo: 'Pensar o que é bom',
    texto:
        'Tudo o que é verdadeiro, honesto, justo, puro, amável e de '
        'boa fama, tudo o que é virtude e digno de louvor, seja '
        'objeto de vossos pensamentos. O que aprendestes e vistes em '
        'Paulo, praticai; e o Deus da paz estará convosco. A vida '
        'interior se forma também pelo que contemplamos.',
  ),
  ComentarioVersiculo(
    livro: 'PHP',
    capitulo: 4,
    inicio: 11,
    fim: 13,
    titulo: 'Tudo posso naquele',
    texto:
        'Paulo aprendeu a contentar-se em qualquer situação: sabe '
        'viver na penúria e na abundância, estar saciado e ter fome. '
        'Tudo posso naquele que me fortalece. Não é promessa de '
        'sucesso fácil, mas confiança de quem, unido a Cristo, '
        'encontra força para atravessar tanto a falta quanto a '
        'fartura sem se perder.',
  ),
  ComentarioVersiculo(
    livro: 'COL',
    capitulo: 1,
    inicio: 9,
    fim: 14,
    titulo: 'Reino do Filho amado',
    texto:
        'Paulo reza para que os colossenses sejam cheios do '
        'conhecimento da vontade de Deus, em toda sabedoria e '
        'inteligência espiritual, andando de modo digno do Senhor e '
        'frutificando em boas obras. Deus nos libertou do poder das '
        'trevas e nos transferiu para o reino do Filho amado, em '
        'quem temos redenção.',
  ),
  ComentarioVersiculo(
    livro: 'COL',
    capitulo: 1,
    inicio: 15,
    fim: 20,
    titulo: 'Cabeça e plenitude',
    texto:
        'Cristo é a imagem do Deus invisível, primogênito de toda a '
        'criação; nele foram criadas todas as coisas e ele é antes '
        'de tudo. É a cabeça do corpo, a Igreja, princípio e '
        'primogênito dentre os mortos. Nele habita toda a plenitude, '
        'e por seu sangue na cruz Deus reconciliou consigo todas as '
        'coisas.',
  ),
  ComentarioVersiculo(
    livro: 'COL',
    capitulo: 1,
    inicio: 24,
    fim: 29,
    titulo: 'Cristo em vós',
    texto:
        'Paulo se alegra nos sofrimentos suportados pelos fiéis e '
        'anuncia o mistério escondido e agora manifestado: Cristo em '
        'vós, esperança da glória. Não falta nada à redenção de '
        'Cristo; o apóstolo participa de sua cruz servindo à Igreja, '
        'para apresentar todo homem perfeito e maduro em Cristo Jesus, nosso Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'COL',
    capitulo: 2,
    inicio: 6,
    fim: 15,
    titulo: 'Enraizados em Cristo',
    texto:
        'Como recebestes Cristo Jesus, o Senhor, andai nele, '
        'enraizados e edificados, firmes na fé. Nele habita '
        'corporalmente toda a plenitude da divindade. No batismo '
        'fomos sepultados com ele e com ele ressuscitados pela fé '
        'no poder de Deus. Na cruz, ele despojou os principados e '
        'triunfou sobre eles, cancelando nossa dívida na cruz.',
  ),
  ComentarioVersiculo(
    livro: 'COL',
    capitulo: 3,
    inicio: 1,
    fim: 4,
    titulo: 'Vida escondida em Deus',
    texto:
        'Se ressuscitastes com Cristo, buscai as coisas do alto, '
        'onde Cristo está sentado à direita de Deus. Pensai nas '
        'coisas do alto, não nas da terra, pois morrestes e vossa '
        'vida está escondida com Cristo em Deus. Quando ele se '
        'manifestar em sua vinda, também vós vos manifestareis com ele em glória.',
  ),
  ComentarioVersiculo(
    livro: 'COL',
    capitulo: 3,
    inicio: 5,
    fim: 11,
    titulo: 'Despojar o homem velho',
    texto:
        'Mortificai os membros terrenos: impureza, paixão, maus '
        'desejos e avareza, que é idolatria; deixai ira, malícia, '
        'blasfêmia e palavras torpes. Despojastes o homem velho com '
        'suas obras e vestistes o novo, renovado segundo a imagem '
        'do Criador. Em Cristo, não há distinções que separem os '
        'irmãos: Cristo é tudo em todos.',
  ),
  ComentarioVersiculo(
    livro: 'COL',
    capitulo: 3,
    inicio: 12,
    fim: 17,
    titulo: 'Revesti-vos de caridade',
    texto:
        'Eleitos de Deus, santos e amados, revesti-vos de '
        'compaixão, bondade, humildade, mansidão e paciência, '
        'suportando-vos e perdoando-vos mutuamente, como o Senhor '
        'vos perdoou. Sobre tudo, a caridade, vínculo da perfeição. '
        'A paz de Cristo reine nos corações e sua palavra habite '
        'ricamente em vós, com salmos, hinos e cânticos espirituais de gratidão.',
  ),
  ComentarioVersiculo(
    livro: 'COL',
    capitulo: 3,
    inicio: 18,
    fim: 21,
    titulo: 'Família no Senhor',
    texto:
        'Paulo ordena a vida familiar no Senhor: esposas e maridos '
        'vivendo no amor sem amargura, filhos obedecendo aos pais '
        'como agrada ao Senhor e pais sem irritar os filhos, para '
        'que não desanimem. A fé transforma a casa em escola de '
        'caridade, respeito, paciência, diálogo e perdão cotidiano entre todos.',
  ),
  ComentarioVersiculo(
    livro: 'COL',
    capitulo: 4,
    inicio: 2,
    fim: 6,
    titulo: 'Oração e palavra sábia',
    texto:
        'Perseverai na oração, velando nela com ação de graças, e '
        'rezai também para que Deus abra uma porta à palavra e se '
        'anuncie o mistério de Cristo. Comportai-vos com sabedoria '
        'para com os de fora, aproveitando o tempo. Vossa palavra '
        'seja sempre agradável, temperada com sal, para responder a '
        'cada um.',
  ),
  ComentarioVersiculo(
    livro: '1TH',
    capitulo: 1,
    inicio: 2,
    fim: 10,
    titulo: 'Fé, amor e esperança',
    texto:
        'Paulo dá graças lembrando a obra da fé, o trabalho do amor '
        'e a perseverança da esperança dos tessalonicenses. O '
        'Evangelho chegou a eles não só em palavras, mas com poder '
        'e no Espírito Santo, e eles se tornaram modelo para outros '
        'crentes, abandonando os ídolos para servir ao Deus vivo. '
        'Fé verdadeira aparece em vida nova, caridade concreta e '
        'espera confiante no Senhor que vem.',
  ),
  ComentarioVersiculo(
    livro: '1TH',
    capitulo: 2,
    inicio: 13,
    fim: 13,
    titulo: 'Palavra de Deus',
    texto:
        'Os tessalonicenses acolheram o anúncio de Paulo não como '
        'palavra de homens, mas como palavra de Deus, e ela passou '
        'a atuar neles que creem. A pregação apostólica não é '
        'opinião religiosa: transmite a verdade recebida de Cristo. '
        'Escutar a Palavra na Igreja, com fé e obediência, deixa '
        'Deus agir por dentro, convertendo pensamentos, afetos e '
        'escolhas de cada dia.',
  ),
  ComentarioVersiculo(
    livro: '1TH',
    capitulo: 3,
    inicio: 11,
    fim: 13,
    titulo: 'Amor que transborda',
    texto:
        'Paulo reza para que o Senhor faça crescer e transbordar o '
        'amor da comunidade uns pelos outros e por todos, '
        'fortalecendo os corações em santidade para a vinda de '
        'Cristo. A espera do Senhor não afasta do próximo; pelo '
        'contrário, pede amor mais largo e vida irrepreensível. '
        'Quem aguarda Cristo aprende a amar hoje, sem fechar o '
        'coração a ninguém.',
  ),
  ComentarioVersiculo(
    livro: '1TH',
    capitulo: 4,
    inicio: 13,
    fim: 18,
    titulo: 'Os mortos em Cristo',
    texto:
        'Diante da morte de irmãos, Paulo consola os '
        'tessalonicenses: se cremos que Jesus morreu e ressuscitou, '
        'Deus trará com ele os que dormiram em Cristo. Na vinda do '
        'Senhor, os mortos em Cristo ressuscitarão e estaremos '
        'sempre com ele. A dor da separação é real, mas não é a '
        'última palavra; a esperança cristã descansa na '
        'ressurreição, sem curiosidades sobre datas.',
  ),
  ComentarioVersiculo(
    livro: '1TH',
    capitulo: 5,
    inicio: 1,
    fim: 11,
    titulo: 'Filhos da luz',
    texto:
        'O dia do Senhor virá como ladrão na noite, sem aviso para '
        'quem vive distraído. Paulo, porém, chama os cristãos de '
        'filhos da luz e do dia: vigiar, ser sóbrios, revestir-se '
        'de fé, amor e esperança da salvação. Deus não nos destinou '
        'à ira, mas à salvação por Jesus Cristo, que morreu por nós '
        'para vivermos unidos a ele. Vigilância é vida acordada na '
        'graça.',
  ),
  ComentarioVersiculo(
    livro: '1TH',
    capitulo: 5,
    inicio: 16,
    fim: 24,
    titulo: 'Orai sem cessar',
    texto:
        'Alegrai-vos sempre, orai sem cessar, dai graças em tudo: '
        'Paulo resume a vida cristã em poucas palavras. Não apagar '
        'o Espírito, discernir o que é bom e afastar-se do mal '
        'completam o caminho. E quem santifica é o próprio Deus da '
        'paz, fiel à sua promessa, que guarda espírito, alma e '
        'corpo para a vinda do Senhor. A santidade é obra dele '
        'acolhida por nós.',
  ),
  ComentarioVersiculo(
    livro: '2TH',
    capitulo: 1,
    inicio: 3,
    fim: 12,
    titulo: 'Perseverança na prova',
    texto:
        'A fé dos tessalonicenses cresce e o amor transborda, mesmo '
        'em perseguições e tribulações. Paulo vê nisso sinal do '
        'justo juízo de Deus, que dará alívio aos aflitos e julgará '
        'quem recusa o Evangelho. Sofrer por Cristo não é abandono: '
        'o Senhor será glorificado nos seus santos. A perseverança '
        'na prova, sustentada pela graça, torna a comunidade digna '
        'do Reino.',
  ),
  ComentarioVersiculo(
    livro: '2TH',
    capitulo: 2,
    inicio: 1,
    fim: 12,
    titulo: 'Não vos deixeis abalar',
    texto:
        'Paulo pede que ninguém se deixe abalar por boatos de que o '
        'dia do Senhor já chegou. Antes haverá rebelião e a '
        'manifestação do homem da iniquidade, que se exalta contra '
        'Deus, mas o Senhor Jesus o destruirá com o sopro da sua '
        'boca. A passagem não autoriza identificar pessoas nem '
        'marcar datas; ela chama à firmeza, ao amor da verdade e à '
        'confiança no triunfo de Cristo.',
  ),
  ComentarioVersiculo(
    livro: '2TH',
    capitulo: 2,
    inicio: 13,
    fim: 17,
    titulo: 'Guardar a tradição',
    texto:
        'Deus escolheu os tessalonicenses para a salvação pela '
        'santificação do Espírito e pela fé na verdade, chamando-os '
        'pelo Evangelho. Por isso Paulo manda permanecer firmes e '
        'guardar as tradições ensinadas de viva voz ou por carta. A '
        'fé apostólica chega até nós pela Escritura e pela Tradição '
        'viva da Igreja, uma só fonte guardada com fidelidade. Nela '
        'o coração encontra consolo e boa esperança.',
  ),
  ComentarioVersiculo(
    livro: '2TH',
    capitulo: 3,
    inicio: 6,
    fim: 13,
    titulo: 'Trabalhar e fazer o bem',
    texto:
        'Paulo trabalhou noite e dia para não ser peso a ninguém e '
        'dar exemplo à comunidade. Quem pode trabalhar e não quer, '
        'desordena a vida comum e vive à custa dos irmãos. O '
        'trabalho honesto faz parte da vida cristã: sustenta a '
        'casa, serve ao próximo e permite partilhar. E o apóstolo '
        'conclui sem cansar: não vos canseis de fazer o bem.',
  ),
  ComentarioVersiculo(
    livro: '1TI',
    capitulo: 1,
    inicio: 12,
    fim: 17,
    titulo: 'Cristo salva os pecadores',
    texto:
        'Paulo agradece a Cristo que o chamou ao ministério, embora '
        'antes fosse blasfemo e perseguidor. A graça transbordou '
        'sobre ele com fé e amor, e ele resume o Evangelho: Cristo '
        'Jesus veio ao mundo para salvar os pecadores. Ninguém está '
        'longe demais da misericórdia. A história de Paulo consola '
        'quem se julga perdido e ensina a louvar o Rei eterno, '
        'imortal e invisível.',
  ),
  ComentarioVersiculo(
    livro: '1TI',
    capitulo: 2,
    inicio: 1,
    fim: 7,
    titulo: 'Rezar por todos',
    texto:
        'Paulo exorta a fazer súplicas, orações, intercessões e '
        'ações de graças por todos, inclusive pelos governantes, '
        'para vivermos em paz e piedade. Deus quer que todos sejam '
        'salvos e cheguem ao conhecimento da verdade. Há um só Deus '
        'e um só mediador, Cristo Jesus, que se entregou como '
        'resgate por todos. Rezar pelos outros alarga o coração ao '
        'tamanho do desejo de Deus.',
  ),
  ComentarioVersiculo(
    livro: '1TI',
    capitulo: 3,
    inicio: 14,
    fim: 16,
    titulo: 'Coluna da verdade',
    texto:
        'Paulo escreve para que Timóteo saiba como se comportar na '
        'casa de Deus, que é a Igreja do Deus vivo, coluna e '
        'fundamento da verdade. A Igreja não inventa a verdade: ela '
        'a recebe, guarda e sustenta diante do mundo. O centro é o '
        'mistério de Cristo, manifestado na carne, pregado às '
        'nações e glorificado. Pertencer à Igreja é viver apoiado '
        'nessa verdade.',
  ),
  ComentarioVersiculo(
    livro: '1TI',
    capitulo: 4,
    inicio: 12,
    fim: 16,
    titulo: 'O dom recebido',
    texto:
        'Timóteo é chamado a ser exemplo na palavra, na conduta, no '
        'amor, na fé e na pureza, dedicando-se à leitura, à '
        'exortação e ao ensino. Não deve negligenciar o dom '
        'recebido pela imposição das mãos dos presbíteros. O '
        'ministério ordenado é dom de Deus para servir à Palavra e '
        'ao povo, e pede vigilância sobre si mesmo e sobre a '
        'doutrina, com perseverança.',
  ),
  ComentarioVersiculo(
    livro: '1TI',
    capitulo: 5,
    inicio: 17,
    fim: 22,
    titulo: 'Honra e discernimento',
    texto:
        'Os presbíteros que governam bem merecem honra, sobretudo '
        'os que trabalham na palavra e no ensino, e as acusações '
        'contra eles exigem testemunhas e justiça, sem favoritismo. '
        'Paulo também adverte: não impor as mãos apressadamente a '
        'ninguém. A Igreja cuida com seriedade de quem ordena, '
        'porque o ministro representa Cristo pastor e deve ser '
        'provado na vida antes de servir ao altar e ao povo.',
  ),
  ComentarioVersiculo(
    livro: '1TI',
    capitulo: 6,
    inicio: 6,
    fim: 12,
    titulo: 'Piedade e contentamento',
    texto:
        'A piedade com contentamento é grande riqueza: nada '
        'trouxemos ao mundo e nada levaremos dele. O amor ao '
        'dinheiro é raiz de muitos males e já desviou alguns da fé. '
        'Paulo manda Timóteo fugir disso e buscar justiça, piedade, '
        'fé, amor, perseverança e mansidão, combatendo o bom '
        'combate da fé. Ter o necessário, sem escravidão aos bens, '
        'guarda o coração livre para Deus.',
  ),
  ComentarioVersiculo(
    livro: '1TI',
    capitulo: 6,
    inicio: 17,
    fim: 19,
    titulo: 'Ricos em boas obras',
    texto:
        'Aos ricos deste mundo, Paulo manda não serem orgulhosos '
        'nem porem a esperança nas riquezas incertas, mas em Deus, '
        'que nos dá tudo abundantemente. Devem fazer o bem, ser '
        'ricos em boas obras, prontos a repartir e a partilhar. '
        'Assim acumulam tesouro para o futuro e alcançam a '
        'verdadeira vida. Os bens são dom para servir, não ídolo '
        'para adorar.',
  ),
  ComentarioVersiculo(
    livro: '2TI',
    capitulo: 1,
    inicio: 6,
    fim: 14,
    titulo: 'Reavivar o dom',
    texto:
        'Paulo lembra Timóteo de reavivar o dom de Deus recebido '
        'pela imposição das suas mãos. Deus não nos deu espírito de '
        'covardia, mas de força, amor e sobriedade. Sem '
        'envergonhar-se do testemunho do Senhor, Timóteo deve '
        'guardar o bom depósito da fé com a ajuda do Espírito Santo '
        'que habita em nós. A graça da ordenação se renova na '
        'fidelidade diária e na coragem de sofrer pelo Evangelho.',
  ),
  ComentarioVersiculo(
    livro: '2TI',
    capitulo: 2,
    inicio: 8,
    fim: 13,
    titulo: 'Ele permanece fiel',
    texto:
        'Lembra-te de Jesus Cristo, ressuscitado dos mortos: é o '
        'coração do anúncio de Paulo, preso como malfeitor, mas '
        'certo de que a palavra de Deus não está acorrentada. Se '
        'morremos com Cristo, com ele viveremos; se perseverarmos, '
        'com ele reinaremos. Mesmo quando somos infiéis, ele '
        'permanece fiel. A esperança do cristão não depende das '
        'circunstâncias, mas da fidelidade do Senhor ressuscitado.',
  ),
  ComentarioVersiculo(
    livro: '2TI',
    capitulo: 2,
    inicio: 22,
    fim: 26,
    titulo: 'Servo manso',
    texto:
        'Paulo aconselha fugir das paixões da juventude e buscar '
        'justiça, fé, amor e paz, com os que invocam o Senhor de '
        'coração puro. O servo do Senhor não deve brigar, mas ser '
        'amável, capaz de ensinar e paciente, corrigindo com '
        'mansidão os que se opõem. A verdade se defende sem '
        'violência: Deus pode conceder arrependimento e libertar '
        'quem estava preso no erro.',
  ),
  ComentarioVersiculo(
    livro: '2TI',
    capitulo: 3,
    inicio: 14,
    fim: 17,
    titulo: 'Escritura inspirada',
    texto:
        'Timóteo deve permanecer no que aprendeu e de que tem '
        'certeza, sabendo de quem o aprendeu. Desde a infância '
        'conhece as Escrituras, capazes de dar sabedoria para a '
        'salvação pela fé em Cristo Jesus. Toda Escritura é '
        'inspirada por Deus e útil para ensinar, corrigir e educar '
        'na justiça. Lida na Igreja e à luz de Cristo, ela forma o '
        'homem de Deus para toda boa obra.',
  ),
  ComentarioVersiculo(
    livro: '2TI',
    capitulo: 4,
    inicio: 1,
    fim: 5,
    titulo: 'Prega a palavra',
    texto:
        'Diante de Deus e de Cristo Jesus, que julgará vivos e '
        'mortos, Paulo ordena: prega a palavra, insiste a tempo e '
        'fora de tempo, repreende, exorta com paciência e ensino. '
        'Virá tempo em que muitos não suportarão a sã doutrina e '
        'buscarão mestres segundo os próprios desejos. O ministro '
        'fiel permanece sóbrio, suporta as provações e cumpre seu '
        'ministério sem negociar a verdade.',
  ),
  ComentarioVersiculo(
    livro: '2TI',
    capitulo: 4,
    inicio: 6,
    fim: 8,
    titulo: 'Guardei a fé',
    texto:
        'Perto da morte, Paulo olha para trás sem amargura: combati '
        'o bom combate, terminei a corrida, guardei a fé. Agora '
        'espera a coroa da justiça, que o Senhor, justo juiz, dará '
        'a ele e a todos os que amaram a sua manifestação. A vida '
        'cristã é combate e corrida até o fim; quem guarda a fé '
        'pode partir em paz, confiando na recompensa prometida.',
  ),
  ComentarioVersiculo(
    livro: 'TIT',
    capitulo: 1,
    inicio: 5,
    fim: 9,
    titulo: 'Presbíteros em cada cidade',
    texto:
        'Tito ficou em Creta para organizar o que faltava e '
        'estabelecer presbíteros em cada cidade. O bispo, como '
        'administrador de Deus, deve ser irrepreensível, '
        'hospitaleiro, sóbrio, justo e senhor de si, apegado à '
        'palavra fiel conforme o ensino recebido. Assim pode '
        'exortar na sã doutrina e refutar os que a contradizem. O '
        'ministério na Igreja pede vida íntegra e fidelidade à fé '
        'apostólica.',
  ),
  ComentarioVersiculo(
    livro: 'TIT',
    capitulo: 2,
    inicio: 11,
    fim: 14,
    titulo: 'A graça que educa',
    texto:
        'A graça de Deus se manifestou trazendo salvação a todos, '
        'ensinando-nos a renunciar à impiedade e às paixões '
        'mundanas e a viver com sobriedade, justiça e piedade neste '
        'mundo. Aguardamos a bem-aventurada esperança e a '
        'manifestação da glória de Cristo, que se entregou por nós '
        'para nos purificar e fazer de nós um povo zeloso de boas '
        'obras. A esperança educa a vida presente.',
  ),
  ComentarioVersiculo(
    livro: 'TIT',
    capitulo: 3,
    inicio: 3,
    fim: 7,
    titulo: 'Banho da regeneração',
    texto:
        'Outrora vivíamos na insensatez e na escravidão das '
        'paixões, mas Deus, nosso Salvador, manifestou sua bondade '
        'e seu amor pela humanidade. Ele nos salvou não por obras '
        'de justiça que tivéssemos feito, mas por sua misericórdia, '
        'pelo banho da regeneração e renovação do Espírito Santo, '
        'derramado sobre nós por Jesus Cristo. É o batismo: '
        'nascimento novo, justificação pela graça e herança da vida '
        'eterna.',
  ),
  ComentarioVersiculo(
    livro: 'TIT',
    capitulo: 3,
    inicio: 8,
    fim: 11,
    titulo: 'Boas obras, sem contendas',
    texto:
        'Quem crê em Deus deve aplicar-se às boas obras, que são '
        'boas e úteis aos homens. Ao mesmo tempo, Paulo manda '
        'evitar questões tolas, genealogias e contendas sobre a '
        'lei, que não aproveitam e são vãs. A fé verdadeira não se '
        'perde em discussões estéreis nem em facções: ela frutifica '
        'em caridade concreta e guarda a unidade da comunidade com '
        'firmeza e caridade.',
  ),
  ComentarioVersiculo(
    livro: 'PHM',
    capitulo: 1,
    inicio: 4,
    fim: 7,
    titulo: 'Corações reanimados',
    texto:
        'Paulo dá graças a Deus lembrando Filemom em suas orações, '
        'por ouvir falar da sua fé no Senhor Jesus e do seu amor '
        'por todos os santos. Esse amor deu grande alegria e '
        'consolo, porque os corações dos santos foram reanimados '
        'por ele. A fé que não reanima ninguém fica incompleta: '
        'crer em Cristo aparece no bem concreto feito aos irmãos.',
  ),
  ComentarioVersiculo(
    livro: 'PHM',
    capitulo: 1,
    inicio: 8,
    fim: 16,
    titulo: 'Irmão amado',
    texto:
        'Paulo poderia ordenar, mas prefere apelar por amor em '
        'favor de Onésimo, que gerou na fé durante a prisão. Pede '
        'que Filemom o receba não mais como escravo, mas como irmão '
        'amado, no Senhor. Em Cristo, nenhuma pessoa é coisa nem '
        'propriedade: cada um tem dignidade de filho de Deus e de '
        'irmão. O Evangelho muda o olhar e as relações dentro de '
        'casa.',
  ),
  ComentarioVersiculo(
    livro: 'PHM',
    capitulo: 1,
    inicio: 17,
    fim: 21,
    titulo: 'Recebe-o como a mim',
    texto:
        'Se me consideras companheiro, recebe-o como a mim mesmo: '
        'Paulo se faz garantia de Onésimo e assume qualquer dívida '
        'dele, escrevendo de próprio punho que pagará. É imagem da '
        'reconciliação cristã, que não finge que nada aconteceu, '
        'mas repara o mal e restaura a comunhão. E confia que '
        'Filemom fará ainda mais do que lhe é pedido, porque o amor '
        'sempre vai além.',
  ),
  ComentarioVersiculo(
    livro: 'HEB',
    capitulo: 1,
    inicio: 1,
    fim: 4,
    titulo: 'Deus falou pelo Filho',
    texto:
        'Depois de falar muitas vezes e de muitos modos pelos '
        'profetas, Deus falou por fim pelo seu Filho, resplendor '
        'da sua glória e imagem do seu ser. Jesus não é apenas um '
        'mensageiro: nele o Pai se revela por inteiro e realiza a '
        'purificação dos pecados. Escutar Cristo, portanto, é '
        'acolher a palavra definitiva de Deus e deixar que ela '
        'ordene a vida.',
  ),
  ComentarioVersiculo(
    livro: 'HEB',
    capitulo: 2,
    inicio: 14,
    fim: 18,
    titulo: 'Irmão que socorre',
    texto:
        'Para libertar os que viviam escravizados pelo medo da '
        'morte, o Filho assumiu de verdade a nossa carne e o '
        'nosso sangue. Tornou-se semelhante aos irmãos em tudo, '
        'foi provado no sofrimento e, por isso, pode socorrer '
        'quem é tentado. Jesus não olha a nossa dor de longe: '
        'como sumo sacerdote misericordioso, caminha conosco e '
        'intercede por nós.',
  ),
  ComentarioVersiculo(
    livro: 'HEB',
    capitulo: 4,
    inicio: 14,
    fim: 16,
    titulo: 'O trono da graça',
    texto:
        'Temos um sumo sacerdote eminente, Jesus, o Filho de '
        'Deus, que atravessou os céus e conhece as nossas '
        'fraquezas, pois foi provado em tudo, menos no pecado. '
        'Por isso podemos aproximar-nos com confiança do trono da '
        'graça, para alcançar misericórdia e encontrar socorro no '
        'tempo oportuno. A oração cristã nasce dessa confiança '
        'filial, não do medo.',
  ),
  ComentarioVersiculo(
    livro: 'HEB',
    capitulo: 7,
    inicio: 23,
    fim: 28,
    titulo: 'Sacerdote para sempre',
    texto:
        'Os sacerdotes antigos eram muitos, porque a morte os '
        'impedia de permanecer; Jesus, porém, vive para sempre e '
        'possui um sacerdócio que não passa. Ele pode salvar '
        'perfeitamente os que por ele se aproximam de Deus, pois '
        'vive sempre para interceder por nós. Santo e sem mancha, '
        'ofereceu-se uma vez por todas. Toda a nossa esperança '
        'repousa nele.',
  ),
  ComentarioVersiculo(
    livro: 'HEB',
    capitulo: 8,
    inicio: 6,
    fim: 13,
    titulo: 'A nova aliança',
    texto:
        'Cristo é mediador de uma aliança melhor, fundada em '
        'promessas melhores. Nela, Deus escreve a sua lei no '
        'coração, torna-se o nosso Deus e perdoa os pecados, sem '
        'mais recordá-los. Não se trata apenas de regras '
        'exteriores, mas de uma vida nova por dentro. O que '
        'envelheceu dá lugar à aliança selada no sangue de Jesus.',
  ),
  ComentarioVersiculo(
    livro: 'HEB',
    capitulo: 9,
    inicio: 23,
    fim: 28,
    titulo: 'Uma só vez por todas',
    texto:
        'Cristo não entrou num santuário feito por mãos humanas, '
        'mas no próprio céu, para se apresentar diante de Deus em '
        'nosso favor. Não se ofereceu muitas vezes, como o sumo '
        'sacerdote antigo, mas uma só vez, no fim dos tempos, '
        'para tirar o pecado pelo seu sacrifício. E aparecerá de '
        'novo, não para tratar do pecado, mas para salvar os que '
        'o esperam.',
  ),
  ComentarioVersiculo(
    livro: 'HEB',
    capitulo: 10,
    inicio: 10,
    fim: 18,
    titulo: 'Santificados pela oferta única',
    texto:
        'Pela oferta do corpo de Jesus Cristo, feita uma vez por '
        'todas, fomos santificados e aperfeiçoados para sempre. '
        'Onde há perdão dos pecados, já não é necessária outra '
        'oferta pelo pecado. Na Eucaristia, a Igreja não repete a '
        'cruz nem acrescenta outro sacrifício: torna presente e '
        'atualiza, de modo sacramental, esse único sacrifício de '
        'Cristo, do qual recebe todos os frutos.',
  ),
  ComentarioVersiculo(
    livro: 'HEB',
    capitulo: 11,
    inicio: 1,
    fim: 6,
    titulo: 'A fé que espera',
    texto:
        'A fé é a certeza do que se espera e a convicção do que '
        'não se vê. Por ela os antigos alcançaram bom testemunho, '
        'entendendo que os mundos foram formados pela palavra de '
        'Deus. Sem fé é impossível agradar-lhe, pois quem se '
        'aproxima de Deus deve crer que ele existe e recompensa '
        'os que o buscam. Crer é apoiar a vida nessa promessa.',
  ),
  ComentarioVersiculo(
    livro: 'HEB',
    capitulo: 12,
    inicio: 1,
    fim: 3,
    titulo: 'A nuvem de testemunhas',
    texto:
        'Cercados por uma nuvem tão grande de testemunhas, somos '
        'chamados a deixar todo peso e o pecado que nos prende, '
        'correndo com perseverança a corrida proposta. O segredo '
        'é manter os olhos fixos em Jesus, autor e consumador da '
        'fé, que suportou a cruz pela alegria que lhe era '
        'proposta. Na comunhão dos santos, ninguém corre sozinho: '
        'muitos já chegaram e intercedem por nós.',
  ),
  ComentarioVersiculo(
    livro: 'JAS',
    capitulo: 1,
    inicio: 2,
    fim: 8,
    titulo: 'Provação e sabedoria',
    texto:
        'Tiago convida a considerar motivo de alegria as diversas '
        'provações, porque a fé provada produz perseverança, e a '
        'perseverança amadurece a pessoa por inteiro. Quem carece '
        'de sabedoria deve pedi-la a Deus, que a concede a todos '
        'generosamente, sem censurar. Mas é preciso pedir com fé, '
        'sem duvidar, sem ser como onda do mar levada pelo vento.',
  ),
  ComentarioVersiculo(
    livro: 'JAS',
    capitulo: 1,
    inicio: 19,
    fim: 27,
    titulo: 'Ouvir e praticar',
    texto:
        'Todo homem deve ser pronto para ouvir, tardio para falar '
        'e tardio para se irar, pois a ira humana não realiza a '
        'justiça de Deus. Não basta escutar a palavra: é preciso '
        'praticá-la, senão enganamos a nós mesmos. A religião '
        'pura e sem mancha consiste em cuidar dos órfãos e das '
        'viúvas nas suas tribulações e guardar-se limpo da '
        'corrupção do mundo.',
  ),
  ComentarioVersiculo(
    livro: 'JAS',
    capitulo: 2,
    inicio: 1,
    fim: 9,
    titulo: 'Sem acepção de pessoas',
    texto:
        'A fé em Jesus Cristo não combina com favoritismos. Tiago '
        'denuncia a assembleia que honra o rico bem vestido e '
        'despreza o pobre, tornando-se juiz com pensamentos maus. '
        'Deus escolheu os pobres aos olhos do mundo para serem '
        'ricos na fé e herdeiros do Reino. Cumprir a lei régia é '
        'amar o próximo como a si mesmo, sem acepção de pessoas.',
  ),
  ComentarioVersiculo(
    livro: 'JAS',
    capitulo: 2,
    inicio: 14,
    fim: 26,
    titulo: 'Fé e obras',
    texto:
        'De que adianta dizer que se tem fé, se não há obras? '
        'Tiago é direto: a fé sem obras está morta, como o corpo '
        'sem espírito. Abraão foi justificado também ao oferecer '
        'Isaac, e Raab ao acolher os mensageiros; a fé cooperava '
        'com as obras e por elas se aperfeiçoou. A graça não '
        'dispensa a caridade: a fé verdadeira se mostra no amor '
        'concreto.',
  ),
  ComentarioVersiculo(
    livro: 'JAS',
    capitulo: 3,
    inicio: 13,
    fim: 18,
    titulo: 'Sabedoria do alto',
    texto:
        'Quem é sábio e inteligente mostre-o pela boa conduta e '
        'pelas obras feitas com mansidão. A sabedoria que vem do '
        'alto é pura, pacífica, gentil, cheia de misericórdia e '
        'de bons frutos, sem parcialidade nem fingimento. Onde há '
        'inveja e espírito de contenda, há desordem; onde se '
        'semeia a paz, colhe-se o fruto da justiça para os que '
        'promovem a paz.',
  ),
  ComentarioVersiculo(
    livro: 'JAS',
    capitulo: 5,
    inicio: 7,
    fim: 11,
    titulo: 'Paciência até a vinda',
    texto:
        'Sede pacientes até a vinda do Senhor, como o lavrador '
        'que espera o fruto precioso da terra e aguarda as '
        'chuvas. É preciso fortalecer o coração, sem murmurar uns '
        'contra os outros, lembrando a paciência de Jó e o fim '
        'que o Senhor lhe deu. Deus é cheio de compaixão e '
        'misericórdia: a espera cristã não é resignação vazia, '
        'mas confiança perseverante.',
  ),
  ComentarioVersiculo(
    livro: 'JAS',
    capitulo: 5,
    inicio: 13,
    fim: 20,
    titulo: 'Unção e oração pelos doentes',
    texto:
        'Quem sofre deve orar; quem está alegre, cantar louvores. '
        'Quem está doente deve chamar os presbíteros da Igreja, '
        'para que orem sobre ele e o unjam com óleo em nome do '
        'Senhor: a oração da fé salvará o doente, e, se tiver '
        'pecados, serão perdoados. É o fundamento da unção dos '
        'enfermos. Confessar os pecados uns aos outros e rezar '
        'uns pelos outros traz cura.',
  ),
  ComentarioVersiculo(
    livro: '1PE',
    capitulo: 1,
    inicio: 3,
    fim: 9,
    titulo: 'Esperança viva',
    texto:
        'Bendito seja Deus, que na sua grande misericórdia nos '
        'regenerou para uma esperança viva pela ressurreição de '
        'Jesus Cristo. Temos uma herança incorruptível, guardada '
        'nos céus, e somos protegidos pelo poder de Deus mediante '
        'a fé. Mesmo aflitos por provações passageiras, podemos '
        'alegrar-nos: a fé provada vale mais que o ouro e '
        'alcançará louvor e glória na revelação de Cristo.',
  ),
  ComentarioVersiculo(
    livro: '1PE',
    capitulo: 2,
    inicio: 4,
    fim: 10,
    titulo: 'Pedras vivas',
    texto:
        'Aproximando-nos de Cristo, a pedra viva rejeitada pelos '
        'homens e escolhida por Deus, também nós somos edificados '
        'como casa espiritual, sacerdócio santo, para oferecer '
        'sacrifícios espirituais agradáveis a Deus. Somos geração '
        'eleita, sacerdócio régio, nação santa, povo adquirido '
        'para anunciar as maravilhas daquele que nos chamou das '
        'trevas para a sua luz. A Igreja é esse edifício vivo, '
        'com Cristo por pedra angular.',
  ),
  ComentarioVersiculo(
    livro: '1PE',
    capitulo: 2,
    inicio: 21,
    fim: 25,
    titulo: 'Seguir as pegadas',
    texto:
        'Cristo sofreu por nós, deixando-nos um exemplo para '
        'seguirmos as suas pegadas: não cometeu pecado, não '
        'respondeu com injúria e entregava-se àquele que julga '
        'com justiça. Ele carregou os nossos pecados no seu corpo '
        'sobre o madeiro, para que, mortos ao pecado, vivêssemos '
        'para a justiça. Pelas suas chagas fomos curados e '
        'reconduzidos ao Pastor e guardião das nossas almas.',
  ),
  ComentarioVersiculo(
    livro: '1PE',
    capitulo: 3,
    inicio: 13,
    fim: 17,
    titulo: 'Razão da esperança',
    texto:
        'Mesmo sofrendo por causa da justiça, somos '
        'bem-aventurados e não devemos temer as ameaças. É '
        'preciso santificar Cristo como Senhor no coração e estar '
        'sempre prontos a dar a razão da esperança que há em nós, '
        'com mansidão e reverência e boa consciência. Melhor '
        'sofrer fazendo o bem, se for a vontade de Deus, do que '
        'fazendo o mal.',
  ),
  ComentarioVersiculo(
    livro: '1PE',
    capitulo: 3,
    inicio: 18,
    fim: 22,
    titulo: 'Salvos pelas águas',
    texto:
        'Cristo morreu uma só vez pelos pecados, o justo pelos '
        'injustos, para conduzir-nos a Deus; morto na carne, foi '
        'vivificado no Espírito. A água do dilúvio prefigurava o '
        'batismo, que agora nos salva: não como limpeza da '
        'sujeira do corpo, mas como compromisso de boa '
        'consciência diante de Deus, pela ressurreição de Jesus '
        'Cristo, que está à direita do Pai.',
  ),
  ComentarioVersiculo(
    livro: '1PE',
    capitulo: 4,
    inicio: 7,
    fim: 11,
    titulo: 'Amor e hospitalidade',
    texto:
        'O fim de todas as coisas está próximo: sede sóbrios e '
        'vigiai na oração. Acima de tudo, conservai entre vós uma '
        'caridade intensa, porque a caridade cobre uma multidão '
        'de pecados. Exercei a hospitalidade uns para com os '
        'outros sem murmuração e servi cada um com o dom '
        'recebido, como bons administradores da graça de Deus, '
        'para que ele seja glorificado em tudo.',
  ),
  ComentarioVersiculo(
    livro: '1PE',
    capitulo: 5,
    inicio: 1,
    fim: 7,
    titulo: 'Pastores e humildade',
    texto:
        'Pedro, testemunha dos sofrimentos de Cristo, exorta os '
        'presbíteros a apascentar o rebanho de Deus não por força '
        'nem por interesse, mas de boa vontade, como modelos do '
        'rebanho, até aparecer o supremo Pastor. Aos mais jovens '
        'pede submissão, e a todos, humildade, pois Deus resiste '
        'aos soberbos e dá graça aos humildes. Lançai sobre ele '
        'toda a vossa ansiedade, porque ele cuida de vós.',
  ),
  ComentarioVersiculo(
    livro: '2PE',
    capitulo: 1,
    inicio: 3,
    fim: 11,
    titulo: 'Participantes da natureza divina',
    texto:
        'O poder de Deus nos concedeu tudo o que conduz à vida e '
        'à piedade, chamando-nos pela sua glória e virtude. Pelas '
        'grandes promessas, tornamo-nos participantes da natureza '
        'divina, fugindo da corrupção do mundo. Por isso é '
        'preciso unir à fé a virtude, o conhecimento, o domínio '
        'de si, a perseverança, a piedade, a fraternidade e a '
        'caridade, confirmando a vocação e a eleição.',
  ),
  ComentarioVersiculo(
    livro: '2PE',
    capitulo: 1,
    inicio: 16,
    fim: 21,
    titulo: 'Testemunhas da majestade',
    texto:
        'Pedro afirma não ter seguido fábulas engenhosas ao '
        'anunciar o poder e a vinda de Cristo: foi testemunha '
        'ocular da sua majestade, quando a voz do Pai o declarou '
        'Filho amado no monte santo. Temos assim mais firme a '
        'palavra profética, como lâmpada que brilha em lugar '
        'escuro. Nenhuma profecia da Escritura é de interpretação '
        'particular: homens falaram da parte de Deus, movidos '
        'pelo Espírito Santo.',
  ),
  ComentarioVersiculo(
    livro: '2PE',
    capitulo: 3,
    inicio: 8,
    fim: 13,
    titulo: 'A paciência de Deus',
    texto:
        'Para o Senhor, um dia é como mil anos e mil anos como um '
        'dia. Ele não retarda a promessa, como alguns pensam, mas '
        'é paciente conosco, não querendo que ninguém pereça, e '
        'sim que todos cheguem ao arrependimento. O dia do Senhor '
        'virá como ladrão, e os céus passarão; esperamos, segundo '
        'a promessa, novos céus e nova terra, onde habita a '
        'justiça.',
  ),
  ComentarioVersiculo(
    livro: '2PE',
    capitulo: 3,
    inicio: 14,
    fim: 18,
    titulo: 'Crescer na graça',
    texto:
        'Esperando essas coisas, devemos empenhar-nos para sermos '
        'encontrados por Deus em paz, sem mancha e '
        'irrepreensíveis, considerando a paciência do Senhor como '
        'salvação. Guardemo-nos de ser arrastados pelo erro dos '
        'ímpios e cair da própria firmeza. Antes, cresçamos na '
        'graça e no conhecimento de nosso Senhor e Salvador Jesus '
        'Cristo, a quem seja a glória agora e no dia da '
        'eternidade.',
  ),
  ComentarioVersiculo(
    livro: '1JN',
    capitulo: 1,
    inicio: 1,
    fim: 4,
    titulo: 'A Palavra da vida',
    texto:
        'João anuncia o que existia desde o princípio, o que '
        'ouvimos, vimos com os nossos olhos e tocamos com as '
        'nossas mãos: a Palavra da vida. A vida se manifestou, e '
        'o apóstolo a testemunha para que também nós tenhamos '
        'comunhão com o Pai e com o seu Filho Jesus Cristo. '
        'Escreve estas coisas para que a nossa alegria seja '
        'completa.',
  ),
  ComentarioVersiculo(
    livro: '1JN',
    capitulo: 1,
    inicio: 5,
    fim: 10,
    titulo: 'Andar na luz',
    texto:
        'Deus é luz e nele não há treva alguma. Se dissermos que '
        'temos comunhão com ele e andarmos nas trevas, mentimos; '
        'se andarmos na luz, temos comunhão uns com os outros e o '
        'sangue de Jesus nos purifica de todo pecado. Se '
        'confessarmos os nossos pecados, ele é fiel e justo para '
        'nos perdoar e purificar de toda injustiça.',
  ),
  ComentarioVersiculo(
    livro: '1JN',
    capitulo: 2,
    inicio: 18,
    fim: 27,
    titulo: 'O anticristo e a unção',
    texto:
        'João adverte que já surgiram muitos anticristos: são os '
        'que negam que Jesus é o Cristo e, negando o Filho, não '
        'têm o Pai. Sem especulação sobre nomes ou datas, o '
        'critério é a fé apostólica recebida desde o princípio. A '
        'unção recebida do Santo permanece em nós e ensina a '
        'verdade; permanecendo em Cristo, não seremos '
        'envergonhados na sua vinda.',
  ),
  ComentarioVersiculo(
    livro: '1JN',
    capitulo: 3,
    inicio: 1,
    fim: 3,
    titulo: 'Filhos de Deus',
    texto:
        'Vede que grande amor o Pai nos concedeu: sermos chamados '
        'filhos de Deus, e realmente o somos. O mundo não nos '
        'conhece porque não o conheceu. Ainda não se manifestou o '
        'que seremos, mas sabemos que, quando ele se manifestar, '
        'seremos semelhantes a ele, pois o veremos como ele é. '
        'Quem tem essa esperança purifica-se, como ele é puro.',
  ),
  ComentarioVersiculo(
    livro: '1JN',
    capitulo: 3,
    inicio: 16,
    fim: 24,
    titulo: 'Amor em obras e verdade',
    texto:
        'Nisto conhecemos o amor: Cristo deu a sua vida por nós, '
        'e também nós devemos dar a vida pelos irmãos. Quem tem '
        'bens deste mundo e vê o irmão necessitado, fechando-lhe '
        'o coração, como pode o amor de Deus permanecer nele? Não '
        'amemos de palavra nem de língua, mas em obras e em '
        'verdade, guardando os mandamentos e crendo no nome do '
        'Filho.',
  ),
  ComentarioVersiculo(
    livro: '1JN',
    capitulo: 4,
    inicio: 7,
    fim: 16,
    titulo: 'Deus é amor',
    texto:
        'Amemo-nos uns aos outros, porque o amor vem de Deus e '
        'quem ama nasceu de Deus e conhece a Deus. Nisto se '
        'manifestou o amor: Deus enviou o seu Filho único ao '
        'mundo para que vivamos por ele, como vítima de expiação '
        'pelos nossos pecados. Se Deus assim nos amou, também nós '
        'devemos amar-nos. Deus é amor, e quem permanece no amor '
        'permanece em Deus.',
  ),
  ComentarioVersiculo(
    livro: '1JN',
    capitulo: 5,
    inicio: 1,
    fim: 5,
    titulo: 'A fé que vence o mundo',
    texto:
        'Todo aquele que crê que Jesus é o Cristo nasceu de Deus, '
        'e quem ama aquele que o gerou ama também o que dele '
        'nasceu. Nisto sabemos que amamos os filhos de Deus: '
        'quando amamos a Deus e guardamos os seus mandamentos, '
        'que não são pesados. Todo o que nasceu de Deus vence o '
        'mundo, e a vitória que vence o mundo é a nossa fé.',
  ),
  ComentarioVersiculo(
    livro: '2JN',
    capitulo: 1,
    inicio: 4,
    fim: 11,
    titulo: 'Verdade e amor',
    texto:
        'João alegra-se ao encontrar filhos que andam na verdade, '
        'segundo o mandamento recebido do Pai, e pede o que não é '
        'mandamento novo: que nos amemos uns aos outros, andando '
        'segundo os mandamentos de Deus. Ao mesmo tempo, adverte '
        'contra os enganadores que não confessam Jesus Cristo '
        'vindo na carne. Verdade e amor caminham juntos: guardar '
        'a fé recebida e viver a caridade.',
  ),
  ComentarioVersiculo(
    livro: '3JN',
    capitulo: 1,
    inicio: 5,
    fim: 8,
    titulo: 'Cooperadores da verdade',
    texto:
        'João elogia Gaio pela fidelidade com que serve aos '
        'irmãos, mesmo sendo estrangeiros, acolhendo-os e '
        'encaminhando-os de modo digno de Deus. Eles partiram por '
        'causa do Nome, sem receber nada dos pagãos; por isso '
        'devemos acolher tais pessoas, para sermos cooperadores '
        'da verdade. A hospitalidade cristã sustenta a missão: '
        'quem recebe o enviado participa da sua obra e da sua '
        'recompensa.',
  ),
  ComentarioVersiculo(
    livro: 'JUD',
    capitulo: 1,
    inicio: 3,
    fim: 4,
    titulo: 'Lutar pela fé',
    texto:
        'Judas sentiu necessidade de escrever exortando a lutar '
        'pela fé transmitida uma vez por todas aos santos, porque '
        'alguns se infiltraram, transformando a graça de Deus em '
        'libertinagem e negando Jesus Cristo, nosso único Mestre '
        'e Senhor. Guardar a fé recebida não é fechar-se: é '
        'permanecer na verdade que liberta, sem trocar a graça '
        'por licença para pecar.',
  ),
  ComentarioVersiculo(
    livro: 'JUD',
    capitulo: 1,
    inicio: 20,
    fim: 25,
    titulo: 'Edificar-se no amor',
    texto:
        'Edificai-vos sobre a vossa fé santíssima, orando no '
        'Espírito Santo, conservando-vos no amor de Deus e '
        'esperando a misericórdia de nosso Senhor Jesus Cristo '
        'para a vida eterna. Tende compaixão dos que vacilam e '
        'salvai outros, arrebatando-os do fogo. A carta termina '
        'em louvor àquele que pode guardar-nos sem tropeçar e '
        'apresentar-nos irrepreensíveis, com alegria, diante da '
        'sua glória.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 1,
    inicio: 1,
    fim: 3,
    titulo: 'Revelação de Jesus Cristo',
    texto:
        'O Apocalipse não é um código de medo, mas a revelação de '
        'Jesus Cristo para consolar e fortalecer a Igreja provada. '
        'João anuncia o que viu e chama bem-aventurado quem lê, '
        'escuta e guarda esta profecia. A palavra não foi dada para '
        'satisfazer curiosidade sobre datas, mas para sustentar a '
        'fé e a perseverança dos servos de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 1,
    inicio: 4,
    fim: 8,
    titulo: 'O Alfa e o Ômega',
    texto:
        'João saúda as igrejas com graça e paz daquele que é, que '
        'era e que há de vir, e de Jesus Cristo, a testemunha fiel, '
        'o primogênito dos mortos. Ele nos ama, nos libertou dos '
        'pecados pelo seu sangue e fez de nós um reino de '
        'sacerdotes. Cristo é o Alfa e o Ômega: princípio e fim de '
        'toda a história.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 1,
    inicio: 9,
    fim: 20,
    titulo: 'Entre os candelabros',
    texto:
        'Exilado em Patmos por causa da palavra de Deus, João vê o '
        'Filho do Homem glorioso caminhando entre sete candelabros '
        'de ouro, que são as igrejas. Cristo ressuscitado não '
        'abandona a sua Igreja nas tribulações: ele está no meio '
        'dela, conhece as suas lutas e guarda as chaves da morte. '
        'Não temas, diz ele, eu sou o primeiro e o último.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 2,
    inicio: 1,
    fim: 7,
    titulo: 'O primeiro amor',
    texto:
        'À igreja de Éfeso, Cristo reconhece obras, esforço e '
        'paciência, mas reprova o abandono do primeiro amor. A fé '
        'pode continuar ativa por fora e esfriar por dentro. O '
        'convite é lembrar de onde caiu, arrepender-se e voltar às '
        'primeiras obras. A quem vencer, ele promete comer da '
        'árvore da vida, no paraíso de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 2,
    inicio: 8,
    fim: 11,
    titulo: 'Fiel até a morte',
    texto:
        'A Esmirna, igreja pobre e perseguida, Cristo se apresenta '
        'como o primeiro e o último, aquele que esteve morto e '
        'reviveu. Ele não promete escapar da provação, mas pede '
        'fidelidade até a morte e promete a coroa da vida. A '
        'pobreza dos fiéis é, aos olhos de Deus, verdadeira '
        'riqueza, e nenhuma tribulação pode roubar a vida eterna.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 2,
    inicio: 12,
    fim: 17,
    titulo: 'O maná escondido',
    texto:
        'Pérgamo vivia onde a pressão do mundo pagão era forte, e '
        'alguns cediam a compromissos contrários à fé. Cristo, que '
        'tem a espada afiada da palavra, chama à conversão e '
        'promete ao vencedor o maná escondido e um nome novo. A '
        'Eucaristia alimenta a fidelidade no meio das pressões: '
        'quem se nutre de Cristo não precisa negociar a verdade.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 3,
    inicio: 1,
    fim: 6,
    titulo: 'O nome no livro da vida',
    texto:
        'Sardes tinha fama de estar viva, mas estava morta: '
        'aparência de fé sem vida interior. Cristo manda vigiar, '
        'fortalecer o que ainda resta e arrepender-se, pois ele '
        'virá como ladrão para quem dorme. Aos que não mancharam as '
        'vestes promete vestes brancas e o nome confessado diante '
        'do Pai, escrito no livro da vida.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 3,
    inicio: 7,
    fim: 13,
    titulo: 'A porta aberta',
    texto:
        'Filadélfia era pequena e de pouca força, mas guardou a '
        'palavra de Cristo e não negou o seu nome. Diante dela, ele '
        'põe uma porta aberta que ninguém pode fechar. Deus não '
        'mede a Igreja pelo tamanho nem pelo poder, mas pela '
        'fidelidade. Quem persevera será coluna no templo de Deus e '
        'receberá o nome da nova Jerusalém.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 3,
    inicio: 14,
    fim: 22,
    titulo: 'Eis que estou à porta',
    texto:
        'Laodiceia era rica e se julgava sem necessidade de nada, '
        'mas Cristo a vê pobre, cega e nua, morna, nem fria nem '
        'quente. Ele aconselha comprar dele ouro refinado, vestes '
        'brancas e colírio, e bate à porta: se alguém ouvir a sua '
        'voz e abrir, ele entrará para cear com ele. Cristo não '
        'arromba; espera o nosso sim.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 4,
    inicio: 1,
    fim: 11,
    titulo: 'Santo, santo, santo',
    texto:
        'Uma porta se abre no céu e João vê o trono de Deus, '
        'cercado pelos vinte e quatro anciãos e pelos quatro seres '
        'viventes que proclamam sem cessar: santo, santo, santo é o '
        'Senhor Deus todo-poderoso. Esta é a liturgia do céu, da '
        'qual a nossa missa participa. Tudo o que existe foi criado '
        'pela vontade de Deus e para a sua glória.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 5,
    inicio: 1,
    fim: 14,
    titulo: 'O Cordeiro digno',
    texto:
        'Ninguém no céu nem na terra era digno de abrir o livro '
        'selado, e João chora. Então aparece o Cordeiro de pé, como '
        'que imolado, e ele toma o livro: é o Leão da tribo de Judá '
        'que venceu morrendo. Toda a criação canta o cântico novo '
        'ao Cordeiro que, pelo seu sangue, resgatou homens de toda '
        'tribo, língua, povo e nação.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 6,
    inicio: 9,
    fim: 11,
    titulo: 'Sob o altar',
    texto:
        'Ao abrir-se o quinto selo, João vê sob o altar as almas '
        'dos mártires mortos por causa da palavra de Deus. Eles '
        'clamam por justiça e recebem vestes brancas, com a ordem '
        'de esperar ainda um pouco. O sangue dos mártires não é '
        'esquecido por Deus: a Igreja os honra, e a sua intercessão '
        'acompanha os que ainda lutam na terra.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 7,
    inicio: 1,
    fim: 8,
    titulo: 'Marcados com o selo',
    texto:
        'Antes que os ventos de destruição soprem, os servos de '
        'Deus são marcados na fronte com o selo do Deus vivo. O '
        'número dos selados exprime a plenitude do povo de Deus, '
        'reunido de Israel e aberto a todas as nações. Quem '
        'pertence a Cristo traz a sua marca desde o batismo: nenhum '
        'mal pode apagar essa pertença.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 7,
    inicio: 9,
    fim: 17,
    titulo: 'A multidão de branco',
    texto:
        'Depois dos selados, João vê uma multidão imensa de todas '
        'as nações, de vestes brancas e palmas nas mãos, diante do '
        'trono e do Cordeiro. São os que vieram da grande '
        'tribulação e lavaram as vestes no sangue do Cordeiro. Ele '
        'será o seu pastor, conduzirá às fontes da vida, e Deus '
        'enxugará toda lágrima dos seus olhos.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 8,
    inicio: 1,
    fim: 5,
    titulo: 'O incenso das orações',
    texto:
        'Ao abrir-se o sétimo selo, faz-se silêncio no céu, e um '
        'anjo oferece no altar de ouro o incenso com as orações de '
        'todos os santos, que sobem diante de Deus. A oração da '
        'Igreja, unida à dos santos, não se perde: ela chega ao '
        'trono e move a história. O silêncio e o incenso da '
        'liturgia expressam esse mistério.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 11,
    inicio: 15,
    fim: 19,
    titulo: 'O Reino do nosso Deus',
    texto:
        'Ao som da sétima trombeta, vozes no céu proclamam que o '
        'reino do mundo se tornou o reino do nosso Deus e do seu '
        'Cristo, que reinará pelos séculos. Os anciãos adoram e '
        'agradecem porque chegou o tempo do juízo e da recompensa '
        'aos profetas e santos. Abre-se então o templo do céu e '
        'aparece a arca da aliança: Deus é fiel às suas promessas.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 12,
    inicio: 1,
    fim: 6,
    titulo: 'A mulher vestida de sol',
    texto:
        'Um grande sinal aparece no céu: uma mulher vestida de sol, '
        'com a lua debaixo dos pés e uma coroa de doze estrelas, '
        'que dá à luz um filho destinado a reger as nações. A '
        'Igreja lê aqui Maria, mãe do Messias, e nela a imagem do '
        'povo de Deus que gera Cristo no meio das dores. Deus '
        'protege a mãe e o filho do dragão.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 12,
    inicio: 7,
    fim: 12,
    titulo: 'Venceram pelo sangue do Cordeiro',
    texto:
        'Miguel e seus anjos combatem o dragão, o acusador dos '
        'irmãos, que é lançado por terra. Uma voz no céu anuncia a '
        'salvação: os fiéis venceram o acusador pelo sangue do '
        'Cordeiro e pela palavra do testemunho, sem amar a própria '
        'vida até a morte. A vitória cristã não é força própria, '
        'mas participação na vitória de Cristo crucificado e '
        'ressuscitado.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 12,
    inicio: 13,
    fim: 17,
    titulo: 'Guardada no deserto',
    texto:
        'Perseguida pelo dragão, a mulher foge para o deserto, onde '
        'Deus lhe prepara um lugar e a alimenta. Não podendo '
        'atingi-la, o dragão faz guerra ao resto da sua '
        'descendência, os que guardam os mandamentos de Deus e o '
        'testemunho de Jesus. A Igreja peregrina é protegida por '
        'Deus, mas continua combatida: a perseverança é o seu '
        'caminho até o fim.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 13,
    inicio: 1,
    fim: 10,
    titulo: 'Não adorar a besta',
    texto:
        'A besta que sobe do mar recebe poder e adoração de muitos, '
        'blasfema contra Deus e faz guerra aos santos. O texto não '
        'pede identificar pessoas de hoje, mas reconhecer toda '
        'pretensão de poder que exige a adoração devida só a Deus. '
        'Aqui está a perseverança e a fé dos santos: recusar '
        'ídolos, mesmo sob pressão, e confiar no Cordeiro.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 14,
    inicio: 1,
    fim: 5,
    titulo: 'Com o Cordeiro no monte Sião',
    texto:
        'João vê o Cordeiro de pé sobre o monte Sião, acompanhado '
        'pelos que trazem o nome dele e do Pai escritos na fronte. '
        'Eles cantam um cântico novo que ninguém mais pode aprender '
        'e são primícias oferecidas a Deus e ao Cordeiro. Seguir o '
        'Cordeiro por onde quer que ele vá é a marca dos discípulos '
        'fiéis, puros de coração e sem mentira.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 14,
    inicio: 6,
    fim: 13,
    titulo: 'Bem-aventurados os mortos no Senhor',
    texto:
        'Um anjo anuncia o evangelho eterno a toda nação, tribo, '
        'língua e povo, chamando todos a temer a Deus e adorá-lo. E '
        'uma voz do céu proclama: bem-aventurados os mortos que '
        'morrem no Senhor, pois descansam dos seus trabalhos e as '
        'suas obras os acompanham. A morte do cristão não é '
        'derrota: é passagem para o descanso prometido.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 15,
    inicio: 2,
    fim: 4,
    titulo: 'O cântico de Moisés e do Cordeiro',
    texto:
        'Os vencedores estão de pé sobre o mar de vidro misturado '
        'com fogo, com as harpas de Deus, e cantam o cântico de '
        'Moisés e o cântico do Cordeiro. O êxodo antigo e a Páscoa '
        'de Cristo se unem num só louvor: grandes e admiráveis são '
        'as tuas obras, Senhor Deus todo-poderoso. A liturgia da '
        'Igreja já entoa, na terra, esse canto do céu.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 19,
    inicio: 1,
    fim: 10,
    titulo: 'As bodas do Cordeiro',
    texto:
        'Uma multidão no céu canta aleluia pela vitória de Deus e '
        'anuncia: chegaram as bodas do Cordeiro, e a sua esposa, a '
        'Igreja, está preparada, vestida de linho fino, que são as '
        'obras justas dos santos. Bem-aventurados os convidados '
        'para o banquete das bodas. Cada Eucaristia antecipa esse '
        'banquete: a Igreja noiva se une ao Cristo esposo.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 19,
    inicio: 11,
    fim: 16,
    titulo: 'Fiel e Verdadeiro',
    texto:
        'O céu se abre e aparece um cavalo branco: o cavaleiro '
        'chama-se Fiel e Verdadeiro, julga e combate com justiça, '
        'traz vestes tingidas de sangue e o nome Palavra de Deus. '
        'No manto está escrito: Rei dos reis e Senhor dos senhores. '
        'Cristo vence não pela violência dos homens, mas pela sua '
        'própria entrega: a sua espada é a palavra que sai da boca.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 20,
    inicio: 1,
    fim: 6,
    titulo: 'Reinaram com Cristo',
    texto:
        'Satanás é preso e os mártires e fiéis que não adoraram a '
        'besta vivem e reinam com Cristo, participando da primeira '
        'ressurreição. A Igreja lê estas imagens sem especular '
        'sobre datas: Cristo já reina, e os santos já participam da '
        'sua vida, enquanto a história caminha para a ressurreição '
        'final. Bem-aventurado quem tem parte nessa vida nova.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 20,
    inicio: 11,
    fim: 15,
    titulo: 'O livro da vida',
    texto:
        'Diante do grande trono branco, os mortos, grandes e '
        'pequenos, são julgados segundo as suas obras, e abre-se '
        'outro livro, o livro da vida. A morte e o inferno são '
        'lançados no lago de fogo: é a segunda morte. O juízo final '
        'revela a verdade de cada vida; quem está inscrito no livro '
        'da vida do Cordeiro entra na vida eterna.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 21,
    inicio: 1,
    fim: 8,
    titulo: 'Eis que faço novas todas as coisas',
    texto:
        'João vê um céu novo e uma terra nova, e a cidade santa '
        'desce do céu como noiva adornada para o esposo. Uma voz '
        'proclama: eis a morada de Deus com os homens; ele enxugará '
        'toda lágrima, e não haverá mais morte, nem luto, nem dor. '
        'Aquele que está sentado no trono diz: eis que faço novas '
        'todas as coisas. É a nossa esperança.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 21,
    inicio: 9,
    fim: 14,
    titulo: 'A nova Jerusalém',
    texto:
        'Um anjo mostra a João a noiva, a esposa do Cordeiro: a '
        'cidade santa, Jerusalém, descendo do céu com a glória de '
        'Deus, muralha grande e doze portas com os nomes das tribos '
        'de Israel, e doze fundamentos com os nomes dos apóstolos. '
        'A Igreja é essa cidade em construção: fundada sobre os '
        'apóstolos, aberta a todos os povos, iluminada por Deus.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 21,
    inicio: 22,
    fim: 27,
    titulo: 'O Cordeiro é a sua lâmpada',
    texto:
        'Na cidade santa não há templo, porque o seu templo é o '
        'Senhor Deus todo-poderoso e o Cordeiro. Ela não precisa de '
        'sol nem de lua: a glória de Deus a ilumina e o Cordeiro é '
        'a sua lâmpada. As portas nunca se fecham, e nada impuro '
        'entrará, mas somente os inscritos no livro da vida do '
        'Cordeiro. É a comunhão plena com Deus.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 22,
    inicio: 1,
    fim: 5,
    titulo: 'O rio da água da vida',
    texto:
        'Do trono de Deus e do Cordeiro sai o rio da água da vida, '
        'brilhante como cristal, e de cada lado cresce a árvore da '
        'vida, que dá fruto todo mês e cujas folhas servem para a '
        'cura das nações. Não haverá mais maldição: os servos de '
        'Deus verão a sua face e reinarão pelos séculos. O paraíso '
        'perdido é restituído e superado em Cristo.',
  ),
  ComentarioVersiculo(
    livro: 'REV',
    capitulo: 22,
    inicio: 16,
    fim: 21,
    titulo: 'Vem, Senhor Jesus',
    texto:
        'Jesus se apresenta como a raiz e a descendência de Davi, a '
        'estrela brilhante da manhã, e repete: eis que venho em '
        'breve. O Espírito e a noiva dizem: vem; e quem tem sede '
        'venha receber de graça a água da vida. O livro termina com '
        'a oração da Igreja de todos os tempos: amém, vem, Senhor '
        'Jesus. A graça do Senhor esteja com todos.',
  ),
];

/// Comentários que cobrem um versículo (pode haver mais de um quando
/// as faixas se cruzam numa próxima leva).
List<ComentarioVersiculo> comentariosDoVersiculo(
  String livroCodigo,
  int capitulo,
  int versiculo,
) => [
  for (final comentario in comentariosBiblia)
    if (comentario.contem(livroCodigo, capitulo, versiculo)) comentario,
];

bool versiculoTemComentario(String livroCodigo, int capitulo, int versiculo) =>
    comentariosDoVersiculo(livroCodigo, capitulo, versiculo).isNotEmpty;

/// Livros que já têm comentário, na ordem em que aparecem.
List<String> get livrosComComentario {
  final livros = <String>[];
  for (final comentario in comentariosBiblia) {
    if (!livros.contains(comentario.livro)) livros.add(comentario.livro);
  }
  return livros;
}

/// Quantos versículos distintos já têm comentário.
int get versiculosComComentario {
  final versiculos = <String>{};
  for (final comentario in comentariosBiblia) {
    for (var v = comentario.inicio; v <= comentario.fim; v++) {
      versiculos.add('${comentario.livro}|${comentario.capitulo}|$v');
    }
  }
  return versiculos.length;
}
