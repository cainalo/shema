/// Liturgia Diária do Dabar: calendário litúrgico calculado no aparelho.
///
/// O app calcula tempo, semana, cor, ciclos (A/B/C e I/II) e
/// celebrações, pega as **referências** do Lecionário Romano nas
/// tabelas de [refsLiturgia] e resolve cada referência no texto da
/// Bíblia embutida do próprio app — nunca texto copiado da internet
/// nem de tradução protegida. Reflexão e propósito são redação
/// original do Dabar.
library;

import 'liturgia_refs.dart';

class LeituraLiturgica {
  const LeituraLiturgica(this.rotulo, this.referencia, [this.titulo = '']);
  final String rotulo;
  final String referencia;
  final String titulo;
}

class LiturgiaDia {
  const LiturgiaDia({
    required this.data,
    required this.titulo,
    required this.tempo,
    required this.cor,
    required this.cicloDominical,
    required this.cicloSemanal,
    required this.leituras,
    required this.salmo,
    required this.refraoSalmo,
    required this.aclamacao,
    required this.antifonaEntrada,
    required this.antifonaComunhao,
    required this.reflexao,
    required this.proposito,
    required this.imagem,
    this.santo = '',
    this.grau = '',
    this.antifonaEspecial = '',
    this.referenciasCompletas = false,
    this.semana = 0,
  });

  final DateTime data;
  final String titulo;
  final String tempo;
  final String cor;
  final String cicloDominical;
  final String cicloSemanal;
  final String santo;
  final String grau;
  final List<LeituraLiturgica> leituras;
  final String salmo;
  final String refraoSalmo;
  final String aclamacao;
  final String antifonaEntrada;
  final String antifonaComunhao;
  final String antifonaEspecial;
  final String reflexao;
  final String proposito;
  final String imagem;
  final bool referenciasCompletas;

  /// Semana dentro do tempo (0 fora de semana numerada).
  final int semana;

  String get dataFormatada =>
      '${_diasSemana[data.weekday - 1]}, ${data.day} de '
      '${_meses[data.month - 1]} de ${data.year}';

  String get resumoPartilha =>
      'Liturgia Diária — $dataFormatada\n$titulo · $tempo · cor $cor'
      '${leituras.isEmpty ? '' : '\n${leituras.map((l) => '${l.rotulo}: ${l.referencia}').join('\n')}'}'
      '\nSalmo: $salmo';
}

const _diasSemana = [
  'segunda-feira',
  'terça-feira',
  'quarta-feira',
  'quinta-feira',
  'sexta-feira',
  'sábado',
  'domingo',
];

const _meses = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

DateTime _dia(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime _somar(DateTime d, int dias) => d.add(Duration(days: dias));
int _diferenca(DateTime a, DateTime b) => _dia(a).difference(_dia(b)).inDays;

DateTime domingoDePascoa(int ano) {
  final a = ano % 19;
  final b = ano ~/ 100;
  final c = ano % 100;
  final d = b ~/ 4;
  final e = b % 4;
  final f = (b + 8) ~/ 25;
  final g = (b - f + 1) ~/ 3;
  final h = (19 * a + b - d - g + 15) % 30;
  final i = c ~/ 4;
  final k = c % 4;
  final l = (32 + 2 * e + 2 * i - h - k) % 7;
  final m = (a + 11 * h + 22 * l) ~/ 451;
  final mes = (h + l - 7 * m + 114) ~/ 31;
  final dia = ((h + l - 7 * m + 114) % 31) + 1;
  return DateTime(ano, mes, dia);
}

/// Primeiro domingo do Advento: o domingo entre 27 de novembro e
/// 3 de dezembro.
DateTime inicioAdvento(int ano) {
  final base = DateTime(ano, 11, 27);
  return _somar(base, (7 - base.weekday) % 7);
}

int anoLiturgico(DateTime data) {
  final d = _dia(data);
  return d.isBefore(inicioAdvento(d.year)) ? d.year : d.year + 1;
}

String cicloDominical(DateTime data) => switch (anoLiturgico(data) % 3) {
  1 => 'A',
  2 => 'B',
  _ => 'C',
};

String cicloSemanal(DateTime data) => anoLiturgico(data).isOdd ? 'I' : 'II';

DateTime _domingoEntre(DateTime inicio, DateTime fim) {
  var d = _dia(inicio);
  while (d.weekday != DateTime.sunday && !d.isAfter(fim)) {
    d = _somar(d, 1);
  }
  return d;
}

/// Epifania no Brasil: domingo entre 2 e 8 de janeiro.
DateTime epifania(int ano) =>
    _domingoEntre(DateTime(ano, 1, 2), DateTime(ano, 1, 8));

/// Batismo do Senhor: domingo depois da Epifania; se a Epifania cai
/// em 7 ou 8 de janeiro, o Batismo é na segunda-feira seguinte.
DateTime batismoDoSenhor(int ano) {
  final e = epifania(ano);
  return e.day >= 7 ? _somar(e, 1) : _somar(e, 7);
}

DateTime _sagradaFamilia(int ano) {
  // Domingo entre 25 de dezembro e 1º de janeiro; sem domingo, 30/12.
  for (var i = 1; i <= 7; i++) {
    final d = _somar(DateTime(ano, 12, 25), i);
    if (d.weekday == DateTime.sunday) return d;
  }
  return DateTime(ano, 12, 30);
}

class _CelebracaoFixa {
  const _CelebracaoFixa(this.nome, this.grau, [this.cor = 'Branco']);
  final String nome;
  final String grau;
  final String cor;
}

const _fixas = <String, _CelebracaoFixa>{
  '1-1': _CelebracaoFixa('Santa Maria, Mãe de Deus', 'Solenidade'),
  '1-25': _CelebracaoFixa('Conversão de São Paulo', 'Festa'),
  '2-2': _CelebracaoFixa('Apresentação do Senhor', 'Festa'),
  '2-22': _CelebracaoFixa('Cátedra de São Pedro', 'Festa'),
  '3-19': _CelebracaoFixa('São José, esposo de Maria', 'Solenidade'),
  '3-25': _CelebracaoFixa('Anunciação do Senhor', 'Solenidade'),
  '4-25': _CelebracaoFixa('São Marcos, evangelista', 'Festa', 'Vermelho'),
  '5-1': _CelebracaoFixa('São José Operário', 'Memória facultativa'),
  '5-3': _CelebracaoFixa('São Filipe e São Tiago', 'Festa', 'Vermelho'),
  '5-14': _CelebracaoFixa('São Matias, apóstolo', 'Festa', 'Vermelho'),
  '5-31': _CelebracaoFixa('Visitação de Maria', 'Festa'),
  '6-11': _CelebracaoFixa('São Barnabé', 'Memória', 'Vermelho'),
  '6-13': _CelebracaoFixa('Santo Antônio de Pádua', 'Memória'),
  '6-24': _CelebracaoFixa('Natividade de São João Batista', 'Solenidade'),
  '7-3': _CelebracaoFixa('São Tomé, apóstolo', 'Festa', 'Vermelho'),
  '7-11': _CelebracaoFixa('São Bento', 'Memória'),
  '7-16': _CelebracaoFixa('Nossa Senhora do Carmo', 'Festa'),
  '7-22': _CelebracaoFixa('Santa Maria Madalena', 'Festa'),
  '7-25': _CelebracaoFixa('São Tiago, apóstolo', 'Festa', 'Vermelho'),
  '7-26': _CelebracaoFixa('São Joaquim e Sant’Ana', 'Memória'),
  '7-29': _CelebracaoFixa('Santa Marta, Maria e Lázaro', 'Memória'),
  '8-6': _CelebracaoFixa('Transfiguração do Senhor', 'Festa'),
  '8-10': _CelebracaoFixa('São Lourenço', 'Festa', 'Vermelho'),
  '8-24': _CelebracaoFixa('São Bartolomeu, apóstolo', 'Festa', 'Vermelho'),
  '8-28': _CelebracaoFixa('Santo Agostinho', 'Memória'),
  '9-8': _CelebracaoFixa('Natividade de Maria', 'Festa'),
  '9-14': _CelebracaoFixa('Exaltação da Santa Cruz', 'Festa', 'Vermelho'),
  '9-21': _CelebracaoFixa('São Mateus, evangelista', 'Festa', 'Vermelho'),
  '9-29': _CelebracaoFixa('São Miguel, São Gabriel e São Rafael', 'Festa'),
  '10-1': _CelebracaoFixa('Santa Teresinha do Menino Jesus', 'Memória'),
  '10-2': _CelebracaoFixa('Santos Anjos da Guarda', 'Memória'),
  '10-4': _CelebracaoFixa('São Francisco de Assis', 'Memória'),
  '10-7': _CelebracaoFixa('Nossa Senhora do Rosário', 'Memória'),
  '10-12': _CelebracaoFixa(
    'Nossa Senhora da Conceição Aparecida, padroeira do Brasil',
    'Solenidade',
  ),
  '10-18': _CelebracaoFixa('São Lucas, evangelista', 'Festa', 'Vermelho'),
  '10-28': _CelebracaoFixa('São Simão e São Judas', 'Festa', 'Vermelho'),
  '11-1': _CelebracaoFixa('Todos os Santos', 'Solenidade'),
  '11-2': _CelebracaoFixa(
    'Comemoração dos Fiéis Defuntos',
    'Comemoração',
    'Roxo',
  ),
  '11-9': _CelebracaoFixa('Dedicação da Basílica do Latrão', 'Festa'),
  '11-21': _CelebracaoFixa('Apresentação de Maria', 'Memória'),
  '11-30': _CelebracaoFixa('Santo André, apóstolo', 'Festa', 'Vermelho'),
  '12-3': _CelebracaoFixa('São Francisco Xavier', 'Memória'),
  '12-6': _CelebracaoFixa('São Nicolau', 'Memória facultativa'),
  '12-7': _CelebracaoFixa('Santo Ambrósio', 'Memória'),
  '12-8': _CelebracaoFixa('Imaculada Conceição de Maria', 'Solenidade'),
  '12-12': _CelebracaoFixa('Nossa Senhora de Guadalupe', 'Festa'),
  '12-13': _CelebracaoFixa('Santa Luzia', 'Memória', 'Vermelho'),
  '12-14': _CelebracaoFixa('São João da Cruz', 'Memória'),
  '12-19': _CelebracaoFixa('Beato Urbano V', 'Memória facultativa'),
  '12-26': _CelebracaoFixa(
    'Santo Estêvão, primeiro mártir',
    'Festa',
    'Vermelho',
  ),
  '12-27': _CelebracaoFixa('São João, evangelista', 'Festa'),
  '12-28': _CelebracaoFixa('Santos Inocentes', 'Festa', 'Vermelho'),
  '12-31': _CelebracaoFixa('São Silvestre I', 'Memória facultativa'),
  // Próprio do Brasil e memórias principais do calendário geral:
  // o santo do dia aparece com botão para a história, sem apagar a
  // féria (memória) nem a celebração do tempo.
  '1-7': _CelebracaoFixa('São Raimundo de Penafort', 'Memória facultativa'),
  '1-13': _CelebracaoFixa('Santo Hilário de Poitiers', 'Memória facultativa'),
  '1-17': _CelebracaoFixa('Santo Antão, abade', 'Memória'),
  '1-20': _CelebracaoFixa('São Sebastião', 'Memória facultativa', 'Vermelho'),
  '1-21': _CelebracaoFixa('Santa Inês', 'Memória', 'Vermelho'),
  '1-24': _CelebracaoFixa('São Francisco de Sales', 'Memória'),
  '1-26': _CelebracaoFixa('São Timóteo e São Tito', 'Memória'),
  '1-28': _CelebracaoFixa('Santo Tomás de Aquino', 'Memória'),
  '1-31': _CelebracaoFixa('São João Bosco', 'Memória'),
  '2-3': _CelebracaoFixa('São Brás', 'Memória facultativa', 'Vermelho'),
  '2-5': _CelebracaoFixa('Santa Águeda', 'Memória', 'Vermelho'),
  '2-6': _CelebracaoFixa(
    'São Paulo Miki e companheiros',
    'Memória',
    'Vermelho',
  ),
  '2-8': _CelebracaoFixa('Santa Josefina Bakhita', 'Memória facultativa'),
  '2-10': _CelebracaoFixa('Santa Escolástica', 'Memória'),
  '2-11': _CelebracaoFixa('Nossa Senhora de Lourdes', 'Memória facultativa'),
  '2-14': _CelebracaoFixa('São Cirilo e São Metódio', 'Memória'),
  '2-21': _CelebracaoFixa('São Pedro Damião', 'Memória facultativa'),
  '2-23': _CelebracaoFixa('São Policarpo', 'Memória', 'Vermelho'),
  '3-7': _CelebracaoFixa('Santas Perpétua e Felicidade', 'Memória', 'Vermelho'),
  '3-8': _CelebracaoFixa('São João de Deus', 'Memória facultativa'),
  '3-9': _CelebracaoFixa('Santa Francisca Romana', 'Memória facultativa'),
  '3-17': _CelebracaoFixa('São Patrício', 'Memória facultativa'),
  '3-18': _CelebracaoFixa('São Cirilo de Jerusalém', 'Memória facultativa'),
  '3-23': _CelebracaoFixa('São Turíbio de Mongrovejo', 'Memória facultativa'),
  '4-2': _CelebracaoFixa('São Francisco de Paula', 'Memória facultativa'),
  '4-4': _CelebracaoFixa('Santo Isidoro de Sevilha', 'Memória facultativa'),
  '4-5': _CelebracaoFixa('São Vicente Ferrer', 'Memória facultativa'),
  '4-7': _CelebracaoFixa('São João Batista de La Salle', 'Memória'),
  '4-11': _CelebracaoFixa('Santo Estanislau', 'Memória', 'Vermelho'),
  '4-13': _CelebracaoFixa('São Martinho I', 'Memória facultativa', 'Vermelho'),
  '4-21': _CelebracaoFixa('Santo Anselmo', 'Memória facultativa'),
  '4-23': _CelebracaoFixa('São Jorge', 'Memória facultativa', 'Vermelho'),
  '4-24': _CelebracaoFixa(
    'São Fidélis de Sigmaringen',
    'Memória facultativa',
    'Vermelho',
  ),
  '4-28': _CelebracaoFixa(
    'São Pedro Chanel',
    'Memória facultativa',
    'Vermelho',
  ),
  '4-29': _CelebracaoFixa('Santa Catarina de Sena', 'Memória'),
  '4-30': _CelebracaoFixa('São Pio V', 'Memória facultativa'),
  '5-2': _CelebracaoFixa('Santo Atanásio', 'Memória'),
  '5-10': _CelebracaoFixa('São João de Ávila', 'Memória facultativa'),
  '5-12': _CelebracaoFixa(
    'Santos Nereu e Aquiles; São Pancrácio',
    'Memória facultativa',
    'Vermelho',
  ),
  '5-13': _CelebracaoFixa('Nossa Senhora de Fátima', 'Memória facultativa'),
  '5-15': _CelebracaoFixa('Santo Isidoro Lavrador', 'Memória facultativa'),
  '5-18': _CelebracaoFixa('São João I', 'Memória facultativa', 'Vermelho'),
  '5-20': _CelebracaoFixa('São Bernardino de Sena', 'Memória facultativa'),
  '5-21': _CelebracaoFixa(
    'São Cristóvão Magallanes e companheiros',
    'Memória facultativa',
    'Vermelho',
  ),
  '5-22': _CelebracaoFixa('Santa Rita de Cássia', 'Memória facultativa'),
  '5-25': _CelebracaoFixa(
    'São Beda, o Venerável; São Gregório VII; Santa Maria Madalena de Pazzi',
    'Memória facultativa',
  ),
  '5-26': _CelebracaoFixa('São Filipe Néri', 'Memória'),
  '5-27': _CelebracaoFixa(
    'Santo Agostinho de Cantuária',
    'Memória facultativa',
  ),
  '5-29': _CelebracaoFixa('São Paulo VI', 'Memória facultativa'),
  '6-1': _CelebracaoFixa('São Justino', 'Memória', 'Vermelho'),
  '6-2': _CelebracaoFixa(
    'Santos Marcelino e Pedro',
    'Memória facultativa',
    'Vermelho',
  ),
  '6-3': _CelebracaoFixa(
    'São Carlos Lwanga e companheiros',
    'Memória',
    'Vermelho',
  ),
  '6-5': _CelebracaoFixa('São Bonifácio', 'Memória', 'Vermelho'),
  '6-6': _CelebracaoFixa('São Norberto', 'Memória facultativa'),
  '6-9': _CelebracaoFixa('São José de Anchieta', 'Memória'),
  '6-12': _CelebracaoFixa('Santo Onofre', 'Memória facultativa'),
  '6-19': _CelebracaoFixa('São Romualdo', 'Memória facultativa'),
  '6-20': _CelebracaoFixa(
    'Bem-aventurada Margarida Ebner',
    'Memória facultativa',
  ),
  '6-21': _CelebracaoFixa('São Luís Gonzaga', 'Memória'),
  '6-22': _CelebracaoFixa(
    'São Paulino de Nola; Santos João Fisher e Tomás More',
    'Memória facultativa',
    'Vermelho',
  ),
  '6-27': _CelebracaoFixa('São Cirilo de Alexandria', 'Memória facultativa'),
  '6-28': _CelebracaoFixa('Santo Ireneu', 'Memória', 'Vermelho'),
  '6-30': _CelebracaoFixa(
    'Santos Protomártires de Roma',
    'Memória facultativa',
    'Vermelho',
  ),
  '7-1': _CelebracaoFixa('Santo Aarão', 'Memória facultativa'),
  '7-4': _CelebracaoFixa('Santa Isabel de Portugal', 'Memória facultativa'),
  '7-5': _CelebracaoFixa('Santo Antônio Maria Zacarias', 'Memória facultativa'),
  '7-6': _CelebracaoFixa(
    'Santa Maria Goretti',
    'Memória facultativa',
    'Vermelho',
  ),
  '7-9': _CelebracaoFixa(
    'Santa Paulina do Coração Agonizante de Jesus',
    'Memória',
  ),
  '7-13': _CelebracaoFixa('Santo Henrique', 'Memória facultativa'),
  '7-14': _CelebracaoFixa('São Camilo de Lellis', 'Memória facultativa'),
  '7-15': _CelebracaoFixa('São Boaventura', 'Memória'),
  '7-17': _CelebracaoFixa(
    'Bem-aventurado Inácio de Azevedo e companheiros mártires',
    'Memória',
    'Vermelho',
  ),
  '7-20': _CelebracaoFixa(
    'Santo Apolinário',
    'Memória facultativa',
    'Vermelho',
  ),
  '7-21': _CelebracaoFixa('São Lourenço de Brindisi', 'Memória facultativa'),
  '7-23': _CelebracaoFixa('Santa Brígida', 'Memória'),
  '7-24': _CelebracaoFixa('São Charbel Makhlouf', 'Memória facultativa'),
  '7-30': _CelebracaoFixa('São Pedro Crisólogo', 'Memória facultativa'),
  '7-31': _CelebracaoFixa('Santo Inácio de Loyola', 'Memória'),
  '8-1': _CelebracaoFixa('Santo Afonso Maria de Ligório', 'Memória'),
  '8-2': _CelebracaoFixa(
    'Santo Eusébio de Vercelli; São Pedro Julião Eymard',
    'Memória facultativa',
  ),
  '8-4': _CelebracaoFixa('São João Maria Vianney', 'Memória'),
  '8-5': _CelebracaoFixa(
    'Dedicação da Basílica de Santa Maria Maior',
    'Memória facultativa',
  ),
  '8-7': _CelebracaoFixa(
    'São Sisto II e companheiros; São Caetano',
    'Memória facultativa',
    'Vermelho',
  ),
  '8-8': _CelebracaoFixa('São Domingos de Gusmão', 'Memória'),
  '8-9': _CelebracaoFixa(
    'Santa Teresa Benedita da Cruz',
    'Memória',
    'Vermelho',
  ),
  '8-11': _CelebracaoFixa('Santa Clara de Assis', 'Memória'),
  '8-12': _CelebracaoFixa(
    'Santa Joana Francisca de Chantal',
    'Memória facultativa',
  ),
  '8-13': _CelebracaoFixa('Santa Dulce Lopes Pontes', 'Memória'),
  '8-14': _CelebracaoFixa('São Maximiliano Maria Kolbe', 'Memória', 'Vermelho'),
  '8-16': _CelebracaoFixa('Santo Estêvão da Hungria', 'Memória facultativa'),
  '8-19': _CelebracaoFixa('São João Eudes', 'Memória facultativa'),
  '8-20': _CelebracaoFixa('São Bernardo de Claraval', 'Memória'),
  '8-21': _CelebracaoFixa('São Pio X', 'Memória'),
  '8-22': _CelebracaoFixa('Nossa Senhora Rainha', 'Memória'),
  '8-23': _CelebracaoFixa('Santa Rosa de Lima', 'Memória'),
  '8-25': _CelebracaoFixa(
    'São Luís, rei; São José de Calasanz',
    'Memória facultativa',
  ),
  '8-27': _CelebracaoFixa('Santa Mônica', 'Memória'),
  '8-29': _CelebracaoFixa(
    'Martírio de São João Batista',
    'Memória',
    'Vermelho',
  ),
  '9-3': _CelebracaoFixa('São Gregório Magno', 'Memória'),
  '9-5': _CelebracaoFixa('Santa Teresa de Calcutá', 'Memória facultativa'),
  '9-9': _CelebracaoFixa('São Pedro Claver', 'Memória facultativa'),
  '9-12': _CelebracaoFixa('Santíssimo Nome de Maria', 'Memória facultativa'),
  '9-13': _CelebracaoFixa('São João Crisóstomo', 'Memória'),
  '9-15': _CelebracaoFixa('Nossa Senhora das Dores', 'Memória'),
  '9-16': _CelebracaoFixa('Santos Cornélio e Cipriano', 'Memória', 'Vermelho'),
  '9-17': _CelebracaoFixa('São Roberto Belarmino', 'Memória facultativa'),
  '9-19': _CelebracaoFixa('São Januário', 'Memória facultativa', 'Vermelho'),
  '9-20': _CelebracaoFixa(
    'Santos André Kim Taegon, Paulo Chong Hasang e companheiros',
    'Memória',
    'Vermelho',
  ),
  '9-23': _CelebracaoFixa('São Pio de Pietrelcina', 'Memória'),
  '9-26': _CelebracaoFixa(
    'Santos Cosme e Damião',
    'Memória facultativa',
    'Vermelho',
  ),
  '9-27': _CelebracaoFixa('São Vicente de Paulo', 'Memória'),
  '9-28': _CelebracaoFixa(
    'São Venceslau; Santos Lourenço Ruiz e companheiros',
    'Memória facultativa',
    'Vermelho',
  ),
  '9-30': _CelebracaoFixa('São Jerônimo', 'Memória'),
  '10-3': _CelebracaoFixa(
    'Santos André de Soveral, Ambrósio Francisco Ferro, Mateus Moreira e companheiros mártires',
    'Memória',
    'Vermelho',
  ),
  '10-5': _CelebracaoFixa('São Benedito, o Negro', 'Memória'),
  '10-6': _CelebracaoFixa('São Bruno', 'Memória facultativa'),
  '10-9': _CelebracaoFixa(
    'Santos Dionísio e companheiros; São João Leonardi',
    'Memória facultativa',
    'Vermelho',
  ),
  '10-11': _CelebracaoFixa('São João XXIII', 'Memória facultativa'),
  '10-14': _CelebracaoFixa('São Calisto I', 'Memória facultativa', 'Vermelho'),
  '10-15': _CelebracaoFixa('Santa Teresa de Jesus', 'Memória'),
  '10-16': _CelebracaoFixa(
    'Santa Edviges; Santa Margarida Maria Alacoque',
    'Memória facultativa',
  ),
  '10-17': _CelebracaoFixa('Santo Inácio de Antioquia', 'Memória', 'Vermelho'),
  '10-19': _CelebracaoFixa('São Pedro de Alcântara', 'Memória'),
  '10-22': _CelebracaoFixa('São João Paulo II', 'Memória facultativa'),
  '10-23': _CelebracaoFixa('São João de Capistrano', 'Memória facultativa'),
  '10-24': _CelebracaoFixa('Santo Antônio Maria Claret', 'Memória facultativa'),
  '10-25': _CelebracaoFixa('Santo Antônio de Sant’Ana Galvão', 'Memória'),
  '11-3': _CelebracaoFixa('São Martinho de Porres', 'Memória facultativa'),
  '11-4': _CelebracaoFixa('São Carlos Borromeu', 'Memória'),
  '11-10': _CelebracaoFixa('São Leão Magno', 'Memória'),
  '11-11': _CelebracaoFixa('São Martinho de Tours', 'Memória'),
  '11-12': _CelebracaoFixa('São Josafá', 'Memória', 'Vermelho'),
  '11-15': _CelebracaoFixa('Santo Alberto Magno', 'Memória facultativa'),
  '11-16': _CelebracaoFixa(
    'Santa Margarida da Escócia; Santa Gertrudes',
    'Memória facultativa',
  ),
  '11-17': _CelebracaoFixa('Santa Isabel da Hungria', 'Memória'),
  '11-19': _CelebracaoFixa(
    'São Roque González, Santo Afonso Rodríguez e São João del Castillo',
    'Memória',
    'Vermelho',
  ),
  '11-22': _CelebracaoFixa('Santa Cecília', 'Memória', 'Vermelho'),
  '11-23': _CelebracaoFixa(
    'São Clemente I; São Columbano',
    'Memória facultativa',
    'Vermelho',
  ),
  '11-24': _CelebracaoFixa(
    'Santos André Dung-Lac e companheiros',
    'Memória',
    'Vermelho',
  ),
  '11-25': _CelebracaoFixa(
    'Santa Catarina de Alexandria',
    'Memória facultativa',
    'Vermelho',
  ),
  '12-4': _CelebracaoFixa('São João Damasceno', 'Memória facultativa'),
  '12-9': _CelebracaoFixa('São Juan Diego', 'Memória facultativa'),
  '12-10': _CelebracaoFixa('Nossa Senhora de Loreto', 'Memória facultativa'),
  '12-11': _CelebracaoFixa('São Dâmaso I', 'Memória facultativa'),
  '12-21': _CelebracaoFixa('São Pedro Canísio', 'Memória facultativa'),
  '12-23': _CelebracaoFixa('São João de Kęty', 'Memória facultativa'),
  '12-29': _CelebracaoFixa(
    'São Tomás Becket',
    'Memória facultativa',
    'Vermelho',
  ),
};

const _antifonasO = <int, String>{
  17: 'Ó Sabedoria',
  18: 'Ó Adonai, Senhor e guia de Israel',
  19: 'Ó Raiz de Jessé, sinal das nações',
  20: 'Ó Chave de Davi',
  21: 'Ó Sol nascente',
  22: 'Ó Rei das nações',
  23: 'Ó Emanuel, Deus conosco',
};

class _Refs {
  const _Refs(
    this.leituras,
    this.salmo, {
    this.refrao = '',
    this.aclamacao = '',
  });
  final List<LeituraLiturgica> leituras;
  final String salmo;
  final String refrao;
  final String aclamacao;
}

LeituraLiturgica _l(String rotulo, String ref, [String titulo = '']) =>
    LeituraLiturgica(rotulo, ref, titulo);

/// Monta as leituras de uma linha das tabelas de referências.
/// Domingos e santoral: primeira|salmo|segunda|evangelho.
/// Férias: primeira|salmo|evangelho.
_Refs? _daTabela(String chave) {
  final dados = refsLiturgia[chave];
  if (dados == null) return null;
  final campos = dados.split('|');
  if (campos.length == 4) {
    final evangelho = campos[3];
    // Domingo de Ramos: entrada e Paixão são duas proclamações.
    if (evangelho.contains('Paixão:')) {
      final partes = evangelho.split('; Paixão:');
      return _Refs([
        _l('Primeira leitura', campos[0]),
        if (campos[2].isNotEmpty) _l('Segunda leitura', campos[2]),
        _l(
          'Evangelho da entrada',
          partes[0].replaceFirst('Entrada: ', '').trim(),
        ),
        _l('Paixão do Senhor', partes[1].trim()),
      ], campos[1]);
    }
    return _Refs([
      _l('Primeira leitura', campos[0]),
      if (campos[2].isNotEmpty) _l('Segunda leitura', campos[2]),
      _l('Evangelho', evangelho),
    ], campos[1]);
  }
  if (campos.length == 3) {
    return _Refs([
      _l('Primeira leitura', campos[0]),
      _l('Evangelho', campos[2]),
    ], campos[1]);
  }
  return null;
}

/// Referências do dia: dias próprios escritos à mão (17-24 de
/// dezembro, Advento dominical, Natal, Epifania, Batismo, Cinzas,
/// Tríduo, Páscoa e Pentecostes) e, para todo o resto, as tabelas
/// completas do Lecionário em [refsLiturgia] — domingos A/B/C,
/// férias dos tempos fortes, férias do Tempo Comum nos anos I/II
/// e santoral. Fora das tabelas, devolve null e a tela diz que a
/// referência ainda não entrou, sem inventar.
_Refs? _referencias(
  DateTime d,
  String tempo,
  int semana,
  String ciclo,
  String cicloSemanal,
  String titulo,
) {
  final domingo = d.weekday == DateTime.sunday;

  // Dias 17–24 de dezembro: leituras próprias, iguais todo ano
  // (domingo dentro do intervalo segue o domingo do Advento).
  if (d.month == 12 && d.day >= 17 && d.day <= 24 && !domingo) {
    return switch (d.day) {
      17 => _Refs(
        [_l('Primeira leitura', 'Gn 49,2.8-10'), _l('Evangelho', 'Mt 1,1-17')],
        'Sl 71(72),1-2.3-4ab.7-8.17 (R. cf. 7)',
        aclamacao: 'Ó Sabedoria',
      ),
      18 => _Refs(
        [_l('Primeira leitura', 'Jr 23,5-8'), _l('Evangelho', 'Mt 1,18-24')],
        'Sl 71(72),1-2.12-13.18-19 (R. cf. 7)',
        aclamacao: 'Ó Adonai, Senhor e guia de Israel',
      ),
      19 => _Refs(
        [
          _l('Primeira leitura', 'Jz 13,2-7.24-25a', 'Livro dos Juízes'),
          _l('Evangelho', 'Lc 1,5-25', 'Anúncio do nascimento de João Batista'),
        ],
        'Sl 70(71),3-4a.5-6ab.16-17 (R. cf. 8a)',
        refrao:
            'Minha boca se encha de louvor, para que eu cante vossa glória.',
        aclamacao:
            'Ó Raiz de Jessé, sinal das nações: vinde livrar-nos, sem demora.',
      ),
      20 => _Refs(
        [_l('Primeira leitura', 'Is 7,10-14'), _l('Evangelho', 'Lc 1,26-38')],
        'Sl 23(24),1-2.3-4ab.5-6 (R. cf. 7c.10b)',
        aclamacao: 'Ó Chave de Davi',
      ),
      21 => _Refs(
        [
          _l('Primeira leitura', 'Ct 2,8-14 ou Sf 3,14-18a'),
          _l('Evangelho', 'Lc 1,39-45'),
        ],
        'Sl 32(33),2-3.11-12.20-21 (R. 1a.3a)',
        aclamacao: 'Ó Sol nascente',
      ),
      22 => _Refs(
        [_l('Primeira leitura', '1Sm 1,24-28'), _l('Evangelho', 'Lc 1,46-56')],
        'Sl 1Sm 2,1.4-5.6-7.8abcd (R. 1a)',
        aclamacao: 'Ó Rei das nações',
      ),
      23 => _Refs(
        [
          _l('Primeira leitura', 'Ml 3,1-4.23-24'),
          _l('Evangelho', 'Lc 1,57-66'),
        ],
        'Sl 24(25),4-5ab.8-9.10.14 (R. cf. Lc 21,28)',
        aclamacao: 'Ó Emanuel, Deus conosco',
      ),
      _ => _Refs([
        _l('Primeira leitura', '2Sm 7,1-5.8b-12.14a.16'),
        _l('Evangelho', 'Lc 1,67-79'),
      ], 'Sl 88(89),2-3.4-5.27.29 (R. cf. 2a)'),
    };
  }

  if (tempo == 'Advento' && domingo && semana >= 1 && semana <= 4) {
    final tabela = <String, List<_Refs>>{
      'A': [
        _Refs([
          _l('Primeira leitura', 'Is 2,1-5'),
          _l('Segunda leitura', 'Rm 13,11-14'),
          _l('Evangelho', 'Mt 24,37-44'),
        ], 'Sl 121(122),1-2.4-5.6-7.8-9 (R. cf. 1)'),
        _Refs([
          _l('Primeira leitura', 'Is 11,1-10'),
          _l('Segunda leitura', 'Rm 15,4-9'),
          _l('Evangelho', 'Mt 3,1-12'),
        ], 'Sl 71(72),1-2.7-8.12-13.17 (R. cf. 7)'),
        _Refs([
          _l('Primeira leitura', 'Is 35,1-6a.10'),
          _l('Segunda leitura', 'Tg 5,7-10'),
          _l('Evangelho', 'Mt 11,2-11'),
        ], 'Sl 145(146),6c-7.8-9a.9bc-10 (R. cf. Is 35,4)'),
        _Refs([
          _l('Primeira leitura', 'Is 7,10-14'),
          _l('Segunda leitura', 'Rm 1,1-7'),
          _l('Evangelho', 'Mt 1,18-24'),
        ], 'Sl 23(24),1-2.3-4ab.5-6 (R. cf. 7c.10b)'),
      ],
      'B': [
        _Refs([
          _l('Primeira leitura', 'Is 63,16b-17.19b; 64,2b-7'),
          _l('Segunda leitura', '1Cor 1,3-9'),
          _l('Evangelho', 'Mc 13,33-37'),
        ], 'Sl 79(80),2ac.3b.15-16.18-19 (R. 4)'),
        _Refs([
          _l('Primeira leitura', 'Is 40,1-5.9-11'),
          _l('Segunda leitura', '2Pd 3,8-14'),
          _l('Evangelho', 'Mc 1,1-8'),
        ], 'Sl 84(85),9ab-10.11-12.13-14 (R. 8)'),
        _Refs([
          _l('Primeira leitura', 'Is 61,1-2a.10-11'),
          _l('Segunda leitura', '1Ts 5,16-24'),
          _l('Evangelho', 'Jo 1,6-8.19-28'),
        ], 'Sl Lc 1,46-50.53-54 (R. Is 61,10b)'),
        _Refs([
          _l('Primeira leitura', '2Sm 7,1-5.8b-12.14a.16'),
          _l('Segunda leitura', 'Rm 16,25-27'),
          _l('Evangelho', 'Lc 1,26-38'),
        ], 'Sl 88(89),2-3.4-5.27.29 (R. cf. 2a)'),
      ],
      'C': [
        _Refs([
          _l('Primeira leitura', 'Jr 33,14-16'),
          _l('Segunda leitura', '1Ts 3,12–4,2'),
          _l('Evangelho', 'Lc 21,25-28.34-36'),
        ], 'Sl 24(25),4-5ab.8-9.10.14 (R. 1b)'),
        _Refs([
          _l('Primeira leitura', 'Br 5,1-9'),
          _l('Segunda leitura', 'Fl 1,4-6.8-11'),
          _l('Evangelho', 'Lc 3,1-6'),
        ], 'Sl 125(126),1-2ab.2cd-3.4-5.6 (R. 3)'),
        _Refs([
          _l('Primeira leitura', 'Sf 3,14-18a'),
          _l('Segunda leitura', 'Fl 4,4-7'),
          _l('Evangelho', 'Lc 3,10-18'),
        ], 'Sl Is 12,2-3.4bcd.5-6 (R. 6)'),
        _Refs([
          _l('Primeira leitura', 'Mq 5,1-4a'),
          _l('Segunda leitura', 'Hb 10,5-10'),
          _l('Evangelho', 'Lc 1,39-45'),
        ], 'Sl 79(80),2ac.3b.15-16.18-19 (R. 4)'),
      ],
    };
    return tabela[ciclo]![semana - 1];
  }

  if (d.month == 12 && d.day == 25) {
    return _Refs(
      [
        _l('Primeira leitura (missa do dia)', 'Is 52,7-10'),
        _l('Segunda leitura (missa do dia)', 'Hb 1,1-6'),
        _l('Evangelho (missa do dia)', 'Jo 1,1-18'),
      ],
      'Sl 97(98),1.2-3ab.3cd-4.5-6 (R. 3cd)',
      aclamacao: 'Um dia santo amanheceu para nós',
    );
  }
  if (d.month == 1 && d.day == 1) {
    return _Refs([
      _l('Primeira leitura', 'Nm 6,22-27'),
      _l('Segunda leitura', 'Gl 4,4-7'),
      _l('Evangelho', 'Lc 2,16-21'),
    ], 'Sl 66(67),2-3.5.6.8 (R. 2a)');
  }
  if (d == epifania(d.year)) {
    return _Refs([
      _l('Primeira leitura', 'Is 60,1-6'),
      _l('Segunda leitura', 'Ef 3,2-3a.5-6'),
      _l('Evangelho', 'Mt 2,1-12'),
    ], 'Sl 71(72),1-2.7-8.10-11.12-13 (R. cf. 11)');
  }
  if (d == batismoDoSenhor(d.year)) {
    final evangelho = switch (ciclo) {
      'A' => 'Mt 3,13-17',
      'B' => 'Mc 1,7-11',
      _ => 'Lc 3,15-16.21-22',
    };
    return _Refs([
      _l('Primeira leitura', 'Is 42,1-4.6-7'),
      _l('Segunda leitura', 'At 10,34-38'),
      _l('Evangelho', evangelho),
    ], 'Sl 28(29),1a.2.3ac-4.3b.9b-10 (R. 11b)');
  }

  final pascoa = domingoDePascoa(d.year);
  if (d == _somar(pascoa, -46)) {
    return _Refs([
      _l('Primeira leitura', 'Jl 2,12-18'),
      _l('Segunda leitura', '2Cor 5,20–6,2'),
      _l('Evangelho', 'Mt 6,1-6.16-18'),
    ], 'Sl 50(51),3-4.5-6ab.12-13.14.17 (R. cf. 3a)');
  }
  if (d == _somar(pascoa, -3)) {
    return _Refs([
      _l('Primeira leitura', 'Ex 12,1-8.11-14'),
      _l('Segunda leitura', '1Cor 11,23-26'),
      _l('Evangelho', 'Jo 13,1-15'),
    ], 'Sl 115(116B),12-13.15-16bc.17-18 (R. cf. 1Cor 10,16)');
  }
  if (d == _somar(pascoa, -2)) {
    return _Refs([
      _l('Primeira leitura', 'Is 52,13–53,12'),
      _l('Segunda leitura', 'Hb 4,14-16; 5,7-9'),
      _l('Paixão do Senhor', 'Jo 18,1–19,42'),
    ], 'Sl 30(31),2.6.12-13.15-16.17.25 (R. Lc 23,46)');
  }
  if (d == _somar(pascoa, -1)) {
    // Vigília Pascal: as sete leituras do Antigo Testamento com
    // seus salmos, a Epístola e o Evangelho do ano.
    final evangelho = switch (ciclo) {
      'A' => 'Mt 28,1-10',
      'B' => 'Mc 16,1-7',
      _ => 'Lc 24,1-12',
    };
    return _Refs([
      _l('Primeira leitura', 'Gn 1,1-2,2'),
      _l('Salmo responsorial', 'Sl 103(104),1-2a.5-6.10.12.13-14.24.35'),
      _l('Segunda leitura', 'Gn 22,1-18'),
      _l('Salmo responsorial', 'Sl 15(16),5.8.9-10.11'),
      _l('Terceira leitura', 'Ex 14,15-15,1'),
      _l('Cântico', 'Ex 15,1-6.17-18'),
      _l('Quarta leitura', 'Is 54,5-14'),
      _l('Salmo responsorial', 'Sl 29(30),2.4.5-6.11.12a.13b'),
      _l('Quinta leitura', 'Is 55,1-11'),
      _l('Cântico', 'Is 12,2-3.4bcd.5-6'),
      _l('Sexta leitura', 'Br 3,9-15.32-4,4'),
      _l('Salmo responsorial', 'Sl 18(19),8.9.10.11'),
      _l('Sétima leitura', 'Ez 36,16-17a.18-28'),
      _l('Salmo responsorial', 'Sl 41(42),3.5bcd; 42(43),3.4'),
      _l('Epístola', 'Rm 6,3-11'),
      _l('Salmo responsorial', 'Sl 117(118),1-2.16ab-17.22-23'),
      _l('Evangelho', evangelho),
    ], '');
  }
  if (d == pascoa) {
    return _Refs(
      [
        _l('Primeira leitura', 'At 10,34a.37-43'),
        _l('Segunda leitura', 'Cl 3,1-4 ou 1Cor 5,6b-8'),
        _l('Evangelho', 'Jo 20,1-9'),
      ],
      'Sl 117(118),1-2.16ab-17.22-23 (R. 24)',
      aclamacao: 'Este é o dia que o Senhor fez para nós',
    );
  }
  if (d == _somar(pascoa, 49)) {
    return _Refs([
      _l('Primeira leitura', 'At 2,1-11'),
      _l('Segunda leitura', '1Cor 12,3b-7.12-13'),
      _l('Evangelho', 'Jo 20,19-23'),
    ], 'Sl 103(104),1ab.24ac.29bc-30.31.34 (R. cf. 30)');
  }

  // Solenidades móveis e celebrações com título próprio.
  final movel = switch (titulo) {
    'Santíssima Trindade' => 'SOL|TRINDADE|$ciclo',
    'Santíssimo Corpo e Sangue de Cristo (Corpus Christi)' =>
      'SOL|CORPUS-CHRISTI|$ciclo',
    'Sagrado Coração de Jesus' => 'SOL|SAGRADO-CORACAO|$ciclo',
    'Ascensão do Senhor' => 'PAS|$ciclo|ASCENSAO',
    'Sagrada Família de Jesus, Maria e José' => 'NAT|SAGRADA-FAMILIA|$ciclo',
    'São Pedro e São Paulo, apóstolos' => 'SAN|6-29',
    'Assunção de Maria' => 'SAN|8-15',
    'Todos os Santos' => 'SAN|11-1',
    _ => null,
  };
  if (movel != null) {
    final refs = _daTabela(movel);
    if (refs != null) return refs;
  }

  // Santoral: solenidade, festa ou comemoração que assumiu o título
  // do dia usa as leituras próprias dela.
  final fixa = _fixas['${d.month}-${d.day}'];
  if (fixa != null &&
      titulo == fixa.nome &&
      (fixa.grau == 'Solenidade' ||
          fixa.grau == 'Festa' ||
          fixa.grau == 'Comemoração')) {
    final refs = _daTabela('SAN|${d.month}-${d.day}');
    if (refs != null) return refs;
  }

  final diaSemana = d.weekday; // 1=segunda ... 6=sábado, 7=domingo
  if (domingo) {
    return switch (tempo) {
      'Quaresma' when semana == 6 => _daTabela('QUA|$ciclo|RAMOS'),
      'Quaresma' => _daTabela('QUA|$ciclo|$semana'),
      'Tempo Pascal' => _daTabela('PAS|$ciclo|$semana'),
      'Tempo do Natal' => _daTabela('NAT|2-DOMINGO-NATAL|ABC'),
      'Tempo Comum' => _daTabela('OT|$ciclo|$semana'),
      _ => null,
    };
  }
  return switch (tempo) {
    'Advento' => _daTabela('ADV|$semana|$diaSemana'),
    'Tempo do Natal' => _refsNatalFeria(d),
    'Quaresma' when semana == 6 => _daTabela('SANTA|$diaSemana'),
    'Quaresma' => _daTabela('QUA|$semana|$diaSemana'),
    'Tempo Pascal' => _daTabela('PAS|$semana|$diaSemana'),
    'Tempo Comum' => _refsTempoComumFeria(semana, diaSemana, cicloSemanal),
    _ => null,
  };
}

/// Férias do Tempo do Natal: 26-31 de dezembro e 2-5 de janeiro por
/// data; depois da Epifania, pela ordem dos dias até o Batismo.
_Refs? _refsNatalFeria(DateTime d) {
  if (d.month == 12 && d.day >= 26) {
    return _daTabela('NAT|12-${d.day.toString().padLeft(2, '0')}');
  }
  final epi = epifania(d.year);
  if (d.isAfter(epi)) {
    return _daTabela('NAT|EPI|${_diferenca(d, epi)}');
  }
  return _daTabela('NAT|01-${d.day.toString().padLeft(2, '0')}');
}

/// Férias do Tempo Comum: primeira leitura e salmo mudam entre os
/// anos I e II; o Evangelho é o mesmo nos dois.
_Refs? _refsTempoComumFeria(int semana, int diaSemana, String cicloSemanal) {
  final dados = refsLiturgia['OTF|$semana|$diaSemana'];
  if (dados == null) return null;
  final campos = dados.split('|');
  if (campos.length != 5) return null;
  final anoI = cicloSemanal == 'I';
  return _Refs([
    _l('Primeira leitura', anoI ? campos[0] : campos[2]),
    _l('Evangelho', campos[4]),
  ], anoI ? campos[1] : campos[3]);
}

(String, String) _reflexaoProposito(
  String tempo,
  String titulo,
  String antifonaEspecial,
  DateTime d,
) {
  if (antifonaEspecial.isNotEmpty) {
    return (
      'A Igreja chama Cristo por um nome antigo e novo: $antifonaEspecial. '
          'A espera deixa de ser ideia e vira rosto: Deus vem ao encontro '
          'da nossa história, inclusive onde ela parecia cortada.',
      'Hoje, nomeie diante de Deus uma espera concreta e dê um passo '
          'pequeno de confiança: uma mensagem, um perdão ou uma oração breve.',
    );
  }
  return switch (tempo) {
    'Advento' => (
      'O Advento treina o olhar: nem tudo que demora está perdido. '
          'A Palavra de hoje convida a vigiar sem ansiedade, preparando '
          'a casa interior para Aquele que vem.',
      'Separe dez minutos sem tela para escutar a leitura do dia e '
          'arrume um canto da casa como sinal de espera.',
    ),
    'Tempo do Natal' => (
      'O Natal não é só memória bonita: é Deus perto, no meio da vida '
          'comum. A liturgia de hoje pede olhos simples para reconhecer '
          'essa presença.',
      'Agradeça a uma pessoa que foi sinal de Deus para você e, se '
          'puder, partilhe uma foto ou intenção no mural.',
    ),
    'Quaresma' => (
      'A Quaresma é caminho de volta. A Palavra de hoje não acusa para '
          'humilhar; ela chama para recomeçar com verdade e misericórdia.',
      'Escolha uma renúncia pequena e concreta hoje e transforme o que '
          'sobrar em ajuda para alguém.',
    ),
    'Tríduo Pascal' => (
      'Nestes dias a Igreja acompanha Jesus de perto: mesa, cruz e '
          'silêncio. Não é tempo de pressa, é tempo de permanecer.',
      'Guarde um tempo de silêncio e participe da celebração sem '
          'fotografar nem competir: só estar.',
    ),
    'Tempo Pascal' => (
      'A Páscoa muda o centro: a vida venceu. A liturgia de hoje '
          'convida a viver como quem já viu a manhã depois da noite.',
      'Conte a alguém uma boa notícia de verdade e celebre um sinal '
          'pequeno de vida nova.',
    ),
    _ => (
      'No Tempo Comum, Deus fala no ritmo dos dias: trabalho, família, '
          'comunidade e escolhas pequenas. A Palavra de hoje é lâmpada '
          'para o passo de agora.',
      'Releia o Evangelho do dia aqui mesmo e guarde uma frase '
          'para repetir durante o dia.',
    ),
  };
}

LiturgiaDia liturgiaDoDia([DateTime? data]) {
  final d = _dia(data ?? DateTime.now());
  final ciclo = cicloDominical(d);
  final cicloSem = cicloSemanal(d);
  final pascoa = domingoDePascoa(d.year);
  final advento = inicioAdvento(d.year);
  final natal = DateTime(d.year, 12, 25);
  final batismo = batismoDoSenhor(d.year);
  final cinzas = _somar(pascoa, -46);
  final pentecostes = _somar(pascoa, 49);
  final cristoRei = _somar(inicioAdvento(d.year), -7);
  final domingo = d.weekday == DateTime.sunday;
  final ordinal = [
    '1º',
    '2º',
    '3º',
    '4º',
    '5º',
    '6º',
    '7º',
    '8º',
    '9º',
    '10º',
    '11º',
    '12º',
    '13º',
    '14º',
    '15º',
    '16º',
    '17º',
    '18º',
    '19º',
    '20º',
    '21º',
    '22º',
    '23º',
    '24º',
    '25º',
    '26º',
    '27º',
    '28º',
    '29º',
    '30º',
    '31º',
    '32º',
    '33º',
    '34º',
  ];
  String semanaNome(int n) =>
      '${n >= 1 && n <= 34 ? ordinal[n - 1].replaceAll('º', 'ª') : '$nª'} Semana';
  String diaNome() => _diasSemana[d.weekday - 1].replaceFirstMapped(
    RegExp(r'^.'),
    (m) => m[0]!.toUpperCase(),
  );

  var tempo = 'Tempo Comum';
  var semana = 1;
  var titulo = '';
  var cor = 'Verde';
  var imagem = 'assets/capas/album.webp';

  if (!d.isBefore(advento) && d.isBefore(natal)) {
    tempo = 'Advento';
    semana = _diferenca(d, advento) ~/ 7 + 1;
    cor = semana == 3 && domingo ? 'Roxo (rosa permitido)' : 'Roxo';
    imagem = 'assets/capas/advento.webp';
    titulo = domingo
        ? '${ordinal[semana - 1]} Domingo do Advento${semana == 3 ? ' (Gaudete)' : ''}'
        : '${diaNome()} da ${semanaNome(semana)} do Advento';
  } else if (!d.isBefore(natal) || (d.month == 1 && !d.isAfter(batismo))) {
    tempo = 'Tempo do Natal';
    cor = 'Branco';
    imagem = 'assets/capas/home.webp';
    if (d.month == 12 && d.day == 25) {
      titulo = 'Natal do Senhor';
    } else if (d == _sagradaFamilia(d.year) ||
        (d.month == 1 && d == _sagradaFamilia(d.year - 1))) {
      titulo = 'Sagrada Família de Jesus, Maria e José';
    } else if (d.month == 1 && d == epifania(d.year)) {
      titulo = 'Epifania do Senhor';
    } else if (d.month == 1 && d == batismo) {
      titulo = 'Batismo do Senhor';
    } else if (d.month == 12 && d.day > 25) {
      titulo = '${d.day - 25}º dia da Oitava do Natal';
    } else {
      titulo = domingo
          ? 'Domingo do Tempo do Natal'
          : '${diaNome()} do Tempo do Natal';
    }
  } else if (!d.isBefore(cinzas) && d.isBefore(_somar(pascoa, -3))) {
    tempo = 'Quaresma';
    cor = 'Roxo';
    imagem = 'assets/capas/preparacao.webp';
    final primeiroDomingo = _somar(pascoa, -42);
    if (d.isBefore(primeiroDomingo)) {
      titulo = d == cinzas
          ? 'Quarta-feira de Cinzas'
          : '${diaNome()} depois das Cinzas';
      semana = 0;
    } else {
      semana = _diferenca(d, primeiroDomingo) ~/ 7 + 1;
      if (semana == 6) {
        titulo = domingo
            ? 'Domingo de Ramos e da Paixão do Senhor'
            : '${diaNome()} da Semana Santa';
        if (domingo) cor = 'Vermelho';
      } else {
        titulo = domingo
            ? '${ordinal[semana - 1]} Domingo da Quaresma${semana == 4 ? ' (Laetare)' : ''}'
            : '${diaNome()} da ${semanaNome(semana)} da Quaresma';
        if (semana == 4 && domingo) cor = 'Roxo (rosa permitido)';
      }
    }
  } else if (!d.isBefore(_somar(pascoa, -3)) && d.isBefore(pascoa)) {
    tempo = 'Tríduo Pascal';
    imagem = 'assets/capas/preparacao.webp';
    if (d == _somar(pascoa, -3)) {
      titulo = 'Quinta-feira Santa — Missa da Ceia do Senhor';
      cor = 'Branco';
    } else if (d == _somar(pascoa, -2)) {
      titulo = 'Sexta-feira Santa — Paixão do Senhor';
      cor = 'Vermelho';
    } else {
      titulo = 'Sábado Santo — Vigília Pascal';
      cor = 'Branco';
    }
  } else if (!d.isBefore(pascoa) && !d.isAfter(pentecostes)) {
    tempo = 'Tempo Pascal';
    cor = 'Branco';
    imagem = 'assets/capas/home.webp';
    semana = _diferenca(d, pascoa) ~/ 7 + 1;
    if (d == pascoa) {
      titulo = 'Domingo da Páscoa da Ressurreição';
    } else if (d == pentecostes) {
      titulo = 'Domingo de Pentecostes';
      cor = 'Vermelho';
    } else if (d == _somar(pascoa, 42)) {
      // No Brasil, a Ascensão é celebrada no domingo.
      titulo = 'Ascensão do Senhor';
    } else if (domingo) {
      titulo = '${ordinal[semana - 1]} Domingo da Páscoa';
    } else if (_diferenca(d, pascoa) <= 7) {
      titulo = '${diaNome()} da Oitava da Páscoa';
    } else {
      titulo = '${diaNome()} da ${semanaNome(semana)} da Páscoa';
    }
  } else {
    tempo = 'Tempo Comum';
    cor = 'Verde';
    imagem = 'assets/capas/album.webp';
    if (d.isBefore(cinzas)) {
      // Batismo em segunda (Epifania em 7/8 de janeiro): o domingo
      // seguinte já é o 2º do Tempo Comum.
      semana =
          (_diferenca(d, batismo) +
                  (batismo.weekday == DateTime.monday ? 1 : 0)) ~/
              7 +
          1;
    } else {
      semana = 34 - ((_diferenca(cristoRei, d)) / 7).ceil();
      if (semana < 1) semana = 1;
      if (semana > 34) semana = 34;
    }
    // Solenidades móveis do Tempo Comum no Brasil.
    final trindade = _somar(pentecostes, 7);
    final corpus = _somar(pentecostes, 11); // quinta-feira
    final sagradoCoracao = _somar(pentecostes, 19); // sexta-feira
    final pedroPaulo = _domingoEntre(
      DateTime(d.year, 6, 26),
      DateTime(d.year, 7, 2),
    );
    final assuncao = _domingoEntre(
      DateTime(d.year, 8, 12),
      DateTime(d.year, 8, 18),
    );
    // No Brasil, Todos os Santos também vai para o domingo.
    final todosSantos = _domingoEntre(
      DateTime(d.year, 10, 30),
      DateTime(d.year, 11, 5),
    );
    if (d == trindade) {
      titulo = 'Santíssima Trindade';
      cor = 'Branco';
    } else if (d == corpus) {
      titulo = 'Santíssimo Corpo e Sangue de Cristo (Corpus Christi)';
      cor = 'Branco';
    } else if (d == sagradoCoracao) {
      titulo = 'Sagrado Coração de Jesus';
      cor = 'Branco';
    } else if (d == pedroPaulo) {
      titulo = 'São Pedro e São Paulo, apóstolos';
      cor = 'Vermelho';
    } else if (d == assuncao) {
      titulo = 'Assunção de Maria';
      cor = 'Branco';
    } else if (d == todosSantos) {
      titulo = 'Todos os Santos';
      cor = 'Branco';
    } else if (d == cristoRei) {
      titulo = 'Nosso Senhor Jesus Cristo, Rei do Universo';
      cor = 'Branco';
      semana = 34;
    } else {
      titulo = domingo
          ? '${ordinal[semana - 1]} Domingo do Tempo Comum'
          : '${diaNome()} da ${semanaNome(semana)} do Tempo Comum';
    }
  }

  final fixa = _fixas['${d.month}-${d.day}'];
  var santo = '';
  // Solenidades móveis (Assunção no domingo, Corpus Christi...) já
  // assumiram o título acima: grau de solenidade para a decoração.
  var grau =
      const [
        'Santíssima Trindade',
        'Santíssimo Corpo e Sangue de Cristo (Corpus Christi)',
        'Sagrado Coração de Jesus',
        'São Pedro e São Paulo, apóstolos',
        'Assunção de Maria',
        'Todos os Santos',
        'Nosso Senhor Jesus Cristo, Rei do Universo',
      ].contains(titulo)
      ? 'Solenidade'
      : '';
  if (fixa != null) {
    santo = fixa.nome;
    // Memória do dia não apaga a solenidade móvel que assumiu o
    // título (Assunção no domingo, por exemplo).
    if (grau != 'Solenidade' || fixa.grau == 'Solenidade') {
      grau = fixa.grau;
    }
    final solenidadeOuFesta =
        fixa.grau == 'Solenidade' ||
        fixa.grau == 'Festa' ||
        fixa.grau == 'Comemoração';
    final tempoForte =
        tempo == 'Advento' ||
        tempo == 'Quaresma' ||
        tempo == 'Tríduo Pascal' ||
        (tempo == 'Tempo Pascal' && _diferenca(d, pascoa) <= 7);
    // Precedência: domingo não é apagado por festa/comemoração de
    // santo (ex.: 27/12/2026 é domingo da Sagrada Família, com
    // segunda leitura, não a festa de São João); só solenidades e
    // festas do Senhor assumem o domingo fora dos tempos fortes.
    const festasDoSenhor = {
      'Apresentação do Senhor',
      'Transfiguração do Senhor',
      'Exaltação da Santa Cruz',
      'Dedicação da Basílica do Latrão',
    };
    final assumeDomingo =
        fixa.grau == 'Solenidade' || festasDoSenhor.contains(fixa.nome);
    if (solenidadeOuFesta &&
        !(domingo && tempoForte) &&
        !(domingo && !assumeDomingo)) {
      titulo = fixa.nome;
      cor = fixa.cor;
    }
  }

  final antifonaEspecial = d.month == 12 ? (_antifonasO[d.day] ?? '') : '';
  final refs = _referencias(d, tempo, semana, ciclo, cicloSem, titulo);
  final (reflexao, proposito) = _reflexaoProposito(
    tempo,
    titulo,
    antifonaEspecial,
    d,
  );

  final antifonaEntrada = switch ((d.month, d.day)) {
    (12, 19) => 'Entrada (cf. Hb 10,37): Aquele que vem chegará sem demora.',
    _ when tempo == 'Advento' => 'Entrada: Vinde, Senhor Jesus.',
    _ when tempo == 'Tempo do Natal' => 'Entrada: Um menino nasceu para nós.',
    _ when tempo == 'Quaresma' => 'Entrada: Voltai para mim de todo o coração.',
    _ when tempo == 'Tempo Pascal' => 'Entrada: Ressuscitei e estou convosco.',
    _ => 'Entrada: O Senhor é a luz e a salvação do seu povo.',
  };
  final antifonaComunhao = switch ((d.month, d.day)) {
    (12, 19) => 'Comunhão (cf. Lc 1,78-79): o Sol nascente guia nossos passos no caminho da paz.',
    _ when tempo == 'Advento' => 'Comunhão: O Senhor virá e não tardará.',
    _ when tempo == 'Tempo do Natal' =>
      'Comunhão: Vimos a sua glória, cheio de graça e verdade.',
    _ when tempo == 'Quaresma' =>
      'Comunhão: Quem me segue não andará nas trevas.',
    _ when tempo == 'Tempo Pascal' =>
      'Comunhão: Cristo, nossa Páscoa, foi imolado. Aleluia.',
    _ => 'Comunhão: Provai e vede como o Senhor é bom.',
  };

  return LiturgiaDia(
    data: d,
    titulo: titulo,
    tempo: tempo,
    cor: cor,
    cicloDominical: ciclo,
    cicloSemanal: cicloSem,
    santo: santo,
    grau: grau,
    // O salmo responsorial entra na ordem da celebração, entre a
    // primeira e a segunda leitura, como leitura da página.
    leituras: refs == null
        ? const []
        : [
            refs.leituras.first,
            if (refs.salmo.isNotEmpty) _l('Salmo responsorial', refs.salmo),
            ...refs.leituras.skip(1),
          ],
    salmo: refs?.salmo ?? '',
    refraoSalmo: refs?.refrao ?? '',
    aclamacao:
        refs?.aclamacao ??
        (tempo == 'Quaresma'
            ? 'Sem Aleluia na Quaresma: aclamamos a Palavra com o coração contrito.'
            : 'Aleluia, aleluia, aleluia.'),
    antifonaEntrada: antifonaEntrada,
    antifonaComunhao: antifonaComunhao,
    antifonaEspecial: antifonaEspecial,
    reflexao: reflexao,
    proposito: proposito,
    imagem: imagem,
    referenciasCompletas: refs != null,
    semana: semana,
  );
}
