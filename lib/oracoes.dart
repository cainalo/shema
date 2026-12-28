/// Orações tradicionais e terço guiado do Dabar.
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

const oracaoImaculada = Oracao(
  id: 'imaculada',
  titulo: 'Imaculada do Espírito Santo',
  tituloLatim: 'Immaculata Spiritus Sancti',
  simbolo: 'pomba',
  portugues:
      'Imaculada do Espírito Santo, pelo poder que o eterno Pai te '
      'deu sobre os anjos e arcanjos, enviai fileiras de anjos com o '
      'chefe São Miguel Arcanjo para livrar-nos do maligno e '
      'curar-nos, amém.',
  latim:
      'Immaculata Spiritus Sancti, per potestatem quam Pater '
      'aeternus tibi dedit super angelos et archangelos, mitte '
      'agmina angelorum cum duce Sancto Michaele Archangelo, ut nos '
      'a maligno liberent et sanent. Amen.',
);

const oracaoProvidencia = Oracao(
  id: 'providencia-santissima',
  titulo: 'Providência Santíssima',
  tituloLatim: 'Providentia Sanctissima',
  simbolo: 'sol',
  portugues:
      'Providência Santíssima do Eterno Onipotente e '
      'misericordiosíssimo Deus, que tudo tendes providenciado, '
      'providenciareis para o nosso bem. Providenciai em todas as '
      'nossas necessidades, assim creio, assim espero. Seja sempre '
      'feita a vossa santíssima vontade. Amém.',
  latim:
      'Providentia Sanctissima aeterni, omnipotentis et '
      'misericordiosissimi Dei, qui omnia providisti, providebis in '
      'bonum nostrum; provide in omnibus necessitatibus nostris. '
      'Sic credo, sic spero, fiat semper sanctissima voluntas tua. '
      'Amen.',
);

/// Angelus: rezado tradicionalmente às 06:00, 12:00 e 18:00.
/// No Tempo Pascal, a Igreja o substitui pelo Regina Caeli.
const oracaoAngelus = Oracao(
  id: 'angelus',
  titulo: 'Angelus',
  tituloLatim: 'Angelus Domini',
  simbolo: 'asa',
  portugues:
      'V. O anjo do Senhor anunciou a Maria.\n'
      'R. E ela concebeu do Espírito Santo.\n\n'
      'Ave Maria, cheia de graça, o Senhor é convosco; bendita sois '
      'vós entre as mulheres, e bendito é o fruto do vosso ventre, '
      'Jesus. Santa Maria, Mãe de Deus, rogai por nós, pecadores, '
      'agora e na hora de nossa morte. Amém.\n\n'
      'V. Eis aqui a escrava do Senhor.\n'
      'R. Faça-se em mim segundo a vossa palavra.\n\n'
      'Ave Maria, cheia de graça, o Senhor é convosco; bendita sois '
      'vós entre as mulheres, e bendito é o fruto do vosso ventre, '
      'Jesus. Santa Maria, Mãe de Deus, rogai por nós, pecadores, '
      'agora e na hora de nossa morte. Amém.\n\n'
      'V. E o Verbo se fez carne.\n'
      'R. E habitou entre nós.\n\n'
      'Ave Maria, cheia de graça, o Senhor é convosco; bendita sois '
      'vós entre as mulheres, e bendito é o fruto do vosso ventre, '
      'Jesus. Santa Maria, Mãe de Deus, rogai por nós, pecadores, '
      'agora e na hora de nossa morte. Amém.\n\n'
      'V. Rogai por nós, santa Mãe de Deus.\n'
      'R. Para que sejamos dignos das promessas de Cristo.\n\n'
      'Oremos. Infundi, Senhor, em nossos corações a vossa graça, '
      'para que, conhecendo pela anunciação do anjo a encarnação de '
      'Cristo, vosso Filho, cheguemos, pela sua paixão e cruz, à '
      'glória da ressurreição. Por Cristo, nosso Senhor. Amém.',
  latim:
      'V. Angelus Domini nuntiavit Mariae.\n'
      'R. Et concepit de Spiritu Sancto.\n\n'
      'Ave Maria, gratia plena, Dominus tecum; benedicta tu in '
      'mulieribus, et benedictus fructus ventris tui, Iesus. Sancta '
      'Maria, Mater Dei, ora pro nobis peccatoribus, nunc et in hora '
      'mortis nostrae. Amen.\n\n'
      'V. Ecce ancilla Domini.\n'
      'R. Fiat mihi secundum verbum tuum.\n\n'
      'Ave Maria, gratia plena, Dominus tecum; benedicta tu in '
      'mulieribus, et benedictus fructus ventris tui, Iesus. Sancta '
      'Maria, Mater Dei, ora pro nobis peccatoribus, nunc et in hora '
      'mortis nostrae. Amen.\n\n'
      'V. Et Verbum caro factum est.\n'
      'R. Et habitavit in nobis.\n\n'
      'Ave Maria, gratia plena, Dominus tecum; benedicta tu in '
      'mulieribus, et benedictus fructus ventris tui, Iesus. Sancta '
      'Maria, Mater Dei, ora pro nobis peccatoribus, nunc et in hora '
      'mortis nostrae. Amen.\n\n'
      'V. Ora pro nobis, sancta Dei Genetrix.\n'
      'R. Ut digni efficiamur promissionibus Christi.\n\n'
      'Oremus. Gratiam tuam, quaesumus, Domine, mentibus nostris '
      'infunde; ut qui, angelo nuntiante, Christi Filii tui '
      'incarnationem cognovimus, per passionem eius et crucem ad '
      'resurrectionis gloriam perducamur. Per eundem Christum '
      'Dominum nostrum. Amen.',
);

/// Regina Caeli: substitui o Angelus no Tempo Pascal, da Páscoa
/// a Pentecostes, nos mesmos horários.
const oracaoReginaCaeli = Oracao(
  id: 'regina-caeli',
  titulo: 'Regina Caeli',
  tituloLatim: 'Regina Caeli',
  simbolo: 'coroa',
  portugues:
      'Rainha do céu, alegrai-vos, aleluia.\n'
      'Porque aquele que merecestes trazer em vosso seio, aleluia.\n'
      'Ressuscitou como disse, aleluia.\n'
      'Rogai a Deus por nós, aleluia.\n\n'
      'V. Alegrai-vos e exultai, ó Virgem Maria, aleluia.\n'
      'R. Porque o Senhor ressuscitou verdadeiramente, aleluia.\n\n'
      'Oremos. Ó Deus, que vos dignastes alegrar o mundo com a '
      'ressurreição de vosso Filho, nosso Senhor Jesus Cristo, '
      'concedei-nos, por intercessão da Virgem Maria, sua Mãe, '
      'alcançar as alegrias da vida eterna. Por Cristo, nosso '
      'Senhor. Amém.',
  latim:
      'Regina caeli, laetare, alleluia.\n'
      'Quia quem meruisti portare, alleluia.\n'
      'Resurrexit, sicut dixit, alleluia.\n'
      'Ora pro nobis Deum, alleluia.\n\n'
      'V. Gaude et laetare, Virgo Maria, alleluia.\n'
      'R. Quia surrexit Dominus vere, alleluia.\n\n'
      'Oremus. Deus, qui per resurrectionem Filii tui, Domini '
      'nostri Iesu Christi, mundum laetificare dignatus es: praesta, '
      'quaesumus; ut, per eius Genetricem Virginem Mariam, '
      'perpetuae capiamus gaudia vitae. Per eundem Christum '
      'Dominum nostrum. Amen.',
);

/// Oferecimento do dia, ao acordar: fórmula tradicional do
/// Apostolado da Oração.
const oracaoOferecimentoDia = Oracao(
  id: 'oferecimento-do-dia',
  titulo: 'Oferecimento do dia',
  tituloLatim: 'Oblatio diei',
  simbolo: 'sol',
  portugues:
      'Ó Jesus, por meio do Coração Imaculado de Maria, eu vos '
      'ofereço as orações, obras, alegrias e sofrimentos deste dia, '
      'em reparação das ofensas e por todas as intenções do vosso '
      'Sagrado Coração. Amém.',
  latim:
      'O Iesu, per Cor Immaculatum Mariae, tibi offero preces, '
      'opera, gaudia et dolores huius diei, in reparationem '
      'offensarum et pro omnibus intentionibus Sacri Cordis tui. '
      'Amen.',
);

/// Hora da Misericórdia, às 15:00: memória da Paixão na hora em
/// que Cristo expirou na cruz.
const oracaoHoraMisericordia = Oracao(
  id: 'hora-da-misericordia',
  titulo: 'Hora da Misericórdia',
  tituloLatim: 'Hora Misericordiae',
  simbolo: 'coracao',
  portugues:
      'Senhor Jesus, nesta hora em que expirastes na cruz por amor '
      'de nós, eu me uno à vossa Paixão. Pela vossa dolorosa Paixão, '
      'tende misericórdia de nós e do mundo inteiro. Jesus, eu '
      'confio em vós. Amém.',
  latim:
      'Domine Iesu, hac hora qua in cruce pro nobis exspirasti, '
      'passioni tuae me coniungo. Per dolorosam passionem tuam, '
      'miserere nobis et totius mundi. Iesu, in te confido. Amen.',
);

/// Exame da noite, antes de dormir: agradecer, rever o dia,
/// pedir perdão e propor a emenda.
const oracaoExameNoite = Oracao(
  id: 'exame-da-noite',
  titulo: 'Exame da noite',
  tituloLatim: 'Examen noctis',
  simbolo: 'estrela',
  portugues:
      'Meu Deus, eu vos agradeço por este dia e por todos os '
      'benefícios recebidos. Iluminai-me para conhecer as minhas '
      'faltas.\n\n'
      'Revejo, em silêncio, o dia que passou: os pensamentos, as '
      'palavras, as obras e as omissões.\n\n'
      'Meu Deus, porque sois infinitamente bom e vos amo de todo o '
      'meu coração, pesa-me de vos ter ofendido e, com o auxílio da '
      'vossa divina graça, proponho firmemente emendar-me e nunca '
      'mais vos tornar a ofender. Peço e espero o perdão das minhas '
      'culpas pela vossa infinita misericórdia. Amém.\n\n'
      'Maria, minha Mãe, guardai-me nesta noite. Anjo de Deus, meu '
      'zeloso guardador, regei-me, guardai-me, governai-me e '
      'iluminai-me. Amém.',
  latim:
      'Deus meus, tibi gratias ago pro hac die et pro omnibus '
      'beneficiis acceptis. Illumina me, ut culpas meas cognoscam.\n\n'
      'In silentio diem praeteritam recenseo: cogitationes, verba, '
      'opera et omissiones.\n\n'
      'Deus meus, ex toto corde paenitet me omnium meorum '
      'peccatorum, eaque detestor, quia offendi te, summum bonum, '
      'ac dignum qui super omnia diligaris. Ideo firmiter propono, '
      'adiuvante gratia tua, de cetero me non peccaturum. Amen.\n\n'
      'Maria, Mater mea, hac nocte me custodi. Angele Dei, qui '
      'custos es mei, me illumina, custodi, rege et guberna. Amen.',
);

/// Fontes dos textos latinos conferidas em 2026-12-23:
/// São Miguel (forma curta de Leão XIII):
/// https://pt.wikipedia.org/wiki/Ora%C3%A7%C3%A3o_de_S%C3%A3o_Miguel_Arcanjo
/// Sub tuum praesidium (texto da Liturgia das Horas, edição típica de 2010):
/// https://locusmariologicus.org/en/antifona-mariana-sub-tuum-praesidium-en/
/// Magnificat (Vulgata, Lc 1,46-55, sem a doxologia final):
/// https://catholicbible.online/vulgate/NT/Lc
/// O português foi traduzido por mim a partir do latim, em palavras simples
/// e forma tradicional, sem copiar tradução editorial moderna protegida.
const oracaoSaoMiguelArcanjo = Oracao(
  id: 'sao-miguel-arcanjo',
  titulo: 'Oração a São Miguel Arcanjo',
  tituloLatim: 'Sancte Michael Archangele',
  simbolo: 'asa',
  portugues: 'São Miguel Arcanjo, defendei-nos no combate; sede nossa proteção contra a maldade e as ciladas do demônio. Que Deus lhe ordene, suplicamos humildemente; e vós, Príncipe da milícia celeste, pelo poder de Deus, precipitai no inferno Satanás e os outros espíritos malignos, que andam pelo mundo para perder as almas. Amém.',
  latim: 'Sancte Michael Archangele, defende nos in proelio; contra nequitiam et insidias diaboli esto praesidium. Imperet illi Deus, supplices deprecamur: tuque, Princeps militiae caelestis, Satanam aliosque spiritus malignos, qui ad perditionem animarum pervagantur in mundo, divina virtute, in infernum detrude. Amen.',
);

const oracaoAVossaProtecao = Oracao(
  id: 'a-vossa-protecao',
  titulo: 'À vossa proteção',
  tituloLatim: 'Sub tuum praesidium',
  simbolo: 'flor',
  portugues: 'À vossa proteção recorremos, santa Mãe de Deus; não desprezeis as nossas súplicas em nossas necessidades, mas livrai-nos sempre de todos os perigos, ó Virgem gloriosa e bendita. Amém.',
  latim: 'Sub tuum praesidium confugimus, Sancta Dei Genetrix. Nostras deprecationes ne despicias in necessitatibus, sed a periculis cunctis libera nos semper, Virgo gloriosa et benedicta. Amen.',
);

const oracaoMagnificat = Oracao(
  id: 'magnificat',
  titulo: 'Magnificat',
  tituloLatim: 'Magnificat',
  simbolo: 'estrela',
  portugues: 'A minha alma engrandece o Senhor,\ne o meu espírito exultou em Deus, meu Salvador,\nporque olhou para a humildade de sua serva.\nEis que, desde agora, todas as gerações me chamarão bem-aventurada,\nporque o Poderoso fez em mim grandes coisas,\ne santo é o seu nome,\ne a sua misericórdia, de geração em geração, sobre os que o temem.\nFez proezas com o seu braço;\ndispersou os soberbos no pensamento de seu coração.\nDepôs os poderosos de seus tronos\ne exaltou os humildes.\nEncheu de bens os famintos\ne despediu vazios os ricos.\nAcolheu Israel, seu servo,\nlembrado de sua misericórdia,\ncomo falou aos nossos pais,\na Abraão e à sua descendência, para sempre.',
  latim: 'Magnificat anima mea Dominum,\net exsultavit spiritus meus in Deo salutari meo,\nquia respexit humilitatem ancillae suae.\nEcce enim ex hoc beatam me dicent omnes generationes,\nquia fecit mihi magna qui potens est,\net sanctum nomen eius,\net misericordia eius a progenie in progenies timentibus eum.\nFecit potentiam in brachio suo,\ndispersit superbos mente cordis sui.\nDeposuit potentes de sede\net exaltavit humiles.\nEsurientes implevit bonis\net divites dimisit inanes.\nSuscepit Israel puerum suum,\nrecordatus misericordiae suae,\nsicut locutus est ad patres nostros,\nAbraham et semini eius in saecula.',
);

/// Fontes dos textos latinos conferidas em 2026-12-24:
/// Benedictus (Vulgata, Lc 1,68-79, sem a doxologia final; "visitavit"
/// como na Vulgata, não o "visitabit" da Liturgia das Horas):
/// https://catholicbible.online/vulgate/NT/Lc
/// Nunc dimittis (Vulgata, Lc 2,29-32):
/// https://www.biblegateway.com/passage/?search=Lucas%202&version=VULGATE;NABRE;NRSVCE;NIV;NKJV
/// Adoro te devote (hino eucarístico de Santo Tomás de Aquino, século
/// XIII, domínio público; texto tradicional, 7 estrofes):
/// https://en.wikipedia.org/wiki/Adoro_te_devote
/// O português foi traduzido por mim a partir do latim, em forma
/// tradicional, sem copiar tradução editorial moderna protegida.
const oracaoBenedictus = Oracao(
  id: 'benedictus',
  titulo: 'Benedictus — Cântico de Zacarias',
  tituloLatim: 'Benedictus',
  simbolo: 'sol',
  portugues: 'Bendito seja o Senhor, Deus de Israel,\nporque visitou e realizou a redenção do seu povo,\ne suscitou para nós uma força de salvação\nna casa de Davi, seu servo,\ncomo havia falado pela boca dos seus santos profetas,\ndesde os tempos antigos:\nsalvação dos nossos inimigos\ne da mão de todos os que nos odeiam;\npara usar de misericórdia com os nossos pais\ne recordar-se da sua santa aliança,\ndo juramento que fez a Abraão, nosso pai,\nde nos conceder que, sem temor,\nlivres da mão dos nossos inimigos, o sirvamos\nem santidade e justiça diante dele,\ntodos os dias da nossa vida.\nE tu, menino, serás chamado profeta do Altíssimo,\nporque irás adiante do Senhor a preparar os seus caminhos,\npara dar ao seu povo o conhecimento da salvação,\nno perdão dos seus pecados,\npelas entranhas de misericórdia do nosso Deus,\ncom as quais nos visitou o Sol nascente do alto,\npara iluminar os que estão sentados nas trevas e na sombra da morte\ne dirigir os nossos passos no caminho da paz.',
  latim: 'Benedictus Dominus Deus Israel,\nquia visitavit, et fecit redemptionem plebis suae,\net erexit cornu salutis nobis\nin domo David pueri sui,\nsicut locutus est per os sanctorum,\nqui a saeculo sunt, prophetarum eius:\nsalutem ex inimicis nostris,\net de manu omnium qui oderunt nos:\nad faciendam misericordiam cum patribus nostris:\net memorari testamenti sui sancti:\niusiurandum, quod iuravit ad Abraham patrem nostrum,\ndaturum se nobis\nut sine timore, de manu inimicorum nostrorum liberati,\nserviamus illi\nin sanctitate et iustitia coram ipso,\nomnibus diebus nostris.\nEt tu puer, propheta Altissimi vocaberis:\npraeibis enim ante faciem Domini parare vias eius,\nad dandam scientiam salutis plebi eius\nin remissionem peccatorum eorum\nper viscera misericordiae Dei nostri,\nin quibus visitavit nos, oriens ex alto:\nilluminare his qui in tenebris et in umbra mortis sedent:\nad dirigendos pedes nostros in viam pacis.',
);

const oracaoNuncDimittis = Oracao(
  id: 'nunc-dimittis',
  titulo: 'Nunc dimittis — Cântico de Simeão',
  tituloLatim: 'Nunc dimittis',
  simbolo: 'estrela',
  portugues: 'Agora, Senhor, deixai o vosso servo partir em paz,\nsegundo a vossa palavra,\nporque os meus olhos viram a vossa salvação,\nque preparastes diante de todos os povos:\nluz para revelação das nações\ne glória do vosso povo Israel.',
  latim: 'Nunc dimittis servum tuum Domine,\nsecundum verbum tuum in pace:\nquia viderunt oculi mei salutare tuum,\nquod parasti ante faciem omnium populorum:\nlumen ad revelationem gentium,\net gloriam plebis tuae Israel.',
);

const oracaoAdoroTeDevote = Oracao(
  id: 'adoro-te-devote',
  titulo: 'Adoro te devote',
  tituloLatim: 'Adoro te devote',
  simbolo: 'pao',
  portugues: 'Adoro-vos devotamente, Divindade escondida,\nque sob estas aparências verdadeiramente vos ocultais;\na vós o meu coração se submete por inteiro,\nporque, contemplando-vos, todo desfalece.\n\nA vista, o tato e o gosto em vós se enganam,\nmas só pelo ouvido com segurança se crê;\ncreio tudo o que disse o Filho de Deus:\nnada é mais verdadeiro que esta palavra da Verdade.\n\nNa cruz estava oculta somente a Divindade,\nmas aqui se oculta também a Humanidade;\ncrendo e confessando, porém, uma e outra,\npeço o que pediu o ladrão arrependido.\n\nNão vejo as chagas, como Tomé,\nmas vos confesso, contudo, meu Deus;\nfazei-me crer sempre mais em vós,\nem vós esperar e vos amar.\n\nÓ memorial da morte do Senhor,\nPão vivo, que dais vida ao homem,\nconcedei à minha alma viver de vós\ne sempre saborear-vos com doçura.\n\nPiedoso Pelicano, Jesus Senhor,\npurificai-me, impuro, com o vosso Sangue,\ndo qual uma só gota pode salvar\no mundo inteiro de todo pecado.\n\nJesus, a quem agora vejo velado,\npeço que se realize o que tanto desejo:\nque, vendo-vos com o rosto revelado,\nseja bem-aventurado com a visão da vossa glória. Amém.',
  latim: 'Adoro te devote, latens Deitas,\nquae sub his figuris vere latitas;\ntibi se cor meum totum subiicit,\nquia te contemplans totum deficit.\n\nVisus, tactus, gustus in te fallitur,\nsed auditu solo tuto creditur;\ncredo quidquid dixit Dei Filius:\nnil hoc verbo veritatis verius.\n\nIn cruce latebat sola Deitas,\nat hic latet simul et humanitas;\nambo tamen credens atque confitens,\npeto quod petivit latro paenitens.\n\nPlagas, sicut Thomas, non intueor,\nDeum tamen meum te confiteor;\nfac me tibi semper magis credere,\nin te spem habere, te diligere.\n\nO memoriale mortis Domini,\nPanis vivus, vitam praestans homini,\npraesta meae menti de te vivere\net te illi semper dulce sapere.\n\nPie Pelicane, Iesu Domine,\nme immundum munda tuo Sanguine,\ncuius una stilla salvum facere\ntotum mundum quit ab omni scelere.\n\nIesu, quem velatum nunc aspicio,\noro, fiat illud quod tam sitio:\nut te revelata cernens facie,\nvisu sim beatus tuae gloriae. Amen.',
);

/// Fontes dos textos latinos conferidas em 2026-12-25:
/// Tantum ergo (duas últimas estrofes do Pange lingua de Santo Tomás de
/// Aquino, c. 1264, domínio público; texto tradicional):
/// https://en.wikipedia.org/wiki/Pange_lingua_gloriosi_corporis_mysterium
/// Veni Creator Spiritus (hino do século IX atribuído a Rabano Mauro,
/// domínio público; revisão litúrgica de 1632, como na Liturgia das Horas):
/// https://en.wikipedia.org/wiki/Veni_Creator_Spiritus
/// Te Deum (hino antigo, séc. IV–V, autor incerto, domínio público;
/// texto romano tradicional com os versículos finais):
/// https://www.ewtn.com/catholicism/teachings/te-deum-12745
/// O português foi traduzido por mim a partir do latim, em forma
/// tradicional, sem copiar tradução editorial moderna protegida.
const oracaoTantumErgo = Oracao(
  id: 'tantum-ergo',
  titulo: 'Tantum ergo',
  tituloLatim: 'Tantum ergo',
  simbolo: 'calice',
  portugues: 'Adoremos, prostrados, tão grande Sacramento,\ne a antiga figura ceda lugar ao novo rito;\na fé supra o que falta aos sentidos.\n\nAo Pai que gera e ao Filho gerado\nsejam louvor e júbilo,\nsalvação, honra, poder e também bênção;\ne ao que de ambos procede\nseja igual louvor. Amém.',
  latim: 'Tantum ergo Sacramentum\nveneremur cernui:\net antiquum documentum\nnovo cedat ritui:\npraestet fides supplementum\nsensuum defectui.\n\nGenitori, Genitoque\nlaus et iubilatio,\nsalus, honor, virtus quoque\nsit et benedictio:\nprocedenti ab utroque\ncompar sit laudatio. Amen.',
);

const oracaoVeniCreatorSpiritus = Oracao(
  id: 'veni-creator-spiritus',
  titulo: 'Veni Creator Spiritus — Vinde, Espírito Criador',
  tituloLatim: 'Veni Creator Spiritus',
  simbolo: 'chama',
  portugues: 'Vinde, Espírito Criador,\nvisitai as mentes dos vossos,\nenchei da graça do alto\nos corações que criastes.\n\nVós, que sois chamado Paráclito,\ndom do Deus altíssimo,\nfonte viva, fogo, caridade\ne unção espiritual.\n\nVós, cujo dom é sete vezes,\ndedo da mão direita do Pai,\nvós, promessa fiel do Pai,\nenriqueceis os lábios com a palavra.\n\nAcendei a luz nos sentidos,\nderramai o amor nos corações,\ne a fraqueza do nosso corpo\nfirmai com força que não passa.\n\nAfastai para longe o inimigo\ne dai-nos logo a paz;\nindo vós à frente como guia,\nevitemos todo mal.\n\nConcedei que por vós conheçamos o Pai\ne conheçamos também o Filho,\ne que em vós, Espírito de ambos,\ncreiamos em todo tempo.\n\nGlória a Deus Pai,\ne ao Filho, que dos mortos\nressuscitou, e ao Paráclito,\npelos séculos dos séculos. Amém.',
  latim: 'Veni, Creator Spiritus,\nmentes tuorum visita,\nimple superna gratia,\nquae tu creasti pectora.\n\nQui diceris Paraclitus,\naltissimi donum Dei,\nfons vivus, ignis, caritas,\net spiritalis unctio.\n\nTu septiformis munere,\ndigitus paternae dexterae,\ntu rite promissum Patris,\nsermone ditans guttura.\n\nAccende lumen sensibus,\ninfunde amorem cordibus,\ninfirma nostri corporis\nvirtute firmans perpeti.\n\nHostem repellas longius,\npacemque dones protinus;\nductore sic te praevio\nvitemus omne noxium.\n\nPer te sciamus da Patrem,\nnoscamus atque Filium,\nteque utriusque Spiritum\ncredamus omni tempore.\n\nDeo Patri sit gloria,\net Filio, qui a mortuis\nsurrexit, ac Paraclito,\nin saeculorum saecula. Amen.',
);

const oracaoTeDeum = Oracao(
  id: 'te-deum',
  titulo: 'Te Deum — A vós, ó Deus, louvamos',
  tituloLatim: 'Te Deum laudamus',
  simbolo: 'coroa',
  portugues: 'A vós, ó Deus, louvamos; a vós, Senhor, confessamos.\nA vós, Pai eterno, toda a terra venera.\nA vós todos os anjos, a vós os céus e todas as potestades,\na vós os querubins e os serafins com voz incessante proclamam:\nSanto, Santo, Santo, Senhor Deus dos exércitos.\nOs céus e a terra estão cheios da majestade da vossa glória.\nA vós o glorioso coro dos apóstolos,\na vós o louvável número dos profetas,\na vós o exército dos mártires, vestido de branco, louva.\nA vós, por toda a terra, a santa Igreja confessa:\nPai de imensa majestade,\no vosso venerando, verdadeiro e único Filho,\ne também o Santo Espírito Paráclito.\nVós sois o Rei da glória, ó Cristo.\nVós sois o Filho eterno do Pai.\nVós, para libertar o homem, tomando a sua natureza,\nnão rejeitastes o seio da Virgem.\nVós, vencido o aguilhão da morte,\nabristes aos crentes o reino dos céus.\nVós estais sentado à direita de Deus, na glória do Pai.\nCremos que haveis de vir como Juiz.\nA vós, pois, suplicamos: socorrei os vossos servos,\nque remistes com o vosso precioso Sangue.\nFazei que sejamos contados com os vossos santos na glória eterna.\n℣. Salvai o vosso povo, Senhor, e abençoai a vossa herança.\n℟. E governai-os e elevai-os para sempre.\n℣. Dia após dia vos bendizemos.\n℟. E louvamos o vosso nome pelos séculos, e pelos séculos dos séculos.\n℣. Dignai-vos, Senhor, neste dia guardar-nos sem pecado.\n℟. Tende piedade de nós, Senhor, tende piedade de nós.\n℣. Seja a vossa misericórdia, Senhor, sobre nós,\ncomo em vós esperamos.\n℟. Em vós, Senhor, esperei: não serei confundido para sempre.',
  latim: 'Te Deum laudamus: te Dominum confitemur.\nTe aeternum Patrem omnis terra veneratur.\nTibi omnes Angeli; tibi caeli et universae Potestates;\ntibi Cherubim et Seraphim incessabili voce proclamant:\nSanctus, Sanctus, Sanctus, Dominus Deus Sabaoth.\nPleni sunt caeli et terra maiestatis gloriae tuae.\nTe gloriosus Apostolorum chorus,\nte Prophetarum laudabilis numerus,\nte Martyrum candidatus laudat exercitus.\nTe per orbem terrarum sancta confitetur Ecclesia,\nPatrem immensae maiestatis:\nvenerandum tuum verum et unicum Filium;\nSanctum quoque Paraclitum Spiritum.\nTu Rex gloriae, Christe.\nTu Patris sempiternus es Filius.\nTu ad liberandum suscepturus hominem,\nnon horruisti Virginis uterum.\nTu, devicto mortis aculeo,\naperuisti credentibus regna caelorum.\nTu ad dexteram Dei sedes, in gloria Patris.\nIudex crederis esse venturus.\nTe ergo quaesumus, tuis famulis subveni,\nquos pretioso sanguine redemisti.\nAeterna fac cum sanctis tuis in gloria numerari.\n℣. Salvum fac populum tuum, Domine, et benedic hereditati tuae.\n℟. Et rege eos, et extolle illos usque in aeternum.\n℣. Per singulos dies benedicimus te.\n℟. Et laudamus nomen tuum in saeculum, et in saeculum saeculi.\n℣. Dignare, Domine, die isto sine peccato nos custodire.\n℟. Miserere nostri, Domine, miserere nostri.\n℣. Fiat misericordia tua, Domine, super nos,\nquemadmodum speravimus in te.\n℟. In te, Domine, speravi: non confundar in aeternum.',
);

/// Ó meu Jesus como o Cainã reza depois de cada Glória, com o
/// Abençoai Santo Padre em seguida, numa só oração.
const textoOhMeuJesusTerco =
    'Ó meu Jesus, perdoai-nos e livrai-nos do fogo do inferno, '
    'levai as almas todas para o céu e socorrei principalmente '
    'aquelas que mais precisarem. Abençoai o Santo Padre o Papa, '
    'nosso bispo e todo o clero. Abençoai e santificai as nossas '
    'famílias e dai-nos a paz.';
const textoOhMeuJesusTercoLatim =
    'O mi Iesu, dimitte nobis debita nostra, libera nos ab igne '
    'inferni, perduc in caelum omnes animas, praesertim eas quae '
    'misericordia tua maxime indigent. Benedic Sanctum Patrem '
    'Papam, episcopum nostrum, totum clerum; benedic et sanctifica '
    'familias nostras et da nobis pacem.';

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
  oracaoImaculada,
  oracaoProvidencia,
  oracaoAngelus,
  oracaoReginaCaeli,
  oracaoOferecimentoDia,
  oracaoHoraMisericordia,
  oracaoExameNoite,
  oracaoSaoMiguelArcanjo,
  oracaoAVossaProtecao,
  oracaoMagnificat,
  oracaoBenedictus,
  oracaoNuncDimittis,
  oracaoAdoroTeDevote,
  oracaoTantumErgo,
  oracaoVeniCreatorSpiritus,
  oracaoTeDeum,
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
    required this.leituraReferencia,
    required this.leitura,
    required this.leituraLatim,
    required this.explicacao,
    required this.explicacaoLatim,
  });

  final String titulo;
  final String tituloLatim;
  final String referencia;
  final String fruto;
  final String frutoLatim;

  /// Leitura que abre o mistério: versículo(s) central(is) da
  /// passagem, no texto da Bíblia embutida (domínio público).
  final String leituraReferencia;
  final String leitura;

  /// O mesmo versículo na Vulgata (domínio público), para o latim.
  final String leituraLatim;

  /// Explicação curta para meditar antes das Ave Marias.
  final String explicacao;
  final String explicacaoLatim;

  String tituloEm(IdiomaOracao idioma) =>
      idioma == IdiomaOracao.latim ? tituloLatim : titulo;

  String frutoEm(IdiomaOracao idioma) =>
      idioma == IdiomaOracao.latim ? frutoLatim : fruto;

  String leituraEm(IdiomaOracao idioma) =>
      idioma == IdiomaOracao.latim ? leituraLatim : leitura;

  String explicacaoEm(IdiomaOracao idioma) =>
      idioma == IdiomaOracao.latim ? explicacaoLatim : explicacao;
}

const misteriosDoTerco = <ConjuntoMisterios, List<Misterio>>{
  ConjuntoMisterios.gozosos: [
    Misterio(
      titulo: 'A Anunciação do Anjo a Maria',
      tituloLatim: 'Annuntiatio',
      referencia: 'Lc 1,26-38',
      fruto: 'Humildade',
      frutoLatim: 'Humilitas',
      leituraReferencia: 'Lc 1,38',
      leitura: 'Maria disse: “Eis aqui a serva do Senhor; que se cumpra em mim segundo a sua palavra.” Então o anjo retirou-se dela.',
      leituraLatim: 'Ecce ancilla Domini; fiat mihi secundum verbum tuum.',
      explicacao: 'Maria escuta, acredita e diz sim; Deus se faz homem no seu ventre. Rezamos para acolher a vontade de Deus com humildade.',
      explicacaoLatim: 'Maria audit, credit et consentit; Deus in utero eius homo fit. Petimus ut voluntatem Dei humiliter accipiamus.',
    ),
    Misterio(
      titulo: 'A Visitação de Maria a Isabel',
      tituloLatim: 'Visitatio',
      referencia: 'Lc 1,39-56',
      fruto: 'Caridade',
      frutoLatim: 'Caritas',
      leituraReferencia: 'Lc 1,42-43',
      leitura: 'Ela exclamou em alta voz e disse: “Bendita é você entre as mulheres, e bendito é o fruto do seu ventre! Por que sou tão favorecida, para que a mãe do meu Senhor venha a mim?',
      leituraLatim:
          'Benedicta tu inter mulieres, et benedictus fructus ventris tui.',
      explicacao: 'Maria leva Jesus a Isabel e serve com alegria; João exulta no ventre. Quem recebe Cristo corre a partilhá-lo.',
      explicacaoLatim: 'Maria Iesum ad Elisabeth fert et cum gaudio ministrat. Qui Christum accipit, eum cum aliis communicat.',
    ),
    Misterio(
      titulo: 'O Nascimento de Jesus em Belém',
      tituloLatim: 'Nativitas Domini',
      referencia: 'Lc 2,1-20',
      fruto: 'Pobreza de espírito',
      frutoLatim: 'Paupertas spiritus',
      leituraReferencia: 'Lc 2,10-11',
      leitura: 'O anjo lhes disse: “Não tenham medo, pois eis que lhes trago uma boa notícia de grande alegria, que será para todo o povo. Pois hoje lhes nasceu, na cidade de Davi, um Salvador, que é Cristo o Senhor.',
      leituraLatim: 'Ecce enim evangelizo vobis gaudium magnum: natus est vobis hodie Salvator, qui est Christus Dominus.',
      explicacao: 'Jesus nasce pobre em Belém, anunciado primeiro aos pastores. Deus se faz pequeno para estar perto de nós.',
      explicacaoLatim: 'Iesus pauper in Bethlehem nascitur et pastoribus primum annuntiatur. Deus parvus fit ut nobis propinquus sit.',
    ),
    Misterio(
      titulo: 'A Apresentação de Jesus no Templo',
      tituloLatim: 'Praesentatio',
      referencia: 'Lc 2,22-38',
      fruto: 'Obediência',
      frutoLatim: 'Oboedientia',
      leituraReferencia: 'Lc 2,29-30',
      leitura: '“Agora despedes o teu servo, Soberano, segundo a tua palavra, em paz; pois os meus olhos já viram a tua salvação,',
      leituraLatim: 'Nunc dimittis servum tuum, Domine, secundum verbum tuum in pace: quia viderunt oculi mei salutare tuum.',
      explicacao: 'Maria e José oferecem Jesus no Templo; Simeão reconhece nele a salvação. Toda a vida é oferta a Deus.',
      explicacaoLatim: 'Maria et Ioseph Iesum in Templo offerunt; Simeon in eo salutem agnoscit. Tota vita Deo offerenda est.',
    ),
    Misterio(
      titulo: 'A Perda e o Encontro de Jesus no Templo',
      tituloLatim: 'Inventio in Templo',
      referencia: 'Lc 2,41-52',
      fruto: 'Buscar Jesus',
      frutoLatim: 'Quaerere Iesum',
      leituraReferencia: 'Lc 2,49',
      leitura: 'Ele lhes disse: “Por que vocês estavam me procurando? Não sabiam que eu devo estar na casa de meu Pai?”',
      leituraLatim:
          'Nesciebatis quia in his quae Patris mei sunt oportet me esse?',
      explicacao: 'Jesus é encontrado no Templo, ocupado nas coisas do Pai. Aprendemos a procurá-lo onde ele se deixa encontrar.',
      explicacaoLatim: 'Iesus in Templo invenitur, in his quae Patris sunt. Discimus eum quaerere ubi inveniri vult.',
    ),
  ],
  ConjuntoMisterios.luminosos: [
    Misterio(
      titulo: 'O Batismo de Jesus no Jordão',
      tituloLatim: 'Baptismus Domini',
      referencia: 'Mt 3,13-17',
      fruto: 'Filhos no Filho',
      frutoLatim: 'Filii in Filio',
      leituraReferencia: 'Mt 3,17',
      leitura: 'Eis que uma voz dos céus disse: “Este é o meu Filho amado, em quem muito me agrado.”',
      leituraLatim: 'Hic est Filius meus dilectus, in quo mihi complacui.',
      explicacao: 'O Pai revela Jesus como Filho amado e o Espírito desce sobre ele. No Batismo também somos filhos no Filho.',
      explicacaoLatim: 'Pater Iesum Filium dilectum revelat et Spiritus super eum descendit. In Baptismo et nos filii in Filio sumus.',
    ),
    Misterio(
      titulo: 'As Bodas de Caná',
      tituloLatim: 'Nuptiae in Cana',
      referencia: 'Jo 2,1-12',
      fruto: 'Confiança em Maria',
      frutoLatim: 'Fiducia in Mariam',
      leituraReferencia: 'Jo 2,5',
      leitura: 'Sua mãe disse aos servos: “Tudo o que ele lhes disser, façam.”',
      leituraLatim: 'Quodcumque dixerit vobis, facite.',
      explicacao: 'A pedido de Maria, Jesus transforma água em vinho e manifesta a sua glória. Fazemos tudo o que ele nos disser.',
      explicacaoLatim: 'Maria rogante, Iesus aquam in vinum convertit et gloriam suam manifestat. Faciamus quodcumque dixerit nobis.',
    ),
    Misterio(
      titulo: 'O Anúncio do Reino de Deus',
      tituloLatim: 'Proclamatio Regni',
      referencia: 'Mc 1,14-15',
      fruto: 'Conversão',
      frutoLatim: 'Conversio',
      leituraReferencia: 'Mc 1,14-15',
      leitura: 'Ora, depois que João foi preso, Jesus foi para a Galileia, pregando o evangelho do Reino de Deus, e dizendo: “O tempo está cumprido, e o Reino de Deus está próximo! Arrependam-se e creiam no evangelho.”',
      leituraLatim: 'Impletum est tempus, et appropinquavit regnum Dei; poenitemini, et credite Evangelio.',
      explicacao: 'Jesus anuncia o Reino e chama à conversão e à fé no Evangelho. O Reino começa quando o coração muda.',
      explicacaoLatim: 'Iesus Regnum annuntiat et ad conversionem fidemque Evangelii vocat. Regnum incipit cum cor mutatur.',
    ),
    Misterio(
      titulo: 'A Transfiguração de Jesus',
      tituloLatim: 'Transfiguratio',
      referencia: 'Lc 9,28-36',
      fruto: 'Desejo de santidade',
      frutoLatim: 'Desiderium sanctitatis',
      leituraReferencia: 'Lc 9,35',
      leitura: 'Uma voz saiu da nuvem, dizendo: “Este é o meu Filho amado. Ouçam-no!”',
      leituraLatim: 'Hic est Filius meus dilectus: ipsum audite.',
      explicacao: 'No monte, Jesus resplandece e o Pai manda escutá-lo. A glória entrevista sustenta o caminho da cruz.',
      explicacaoLatim: 'In monte Iesus resplendet et Pater iubet eum audire. Gloria praevisa viam crucis sustinet.',
    ),
    Misterio(
      titulo: 'A Instituição da Eucaristia',
      tituloLatim: 'Institutio Eucharistiae',
      referencia: 'Lc 22,14-20',
      fruto: 'Amor eucarístico',
      frutoLatim: 'Amor eucharisticus',
      leituraReferencia: 'Lc 22,19',
      leitura: 'Ele tomou o pão e, tendo dado graças, o partiu e lhes deu, dizendo: “Este é o meu corpo que é dado por vocês. Façam isto em memória de mim.”',
      leituraLatim: 'Hoc est corpus meum, quod pro vobis datur: hoc facite in meam commemorationem.',
      explicacao: 'Na Última Ceia, Jesus dá o seu Corpo e manda fazer isto em sua memória. É o coração da Missa.',
      explicacaoLatim: 'In Ultima Cena Iesus Corpus suum dat et hoc in suam commemorationem facere iubet. Cor Missae est.',
    ),
  ],
  ConjuntoMisterios.dolorosos: [
    Misterio(
      titulo: 'A Agonia de Jesus no Horto',
      tituloLatim: 'Agonia in Horto',
      referencia: 'Lc 22,39-46',
      fruto: 'Contrição',
      frutoLatim: 'Contritio',
      leituraReferencia: 'Lc 22,42',
      leitura: 'dizendo: “Pai, se for da tua vontade, afasta de mim este cálice. Contudo, não seja feita a minha vontade, mas a tua.”',
      leituraLatim: 'Pater, si vis, transfer calicem istum a me; verumtamen non mea voluntas, sed tua fiat.',
      explicacao: 'No Horto, Jesus aceita o cálice por amor, em agonia e oração. Com ele aprendemos a dizer: seja feita a tua vontade.',
      explicacaoLatim: 'In Horto Iesus calicem amore accipit, in agonia et oratione. Cum eo dicere discimus: fiat voluntas tua.',
    ),
    Misterio(
      titulo: 'A Flagelação de Jesus',
      tituloLatim: 'Flagellatio',
      referencia: 'Jo 19,1',
      fruto: 'Mortificação',
      frutoLatim: 'Mortificatio',
      leituraReferencia: 'Jo 19,1',
      leitura: 'Então Pilatos tomou a Jesus e o açoitou.',
      leituraLatim: 'Tunc ergo apprehendit Pilatus Iesum, et flagellavit.',
      explicacao: 'Jesus é açoitado inocente, carregando as nossas feridas. A sua dor nos ensina a mortificar o pecado.',
      explicacaoLatim: 'Iesus innocens flagellatur, vulnera nostra portans. Dolor eius nos docet peccatum mortificare.',
    ),
    Misterio(
      titulo: 'A Coroação de Espinhos',
      tituloLatim: 'Coronatio spinarum',
      referencia: 'Mt 27,27-31',
      fruto: 'Humildade',
      frutoLatim: 'Humilitas',
      leituraReferencia: 'Mt 27,29',
      leitura: 'Trançaram uma coroa de espinhos e a colocaram em sua cabeça, e uma cana em sua mão direita; e, ajoelhando-se diante dele, zombavam dele, dizendo: “Salve, Rei dos Judeus!”',
      leituraLatim: 'Plectentes coronam de spinis posuerunt super caput eius, et illudebant ei dicentes: Ave rex Iudaeorum.',
      explicacao: 'Zombado como rei com coroa de espinhos, Jesus reina pela humildade. O seu Reino não é de orgulho, mas de amor.',
      explicacaoLatim: 'Ut rex corona spinarum illusus, Iesus humilitate regnat. Regnum eius non superbiae, sed amoris est.',
    ),
    Misterio(
      titulo: 'Jesus carrega a cruz',
      tituloLatim: 'Baiulatio Crucis',
      referencia: 'Jo 19,16-17',
      fruto: 'Paciência',
      frutoLatim: 'Patientia',
      leituraReferencia: 'Jo 19,17',
      leitura: 'Ele saiu, carregando a sua cruz, para o lugar chamado “Lugar da Caveira”, que em hebraico é chamado “Gólgota”,',
      leituraLatim: 'Baiulans sibi crucem exivit in eum qui dicitur Calvariae locum, hebraice autem Golgotha.',
      explicacao: 'Jesus carrega a cruz até o Calvário por nós. Quem o segue aprende a carregar a própria cruz com paciência.',
      explicacaoLatim: 'Iesus crucem usque ad Calvariam pro nobis portat. Qui eum sequitur, crucem suam patienter portare discit.',
    ),
    Misterio(
      titulo: 'A Crucificação e Morte de Jesus',
      tituloLatim: 'Crucifixio',
      referencia: 'Lc 23,33-46',
      fruto: 'Amor até o fim',
      frutoLatim: 'Amor usque in finem',
      leituraReferencia: 'Lc 23,46',
      leitura: 'Jesus, clamando em alta voz, disse: “Pai, nas tuas mãos entrego o meu espírito!” Tendo dito isso, ele expirou.',
      leituraLatim: 'Pater, in manus tuas commendo spiritum meum.',
      explicacao: 'Na cruz, Jesus entrega o espírito ao Pai e morre por amor. Do seu lado aberto nasce a Igreja.',
      explicacaoLatim: 'In cruce Iesus spiritum Patri tradit et amore moritur. E latere eius aperto Ecclesia nascitur.',
    ),
  ],
  ConjuntoMisterios.gloriosos: [
    Misterio(
      titulo: 'A Ressurreição de Jesus',
      tituloLatim: 'Resurrectio',
      referencia: 'Lc 24,1-12',
      fruto: 'Fé viva',
      frutoLatim: 'Fides viva',
      leituraReferencia: 'Lc 24,6',
      leitura: 'Ele não está aqui, mas ressuscitou. Lembrem-se do que ele lhes disse quando ainda estava na Galileia,',
      leituraLatim: 'Non est hic, sed surrexit.',
      explicacao: 'O túmulo está vazio: Jesus ressuscitou e venceu a morte. A nossa fé não é vã; vivemos na esperança.',
      explicacaoLatim: 'Sepulcrum vacuum est: Iesus resurrexit et mortem vicit. Fides nostra non est vana; in spe vivimus.',
    ),
    Misterio(
      titulo: 'A Ascensão de Jesus ao céu',
      tituloLatim: 'Ascensio',
      referencia: 'At 1,6-11',
      fruto: 'Esperança do céu',
      frutoLatim: 'Spes caeli',
      leituraReferencia: 'At 1,9',
      leitura: 'Depois de dizer essas coisas, enquanto eles olhavam, ele foi elevado, e uma nuvem o ocultou dos seus olhos.',
      leituraLatim: 'Videntibus illis, elevatus est, et nubes suscepit eum ab oculis eorum.',
      explicacao: 'Jesus sobe ao céu e promete o Espírito; seremos suas testemunhas. O céu é a nossa pátria.',
      explicacaoLatim: 'Iesus in caelum ascendit et Spiritum promittit; testes eius erimus. Caelum patria nostra est.',
    ),
    Misterio(
      titulo: 'A Vinda do Espírito Santo',
      tituloLatim: 'Descensus Spiritus Sancti',
      referencia: 'At 2,1-13',
      fruto: 'Dons do Espírito',
      frutoLatim: 'Dona Spiritus',
      leituraReferencia: 'At 2,4',
      leitura: 'Todos ficaram cheios do Espírito Santo e começaram a falar em outras línguas, conforme o Espírito lhes concedia que falassem.',
      leituraLatim: 'Repleti sunt omnes Spiritu Sancto, et coeperunt loqui variis linguis.',
      explicacao: 'O Espírito Santo desce sobre Maria e os apóstolos e nasce a Igreja missionária. Pedimos os seus dons.',
      explicacaoLatim: 'Spiritus Sanctus super Mariam et apostolos descendit et Ecclesia missionaria nascitur. Dona eius petimus.',
    ),
    Misterio(
      titulo: 'A Assunção de Maria ao céu',
      tituloLatim: 'Assumptio Mariae',
      referencia: 'Ap 12,1',
      fruto: 'Boa morte',
      frutoLatim: 'Bona mors',
      leituraReferencia: 'Ap 12,1',
      leitura: 'Viu-se um grande sinal no céu: uma mulher vestida do sol, com a lua debaixo dos pés, e sobre a cabeça uma coroa de doze estrelas.',
      leituraLatim: 'Mulier amicta sole, et luna sub pedibus eius, et in capite eius corona stellarum duodecim.',
      explicacao: 'Maria é elevada ao céu em corpo e alma, primeira a colher o fruto da Ressurreição. Ela nos espera junto de Deus.',
      explicacaoLatim: 'Maria corpore et anima in caelum assumpta est, prima fructum Resurrectionis colligens. Apud Deum nos exspectat.',
    ),
    Misterio(
      titulo: 'A Coroação de Maria como Rainha',
      tituloLatim: 'Coronatio Mariae',
      referencia: 'Ap 12,1',
      fruto: 'Confiança em Maria',
      frutoLatim: 'Fiducia in Mariam',
      leituraReferencia: 'Ap 12,1',
      leitura: 'Viu-se um grande sinal no céu: uma mulher vestida do sol, com a lua debaixo dos pés, e sobre a cabeça uma coroa de doze estrelas.',
      leituraLatim: 'Mulier amicta sole, et luna sub pedibus eius, et in capite eius corona stellarum duodecim.',
      explicacao: 'Maria é coroada Rainha do céu e da terra, Mãe que intercede por nós. Confiamos-lhe a nossa vida.',
      explicacaoLatim: 'Maria Regina caeli et terrae coronatur, Mater pro nobis intercedens. Vitam nostram ei confidimus.',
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
  imaculada,
  intencoes,
  agradecimento,
  providencia,
  salveRainha,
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

PassoTerco _passoOhMeuJesus({int? dezena, Misterio? misterio}) => PassoTerco(
  tipo: TipoPassoTerco.ohMeuJesus,
  titulo: 'Ó meu Jesus',
  tituloLatim: 'O mi Iesu',
  // Texto inteiro, com o Abençoai Santo Padre: gravação própria
  // do terço, no mesmo narrador do perfil.
  texto: textoOhMeuJesusTerco,
  textoLatim: textoOhMeuJesusTercoLatim,
  oracaoId: 'oh-meu-jesus-terco',
  dezena: dezena,
  misterio: misterio,
);

PassoTerco _passoImaculada({int? dezena, Misterio? misterio}) => PassoTerco(
  tipo: TipoPassoTerco.imaculada,
  titulo: oracaoImaculada.titulo,
  tituloLatim: oracaoImaculada.tituloLatim,
  texto: oracaoImaculada.portugues,
  textoLatim: oracaoImaculada.latim,
  oracaoId: oracaoImaculada.id,
  dezena: dezena,
  misterio: misterio,
);

/// Terço completo, na ordem que o Cainã reza: oferecimento,
/// Credo, Pai Nosso, três Ave Marias e Glória no pendente, com
/// Ó meu Jesus (e o Abençoai Santo Padre) e a Imaculada depois
/// de cada Glória — na abertura e em cada dezena. Conferido na
/// versão mais recente do Rede Católica (só consulta, a pedido
/// dele): cada dezena é mistério, Pai Nosso, dez Ave Marias,
/// Glória, Ó meu Jesus e Imaculada; as intenções anotadas em
/// Orações aparecem depois do primeiro mistério, antes do Pai
/// Nosso da primeira dezena. No fim: Infinitas graças, Salve
/// Rainha, Providência Santíssima e o sinal da cruz. O
/// oferecimento fica no início, como ele pediu.
List<PassoTerco> passosDoTerco(
  ConjuntoMisterios conjunto, {
  List<String> intencoes = const [],
}) {
  final passos = <PassoTerco>[
    _passoOracao(oracaoSinalDaCruz, TipoPassoTerco.sinalDaCruz),
    const PassoTerco(
      tipo: TipoPassoTerco.oferecimento,
      titulo: 'Oferecimento',
      tituloLatim: 'Oblatio',
      oracaoId: 'oferecimento',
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
  // Invocações do Angelus antes de cada uma das três Ave Marias,
  // como na versão mais recente do Rede Católica (consulta).
  const invocacoes = [
    (
      'O anjo anunciou a Maria e ela concebeu do Espírito Santo.',
      'Angelus Domini nuntiavit Mariae, et concepit de Spiritu Sancto.',
    ),
    (
      'Eis aqui a escrava do Senhor. Faça-se em mim segundo a vossa palavra.',
      'Ecce ancilla Domini; fiat mihi secundum verbum tuum.',
    ),
    (
      'E o Verbo divino se fez carne e habitou entre nós.',
      'Et Verbum caro factum est, et habitavit in nobis.',
    ),
  ];
  for (var i = 0; i < 3; i++) {
    passos.add(
      PassoTerco(
        tipo: TipoPassoTerco.aveMaria,
        titulo: virtudes[i].$1,
        tituloLatim: virtudes[i].$2,
        texto: '${invocacoes[i].$1}\n\n${oracaoAveMaria.portugues}',
        textoLatim: '${invocacoes[i].$2}\n\n${oracaoAveMaria.latim}',
        oracaoId: 'angelus-${i + 1}',
        conta: i + 1,
      ),
    );
  }
  passos.add(_passoOracao(oracaoGloria, TipoPassoTerco.gloria));
  passos.add(_passoOhMeuJesus());
  passos.add(_passoImaculada());

  final misterios = misteriosDoTerco[conjunto]!;
  for (var d = 0; d < misterios.length; d++) {
    final misterio = misterios[d];
    final dezena = d + 1;
    passos.add(
      PassoTerco(
        tipo: TipoPassoTerco.misterio,
        titulo: '$dezenaº mistério',
        tituloLatim: 'Mysterium $dezena',
        // A voz lê o mistério como ele aparece na tela: título,
        // reflexão e fruto. A leitura não entra no terço — ela
        // abre completa no modal, pelo botão da tela do mistério.
        texto:
            '${misterio.titulo}. ${misterio.explicacao} '
            'Fruto do mistério: ${misterio.fruto}.',
        textoLatim:
            '${misterio.tituloLatim}. ${misterio.explicacaoLatim} '
            'Fructus mysterii: ${misterio.frutoLatim}.',
        dezena: dezena,
        misterio: misterio,
        oracaoId: 'misterio-${conjunto.id}-$dezena',
      ),
    );
    if (dezena == 1 && intencoes.isNotEmpty) {
      final lista = intencoes.map((i) => i.trim()).where((i) => i.isNotEmpty);
      if (lista.isNotEmpty) {
        passos.add(
          PassoTerco(
            tipo: TipoPassoTerco.intencoes,
            titulo: 'Intenções',
            tituloLatim: 'Intentiones',
            texto: lista.join('\n'),
            // Intenção é anotação dele: fica como ele escreveu,
            // também no latim.
            textoLatim: lista.join('\n'),
            dezena: 1,
            misterio: misterio,
            // Intenção é texto dele, dinâmico: o narrador anuncia
            // "Intenções" e o texto fica para ele rezar, sem trocar
            // para a voz do aparelho no meio do terço.
            oracaoId: 'intencoes',
          ),
        );
      }
    }
    // O Pai Nosso pertence ao mistério que acabou de ser
    // apresentado: depois dele (e das intenções, na primeira
    // dezena) e antes das dez Ave Marias.
    passos.add(
      _passoOracao(
        oracaoPaiNosso,
        TipoPassoTerco.paiNosso,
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
    passos.add(_passoOhMeuJesus(dezena: dezena, misterio: misterio));
    passos.add(_passoImaculada(dezena: dezena, misterio: misterio));
  }

  passos.addAll([
    const PassoTerco(
      tipo: TipoPassoTerco.agradecimento,
      titulo: 'Agradecimento',
      tituloLatim: 'Gratiarum actio',
      oracaoId: 'infinitas-gracas',
      texto:
          'Infinitas graças vos damos, Soberana Rainha, pelos '
          'benefícios que todos os dias recebemos de vossas mãos '
          'liberais. Dignai-vos, agora e para sempre, tomar-nos '
          'debaixo do vosso poderoso amparo e, para mais vos obrigar, '
          'vos saudamos com uma Salve-Rainha.',
      textoLatim:
          'Infinitas tibi gratias agimus, Regina clementissima, pro '
          'beneficiis quae quotidie e liberalibus manibus tuis '
          'accipimus. Dignare nos nunc et semper sub potenti '
          'praesidio tuo custodire; teque Salve Regina salutamus.',
    ),
    _passoOracao(oracaoSalveRainha, TipoPassoTerco.salveRainha),
    PassoTerco(
      tipo: TipoPassoTerco.providencia,
      titulo: oracaoProvidencia.titulo,
      tituloLatim: oracaoProvidencia.tituloLatim,
      texto: oracaoProvidencia.portugues,
      textoLatim: oracaoProvidencia.latim,
      oracaoId: oracaoProvidencia.id,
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
      TipoPassoTerco.intencoes => const ContaTerco(
        LugarContaTerco.medalha,
        grande: true,
      ),
      TipoPassoTerco.misterio || TipoPassoTerco.paiNosso =>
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

/// Passo para onde o toque numa conta leva. Contas grandes da
/// volta abrem o mistério seguinte (a de índice 10 é o 2º
/// mistério, etc.) e a medalha abre o 1º; contas pequenas vão
/// à Ave Maria correspondente. Assim dá para acompanhar só os
/// mistérios tocando direto na conta, sem avançar uma a uma.
int passoDaContaTerco(List<PassoTerco> passos, ContaTerco conta) {
  bool Function(PassoTerco) criterio;
  switch (conta.lugar) {
    case LugarContaTerco.cruz:
      criterio = (p) => p.tipo == TipoPassoTerco.sinalDaCruz;
    case LugarContaTerco.pendenteGrande:
      criterio = (p) => p.tipo == TipoPassoTerco.paiNosso && p.dezena == null;
    case LugarContaTerco.pendente:
      criterio = (p) =>
          p.tipo == TipoPassoTerco.aveMaria &&
          p.dezena == null &&
          p.conta == conta.indice + 1;
    case LugarContaTerco.medalha:
      criterio = (p) => p.tipo == TipoPassoTerco.misterio && p.dezena == 1;
    case LugarContaTerco.volta:
      if (conta.grande) {
        final dezena = conta.indice ~/ 11 + 2;
        criterio = (p) =>
            p.tipo == TipoPassoTerco.misterio && p.dezena == dezena;
      } else {
        final dezena = conta.indice ~/ 11 + 1;
        final numero = conta.indice % 11 + 1;
        criterio = (p) =>
            p.tipo == TipoPassoTerco.aveMaria &&
            p.dezena == dezena &&
            p.conta == numero;
      }
  }
  final indice = passos.indexWhere(criterio);
  return indice < 0 ? 0 : indice;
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
