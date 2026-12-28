/// Dabar — a vida do Caminho, partilhada.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'atualizacao_aviso.dart';
import 'avisos.dart';
import 'cantos_caminho.dart';
import 'conta_dabar.dart';
import 'ficha_canto.dart';
import 'ficha_ia.dart';
import 'notificacoes.dart';
import 'oracoes.dart';
import 'biblia.dart';
import 'screens.dart';
import 'sound.dart';
import 'store.dart';
import 'tempo_liturgico.dart';
import 'theme.dart';
import 'update.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Tela inteira (decisão do Cainã, 2026-12-21): as barras do
  // Android recolhem e voltam ao passar o dedo na borda, sumindo
  // de novo sozinhas — immersiveSticky é exatamente esse gesto.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  // Sempre vertical (Cainã, 2026-12-22): o Dabar inteiro em pé.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final store = ShemaStore();
  await store.carregar();
  ShemaSom.instancia.ligado = store.perfil.somLigado;
  // Avisos das celebrações marcadas, reagendados a cada abertura.
  unawaited(AvisosCelebracao.instancia.reagendarTodas(store.preparacoes));
  // Liturgia/terço/exame: reagenda a fila de 30 dias a cada abertura.
  unawaited(NotificacoesDabar.instancia.reagendar());
  // Aviso de atualização disponível: checagem periódica com o
  // app fechado (Android, a cada 6 horas, só com internet).
  unawaited(agendarChecagemAtualizacao());
  runApp(ShemaApp(store: store));
}

class ShemaApp extends StatefulWidget {
  const ShemaApp({
    super.key,
    required this.store,
    this.clienteConta,
    this.checagemAbertura,
  });
  final ShemaStore store;

  /// Só para teste e print.
  final ClienteIaFicha? clienteConta;

  /// Só para teste: troca a checagem de tour/atualização da
  /// abertura. No app vale [checarAtualizacaoETour].
  final Future<void> Function(BuildContext, ShemaStore)? checagemAbertura;

  @override
  State<ShemaApp> createState() => _ShemaAppState();
}

class _ShemaAppState extends State<ShemaApp> with WidgetsBindingObserver {
  final _mensageiro = GlobalKey<ScaffoldMessengerState>();
  final _navegador = GlobalKey<NavigatorState>();
  bool _entrou = false;
  Timer? _timerFilaIa;
  Timer? _timerAtualizacao;
  bool _abrindoAtualizacao = false;
  bool _checagemAberturaPronta = false;
  bool? _contaPronta;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Tocar no aviso "Ficha pronta" abre a página do canto.
    NotificacoesDabar.aoTocarFichaPronta = (nomeCanto) {
      final canto = cantoDoCatalogo(nomeCanto);
      if (canto == null) return;
      _navegador.currentState?.push(
        MaterialPageRoute(
          builder: (_) => CantoCaminhoScreen(canto: canto, store: widget.store),
        ),
      );
    };
    // Tocar num aviso da rotina abre direto aquela oração; o da
    // Liturgia abre a Liturgia e o do terço, o terço guiado.
    NotificacoesDabar.aoTocarOracao = (oracaoId) {
      _navegador.currentState?.push(
        MaterialPageRoute(
          builder: (_) =>
              OracaoScreen(store: widget.store, oracao: oracaoPorId(oracaoId)),
        ),
      );
    };
    NotificacoesDabar.aoTocarLiturgia = () {
      _navegador.currentState?.push(
        MaterialPageRoute(builder: (_) => LiturgiaScreen(store: widget.store)),
      );
    };
    NotificacoesDabar.aoTocarTerco = () {
      _navegador.currentState?.push(
        MaterialPageRoute(
          builder: (_) => TercoInicioScreen(store: widget.store),
        ),
      );
    };
    // Tocar no aviso de atualização abre direto a tela dela.
    NotificacoesDabar.aoTocarAtualizacao = (versao) {
      unawaited(_abrirTelaAtualizacao());
    };
    // App aberto pelo toque num aviso: abre o destino agora que
    // quem abre cada tela já está registrado.
    unawaited(NotificacoesDabar.instancia.processarToqueInicial());
    // Login único: confere a sessão salva enquanto a abertura
    // está na tela; com sessão, entra direto sem pedir nada.
    (widget.clienteConta ?? ClienteIaFicha()).temSessao().then((tem) {
      if (mounted) setState(() => _contaPronta = tem);
    });
    // Enquanto a abertura está na tela, adiantar a leitura da Bíblia
    // (1,4 MB comprimidos): a página dela abre pronta, sem pagar
    // descompressão e interpretação no meio do gesto lateral.
    unawaited(Biblia.carregar().then((_) {}, onError: (_) {}));
    // Citações das fichas reconstruídas/embutidas viram ligação
    // canto ↔ leitura já na abertura (nota azul no versículo).
    unawaited(carregarCitacoesDasFichas().then((_) {}, onError: (_) {}));
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final contexto = _navegador.currentContext;
      if (contexto == null) return;
      // Tour da versão nova e atualização obrigatória vêm antes
      // de entrar: a abertura espera, sem deixar usar o app no
      // meio (Cainã, 2026-12-22).
      await (widget.checagemAbertura ?? checarAtualizacaoETour)(
        contexto,
        widget.store,
      );
      if (mounted) setState(() => _checagemAberturaPronta = true);
      ShemaSom.instancia.trilhaHome();
      // Fila das fichas sem reconstrução: verifica na abertura
      // e de tempos em tempos com o app aberto. A própria fila
      // segura a verificação quando os créditos acabaram.
      unawaited(_processarFilaIa());
      _timerFilaIa = Timer.periodic(
        const Duration(minutes: 15),
        (_) => unawaited(_processarFilaIa()),
      );
      // Com o app aberto por horas, confere de tempos em tempos
      // se saiu versão nova e avisa uma vez só por versão.
      _timerAtualizacao = Timer.periodic(
        const Duration(hours: 1),
        (_) => unawaited(verificarAtualizacaoSeVencida()),
      );
    });
  }

  @override
  void dispose() {
    _timerFilaIa?.cancel();
    _timerAtualizacao?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.paused ||
        estado == AppLifecycleState.inactive) {
      ShemaSom.instancia.appAtivo = false;
      ShemaSom.instancia.pararTrilha();
    } else if (estado == AppLifecycleState.resumed) {
      ShemaSom.instancia.appAtivo = true;
      // Voltando ao app, as barras do Android recolhem de novo.
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      ShemaSom.instancia.trilhaHome();
      unawaited(_processarFilaIa());
      // Voltou ao app depois de horas: se saiu versão nova,
      // avisa uma vez só (a tela bloqueante é da abertura).
      unawaited(verificarAtualizacaoSeVencida());
    }
  }

  /// Abre a tela de atualização a partir do toque no aviso,
  /// conferindo a release de verdade antes de mostrar.
  Future<void> _abrirTelaAtualizacao() async {
    if (_abrindoAtualizacao) return;
    _abrindoAtualizacao = true;
    try {
      final atualizacao = await verificarAtualizacao();
      final navegador = _navegador.currentState;
      if (atualizacao == null || navegador == null || !mounted) return;
      await navegador.push<void>(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) =>
              TelaAtualizacao(atualizacao: atualizacao, store: widget.store),
        ),
      );
    } catch (_) {
      // Sem internet: a próxima abertura mostra a tela de novo.
    } finally {
      _abrindoAtualizacao = false;
    }
  }

  Future<void> _processarFilaIa() async {
    try {
      final resumo = await FilaFichasIa.instancia.processar(
        avisarFichaPronta: NotificacoesDabar.instancia.avisarFichaPronta,
      );
      if (!mounted || resumo.concluidas == 0) return;
      final texto = resumo.concluidas == 1
          ? 'Ficha reconstruída: ${resumo.nomesConcluidos.first}'
          : '${resumo.concluidas} fichas reconstruídas automaticamente';
      _mensageiro.currentState?.showSnackBar(SnackBar(content: Text(texto)));
    } catch (_) {
      // Fila em segundo plano nunca derruba o app.
    }
  }

  @override
  Widget build(BuildContext context) {
    final decoracao = decoracaoDoDia();
    return MaterialApp(
      title: 'Dabar',
      debugShowCheckedModeBanner: false,
      theme: shemaTheme(decoracao.paleta),
      builder: (context, child) => TemaLiturgicoScope(
        paleta: decoracao.paleta,
        child: child ?? const SizedBox.shrink(),
      ),
      scaffoldMessengerKey: _mensageiro,
      navigatorKey: _navegador,
      // Abertura em tela inteira com a ilustração do tempo; tocou,
      // entrou. Na primeira vez cria a conta (login único, salvo
      // permanente); depois abre direto, sem pedir de novo.
      home: !_entrou
          ? AberturaShema(
              aguardando: !_checagemAberturaPronta,
              aoEntrar: () => setState(() => _entrou = true),
            )
          : _contaPronta == null
          ? const Scaffold(
              body: FundoShema(
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          : _contaPronta!
          ? HomeScreen(store: widget.store)
          : ContaDabarScreen(
              cliente: widget.clienteConta,
              aoEntrar: () => setState(() => _contaPronta = true),
            ),
    );
  }
}
