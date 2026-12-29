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

const oracaoOSalutarisHostia = Oracao(
  id: 'o-salutaris-hostia',
  titulo: 'O salutaris Hostia',
  tituloLatim: 'O salutaris Hostia',
  simbolo: 'pao',
  portugues: 'Ó Hóstia salutar,\nque abris a porta do céu,\nas guerras inimigas nos apertam:\ndai-nos força, prestai-nos auxílio.\n\nAo Senhor uno e trino\nseja glória sempiterna;\nele nos conceda, na pátria,\na vida sem fim. Amém.',
  latim: 'O salutaris Hostia,\nquae caeli pandis ostium,\nbella premunt hostilia,\nda robur, fer auxilium.\n\nUni trinoque Domino\nsit sempiterna gloria,\nqui vitam sine termino\nnobis donet in patria. Amen.',
);

const oracaoAveVerumCorpus = Oracao(
  id: 'ave-verum-corpus',
  titulo: 'Ave verum corpus — Salve, verdadeiro Corpo',
  tituloLatim: 'Ave verum corpus',
  simbolo: 'coracao',
  portugues: 'Salve, verdadeiro Corpo, nascido\nde Maria Virgem,\nque verdadeiramente padeceu e foi imolado\nna cruz pelo homem,\nde cujo lado traspassado\ncorreram água e sangue:\nsede para nós penhor antecipado\nna prova da morte.\n\nÓ Jesus doce, ó Jesus piedoso,\nó Jesus, filho de Maria.\nTende piedade de mim. Amém.',
  latim: 'Ave verum corpus, natum\nde Maria Virgine,\nvere passum, immolatum\nin cruce pro homine,\ncuius latus perforatum\nfluxit aqua et sanguine:\nesto nobis praegustatum\nin mortis examine.\n\nO Iesu dulcis, O Iesu pie,\nO Iesu, fili Mariae.\nMiserere mei. Amen.',
);

const oracaoStabatMater = Oracao(
  id: 'stabat-mater',
  titulo: 'Stabat Mater — Estava a Mãe dolorosa',
  tituloLatim: 'Stabat Mater dolorosa',
  simbolo: 'cruz',
  portugues: 'Estava a Mãe dolorosa\njunto à cruz, em lágrimas,\nenquanto pendia o Filho.\n\nSua alma gemente,\ncontristada e dolente,\numa espada traspassou.\n\nÓ quão triste e aflita\nesteve aquela bendita\nMãe do Unigênito!\n\nEla se afligia e se doía,\na piedosa Mãe, ao ver\nas penas do Filho glorioso.\n\nQuem é o homem que não choraria,\nse visse a Mãe de Cristo\nem tamanho suplício?\n\nQuem poderia não se entristecer,\nao contemplar a Mãe de Cristo\ndolente com o Filho?\n\nPelos pecados do seu povo,\nviu Jesus em tormentos\ne submetido aos flagelos.\n\nViu seu doce Filho,\nmorrendo desamparado,\nquando entregou o espírito.\n\nEia, Mãe, fonte de amor,\nfazei-me sentir a força da dor,\npara que convosco eu chore.\n\nFazei que arda o meu coração\nno amor a Cristo Deus,\npara que eu lhe agrade.\n\nSanta Mãe, fazei isto:\nimprimi as chagas do Crucificado\nfortemente no meu coração.\n\nDo vosso Filho ferido,\nque tanto se dignou padecer por mim,\nreparti comigo as penas.\n\nFazei-me chorar piedosamente convosco,\ndoer-me com o Crucificado,\nenquanto eu viver.\n\nJunto à cruz estar convosco\ne associar-me a vós\nno pranto, é o que desejo.\n\nVirgem das virgens, ilustre,\nnão sejais agora amarga para mim:\nfazei-me prantear convosco.\n\nFazei que eu traga a morte de Cristo,\nfazei-me participante da paixão\ne recordar as chagas.\n\nFazei-me ferir pelas chagas,\nembriagar-me com a cruz\ne com o sangue do Filho.\n\nPara que eu não arda, abrasado nas chamas,\npor vós, Virgem, eu seja defendido\nno dia do juízo.\n\nCristo, quando for hora de partir daqui,\nconcedei-me, pela Mãe, chegar\nà palma da vitória.\n\nQuando o corpo morrer,\nfazei que à alma seja dada\na glória do paraíso. Amém.',
  latim: 'Stabat Mater dolorosa\niuxta crucem lacrimosa,\ndum pendebat Filius.\n\nCuius animam gementem,\ncontristatam et dolentem,\npertransivit gladius.\n\nO quam tristis et afflicta\nfuit illa benedicta\nMater Unigeniti!\n\nQuae maerebat et dolebat,\npia Mater, dum videbat\nnati poenas incliti.\n\nQuis est homo qui non fleret,\nMatrem Christi si videret\nin tanto supplicio?\n\nQuis non posset contristari,\nChristi Matrem contemplari\ndolentem cum Filio?\n\nPro peccatis suae gentis\nvidit Iesum in tormentis\net flagellis subditum.\n\nVidit suum dulcem natum\nmoriendo desolatum,\ndum emisit spiritum.\n\nEia, Mater, fons amoris,\nme sentire vim doloris\nfac, ut tecum lugeam.\n\nFac ut ardeat cor meum\nin amando Christum Deum,\nut sibi complaceam.\n\nSancta Mater, istud agas,\ncrucifixi fige plagas\ncordi meo valide.\n\nTui nati vulnerati,\ntam dignati pro me pati,\npoenas mecum divide.\n\nFac me tecum pie flere,\ncrucifixo condolere,\ndonec ego vixero.\n\nIuxta crucem tecum stare,\net me tibi sociare\nin planctu desidero.\n\nVirgo virginum praeclara,\nmihi iam non sis amara,\nfac me tecum plangere.\n\nFac ut portem Christi mortem,\npassionis fac consortem,\net plagas recolere.\n\nFac me plagis vulnerari,\nfac me cruce inebriari,\net cruore Filii.\n\nFlammis ne urar succensus,\nper te, Virgo, sim defensus\nin die iudicii.\n\nChriste, cum sit hinc exire,\nda per Matrem me venire\nad palmam victoriae.\n\nQuando corpus morietur,\nfac ut animae donetur\nparadisi gloria. Amen.',
);

// Integração: acrescentar oracaoOSalutarisHostia, oracaoAveVerumCorpus e
// oracaoStabatMater à lista oracoesConhecidas em lib/oracoes.dart.
// Gravar as três nas duas vozes profundas do perfil, em português e em
// latim, um narrador só (a música para enquanto ele lê), como as demais.
// Fontes dos textos latinos conferidas em 2026-12-26:
// O salutaris Hostia (duas últimas estrofes do Verbum supernum prodiens
// de Santo Tomás de Aquino, c. 1264, domínio público; texto tradicional):
// https://www.crshj.org/liturgy-1-eucharistic-exp-1
// Ave verum corpus (hino eucarístico medieval, séc. XIII/XIV, autor
// incerto, domínio público; forma do Liber Usualis, com a invocação
// final O Iesu dulcis):
// https://en.wikipedia.org/wiki/Ave_verum_corpus
// Stabat Mater (sequência do séc. XIII atribuída a Jacopone da Todi,
// domínio público; forma litúrgica atual com 20 estrofes de três versos,
// conferida no texto do Breviário Romano de 1853 e no Missale Romanum —
// divergências de grafia/leitura entre fontes: contristatam (missal) x
// contristantem (breviário de 1853); Matrem Christi x matrem Christi;
// Fac me tecum pie flere x Fac me vere tecum flere em algumas edições;
// adotadas as leituras do missal):
// https://en.wikipedia.org/wiki/Stabat_Mater
// http://www.unavoce-ve.it/mr-septdol=lat.htm
// O português foi traduzido por mim a partir do latim, em forma
// tradicional, sem copiar tradução editorial moderna protegida.

const oracaoPangeLingua = Oracao(
  id: 'pange-lingua',
  titulo: 'Pange lingua — Cantai, ó língua',
  tituloLatim: 'Pange lingua gloriosi',
  simbolo: 'pao',
  portugues: 'Cantai, ó língua, o mistério\ndo Corpo glorioso\ne do Sangue precioso,\nque, para resgate do mundo,\no fruto de um ventre generoso,\no Rei das nações, derramou.\n\nA nós dado, para nós nascido\nda Virgem intacta,\ne, tendo vivido no mundo,\nespalhada a semente da palavra,\nencerrou o tempo de sua morada\nem ordem admirável.\n\nNa noite da última Ceia,\nreclinado com os irmãos,\nobservada plenamente a lei\nnos alimentos legais,\nà turba dos Doze\nele mesmo se dá com as próprias mãos.\n\nO Verbo feito carne, com a palavra\nfaz do pão verdadeiro a sua carne;\ne o vinho se torna Sangue de Cristo;\ne, se o sentido falha,\npara firmar o coração sincero,\nsó a fé basta.\n\nAdoremos, prostrados, tão grande Sacramento,\ne a antiga figura ceda lugar ao novo rito;\na fé supra o que falta aos sentidos.\n\nAo Pai que gera e ao Filho gerado\nsejam louvor e júbilo,\nsalvação, honra, poder e também bênção;\ne ao que de ambos procede\nseja igual louvor. Amém.',
  latim: 'Pange, lingua, gloriosi\nCorporis mysterium,\nSanguinisque pretiosi,\nquem in mundi pretium\nfructus ventris generosi\nRex effudit gentium.\n\nNobis datus, nobis natus\nex intacta Virgine,\net in mundo conversatus,\nsparso verbi semine,\nsui moras incolatus\nmiro clausit ordine.\n\nIn supremae nocte coenae\nrecumbens cum fratribus,\nobservata lege plene\ncibis in legalibus,\ncibum turbae duodenae\nse dat suis manibus.\n\nVerbum caro, panem verum\nverbo carnem efficit:\nfitque sanguis Christi merum,\net si sensus deficit,\nad firmandum cor sincerum\nsola fides sufficit.\n\nTantum ergo Sacramentum\nveneremur cernui:\net antiquum documentum\nnovo cedat ritui:\npraestet fides supplementum\nsensuum defectui.\n\nGenitori, Genitoque\nlaus et iubilatio,\nsalus, honor, virtus quoque\nsit et benedictio:\nprocedenti ab utroque\ncompar sit laudatio. Amen.',
);

const oracaoVeniSancteSpiritus = Oracao(
  id: 'veni-sancte-spiritus',
  titulo:
      'Veni Sancte Spiritus — Vinde, Espírito Santo (sequência de Pentecostes)',
  tituloLatim: 'Veni Sancte Spiritus',
  simbolo: 'chama',
  portugues: 'Vinde, Espírito Santo,\ne enviai do céu\no raio da vossa luz.\n\nVinde, pai dos pobres,\nvinde, doador dos dons,\nvinde, luz dos corações.\n\nConsolador excelso,\ndoce hóspede da alma,\ndoce refrigério.\n\nNo trabalho, descanso;\nno ardor, temperança;\nno pranto, consolo.\n\nÓ luz beatíssima,\nenchei o íntimo do coração\ndos vossos fiéis.\n\nSem o vosso poder divino,\nnada há no homem,\nnada há de inocente.\n\nLavai o que está manchado,\nregai o que está árido,\ncurai o que está ferido.\n\nDobrai o que é rígido,\naquecei o que está frio,\nconduzi o que se desviou.\n\nDai aos vossos fiéis,\nque em vós confiam,\no dom sagrado dos sete dons.\n\nDai o prêmio da virtude,\ndai um fim de salvação,\ndai a alegria perene. Amém. Aleluia.',
  latim: 'Veni, Sancte Spiritus,\net emitte caelitus\nlucis tuae radium.\n\nVeni, pater pauperum,\nveni, dator munerum,\nveni, lumen cordium.\n\nConsolator optime,\ndulcis hospes animae,\ndulce refrigerium.\n\nIn labore requies,\nin aestu temperies,\nin fletu solatium.\n\nO lux beatissima,\nreple cordis intima\ntuorum fidelium.\n\nSine tuo numine\nnihil est in homine,\nnihil est innoxium.\n\nLava quod est sordidum,\nriga quod est aridum,\nsana quod est saucium.\n\nFlecte quod est rigidum,\nfove quod est frigidum,\nrege quod est devium.\n\nDa tuis fidelibus,\nin te confidentibus,\nsacrum septenarium.\n\nDa virtutis meritum,\nda salutis exitum,\nda perenne gaudium. Amen. Alleluia.',
);

const oracaoAlmaRedemptorisMater = Oracao(
  id: 'alma-redemptoris-mater',
  titulo: 'Alma Redemptoris Mater — Ó Mãe do Redentor',
  tituloLatim: 'Alma Redemptoris Mater',
  simbolo: 'estrela',
  portugues: 'Ó Mãe amorosa do Redentor, que permaneceis\na porta aberta do céu e estrela do mar,\nsocorrei o povo que cai e procura levantar-se;\nvós que gerastes, com admiração da natureza,\no vosso santo Criador,\nVirgem antes e depois, recebendo da boca de Gabriel\naquele Ave, tende piedade dos pecadores.\n\n[Do Advento até a véspera do Natal]\n℣. O anjo do Senhor anunciou a Maria.\n℟. E ela concebeu do Espírito Santo.\n\nOremos. Infundi, Senhor, em nossos corações a vossa graça, para que, conhecendo pela anunciação do anjo a encarnação de Cristo, vosso Filho, cheguemos, pela sua paixão e cruz, à glória da ressurreição. Por Cristo, nosso Senhor. Amém.\n\n[Do Natal até a Apresentação do Senhor]\n℣. Depois do parto, ó Virgem, permanecestes intacta.\n℟. Mãe de Deus, intercedei por nós.\n\nOremos. Ó Deus, que pela virgindade fecunda da bem-aventurada Maria destes ao gênero humano os prêmios da salvação eterna, concedei-nos, vos pedimos, sentir a intercessão daquela por quem merecemos receber o Autor da vida, nosso Senhor Jesus Cristo, vosso Filho. Amém.',
  latim: 'Alma Redemptoris Mater, quae pervia caeli\nporta manes, et stella maris, succurre cadenti,\nsurgere qui curat populo: tu quae genuisti,\nnatura mirante, tuum sanctum Genitorem,\nVirgo prius ac posterius, Gabrielis ab ore\nsumens illud Ave, peccatorum miserere.\n\n[A prima Dominica Adventus usque ad Vigiliam Nativitatis]\n℣. Angelus Domini nuntiavit Mariae.\n℟. Et concepit de Spiritu Sancto.\n\nOremus. Gratiam tuam, quaesumus, Domine, mentibus nostris infunde; ut qui, angelo nuntiante, Christi Filii tui incarnationem cognovimus, per passionem eius et crucem ad resurrectionis gloriam perducamur. Per eundem Christum Dominum nostrum. Amen.\n\n[A primis Vesperis Nativitatis usque ad Praesentationem Domini]\n℣. Post partum, Virgo, inviolata permansisti.\n℟. Dei Genitrix, intercede pro nobis.\n\nOremus. Deus, qui salutis aeternae beatae Mariae virginitate fecunda humano generi praemia praestitisti: tribue, quaesumus, ut ipsam pro nobis intercedere sentiamus, per quam meruimus auctorem vitae suscipere, Dominum nostrum Iesum Christum, Filium tuum. Amen.',
);

// Integração: acrescentar oracaoPangeLingua, oracaoVeniSancteSpiritus e
// oracaoAlmaRedemptorisMater à lista oracoesConhecidas em
// lib/oracoes.dart. Atenção: oracaoVeniSancteSpiritus é a SEQUÊNCIA de
// Pentecostes (10 estrofes), distinta da antífona vinde-espirito-santo
// já no app (Veni, Sancte Spiritus, reple tuorum corda...) e do
// Veni Creator; o Pange lingua entra inteiro (6 estrofes), embora as
// duas últimas já existam separadas como tantum-ergo — a tradução
// dessas duas estrofes foi mantida idêntica à do tantum-ergo do app,
// para não haver duas versões da mesma estrofe. Símbolos usados, todos
// já existentes em lib/oracoes.dart: 'pao' (Pange lingua), 'chama'
// (Veni Sancte Spiritus) e 'estrela' (Alma Redemptoris Mater, estrela
// do mar). Gravar as três nas duas vozes profundas do perfil, em
// português e em latim, um narrador só (a música para enquanto ele
// lê), como as demais.
// Fontes dos textos latinos conferidas em 2026-12-27:
// Pange lingua gloriosi (hino de Santo Tomás de Aquino para Corpus
// Christi, c. 1264, domínio público; 6 estrofes conferidas):
// https://en.wikipedia.org/wiki/Pange_Lingua_Gloriosi_Corporis_Mysterium
// https://pt.wikipedia.org/wiki/Pange_lingua_gloriosi_corporis_mysterium
// Divergências de leitura: grafia com acentos de tonicidade nas fontes
// (gloriósi, mystérium) não reproduzida, como nas demais orações do
// app; iubilatio (forma já usada no tantum-ergo do app) x jubilátio
// nas fontes; supremae/coenae e turbae com ditongo aberto, sem
// ligadura æ; Amen final presente nas duas fontes.
// Veni Sancte Spiritus (sequência de Pentecostes, séc. XII/XIII,
// atribuída a Estêvão Langton ou ao Papa Inocêncio III, domínio
// público; 10 estrofes conferidas):
// https://en.wikipedia.org/wiki/Veni_Sancte_Spiritus
// https://pt.wikipedia.org/wiki/Veni_sancte_spiritus
// Divergências de leitura: ligaduras cælitus/æstu/animæ na fonte em
// inglês, abertas para caelitus/aestu/animae; Amen. Alleluia. final
// presente na fonte em português e ausente no quadro da fonte em
// inglês — incluído, por ser a forma cantada da sequência.
// Alma Redemptoris Mater (antífona mariana do Advento e do Natal,
// atribuída a Hermann de Reichenau, séc. XI, domínio público; com os
// dois conjuntos tradicionais de versículo e oração: do Advento até a
// véspera do Natal, Angelus Domini + Gratiam tuam; do Natal até a
// Apresentação, Post partum + Deus, qui salutis aeternae):
// https://en.wikipedia.org/wiki/Alma_Redemptoris_Mater
// https://www.ewtn.com/catholicism/teachings/alma-redemptoris-mater-o-loving-mother-of-our-redeemer-12735
// Divergências de leitura: succurre (forma correta, fonte em inglês)
// x sucurre (grafia da EWTN, erro de digitação); virginitate fecunda
// x fecudna (idem, EWTN); fronteira dos dois conjuntos expressa como
// até 23/12 e desde 24/12 na EWTN e como véspera/primeiras vésperas
// do Natal na outra fonte — adotada a segunda forma; Genitorem com
// vírgula na EWTN e sem na outra — adotada sem vírgula, ligando ao
// verso seguinte.
// O português foi traduzido por mim a partir do latim, em forma
// tradicional, sem copiar tradução editorial moderna protegida.

const oracaoAveReginaCaelorum = Oracao(
  id: 'ave-regina-caelorum',
  titulo: 'Ave Regina Caelorum — Ave, Rainha dos céus',
  tituloLatim: 'Ave Regina caelorum',
  simbolo: 'coroa',
  portugues: 'Ave, Rainha dos céus,\nave, Senhora dos anjos:\nsalve, raiz, salve, porta,\nda qual nasceu para o mundo a luz:\n\nAlegrai-vos, Virgem gloriosa,\nformosa acima de todas,\nadeus, ó muito formosa,\ne rogai a Cristo por nós.\n\n℣. Dignai-vos que eu vos louve, Virgem sagrada.\n℟. Dai-me força contra os vossos inimigos.\n\nOremos. Concedei, Deus misericordioso, proteção à nossa fraqueza, para que, celebrando a memória da santa Mãe de Deus, pelo auxílio da sua intercessão nos levantemos das nossas iniquidades. Pelo mesmo Cristo, nosso Senhor. Amém.',
  latim: 'Ave, Regina caelorum,\nAve, Domina Angelorum:\nSalve, radix, salve, porta,\nEx qua mundo lux est orta:\n\nGaude, Virgo gloriosa,\nSuper omnes speciosa,\nVale, o valde decora,\nEt pro nobis Christum exora.\n\n℣. Dignare me laudare te, Virgo sacrata.\n℟. Da mihi virtutem contra hostes tuos.\n\nOremus. Concede, misericors Deus, fragilitati nostrae praesidium: ut, qui sanctae Dei Genetricis memoriam agimus, intercessionis eius auxilio a nostris iniquitatibus resurgamus. Per eundem Christum Dominum nostrum. Amen.',
);

const oracaoOSacrumConvivium = Oracao(
  id: 'o-sacrum-convivium',
  titulo: 'O sacrum convivium — Ó sagrado banquete',
  tituloLatim: 'O sacrum convivium',
  simbolo: 'calice',
  portugues: 'Ó sagrado banquete,\nno qual Cristo é recebido,\nrenova-se a memória da sua Paixão,\na alma se enche de graça\ne nos é dado o penhor da glória futura. Aleluia.\n\n℣. Destes-lhes o pão do céu.\n℟. Que contém em si toda a doçura.\n\nOremos. Ó Deus, que sob um Sacramento admirável nos deixastes a memória da vossa Paixão, concedei-nos, vos pedimos, venerar de tal modo os sagrados mistérios do vosso Corpo e do vosso Sangue, que sintamos sempre em nós o fruto da vossa redenção. Vós que viveis e reinais pelos séculos dos séculos. Amém.\n\n[No tempo pascal]\nOremos. Infundi em nós, Senhor, o espírito da vossa caridade, para que, saciados pelos sacramentos pascais, sejamos concordes pela vossa piedade. Por nosso Senhor Jesus Cristo, vosso Filho, que convosco vive e reina na unidade do Espírito Santo, Deus, por todos os séculos dos séculos. Amém.',
  latim: 'O sacrum convivium,\nin quo Christus sumitur:\nrecolitur memoria passionis eius:\nmens impletur gratia:\net futurae gloriae nobis pignus datur. Alleluia.\n\n℣. Panem de caelo praestitisti eis.\n℟. Omnem delectamentum in se habentem.\n\nOremus. Deus, qui nobis sub Sacramento mirabili Passionis tuae memoriam reliquisti; tribue, quaesumus, ita nos Corporis et Sanguinis tui sacra mysteria venerari, ut redemptionis tuae fructum in nobis iugiter sentiamus: Qui vivis et regnas in saecula saeculorum. Amen.\n\n[Tempore paschali]\nOremus. Spiritum nobis, Domine, tuae caritatis infunde, ut, quos Sacramentis paschalibus satiasti, tua facias pietate concordes. Per Dominum nostrum Iesum Christum Filium tuum, qui tecum vivit et regnat in unitate eiusdem Spiritus Sancti Deus per omnia saecula saeculorum. Amen.',
);

const oracaoAveMarisStella = Oracao(
  id: 'ave-maris-stella',
  titulo: 'Ave maris stella — Ave, estrela do mar',
  tituloLatim: 'Ave maris stella',
  simbolo: 'estrela',
  portugues: 'Ave, estrela do mar,\nMãe amorosa de Deus,\ne sempre Virgem,\nfeliz porta do céu.\n\nRecebendo aquele Ave\nda boca de Gabriel,\nfirmai-nos na paz,\nmudando o nome de Eva.\n\nSoltai as cadeias dos culpados,\ntrazei luz aos cegos,\nafastai os nossos males,\npedi todos os bens.\n\nMostrai que sois mãe:\nreceba por vós a súplica\naquele que, nascido por nós,\naceitou ser vosso.\n\nVirgem singular,\nmansa entre todas,\nlivres das culpas,\nfazei-nos mansos e castos.\n\nDai-nos uma vida pura,\npreparai um caminho seguro,\npara que, vendo Jesus,\nnos alegremos sempre juntos.\n\nSeja louvor a Deus Pai,\nglória a Cristo altíssimo,\nao Espírito Santo,\naos Três uma só honra. Amém.',
  latim: 'Ave, maris stella,\nDei Mater alma,\natque semper Virgo,\nfelix caeli porta.\n\nSumens illud Ave\nGabrielis ore,\nfunda nos in pace,\nmutans Evae nomen.\n\nSolve vincla reis,\nprofer lumen caecis,\nmala nostra pelle,\nbona cuncta posce.\n\nMonstra te esse matrem,\nsumat per te precem\nqui pro nobis natus\ntulit esse tuus.\n\nVirgo singularis,\ninter omnes mitis,\nnos culpis solutos\nmites fac et castos.\n\nVitam praesta puram,\niter para tutum,\nut videntes Iesum\nsemper collaetemur.\n\nSit laus Deo Patri,\nsummo Christo decus,\nSpiritui Sancto,\ntribus honor unus. Amen.',
);

// Integração: acrescentar oracaoAveReginaCaelorum,
// oracaoOSacrumConvivium e oracaoAveMarisStella à lista
// oracoesConhecidas em lib/oracoes.dart. Atenção: o Sub tuum
// praesidium sugerido para hoje JÁ ESTÁ no app como
// a-vossa-protecao (tituloLatim 'Sub tuum praesidium'), por isso não
// foi repetido; no lugar dele entrou o Ave maris stella. Com isso
// fecha-se também o conjunto das antífonas marianas sazonais
// (Alma Redemptoris Mater e Ave Regina Caelorum junto da Salve
// Rainha e do Regina caeli já no app). Símbolos usados, todos já
// existentes em lib/oracoes.dart: 'coroa' (Ave Regina Caelorum,
// como Salve Rainha e Regina caeli), 'calice' (O sacrum convivium)
// e 'estrela' (Ave maris stella, estrela do mar). Contagem:
// 28 orações no app + 6 dos pacotes de 26-27/12 aguardando
// integração (O Salutaris Hostia, Ave verum corpus, Stabat Mater,
// Pange lingua, Veni Sancte Spiritus e Alma Redemptoris Mater)
// = 34; com as 3 de hoje, 37 ao integrar tudo. Gravar as três nas
// duas vozes profundas do perfil, em português e em latim, um
// narrador só (a música para enquanto ele lê), como as demais.
// Fontes dos textos latinos conferidas em 2026-12-28:
// Ave Regina caelorum (antífona mariana da Apresentação do Senhor
// até a Quarta-feira Santa, autor desconhecido, manuscritos desde o
// séc. XII, domínio público; antífona de 2 estrofes com o versículo
// e a oração tradicionais do Breviário Romano — nas Completas
// atuais reza-se a antífona sozinha):
// https://en.wikipedia.org/wiki/Ave_Regina_caelorum
// https://www.cpdl.org/wiki/index.php?title=Ave_Regina_caelorum&direction=next&oldid=122658
// Divergências de leitura: caelorum (ligadura æ aberta) x coelorum
// nas fontes de grafia antiga; Per eundem Christum Dominum nostrum
// (CPDL e demais fontes do Breviário) x Per Christum Dominum
// nostrum (quadro da fonte em inglês) — adotada a primeira;
// Genetricis com e nas duas fontes (Genitricis é variante de outros
// livros); variantes antigas radix sancta e Christum semper exora
// registradas na CPDL, não adotadas. Vale traduzido ao pé da letra
// por "adeus" (despedida), não por "salve".
// O sacrum convivium (antífona do Magnificat das II Vésperas de
// Corpus Christi, do ofício atribuído a Santo Tomás de Aquino,
// séc. XIII, domínio público; com versículo, oração e a oração
// própria do tempo pascal):
// https://en.wikipedia.org/wiki/O_sacrum_convivium
// https://www.ewtn.com/catholicism/teachings/o-sacrum-convivium-o-sacred-banquet-831
// Divergências de leitura: Alleluia final presente na pontuação do
// Liber Usualis (fonte em inglês) e entre parênteses na CPDL,
// ausente na EWTN — incluído; eius x ejus nas fontes de grafia
// antiga; mens traduzido por "a alma" (ao pé da letra, a mente).
// Ave maris stella (hino mariano anônimo, conhecido desde o séc. IX,
// domínio público; 7 estrofes, texto da Liturgia das Horas):
// https://en.wikipedia.org/wiki/Ave_maris_stella
// https://locusmariologicus.org/en/ave-maris-stella-en/
// Divergências de leitura: precem, no singular (Liturgia das Horas
// / Liber hymnarius) x preces, no plural (Breviário Romano antigo e
// livros de devoção) — adotado precem, traduzido "a súplica";
// Evae x Hevae; Iesum x Jesum; vincla x vincula (forma plena em
// edições antigas); ligaduras caeli/caecis/collaetemur abertas,
// sem æ, como nas demais orações do app.
// O português foi traduzido por mim a partir do latim, em forma
// tradicional, sem copiar tradução editorial moderna protegida.

const oracaoLaudaSion = Oracao(
  id: 'lauda-sion',
  titulo: 'Lauda Sion Salvatorem — Louva, Sião, o Salvador',
  tituloLatim: 'Lauda Sion Salvatorem',
  simbolo: 'pao',
  portugues: 'Louva, Sião, o Salvador,\nlouva o guia e pastor\ncom hinos e cânticos.\n\nQuanto puderes, tanto ousa:\npois ele é maior que todo louvor,\nnem és suficiente para louvá-lo.\n\nTema especial do louvor,\no Pão vivo e vivificante,\nhoje é proposto.\n\nQue na mesa da sagrada Ceia\nao grupo dos doze irmãos\nfoi dado, não se duvida.\n\nSeja pleno o louvor, seja sonoro,\nseja jubiloso, seja decoroso\no júbilo da mente.\n\nPois se celebra o dia solene\nem que se recorda a primeira\ninstituição desta mesa.\n\nNesta mesa do novo Rei,\na nova Páscoa da nova lei\npõe fim à antiga Páscoa.\n\nA novidade afasta a velhice,\na verdade afasta a sombra,\na luz elimina a noite.\n\nO que Cristo fez na Ceia,\nmandou expressamente fazer\nem memória dele.\n\nInstruídos pelos sagrados preceitos,\nconsagramos o pão e o vinho\nem hóstia de salvação.\n\nÉ dado aos cristãos como dogma\nque o pão se converte em carne\ne o vinho em sangue.\n\nO que não compreendes, o que não vês,\na fé firme o confirma,\nalém da ordem das coisas.\n\nSob espécies diversas,\napenas sinais, e não as coisas,\nescondem-se realidades sublimes.\n\nA carne é comida, o sangue é bebida:\npermanece, porém, Cristo inteiro\nsob cada uma das espécies.\n\nPor quem o recebe não é cortado,\nnão é quebrado, não é dividido:\né recebido inteiro.\n\nRecebe-o um, recebem-no mil:\nquanto estes, tanto aquele,\ne, recebido, não se consome.\n\nRecebem-no os bons, recebem-no os maus,\nmas com sorte desigual,\nde vida ou de morte.\n\nÉ morte para os maus, vida para os bons:\nvê de igual recepção\nquão diverso é o desfecho.\n\nPartido enfim o Sacramento,\nnão vaciles, mas lembra-te:\ntanto há sob o fragmento\nquanto se encerra no todo.\n\nNenhuma divisão se faz da realidade:\nsó do sinal se faz a fração,\npela qual nem o estado nem a estatura\ndo significado diminui.\n\nEis o Pão dos anjos,\nfeito alimento dos peregrinos,\nverdadeiro pão dos filhos,\nque não se deve lançar aos cães.\n\nNas figuras é prefigurado,\nquando Isaac é imolado,\no cordeiro pascal é destinado,\no maná é dado aos pais.\n\nBom Pastor, Pão verdadeiro,\nJesus, tem piedade de nós:\napascenta-nos, guarda-nos,\nfaze-nos ver os bens\nna terra dos viventes.\n\nTu, que tudo sabes e podes,\nque aqui nos apascentas, mortais,\nfaze-nos aí teus convivas,\ncoerdeiros e companheiros\ndos santos cidadãos. Amém. Aleluia.',
  latim: 'Lauda Sion Salvatorem,\nlauda ducem et pastorem\nin hymnis et canticis.\n\nQuantum potes, tantum aude:\nquia maior omni laude,\nnec laudare sufficis.\n\nLaudis thema specialis,\nPanis vivus et vitalis,\nhodie proponitur.\n\nQuem in sacrae mensa coenae\nturbae fratrum duodenae\ndatum non ambigitur.\n\nSit laus plena, sit sonora,\nsit iucunda, sit decora\nmentis iubilatio.\n\nDies enim solemnis agitur,\nin qua mensae prima recolitur\nhuius institutio.\n\nIn hac mensa novi Regis,\nNovum Pascha novae legis\nPhase vetus terminat.\n\nVetustatem novitas,\numbram fugat veritas,\nnoctem lux eliminat.\n\nQuod in coena Christus gessit,\nfaciendum hoc expressit\nin sui memoriam.\n\nDocti sacris institutis,\npanem, vinum in salutis\nconsecramus hostiam.\n\nDogma datur Christianis,\nquod in carnem transit panis\net vinum in sanguinem.\n\nQuod non capis, quod non vides,\nanimosa firmat fides\npraeter rerum ordinem.\n\nSub diversis speciebus,\nsignis tantum, et non rebus,\nlatent res eximiae.\n\nCaro cibus, sanguis potus:\nmanet tamen Christus totus\nsub utraque specie.\n\nA sumente non concisus,\nnon confractus, non divisus,\ninteger accipitur.\n\nSumit unus, sumunt mille:\nquantum isti, tantum ille,\nnec sumptus consumitur.\n\nSumunt boni, sumunt mali,\nsorte tamen inaequali,\nvitae vel interitus.\n\nMors est malis, vita bonis:\nvide paris sumptionis\nquam sit dispar exitus.\n\nFracto demum Sacramento,\nne vacilles, sed memento:\ntantum esse sub fragmento,\nquantum toto tegitur.\n\nNulla rei fit scissura:\nsigni tantum fit fractura,\nqua nec status nec statura\nsignati minuitur.\n\nEcce panis Angelorum,\nfactus cibus viatorum,\nvere panis filiorum,\nnon mittendus canibus.\n\nIn figuris praesignatur,\ncum Isaac immolatur,\nAgnus Paschae deputatur,\ndatur manna patribus.\n\nBone pastor, panis vere,\nIesu, nostri miserere:\ntu nos pasce, nos tuere,\ntu nos bona fac videre\nin terra viventium.\n\nTu, qui cuncta scis et vales,\nqui nos pascis hic mortales,\ntuos ibi commensales,\ncohaeredes et sodales\nfac sanctorum civium. Amen. Alleluia.',
);

const oracaoVictimaePaschaliLaudes = Oracao(
  id: 'victimae-paschali-laudes',
  titulo: 'Victimae paschali laudes — À Vítima pascal os louvores',
  tituloLatim: 'Victimae paschali laudes',
  simbolo: 'sol',
  portugues: 'À Vítima pascal\nofereçam os cristãos os louvores.\n\nO Cordeiro redimiu as ovelhas:\nCristo inocente reconciliou\nos pecadores com o Pai.\n\nMorte e vida travaram\nduelo admirável:\no chefe da vida, morto,\nreina vivo.\n\nDiz-nos, Maria,\nque viste no caminho?\n\nO sepulcro de Cristo vivente\ne a glória vi do Ressuscitado:\n\nos anjos testemunhas,\no sudário e as vestes.\n\nRessuscitou Cristo, minha esperança:\nprecederá os seus na Galileia.\n\n[Deve-se crer mais só em Maria veraz\ndo que na turba falaz dos judeus.]\n\nSabemos que Cristo ressuscitou\nverdadeiramente dos mortos:\ntu, Rei vencedor, tem piedade de nós.\nAmém. Aleluia.',
  latim: 'Victimae paschali laudes\nimmolent Christiani.\n\nAgnus redemit oves:\nChristus innocens Patri\nreconciliavit peccatores.\n\nMors et vita duello\nconflixere mirando:\ndux vitae mortuus,\nregnat vivus.\n\nDic nobis, Maria,\nquid vidisti in via?\n\nSepulcrum Christi viventis,\net gloriam vidi resurgentis:\n\nAngelicos testes,\nsudarium et vestes.\n\nSurrexit Christus spes mea:\npraecedet suos in Galilaeam.\n\n[Credendum est magis soli\nMariae veraci\nquam Iudaeorum turbae fallaci.]\n\nScimus Christum surrexisse\na mortuis vere:\ntu nobis, victor Rex, miserere.\nAmen. Alleluia.',
);

const oracaoCruxFidelis = Oracao(
  id: 'crux-fidelis',
  titulo: 'Crux fidelis — Cruz fiel (Pange lingua gloriosi)',
  tituloLatim: 'Pange lingua gloriosi proelium certaminis',
  simbolo: 'cruz',
  portugues: 'Canta, língua, o combate\nda gloriosa luta\ne sobre o troféu da Cruz\ndiz o triunfo nobre,\ncomo o Redentor do mundo,\nimolado, venceu.\n\nDo engano do primeiro pai\ncondoendo-se o Criador,\nquando, pela mordida do fruto nocivo,\ncaiu na morte,\nele mesmo então assinalou um lenho\npara reparar os danos do lenho.\n\nEsta obra da nossa salvação\na ordem exigira:\nque a arte enganasse a arte\ndo multiforme destruidor\ne trouxesse o remédio de onde\no inimigo ferira.\n\nQuando veio, pois, a plenitude\ndo tempo sagrado,\nfoi enviado da morada do Pai\no Filho, criador do mundo,\ne do ventre virginal\nsaiu feito carne.\n\nChora o menino posto\nnas estreitas manjedouras:\nos membros envoltos em panos\na Virgem Mãe ata,\ne os pés, as mãos e as pernas\ncinge com faixa apertada.\n\nCumpridos já seis lustros,\ncompletando o tempo do corpo,\npor sua vontade, nascido para isto,\nentregue à Paixão,\no Cordeiro é levantado na Cruz,\npara ser imolado no madeiro.\n\nAqui vinagre, fel, cana,\ncuspes, cravos, lança:\no corpo manso é perfurado;\nsangue e água brotam,\ncom que terra, mar, astros e mundo\nsão lavados nesse rio.\n\n[Refrão — Crux fidelis]\nCruz fiel, entre todas\núnica árvore nobre:\nnenhuma floresta produz tal,\nem flor, folha e fruto.\nDoce lenho, com doce cravo,\nsustentas doce peso.\n\nDobra os ramos, árvore alta,\nafrouxa as entranhas tensas,\ne abrande-se aquela rigidez\nque a natureza deu,\npara estenderes os membros do Rei supremo\ncom tronco manso.\n\nSó tu foste digna\nde trazer o preço do mundo\ne, como piloto, preparar porto\npara o mundo náufrago,\na ti que ungiu o sangue sagrado\nderramado do corpo do Cordeiro.\n\nIgual ao Pai e ao Filho,\nao ínclito Paráclito,\nglória sempiterna seja\nà bem-aventurada Trindade,\ncuja graça amorosa nos redimiu\ne nos guarda. Amém.',
  latim: 'Pange, lingua, gloriosi\nproelium certaminis,\net super Crucis trophaeo\ndic triumphum nobilem,\nqualiter Redemptor orbis\nimmolatus vicerit.\n\nDe parentis protoplasti\nfraude Factor condolens,\nquando pomi noxialis\nmorte morsu corruit,\nipse lignum tunc notavit,\ndamna ligni ut solveret.\n\nHoc opus nostrae salutis\nordo depoposcerat:\nmultiformis perditoris\narte ut artem falleret\net medelam ferret inde,\nhostis unde laeserat.\n\nQuando venit ergo sacri\nplenitudo temporis,\nmissus est ab arce Patris\nnatus, orbis Conditor,\natque ventre virginali\ncarne factus prodiit.\n\nVagit infans inter arta\nconditus praesaepia:\nmembra pannis involuta\nVirgo Mater alligat,\net pedes manusque crura\nstricta cingit fascia.\n\nLustra sex qui iam peracta\ntempus implens corporis,\nse volente, natus ad hoc,\npassioni deditus,\nAgnus in crucis levatur\nimmolandus stipite.\n\nHic acetum, fel, arundo,\nsputa, clavi, lancea:\nmite corpus perforatur;\nsanguis, unda profluit,\nterra, pontus, astra, mundus\nquo lavantur flumine.\n\n[Refrão — Crux fidelis]\nCrux fidelis, inter omnes\narbor una nobilis:\nnulla talem silva profert\nflore, fronde, germine.\nDulce lignum, dulci clavo,\ndulce pondus sustinens.\n\nFlecte ramos, arbor alta,\ntensa laxa viscera,\net rigor lentescat ille\nquem dedit nativitas,\nut superni membra Regis\nmiti tendas stipite.\n\nSola digna tu fuisti\nferre pretium saeculi\natque portum praeparare\nnauta mundo naufrago,\nquem sacer cruor perunxit\nfusus Agni corpore.\n\nAequa Patri Filioque,\ninclito Paraclito,\nsempiterna sit beatae\nTrinitati gloria,\ncuius alma nos redemit\natque servat gratia. Amen.',
);

// Integração: acrescentar oracaoLaudaSion,
// oracaoVictimaePaschaliLaudes e oracaoCruxFidelis à lista
// oracoesConhecidas em lib/oracoes.dart. Conferido em
// 2026-12-29: nenhuma das três está no app (28 ids em
// lib/oracoes.dart) nem nos pacotes de 26-28/12 (o-salutaris-hostia,
// ave-verum-corpus, stabat-mater, pange-lingua,
// veni-sancte-spiritus, alma-redemptoris-mater,
// ave-regina-caelorum, o-sacrum-convivium, ave-maris-stella).
// ATENÇÃO — dois Pange lingua distintos: o 'pange-lingua' do pacote
// de 26-27/12 é o Pange lingua gloriosi corporis mysterium, de
// Santo Tomás de Aquino (Corpus Christi); o de hoje,
// 'crux-fidelis', é o Pange lingua gloriosi proelium certaminis,
// de Venâncio Fortunato (séc. VI, Paixão/Sexta-feira Santa), do
// qual o Crux fidelis é a 8ª estrofe, usada como refrão na
// adoração da Cruz. Não são o mesmo hino nem se substituem.
// Símbolos usados, todos já existentes em lib/oracoes.dart:
// 'pao' (Lauda Sion, como Adoro te devote), 'sol' (Victimae
// paschali laudes, manhã da Ressurreição) e 'cruz' (Crux fidelis).
// Contagem: 28 orações no app + 9 dos pacotes de 26-28/12
// aguardando integração = 37; com as 3 de hoje, 40 ao integrar
// tudo. Gravar as três nas duas vozes profundas do perfil, em
// português e em latim, um narrador só (a música para enquanto
// ele lê): 12 gravações novas; total aguardando 36 + 12 = 48.
// Fontes dos textos latinos conferidas em 2026-12-29:
// Lauda Sion Salvatorem (sequência de Corpus Christi, Santo Tomás
// de Aquino, c. 1264, a pedido de Urbano IV, domínio público;
// 24 estrofes na forma tradicional: 18 tercetos, depois 2
// estrofes de 4 versos no Fracto demum Sacramento, 2 de 4 no
// Ecce panis Angelorum e 2 de 5 no Bone pastor — a CPDL numera
// 12 grupos, juntando os tercetos em pares):
// https://en.wikipedia.org/wiki/Lauda_Sion_Salvatorem
// https://www.cpdl.org/wiki/index.php?title=Lauda_Sion_Salvatorem&oldid=930299
// Divergências de leitura: Amen. Alleluia. final na fonte em
// inglês, só Amen na EWTN, ausente na CPDL — incluídos os dois;
// maior x major, iucunda/iubilatio com i x jucunda/jubilatio,
// huius x hujus, Iesu x Jesu nas grafias antigas; ligaduras
// sacrae/coenae/prae- abertas, sem æ, como nas demais orações do
// app. Ecce panis Angelorum (estrofes 21-24) costuma cantar-se
// sozinho, mas aqui vai o hino inteiro, sem truncar.
// Victimae paschali laudes (sequência pascal atribuída a Wipo de
// Borgonha, séc. XI, domínio público; 9 versos na forma completa
// 1, 2a, 2b, 3a, 3b, 4a, 4b, 5a, 5b, com o diálogo Dic nobis,
// Maria):
// https://en.wikipedia.org/wiki/Victimae_paschali_laudes
// https://www.cpdl.org/wiki/index.php/Victimae_paschali_laudes
// Divergências de leitura: o verso 5a Credendum est magis soli
// Mariae veraci / quam Iudaeorum turbae fallaci foi omitido desde
// o Missal de 1570, após Trento (CPDL e fonte em inglês, que o
// traz entre colchetes) — incluído entre colchetes, traduzido,
// para o texto ficar completo sem fingir que é o texto litúrgico
// atual, que tem 8 versos; na gravação e no uso litúrgico pode
// ser saltado. praecedet suos (CPDL) x praecedet vos em algumas
// fontes antigas — adotado suos, "os seus"; Iudaeorum x
// Judaeorum; ligaduras Victimae/paschali abertas, sem æ.
// Crux fidelis / Pange lingua gloriosi proelium certaminis
// (Venâncio Fortunato, séc. VI, para a procissão da relíquia da
// Cruz a Santa Radegunda em 570, domínio público; 10 estrofes do
// autor + a doxologia final acrescentada depois, 11 ao todo,
// cada uma de 3 versos longos partidos aqui em 6 meios-versos;
// a 8ª estrofe, Crux fidelis, é o refrão que na Sexta-feira
// Santa se alterna com os versos na adoração da Cruz, e o hino
// também se divide na Liturgia das Horas em Pange lingua
// gloriosi, Lustra sex e Crux fidelis):
// https://en.wikipedia.org/wiki/Pange_lingua_gloriosi_proelium_certaminis
// https://www.preces-latinae.org/thesaurus/Hymni/PangeF.html
// Divergências de leitura: adotada em geral a forma antiga (séc.
// VI) da fonte em inglês, conferida com a Preces Latinae
// (Liturgia Horarum); a revisão de Urbano VIII (1632) para o
// Breviário Romano trocou proelium por lauream, morte morsu
// corruit por in necem morsu ruit, perditoris por proditoris,
// carne factus por carne amictus, Lustra sex qui iam peracta por
// peregit, se volente, natus ad hoc por sponte libera Redemptor,
// Hic acetum por Felle potus ecce languet etc. (lista na Preces
// Latinae) — nenhuma dessas foi adotada. Entre as fontes antigas:
// perditoris (destruidor) x proditoris (traidor); arte ut artem
// (fonte em inglês) x ars ut artem (Preces) — adotado arte;
// arta/praesaepia x arcta/praesepia; alligat x adligat; pedes
// manusque crura x manus pedesque et crura; stricta cingit fascia
// (Preces) x stricta pingit fascia (fonte em inglês) — adotado
// cingit, "cinge"; Hic acetum x En acetum; flore, fronde, germine
// x fronde, flore, germine; dulce clavo x dulci clavo — adotado
// dulci; mite tendas stipite x miti tendas stipite — adotado
// miti; ferre pretium saeculi x ferre saeculi pretium. A doxologia
// Aequa Patri Filioque não é de Fortunato, foi acrescentada depois
// (Preces Latinae), e a forma do Breviário antigo começa
// Sempiterna sit beatae Trinitati gloria.
// O português foi traduzido por mim a partir do latim, em forma
// tradicional, sem copiar tradução editorial moderna protegida.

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
  oracaoOSalutarisHostia,
  oracaoAveVerumCorpus,
  oracaoStabatMater,
  oracaoPangeLingua,
  oracaoVeniSancteSpiritus,
  oracaoAlmaRedemptorisMater,
  oracaoAveReginaCaelorum,
  oracaoOSacrumConvivium,
  oracaoAveMarisStella,
  oracaoLaudaSion,
  oracaoVictimaePaschaliLaudes,
  oracaoCruxFidelis,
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
