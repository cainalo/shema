/// Avatares vivos do Dabar: retratos gerados em estilo de ícone 2D
/// (fundo dourado, contorno forte, manto padronizado, auréola),
/// originais e só inspirados na linguagem dos ícones do Caminho —
/// sem copiar obra de nenhum artista. Embutidos no app, com
/// movimento suave: respiração, flutuação, inclinação leve, brilho
/// pulsante e faíscas orbitando. Estilo codificado em String
/// compacta para viajar na sala QR.
library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

class EstiloAvatar {
  const EstiloAvatar({
    this.personagem = 'peregrina',
    this.cor = 0,
    this.acessorio = 'nenhum',
    this.expressao = 'feliz',
    this.moldura = 'nenhuma',
    this.pele = 1,
    this.cabelo = 0,
    this.roupa = 0,
    this.formato = 'arco',
    this.resplendor = 'nenhum',
    this.fundoImagem = 'dourado',
  });

  final String personagem;
  final int cor;
  final String acessorio;
  final String expressao;
  final String moldura;
  final int pele;
  final int cabelo;
  final int roupa;

  /// Formato do retrato: arco, círculo, quadrado, escudo ou gota.
  final String formato;

  /// Resplendor: faixa em degradê ao redor do retrato, entre a
  /// moldura e a imagem (era o antigo 'fundo'; renomeado em
  /// 2026-12-23, quando 'Fundo' passou a ser o fundo da imagem).
  final String resplendor;

  /// Fundo real da imagem: a cor da folha ornamentada atrás do
  /// personagem (dourado de origem, agora em várias cores).
  final String fundoImagem;

  EstiloAvatar copyWith({
    String? personagem,
    int? cor,
    String? acessorio,
    String? expressao,
    String? moldura,
    int? pele,
    int? cabelo,
    int? roupa,
    String? formato,
    String? resplendor,
    String? fundoImagem,
  }) => EstiloAvatar(
    personagem: personagem ?? this.personagem,
    cor: cor ?? this.cor,
    acessorio: acessorio ?? this.acessorio,
    expressao: expressao ?? this.expressao,
    moldura: moldura ?? this.moldura,
    pele: pele ?? this.pele,
    cabelo: cabelo ?? this.cabelo,
    roupa: roupa ?? this.roupa,
    formato: formato ?? this.formato,
    resplendor: resplendor ?? this.resplendor,
    fundoImagem: fundoImagem ?? this.fundoImagem,
  );

  // 'fu' continua sendo o resplendor (códigos antigos da sala e
  // do perfil seguem valendo); 'fi' é o fundo da imagem, e quem
  // não tem 'fi' fica no dourado de origem.
  String codificar() =>
      'v1|p=$personagem|c=$cor|a=$acessorio|e=$expressao|m=$moldura|pe=$pele|ca=$cabelo|ro=$roupa|f=$formato|fu=$resplendor|fi=$fundoImagem';

  static EstiloAvatar decodificar(String? texto) {
    if (texto == null || texto.isEmpty) return const EstiloAvatar();
    final mapa = <String, String>{};
    for (final parte in texto.split('|')) {
      final i = parte.indexOf('=');
      if (i > 0) mapa[parte.substring(0, i)] = parte.substring(i + 1);
    }
    int inteiro(String chave, int padrao) =>
        int.tryParse(mapa[chave] ?? '') ?? padrao;
    return EstiloAvatar(
      personagem: personagemVivo(mapa['p'] ?? 'peregrina'),
      cor: inteiro('c', 0).clamp(0, coresAvatar.length - 1),
      acessorio: acessoriosAvatar.any((a) => a.$1 == mapa['a'])
          ? mapa['a']!
          : 'nenhum',
      expressao: mapa['e'] ?? 'feliz',
      moldura: mapa['m'] ?? 'nenhuma',
      pele: inteiro('pe', 1).clamp(0, tonsPele.length - 1),
      cabelo: inteiro('ca', 0).clamp(0, coresCabelo.length - 1),
      roupa: inteiro('ro', 0).clamp(0, coresRoupa.length - 1),
      formato: formatosAvatar.any((f) => f.$1 == mapa['f'])
          ? mapa['f']!
          : 'arco',
      resplendor: resplendoresAvatar.any((f) => f.$1 == mapa['fu'])
          ? mapa['fu']!
          : 'nenhum',
      fundoImagem: fundosImagemAvatar.any((f) => f.$1 == mapa['fi'])
          ? mapa['fi']!
          : 'dourado',
    );
  }
}

/// Os oito avatares vivos gerados, embutidos em assets/avatares.
const personagensAvatar = <(String, String)>[
  ('peregrina', 'Peregrina'),
  ('nova-eva', 'Nova Eva'),
  ('profeta', 'Profeta'),
  ('salmista', 'Salmista'),
  ('guardiao', 'Guardião'),
  ('anjo', 'Anjo'),
  ('irma', 'Irmã'),
  ('irmao', 'Irmão'),
  ('pastor', 'Pastor'),
  ('crianca', 'Criança'),
  ('cantora', 'Cantora'),
  ('monge', 'Monge'),
  ('pescador', 'Pescador'),
  ('viuva', 'Viúva'),
  ('jovem', 'Jovem'),
  ('missionaria', 'Missionária'),
  ('semeadora', 'Semeadora'),
  ('vigia', 'Vigia'),
  ('carpinteiro', 'Carpinteiro'),
  ('tecela', 'Tecelã'),
  ('oleiro', 'Oleiro'),
  ('faroleira', 'Faroleira'),
  ('ferreiro', 'Ferreiro'),
  ('hortela', 'Hortelã'),
  ('padeiro', 'Padeiro'),
  ('apicultora', 'Apicultora'),
  ('lenhador', 'Lenhador'),
  ('costureira', 'Costureira'),
  ('moleiro', 'Moleiro'),
  ('marinheira', 'Marinheira'),
  ('vidreiro', 'Vidreiro'),
  ('rendeira', 'Rendeira'),
];

/// Personagens vetoriais antigos viram o avatar vivo mais próximo,
/// para perfil e sala antigos não quebrarem.
const _equivalentesAntigos = <String, String>{
  'cordeiro': 'guardiao',
  'pomba': 'anjo',
  'peixe': 'irmao',
  'sol': 'salmista',
  'estrela': 'nova-eva',
  'oliveira': 'peregrina',
};

String personagemVivo(String id) {
  if (personagensAvatar.any((p) => p.$1 == id)) return id;
  return _equivalentesAntigos[id] ?? 'peregrina';
}

/// Acessório real na imagem: cada personagem tem versão
/// gerada com terço, vela, livro e violão nas mãos — nada de
/// ícone sobreposto no canto.
String caminhoAvatar(String personagem, [String acessorio = 'nenhum']) {
  final p = personagemVivo(personagem);
  if (acessoriosAvatar.any((a) => a.$1 == acessorio) && acessorio != 'nenhum') {
    return 'assets/avatares_b64/$p-$acessorio.b64';
  }
  return 'assets/avatares_b64/$p.b64';
}

const coresAvatar = <Color>[
  ShemaColors.dourado,
  ShemaColors.tijolo,
  ShemaColors.azul,
  ShemaColors.oliva,
  ShemaColors.vinho,
  ShemaColors.terracota,
  ShemaColors.ceu,
  Color(0xFF8E6FB8),
  Color(0xFF2A9D8F),
  Color(0xFFC97B84),
  Color(0xFF7A4E2D),
  Color(0xFFB7A6D9),
  Color(0xFFE07A5F),
  Color(0xFF3E6B4F),
  Color(0xFFB87333),
  Color(0xFF6B8F71),
  Color(0xFFE3A008),
  Color(0xFF5B7A99),
  Color(0xFF556B2F),
  Color(0xFF2E4A8F),
  Color(0xFFD9B45B),
  Color(0xFF0F4C5C),
  Color(0xFF1E7A6E),
  Color(0xFFB03060),
];

const acessoriosAvatar = <(String, String)>[
  ('nenhum', 'Nenhum'),
  ('terco', 'Terço'),
  ('vela', 'Vela'),
  ('livro', 'Livro'),
  ('violao', 'Violão'),
];

const expressoesAvatar = <(String, String)>[
  ('feliz', 'Feliz'),
  ('alegre', 'Alegre'),
  ('sereno', 'Sereno'),
  ('cantando', 'Cantando'),
  ('surpreso', 'Surpreso'),
  ('confiante', 'Confiante'),
];

const moldurasAvatar = <(String, String)>[
  ('nenhuma', 'Nenhuma'),
  ('ouro', 'Anel de ouro'),
  ('arco', 'Arco'),
  ('contas', 'Contas'),
  ('raios', 'Raios'),
  ('folhas', 'Folhas'),
  ('estrelas', 'Estrelas'),
  ('chamas', 'Chamas'),
  ('cruzes', 'Cruzes'),
  ('uvas', 'Uvas'),
  ('trigo', 'Trigo'),
  ('peixes', 'Peixes'),
  ('lirios', 'Lírios'),
  ('palmas', 'Palmas'),
  ('ancoras', 'Âncoras'),
  ('rosas', 'Rosas'),
  ('sinos', 'Sinos'),
  ('colmeias', 'Colmeias'),
  ('calices', 'Cálices'),
  ('candeias', 'Candeias'),
  ('sementes', 'Sementes'),
  ('ondas', 'Ondas'),
  ('espigas', 'Espigas'),
  ('vitrais', 'Vitrais'),
  ('rendas', 'Rendas'),
];

/// Formato do retrato (o recorte acompanha a moldura e o fundo).
const formatosAvatar = <(String, String)>[
  ('arco', 'Arco'),
  ('circulo', 'Círculo'),
  ('quadrado', 'Quadrado'),
  ('escudo', 'Escudo'),
  ('gota', 'Gota'),
  ('ogiva', 'Ogiva'),
  ('losango', 'Losango'),
  ('oval', 'Oval'),
  ('hexagono', 'Hexágono'),
  ('mandorla', 'Mandorla'),
  ('sino', 'Sino'),
  ('porta', 'Porta'),
  ('coracao', 'Coração'),
  ('torre', 'Torre'),
  ('barco', 'Barco'),
  ('peixe', 'Peixe'),
  ('chama', 'Chama'),
  ('estrela', 'Estrela'),
  ('folha', 'Folha'),
];

/// Resplendor em degradê ao redor do retrato, no mesmo formato
/// dele (o antigo 'fundo', renomeado em 2026-12-23).
const resplendoresAvatar = <(String, String)>[
  ('nenhum', 'Nenhum'),
  ('aurora', 'Aurora'),
  ('noite', 'Noite'),
  ('caverna', 'Caverna'),
  ('vinha', 'Vinha'),
  ('mar', 'Mar'),
  ('chama', 'Chama'),
  ('deserto', 'Deserto'),
  ('jardim', 'Jardim'),
  ('natal', 'Natal'),
  ('oliveira', 'Oliveira'),
  ('forja', 'Forja'),
  ('manha', 'Manhã'),
  ('mel', 'Mel'),
  ('rio', 'Rio'),
  ('floresta', 'Floresta'),
  ('linho', 'Linho'),
  ('trigal', 'Trigal'),
  ('porto', 'Porto'),
  ('vidro', 'Vidro'),
  ('renda', 'Renda'),
];

const coresResplendorAvatar = <String, List<Color>>{
  'aurora': [Color(0xFFF2C14E), Color(0xFFC65D3B)],
  'noite': [Color(0xFF2B3A67), Color(0xFF6E2434)],
  'caverna': [Color(0xFF4A4A4F), Color(0xFF17171A)],
  'vinha': [Color(0xFF7A8B3D), Color(0xFFD9A441)],
  'mar': [Color(0xFF2E6DA4), Color(0xFF7FB6C9)],
  'chama': [Color(0xFF8E2A32), Color(0xFFE07A2F)],
  'deserto': [Color(0xFFE3C08A), Color(0xFFB07A45)],
  'jardim': [Color(0xFF7FA65A), Color(0xFF3E6B4F)],
  'natal': [Color(0xFFEAB54E), Color(0xFF7A1F2B)],
  'oliveira': [Color(0xFFA3B18A), Color(0xFF386641)],
  'forja': [Color(0xFFFF9E4F), Color(0xFF5C1A1B)],
  'manha': [Color(0xFFF6D8A8), Color(0xFF7FA65A)],
  'mel': [Color(0xFFF2C14E), Color(0xFFB07A1E)],
  'rio': [Color(0xFF7FB6C9), Color(0xFF1E5A6E)],
  'floresta': [Color(0xFF4F7A4A), Color(0xFF1E3A24)],
  'linho': [Color(0xFFF2E8D5), Color(0xFFC9B18C)],
  'trigal': [Color(0xFFE8C872), Color(0xFF9A7B2D)],
  'porto': [Color(0xFF3E7CB1), Color(0xFF16324F)],
  'vidro': [Color(0xFF8FD8D2), Color(0xFF3E6B8E)],
  'renda': [Color(0xFFF6EDE0), Color(0xFFC98A9A)],
};

/// Fundo real da imagem do avatar: a folha ornamentada atrás do
/// personagem. As imagens embutidas foram tratadas uma vez
/// (tool/processar_fundo_avatares.py): o personagem fica opaco e
/// a folha vira sombreamento transparente sobre a cor escolhida,
/// então a textura e a auréola acompanham qualquer cor, sem halo
/// dourado e sem gerar uma imagem por cor.
const fundosImagemAvatar = <(String, String)>[
  ('dourado', 'Dourado'),
  ('azul', 'Azul'),
  ('celeste', 'Celeste'),
  ('turquesa', 'Turquesa'),
  ('verde', 'Verde'),
  ('vinho', 'Vinho'),
  ('terracota', 'Terracota'),
  ('rosa', 'Rosa'),
  ('roxo', 'Roxo'),
  ('marrom', 'Marrom'),
  ('pedra', 'Pedra'),
  ('noite', 'Noite'),
  ('marfim', 'Marfim'),
  ('esmeralda', 'Esmeralda'),
  ('ametista', 'Ametista'),
  ('cobre', 'Cobre'),
  ('salvia', 'Sálvia'),
  ('mel', 'Mel'),
  ('ardosia', 'Ardósia'),
  ('musgo', 'Musgo'),
  ('anil', 'Anil'),
  ('areia', 'Areia'),
  ('petroleo', 'Petróleo'),
  ('lagoa', 'Lagoa'),
  ('carmim', 'Carmim'),
];

/// Degradê de cada fundo da imagem (topo claro, base profunda),
/// pintado atrás do retrato; o sombreamento da folha escurece
/// por cima, como na folha de ouro original.
const coresFundoImagemAvatar = <String, List<Color>>{
  'dourado': [Color(0xFFEAB54E), Color(0xFFC9902F)],
  'azul': [Color(0xFF4A74C4), Color(0xFF2C4A8A)],
  'celeste': [Color(0xFF7FB6D9), Color(0xFF4A86B8)],
  'turquesa': [Color(0xFF2FA8A0), Color(0xFF1C7268)],
  'verde': [Color(0xFF5E9A4E), Color(0xFF38663A)],
  'vinho': [Color(0xFF9A3448), Color(0xFF64202F)],
  'terracota': [Color(0xFFC45A3C), Color(0xFF8F3B26)],
  'rosa': [Color(0xFFD98AA6), Color(0xFFB05A78)],
  'roxo': [Color(0xFF7A5AA8), Color(0xFF4E3670)],
  'marrom': [Color(0xFF9A6B42), Color(0xFF654226)],
  'pedra': [Color(0xFF8A8D94), Color(0xFF55585F)],
  'noite': [Color(0xFF3A4054), Color(0xFF1E222E)],
  'marfim': [Color(0xFFF0E2C4), Color(0xFFD8C49A)],
  'esmeralda': [Color(0xFF2E8B6E), Color(0xFF14532D)],
  'ametista': [Color(0xFF9B6BC9), Color(0xFF4C1D95)],
  'cobre': [Color(0xFFD08A5A), Color(0xFF7A3E21)],
  'salvia': [Color(0xFFA8BFA5), Color(0xFF4F6B57)],
  'mel': [Color(0xFFF0BE55), Color(0xFFC07F1A)],
  'ardosia': [Color(0xFF7A8CA3), Color(0xFF3E4C63)],
  'musgo': [Color(0xFF7A9455), Color(0xFF42542C)],
  'anil': [Color(0xFF4A63B8), Color(0xFF27356E)],
  'areia': [Color(0xFFF0D9A8), Color(0xFFC9A86A)],
  'petroleo': [Color(0xFF1E6E7E), Color(0xFF0B3542)],
  'lagoa': [Color(0xFF3FA08A), Color(0xFF17594A)],
  'carmim': [Color(0xFFC44A6E), Color(0xFF7A1F3D)],
};

const tonsPele = <Color>[
  Color(0xFFFFDFC4),
  Color(0xFFF1C27D),
  Color(0xFFE0AC69),
  Color(0xFFC68642),
  Color(0xFF8D5524),
  Color(0xFF5C3A21),
];

const coresCabelo = <Color>[
  Color(0xFF2B2118),
  Color(0xFF5A3A22),
  Color(0xFF8A5A2B),
  Color(0xFFD9A441),
  Color(0xFFB3402A),
  Color(0xFF9A9A9A),
  Color(0xFFF2EDE4),
  Color(0xFF1F4E79),
  Color(0xFFA9713C),
  Color(0xFF3E6B4F),
  Color(0xFFB07A45),
  Color(0xFF23283B),
  Color(0xFF6E4A2F),
  Color(0xFF8F2D56),
  Color(0xFF7F5539),
  Color(0xFFB7B7A4),
  Color(0xFF4A2C1A),
  Color(0xFF8E8E93),
];

const coresRoupa = <Color>[
  ShemaColors.tijolo,
  ShemaColors.azul,
  ShemaColors.oliva,
  ShemaColors.dourado,
  ShemaColors.vinho,
  ShemaColors.terracota,
  Color(0xFFF2EDE4),
  Color(0xFF4E7FA6),
  Color(0xFF5B3A8E),
  Color(0xFF2A9D8F),
  Color(0xFFE07A5F),
  Color(0xFF3D348B),
  Color(0xFF8C4A2F),
  Color(0xFF386641),
  Color(0xFFC99A2C),
  Color(0xFF14555A),
  Color(0xFF556B2F),
  Color(0xFF2E4A8F),
  Color(0xFFB08968),
  Color(0xFF1D3557),
  Color(0xFF7A1F3D),
  Color(0xFF1E7A6E),
];

final _cacheAvatar = <String, Future<Uint8List>>{};

Future<Uint8List> _bytesAvatar(String caminho) =>
    _cacheAvatar.putIfAbsent(caminho, () async {
      final texto = await rootBundle.loadString(caminho);
      return base64Decode(texto.trim());
    });

/// Caminho do formato do retrato dentro de [rect]: arco (o
/// clássico do Dabar), círculo, quadrado arredondado, escudo
/// ou gota. Moldura, resplendor e sombra acompanham o caminho.
Path caminhoFormatoAvatar(String formato, Rect rect, {double inset = 0}) {
  final w = rect.width, h = rect.height;
  // Raio concêntrico: o formato de fora tem raio proporcional à
  // largura total (w + 2*inset); o de dentro, insetado, subtrai
  // o inset para a faixa ficar uniforme também na diagonal dos
  // cantos (Cainã, 2026-12-24).
  double raioConcentrico(double fracao) =>
      math.max(0, (w + inset * 2) * fracao - inset);
  final caminho = switch (formato) {
    'circulo' => Path()..addOval(Rect.fromLTWH(0, 0, w, h)),
    'quadrado' =>
      Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, w, h),
          Radius.circular(raioConcentrico(0.22)),
        ),
      ),
    'escudo' =>
      Path()
        ..moveTo(w * 0.07, h * 0.06)
        ..quadraticBezierTo(w * 0.5, -h * 0.04, w * 0.93, h * 0.06)
        ..lineTo(w * 0.93, h * 0.42)
        ..cubicTo(w * 0.93, h * 0.72, w * 0.74, h * 0.9, w * 0.5, h * 0.99)
        ..cubicTo(w * 0.26, h * 0.9, w * 0.07, h * 0.72, w * 0.07, h * 0.42)
        ..close(),
    'gota' =>
      Path()
        ..moveTo(w * 0.5, h * 0.01)
        ..cubicTo(w * 0.72, h * 0.27, w * 0.96, h * 0.47, w * 0.96, h * 0.67)
        ..cubicTo(w * 0.96, h * 0.88, w * 0.76, h * 0.99, w * 0.5, h * 0.99)
        ..cubicTo(w * 0.24, h * 0.99, w * 0.04, h * 0.88, w * 0.04, h * 0.67)
        ..cubicTo(w * 0.04, h * 0.47, w * 0.28, h * 0.27, w * 0.5, h * 0.01)
        ..close(),
    'ogiva' =>
      Path()
        ..moveTo(w * 0.5, h * 0.005)
        ..cubicTo(w * 0.86, h * 0.16, w * 0.97, h * 0.38, w * 0.97, h * 0.62)
        ..lineTo(w * 0.97, h * 0.9)
        ..quadraticBezierTo(w * 0.97, h * 0.995, w * 0.86, h * 0.995)
        ..lineTo(w * 0.14, h * 0.995)
        ..quadraticBezierTo(w * 0.03, h * 0.995, w * 0.03, h * 0.9)
        ..lineTo(w * 0.03, h * 0.62)
        ..cubicTo(w * 0.03, h * 0.38, w * 0.14, h * 0.16, w * 0.5, h * 0.005)
        ..close(),
    'losango' =>
      Path()
        ..moveTo(w * 0.5, h * 0.01)
        ..quadraticBezierTo(w * 0.56, h * 0.03, w * 0.95, h * 0.44)
        ..quadraticBezierTo(w * 0.99, h * 0.5, w * 0.95, h * 0.56)
        ..quadraticBezierTo(w * 0.56, h * 0.97, w * 0.5, h * 0.99)
        ..quadraticBezierTo(w * 0.44, h * 0.97, w * 0.05, h * 0.56)
        ..quadraticBezierTo(w * 0.01, h * 0.5, w * 0.05, h * 0.44)
        ..quadraticBezierTo(w * 0.44, h * 0.03, w * 0.5, h * 0.01)
        ..close(),
    'oval' =>
      Path()..addOval(Rect.fromLTWH(w * 0.06, h * 0.005, w * 0.88, h * 0.99)),
    'hexagono' =>
      Path()
        ..moveTo(w * 0.5, h * 0.01)
        ..lineTo(w * 0.93, h * 0.25)
        ..lineTo(w * 0.93, h * 0.75)
        ..lineTo(w * 0.5, h * 0.99)
        ..lineTo(w * 0.07, h * 0.75)
        ..lineTo(w * 0.07, h * 0.25)
        ..close(),
    // Mandorla: amêndoa dos ícones, ponta em cima e embaixo.
    'mandorla' =>
      Path()
        ..moveTo(w * 0.5, h * 0.005)
        ..cubicTo(w * 0.9, h * 0.18, w * 0.97, h * 0.38, w * 0.97, h * 0.5)
        ..cubicTo(w * 0.97, h * 0.62, w * 0.9, h * 0.82, w * 0.5, h * 0.995)
        ..cubicTo(w * 0.1, h * 0.82, w * 0.03, h * 0.62, w * 0.03, h * 0.5)
        ..cubicTo(w * 0.03, h * 0.38, w * 0.1, h * 0.18, w * 0.5, h * 0.005)
        ..close(),
    // Sino: topo estreito e arredondado, boca larga embaixo.
    'sino' =>
      Path()
        ..moveTo(w * 0.5, h * 0.01)
        ..cubicTo(w * 0.72, h * 0.01, w * 0.8, h * 0.16, w * 0.82, h * 0.4)
        ..cubicTo(w * 0.84, h * 0.66, w * 0.92, h * 0.82, w * 0.97, h * 0.92)
        ..quadraticBezierTo(w * 0.99, h * 0.99, w * 0.9, h * 0.99)
        ..lineTo(w * 0.1, h * 0.99)
        ..quadraticBezierTo(w * 0.01, h * 0.99, w * 0.03, h * 0.92)
        ..cubicTo(w * 0.08, h * 0.82, w * 0.16, h * 0.66, w * 0.18, h * 0.4)
        ..cubicTo(w * 0.2, h * 0.16, w * 0.28, h * 0.01, w * 0.5, h * 0.01)
        ..close(),
    // Porta: vão de porta antiga, topo em arco e laterais retas.
    'porta' =>
      Path()
        ..moveTo(w * 0.08, h * 0.995)
        ..lineTo(w * 0.08, h * 0.34)
        ..cubicTo(w * 0.08, h * 0.12, w * 0.26, h * 0.01, w * 0.5, h * 0.01)
        ..cubicTo(w * 0.74, h * 0.01, w * 0.92, h * 0.12, w * 0.92, h * 0.34)
        ..lineTo(w * 0.92, h * 0.995)
        ..close(),
    // Coração: dois lóbulos em cima e ponta embaixo.
    'coracao' =>
      Path()
        ..moveTo(w * 0.5, h * 0.99)
        ..cubicTo(w * 0.16, h * 0.72, w * 0.03, h * 0.52, w * 0.03, h * 0.32)
        ..cubicTo(w * 0.03, h * 0.12, w * 0.17, h * 0.01, w * 0.31, h * 0.01)
        ..cubicTo(w * 0.42, h * 0.01, w * 0.49, h * 0.07, w * 0.5, h * 0.14)
        ..cubicTo(w * 0.51, h * 0.07, w * 0.58, h * 0.01, w * 0.69, h * 0.01)
        ..cubicTo(w * 0.83, h * 0.01, w * 0.97, h * 0.12, w * 0.97, h * 0.32)
        ..cubicTo(w * 0.97, h * 0.52, w * 0.84, h * 0.72, w * 0.5, h * 0.99)
        ..close(),
    // Torre: topo ameado de torre antiga, laterais retas.
    'torre' =>
      Path()
        ..moveTo(w * 0.08, h * 0.995)
        ..lineTo(w * 0.08, h * 0.14)
        ..lineTo(w * 0.08, h * 0.03)
        ..lineTo(w * 0.24, h * 0.03)
        ..lineTo(w * 0.24, h * 0.12)
        ..lineTo(w * 0.42, h * 0.12)
        ..lineTo(w * 0.42, h * 0.03)
        ..lineTo(w * 0.58, h * 0.03)
        ..lineTo(w * 0.58, h * 0.12)
        ..lineTo(w * 0.76, h * 0.12)
        ..lineTo(w * 0.76, h * 0.03)
        ..lineTo(w * 0.92, h * 0.03)
        ..lineTo(w * 0.92, h * 0.995)
        ..close(),
    // Barco: laterais que sobem nas pontas e casco curvo embaixo.
    'barco' =>
      Path()
        ..moveTo(w * 0.04, h * 0.06)
        ..cubicTo(w * 0.3, h * 0.0, w * 0.7, h * 0.0, w * 0.96, h * 0.06)
        ..cubicTo(w * 0.94, h * 0.45, w * 0.88, h * 0.78, w * 0.72, h * 0.93)
        ..cubicTo(w * 0.6, h * 1.0, w * 0.4, h * 1.0, w * 0.28, h * 0.93)
        ..cubicTo(w * 0.12, h * 0.78, w * 0.06, h * 0.45, w * 0.04, h * 0.06)
        ..close(),
    // Peixe: corpo do ichthys deitado, pontas nas laterais e
    // barriga larga no meio — o rosto fica inteiro no centro.
    'peixe' =>
      Path()
        ..moveTo(w * 0.02, h * 0.5)
        ..cubicTo(w * 0.28, h * 0.05, w * 0.72, h * 0.05, w * 0.98, h * 0.5)
        ..cubicTo(w * 0.72, h * 0.95, w * 0.28, h * 0.95, w * 0.02, h * 0.5)
        ..close(),
    // Chama: ponta curvada no topo e base redonda larga, como
    // a gota mas com a língua de fogo inclinada.
    'chama' =>
      Path()
        ..moveTo(w * 0.56, h * 0.005)
        ..cubicTo(w * 0.78, h * 0.18, w * 0.97, h * 0.38, w * 0.97, h * 0.62)
        ..cubicTo(w * 0.97, h * 0.86, w * 0.76, h * 0.99, w * 0.5, h * 0.99)
        ..cubicTo(w * 0.24, h * 0.99, w * 0.03, h * 0.86, w * 0.03, h * 0.62)
        ..cubicTo(w * 0.03, h * 0.42, w * 0.16, h * 0.28, w * 0.32, h * 0.16)
        ..cubicTo(w * 0.42, h * 0.09, w * 0.5, h * 0.05, w * 0.56, h * 0.005)
        ..close(),
    // Estrela: oito pontas suaves ao redor do retrato, vales
    // rasos para o rosto ficar inteiro no centro.
    'estrela' =>
      Path()
        ..moveTo(w * 0.5, h * 0.005)
        ..quadraticBezierTo(w * 0.652, h * 0.126, w * 0.843, h * 0.15)
        ..quadraticBezierTo(w * 0.867, h * 0.345, w * 0.985, h * 0.5)
        ..quadraticBezierTo(w * 0.867, h * 0.655, w * 0.843, h * 0.85)
        ..quadraticBezierTo(w * 0.652, h * 0.874, w * 0.5, h * 0.995)
        ..quadraticBezierTo(w * 0.348, h * 0.874, w * 0.157, h * 0.85)
        ..quadraticBezierTo(w * 0.133, h * 0.655, w * 0.015, h * 0.5)
        ..quadraticBezierTo(w * 0.133, h * 0.345, w * 0.157, h * 0.15)
        ..quadraticBezierTo(w * 0.348, h * 0.126, w * 0.5, h * 0.005)
        ..close(),
    // Folha: ponta no topo e na base, barriga larga dos dois
    // lados como uma folha de oliveira.
    'folha' =>
      Path()
        ..moveTo(w * 0.5, h * 0.005)
        ..cubicTo(w * 0.85, h * 0.18, w * 0.97, h * 0.42, w * 0.9, h * 0.68)
        ..cubicTo(w * 0.82, h * 0.88, w * 0.66, h * 0.97, w * 0.5, h * 0.995)
        ..cubicTo(w * 0.34, h * 0.97, w * 0.18, h * 0.88, w * 0.1, h * 0.68)
        ..cubicTo(w * 0.03, h * 0.42, w * 0.15, h * 0.18, w * 0.5, h * 0.005)
        ..close(),
    _ =>
      Path()..addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(0, 0, w, h),
          topLeft: Radius.circular(w * 0.5),
          topRight: Radius.circular(w * 0.5),
          bottomLeft: Radius.circular(raioConcentrico(0.18)),
          bottomRight: Radius.circular(raioConcentrico(0.18)),
        ),
      ),
  };
  return caminho.shift(rect.topLeft);
}

class _RecorteFormato extends CustomClipper<Path> {
  const _RecorteFormato(this.formato, {this.inset = 0});
  final String formato;

  /// Quanto o retrato está insetado pelo resplendor, para o
  /// recorte sair concêntrico com o formato de fora.
  final double inset;

  @override
  Path getClip(Size size) =>
      caminhoFormatoAvatar(formato, Offset.zero & size, inset: inset);

  @override
  bool shouldReclip(_RecorteFormato old) =>
      old.formato != formato || old.inset != inset;
}

/// Brilho da cor escolhida, sombra e resplendor em degradê
/// (quando houver), tudo no formato do retrato.
class _ResplendorAvatarPainter extends CustomPainter {
  _ResplendorAvatarPainter(this.formato, this.resplendor, this.cor);
  final String formato;
  final String resplendor;
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final caminho = caminhoFormatoAvatar(formato, Offset.zero & size);
    canvas.drawPath(
      caminho,
      Paint()
        ..color = cor.withValues(alpha: .55)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * 0.11),
    );
    canvas.drawPath(
      caminho.shift(const Offset(0, 6)),
      Paint()
        ..color = const Color(0x66000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    final cores = coresResplendorAvatar[resplendor];
    if (cores != null) {
      canvas.drawPath(
        caminho,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: cores,
          ).createShader(Offset.zero & size),
      );
    }
  }

  @override
  bool shouldRepaint(_ResplendorAvatarPainter old) =>
      old.formato != formato || old.resplendor != resplendor || old.cor != cor;
}

class AvatarJogador extends StatelessWidget {
  const AvatarJogador({
    super.key,
    required this.estilo,
    this.tamanho = 64,
    this.animado = false,
  });

  final EstiloAvatar estilo;
  final double tamanho;
  final bool animado;

  @override
  Widget build(BuildContext context) {
    final cor = coresAvatar[estilo.cor.clamp(0, coresAvatar.length - 1)];
    // Com resplendor, o retrato encolhe um pouco e o degradê
    // aparece como faixa ao redor, no mesmo formato.
    final margem = estilo.resplendor == 'nenhum' ? 0.0 : tamanho * 0.055;
    final retrato = SizedBox(
      width: tamanho,
      height: tamanho,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _ResplendorAvatarPainter(
                estilo.formato,
                estilo.resplendor,
                cor,
              ),
            ),
          ),
          Positioned.fromRect(
            rect: Rect.fromLTWH(
              margem,
              margem,
              tamanho - margem * 2,
              tamanho - margem * 2,
            ),
            child: ClipPath(
              clipper: _RecorteFormato(estilo.formato, inset: margem),
              child: FutureBuilder<Uint8List>(
                future: _bytesAvatar(
                  caminhoAvatar(estilo.personagem, estilo.acessorio),
                ),
                builder: (context, snap) {
                  // Fundo escuro atrás: enquanto o retrato decodifica,
                  // não aparece o degradê sozinho.
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      // Fundo real da imagem: o degradê escolhido
                      // aparece através do sombreamento da folha
                      // ornamentada embutida na imagem tratada.
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors:
                                coresFundoImagemAvatar[estilo.fundoImagem] ??
                                coresFundoImagemAvatar['dourado']!,
                          ),
                        ),
                      ),
                      if (snap.hasData)
                        Image.memory(
                          snap.data!,
                          fit: BoxFit.cover,
                          filterQuality: FilterQuality.medium,
                          gaplessPlayback: true,
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          if (estilo.moldura != 'nenhuma')
            Positioned.fill(
              child: CustomPaint(
                painter: _MolduraPainter(estilo.moldura, cor, estilo.formato),
              ),
            ),
        ],
      ),
    );
    if (!animado) return retrato;
    // Camada própria: o movimento não repinta o vidro nem o fundo.
    return RepaintBoundary(
      child: _AvatarVivo(tamanho: tamanho, child: retrato),
    );
  }
}

/// Movimento vivo: respiração, flutuação, inclinação leve e
/// faíscas douradas orbitando devagar.
class _AvatarVivo extends StatefulWidget {
  const _AvatarVivo({required this.tamanho, required this.child});
  final double tamanho;
  final Widget child;

  @override
  State<_AvatarVivo> createState() => _AvatarVivoState();
}

class _AvatarVivoState extends State<_AvatarVivo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tamanho;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final fase = _c.value * math.pi * 2;
        final respira = 1 + 0.018 * math.sin(fase);
        return SizedBox(
          width: t,
          height: t,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Transform.translate(
                offset: Offset(0, -t * 0.022 * (0.5 + 0.5 * math.sin(fase))),
                child: Transform.rotate(
                  angle: 0.012 * math.sin(fase * 0.5),
                  child: Transform.scale(scale: respira, child: child),
                ),
              ),
              for (var i = 0; i < 5; i++) _faisca(fase, i, t),
            ],
          ),
        );
      },
      child: widget.child,
    );
  }

  Widget _faisca(double fase, int i, double t) {
    final ang = fase * 0.35 + i * math.pi * 2 / 5;
    final raio = t * (0.52 + 0.05 * math.sin(fase + i));
    final brilho = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(fase * 1.7 + i * 1.9));
    final lado = t * 0.045 * (0.7 + 0.6 * brilho);
    return Positioned(
      left: t / 2 + math.cos(ang) * raio - lado / 2,
      top: t / 2 + math.sin(ang) * raio * 0.92 - lado / 2,
      child: Icon(
        Icons.star,
        size: lado,
        color: ShemaColors.douradoClaro.withValues(alpha: brilho),
        shadows: const [Shadow(color: Color(0xAA000000), blurRadius: 4)],
      ),
    );
  }
}

/// Pontos sobre o perímetro do formato do retrato — a moldura
/// acompanha arco, círculo, quadrado, escudo ou gota.
List<Offset> _pontosFormato(String formato, Size size, int n) {
  final rect = (Offset.zero & size).deflate(size.width * 0.02);
  final metrica = caminhoFormatoAvatar(
    formato,
    rect,
    inset: size.width * 0.02,
  ).computeMetrics().first;
  return [
    for (var i = 0; i < n; i++)
      metrica.getTangentForOffset(metrica.length * i / n)!.position,
  ];
}

class _MolduraPainter extends CustomPainter {
  _MolduraPainter(this.moldura, this.cor, this.formato);
  final String moldura;
  final Color cor;
  final String formato;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final centro = Offset(size.width / 2, size.height / 2);
    final tinta = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2, w * 0.035);
    final rect = (Offset.zero & size).deflate(w * 0.02);
    switch (moldura) {
      case 'ouro':
      case 'arco':
        canvas.drawPath(
          caminhoFormatoAvatar(formato, rect, inset: w * 0.02),
          tinta,
        );
        if (moldura == 'arco') {
          canvas.drawPath(
            caminhoFormatoAvatar(
              formato,
              rect.deflate(w * 0.045),
              inset: w * 0.065,
            ),
            tinta..strokeWidth = math.max(1.2, w * 0.016),
          );
        }
      case 'contas':
        final conta = Paint()..color = cor;
        for (final p in _pontosFormato(formato, size, 30)) {
          canvas.drawCircle(p, w * 0.028, conta);
        }
      case 'raios':
        final raio = Paint()
          ..color = cor.withValues(alpha: .8)
          ..strokeWidth = math.max(2, w * 0.03)
          ..strokeCap = StrokeCap.round;
        for (final p in _pontosFormato(formato, size, 18)) {
          final dir = p - centro;
          final normal = dir / dir.distance;
          canvas.drawLine(p - normal * w * 0.035, p + normal * w * 0.035, raio);
        }
      case 'folhas':
      case 'estrelas':
      case 'chamas':
      case 'cruzes':
      case 'uvas':
      case 'trigo':
      case 'peixes':
      case 'lirios':
      case 'palmas':
      case 'ancoras':
      case 'rosas':
      case 'sinos':
      case 'colmeias':
      case 'calices':
      case 'candeias':
      case 'sementes':
      case 'ondas':
      case 'espigas':
      case 'vitrais':
      case 'rendas':
        final cheio = Paint()..color = cor;
        final pontos = _pontosFormato(formato, size, 16);
        for (final p in pontos) {
          final ang = math.atan2(p.dy - centro.dy, p.dx - centro.dx);
          canvas.save();
          canvas.translate(p.dx, p.dy);
          // Eixo local -y apontando para fora do retrato.
          canvas.rotate(ang + math.pi / 2);
          switch (moldura) {
            case 'folhas':
              canvas.drawOval(
                Rect.fromCenter(
                  center: Offset.zero,
                  width: w * 0.05,
                  height: w * 0.11,
                ),
                cheio,
              );
            case 'estrelas':
              canvas.drawCircle(Offset.zero, w * 0.032, cheio);
            case 'chamas':
              final s = w * 0.055;
              // Ponta curvada para o lado: chama, não pétala.
              canvas.drawPath(
                Path()
                  ..moveTo(s * 0.3, -s)
                  ..cubicTo(s * 0.85, -s * 0.25, s * 0.6, s * 0.55, 0, s * 0.85)
                  ..cubicTo(
                    -s * 0.65,
                    s * 0.55,
                    -s * 0.7,
                    -s * 0.1,
                    -s * 0.25,
                    -s * 0.55,
                  )
                  ..cubicTo(
                    -s * 0.05,
                    -s * 0.35,
                    s * 0.1,
                    -s * 0.6,
                    s * 0.3,
                    -s,
                  )
                  ..close(),
                cheio,
              );
            case 'cruzes':
              final traco = Paint()
                ..color = cor
                ..strokeWidth = math.max(1.6, w * 0.018)
                ..strokeCap = StrokeCap.round;
              canvas.drawLine(Offset(0, -w * 0.04), Offset(0, w * 0.04), traco);
              canvas.drawLine(
                Offset(-w * 0.028, -w * 0.014),
                Offset(w * 0.028, -w * 0.014),
                traco,
              );
            case 'uvas':
              for (final d in const [
                Offset(0, -0.028),
                Offset(-0.03, 0.008),
                Offset(0.03, 0.008),
                Offset(0, 0.042),
              ]) {
                canvas.drawCircle(d * w, w * 0.021, cheio);
              }
            case 'peixes':
              // Ichthys: dois arcos se cruzando, rabo à esquerda.
              final peixe = Paint()
                ..color = cor
                ..style = PaintingStyle.stroke
                ..strokeWidth = math.max(1.6, w * 0.018)
                ..strokeCap = StrokeCap.round;
              final s = w * 0.05;
              canvas.drawPath(
                Path()
                  ..moveTo(-s, 0)
                  ..quadraticBezierTo(0, -s * 0.95, s, 0)
                  ..quadraticBezierTo(0, s * 0.95, -s, 0),
                peixe,
              );
              canvas.drawLine(
                Offset(-s, 0),
                Offset(-s * 1.45, -s * 0.55),
                peixe,
              );
              canvas.drawLine(
                Offset(-s, 0),
                Offset(-s * 1.45, s * 0.55),
                peixe,
              );
              canvas.drawCircle(Offset(s * 0.55, -s * 0.12), w * 0.012, cheio);
            case 'lirios':
              // Três pétalas: a central ereta, as laterais abertas.
              for (final giro in const [-0.7, 0.0, 0.7]) {
                canvas.save();
                canvas.rotate(giro);
                canvas.drawOval(
                  Rect.fromCenter(
                    center: Offset(0, -w * 0.032),
                    width: w * 0.03,
                    height: w * 0.075,
                  ),
                  cheio,
                );
                canvas.restore();
              }
              canvas.drawCircle(Offset(0, w * 0.012), w * 0.016, cheio);
            case 'palmas':
              // Três ramos de palmeira abrindo em leque.
              // Um ramo de palmeira por ponto: haste curvada
              // com folíolos longos dos dois lados.
              final ramo = Paint()
                ..color = cor
                ..style = PaintingStyle.stroke
                ..strokeWidth = math.max(1.2, w * 0.011)
                ..strokeCap = StrokeCap.round;
              canvas.drawPath(
                Path()
                  ..moveTo(0, w * 0.055)
                  ..quadraticBezierTo(w * 0.02, -w * 0.01, 0, -w * 0.07),
                ramo,
              );
              for (var i = 0; i < 6; i++) {
                final t = i / 5;
                final y = w * (0.035 - t * 0.09);
                final comp = w * (0.016 + 0.026 * (1 - (t - 0.4).abs()));
                canvas.drawLine(
                  Offset(w * 0.008 * (1 - t), y),
                  Offset(-comp, y - comp * 0.5),
                  ramo,
                );
                canvas.drawLine(
                  Offset(w * 0.008 * (1 - t), y),
                  Offset(comp, y - comp * 0.5),
                  ramo,
                );
              }
            case 'ancoras':
              // Âncora: argola, haste, travessão e braços curvos.
              final ferro = Paint()
                ..color = cor
                ..style = PaintingStyle.stroke
                ..strokeWidth = math.max(1.6, w * 0.018)
                ..strokeCap = StrokeCap.round;
              canvas.drawCircle(Offset(0, -w * 0.038), w * 0.014, ferro);
              canvas.drawLine(
                Offset(0, -w * 0.024),
                Offset(0, w * 0.045),
                ferro,
              );
              canvas.drawLine(
                Offset(-w * 0.03, -w * 0.008),
                Offset(w * 0.03, -w * 0.008),
                ferro,
              );
              canvas.drawPath(
                Path()
                  ..moveTo(-w * 0.042, w * 0.012)
                  ..quadraticBezierTo(-w * 0.042, w * 0.045, 0, w * 0.045)
                  ..quadraticBezierTo(
                    w * 0.042,
                    w * 0.045,
                    w * 0.042,
                    w * 0.012,
                  ),
                ferro,
              );
              canvas.drawLine(
                Offset(-w * 0.042, w * 0.012),
                Offset(-w * 0.028, w * 0.004),
                ferro,
              );
              canvas.drawLine(
                Offset(w * 0.042, w * 0.012),
                Offset(w * 0.028, w * 0.004),
                ferro,
              );
            case 'rosas':
              // Rosa: espiral de pétalas com duas folhinhas.
              for (var i = 0; i < 5; i++) {
                final ang = i * math.pi * 2 / 5;
                canvas.drawCircle(
                  Offset(math.cos(ang) * w * 0.026, math.sin(ang) * w * 0.026),
                  w * 0.024,
                  cheio,
                );
              }
              canvas.drawCircle(Offset.zero, w * 0.02, cheio);
              for (final lado in [-1.0, 1.0]) {
                canvas.save();
                canvas.translate(lado * w * 0.04, w * 0.045);
                canvas.rotate(lado * 0.8);
                canvas.drawOval(
                  Rect.fromCenter(
                    center: Offset.zero,
                    width: w * 0.024,
                    height: w * 0.055,
                  ),
                  cheio,
                );
                canvas.restore();
              }
            case 'sinos':
              // Sino: argola, corpo aberto e badalo.
              final sino = Paint()
                ..color = cor
                ..style = PaintingStyle.stroke
                ..strokeWidth = math.max(1.6, w * 0.018)
                ..strokeCap = StrokeCap.round;
              canvas.drawCircle(Offset(0, -w * 0.045), w * 0.013, sino);
              canvas.drawPath(
                Path()
                  ..moveTo(0, -w * 0.032)
                  ..cubicTo(
                    w * 0.032,
                    -w * 0.032,
                    w * 0.036,
                    -w * 0.005,
                    w * 0.04,
                    w * 0.02,
                  )
                  ..lineTo(w * 0.052, w * 0.038)
                  ..lineTo(-w * 0.052, w * 0.038)
                  ..lineTo(-w * 0.04, w * 0.02)
                  ..cubicTo(
                    -w * 0.036,
                    -w * 0.005,
                    -w * 0.032,
                    -w * 0.032,
                    0,
                    -w * 0.032,
                  ),
                sino,
              );
              canvas.drawCircle(Offset(0, w * 0.052), w * 0.014, cheio);
            case 'colmeias':
              // Favo: hexágono com ponto de mel no centro.
              final favo = Paint()
                ..color = cor
                ..style = PaintingStyle.stroke
                ..strokeWidth = math.max(1.6, w * 0.018)
                ..strokeJoin = StrokeJoin.round;
              final r = w * 0.045;
              final hex = Path();
              for (var i = 0; i < 6; i++) {
                final a = math.pi / 6 + i * math.pi / 3;
                final pt = Offset(math.cos(a) * r, math.sin(a) * r);
                if (i == 0) {
                  hex.moveTo(pt.dx, pt.dy);
                } else {
                  hex.lineTo(pt.dx, pt.dy);
                }
              }
              hex.close();
              canvas.drawPath(hex, favo);
              canvas.drawCircle(Offset.zero, w * 0.014, cheio);
            case 'calices':
              // Cálice: copa, haste com nó e pé.
              final calice = Paint()
                ..color = cor
                ..style = PaintingStyle.stroke
                ..strokeWidth = math.max(1.6, w * 0.018)
                ..strokeCap = StrokeCap.round;
              canvas.drawPath(
                Path()
                  ..moveTo(-w * 0.042, -w * 0.045)
                  ..lineTo(w * 0.042, -w * 0.045)
                  ..cubicTo(
                    w * 0.04,
                    -w * 0.005,
                    w * 0.02,
                    w * 0.012,
                    0,
                    w * 0.012,
                  )
                  ..cubicTo(
                    -w * 0.02,
                    w * 0.012,
                    -w * 0.04,
                    -w * 0.005,
                    -w * 0.042,
                    -w * 0.045,
                  ),
                calice,
              );
              canvas.drawLine(
                Offset(0, w * 0.012),
                Offset(0, w * 0.04),
                calice,
              );
              canvas.drawCircle(Offset(0, w * 0.026), w * 0.011, cheio);
              canvas.drawLine(
                Offset(-w * 0.032, w * 0.05),
                Offset(w * 0.032, w * 0.05),
                calice,
              );
            case 'candeias':
              // Candeia: tigela de barro com chama acesa.
              final barro = Paint()
                ..color = cor
                ..style = PaintingStyle.stroke
                ..strokeWidth = math.max(1.6, w * 0.018)
                ..strokeCap = StrokeCap.round;
              canvas.drawPath(
                Path()
                  ..moveTo(-w * 0.05, w * 0.005)
                  ..quadraticBezierTo(0, w * 0.055, w * 0.05, w * 0.005)
                  ..lineTo(w * 0.062, -w * 0.012),
                barro,
              );
              final s = w * 0.04;
              canvas.drawPath(
                Path()
                  ..moveTo(s * 0.25, -s * 1.5)
                  ..cubicTo(s * 0.8, -s * 0.7, s * 0.55, -s * 0.1, 0, 0)
                  ..cubicTo(
                    -s * 0.6,
                    -s * 0.1,
                    -s * 0.65,
                    -s * 0.65,
                    -s * 0.2,
                    -s * 1.05,
                  )
                  ..cubicTo(
                    -s * 0.02,
                    -s * 0.85,
                    s * 0.08,
                    -s * 1.15,
                    s * 0.25,
                    -s * 1.5,
                  )
                  ..close(),
                cheio,
              );
            case 'sementes':
              // Semente: grão oval com brotinho de duas folhas.
              canvas.save();
              canvas.rotate(0.5);
              canvas.drawOval(
                Rect.fromCenter(
                  center: Offset(0, w * 0.018),
                  width: w * 0.045,
                  height: w * 0.07,
                ),
                cheio,
              );
              canvas.restore();
              for (final lado in [-1.0, 1.0]) {
                canvas.save();
                canvas.translate(lado * w * 0.02, -w * 0.035);
                canvas.rotate(lado * 0.9);
                canvas.drawOval(
                  Rect.fromCenter(
                    center: Offset(0, -w * 0.02),
                    width: w * 0.026,
                    height: w * 0.055,
                  ),
                  cheio,
                );
                canvas.restore();
              }
            case 'ondas':
              // Onda: duas cristas curvas empilhadas, como o
              // mar em gravura antiga.
              final onda = Paint()
                ..color = cor
                ..style = PaintingStyle.stroke
                ..strokeWidth = math.max(1.6, w * 0.02)
                ..strokeCap = StrokeCap.round;
              for (final dy in [-0.02, 0.022]) {
                canvas.drawPath(
                  Path()
                    ..moveTo(-w * 0.055, w * dy)
                    ..quadraticBezierTo(-w * 0.028, w * (dy - 0.035), 0, w * dy)
                    ..quadraticBezierTo(
                      w * 0.028,
                      w * (dy + 0.035),
                      w * 0.055,
                      w * dy,
                    ),
                  onda,
                );
              }
            case 'espigas':
              // Espiga: três pares de grãos finos subindo a
              // haste, com aristas delicadas no topo.
              final haste = Paint()
                ..color = cor
                ..strokeWidth = math.max(1.2, w * 0.011)
                ..strokeCap = StrokeCap.round;
              canvas.drawLine(Offset(0, w * 0.05), Offset(0, -w * 0.04), haste);
              for (var i = 0; i < 3; i++) {
                final y = w * (0.028 - i * 0.028);
                for (final lado in [-1.0, 1.0]) {
                  canvas.save();
                  canvas.translate(lado * w * 0.008, y);
                  canvas.rotate(lado * 0.5);
                  canvas.drawOval(
                    Rect.fromCenter(
                      center: Offset(0, -w * 0.016),
                      width: w * 0.017,
                      height: w * 0.04,
                    ),
                    cheio,
                  );
                  canvas.restore();
                }
              }
              canvas.drawOval(
                Rect.fromCenter(
                  center: Offset(0, -w * 0.05),
                  width: w * 0.017,
                  height: w * 0.04,
                ),
                cheio,
              );
              for (final lado in [-1.0, 1.0]) {
                canvas.drawLine(
                  Offset(0, -w * 0.045),
                  Offset(lado * w * 0.02, -w * 0.07),
                  haste,
                );
              }
            case 'vitrais':
              // Vitral: losango de vidro colorido com chumbo
              // no meio, como os das janelas das igrejas.
              final s = w * 0.05;
              canvas.drawPath(
                Path()
                  ..moveTo(0, -s * 1.25)
                  ..lineTo(s * 0.72, 0)
                  ..lineTo(0, s * 1.25)
                  ..lineTo(-s * 0.72, 0)
                  ..close(),
                cheio,
              );
              final chumbo = Paint()
                ..color = const Color(0xFF2A2118)
                ..strokeWidth = math.max(1.2, w * 0.01);
              canvas.drawLine(
                Offset(0, -s * 1.25),
                Offset(0, s * 1.25),
                chumbo,
              );
              canvas.drawLine(
                Offset(-s * 0.72, 0),
                Offset(s * 0.72, 0),
                chumbo,
              );
            case 'rendas':
              // Renda: bico semicircular com furinhos, como a
              // borda da renda de bilro.
              final s = w * 0.052;
              canvas.drawPath(
                Path()
                  ..moveTo(-s, s * 0.55)
                  ..arcToPoint(
                    Offset(s, s * 0.55),
                    radius: Radius.circular(s),
                    clockwise: false,
                  )
                  ..close(),
                cheio,
              );
              final furo = Paint()..color = const Color(0xFF17171A);
              for (final dx in [-0.55, 0.0, 0.55]) {
                canvas.drawCircle(Offset(s * dx, s * 0.18), w * 0.008, furo);
              }
            case 'trigo':
              final haste = Paint()
                ..color = cor
                ..strokeWidth = math.max(1.4, w * 0.014)
                ..strokeCap = StrokeCap.round;
              canvas.drawLine(
                Offset(0, w * 0.055),
                Offset(0, -w * 0.05),
                haste,
              );
              for (final lado in [-1.0, 1.0]) {
                for (var i = 0; i < 3; i++) {
                  canvas.save();
                  canvas.translate(0, w * (0.02 - i * 0.03));
                  canvas.rotate(lado * 0.65);
                  canvas.drawOval(
                    Rect.fromCenter(
                      center: Offset(0, -w * 0.026),
                      width: w * 0.026,
                      height: w * 0.055,
                    ),
                    cheio,
                  );
                  canvas.restore();
                }
              }
          }
          canvas.restore();
        }
    }
  }

  @override
  bool shouldRepaint(_MolduraPainter old) =>
      old.moldura != moldura || old.cor != cor || old.formato != formato;
}
