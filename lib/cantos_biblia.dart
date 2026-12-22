/// Ligação canto ↔ passagem bíblica: muitos cantos do Ressuscitou
/// nascem de uma passagem, e a citação vem na própria ficha. Aqui só
/// entram citações conhecidas e conferíveis — o título do canto é o
/// começo do salmo/passagem ou a passagem é a que o canto canta
/// (Magnificat, Benedictus, Shemá Israel...). Nada inventado: canto
/// sem citação segura fica sem ligação nesta leva e entra quando a
/// ficha dele confirmar a referência.
///
/// Além da lista fixa abaixo, a citação impressa em cada ficha
/// reconstruída (ponte do Muse ou IA) vira ligação sozinha no
/// aparelho: `citacao_ficha.dart` interpreta/valida a referência
/// da Digital e `ficha_canto.dart` registra em
/// [passagensDasFichas], que as consultas somam à lista fixa
/// (pedido do Cainã, 2026-12-22).
///
/// A numeração segue a Bíblia embutida no app (Bíblia Portuguesa
/// Mundial, numeração hebraica nos Salmos: Sl 23, Sl 130...).
library;

/// Uma passagem bíblica ligada a um canto do catálogo.
class PassagemCanto {
  const PassagemCanto({
    required this.canto,
    required this.referencia,
    required this.livro,
    required this.capitulo,
    required this.inicio,
    required this.fim,
  });

  /// Nome exato do canto no catálogo (`catalogoCantosCaminho`).
  final String canto;

  /// Citação como se mostra: "Sl 23", "Lc 1,46-55", "Is 53".
  final String referencia;

  /// Código do livro na Bíblia do app (PSA, LUK, ISA...).
  final String livro;
  final int capitulo;

  /// Faixa de versículos da passagem (inclusive).
  final int inicio;
  final int fim;

  bool contem(String livroCodigo, int capituloVersiculo, int versiculo) =>
      livro == livroCodigo &&
      capitulo == capituloVersiculo &&
      versiculo >= inicio &&
      versiculo <= fim;
}

/// Passagens ligadas aos cantos, primeira leva (2.12.0): só citações
/// conferíveis pelo título/passagem conhecida do canto. Um canto pode
/// ter mais de uma passagem (Ave Maria: Lc 1,28 e Lc 1,42).
const passagensDosCantos = <PassagemCanto>[
  PassagemCanto(
    canto: 'A ninguém demos ocasião de tropeço',
    referencia: '2Cor 6,3-10',
    livro: '2CO',
    capitulo: 6,
    inicio: 3,
    fim: 10,
  ),
  PassagemCanto(
    canto: 'A ti levanto meus olhos',
    referencia: 'Sl 123',
    livro: 'PSA',
    capitulo: 123,
    inicio: 1,
    fim: 4,
  ),
  PassagemCanto(
    canto: 'A Ti, Senhor levanto minha alma',
    referencia: 'Sl 25',
    livro: 'PSA',
    capitulo: 25,
    inicio: 1,
    fim: 22,
  ),
  PassagemCanto(
    canto: 'A Ti, Senhor, se deve o louvor em Sião',
    referencia: 'Sl 65',
    livro: 'PSA',
    capitulo: 65,
    inicio: 1,
    fim: 13,
  ),
  PassagemCanto(
    canto: 'A voz do meu amado',
    referencia: 'Ct 2,8-17',
    livro: 'SNG',
    capitulo: 2,
    inicio: 8,
    fim: 17,
  ),
  PassagemCanto(
    canto: 'Aclamai o Senhor',
    referencia: 'Sl 100',
    livro: 'PSA',
    capitulo: 100,
    inicio: 1,
    fim: 5,
  ),
  PassagemCanto(
    canto: 'Akedá',
    referencia: 'Gn 22,1-19',
    livro: 'GEN',
    capitulo: 22,
    inicio: 1,
    fim: 19,
  ),
  PassagemCanto(
    canto: 'Alçai ó portas',
    referencia: 'Sl 24,7-10',
    livro: 'PSA',
    capitulo: 24,
    inicio: 7,
    fim: 10,
  ),
  PassagemCanto(
    canto: 'Amo o Senhor',
    referencia: 'Sl 116',
    livro: 'PSA',
    capitulo: 116,
    inicio: 1,
    fim: 19,
  ),
  PassagemCanto(
    canto: 'As armas da luz',
    referencia: 'Rm 13,11-14',
    livro: 'ROM',
    capitulo: 13,
    inicio: 11,
    fim: 14,
  ),
  PassagemCanto(
    canto: 'Assim fala o amém',
    referencia: 'Ap 3,14-22',
    livro: 'REV',
    capitulo: 3,
    inicio: 14,
    fim: 22,
  ),
  PassagemCanto(
    canto: 'Ave Maria I',
    referencia: 'Lc 1,28',
    livro: 'LUK',
    capitulo: 1,
    inicio: 28,
    fim: 28,
  ),
  PassagemCanto(
    canto: 'Ave Maria I',
    referencia: 'Lc 1,42',
    livro: 'LUK',
    capitulo: 1,
    inicio: 42,
    fim: 42,
  ),
  PassagemCanto(
    canto: 'Ave Maria II (1984)',
    referencia: 'Lc 1,28',
    livro: 'LUK',
    capitulo: 1,
    inicio: 28,
    fim: 28,
  ),
  PassagemCanto(
    canto: 'Ave Maria II (1984)',
    referencia: 'Lc 1,42',
    livro: 'LUK',
    capitulo: 1,
    inicio: 42,
    fim: 42,
  ),
  PassagemCanto(
    canto: 'Bendirei o Senhor em todo tempo',
    referencia: 'Sl 34',
    livro: 'PSA',
    capitulo: 34,
    inicio: 1,
    fim: 22,
  ),
  PassagemCanto(
    canto: 'Bendita és tu, Maria',
    referencia: 'Lc 1,39-45',
    livro: 'LUK',
    capitulo: 1,
    inicio: 39,
    fim: 45,
  ),
  PassagemCanto(
    canto: 'Bendize, minha alma, a Iahweh',
    referencia: 'Sl 103',
    livro: 'PSA',
    capitulo: 103,
    inicio: 1,
    fim: 22,
  ),
  PassagemCanto(
    canto: 'Benedictus',
    referencia: 'Lc 1,68-79',
    livro: 'LUK',
    capitulo: 1,
    inicio: 68,
    fim: 79,
  ),
  PassagemCanto(
    canto: 'Canta a Iahweh, Jerusalém',
    referencia: 'Sl 147,12-20',
    livro: 'PSA',
    capitulo: 147,
    inicio: 12,
    fim: 20,
  ),
  PassagemCanto(
    canto: 'Cântico de Ana',
    referencia: '1Sm 2,1-10',
    livro: '1SA',
    capitulo: 2,
    inicio: 1,
    fim: 10,
  ),
  PassagemCanto(
    canto: 'Cântico dos três jovens',
    referencia: 'Dn 3,52-90',
    livro: 'DAG',
    capitulo: 3,
    inicio: 52,
    fim: 90,
  ),
  PassagemCanto(
    canto: 'Canto de Moisés',
    referencia: 'Ex 15,1-21',
    livro: 'EXO',
    capitulo: 15,
    inicio: 1,
    fim: 21,
  ),
  PassagemCanto(
    canto: 'Caritas Christi urget nos',
    referencia: '2Cor 5,14-15',
    livro: '2CO',
    capitulo: 5,
    inicio: 14,
    fim: 15,
  ),
  PassagemCanto(
    canto: 'Como a corça',
    referencia: 'Sl 42',
    livro: 'PSA',
    capitulo: 42,
    inicio: 1,
    fim: 11,
  ),
  PassagemCanto(
    canto: 'Como condenados a morte',
    referencia: '1Cor 4,9-13',
    livro: '1CO',
    capitulo: 4,
    inicio: 9,
    fim: 13,
  ),
  PassagemCanto(
    canto: 'Como é maravilhoso',
    referencia: 'Sl 133',
    livro: 'PSA',
    capitulo: 133,
    inicio: 1,
    fim: 3,
  ),
  PassagemCanto(
    canto: 'Como são amáveis tuas moradas',
    referencia: 'Sl 84',
    livro: 'PSA',
    capitulo: 84,
    inicio: 1,
    fim: 12,
  ),
  PassagemCanto(
    canto: 'Confessei a ti o meu pecado',
    referencia: 'Sl 32',
    livro: 'PSA',
    capitulo: 32,
    inicio: 1,
    fim: 11,
  ),
  PassagemCanto(
    canto: 'Consolai o meu povo',
    referencia: 'Is 40,1-11',
    livro: 'ISA',
    capitulo: 40,
    inicio: 1,
    fim: 11,
  ),
  PassagemCanto(
    canto: 'De profundis',
    referencia: 'Sl 130',
    livro: 'PSA',
    capitulo: 130,
    inicio: 1,
    fim: 8,
  ),
  PassagemCanto(
    canto: 'Diante dos anjos',
    referencia: 'Sl 138',
    livro: 'PSA',
    capitulo: 138,
    inicio: 1,
    fim: 8,
  ),
  PassagemCanto(
    canto: 'Diz o Senhor ao meu Senhor',
    referencia: 'Sl 110',
    livro: 'PSA',
    capitulo: 110,
    inicio: 1,
    fim: 7,
  ),
  PassagemCanto(
    canto: 'Dizei aos de coração cansado',
    referencia: 'Is 35,1-10',
    livro: 'ISA',
    capitulo: 35,
    inicio: 1,
    fim: 10,
  ),
  PassagemCanto(
    canto: 'Eis o meu servo',
    referencia: 'Is 42,1-4',
    livro: 'ISA',
    capitulo: 42,
    inicio: 1,
    fim: 4,
  ),
  PassagemCanto(
    canto: 'Eli, Eli, lamá sabactani',
    referencia: 'Sl 22',
    livro: 'PSA',
    capitulo: 22,
    inicio: 1,
    fim: 31,
  ),
  PassagemCanto(
    canto: 'Eli, Eli, lamá sabactani',
    referencia: 'Mt 27,46',
    livro: 'MAT',
    capitulo: 27,
    inicio: 46,
    fim: 46,
  ),
  PassagemCanto(
    canto: 'Em Tua luz, Senhor, vemos a luz',
    referencia: 'Sl 36',
    livro: 'PSA',
    capitulo: 36,
    inicio: 1,
    fim: 12,
  ),
  PassagemCanto(
    canto: 'Escutai ilhas de longe',
    referencia: 'Is 49,1-6',
    livro: 'ISA',
    capitulo: 49,
    inicio: 1,
    fim: 6,
  ),
  PassagemCanto(
    canto: 'Esconde-me no oculto de tua tenda',
    referencia: 'Sl 27',
    livro: 'PSA',
    capitulo: 27,
    inicio: 1,
    fim: 14,
  ),
  PassagemCanto(
    canto: 'Esperei, esperei no Senhor',
    referencia: 'Sl 40',
    livro: 'PSA',
    capitulo: 40,
    inicio: 1,
    fim: 17,
  ),
  PassagemCanto(
    canto: 'Este é o dia que fez o Senhor',
    referencia: 'Sl 118',
    livro: 'PSA',
    capitulo: 118,
    inicio: 1,
    fim: 29,
  ),
  PassagemCanto(
    canto: 'Este é o meu mandamento',
    referencia: 'Jo 15,9-17',
    livro: 'JHN',
    capitulo: 15,
    inicio: 9,
    fim: 17,
  ),
  PassagemCanto(
    canto: 'Eu Te amo, Senhor',
    referencia: 'Sl 18',
    livro: 'PSA',
    capitulo: 18,
    inicio: 1,
    fim: 50,
  ),
  PassagemCanto(
    canto: 'Eu venho reunir',
    referencia: 'Is 66,18-21',
    livro: 'ISA',
    capitulo: 66,
    inicio: 18,
    fim: 21,
  ),
  PassagemCanto(
    canto: 'Exultai, justos, no Senhor',
    referencia: 'Sl 33',
    livro: 'PSA',
    capitulo: 33,
    inicio: 1,
    fim: 22,
  ),
  PassagemCanto(
    canto: 'Foge, ó meu amado',
    referencia: 'Ct 8,13-14',
    livro: 'SNG',
    capitulo: 8,
    inicio: 13,
    fim: 14,
  ),
  PassagemCanto(
    canto: 'Hino à caridade',
    referencia: '1Cor 13',
    livro: '1CO',
    capitulo: 13,
    inicio: 1,
    fim: 13,
  ),
  PassagemCanto(
    canto: 'Hino a Kenosis',
    referencia: 'Fl 2,6-11',
    livro: 'PHP',
    capitulo: 2,
    inicio: 6,
    fim: 11,
  ),
  PassagemCanto(
    canto: 'Iahweh, Tu és meu Deus',
    referencia: 'Is 25,1-9',
    livro: 'ISA',
    capitulo: 25,
    inicio: 1,
    fim: 9,
  ),
  PassagemCanto(
    canto: 'Impropérios',
    referencia: 'Mq 6,3-5',
    livro: 'MIC',
    capitulo: 6,
    inicio: 3,
    fim: 5,
  ),
  PassagemCanto(
    canto: 'Jesus percorria todas as cidades',
    referencia: 'Mt 9,35-38',
    livro: 'MAT',
    capitulo: 9,
    inicio: 35,
    fim: 38,
  ),
  PassagemCanto(
    canto: 'Levanto os meus olhos para os montes',
    referencia: 'Sl 121',
    livro: 'PSA',
    capitulo: 121,
    inicio: 1,
    fim: 8,
  ),
  PassagemCanto(
    canto: 'Louvai o Senhor nos céus',
    referencia: 'Sl 148',
    livro: 'PSA',
    capitulo: 148,
    inicio: 1,
    fim: 14,
  ),
  PassagemCanto(
    canto: 'Magnificat',
    referencia: 'Lc 1,46-55',
    livro: 'LUK',
    capitulo: 1,
    inicio: 46,
    fim: 55,
  ),
  PassagemCanto(
    canto: 'Mostrar-me-ás o caminho da vida',
    referencia: 'Sl 16',
    livro: 'PSA',
    capitulo: 16,
    inicio: 1,
    fim: 11,
  ),
  PassagemCanto(
    canto: 'Muito me perseguiram',
    referencia: 'Sl 129',
    livro: 'PSA',
    capitulo: 129,
    inicio: 1,
    fim: 8,
  ),
  PassagemCanto(
    canto: 'Não há nele aparência',
    referencia: 'Is 53',
    livro: 'ISA',
    capitulo: 53,
    inicio: 1,
    fim: 12,
  ),
  PassagemCanto(
    canto: 'Noli me tangere',
    referencia: 'Jo 20,11-18',
    livro: 'JHN',
    capitulo: 20,
    inicio: 11,
    fim: 18,
  ),
  PassagemCanto(
    canto: 'Ó céus, chovei do alto',
    referencia: 'Is 45,8',
    livro: 'ISA',
    capitulo: 45,
    inicio: 8,
    fim: 8,
  ),
  PassagemCanto(
    canto: 'Ó Deus, pelo Teu nome, salva-me',
    referencia: 'Sl 54',
    livro: 'PSA',
    capitulo: 54,
    inicio: 1,
    fim: 7,
  ),
  PassagemCanto(
    canto: 'Ó Deus, Tu és meu Deus',
    referencia: 'Sl 63',
    livro: 'PSA',
    capitulo: 63,
    inicio: 1,
    fim: 11,
  ),
  PassagemCanto(
    canto: 'O Espírito do Senhor está sobre mim',
    referencia: 'Is 61,1-3',
    livro: 'ISA',
    capitulo: 61,
    inicio: 1,
    fim: 3,
  ),
  PassagemCanto(
    canto: 'O Espírito do Senhor está sobre mim',
    referencia: 'Lc 4,16-21',
    livro: 'LUK',
    capitulo: 4,
    inicio: 16,
    fim: 21,
  ),
  PassagemCanto(
    canto: 'O Messias, leão para vencer',
    referencia: 'Ap 5,5-10',
    livro: 'REV',
    capitulo: 5,
    inicio: 5,
    fim: 10,
  ),
  PassagemCanto(
    canto: 'Ó morte, onde está a tua vitória?',
    referencia: '1Cor 15,54-58',
    livro: '1CO',
    capitulo: 15,
    inicio: 54,
    fim: 58,
  ),
  PassagemCanto(
    canto: 'O povo que caminhava nas trevas',
    referencia: 'Is 9,1-7',
    livro: 'ISA',
    capitulo: 9,
    inicio: 1,
    fim: 7,
  ),
  PassagemCanto(
    canto: 'O Senhor é meu pastor',
    referencia: 'Sl 23',
    livro: 'PSA',
    capitulo: 23,
    inicio: 1,
    fim: 6,
  ),
  PassagemCanto(
    canto: 'O Senhor é minha luz e salvação',
    referencia: 'Sl 27',
    livro: 'PSA',
    capitulo: 27,
    inicio: 1,
    fim: 14,
  ),
  PassagemCanto(
    canto: 'O Senhor me deu',
    referencia: 'Is 50,4-9',
    livro: 'ISA',
    capitulo: 50,
    inicio: 4,
    fim: 9,
  ),
  PassagemCanto(
    canto: 'Ó Senhor, nosso Deus',
    referencia: 'Sl 8',
    livro: 'PSA',
    capitulo: 8,
    inicio: 1,
    fim: 9,
  ),
  PassagemCanto(
    canto: 'Por amor de meus amigos',
    referencia: 'Sl 122,6-9',
    livro: 'PSA',
    capitulo: 122,
    inicio: 6,
    fim: 9,
  ),
  PassagemCanto(
    canto: 'Por que confabulam as nações?',
    referencia: 'Sl 2',
    livro: 'PSA',
    capitulo: 2,
    inicio: 1,
    fim: 12,
  ),
  PassagemCanto(
    canto: 'Porque o meu jugo é suave',
    referencia: 'Mt 11,25-30',
    livro: 'MAT',
    capitulo: 11,
    inicio: 25,
    fim: 30,
  ),
  PassagemCanto(
    canto: 'Quando Israel saiu do Egito',
    referencia: 'Sl 114',
    livro: 'PSA',
    capitulo: 114,
    inicio: 1,
    fim: 8,
  ),
  PassagemCanto(
    canto: 'Quando o Senhor',
    referencia: 'Sl 126',
    livro: 'PSA',
    capitulo: 126,
    inicio: 1,
    fim: 6,
  ),
  PassagemCanto(
    canto: 'Quem nos separará',
    referencia: 'Rm 8,31-39',
    livro: 'ROM',
    capitulo: 8,
    inicio: 31,
    fim: 39,
  ),
  PassagemCanto(
    canto: 'Se hoje escutardes a sua voz',
    referencia: 'Sl 95,7-11',
    livro: 'PSA',
    capitulo: 95,
    inicio: 7,
    fim: 11,
  ),
  PassagemCanto(
    canto: 'Se me refugiei no Senhor',
    referencia: 'Sl 11',
    livro: 'PSA',
    capitulo: 11,
    inicio: 1,
    fim: 7,
  ),
  PassagemCanto(
    canto: 'Se o Senhor não constrói a casa',
    referencia: 'Sl 127',
    livro: 'PSA',
    capitulo: 127,
    inicio: 1,
    fim: 5,
  ),
  PassagemCanto(
    canto: 'Se vós ressuscitastes com Cristo',
    referencia: 'Cl 3,1-4',
    livro: 'COL',
    capitulo: 3,
    inicio: 1,
    fim: 4,
  ),
  PassagemCanto(
    canto: 'Seduziste-me Senhor',
    referencia: 'Jr 20,7-13',
    livro: 'JER',
    capitulo: 20,
    inicio: 7,
    fim: 13,
  ),
  PassagemCanto(
    canto: 'Sião, mãe de todos os povos',
    referencia: 'Sl 87',
    livro: 'PSA',
    capitulo: 87,
    inicio: 1,
    fim: 7,
  ),
  PassagemCanto(
    canto: 'Sobe Deus entre aclamações',
    referencia: 'Sl 47',
    livro: 'PSA',
    capitulo: 47,
    inicio: 1,
    fim: 9,
  ),
  PassagemCanto(
    canto: 'Stabat Mater dolorosa',
    referencia: 'Jo 19,25-27',
    livro: 'JHN',
    capitulo: 19,
    inicio: 25,
    fim: 27,
  ),
  PassagemCanto(
    canto: 'Tu és digno de receber o livro',
    referencia: 'Ap 5,9-14',
    livro: 'REV',
    capitulo: 5,
    inicio: 9,
    fim: 14,
  ),
  PassagemCanto(
    canto: 'Um grande sinal',
    referencia: 'Ap 12,1-6',
    livro: 'REV',
    capitulo: 12,
    inicio: 1,
    fim: 6,
  ),
  PassagemCanto(
    canto: 'Um rebento brota do tronco de Jessé',
    referencia: 'Is 11,1-9',
    livro: 'ISA',
    capitulo: 11,
    inicio: 1,
    fim: 9,
  ),
  PassagemCanto(
    canto: 'Vem do Líbano',
    referencia: 'Ct 4,8-11',
    livro: 'SNG',
    capitulo: 4,
    inicio: 8,
    fim: 11,
  ),
  PassagemCanto(
    canto: 'Vós sois a luz do mundo',
    referencia: 'Mt 5,13-16',
    livro: 'MAT',
    capitulo: 5,
    inicio: 13,
    fim: 16,
  ),
  PassagemCanto(
    canto: 'Vos tomarei dentre as nações',
    referencia: 'Ez 36,24-28',
    livro: 'EZK',
    capitulo: 36,
    inicio: 24,
    fim: 28,
  ),
  PassagemCanto(
    canto: 'Zaqueu',
    referencia: 'Lc 19,1-10',
    livro: 'LUK',
    capitulo: 19,
    inicio: 1,
    fim: 10,
  ),
  PassagemCanto(
    canto: 'Débora',
    referencia: 'Jz 5',
    livro: 'JDG',
    capitulo: 5,
    inicio: 1,
    fim: 31,
  ),
  PassagemCanto(
    canto: 'Não resistais ao mal',
    referencia: 'Mt 5,38-42',
    livro: 'MAT',
    capitulo: 5,
    inicio: 38,
    fim: 42,
  ),
  PassagemCanto(
    canto: 'Não sofras pelos malvados',
    referencia: 'Sl 37',
    livro: 'PSA',
    capitulo: 37,
    inicio: 1,
    fim: 40,
  ),
  PassagemCanto(
    canto: 'Ninguém pode servir a dois senhores',
    referencia: 'Mt 6,19-24',
    livro: 'MAT',
    capitulo: 6,
    inicio: 19,
    fim: 24,
  ),
  PassagemCanto(
    canto: 'O semeador',
    referencia: 'Mt 13,3-9',
    livro: 'MAT',
    capitulo: 13,
    inicio: 3,
    fim: 9,
  ),
  PassagemCanto(
    canto: 'Ó Senhor, meu coração não é pretensioso',
    referencia: 'Sl 131',
    livro: 'PSA',
    capitulo: 131,
    inicio: 1,
    fim: 3,
  ),
  PassagemCanto(
    canto: 'Quando dormia',
    referencia: 'Ct 5,2-8',
    livro: 'SNG',
    capitulo: 5,
    inicio: 2,
    fim: 8,
  ),
  PassagemCanto(
    canto: 'Senhor, tu me escrutas e conheces',
    referencia: 'Sl 139',
    livro: 'PSA',
    capitulo: 139,
    inicio: 1,
    fim: 24,
  ),
  PassagemCanto(
    canto: 'Senta-te solitário e silencioso',
    referencia: 'Lm 3,25-33',
    livro: 'LAM',
    capitulo: 3,
    inicio: 25,
    fim: 33,
  ),
  PassagemCanto(
    canto: 'Shemá Israel',
    referencia: 'Dt 6,4-9',
    livro: 'DEU',
    capitulo: 6,
    inicio: 4,
    fim: 9,
  ),
  PassagemCanto(
    canto: 'Como Lírio Entre Os Espinhos',
    referencia: 'Ct 2,1-7',
    livro: 'SNG',
    capitulo: 2,
    inicio: 1,
    fim: 7,
  ),
  PassagemCanto(
    canto: 'Roubaste o meu coração',
    referencia: 'Ct 4,9-15',
    livro: 'SNG',
    capitulo: 4,
    inicio: 9,
    fim: 15,
  ),
  PassagemCanto(
    canto: 'Formosa és, amiga minha',
    referencia: 'Ct 4,1-7',
    livro: 'SNG',
    capitulo: 4,
    inicio: 1,
    fim: 7,
  ),
  PassagemCanto(
    canto: 'Como escorre o mel',
    referencia: 'Ct 4,11',
    livro: 'SNG',
    capitulo: 4,
    inicio: 11,
    fim: 11,
  ),
  PassagemCanto(
    canto: 'À ceia do cordeiro',
    referencia: 'Ap 19,6-9',
    livro: 'REV',
    capitulo: 19,
    inicio: 6,
    fim: 9,
  ),
  PassagemCanto(
    canto: 'Cordeiro de Deus',
    referencia: 'Jo 1,29',
    livro: 'JHN',
    capitulo: 1,
    inicio: 29,
    fim: 29,
  ),
  PassagemCanto(
    canto: 'Glória a Deus no alto do céu',
    referencia: 'Lc 2,14',
    livro: 'LUK',
    capitulo: 2,
    inicio: 14,
    fim: 14,
  ),
  PassagemCanto(
    canto: 'Pai nosso',
    referencia: 'Mt 6,9-13',
    livro: 'MAT',
    capitulo: 6,
    inicio: 9,
    fim: 13,
  ),
  PassagemCanto(
    canto: 'Santo 1982',
    referencia: 'Is 6,1-3',
    livro: 'ISA',
    capitulo: 6,
    inicio: 1,
    fim: 3,
  ),
  PassagemCanto(
    canto: 'Santo 1988',
    referencia: 'Is 6,1-3',
    livro: 'ISA',
    capitulo: 6,
    inicio: 1,
    fim: 3,
  ),
  PassagemCanto(
    canto: 'Santo Hebraico',
    referencia: 'Is 6,1-3',
    livro: 'ISA',
    capitulo: 6,
    inicio: 1,
    fim: 3,
  ),
  PassagemCanto(
    canto: 'Santo Palestina 74',
    referencia: 'Is 6,1-3',
    livro: 'ISA',
    capitulo: 6,
    inicio: 1,
    fim: 3,
  ),
  PassagemCanto(
    canto: 'Santo Palomeras 65',
    referencia: 'Is 6,1-3',
    livro: 'ISA',
    capitulo: 6,
    inicio: 1,
    fim: 3,
  ),
  PassagemCanto(
    canto: 'Santo Roma 77',
    referencia: 'Is 6,1-3',
    livro: 'ISA',
    capitulo: 6,
    inicio: 1,
    fim: 3,
  ),
  // Leva de 2026-12-22, a pedido do Cainã ("A cabana dos
  // pastores" tem citação na ficha, Cânticos alguma coisa, e não
  // aparecia nem na página do canto nem na leitura). Correção
  // dele no mesmo dia: a fonte primária é a citação marcada na
  // própria ficha reconstruída/transcrita. Na noite de
  // 2026-12-22 a ponte sincronizou as fichas prontas dele e
  // confirmou na ficha: A cabana dos pastores "Cântico dos
  // Cânticos 1, 2-8" (deixou de ser provisória), A ceifa das
  // nações "João 4, 31-38" e A Espada "Ezequiel 21, 14-22"
  // (novas). Na mesma noite as fichas pendentes subiram pela
  // ponte e confirmaram na ficha: A Ti, Senhor, com minha voz
  // gritando imploro "Salmo 142 (141)", Abba, Pai "Romanos 8,
  // 15-17" (intervalo corrigido, era só o v. 15) e Abraão
  // "Teofania de Mambré - Gênesis 18, 1-5" (deixaram de ser
  // provisórias; reconstruídas pelo Muse e embaladas).
  // As demais desta leva vieram de fonte externa
  // (índice analítico do Ressuscitou + letra pública batendo
  // com a Bíblia embutida) e ficam PROVISÓRIAS, falta conferir
  // na ficha de cada canto. Quando a ficha sincronizar pela
  // ponte, a citação dela manda e substitui a daqui (ver
  // passagensDoCanto). Salmos na numeração hebraica.
  PassagemCanto(
    canto: 'A cabana dos pastores',
    referencia: 'Ct 1,2-8',
    livro: 'SNG',
    capitulo: 1,
    inicio: 2,
    fim: 8,
  ),
  PassagemCanto(
    canto: 'A ceifa das nações',
    referencia: 'Jo 4,31-38',
    livro: 'JHN',
    capitulo: 4,
    inicio: 31,
    fim: 38,
  ),
  PassagemCanto(
    canto: 'A Espada',
    referencia: 'Ez 21,14-22',
    livro: 'EZK',
    capitulo: 21,
    inicio: 14,
    fim: 22,
  ),
  PassagemCanto(
    canto: 'A Ti, Senhor, com minha voz gritando imploro',
    referencia: 'Sl 142',
    livro: 'PSA',
    capitulo: 142,
    inicio: 1,
    fim: 7,
  ),
  PassagemCanto(
    canto: 'Abba, Pai',
    referencia: 'Rm 8,15-17',
    livro: 'ROM',
    capitulo: 8,
    inicio: 15,
    fim: 17,
  ),
  PassagemCanto(
    canto: 'Abraão',
    referencia: 'Gn 18,1-5',
    livro: 'GEN',
    capitulo: 18,
    inicio: 1,
    fim: 5,
  ),
  PassagemCanto(
    canto: 'Aleluia! Louvai o Senhor',
    referencia: 'Sl 150',
    livro: 'PSA',
    capitulo: 150,
    inicio: 1,
    fim: 6,
  ),
  PassagemCanto(
    canto: 'Ao despertar',
    referencia: 'Sl 17',
    livro: 'PSA',
    capitulo: 17,
    inicio: 1,
    fim: 15,
  ),
  PassagemCanto(
    canto: 'Até quando?',
    referencia: 'Sl 13',
    livro: 'PSA',
    capitulo: 13,
    inicio: 1,
    fim: 6,
  ),
  PassagemCanto(
    canto: 'Balaão',
    referencia: 'Nm 23,7-24',
    livro: 'NUM',
    capitulo: 23,
    inicio: 7,
    fim: 24,
  ),
  PassagemCanto(
    canto: 'Graças a Iahweh',
    referencia: 'Sl 136',
    livro: 'PSA',
    capitulo: 136,
    inicio: 1,
    fim: 26,
  ),
  PassagemCanto(
    canto: 'O mesmo Deus',
    referencia: '2Cor 4,6-10',
    livro: '2CO',
    capitulo: 4,
    inicio: 6,
    fim: 10,
  ),
  PassagemCanto(
    canto: 'Olhai que estupendo',
    referencia: 'Sl 133',
    livro: 'PSA',
    capitulo: 133,
    inicio: 1,
    fim: 3,
  ),
  PassagemCanto(
    canto: 'Quem é esta que sobe do deserto',
    referencia: 'Ct 8,5-7',
    livro: 'SNG',
    capitulo: 8,
    inicio: 5,
    fim: 7,
  ),
  PassagemCanto(
    canto: 'Senhor, não me corrijas na tua cólera',
    referencia: 'Sl 6',
    livro: 'PSA',
    capitulo: 6,
    inicio: 1,
    fim: 10,
  ),
  PassagemCanto(
    canto: 'Tu és formoso',
    referencia: 'Sl 45',
    livro: 'PSA',
    capitulo: 45,
    inicio: 1,
    fim: 17,
  ),
];

/// Ligações vindas da citação impressa nas fichas reconstruídas
/// neste aparelho (ou embutidas no código), registradas por
/// `ficha_canto.dart` ao salvar/carregar a ficha. Somam-se à
/// lista fixa nas consultas; duplicata exata da lista fixa não
/// entra duas vezes.
final passagensDasFichas = <PassagemCanto>[];

/// Registra (ou troca) as passagens que a ficha de [nomeCanto]
/// trouxe. Lista vazia limpa a ligação vinda da ficha — a da
/// lista fixa, se houver, continua valendo.
void registrarPassagensDaFicha(
  String nomeCanto,
  List<PassagemCanto> passagens,
) {
  passagensDasFichas.removeWhere((p) => p.canto == nomeCanto);
  for (final passagem in passagens) {
    final jaNaFixa = passagensDosCantos.any(
      (p) =>
          p.canto == passagem.canto &&
          p.livro == passagem.livro &&
          p.capitulo == passagem.capitulo &&
          p.inicio == passagem.inicio &&
          p.fim == passagem.fim,
    );
    if (!jaNaFixa) passagensDasFichas.add(passagem);
  }
}

/// Todas as ligações valendo agora. A citação marcada na ficha
/// do canto é a fonte primária (Cainã, 2026-12-22): canto com
/// ligação vinda da ficha não usa a da lista fixa, que é
/// provisória até conferir na ficha.
List<PassagemCanto> get todasPassagensDosCantos {
  final comFicha = {for (final p in passagensDasFichas) p.canto};
  return [
    for (final p in passagensDosCantos)
      if (!comFicha.contains(p.canto)) p,
    ...passagensDasFichas,
  ];
}

/// Passagens de um canto, pelo nome exato do catálogo.
List<PassagemCanto> passagensDoCanto(String nomeCanto) => [
  for (final passagem in todasPassagensDosCantos)
    if (passagem.canto == nomeCanto) passagem,
];

/// Cantos ligados a um versículo, para o ícone e a folha do versículo.
List<PassagemCanto> cantosDaPassagem(
  String livroCodigo,
  int capitulo,
  int versiculo,
) => [
  for (final passagem in todasPassagensDosCantos)
    if (passagem.contem(livroCodigo, capitulo, versiculo)) passagem,
];

bool versiculoTemCanto(String livroCodigo, int capitulo, int versiculo) =>
    cantosDaPassagem(livroCodigo, capitulo, versiculo).isNotEmpty;

/// Cantos de uma seleção de versículos, na ordem da leitura e um
/// card por canto, mesmo se ele cobrir vários versículos dela.
List<PassagemCanto> cantosDaSelecao(
  Iterable<({String livro, int capitulo, int numero})> versiculos,
) {
  final vistos = <String>{};
  return [
    for (final versiculo in versiculos)
      for (final passagem in cantosDaPassagem(
        versiculo.livro,
        versiculo.capitulo,
        versiculo.numero,
      ))
        if (vistos.add(passagem.canto)) passagem,
  ];
}

/// Quantos cantos do catálogo já têm passagem ligada.
int get cantosComPassagem =>
    todasPassagensDosCantos.map((passagem) => passagem.canto).toSet().length;
