/// Arte pronta do roteiro da celebração, na ordem certinha, para
/// baixar, partilhar no WhatsApp e mostrar por QR ao grupo — sem
/// precisar digitar nada. O QR carrega os dados do roteiro
/// (compactados); quem escaneia no Dabar recebe a arte pronta, sem
/// servidor.
///
/// Revisão do Cainã: a arte é só o essencial — título
/// "Celebração 01/01" com a data real, o tema e os cards menores,
/// cada um com a função escrita e o nome na frente ("Monição
/// ambiental: Maria"), na cor do canto quando é canto. Sem marca
/// do app, sem tempo litúrgico e sem ícones. O painel Montar arte
/// deixa escolher estilo, cores, colunas e cantos dos cards.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cantos_caminho.dart';
import 'models.dart';
import 'theme.dart';

/// Uma linha do roteiro: a função e quem faz / o que é.
///
/// Na arte vai a função escrita com o nome na frente, pelo
/// [rotulo]: "Monição ambiental: Maria".
class LinhaRoteiro {
  const LinhaRoteiro(
    this.titulo, [
    this.detalhe = '',
    this.categoria = '',
    this.corCanto = '',
    this.texto = '',
  ]);
  final String titulo;
  final String detalhe;
  final String categoria;
  final String corCanto;

  /// Texto dos versículos escolhidos, quando é leitura.
  final String texto;

  /// "Função: nome" — ou só a função, quando ainda não há nome.
  String get rotulo {
    if (detalhe.isEmpty || titulo.contains(detalhe)) return titulo;
    return '$titulo: $detalhe';
  }

  Map<String, dynamic> toJson() => {
    't': titulo,
    if (detalhe.isNotEmpty) 'd': detalhe,
    if (categoria.isNotEmpty) 'c': categoria,
    if (corCanto.isNotEmpty) 'cor': corCanto,
    if (texto.isNotEmpty) 'txt': texto,
  };
  static LinhaRoteiro fromJson(Map<String, dynamic> j) => LinhaRoteiro(
    j['t'] as String? ?? '',
    j['d'] as String? ?? '',
    j['c'] as String? ?? '',
    j['cor'] as String? ?? '',
    j['txt'] as String? ?? '',
  );
}

class RoteiroCelebracao {
  const RoteiroCelebracao({
    required this.titulo,
    required this.tema,
    required this.dataHora,
    required this.linhas,
  });

  final String titulo;
  final String tema;
  final DateTime? dataHora;
  final List<LinhaRoteiro> linhas;

  /// Título da arte: "Celebração 01/01", com a data real da
  /// celebração. Sem data marcada, só "Celebração".
  String get tituloArte {
    final d = dataHora;
    if (d == null) return 'Celebração';
    String dois(int n) => n.toString().padLeft(2, '0');
    return 'Celebração ${dois(d.day)}/${dois(d.month)}';
  }

  Map<String, dynamic> toJson() => {
    'titulo': titulo,
    'tema': tema,
    'data': dataHora?.toIso8601String(),
    'linhas': [for (final l in linhas) l.toJson()],
  };

  static RoteiroCelebracao fromJson(Map<String, dynamic> j) =>
      RoteiroCelebracao(
        titulo: j['titulo'] as String? ?? 'Celebração',
        tema: j['tema'] as String? ?? '',
        dataHora: DateTime.tryParse(j['data'] as String? ?? ''),
        linhas: [
          for (final l in (j['linhas'] as List? ?? []))
            LinhaRoteiro.fromJson((l as Map).cast<String, dynamic>()),
        ],
      );

  /// Texto puro do roteiro, para copiar ou QR de reserva: título
  /// com a data, tema e, por parte, a função com o nome na frente.
  String get texto {
    final b = StringBuffer()..writeln(tituloArte);
    if (tema.isNotEmpty) b.writeln('Tema: $tema');
    b.writeln();
    for (var i = 0; i < linhas.length; i++) {
      final l = linhas[i];
      b.writeln('${i + 1}. ${l.rotulo}');
    }
    return b.toString().trim();
  }
}

String _quem(PartePreparacao p) => p.responsavel.isEmpty ? '' : p.responsavel;

/// Monta o roteiro na ordem em que acontece, agrupando cada leitura:
/// monição e quem faz, quem lê e qual leitura, canto de resposta e,
/// no temão, a monição do canto de resposta.
RoteiroCelebracao roteiroDaCelebracao(
  Preparacao preparacao,
  CelebracaoPreparacao celebracao,
) {
  final linhas = <LinhaRoteiro>[];
  if (celebracao.tipo == 'questionario') {
    for (var i = 0; i < preparacao.perguntas.length; i++) {
      final pergunta = preparacao.perguntas[i].trim();
      linhas.add(
        LinhaRoteiro(
          '${i + 1}ª pergunta',
          pergunta.isEmpty ? 'a definir' : pergunta,
        ),
      );
    }
    for (final parte in celebracao.partes) {
      final grupo = preparacao.gruposQuestionario[parte.responsavel] ?? '';
      linhas.add(
        LinhaRoteiro(
          parte.nome,
          [
            if (_quem(parte).isNotEmpty) _quem(parte),
            if (grupo.isNotEmpty) grupo,
          ].join(' · '),
        ),
      );
    }
  } else if (celebracao.tipo == 'catequeses') {
    for (final parte in celebracao.partes) {
      linhas.add(LinhaRoteiro(parte.nome, _quem(parte), parte.categoria));
    }
  } else {
    for (final parte in celebracao.partes) {
      final detalhe = switch (parte.categoria) {
        'canto' || 'canto-resposta' => [
          if (parte.canto.isNotEmpty) parte.canto,
          if (_quem(parte).isNotEmpty) _quem(parte),
        ].join(' · '),
        'leitura' || 'salmo' || 'evangelho' => [
          if (parte.referencia.isNotEmpty) parte.referencia,
          if (_quem(parte).isNotEmpty)
            _quem(parte)
          else if (parte.categoria == 'evangelho' &&
              preparacao.responsavelComunidade.isNotEmpty)
            preparacao.responsavelComunidade,
        ].join(' · '),
        _ => _quem(parte),
      };
      linhas.add(
        LinhaRoteiro(
          parte.categoria == 'evangelho' ? 'Evangelho' : parte.nome,
          detalhe,
          parte.categoria,
          cantoDoCatalogo(parte.canto)?.cor ?? '',
          parte.textoLeitura,
        ),
      );
    }
  }
  return RoteiroCelebracao(
    titulo: celebracao.titulo,
    tema: preparacao.tema.isEmpty ? preparacao.nome : preparacao.tema,
    dataHora: celebracao.dataHora,
    linhas: linhas,
  );
}

/// Um estilo pronto da arte do roteiro, para escolher no painel
/// Montar arte: cores, colunas e cantos dos cards.
class EstiloArte {
  const EstiloArte({
    required this.nome,
    required this.acento,
    required this.fundo,
    required this.texto,
    this.colunas = 2,
    this.raio = 18,
    this.claro = false,
  });
  final String nome;
  final Color acento;
  final Color fundo;
  final Color texto;
  final int colunas;
  final double raio;
  final bool claro;
}

const estilosArte = <EstiloArte>[
  EstiloArte(
    nome: 'Dourado',
    acento: ShemaColors.dourado,
    fundo: ShemaColors.noite,
    texto: ShemaColors.marfim,
  ),
  EstiloArte(
    nome: 'Oliva',
    acento: ShemaColors.oliva,
    fundo: Color(0xFF101A0C),
    texto: ShemaColors.marfim,
  ),
  EstiloArte(
    nome: 'Vinho',
    acento: ShemaColors.vinho,
    fundo: Color(0xFF1E0D16),
    texto: ShemaColors.marfim,
  ),
  EstiloArte(
    nome: 'Azul',
    acento: ShemaColors.azul,
    fundo: Color(0xFF0A1624),
    texto: ShemaColors.marfim,
  ),
  EstiloArte(
    nome: 'Marfim',
    acento: ShemaColors.terracota,
    fundo: Color(0xFFFFF3DC),
    texto: ShemaColors.tinta,
    claro: true,
  ),
  EstiloArte(
    nome: 'Lista',
    acento: ShemaColors.dourado,
    fundo: ShemaColors.noite,
    texto: ShemaColors.marfim,
    colunas: 1,
    raio: 12,
  ),
];

/// Divide as linhas em duas páginas o mais equilibrado possível,
/// preferindo cortar no começo de um bloquinho (monição, canto de
/// entrada) perto da metade, para não separar leitura do seu canto
/// de resposta.
List<List<LinhaRoteiro>> dividirLinhasRoteiro(List<LinhaRoteiro> linhas) {
  if (linhas.length < 2) return [linhas];
  final alvo = (linhas.length + 1) ~/ 2;
  var corte = alvo;
  var melhorDistancia = 1 << 30;
  for (var i = 2; i < linhas.length - 1; i++) {
    final titulo = linhas[i].titulo;
    final comecoDeBloco =
        titulo.startsWith('Monição') || titulo.startsWith('Canto de entrada');
    if (!comecoDeBloco) continue;
    final distancia = (i - alvo).abs();
    if (distancia < melhorDistancia) {
      melhorDistancia = distancia;
      corte = i;
    }
  }
  return [linhas.sublist(0, corte), linhas.sublist(corte)];
}

const _prefixoQr = 'SHEMA1:';

/// QR com os dados do roteiro, sem servidor. Null se ficar grande
/// demais para um QR legível — aí vale baixar/partilhar a arte.
String? codificarRoteiroQr(RoteiroCelebracao roteiro) {
  final bytes = gzip.encode(utf8.encode(jsonEncode(roteiro.toJson())));
  final dados = '$_prefixoQr${base64Url.encode(bytes)}';
  return dados.length <= 1800 ? dados : null;
}

RoteiroCelebracao? decodificarRoteiroQr(String texto) {
  if (!texto.startsWith(_prefixoQr)) return null;
  try {
    final bytes = gzip.decode(
      base64Url.decode(texto.substring(_prefixoQr.length)),
    );
    return RoteiroCelebracao.fromJson(
      (jsonDecode(utf8.decode(bytes)) as Map).cast<String, dynamic>(),
    );
  } catch (_) {
    return null;
  }
}

const _canalPartilha = MethodChannel('br.com.cainalo.shema/partilha');

Future<bool> partilharImagemArte(String caminho, String texto) async {
  try {
    return await _canalPartilha.invokeMethod<bool>('partilharImagem', {
          'caminho': caminho,
          'texto': texto,
        }) ??
        false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}

Future<bool> salvarImagemArte(Uint8List png, String nome) async {
  try {
    return await _canalPartilha.invokeMethod<bool>('salvarImagem', {
          'bytes': png,
          'nome': nome,
        }) ??
        false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}

/// A arte em si: título "Celebração 01/01" com a data real, o tema
/// e os cards menores com a função e o nome na frente, cabendo
/// inteiros na tela e na imagem partilhada, sem corte. Estilo,
/// colunas e cantos vêm do painel Montar arte.
class ArteRoteiro extends StatelessWidget {
  const ArteRoteiro({
    super.key,
    required this.roteiro,
    this.agora,
    this.paginas = 1,
    this.pagina = 0,
    this.estilo = const EstiloArte(
      nome: 'Dourado',
      acento: ShemaColors.dourado,
      fundo: ShemaColors.noite,
      texto: ShemaColors.marfim,
    ),
    this.colunas,
    this.raio,
  });

  final RoteiroCelebracao roteiro;
  final DateTime? agora;

  /// 1 ou 2 páginas; [pagina] é qual delas esta arte mostra.
  final int paginas;
  final int pagina;
  final EstiloArte estilo;
  final int? colunas;
  final double? raio;

  Widget _card(
    int indice,
    LinhaRoteiro linha, {
    required double larguraCard,
    required double alturaCard,
    required double fonte,
    required double medalhao,
  }) {
    final temCorCanto = linha.corCanto.isNotEmpty;
    final larguraTexto = (larguraCard - 18 - medalhao - 7).clamp(40.0, 900.0);
    return SizedBox(
      height: alturaCard,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 9,
          vertical: alturaCard < 38 ? 3 : 6,
        ),
        decoration: decoracaoVidro(
          cor: temCorCanto
              ? Color(corFundoCanto(linha.corCanto))
              : estilo.claro
              ? Colors.white
              : Color.lerp(estilo.fundo, estilo.acento, 0.18)!,
          raio: BorderRadius.circular(raio ?? estilo.raio),
          alphaTopo: temCorCanto ? 0.97 : 0.92,
          alphaBase: temCorCanto ? 0.92 : 0.80,
          elevacao: 0.7,
        ),
        child: Row(
          children: [
            Container(
              width: medalhao,
              height: medalhao,
              decoration: decoracaoVidro(
                cor: estilo.acento,
                raio: BorderRadius.circular(999),
                alphaTopo: 0.98,
                alphaBase: 0.90,
                elevacao: 0.5,
              ),
              child: Center(
                child: Text(
                  '${indice + 1}',
                  style: TextStyle(
                    fontSize: medalhao * 0.48,
                    fontWeight: FontWeight.w900,
                    color: ShemaColors.tinta,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: larguraTexto,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        linha.titulo,
                        maxLines: 2,
                        style: TextStyle(
                          fontSize: (fonte * 0.62).clamp(7.5, 10.0),
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                          height: 1.1,
                          color: temCorCanto
                              ? ShemaColors.tinta.withValues(alpha: .72)
                              : estilo.claro
                              ? estilo.acento
                              : Color.lerp(estilo.acento, Colors.white, 0.3),
                        ),
                      ),
                      if (linha.detalhe.isNotEmpty &&
                          !linha.titulo.contains(linha.detalhe))
                        Text(
                          linha.detalhe,
                          maxLines: 5,
                          style: TextStyle(
                            fontSize: fonte,
                            fontWeight: FontWeight.w800,
                            height: 1.12,
                            color: temCorCanto
                                ? ShemaColors.tinta
                                : estilo.texto,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final divididas = paginas == 2
        ? dividirLinhasRoteiro(roteiro.linhas)
        : [roteiro.linhas];
    final paginaAtual = pagina.clamp(0, divididas.length - 1);
    final linhas = divididas[paginaAtual];
    final deslocamento = divididas
        .take(paginaAtual)
        .fold(0, (soma, l) => soma + l.length);
    final nColunas = (colunas ?? estilo.colunas).clamp(1, 2);
    return LayoutBuilder(
      builder: (context, limites) {
        final largura = limites.hasBoundedWidth ? limites.maxWidth : 390.0;
        final altura = limites.hasBoundedHeight ? limites.maxHeight : 700.0;
        final n = linhas.length;
        final fileiras = n == 0 ? 0 : (n + nColunas - 1) ~/ nColunas;
        final temTema = roteiro.tema.isNotEmpty;
        final cabecalho = temTema
            ? (altura * 0.12).clamp(26.0, 78.0)
            : (altura * 0.07).clamp(24.0, 48.0);
        final respiro = altura < 560 ? 4.0 : 6.0;
        final respiroCabecalho = altura < 560 ? 4.0 : 8.0;
        // Cards menores: altura exata para caber tudo sem corte,
        // com teto baixo para não esticar quando há poucas partes.
        final alturaCard = fileiras == 0
            ? 0.0
            : ((altura -
                          24 -
                          cabecalho -
                          respiroCabecalho -
                          respiro * (fileiras - 1) -
                          1) /
                      fileiras)
                  .clamp(10.0, nColunas == 1 ? 54.0 : 84.0);
        final larguraCard =
            (largura - 24 - respiro * (nColunas - 1)) / nColunas;
        final fonte = (alturaCard * 0.22).clamp(9.5, 14.5);
        final medalhao = (alturaCard * 0.38).clamp(14.0, 27.0);
        return ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // O fundo bonito de sempre (caverna suave) nos estilos
              // escuros; no claro, só o marfim.
              if (!estilo.claro) const FundoShema(child: SizedBox.expand()),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: estilo.claro
                        ? [estilo.fundo, estilo.fundo]
                        : [
                            estilo.fundo.withValues(alpha: 0.42),
                            estilo.fundo.withValues(alpha: 0.82),
                          ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: cabecalho,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                paginas == 2
                                    ? '${roteiro.tituloArte} · ${paginaAtual + 1}/2'
                                    : roteiro.tituloArte,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                style: estiloTitulo(
                                  (largura * 0.078).clamp(24.0, 34.0),
                                  cor: estilo.texto,
                                ),
                              ),
                            ),
                            if (temTema) ...[
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  roteiro.tema,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: estilo.claro
                                        ? estilo.acento
                                        : Color.lerp(
                                            estilo.acento,
                                            Colors.white,
                                            0.35,
                                          ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: respiroCabecalho),
                    const Spacer(),
                    for (var f = 0; f < fileiras; f++) ...[
                      Row(
                        children: [
                          for (var c = 0; c < nColunas; c++) ...[
                            if (c > 0) SizedBox(width: respiro),
                            if (f * nColunas + c < n)
                              Expanded(
                                child: _card(
                                  deslocamento + f * nColunas + c,
                                  linhas[f * nColunas + c],
                                  larguraCard:
                                      nColunas == 2 && f * nColunas + 1 >= n
                                      ? largura - 24
                                      : larguraCard,
                                  alturaCard: alturaCard,
                                  fonte: fonte,
                                  medalhao: medalhao,
                                ),
                              )
                            else
                              const Expanded(child: SizedBox.shrink()),
                          ],
                        ],
                      ),
                      if (f < fileiras - 1) SizedBox(height: respiro),
                    ],
                    const Spacer(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Página da arte: Baixar arte, Partilhar e Mostrar QR, botões grandes.
class ArteRoteiroScreen extends StatefulWidget {
  const ArteRoteiroScreen({super.key, required this.roteiro, this.agora});

  final RoteiroCelebracao roteiro;
  final DateTime? agora;

  @override
  State<ArteRoteiroScreen> createState() => _ArteRoteiroScreenState();
}

class _ArteRoteiroScreenState extends State<ArteRoteiroScreen> {
  final _chavesArte = [GlobalKey(), GlobalKey()];
  final _controlePaginas = PageController();
  bool _ocupado = false;
  EstiloArte _estilo = estilosArte.first;
  int? _colunas;
  double? _raio;
  int _paginas = 1;
  int _pagina = 0;
  bool _painelAberto = false;

  @override
  void initState() {
    super.initState();
    _carregarEstilo();
  }

  Future<void> _carregarEstilo() async {
    final SharedPreferences prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (_) {
      return;
    }
    if (!mounted) return;
    setState(() {
      final nome = prefs.getString('shema_arte_estilo');
      _estilo = estilosArte.firstWhere(
        (e) => e.nome == nome,
        orElse: () => estilosArte.first,
      );
      _colunas = prefs.getInt('shema_arte_colunas');
      _raio = prefs.getDouble('shema_arte_raio');
      _paginas = prefs.getInt('shema_arte_paginas') == 2 ? 2 : 1;
    });
  }

  Future<void> _guardarEstilo() async {
    final SharedPreferences prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (_) {
      return;
    }
    await prefs.setString('shema_arte_estilo', _estilo.nome);
    if (_colunas == null) {
      await prefs.remove('shema_arte_colunas');
    } else {
      await prefs.setInt('shema_arte_colunas', _colunas!);
    }
    if (_raio == null) {
      await prefs.remove('shema_arte_raio');
    } else {
      await prefs.setDouble('shema_arte_raio', _raio!);
    }
    await prefs.setInt('shema_arte_paginas', _paginas);
  }

  void _escolherEstilo(EstiloArte estilo) {
    setState(() {
      _estilo = estilo;
      _colunas = null;
      _raio = null;
    });
    _guardarEstilo();
  }

  Widget _opcao(String texto, bool selecionada, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 42,
          alignment: Alignment.center,
          decoration: decoracaoVidro(
            cor: selecionada ? ShemaColors.dourado : ShemaColors.superficieAlta,
            raio: BorderRadius.circular(999),
            alphaTopo: .95,
            alphaBase: .85,
            elevacao: .6,
          ),
          child: Text(
            texto,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: selecionada ? ShemaColors.tinta : ShemaColors.marfim,
            ),
          ),
        ),
      ),
    );
  }

  /// Painel Montar arte: estilos prontos com prévia das cores,
  /// colunas e cantos dos cards. A arte muda na hora, atrás dele.
  Widget _painelMontarArte() {
    final colunas = _colunas ?? _estilo.colunas;
    final raio = _raio ?? _estilo.raio;
    return ShemaCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LayoutBuilder(
            builder: (context, limites) {
              final larguraMini = (limites.maxWidth - 16) / 3;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < estilosArte.length; i++)
                    SizedBox(
                      height: 72,
                      width: larguraMini,
                      child: Builder(
                        builder: (context) {
                          final estilo = estilosArte[i];
                          final selecionado = estilo.nome == _estilo.nome;
                          return GestureDetector(
                            onTap: () => _escolherEstilo(estilo),
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: estilo.fundo,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selecionado
                                      ? ShemaColors.dourado
                                      : Colors.white24,
                                  width: selecionado ? 2.5 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (
                                    var l = 0;
                                    l < (estilo.colunas == 1 ? 3 : 2);
                                    l++
                                  )
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Row(
                                        children: [
                                          for (
                                            var c = 0;
                                            c < estilo.colunas;
                                            c++
                                          ) ...[
                                            if (c > 0) const SizedBox(width: 4),
                                            Expanded(
                                              child: Container(
                                                height: 9,
                                                decoration: BoxDecoration(
                                                  color: Color.lerp(
                                                    estilo.fundo,
                                                    estilo.acento,
                                                    .45,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        estilo.raio / 3,
                                                      ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  const Spacer(),
                                  Text(
                                    estilo.nome,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      color: estilo.texto,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              _opcao('1 coluna', colunas == 1, () {
                setState(() => _colunas = 1);
                _guardarEstilo();
              }),
              const SizedBox(width: 8),
              _opcao('2 colunas', colunas == 2, () {
                setState(() => _colunas = 2);
                _guardarEstilo();
              }),
              const SizedBox(width: 8),
              _opcao('Quadrado', raio <= 8, () {
                setState(() => _raio = 6);
                _guardarEstilo();
              }),
              const SizedBox(width: 8),
              _opcao('Redondo', raio > 8, () {
                setState(() => _raio = 20);
                _guardarEstilo();
              }),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _opcao('1 parte', _paginas == 1, () {
                setState(() {
                  _paginas = 1;
                  _pagina = 0;
                });
                _guardarEstilo();
              }),
              const SizedBox(width: 8),
              _opcao('2 partes', _paginas == 2, () {
                setState(() => _paginas = 2);
                _guardarEstilo();
              }),
            ],
          ),
        ],
      ),
    );
  }

  Future<Uint8List?> _pngArte([int? pagina]) async {
    final fronteira =
        _chavesArte[pagina ?? _pagina].currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (fronteira == null) return null;
    final imagem = await fronteira.toImage(pixelRatio: 3);
    final dados = await imagem.toByteData(format: ui.ImageByteFormat.png);
    return dados?.buffer.asUint8List();
  }

  Future<String?> _arquivoArte() async {
    final png = await _pngArte();
    if (png == null) return null;
    final dir = await getApplicationDocumentsDirectory();
    final arquivo = File(
      '${dir.path}/roteiro_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await arquivo.writeAsBytes(png);
    return arquivo.path;
  }

  void _aviso(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _baixar() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    var ok = true;
    for (var pagina = 0; pagina < _paginas; pagina++) {
      if (_paginas == 2 && pagina != _pagina) {
        // A outra página precisa estar desenhada para virar imagem.
        await _controlePaginas.animateToPage(
          pagina,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
        await Future<void>.delayed(const Duration(milliseconds: 80));
      }
      final png = await _pngArte(pagina);
      ok =
          png != null &&
          await salvarImagemArte(
            png,
            _paginas == 2 ? 'roteiro-${pagina + 1}.png' : 'roteiro.png',
          ) &&
          ok;
    }
    if (mounted) setState(() => _ocupado = false);
    _aviso(
      ok
          ? (_paginas == 2
                ? 'As duas páginas salvas na galeria.'
                : 'Arte salva na galeria.')
          : 'Não consegui salvar a arte.',
    );
  }

  Future<void> _partilhar() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final caminho = await _arquivoArte();
    final ok =
        caminho != null &&
        await partilharImagemArte(caminho, widget.roteiro.texto);
    if (mounted) setState(() => _ocupado = false);
    if (!ok) _aviso('Não consegui abrir a partilha.');
  }

  void _mostrarQr() {
    final dados = codificarRoteiroQr(widget.roteiro);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _QrRoteiroScreen(roteiro: widget.roteiro, dados: dados),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final baixa = MediaQuery.sizeOf(context).height < 520;
    Widget arteDaPagina(int pagina) => RepaintBoundary(
      key: _chavesArte[pagina],
      child: ArteRoteiro(
        roteiro: widget.roteiro,
        agora: widget.agora,
        paginas: _paginas,
        pagina: pagina,
        estilo: _estilo,
        colunas: _colunas,
        raio: _raio,
      ),
    );
    final arte = _paginas == 2
        ? Column(
            children: [
              Expanded(
                child: PageView(
                  controller: _controlePaginas,
                  onPageChanged: (pagina) => setState(() => _pagina = pagina),
                  children: [arteDaPagina(0), arteDaPagina(1)],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, size: 28),
                    onPressed: _pagina == 0
                        ? null
                        : () => _controlePaginas.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                          ),
                  ),
                  Text(
                    'Página ${_pagina + 1} de 2',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, size: 28),
                    onPressed: _pagina == 1
                        ? null
                        : () => _controlePaginas.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                          ),
                  ),
                ],
              ),
            ],
          )
        : arteDaPagina(0);
    final montarArte = BotaoPrincipal(
      texto: 'Montar arte',
      icone: Icons.palette,
      altura: 50,
      cor: ShemaColors.vinho,
      onPressed: () => setState(() => _painelAberto = !_painelAberto),
    );
    final botoes = <Widget>[
      BotaoPrincipal(
        texto: 'Baixar',
        icone: Icons.download,
        altura: 56,
        cor: ShemaColors.dourado,
        onPressed: _ocupado ? null : _baixar,
      ),
      BotaoPrincipal(
        texto: 'Partilhar',
        icone: Icons.share,
        altura: 56,
        cor: ShemaColors.oliva,
        onPressed: _ocupado ? null : _partilhar,
      ),
      BotaoPrincipal(
        texto: 'QR',
        icone: Icons.qr_code_2,
        altura: 56,
        cor: ShemaColors.azul,
        onPressed: _mostrarQr,
      ),
    ];
    return TemaLiturgicoScope(
      paleta: PaletaLiturgica.dourada,
      child: Scaffold(
        body: FundoShema(
          child: Padding(
            padding: EdgeInsets.fromLTRB(18, 8, 18, baixa ? 12 : 18),
            child: Column(
              children: [
                const Cabecalho(titulo: 'Arte do roteiro'),
                SizedBox(height: baixa ? 5 : 8),
                Expanded(
                  child: baixa
                      ? Row(
                          children: [
                            Expanded(child: arte),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 230,
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    montarArte,
                                    if (_painelAberto) ...[
                                      const SizedBox(height: 9),
                                      _painelMontarArte(),
                                    ],
                                    const SizedBox(height: 9),
                                    botoes[0],
                                    const SizedBox(height: 9),
                                    botoes[1],
                                    const SizedBox(height: 9),
                                    botoes[2],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      : arte,
                ),
                if (!baixa) ...[
                  if (_painelAberto) ...[
                    const SizedBox(height: 10),
                    _painelMontarArte(),
                  ],
                  const SizedBox(height: 10),
                  montarArte,
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: botoes[0]),
                      const SizedBox(width: 8),
                      Expanded(child: botoes[1]),
                      const SizedBox(width: 8),
                      Expanded(child: botoes[2]),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// QR para mostrar ao grupo: quem escaneia no Dabar recebe a arte.
class _QrRoteiroScreen extends StatelessWidget {
  const _QrRoteiroScreen({required this.roteiro, required this.dados});

  final RoteiroCelebracao roteiro;
  final String? dados;

  @override
  Widget build(BuildContext context) {
    final tela = MediaQuery.sizeOf(context);
    final ladoQr = (tela.height - 250).clamp(140.0, 280.0);
    return TemaLiturgicoScope(
      paleta: PaletaLiturgica.dourada,
      child: Scaffold(
        body: FundoShema(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              8,
              22,
              tela.height < 520 ? 12 : 22,
            ),
            child: Column(
              children: [
                const Cabecalho(titulo: 'QR do roteiro'),
                const Spacer(),
                Text(
                  roteiro.tituloArte,
                  textAlign: TextAlign.center,
                  style: estiloTitulo(
                    tela.height < 520 ? 21 : 26,
                    cor: ShemaColors.douradoClaro,
                  ),
                ),
                if (roteiro.tema.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    roteiro.tema,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: ShemaColors.marfim,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                if (dados != null)
                  Container(
                    padding: EdgeInsets.all(tela.height < 520 ? 10 : 18),
                    // QR sobre branco opaco para escanear bem, sem
                    // borda: só a sombra dourada flutuando.
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: sombrasFlutuantes(
                        ShemaColors.dourado,
                        elevacao: 1.1,
                      ),
                    ),
                    child: QrImageView(
                      data: dados!,
                      size: ladoQr,
                      backgroundColor: Colors.white,
                    ),
                  )
                else
                  Text(
                    'Roteiro grande para QR.\nBaixe ou partilhe a arte.',
                    textAlign: TextAlign.center,
                    style: estiloTitulo(22),
                  ),
                const Spacer(),
                BotaoPrincipal(
                  texto: 'Voltar',
                  icone: Icons.arrow_back,
                  cor: ShemaColors.dourado,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
