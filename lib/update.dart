/// Atualização obrigatória do Dabar — regra do Cainã (2026-12-19,
/// refeita em 2026-12-22): tela INTEIRA e opaca, no mesmo estilo
/// do app (caverna, marca, cor do tempo, botões de vidro), nunca
/// um modal transparente sobre a tela inicial. Ela mostra as
/// novidades daquela versão com imagem da tela nova e bloqueia o
/// uso até baixar e instalar; enquanto baixa, progresso real e o
/// tempo litúrgico para ir vendo. Na primeira abertura depois de
/// instalar, tour em formato de stories só com as novidades
/// DAQUELA versão — nunca o histórico de todas — com opção de
/// pular; visto ou pulado, não aparece de novo.
///
/// Fonte: rota privada do backend Shemá IA
/// (`/api/public/atualizacao`, com a sessão da pessoa; o token do
/// GitHub fica só no servidor, nunca no APK) e, durante a
/// transição para o repositório privado, reserva nas releases
/// públicas do GitHub cainalo/shema. As novidades vêm do
/// NOVIDADES.md da versão, que o CI copia para o corpo da release:
///
///     Shema-Novidades:
///     - Título | Descrição curta | assets/novidades/print.webp
///     - Outro título | Descrição | https://.../print.png
///
/// A forma antiga de uma linha (`Shema-Novidades: a; b; c`) continua
/// valendo. Ao baixar, as novidades ficam guardadas no perfil para
/// o tour da primeira abertura funcionar mesmo sem internet.
///
/// O APK baixa DENTRO do app (HTTP direto para o arquivo da release,
/// com progresso) e o instalador do Android abre sobre o Dabar —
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
import 'package:shared_preferences/shared_preferences.dart';

import 'ficha_ia.dart';
import 'marca.dart';
import 'models.dart';
import 'notificacoes.dart';
import 'store.dart';
import 'tempo_liturgico.dart';
import 'theme.dart';

class AtualizacaoInfo {
  const AtualizacaoInfo({
    required this.versao,
    required this.urlDownload,
    this.novidades = const [],
    this.fonte = 'github',
  });
  final String versao;
  final String urlDownload;

  /// `privada` (backend, com sessão) ou `github` (reserva pública
  /// da transição). Só diagnóstico/teste; a tela não mostra.
  final String fonte;

  /// Novidades só desta versão, uma por story.
  final List<NovidadeAtualizacao> novidades;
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

/// Novidades a partir do corpo da release. Aceita o bloco novo
/// (uma novidade por linha, `Título | descrição | imagem`) e a
/// linha antiga separada por `;`. Sem novidades, lista vazia e as
/// telas mostram só a versão — nunca inventam histórico.
List<NovidadeAtualizacao> novidadesDaRelease(String corpo) {
  NovidadeAtualizacao deItem(String item) {
    final partes = [for (final p in item.split('|')) p.trim()];
    return NovidadeAtualizacao(
      titulo: partes.first,
      descricao: partes.length > 1 ? partes[1] : '',
      imagem: partes.length > 2 ? partes[2] : '',
    );
  }

  final linhas = corpo.split('\n');
  final inicio = linhas.indexWhere(
    (l) => l.trim().startsWith('Shema-Novidades:'),
  );
  if (inicio < 0) return const [];
  final primeira = linhas[inicio].trim().substring('Shema-Novidades:'.length);
  final itens = <String>[];
  if (primeira.trim().isNotEmpty) {
    itens.addAll(primeira.split(';'));
  } else {
    for (final linha in linhas.skip(inicio + 1)) {
      final limpa = linha.trim();
      if (limpa.startsWith('- ')) {
        itens.add(limpa.substring(2));
      } else if (limpa.isNotEmpty) {
        break;
      }
    }
  }
  return [
    for (final item in itens)
      if (item.trim().isNotEmpty) deItem(item.trim()),
  ].where((n) => n.titulo.isNotEmpty).take(6).toList();
}

/// Deve mostrar o tour? Só quando já houve uma versão vista e a
/// atual é outra: primeira instalação não tem tour, e a mesma
/// versão nunca repete.
bool deveMostrarTour({required String versaoVista, required String atual}) =>
    versaoVista.isNotEmpty && versaoVista != atual;

/// Novidades do tour da versão atual: primeiro as guardadas ao
/// baixar aquela atualização; senão as da release se ela for
/// exatamente a versão atual (instalação manual); senão uma story
/// só da versão — jamais a lista histórica de todas as versões.
List<NovidadeAtualizacao> novidadesDoTour({
  required String atual,
  required String tourPendenteVersao,
  required List<NovidadeAtualizacao> tourPendenteNovidades,
  AtualizacaoInfo? release,
}) {
  if (tourPendenteVersao == atual && tourPendenteNovidades.isNotEmpty) {
    return tourPendenteNovidades;
  }
  if (release != null &&
      release.versao == atual &&
      release.novidades.isNotEmpty) {
    return release.novidades;
  }
  return [
    NovidadeAtualizacao(
      titulo: 'Dabar atualizado',
      descricao: 'Versão ${atual.split('+').first} instalada.',
    ),
  ];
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
/// arquivo final sem sair do Dabar. Lança em erro de rede, HTTP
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
    if (urlEhBackendPrivado(url)) {
      // APK da rota privada: quem autoriza é a sessão da pessoa,
      // nunca um token embutido no app.
      final token = await ClienteIaFicha().tokenValido();
      if (token != null && token.isNotEmpty) {
        requisicao.headers.set('Authorization', 'Bearer $token');
      }
    }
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

/// A URL é do backend privado (mesma origem da IA)? Só para ela
/// o download leva a sessão; URL pública não recebe credencial.
bool urlEhBackendPrivado(String url, {ConfigIa config = ConfigIa.atual}) {
  final alvo = Uri.tryParse(url);
  final base = Uri.tryParse(config.url);
  if (alvo == null || base == null || base.host.isEmpty) return false;
  return alvo.scheme == base.scheme && alvo.host == base.host;
}

/// Manifesto da rota privada: `{versao, corpo}` — o corpo é o da
/// release (com `Shema-Version:`/`Shema-Novidades:`), então o
/// mesmo parser de novidades vale nas duas rotas. O download
/// aponta para o proxy do backend, que entrega o APK da release
/// privada sem token no app. Manifesto torto vira `null`.
AtualizacaoInfo? atualizacaoDoManifestoPrivado(
  Map<String, dynamic> dados, {
  ConfigIa config = ConfigIa.atual,
}) {
  final versao = dados['versao'] as String? ?? '';
  if (!RegExp(r'^[0-9]+\.[0-9]+\.[0-9]+\+[0-9]+$').hasMatch(versao)) {
    return null;
  }
  final corpo = dados['corpo'] as String? ?? '';
  return AtualizacaoInfo(
    versao: versao,
    urlDownload: config.endpointAtualizacaoApk,
    novidades: novidadesDaRelease(corpo),
    fonte: 'privada',
  );
}

/// Release mais recente pela rota privada do backend. Exige a
/// sessão salva do login único; sem sessão (primeira instalação)
/// ou com o backend fora, `null` e quem chama cai na reserva
/// pública enquanto o repositório for público.
Future<AtualizacaoInfo?> buscarReleasePrivada({
  ClienteIaFicha? clienteConta,
}) async {
  final conta = clienteConta ?? ClienteIaFicha();
  if (!conta.config.pronta) return null;
  final token = await conta.tokenValido();
  if (token == null || token.isEmpty) return null;
  HttpClient? cliente;
  try {
    cliente = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    final requisicao = await cliente.getUrl(
      Uri.parse(conta.config.endpointAtualizacao),
    );
    requisicao.headers.set('Authorization', 'Bearer $token');
    requisicao.headers.set('Accept', 'application/json');
    final resposta = await requisicao.close();
    if (resposta.statusCode != 200) {
      await resposta.drain<void>();
      return null;
    }
    final corpo = await resposta.transform(utf8.decoder).join();
    final dados = (jsonDecode(corpo) as Map).cast<String, dynamic>();
    return atualizacaoDoManifestoPrivado(dados, config: conta.config);
  } catch (_) {
    return null;
  } finally {
    cliente?.close(force: true);
  }
}

/// Release mais recente: primeiro a rota privada; se ela não
/// responder (sem sessão, backend fora ou ainda sem a rota), a
/// reserva pública do GitHub — que só funciona enquanto o
/// repositório for público. É a ordem da transição: a versão com
/// esta rota sai ANTES de privatizar, prova a rota privada com o
/// repo ainda público, e só então o repo fecha sem deixar
/// ninguém sem atualização.
Future<AtualizacaoInfo?> buscarReleaseMaisRecente() async {
  return await buscarReleasePrivada() ?? await buscarReleasePublicaGithub();
}

/// Release mais recente do GitHub público (reserva da transição),
/// seja ela mais nova, igual ou mais velha que a instalada.
/// `null` sem internet ou sem os marcadores da versão/APK.
Future<AtualizacaoInfo?> buscarReleasePublicaGithub() async {
  HttpClient? cliente;
  try {
    cliente = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    final requisicao = await cliente.getUrl(
      Uri.parse('https://api.github.com/repos/cainalo/shema/releases/latest'),
    );
    requisicao.headers.set('Accept', 'application/vnd.github+json');
    final resposta = await requisicao.close();
    if (resposta.statusCode != 200) {
      await resposta.drain<void>();
      return null;
    }
    final corpo = await resposta.transform(utf8.decoder).join();
    final dados = (jsonDecode(corpo) as Map).cast<String, dynamic>();
    final texto = dados['body'] as String? ?? '';
    final versao = RegExp(r'Shema-Version:\s*([0-9]+\.[0-9]+\.[0-9]+\+[0-9]+)')
        .firstMatch(texto)
        ?.group(1);
    if (versao == null) return null;
    String? url;
    for (final asset in (dados['assets'] as List? ?? [])) {
      final mapa = (asset as Map).cast<String, dynamic>();
      if (mapa['name'] == 'Shema.apk') {
        url = mapa['browser_download_url'] as String?;
      }
    }
    if (url == null) return null;
    var novidades = novidadesDaRelease(texto);
    if (novidades.isEmpty) {
      // Reserva: o workflow antigo do GitHub não copia o
      // NOVIDADES.md para o corpo da release; busca o arquivo
      // da main e só usa se a versão dele for a da release.
      try {
        final pedido = await cliente.getUrl(
          Uri.parse(
            'https://raw.githubusercontent.com/cainalo/shema/main/NOVIDADES.md',
          ),
        );
        final respNov = await pedido.close();
        if (respNov.statusCode == 200) {
          final textoNov = await respNov.transform(utf8.decoder).join();
          if (textoNov.contains('Shema-Version: $versao')) {
            novidades = novidadesDaRelease(textoNov);
          }
        } else {
          await respNov.drain<void>();
        }
      } catch (_) {
        // Sem novidades, a tela cai para a story da versão.
      }
    }
    return AtualizacaoInfo(
      versao: versao,
      urlDownload: url,
      novidades: novidades,
    );
  } catch (_) {
    return null;
  } finally {
    cliente?.close(force: true);
  }
}

Future<AtualizacaoInfo?> verificarAtualizacao() async {
  final info = await PackageInfo.fromPlatform();
  final atual = '${info.version}+${info.buildNumber}';
  final release = await buscarReleaseMaisRecente();
  if (release == null || compararVersoes(release.versao, atual) <= 0) {
    return null;
  }
  return release;
}

/// Abertura do app, nesta ordem e sem deixar entrar no meio:
/// 1. primeira abertura depois de atualizar → tour em stories só
///    daquela versão, com pular; visto/pulado, marca e não repete;
/// 2. havendo versão mais nova → tela de atualização inteira e
///    opaca, bloqueando até baixar e instalar.
/// A checagem tem teto de tempo para a abertura não travar sem
/// internet; se estourar, entra e a próxima abertura confere de novo.
Future<void> checarAtualizacaoETour(
  BuildContext context,
  ShemaStore store,
) async {
  final info = await PackageInfo.fromPlatform();
  final atual = '${info.version}+${info.buildNumber}';
  if (!context.mounted) return;

  final precisaTour = deveMostrarTour(
    versaoVista: store.perfil.versaoVista,
    atual: atual,
  );
  // Uma busca só serve ao tour (release igual à atual, instalação
  // manual) e à atualização (release mais nova).
  final release = await buscarReleaseMaisRecente().timeout(
    const Duration(seconds: 6),
    onTimeout: () => null,
  );
  if (!context.mounted) return;

  if (precisaTour) {
    final novidades = novidadesDoTour(
      atual: atual,
      tourPendenteVersao: store.perfil.tourPendenteVersao,
      tourPendenteNovidades: store.perfil.tourPendenteNovidades,
      release: release,
    );
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) =>
            TourAtualizacao(versao: info.version, novidades: novidades),
      ),
    );
    if (!context.mounted) return;
  }
  // Marca só depois do tour fechar (visto ou pulado): se o app
  // fechar no meio, a próxima abertura mostra de novo; depois de
  // concluir, nunca mais para esta versão.
  store.perfil.versaoVista = atual;
  if (store.perfil.tourPendenteVersao == atual) {
    store.perfil.tourPendenteVersao = '';
    store.perfil.tourPendenteNovidades = [];
  }
  store.atualizar();

  if (release == null) return;
  if (compararVersoes(release.versao, atual) <= 0) {
    // Já atualizou: tira aviso velho de atualização da barra.
    unawaited(NotificacoesDabar.instancia.cancelarAvisoAtualizacao());
    final prefs = await SharedPreferences.getInstance();
    final avisada = prefs.getString(chaveVersaoAtualizacaoAvisada) ?? '';
    if (avisada.isNotEmpty && compararVersoes(avisada, atual) <= 0) {
      await prefs.remove(chaveVersaoAtualizacaoAvisada);
    }
    return;
  }
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => TelaAtualizacao(atualizacao: release, store: store),
    ),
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

/// Tela de atualização em tela inteira e opaca (Cainã,
/// 2026-12-22): mesma caverna, marca e cor do tempo do resto do
/// Dabar, nada transparente sobre a tela inicial e sem saída —
/// voltar não fecha e o botão de baixar fica sempre visível,
/// enquanto as novidades daquela versão passam em stories com
/// imagem da tela nova. Enquanto baixa, progresso real e o tempo
/// litúrgico para ir vendo.
class TelaAtualizacao extends StatefulWidget {
  const TelaAtualizacao({
    super.key,
    required this.atualizacao,
    this.store,
    this.agora,
    this.baixadorApk,
    this.pastaApk,
  });

  final AtualizacaoInfo atualizacao;

  /// Onde guardar o tour pendente ao baixar; teste/print podem
  /// deixar de fora.
  final ShemaStore? store;

  /// Só para teste e print; no app vale o relógio.
  final DateTime? agora;

  /// Só para teste e print; no app baixa de verdade.
  final BaixadorApk? baixadorApk;

  /// Só para teste e print; no app é a pasta de documentos.
  final Directory? pastaApk;

  @override
  State<TelaAtualizacao> createState() => _TelaAtualizacaoState();
}

enum _EstadoDownload {
  parado,
  baixando,
  pronto,
  semPermissao,
  erro,
  erroInstalar,
}

class _TelaAtualizacaoState extends State<TelaAtualizacao>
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

  List<NovidadeAtualizacao> get _stories => widget.atualizacao.novidades.isEmpty
      ? [
          NovidadeAtualizacao(
            titulo: 'Versão ${widget.atualizacao.versao.split('+').first}',
            descricao: 'Baixa a atualização para continuar no Dabar.',
          ),
        ]
      : widget.atualizacao.novidades;

  bool _precacheFeito = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precacheFeito) return;
    _precacheFeito = true;
    for (final n in widget.atualizacao.novidades) {
      if (n.imagem.startsWith('assets/')) {
        precacheImage(AssetImage(n.imagem), context).catchError((_) {});
      }
    }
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

  void _irPara(int pagina) {
    final destino = pagina.clamp(0, _stories.length - 1);
    if (destino != _pagina) setState(() => _pagina = destino);
  }

  /// Guarda as novidades desta versão para o tour da primeira
  /// abertura depois de instalar, mesmo sem internet naquele dia.
  void _guardarTourPendente() {
    final store = widget.store;
    if (store == null) return;
    store.perfil.tourPendenteVersao = widget.atualizacao.versao;
    store.perfil.tourPendenteNovidades = widget.atualizacao.novidades;
    store.atualizar();
  }

  /// Baixa o APK aqui dentro e, ao terminar, abre o instalador do
  /// Android sobre o Dabar. Nada de navegador/GitHub no caminho.
  Future<void> _baixar() async {
    if (_baixando) return;
    _guardarTourPendente();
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
  /// outra vez. Sem a permissão de instalar pelo Dabar, o lado
  /// nativo abre a tela de permissão do sistema e, ao voltar, o
  /// [didChangeAppLifecycleState] tenta de novo sozinho. Se algo
  /// falhar, a tela diz que falhou — toque mudo nunca mais.
  Future<void> _instalar() async {
    final caminho = _caminhoApk;
    if (caminho == null || _instalando) return;
    _guardarTourPendente();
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
    final deitado = MediaQuery.sizeOf(context).height < 520;
    final stories = _stories;
    _pagina = _pagina.clamp(0, stories.length - 1);

    return PopScope(
      // Sem saída: só sai baixando e instalando.
      canPop: false,
      child: TemaLiturgicoScope(
        paleta: d.paleta,
        child: Scaffold(
          // Opaca de verdade: nada da tela inicial aparece atrás.
          backgroundColor: ShemaColors.fundoLimpo,
          body: FundoShema(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, deitado ? 12 : 22),
              child: Column(
                children: [
                  _SegmentosStories(
                    total: stories.length,
                    atual: _pagina,
                    cor: d.paleta.acento,
                    aoTocar: _comecou ? null : _irPara,
                  ),
                  const SizedBox(height: 12),
                  _CabecalhoAtualizacao(
                    versao: widget.atualizacao.versao.split('+').first,
                    cor: d.paleta.acento,
                    deitado: deitado,
                  ),
                  SizedBox(height: deitado ? 6 : 12),
                  Text(
                    'Tem Dabar novo!',
                    textAlign: TextAlign.center,
                    style: estiloTitulo(
                      deitado ? 26 : 34,
                      cor: d.paleta.acentoClaro,
                    ),
                  ),
                  SizedBox(height: deitado ? 8 : 16),
                  Expanded(
                    child: _comecou
                        ? _esperaConteudo(d, deitado)
                        : _StoryNovidade(
                            novidade: stories[_pagina],
                            cor: d.paleta.acento,
                            deitado: deitado,
                            aoAnterior: () => _irPara(_pagina - 1),
                            aoProxima: () => _irPara(_pagina + 1),
                          ),
                  ),
                  SizedBox(height: deitado ? 10 : 18),
                  BotaoPrincipal(
                    texto: switch (_estado) {
                      _EstadoDownload.baixando => 'Baixando…',
                      _EstadoDownload.pronto => 'Instalar agora',
                      _EstadoDownload.semPermissao => 'Permitir e instalar',
                      _EstadoDownload.erroInstalar => 'Tentar instalar de novo',
                      _EstadoDownload.erro => 'Tentar de novo',
                      _EstadoDownload.parado => 'Baixar atualização',
                    },
                    icone: switch (_estado) {
                      _EstadoDownload.pronto ||
                      _EstadoDownload.semPermissao ||
                      _EstadoDownload.erroInstalar => Icons.system_update,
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
                      _EstadoDownload.erro || _EstadoDownload.parado => _baixar,
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Espera do download: progresso real e, para ir vendo, tempo,
  /// santo e frase, uma página de cada vez sobre a caverna.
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
      _EstadoDownload.semPermissao => 'Permita instalar pelo Dabar',
      _EstadoDownload.erroInstalar => 'Não deu para abrir o instalador',
      _EstadoDownload.erro => 'Não deu para baixar',
      _EstadoDownload.parado => '',
    };
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 24,
        vertical: deitado ? 14 : 28,
      ),
      decoration: BoxDecoration(
        color: ShemaColors.superficieLimpa.withValues(alpha: .88),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: d.paleta.acento, width: 1.4),
        boxShadow: sombrasFlutuantes(d.paleta.acento, elevacao: 1.2),
      ),
      child: Column(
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
            ),
          ),
        ],
      ),
    );
  }
}

/// Tour da primeira abertura depois de atualizar, em formato de
/// stories: tela inteira opaca na caverna do Dabar, barrinhas no
/// topo, imagem da tela nova, tocar nos lados ou arrastar para
/// passar, **Pular** sempre à mão. Só as novidades daquela
/// versão; quem chama marca como visto ao fechar e ele não repete.
class TourAtualizacao extends StatefulWidget {
  const TourAtualizacao({
    super.key,
    required this.versao,
    required this.novidades,
    this.agora,
  });

  final String versao;
  final List<NovidadeAtualizacao> novidades;

  /// Só para teste e print; no app vale o relógio.
  final DateTime? agora;

  @override
  State<TourAtualizacao> createState() => _TourAtualizacaoState();
}

class _TourAtualizacaoState extends State<TourAtualizacao> {
  int _pagina = 0;
  bool _precacheFeito = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precacheFeito) return;
    _precacheFeito = true;
    for (final n in widget.novidades) {
      if (n.imagem.startsWith('assets/')) {
        precacheImage(AssetImage(n.imagem), context).catchError((_) {});
      }
    }
  }

  List<NovidadeAtualizacao> get _stories => widget.novidades.isEmpty
      ? [
          NovidadeAtualizacao(
            titulo: 'Dabar atualizado',
            descricao: 'Versão ${widget.versao} instalada.',
          ),
        ]
      : widget.novidades;

  void _irPara(int pagina) {
    final destino = pagina.clamp(0, _stories.length - 1);
    if (destino != _pagina) setState(() => _pagina = destino);
  }

  void _fechar() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final d = decoracaoDoDia(widget.agora);
    final deitado = MediaQuery.sizeOf(context).height < 520;
    final stories = _stories;
    _pagina = _pagina.clamp(0, stories.length - 1);
    final ultima = _pagina == stories.length - 1;

    return PopScope(
      canPop: false,
      child: TemaLiturgicoScope(
        paleta: d.paleta,
        child: Scaffold(
          backgroundColor: ShemaColors.fundoLimpo,
          body: FundoShema(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, deitado ? 12 : 22),
              child: Column(
                children: [
                  _SegmentosStories(
                    total: stories.length,
                    atual: _pagina,
                    cor: d.paleta.acento,
                    aoTocar: _irPara,
                  ),
                  const SizedBox(height: 12),
                  _CabecalhoAtualizacao(
                    versao: widget.versao,
                    cor: d.paleta.acento,
                    deitado: deitado,
                    aoPular: _fechar,
                  ),
                  SizedBox(height: deitado ? 6 : 12),
                  Text(
                    'O que mudou',
                    textAlign: TextAlign.center,
                    style: estiloTitulo(
                      deitado ? 26 : 34,
                      cor: d.paleta.acentoClaro,
                    ),
                  ),
                  SizedBox(height: deitado ? 8 : 16),
                  Expanded(
                    child: _StoryNovidade(
                      novidade: stories[_pagina],
                      cor: d.paleta.acento,
                      deitado: deitado,
                      aoAnterior: () => _irPara(_pagina - 1),
                      aoProxima: () => _irPara(_pagina + 1),
                    ),
                  ),
                  SizedBox(height: deitado ? 10 : 18),
                  BotaoPrincipal(
                    texto: ultima ? 'Começar' : 'Próximo',
                    icone: ultima ? Icons.play_arrow : Icons.arrow_forward,
                    cor: d.paleta.acento,
                    onPressed: ultima ? _fechar : () => _irPara(_pagina + 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cabeçalho das telas de atualização/tour: marca à esquerda,
/// versão e Pular (no tour) à direita, sem estourar em tela
/// estreita — a marca encolhe antes de qualquer corte.
class _CabecalhoAtualizacao extends StatelessWidget {
  const _CabecalhoAtualizacao({
    required this.versao,
    required this.cor,
    required this.deitado,
    this.aoPular,
  });

  final String versao;
  final Color cor;
  final bool deitado;
  final VoidCallback? aoPular;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: MarcaWordmark(tamanho: deitado ? 26 : 32, corAcento: cor),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Selo(texto: 'Versão $versao', cor: cor),
        if (aoPular != null) ...[
          const SizedBox(width: 10),
          Vidro(
            cor: ShemaColors.superficieLimpa,
            raio: BorderRadius.circular(999),
            alphaTopo: .62,
            alphaBase: .52,
            desfoque: 10,
            bordaCor: cor,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            onTap: aoPular,
            child: const Text(
              'Pular',
              style: TextStyle(
                color: ShemaColors.marfim,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Barrinhas de stories no topo: uma por novidade, a atual cheia
/// na cor do tempo, as outras apagadas. Tocar pula para aquela.
class _SegmentosStories extends StatelessWidget {
  const _SegmentosStories({
    required this.total,
    required this.atual,
    required this.cor,
    this.aoTocar,
  });

  final int total;
  final int atual;
  final Color cor;
  final void Function(int pagina)? aoTocar;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: aoTocar == null ? null : () => aoTocar!(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Container(
                  height: 5,
                  decoration: BoxDecoration(
                    color: i <= atual
                        ? cor
                        : ShemaColors.marfim.withValues(alpha: .28),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: i == atual
                        ? [
                            BoxShadow(
                              color: cor.withValues(alpha: .75),
                              blurRadius: 10,
                              spreadRadius: 1,
                            ),
                          ]
                        : const [],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Uma story: imagem da tela nova em moldura de vidro com bordinha
/// na cor do tempo, título e descrição embaixo sobre superfície
/// opaca (leitura garantida), tocar nos lados ou arrastar passa.
/// Deitada, imagem à esquerda e texto à direita.
class _StoryNovidade extends StatelessWidget {
  const _StoryNovidade({
    required this.novidade,
    required this.cor,
    required this.deitado,
    required this.aoAnterior,
    required this.aoProxima,
  });

  final NovidadeAtualizacao novidade;
  final Color cor;
  final bool deitado;
  final VoidCallback aoAnterior;
  final VoidCallback aoProxima;

  @override
  Widget build(BuildContext context) {
    final imagem = ClipRRect(
      // Raio concêntrico com o card (28 menos o respiro de 14):
      // a imagem acompanha o arredondamento do canto.
      borderRadius: BorderRadius.circular(14),
      child: _ImagemNovidade(novidade: novidade, cor: cor, deitado: deitado),
    );
    final texto = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          novidade.titulo,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: estiloTitulo(deitado ? 24 : 28),
        ),
        if (novidade.descricao.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            novidade.descricao,
            textAlign: TextAlign.center,
            maxLines: deitado ? 4 : 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16.5,
              height: 1.3,
              fontWeight: FontWeight.w600,
              color: ShemaColors.marfim,
            ),
          ),
        ],
      ],
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (detalhes) {
        final largura = context.size?.width ?? 0;
        if (detalhes.localPosition.dx < largura * .32) {
          aoAnterior();
        } else {
          aoProxima();
        }
      },
      onHorizontalDragEnd: (detalhes) {
        final velocidade = detalhes.primaryVelocity ?? 0;
        if (velocidade < -180) aoProxima();
        if (velocidade > 180) aoAnterior();
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (filho, animacao) => FadeTransition(
          opacity: animacao,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(.06, 0),
              end: Offset.zero,
            ).animate(animacao),
            child: filho,
          ),
        ),
        child: Container(
          key: ValueKey('${novidade.titulo}|${novidade.imagem}'),
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: ShemaColors.superficieLimpa.withValues(alpha: .9),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: cor, width: 1.4),
            boxShadow: sombrasFlutuantes(cor, elevacao: 1.2),
          ),
          child: deitado
              ? Row(
                  children: [
                    Expanded(flex: 5, child: imagem),
                    const SizedBox(width: 18),
                    Expanded(flex: 4, child: texto),
                  ],
                )
              : Column(
                  children: [
                    Expanded(child: imagem),
                    const SizedBox(height: 16),
                    texto,
                    const SizedBox(height: 4),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Imagem da novidade: print da tela nova. Asset de
/// `assets/novidades/` é buscado no GitHub pela versão antiga (que
/// ainda não o tem embutido) e cai para o asset embutido na versão
/// nova/sem internet; URL https vai direto; sem imagem ou com
/// erro, arte da casa com o símbolo — nunca buraco nem texto
/// ilegível sobre transparência.
class _ImagemNovidade extends StatelessWidget {
  const _ImagemNovidade({
    required this.novidade,
    required this.cor,
    required this.deitado,
  });

  final NovidadeAtualizacao novidade;
  final Color cor;
  final bool deitado;

  Widget _reserva(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/intencoes/fe.webp',
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) =>
              const ColoredBox(color: ShemaColors.superficieLimpa),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x66000000), Color(0x99000000)],
            ),
          ),
        ),
        Center(child: SimboloShema(tamanho: 120, corSol: cor)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final caminho = novidade.imagem.trim();
    // Print de tela em pé: inteiro, sem cortar as bordas. Deitado,
    // preenche a moldura larga com o miolo da tela.
    const ajustePrint = BoxFit.contain;
    if (caminho.startsWith('https://')) {
      return ColoredBox(
        color: ShemaColors.fundoLimpo,
        child: Image.network(
          caminho,
          fit: ajustePrint,
          width: double.infinity,
          height: double.infinity,
          loadingBuilder: (context, filho, progresso) =>
              progresso == null ? filho : _reserva(context),
          errorBuilder: (context, _, _) => _reserva(context),
        ),
      );
    }
    if (caminho.startsWith('assets/novidades/')) {
      // Versão nova: o print já vem embutido e abre na hora, sem
      // internet. Versão antiga, que ainda não o tem: o erro do
      // asset cai para o mesmo print no GitHub.
      return ColoredBox(
        color: ShemaColors.fundoLimpo,
        child: Image.asset(
          caminho,
          fit: ajustePrint,
          width: double.infinity,
          height: double.infinity,
          frameBuilder: (context, filho, quadro, sincrono) =>
              quadro == null && !sincrono ? _reserva(context) : filho,
          errorBuilder: (context, _, _) => FutureBuilder<Uint8List?>(
            future: _buscaPrintNovidade(caminho),
            builder: (context, foto) {
              final bytes = foto.data;
              if (bytes == null) return _reserva(context);
              return Image.memory(
                bytes,
                fit: ajustePrint,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (_, _, _) => _reserva(context),
              );
            },
          ),
        ),
      );
    }
    if (caminho.startsWith('assets/')) {
      return Image.asset(
        caminho,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, _, _) => _reserva(context),
      );
    }
    return _reserva(context);
  }
}

/// Print da novidade: mora em base64 (`assets/novidades_b64/`),
/// embutido no APK novo; na versão antiga, busca o mesmo arquivo
/// no GitHub para a prévia.
Future<Uint8List?> _buscaPrintNovidade(String caminho) async {
  final nome = caminho.split('/').last.replaceAll('.webp', '.b64');
  // Versão nova: o print vai embutido em base64 e abre sem internet.
  try {
    final embutido = await rootBundle.loadString('assets/novidades_b64/$nome');
    return base64Decode(embutido.trim());
  } catch (_) {
    // Versão antiga sem o print: busca no GitHub abaixo.
  }
  // Rota privada primeiro (repo privado não serve raw público);
  // a reserva raw só vale durante a transição.
  try {
    final conta = ClienteIaFicha();
    final token = await conta.tokenValido();
    if (token != null && token.isNotEmpty) {
      final clientePrivado = HttpClient()
        ..connectionTimeout = const Duration(seconds: 15);
      try {
        final pedido = await clientePrivado.getUrl(
          Uri.parse(conta.config.endpointAtualizacaoPrint(nome)),
        );
        pedido.headers.set('Authorization', 'Bearer $token');
        final resposta = await pedido.close();
        if (resposta.statusCode == 200) {
          final texto = await resposta.transform(utf8.decoder).join();
          return base64Decode(texto.trim());
        }
        await resposta.drain<void>();
      } finally {
        clientePrivado.close(force: true);
      }
    }
  } catch (_) {
    // Cai para a reserva pública abaixo.
  }
  final cliente = HttpClient()..connectionTimeout = const Duration(seconds: 15);
  try {
    final pedido = await cliente.getUrl(
      Uri.parse(
        'https://raw.githubusercontent.com/cainalo/shema/main/assets/novidades_b64/$nome',
      ),
    );
    final resposta = await pedido.close();
    if (resposta.statusCode != 200) return null;
    final texto = await resposta.transform(utf8.decoder).join();
    return base64Decode(texto.trim());
  } catch (_) {
    return null;
  } finally {
    cliente.close(force: true);
  }
}
