/// Atualização obrigatória do Shemá — regra do Cainã (2026-12-19),
/// igual à Turmora: modal bonito e dinâmico avisando, com prévia do
/// que vai chegar, bloqueado até baixar; enquanto baixa, conteúdo do
/// tempo litúrgico para ir vendo; depois de atualizar, tour do que
/// mudou e como usar. Poucos elementos por página, sem letrinha miúda.
///
/// Fonte: releases do GitHub cainalo/shema. A prévia vem da linha
/// `Shema-Novidades: item; item; item` do corpo da release.
///
/// O APK baixa DENTRO do app (HTTP direto para o arquivo da release,
/// com progresso) e o instalador do Android abre sobre o Shemá —
/// nunca navegador nem página do GitHub (bug relatado em 2026-12-19:
/// o botão usava `launchUrl` externo e jogava a pessoa para fora).
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import 'store.dart';
import 'tempo_liturgico.dart';
import 'theme.dart';

class AtualizacaoInfo {
  const AtualizacaoInfo({
    required this.versao,
    required this.urlDownload,
    this.novidades = const [],
  });
  final String versao;
  final String urlDownload;

  /// Prévia do que chega nesta atualização, um item por página.
  final List<String> novidades;
}

int compararVersoes(String a, String b) {
  List<int> partes(String v) => [
    for (final p in v.split(RegExp(r'[.+]'))) int.tryParse(p) ?? 0,
  ];
  final pa = partes(a);
  final pb = partes(b);
  for (var i = 0; i < 4; i++) {
    final va = i < pa.length ? pa[i] : 0;
    final vb = i < pb.length ? pb[i] : 0;
    if (va != vb) return va.compareTo(vb);
  }
  return 0;
}

/// Prévia a partir do corpo da release; sem linha própria, lista vazia
/// e o modal mostra só a versão e o tempo litúrgico.
List<String> novidadesDaRelease(String corpo) {
  final linha = RegExp(r'Shema-Novidades:\s*(.+)').firstMatch(corpo)?.group(1);
  if (linha == null) return const [];
  return [
    for (final item in linha.split(';'))
      if (item.trim().isNotEmpty) item.trim(),
  ].take(6).toList();
}

/// Progresso 0..1 do download; `null` quando o servidor não diz o
/// tamanho total (a barra fica indeterminada, sem inventar número).
double? progressoDownload(int recebido, int total) {
  if (total <= 0) return null;
  return (recebido / total).clamp(0.0, 1.0);
}

/// Tamanho legível em pt-BR: `70,3 MB`, `512 KB`.
String formatarTamanho(int bytes) {
  if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
  final mb = bytes / (1024 * 1024);
  return '${mb.toStringAsFixed(1).replaceAll('.', ',')} MB';
}

/// APK é um ZIP: começa com `PK\x03\x04`. Barra página de erro HTML
/// ou download truncado disfarçado de atualização.
bool apkPareceValido(List<int> primeirosBytes, int tamanho) {
  return tamanho > 1024 * 1024 &&
      primeirosBytes.length >= 4 &&
      primeirosBytes[0] == 0x50 && // P
      primeirosBytes[1] == 0x4B && // K
      primeirosBytes[2] == 0x03 &&
      primeirosBytes[3] == 0x04;
}

/// Baixa o APK da release para [destino] dentro do app, avisando o
/// progresso em bytes. Segue o redirecionamento do GitHub para o
/// arquivo final sem sair do Shemá. Lança em erro de rede, HTTP
/// diferente de 200, tamanho divergente ou arquivo que não é APK;
/// nesse caso nada fica salvo como se fosse a atualização.
Future<File> baixarApkAtualizacao(
  String url,
  File destino, {
  void Function(int recebido, int total)? aoProgresso,
}) async {
  final parcial = File('${destino.path}.part');
  final cliente = HttpClient()..connectionTimeout = const Duration(seconds: 20);
  try {
    final requisicao = await cliente.getUrl(Uri.parse(url));
    requisicao.headers.set('User-Agent', 'Shema-Android');
    // followRedirects é o padrão: github.com → arquivo da release.
    final resposta = await requisicao.close();
    if (resposta.statusCode != 200) {
      await resposta.drain<void>();
      throw HttpException('HTTP ${resposta.statusCode}', uri: Uri.parse(url));
    }
    final total = resposta.contentLength;
    var recebido = 0;
    final primeiros = <int>[];
    final saida = parcial.openWrite();
    try {
      await for (final pedaco in resposta) {
        if (primeiros.length < 4) primeiros.addAll(pedaco.take(4));
        recebido += pedaco.length;
        saida.add(pedaco);
        aoProgresso?.call(recebido, total);
      }
    } finally {
      await saida.close();
    }
    if (total > 0 && recebido != total) {
      throw HttpException(
        'download incompleto: $recebido de $total bytes',
        uri: Uri.parse(url),
      );
    }
    if (!apkPareceValido(primeiros, recebido)) {
      throw const FormatException('arquivo baixado não é um APK');
    }
    if (await destino.exists()) await destino.delete();
    return await parcial.rename(destino.path);
  } catch (_) {
    if (await parcial.exists()) await parcial.delete();
    rethrow;
  } finally {
    cliente.close(force: true);
  }
}

Future<AtualizacaoInfo?> verificarAtualizacao() async {
  try {
    final info = await PackageInfo.fromPlatform();
    final atual = '${info.version}+${info.buildNumber}';
    final cliente = HttpClient()
      ..connectionTimeout = const Duration(seconds: 8);
    final requisicao = await cliente.getUrl(
      Uri.parse('https://api.github.com/repos/cainalo/shema/releases/latest'),
    );
    requisicao.headers.set('Accept', 'application/vnd.github+json');
    final resposta = await requisicao.close();
    if (resposta.statusCode != 200) return null;
    final corpo = await resposta.transform(utf8.decoder).join();
    final dados = (jsonDecode(corpo) as Map).cast<String, dynamic>();
    final texto = dados['body'] as String? ?? '';
    final versao = RegExp(r'Shema-Version:\s*([0-9]+\.[0-9]+\.[0-9]+\+[0-9]+)')
        .firstMatch(texto)
        ?.group(1);
    if (versao == null || compararVersoes(versao, atual) <= 0) return null;
    String? url;
    for (final asset in (dados['assets'] as List? ?? [])) {
      final mapa = (asset as Map).cast<String, dynamic>();
      if (mapa['name'] == 'Shema.apk') {
        url = mapa['browser_download_url'] as String?;
      }
    }
    if (url == null) return null;
    return AtualizacaoInfo(
      versao: versao,
      urlDownload: url,
      novidades: novidadesDaRelease(texto),
    );
  } catch (_) {
    return null;
  }
}

/// Tour depois de atualizar; modal bloqueante se houver atualização.
Future<void> checarAtualizacaoETour(
  BuildContext context,
  ShemaStore store,
) async {
  final info = await PackageInfo.fromPlatform();
  final atual = '${info.version}+${info.buildNumber}';
  if (!context.mounted) return;

  if (store.perfil.versaoVista.isNotEmpty &&
      store.perfil.versaoVista != atual) {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _TourDialog(versao: info.version),
    );
  }
  store.perfil.versaoVista = atual;
  store.atualizar();

  final atualizacao = await verificarAtualizacao();
  if (atualizacao == null || !context.mounted) return;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => ModalAtualizacao(atualizacao: atualizacao),
  );
}

/// Resultado de pedir ao Android para instalar o APK baixado.
/// Permissão e erro são coisas diferentes: misturar os dois foi o
/// que deixou o botão "Permitir e instalar" mudo no aparelho
/// (2026-12-19) — a exceção do FileProvider caía no mesmo `false`
/// da falta de permissão e a tela pedia permissão para sempre.
enum ResultadoInstalar { instalador, permissao, erro }

ResultadoInstalar resultadoInstalarDe(Object? resposta) {
  return switch (resposta) {
    'instalador' || true => ResultadoInstalar.instalador,
    'permissao' => ResultadoInstalar.permissao,
    _ => ResultadoInstalar.erro,
  };
}

/// Assinatura do baixador do APK; a de verdade é
/// [baixarApkAtualizacao], teste e print trocam por uma falsa.
typedef BaixadorApk = Future<File> Function(
  String url,
  File destino, {
  void Function(int recebido, int total)? aoProgresso,
});

/// Modal de atualização em páginas simples: prévia, baixar e, enquanto
/// baixa, o tempo litúrgico em tela inteira para ir vendo.
class ModalAtualizacao extends StatefulWidget {
  const ModalAtualizacao({
    super.key,
    required this.atualizacao,
    this.agora,
    this.baixadorApk,
    this.pastaApk,
  });

  final AtualizacaoInfo atualizacao;

  /// Só para teste e print; no app vale o relógio.
  final DateTime? agora;

  /// Só para teste e print; no app baixa de verdade.
  final BaixadorApk? baixadorApk;

  /// Só para teste e print; no app é a pasta de documentos.
  final Directory? pastaApk;

  @override
  State<ModalAtualizacao> createState() => _ModalAtualizacaoState();
}

enum _EstadoDownload {
  parado,
  baixando,
  pronto,
  semPermissao,
  erro,
  erroInstalar,
}

class _ModalAtualizacaoState extends State<ModalAtualizacao>
    with WidgetsBindingObserver {
  int _pagina = 0;
  _EstadoDownload _estado = _EstadoDownload.parado;
  int _recebido = 0;
  int _total = 0;
  String? _caminhoApk;
  int _espera = 0;
  Timer? _relogio;
  bool _instalando = false;

  bool get _baixando => _estado == _EstadoDownload.baixando;
  bool get _comecou => _estado != _EstadoDownload.parado;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _relogio?.cancel();
    super.dispose();
  }

  /// Voltou da tela de permissão do Android: tenta instalar na
  /// hora, sem a pessoa precisar tocar de novo.
  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.resumed &&
        _estado == _EstadoDownload.semPermissao) {
      _instalar();
    }
  }

  /// Baixa o APK aqui dentro e, ao terminar, abre o instalador do
  /// Android sobre o Shemá. Nada de navegador/GitHub no caminho.
  Future<void> _baixar() async {
    if (_baixando) return;
    setState(() {
      _estado = _EstadoDownload.baixando;
      _recebido = 0;
      _total = 0;
    });
    _relogio?.cancel();
    // Enquanto baixa, as páginas do tempo vão passando sozinhas.
    _relogio = Timer.periodic(const Duration(seconds: 6), (_) {
      if (mounted) setState(() => _espera++);
    });
    try {
      final pasta =
          widget.pastaApk ??
          Directory(
            '${(await getApplicationDocumentsDirectory()).path}/atualizacao',
          );
      await pasta.create(recursive: true);
      final destino = File(
        '${pasta.path}/Shema-${widget.atualizacao.versao}.apk',
      );
      var ultimoPercentual = -1;
      final arquivo = await (widget.baixadorApk ?? baixarApkAtualizacao)(
        widget.atualizacao.urlDownload,
        destino,
        aoProgresso: (recebido, total) {
          final percentual = total > 0 ? (recebido * 100 ~/ total) : -1;
          if (!mounted || percentual == ultimoPercentual) return;
          ultimoPercentual = percentual;
          setState(() {
            _recebido = recebido;
            _total = total;
          });
        },
      );
      if (!mounted) return;
      setState(() {
        _caminhoApk = arquivo.path;
        _estado = _EstadoDownload.pronto;
      });
      await _instalar();
    } catch (_) {
      if (!mounted) return;
      setState(() => _estado = _EstadoDownload.erro);
    } finally {
      _relogio?.cancel();
    }
  }

  /// Abre o instalador do Android com o APK já baixado, sem baixar
  /// outra vez. Sem a permissão de instalar pelo Shemá, o lado
  /// nativo abre a tela de permissão do sistema e, ao voltar, o
  /// [didChangeAppLifecycleState] tenta de novo sozinho. Se algo
  /// falhar, a tela diz que falhou — toque mudo nunca mais.
  Future<void> _instalar() async {
    final caminho = _caminhoApk;
    if (caminho == null || _instalando) return;
    _instalando = true;
    var resultado = ResultadoInstalar.erro;
    try {
      final resposta = await const MethodChannel(
        'br.com.cainalo.shema/partilha',
      ).invokeMethod<Object?>('instalarApk', {'caminho': caminho});
      resultado = resultadoInstalarDe(resposta);
    } on PlatformException {
      resultado = ResultadoInstalar.erro;
    } on MissingPluginException {
      resultado = ResultadoInstalar.erro;
    } finally {
      _instalando = false;
    }
    if (!mounted) return;
    setState(
      () => _estado = switch (resultado) {
        ResultadoInstalar.instalador => _EstadoDownload.pronto,
        ResultadoInstalar.permissao => _EstadoDownload.semPermissao,
        ResultadoInstalar.erro => _EstadoDownload.erroInstalar,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = decoracaoDoDia(widget.agora);
    final novidades = widget.atualizacao.novidades;
    // Páginas: 0 abertura, 1..n prévia, última baixar/espera.
    final total = novidades.length + 2;
    final ultima = _pagina == total - 1;
    final deitado = MediaQuery.sizeOf(context).height < 520;

    Widget conteudo;
    if (_comecou) {
      conteudo = _esperaConteudo(d, deitado);
    } else if (_pagina == 0) {
      conteudo = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SimboloShema(
            tamanho: deitado ? 76 : 110,
            corSol: d.paleta.acentoClaro,
          ),
          const SizedBox(height: 12),
          Text(
            'Tem Shemá novo!',
            textAlign: TextAlign.center,
            style: estiloTitulo(30, cor: d.paleta.acentoClaro),
          ),
          const SizedBox(height: 8),
          Selo(
            texto: 'Versão ${widget.atualizacao.versao.split('+').first}',
            cor: d.paleta.acento,
          ),
        ],
      );
    } else if (!ultima) {
      conteudo = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wb_sunny, size: 54, color: d.paleta.acentoClaro),
          const SizedBox(height: 16),
          Text(
            novidades[_pagina - 1],
            textAlign: TextAlign.center,
            style: estiloTitulo(26),
          ),
        ],
      );
    } else {
      conteudo = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.download, size: 54, color: d.paleta.acentoClaro),
          const SizedBox(height: 16),
          Text(
            'Baixar e instalar',
            textAlign: TextAlign.center,
            style: estiloTitulo(28),
          ),
        ],
      );
    }

    return PopScope(
      canPop: false,
      child: TemaLiturgicoScope(
        paleta: d.paleta,
        child: Dialog(
          insetPadding: const EdgeInsets.all(16),
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              boxShadow: sombrasFlutuantes(d.paleta.acento, elevacao: 1.4),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: SizedBox(
                height: deitado ? 340 : 560,
                child: IlustracaoTelaInteira(
                  caminho: d.imagem,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: Selo(
                            texto: '${d.nomeTempo} · ${d.nomeCor}',
                            cor: d.paleta.acento,
                            icone: Icons.circle,
                          ),
                        ),
                        Expanded(child: conteudo),
                        if (!_comecou) ...[
                          _pontos(total, d),
                          const SizedBox(height: 14),
                        ],
                        BotaoPrincipal(
                          texto: switch (_estado) {
                            _EstadoDownload.baixando => 'Baixando…',
                            _EstadoDownload.pronto => 'Instalar agora',
                            _EstadoDownload.semPermissao =>
                              'Permitir e instalar',
                            _EstadoDownload.erroInstalar =>
                              'Tentar instalar de novo',
                            _EstadoDownload.erro => 'Tentar de novo',
                            _EstadoDownload.parado =>
                              ultima ? 'Baixar atualização' : 'Próximo',
                          },
                          icone: switch (_estado) {
                            _EstadoDownload.pronto ||
                            _EstadoDownload.semPermissao ||
                            _EstadoDownload.erroInstalar => Icons.system_update,
                            _EstadoDownload.parado when !ultima =>
                              Icons.arrow_forward,
                            _ => Icons.download,
                          },
                          cor: d.paleta.acento,
                          onPressed: switch (_estado) {
                            // Bloqueado enquanto baixa: sem sair, sem
                            // recomeçar por cima do download em curso.
                            _EstadoDownload.baixando => null,
                            _EstadoDownload.pronto ||
                            _EstadoDownload.semPermissao ||
                            _EstadoDownload.erroInstalar => _instalar,
                            _EstadoDownload.erro => _baixar,
                            _EstadoDownload.parado =>
                              ultima
                                  ? _baixar
                                  : () => setState(() => _pagina++),
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pontos(int total, DecoracaoTempo d) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < total; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == _pagina ? 22 : 9,
            height: 9,
            decoration: BoxDecoration(
              color: i == _pagina
                  ? d.paleta.acento
                  : ShemaColors.marfim.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(999),
              boxShadow: i == _pagina
                  ? [
                      BoxShadow(
                        color: d.paleta.acento.withValues(alpha: .8),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ]
                  : const [],
            ),
          ),
      ],
    );
  }

  /// Espera do download: progresso real e, para ir vendo, tempo,
  /// santo e frase, uma página de cada vez sobre a ilustração.
  Widget _esperaConteudo(DecoracaoTempo d, bool deitado) {
    final paginas = <(String, String)>[
      (d.tituloCurto, d.frase),
      if (d.temSanto) (d.liturgia.santo, fraseDoSanto(d.liturgia)),
      (d.liturgia.titulo, d.liturgia.proposito),
    ];
    final (titulo, frase) = paginas[_espera % paginas.length];
    final progresso = progressoDownload(_recebido, _total);
    final cabecalho = switch (_estado) {
      _EstadoDownload.baixando =>
        progresso == null
            ? 'Baixando… ${formatarTamanho(_recebido)}'
            : 'Baixando… ${(progresso * 100).round()}% · '
                  '${formatarTamanho(_recebido)} de '
                  '${formatarTamanho(_total)}',
      _EstadoDownload.pronto => 'Pronto para instalar',
      _EstadoDownload.semPermissao => 'Permita instalar pelo Shemá',
      _EstadoDownload.erroInstalar => 'Não deu para abrir o instalador',
      _EstadoDownload.erro => 'Não deu para baixar',
      _EstadoDownload.parado => '',
    };
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (_baixando)
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: progresso,
              minHeight: 10,
              backgroundColor: ShemaColors.marfim.withValues(alpha: 0.3),
              color: d.paleta.acentoClaro,
            ),
          )
        else
          Icon(
            switch (_estado) {
              _EstadoDownload.erro => Icons.cloud_off,
              _EstadoDownload.erroInstalar => Icons.error_outline,
              _ => Icons.system_update,
            },
            size: 54,
            color: d.paleta.acentoClaro,
          ),
        const SizedBox(height: 18),
        Text(
          cabecalho,
          textAlign: TextAlign.center,
          style: estiloTitulo(24, cor: d.paleta.acentoClaro),
        ),
        SizedBox(height: deitado ? 10 : 22),
        Text(
          titulo,
          textAlign: TextAlign.center,
          style: estiloTitulo(deitado ? 24 : 30),
        ),
        const SizedBox(height: 8),
        Text(
          frase,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: ShemaColors.marfim,
            shadows: [Shadow(color: Color(0xB3000000), blurRadius: 6)],
          ),
        ),
      ],
    );
  }
}

class _TourDialog extends StatefulWidget {
  const _TourDialog({required this.versao});
  final String versao;

  @override
  State<_TourDialog> createState() => _TourDialogState();
}

class _TourDialogState extends State<_TourDialog> {
  int _pagina = 0;
  static const _paginas = [
    ('Barras flutuantes', Icons.swap_horiz),
    ('A cor do tempo', Icons.circle),
    ('Festas decoradas', Icons.church),
    ('Santo do dia', Icons.wb_sunny),
    ('Datas e avisos', Icons.event),
    ('Escrever minha parte', Icons.edit_note),
    ('Marcar a Bíblia', Icons.bookmark),
    ('Ficha bem tratada', Icons.description),
    ('Orações em português e latim', Icons.auto_awesome),
    ('Terço em volta da tela', Icons.play_circle),
    ('Vozes de leitura', Icons.record_voice_over),
    ('Avatares vivos', Icons.face),
    ('Comentários e cantos na Bíblia', Icons.local_fire_department),
    ('Selecionar a leitura inteira', Icons.select_all),
  ];

  @override
  Widget build(BuildContext context) {
    final d = decoracaoDoDia();
    final (tituloPagina, icone) = _paginas[_pagina];
    final ultima = _pagina == _paginas.length - 1;
    return PopScope(
      canPop: false,
      child: TemaLiturgicoScope(
        paleta: d.paleta,
        child: Dialog(
          insetPadding: const EdgeInsets.all(16),
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              boxShadow: sombrasFlutuantes(d.paleta.acento, elevacao: 1.4),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: SizedBox(
                height: 520,
                child: IlustracaoTelaInteira(
                  caminho: d.imagem,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
                    child: Column(
                      children: [
                        Selo(
                          texto: 'Versão ${widget.versao}',
                          cor: d.paleta.acento,
                        ),
                        const Spacer(),
                        Icon(icone, size: 62, color: d.paleta.acentoClaro),
                        const SizedBox(height: 16),
                        Text(
                          tituloPagina,
                          textAlign: TextAlign.center,
                          style: estiloTitulo(30),
                        ),
                        const Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < _paginas.length; i++)
                              Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                width: i == _pagina ? 22 : 9,
                                height: 9,
                                decoration: BoxDecoration(
                                  color: i == _pagina
                                      ? d.paleta.acento
                                      : ShemaColors.marfim.withValues(
                                          alpha: 0.45,
                                        ),
                                  borderRadius: BorderRadius.circular(999),
                                  boxShadow: i == _pagina
                                      ? [
                                          BoxShadow(
                                            color: d.paleta.acento.withValues(
                                              alpha: .8,
                                            ),
                                            blurRadius: 10,
                                            spreadRadius: 1,
                                          ),
                                        ]
                                      : const [],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        BotaoPrincipal(
                          texto: ultima ? 'Começar' : 'Próximo',
                          icone: ultima
                              ? Icons.play_arrow
                              : Icons.arrow_forward,
                          cor: d.paleta.acento,
                          onPressed: () {
                            if (ultima) {
                              Navigator.of(context).pop();
                            } else {
                              setState(() => _pagina++);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
