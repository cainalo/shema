/// Orações tradicionais e terço guiado do Shemá.
///
/// Textos de fórmulas antigas de domínio público, em português e
/// latim. A grafia latina segue a forma litúrgica sem acentos de
/// pronúncia. Nenhuma tradução editorial moderna é copiada.
library;

enum IdiomaOracao { portugues, latim }

extension IdiomaOracaoTexto on IdiomaOracao {
  String get rotulo => switch (this) {
    IdiomaOracao.portugues => 'Português',
    IdiomaOracao.latim => 'Latim',
  };

  String get codigoVoz => switch (this) {
    IdiomaOracao.portugues => 'pt-BR',
    IdiomaOracao.latim => 'la',
  };
}

class Oracao {
  const Oracao({
    required this.id,
    required this.titulo,
    required this.tituloLatim,
    required this.portugues,
    required this.latim,
    required this.simbolo,
  });

  final String id;
  final String titulo;
  final String tituloLatim;
  final String portugues;
  final String latim;

  /// Chave do desenho vetorial próprio da oração.
  final String simbolo;

  String tituloEm(IdiomaOracao idioma) =>
      idioma == IdiomaOracao.latim ? tituloLatim : titulo;

  String textoEm(IdiomaOracao idioma) =>
      idioma == IdiomaOracao.latim ? latim : portugues;
}

const oracaoSinalDaCruz = Oracao(
  id: 'sinal-da-cruz',
  titulo: 'Sinal da cruz',
  tituloLatim: 'Signum Crucis',
  simbolo: 'cruz',
  portugues: 'Em nome do Pai, e do Filho, e do Espírito Santo. Amém.',
  latim: 'In nomine Patris, et Filii, et Spiritus Sancti. Amen.',
);

const oracaoPaiNosso = Oracao(
  id: 'pai-nosso',
  titulo: 'Pai Nosso',
  tituloLatim: 'Pater noster',
  simbolo: 'pao',
  portugues:
      'Pai nosso, que estais nos céus, santificado seja o vosso nome; '
      'venha a nós o vosso reino; seja feita a vossa vontade, assim na '
      'terra como no céu. O pão nosso de cada dia nos dai hoje; '
      'perdoai-nos as nossas ofensas, assim como nós perdoamos a quem '
      'nos tem ofendido; e não nos deixeis cair em tentação, mas '
      'livrai-nos do mal. Amém.',
  latim:
      'Pater noster, qui es in caelis, sanctificetur nomen tuum; '
      'adveniat regnum tuum; fiat voluntas tua, sicut in caelo et in '
      'terra. Panem nostrum quotidianum da nobis hodie; et dimitte '
      'nobis debita nostra, sicut et nos dimittimus debitoribus '
      'nostris; et ne nos inducas in tentationem, sed libera nos a '
      'malo. Amen.',
);

const oracaoAveMaria = Oracao(
  id: 'ave-maria',
  titulo: 'Ave Maria',
  tituloLatim: 'Ave Maria',
  simbolo: 'estrela',
  portugues:
      'Ave, Maria, cheia de graça, o Senhor é convosco; bendita sois '
      'vós entre as mulheres, e bendito é o fruto do vosso ventre, '
      'Jesus. Santa Maria, Mãe de Deus, rogai por nós, pecadores, '
      'agora e na hora de nossa morte. Amém.',
  latim:
      'Ave Maria, gratia plena, Dominus tecum; benedicta tu in '
      'mulieribus, et benedictus fructus ventris tui, Iesus. Sancta '
      'Maria, Mater Dei, ora pro nobis peccatoribus, nunc et in hora '
      'mortis nostrae. Amen.',
);

const oracaoGloria = Oracao(
  id: 'gloria',
  titulo: 'Glória',
  tituloLatim: 'Gloria Patri',
  simbolo: 'sol',
  portugues:
      'Glória ao Pai, e ao Filho, e ao Espírito Santo. Como era no '
      'princípio, agora e sempre, pelos séculos dos séculos. Amém.',
  latim:
      'Gloria Patri, et Filio, et Spiritui Sancto. Sicut erat in '
      'principio, et nunc, et semper, et in saecula saeculorum. Amen.',
);

const oracaoCredo = Oracao(
  id: 'credo',
  titulo: 'Credo',
  tituloLatim: 'Symbolum Apostolorum',
  simbolo: 'chama',
  portugues:
      'Creio em Deus Pai todo-poderoso, criador do céu e da terra; e '
      'em Jesus Cristo, seu único Filho, nosso Senhor, que foi '
      'concebido pelo poder do Espírito Santo; nasceu da Virgem '
      'Maria, padeceu sob Pôncio Pilatos, foi crucificado, morto e '
      'sepultado; desceu à mansão dos mortos; ressuscitou ao terceiro '
      'dia; subiu aos céus, está sentado à direita de Deus Pai '
      'todo-poderoso, donde há de vir a julgar os vivos e os mortos. '
      'Creio no Espírito Santo, na santa Igreja católica, na '
      'comunhão dos santos, na remissão dos pecados, na ressurreição '
      'da carne, na vida eterna. Amém.',
  latim:
      'Credo in Deum Patrem omnipotentem, Creatorem caeli et terrae. '
      'Et in Iesum Christum, Filium eius unicum, Dominum nostrum, qui '
      'conceptus est de Spiritu Sancto, natus ex Maria Virgine, '
      'passus sub Pontio Pilato, crucifixus, mortuus et sepultus; '
      'descendit ad inferos; tertia die resurrexit a mortuis; '
      'ascendit ad caelos; sedet ad dexteram Dei Patris '
      'omnipotentis; inde venturus est iudicare vivos et mortuos. '
      'Credo in Spiritum Sanctum, sanctam Ecclesiam catholicam, '
      'sanctorum communionem, remissionem peccatorum, carnis '
      'resurrectionem, vitam aeternam. Amen.',
);

const oracaoSalveRainha = Oracao(
  id: 'salve-rainha',
  titulo: 'Salve Rainha',
  tituloLatim: 'Salve Regina',
  simbolo: 'coroa',
  portugues:
      'Salve, Rainha, Mãe de misericórdia, vida, doçura e esperança '
      'nossa, salve! A vós bradamos, os degredados filhos de Eva; a '
      'vós suspiramos, gemendo e chorando neste vale de lágrimas. '
      'Eia, pois, advogada nossa, esses vossos olhos misericordiosos '
      'a nós volvei; e depois deste desterro nos mostrai Jesus, '
      'bendito fruto do vosso ventre, ó clemente, ó piedosa, ó doce '
      'sempre Virgem Maria.\n\n'
      '℣. Rogai por nós, santa Mãe de Deus.\n'
      '℟. Para que sejamos dignos das promessas de Cristo.',
  latim:
      'Salve, Regina, Mater misericordiae, vita, dulcedo et spes '
      'nostra, salve. Ad te clamamus, exsules filii Evae. Ad te '
      'suspiramus, gementes et flentes in hac lacrimarum valle. Eia '
      'ergo, advocata nostra, illos tuos misericordes oculos ad nos '
      'converte. Et Iesum, benedictum fructum ventris tui, nobis post '
      'hoc exsilium ostende. O clemens, o pia, o dulcis Virgo Maria.\n\n'
      '℣. Ora pro nobis, sancta Dei Genetrix.\n'
      '℟. Ut digni efficiamur promissionibus Christi.',
);

const oracaoAnjoDeDeus = Oracao(
  id: 'anjo-de-deus',
  titulo: 'Anjo de Deus',
  tituloLatim: 'Angele Dei',
  simbolo: 'asa',
  portugues:
      'Santo Anjo do Senhor, meu zeloso guardador, se a ti me '
      'confiou a piedade divina, sempre me rege, guarda, governa e '
      'ilumina. Amém.',
  latim:
      'Angele Dei, qui custos es mei, me tibi commissum pietate '
      'superna, hodie illumina, custodi, rege et guberna. Amen.',
);

const oracaoVindeEspiritoSanto = Oracao(
  id: 'vinde-espirito-santo',
  titulo: 'Vinde, Espírito Santo',
  tituloLatim: 'Veni, Sancte Spiritus',
  simbolo: 'pomba',
  portugues:
      'Vinde, Espírito Santo, enchei os corações dos vossos fiéis e '
      'acendei neles o fogo do vosso amor.\n\n'
      '℣. Enviai o vosso Espírito e tudo será criado.\n'
      '℟. E renovareis a face da terra.\n\n'
      'Oremos. Ó Deus, que instruístes os corações dos vossos fiéis '
      'com a luz do Espírito Santo, fazei que apreciemos retamente '
      'todas as coisas segundo o mesmo Espírito e gozemos sempre da '
      'sua consolação. Por Cristo, nosso Senhor. Amém.',
  latim:
      'Veni, Sancte Spiritus, reple tuorum corda fidelium, et tui '
      'amoris in eis ignem accende.\n\n'
      '℣. Emitte Spiritum tuum et creabuntur.\n'
      '℟. Et renovabis faciem terrae.\n\n'
      'Oremus. Deus, qui corda fidelium Sancti Spiritus '
      'illustratione docuisti, da nobis in eodem Spiritu recta sapere '
      'et de eius semper consolatione gaudere. Per Christum Dominum '
      'nostrum. Amen.',
);

const oracaoAlmaDeCristo = Oracao(
  id: 'alma-de-cristo',
  titulo: 'Alma de Cristo',
  tituloLatim: 'Anima Christi',
  simbolo: 'calice',
  portugues:
      'Alma de Cristo, santificai-me. Corpo de Cristo, salvai-me. '
      'Sangue de Cristo, inebriai-me. Água do lado de Cristo, '
      'lavai-me. Paixão de Cristo, confortai-me. Ó bom Jesus, '
      'ouvi-me. Dentro das vossas chagas, escondei-me. Não permitais '
      'que eu me separe de vós. Do inimigo maligno, defendei-me. Na '
      'hora da minha morte, chamai-me. E mandai-me ir para vós, para '
      'que vos louve com os vossos santos pelos séculos dos séculos. '
      'Amém.',
  latim:
      'Anima Christi, sanctifica me. Corpus Christi, salva me. '
      'Sanguis Christi, inebria me. Aqua lateris Christi, lava me. '
      'Passio Christi, conforta me. O bone Iesu, exaudi me. Intra tua '
      'vulnera absconde me. Ne permittas me separari a te. Ab hoste '
      'maligno defende me. In hora mortis meae voca me. Et iube me '
      'venire ad te, ut cum Sanctis tuis laudem te in saecula '
      'saeculorum. Amen.',
);

const oracaoLembraiVos = Oracao(
  id: 'lembrai-vos',
  titulo: 'Lembrai-vos',
  tituloLatim: 'Memorare',
  simbolo: 'flor',
  portugues:
      'Lembrai-vos, ó piíssima Virgem Maria, que nunca se ouviu '
      'dizer que algum daqueles que têm recorrido à vossa proteção, '
      'implorado a vossa assistência e reclamado o vosso socorro, '
      'fosse por vós desamparado. Animado eu, pois, com igual '
      'confiança, a vós, ó Virgem entre todas singular, como a Mãe '
      'recorro; de vós me valho e, gemendo sob o peso dos meus '
      'pecados, me prostro a vossos pés. Não desprezeis as minhas '
      'súplicas, ó Mãe do Verbo, mas dignai-vos de as ouvir propícia '
      'e de me alcançar o que vos rogo. Amém.',
  latim:
      'Memorare, o piissima Virgo Maria, non esse auditum a saeculo, '
      'quemquam ad tua recurrentem praesidia, tua implorantem '
      'auxilia, tua petentem suffragia esse derelictum. Ego tali '
      'animatus confidentia, ad te, Virgo virginum, Mater, curro; ad '
      'te venio, coram te gemens peccator assisto. Noli, Mater Verbi, '
      'verba mea despicere, sed audi propitia et exaudi. Amen.',
);

const oracaoAtoDeContricao = Oracao(
  id: 'ato-de-contricao',
  titulo: 'Ato de contrição',
  tituloLatim: 'Actus contritionis',
  simbolo: 'coracao',
  portugues:
      'Meu Deus, porque sois infinitamente bom e vos amo de todo o '
      'meu coração, pesa-me de vos ter ofendido e, com o auxílio da '
      'vossa divina graça, proponho firmemente emendar-me e nunca '
      'mais vos tornar a ofender. Peço e espero o perdão das minhas '
      'culpas pela vossa infinita misericórdia. Amém.',
  latim:
      'Deus meus, ex toto corde paenitet me omnium meorum '
      'peccatorum, eaque detestor, quia peccando, non solum poenas a '
      'te iuste statutas promeritus sum, sed praesertim quia offendi '
      'te, summum bonum, ac dignum qui super omnia diligaris. Ideo '
      'firmiter propono, adiuvante gratia tua, de cetero me non '
      'peccaturum peccandique occasiones proximas fugiturum. Amen.',
);

const oracaoOhMeuJesus = Oracao(
  id: 'oh-meu-jesus',
  titulo: 'Ó meu Jesus',
  tituloLatim: 'O mi Iesu',
  simbolo: 'cruz',
  portugues:
      'Ó meu Jesus, perdoai-nos, livrai-nos do fogo do inferno, '
      'levai as almas todas para o céu e socorrei principalmente as '
      'que mais precisarem.',
  latim:
      'O mi Iesu, dimitte nobis debita nostra, libera nos ab igne '
      'inferni, perduc in caelum omnes animas, praesertim eas quae '
      'misericordia tua maxime indigent.',
);

const oracoesConhecidas = <Oracao>[
  oracaoPaiNosso,
  oracaoAveMaria,
  oracaoGloria,
  oracaoCredo,
  oracaoSalveRainha,
  oracaoAnjoDeDeus,
  oracaoVindeEspiritoSanto,
  oracaoAlmaDeCristo,
  oracaoLembraiVos,
  oracaoAtoDeContricao,
  oracaoSinalDaCruz,
  oracaoOhMeuJesus,
];

Oracao oracaoPorId(String id) => oracoesConhecidas.firstWhere(
  (o) => o.id == id,
  orElse: () => oracaoAveMaria,
);

enum ConjuntoMisterios { gozosos, luminosos, dolorosos, gloriosos }

extension ConjuntoMisteriosTexto on ConjuntoMisterios {
  String get id => name;

  String get titulo => switch (this) {
    ConjuntoMisterios.gozosos => 'Mistérios gozosos',
    ConjuntoMisterios.luminosos => 'Mistérios luminosos',
    ConjuntoMisterios.dolorosos => 'Mistérios dolorosos',
    ConjuntoMisterios.gloriosos => 'Mistérios gloriosos',
  };

  String get tituloLatim => switch (this) {
    ConjuntoMisterios.gozosos => 'Mysteria gaudiosa',
    ConjuntoMisterios.luminosos => 'Mysteria luminosa',
    ConjuntoMisterios.dolorosos => 'Mysteria dolorosa',
    ConjuntoMisterios.gloriosos => 'Mysteria gloriosa',
  };

  String get dias => switch (this) {
    ConjuntoMisterios.gozosos => 'Segunda e sábado',
    ConjuntoMisterios.luminosos => 'Quinta-feira',
    ConjuntoMisterios.dolorosos => 'Terça e sexta',
    ConjuntoMisterios.gloriosos => 'Quarta e domingo',
  };

  String tituloEm(IdiomaOracao idioma) =>
      idioma == IdiomaOracao.latim ? tituloLatim : titulo;
}

ConjuntoMisterios conjuntoMisteriosPorId(String? id) =>
    ConjuntoMisterios.values.firstWhere(
      (c) => c.id == id,
      orElse: () => misteriosDoDia(DateTime.now()),
    );

/// Distribuição atual dos mistérios pela semana.
ConjuntoMisterios misteriosDoDia(DateTime data) => switch (data.weekday) {
  DateTime.monday || DateTime.saturday => ConjuntoMisterios.gozosos,
  DateTime.tuesday || DateTime.friday => ConjuntoMisterios.dolorosos,
  DateTime.thursday => ConjuntoMisterios.luminosos,
  _ => ConjuntoMisterios.gloriosos,
};

class Misterio {
  const Misterio({
    required this.titulo,
    required this.tituloLatim,
    required this.referencia,
    required this.fruto,
    required this.frutoLatim,
  });

  final String titulo;
  final String tituloLatim;
  final String referencia;
  final String fruto;
  final String frutoLatim;

  String tituloEm(IdiomaOracao idioma) =>
      idioma == IdiomaOracao.latim ? tituloLatim : titulo;

  String frutoEm(IdiomaOracao idioma) =>
      idioma == IdiomaOracao.latim ? frutoLatim : fruto;
}

const misteriosDoTerco = <ConjuntoMisterios, List<Misterio>>{
  ConjuntoMisterios.gozosos: [
    Misterio(
      titulo: 'A Anunciação do Anjo a Maria',
      tituloLatim: 'Annuntiatio',
      referencia: 'Lc 1,26-38',
      fruto: 'Humildade',
      frutoLatim: 'Humilitas',
    ),
    Misterio(
      titulo: 'A Visitação de Maria a Isabel',
      tituloLatim: 'Visitatio',
      referencia: 'Lc 1,39-56',
      fruto: 'Caridade',
      frutoLatim: 'Caritas',
    ),
    Misterio(
      titulo: 'O Nascimento de Jesus em Belém',
      tituloLatim: 'Nativitas Domini',
      referencia: 'Lc 2,1-20',
      fruto: 'Pobreza de espírito',
      frutoLatim: 'Paupertas spiritus',
    ),
    Misterio(
      titulo: 'A Apresentação de Jesus no Templo',
      tituloLatim: 'Praesentatio',
      referencia: 'Lc 2,22-38',
      fruto: 'Obediência',
      frutoLatim: 'Oboedientia',
    ),
    Misterio(
      titulo: 'A Perda e o Encontro de Jesus no Templo',
      tituloLatim: 'Inventio in Templo',
      referencia: 'Lc 2,41-52',
      fruto: 'Buscar Jesus',
      frutoLatim: 'Quaerere Iesum',
    ),
  ],
  ConjuntoMisterios.luminosos: [
    Misterio(
      titulo: 'O Batismo de Jesus no Jordão',
      tituloLatim: 'Baptismus Domini',
      referencia: 'Mt 3,13-17',
      fruto: 'Filhos no Filho',
      frutoLatim: 'Filii in Filio',
    ),
    Misterio(
      titulo: 'As Bodas de Caná',
      tituloLatim: 'Nuptiae in Cana',
      referencia: 'Jo 2,1-12',
      fruto: 'Confiança em Maria',
      frutoLatim: 'Fiducia in Mariam',
    ),
    Misterio(
      titulo: 'O Anúncio do Reino de Deus',
      tituloLatim: 'Proclamatio Regni',
      referencia: 'Mc 1,14-15',
      fruto: 'Conversão',
      frutoLatim: 'Conversio',
    ),
    Misterio(
      titulo: 'A Transfiguração de Jesus',
      tituloLatim: 'Transfiguratio',
      referencia: 'Lc 9,28-36',
      fruto: 'Desejo de santidade',
      frutoLatim: 'Desiderium sanctitatis',
    ),
    Misterio(
      titulo: 'A Instituição da Eucaristia',
      tituloLatim: 'Institutio Eucharistiae',
      referencia: 'Lc 22,14-20',
      fruto: 'Amor eucarístico',
      frutoLatim: 'Amor eucharisticus',
    ),
  ],
  ConjuntoMisterios.dolorosos: [
    Misterio(
      titulo: 'A Agonia de Jesus no Horto',
      tituloLatim: 'Agonia in Horto',
      referencia: 'Lc 22,39-46',
      fruto: 'Contrição',
      frutoLatim: 'Contritio',
    ),
    Misterio(
      titulo: 'A Flagelação de Jesus',
      tituloLatim: 'Flagellatio',
      referencia: 'Jo 19,1',
      fruto: 'Mortificação',
      frutoLatim: 'Mortificatio',
    ),
    Misterio(
      titulo: 'A Coroação de Espinhos',
      tituloLatim: 'Coronatio spinarum',
      referencia: 'Mt 27,27-31',
      fruto: 'Humildade',
      frutoLatim: 'Humilitas',
    ),
    Misterio(
      titulo: 'Jesus carrega a cruz',
      tituloLatim: 'Baiulatio Crucis',
      referencia: 'Jo 19,16-17',
      fruto: 'Paciência',
      frutoLatim: 'Patientia',
    ),
    Misterio(
      titulo: 'A Crucificação e Morte de Jesus',
      tituloLatim: 'Crucifixio',
      referencia: 'Lc 23,33-46',
      fruto: 'Amor até o fim',
      frutoLatim: 'Amor usque in finem',
    ),
  ],
  ConjuntoMisterios.gloriosos: [
    Misterio(
      titulo: 'A Ressurreição de Jesus',
      tituloLatim: 'Resurrectio',
      referencia: 'Lc 24,1-12',
      fruto: 'Fé viva',
      frutoLatim: 'Fides viva',
    ),
    Misterio(
      titulo: 'A Ascensão de Jesus ao céu',
      tituloLatim: 'Ascensio',
      referencia: 'At 1,6-11',
      fruto: 'Esperança do céu',
      frutoLatim: 'Spes caeli',
    ),
    Misterio(
      titulo: 'A Vinda do Espírito Santo',
      tituloLatim: 'Descensus Spiritus Sancti',
      referencia: 'At 2,1-13',
      fruto: 'Dons do Espírito',
      frutoLatim: 'Dona Spiritus',
    ),
    Misterio(
      titulo: 'A Assunção de Maria ao céu',
      tituloLatim: 'Assumptio Mariae',
      referencia: 'Ap 12,1',
      fruto: 'Boa morte',
      frutoLatim: 'Bona mors',
    ),
    Misterio(
      titulo: 'A Coroação de Maria como Rainha',
      tituloLatim: 'Coronatio Mariae',
      referencia: 'Ap 12,1',
      fruto: 'Confiança em Maria',
      frutoLatim: 'Fiducia in Mariam',
    ),
  ],
};

enum TipoPassoTerco {
  sinalDaCruz,
  oferecimento,
  credo,
  paiNosso,
  aveMaria,
  gloria,
  misterio,
  ohMeuJesus,
  agradecimento,
  salveRainha,
  intencoesPapa,
  conclusao,
}

class PassoTerco {
  const PassoTerco({
    required this.tipo,
    required this.titulo,
    required this.tituloLatim,
    required this.texto,
    required this.textoLatim,
    this.dezena,
    this.conta,
    this.misterio,
    this.oracaoId,
  });

  final TipoPassoTerco tipo;
  final String titulo;
  final String tituloLatim;
  final String texto;
  final String textoLatim;

  /// 1..5 nas dezenas; nulo na abertura e no encerramento.
  final int? dezena;

  /// 1..10 nas Ave Marias de uma dezena; 1..3 nas iniciais.
  final int? conta;
  final Misterio? misterio;

  /// Oração gravada correspondente, quando o passo é uma oração.
  final String? oracaoId;

  String tituloEm(IdiomaOracao idioma) =>
      idioma == IdiomaOracao.latim ? tituloLatim : titulo;

  String textoEm(IdiomaOracao idioma) =>
      idioma == IdiomaOracao.latim ? textoLatim : texto;

  bool get ehContaGrande =>
      tipo == TipoPassoTerco.credo ||
      tipo == TipoPassoTerco.paiNosso ||
      tipo == TipoPassoTerco.gloria ||
      tipo == TipoPassoTerco.salveRainha;
}

PassoTerco _passoOracao(
  Oracao oracao,
  TipoPassoTerco tipo, {
  int? dezena,
  int? conta,
  Misterio? misterio,
  String? titulo,
  String? tituloLatim,
}) => PassoTerco(
  tipo: tipo,
  titulo: titulo ?? oracao.titulo,
  tituloLatim: tituloLatim ?? oracao.tituloLatim,
  texto: oracao.portugues,
  textoLatim: oracao.latim,
  dezena: dezena,
  conta: conta,
  misterio: misterio,
  oracaoId: oracao.id,
);

/// Terço completo: oferecimento, Credo, Pai Nosso, três Ave
/// Marias e Glória no pendente; depois do entremeio, cada dezena
/// começa direto com o anúncio e as dez Ave Marias — sem outro
/// Pai Nosso abrindo a dezena. O Pai Nosso azul fica só entre
/// uma dezena e outra (quatro na volta), fechando a anterior
/// depois do Glória e do Ó meu Jesus.
List<PassoTerco> passosDoTerco(ConjuntoMisterios conjunto) {
  final passos = <PassoTerco>[
    _passoOracao(oracaoSinalDaCruz, TipoPassoTerco.sinalDaCruz),
    const PassoTerco(
      tipo: TipoPassoTerco.oferecimento,
      titulo: 'Oferecimento',
      tituloLatim: 'Oblatio',
      texto:
          'Divino Jesus, eu vos ofereço este terço que vou rezar, '
          'meditando nos mistérios da nossa redenção. Concedei-me, por '
          'intercessão da Virgem Maria, Mãe de Deus e nossa Mãe, as '
          'virtudes que me são necessárias para bem rezá-lo e a graça '
          'de ganhar as indulgências desta santa devoção.',
      textoLatim:
          'Divine Iesu, tibi offero hoc rosarium quod recitare incipio, '
          'mysteria redemptionis nostrae meditando. Concede mihi, '
          'intercedente Virgine Maria, Dei Matre et Matre nostra, '
          'virtutes ad illud bene recitandum necessarias et gratiam '
          'indulgentias huius sanctae devotionis lucrandi.',
    ),
    _passoOracao(oracaoCredo, TipoPassoTerco.credo),
    _passoOracao(oracaoPaiNosso, TipoPassoTerco.paiNosso),
  ];

  const virtudes = [
    ('Ave Maria · Fé', 'Ave Maria · Fides'),
    ('Ave Maria · Esperança', 'Ave Maria · Spes'),
    ('Ave Maria · Caridade', 'Ave Maria · Caritas'),
  ];
  for (var i = 0; i < 3; i++) {
    passos.add(
      _passoOracao(
        oracaoAveMaria,
        TipoPassoTerco.aveMaria,
        conta: i + 1,
        titulo: virtudes[i].$1,
        tituloLatim: virtudes[i].$2,
      ),
    );
  }
  passos.add(_passoOracao(oracaoGloria, TipoPassoTerco.gloria));

  final misterios = misteriosDoTerco[conjunto]!;
  for (var d = 0; d < misterios.length; d++) {
    final misterio = misterios[d];
    final dezena = d + 1;
    passos.add(
      PassoTerco(
        tipo: TipoPassoTerco.misterio,
        titulo: '$dezenaº mistério',
        tituloLatim: 'Mysterium $dezena',
        texto:
            '${misterio.titulo}\n${misterio.referencia}\n'
            'Fruto: ${misterio.fruto}',
        textoLatim:
            '${misterio.tituloLatim}\n${misterio.referencia}\n'
            'Fructus: ${misterio.frutoLatim}',
        dezena: dezena,
        misterio: misterio,
      ),
    );
    for (var conta = 1; conta <= 10; conta++) {
      passos.add(
        _passoOracao(
          oracaoAveMaria,
          TipoPassoTerco.aveMaria,
          dezena: dezena,
          conta: conta,
          misterio: misterio,
          titulo: 'Ave Maria · $conta de 10',
          tituloLatim: 'Ave Maria · $conta ex 10',
        ),
      );
    }
    passos.add(
      _passoOracao(
        oracaoGloria,
        TipoPassoTerco.gloria,
        dezena: dezena,
        misterio: misterio,
      ),
    );
    passos.add(
      _passoOracao(
        oracaoOhMeuJesus,
        TipoPassoTerco.ohMeuJesus,
        dezena: dezena,
        misterio: misterio,
      ),
    );
    // Conta grande entre as dezenas: o Pai Nosso fecha a dezena
    // que terminou. Na última não há Pai Nosso: volta ao entremeio.
    if (dezena < 5) {
      passos.add(
        _passoOracao(oracaoPaiNosso, TipoPassoTerco.paiNosso, dezena: dezena),
      );
    }
  }

  passos.addAll([
    const PassoTerco(
      tipo: TipoPassoTerco.agradecimento,
      titulo: 'Agradecimento',
      tituloLatim: 'Gratiarum actio',
      texto:
          'Infinitas graças vos damos, soberana Rainha, pelos '
          'benefícios que todos os dias recebemos de vossas mãos '
          'liberais. Dignai-vos, agora e para sempre, tomar-nos '
          'debaixo do vosso poderoso amparo e, para mais vos obrigar, '
          'vos saudamos com uma Salve Rainha.',
      textoLatim:
          'Infinitas tibi gratias agimus, Regina clementissima, pro '
          'beneficiis quae quotidie e liberalibus manibus tuis '
          'accipimus. Dignare nos nunc et semper sub potenti '
          'praesidio tuo custodire; teque Salve Regina salutamus.',
    ),
    _passoOracao(oracaoSalveRainha, TipoPassoTerco.salveRainha),
    const PassoTerco(
      tipo: TipoPassoTerco.intencoesPapa,
      titulo: 'Pelas intenções do Papa',
      tituloLatim: 'Pro intentionibus Papae',
      texto: 'Pai Nosso, Ave Maria e Glória pelas intenções do Papa.',
      textoLatim:
          'Pater noster, Ave Maria et Gloria Patri pro intentionibus '
          'Papae.',
    ),
    _passoOracao(
      oracaoPaiNosso,
      TipoPassoTerco.paiNosso,
      titulo: 'Pai Nosso · Papa',
      tituloLatim: 'Pater noster · Papa',
    ),
    _passoOracao(
      oracaoAveMaria,
      TipoPassoTerco.aveMaria,
      titulo: 'Ave Maria · Papa',
      tituloLatim: 'Ave Maria · Papa',
    ),
    _passoOracao(
      oracaoGloria,
      TipoPassoTerco.gloria,
      titulo: 'Glória · Papa',
      tituloLatim: 'Gloria Patri · Papa',
    ),
    _passoOracao(
      oracaoSinalDaCruz,
      TipoPassoTerco.conclusao,
      titulo: 'Sinal da cruz',
      tituloLatim: 'Signum Crucis',
    ),
  ]);
  return passos;
}

/// Onde o passo fica no terço físico desenhado em volta da tela:
/// cruz e contas do pendente embaixo, entremeio no encontro e a
/// volta com dez Ave Marias de cada lado dele, separadas por
/// quatro contas grandes de Pai Nosso entre as dezenas.
enum LugarContaTerco { cruz, pendenteGrande, pendente, medalha, volta }

class ContaTerco {
  const ContaTerco(this.lugar, {this.indice = 0, this.grande = false});

  final LugarContaTerco lugar;

  /// Na volta: 0..53. No pendente: 0..2 (as três Ave Marias).
  final int indice;
  final bool grande;

  @override
  bool operator ==(Object other) =>
      other is ContaTerco &&
      other.lugar == lugar &&
      other.indice == indice &&
      other.grande == grande;

  @override
  int get hashCode => Object.hash(lugar, indice, grande);
}

/// Contas da volta: 50 pequenas + 4 grandes entre as dezenas.
/// O entremeio faz o papel da quinta conta grande.
const totalContasVoltaTerco = 54;

/// A conta em que os dedos estão neste passo, na estrutura clássica:
/// cruz (sinal, oferecimento e Credo), conta grande e três Ave Marias
/// do pendente, medalha no Glória inicial, volta das dezenas e, no
/// encerramento, medalha e pendente de novo até a cruz.
ContaTerco contaDoPassoTerco(PassoTerco passo) {
  final dezena = passo.dezena;
  if (dezena != null) {
    // Volta a partir do entremeio: dez pequenas, uma grande,
    // dez pequenas... A última dezena termina de volta ao
    // entremeio, sem conta grande antes dela.
    final base = (dezena - 1) * 11;
    return switch (passo.tipo) {
      TipoPassoTerco.misterio =>
        dezena == 1
            ? const ContaTerco(LugarContaTerco.medalha, grande: true)
            : ContaTerco(LugarContaTerco.volta, indice: base - 1, grande: true),
      TipoPassoTerco.aveMaria => ContaTerco(
        LugarContaTerco.volta,
        indice: base + (passo.conta ?? 1).clamp(1, 10) - 1,
      ),
      // Glória, Ó meu Jesus e o Pai Nosso entre as dezenas ficam
      // na conta grande seguinte; na última, no entremeio.
      _ =>
        dezena < 5
            ? ContaTerco(LugarContaTerco.volta, indice: base + 10, grande: true)
            : const ContaTerco(LugarContaTerco.medalha, grande: true),
    };
  }
  return switch (passo.tipo) {
    TipoPassoTerco.sinalDaCruz ||
    TipoPassoTerco.oferecimento ||
    TipoPassoTerco.credo ||
    TipoPassoTerco.conclusao => const ContaTerco(
      LugarContaTerco.cruz,
      grande: true,
    ),
    TipoPassoTerco.paiNosso => const ContaTerco(
      LugarContaTerco.pendenteGrande,
      grande: true,
    ),
    TipoPassoTerco.aveMaria => ContaTerco(
      LugarContaTerco.pendente,
      indice: ((passo.conta ?? 2) - 1).clamp(0, 2),
    ),
    _ => const ContaTerco(LugarContaTerco.medalha, grande: true),
  };
}

/// Divide uma oração longa em partes legíveis sem rolagem, cortando
/// só entre frases, cláusulas e parágrafos. A voz continua lendo o texto inteiro.
List<String> dividirOracao(String texto, {int maxCaracteres = 240}) {
  final limpo = texto.trim();
  if (limpo.length <= maxCaracteres) return [limpo];
  final frases = <String>[];
  for (final paragrafo in limpo.split(RegExp(r'\n\s*\n'))) {
    final partes = paragrafo
        .split(RegExp(r'(?<=[.!?;])\s+'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty);
    frases.addAll(partes);
  }
  final paginas = <String>[];
  var atual = '';
  for (final frase in frases) {
    if (atual.isNotEmpty && atual.length + frase.length + 1 > maxCaracteres) {
      paginas.add(atual);
      atual = frase;
    } else {
      atual = atual.isEmpty ? frase : '$atual $frase';
    }
  }
  if (atual.isNotEmpty) paginas.add(atual);
  return paginas.isEmpty ? [limpo] : paginas;
}
