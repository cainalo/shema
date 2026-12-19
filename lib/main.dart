/// Shemá — a vida do Caminho, partilhada.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'screens.dart';
import 'sound.dart';
import 'store.dart';
import 'theme.dart';
import 'update.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  final store = ShemaStore();
  await store.carregar();
  ShemaSom.instancia.ligado = store.perfil.somLigado;
  runApp(ShemaApp(store: store));
}

class ShemaApp extends StatefulWidget {
  const ShemaApp({super.key, required this.store});
  final ShemaStore store;

  @override
  State<ShemaApp> createState() => _ShemaAppState();
}

class _ShemaAppState extends State<ShemaApp> with WidgetsBindingObserver {
  final _mensageiro = GlobalKey<ScaffoldMessengerState>();
  final _navegador = GlobalKey<NavigatorState>();
  bool _entrou = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final contexto = _navegador.currentContext;
      if (contexto == null) return;
      await checarAtualizacaoETour(contexto, widget.store);
      ShemaSom.instancia.trilhaHome();
      if (widget.store.moedasDoDia > 0) {
        _mensageiro.currentState?.showSnackBar(
          SnackBar(
            content: Text(
              'Paz! +${widget.store.moedasDoDia} moedas por voltar hoje.',
            ),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.paused ||
        estado == AppLifecycleState.inactive) {
      ShemaSom.instancia.pararTrilha();
    } else if (estado == AppLifecycleState.resumed) {
      ShemaSom.instancia.trilhaHome();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shemá',
      debugShowCheckedModeBanner: false,
      theme: shemaTheme(),
      scaffoldMessengerKey: _mensageiro,
      navigatorKey: _navegador,
      // Abertura em tela inteira com a ilustração do tempo; tocou, entrou.
      home: _entrou
          ? HomeScreen(store: widget.store)
          : AberturaShema(aoEntrar: () => setState(() => _entrou = true)),
    );
  }
}
