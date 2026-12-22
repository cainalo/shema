/// Notificações diárias do Dabar: Liturgia do dia, terço e exame
/// da noite, com horário escolhido em Configurações.
///
/// Sem servidor: agenda os próximos 30 dias no próprio aparelho
/// (o corpo da Liturgia muda a cada dia) e reagenda a cada abertura
/// do app, então a fila nunca acaba. Agendamento inexato de
/// propósito, como nos avisos de celebração.
library;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_dados;
import 'package:timezone/timezone.dart' as tz;

import 'liturgia.dart';
import 'theme.dart';

enum TipoNotificacao { liturgia, terco, exame }

class PreferenciasNotificacao {
  const PreferenciasNotificacao({
    this.liturgia = true,
    this.terco = false,
    this.exame = false,
    this.horaLiturgia = 7 * 60,
    this.horaTerco = 18 * 60,
    this.horaExame = 21 * 60 + 30,
  });

  final bool liturgia;
  final bool terco;
  final bool exame;

  /// Minutos desde a meia-noite.
  final int horaLiturgia;
  final int horaTerco;
  final int horaExame;

  bool ligada(TipoNotificacao tipo) => switch (tipo) {
    TipoNotificacao.liturgia => liturgia,
    TipoNotificacao.terco => terco,
    TipoNotificacao.exame => exame,
  };

  int hora(TipoNotificacao tipo) => switch (tipo) {
    TipoNotificacao.liturgia => horaLiturgia,
    TipoNotificacao.terco => horaTerco,
    TipoNotificacao.exame => horaExame,
  };

  PreferenciasNotificacao copiar({
    bool? liturgia,
    bool? terco,
    bool? exame,
    int? horaLiturgia,
    int? horaTerco,
    int? horaExame,
  }) => PreferenciasNotificacao(
    liturgia: liturgia ?? this.liturgia,
    terco: terco ?? this.terco,
    exame: exame ?? this.exame,
    horaLiturgia: horaLiturgia ?? this.horaLiturgia,
    horaTerco: horaTerco ?? this.horaTerco,
    horaExame: horaExame ?? this.horaExame,
  );

  static Future<PreferenciasNotificacao> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferenciasNotificacao(
      liturgia: prefs.getBool('notif_liturgia') ?? true,
      terco: prefs.getBool('notif_terco') ?? false,
      exame: prefs.getBool('notif_exame') ?? false,
      horaLiturgia: prefs.getInt('notif_hora_liturgia') ?? 7 * 60,
      horaTerco: prefs.getInt('notif_hora_terco') ?? 18 * 60,
      horaExame: prefs.getInt('notif_hora_exame') ?? 21 * 60 + 30,
    );
  }

  Future<void> salvar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notif_liturgia', liturgia);
    await prefs.setBool('notif_terco', terco);
    await prefs.setBool('notif_exame', exame);
    await prefs.setInt('notif_hora_liturgia', horaLiturgia);
    await prefs.setInt('notif_hora_terco', horaTerco);
    await prefs.setInt('notif_hora_exame', horaExame);
  }
}

class NotificacaoPlanejada {
  const NotificacaoPlanejada({
    required this.id,
    required this.quando,
    required this.titulo,
    required this.corpo,
  });
  final int id;
  final DateTime quando;
  final String titulo;
  final String corpo;
}

/// Ids fixos, longe dos avisos de celebração: tipo × 1000 + dia.
int idNotificacao(TipoNotificacao tipo, int dia) =>
    910000 + tipo.index * 1000 + dia;

String formatarHora(int minutos) =>
    '${(minutos ~/ 60).toString().padLeft(2, '0')}:'
    '${(minutos % 60).toString().padLeft(2, '0')}';

/// Corpo da Liturgia de um dia: celebração, Evangelho e santo.
(String, String) textoLiturgia(DateTime dia) {
  final l = liturgiaDoDia(dia);
  final evangelho = l.leituras
      .where((leitura) => leitura.rotulo.toLowerCase().contains('evangelho'))
      .firstOrNull;
  final partes = [
    l.titulo,
    if (evangelho != null) 'Evangelho: ${evangelho.referencia}',
    if (l.santo.isNotEmpty) l.santo,
  ];
  return ('Liturgia do dia', partes.join(' · '));
}

/// Plano puro (testável): próximos [dias] dias de cada tipo ligado,
/// só momentos futuros.
List<NotificacaoPlanejada> planejarNotificacoes(
  PreferenciasNotificacao prefs, {
  DateTime? agora,
  int dias = 30,
}) {
  final base = agora ?? DateTime.now();
  final plano = <NotificacaoPlanejada>[];
  for (final tipo in TipoNotificacao.values) {
    if (!prefs.ligada(tipo)) continue;
    final minutos = prefs.hora(tipo);
    for (var d = 0; d < dias; d++) {
      final dia = DateTime(base.year, base.month, base.day + d);
      final quando = DateTime(
        dia.year,
        dia.month,
        dia.day,
        minutos ~/ 60,
        minutos % 60,
      );
      if (!quando.isAfter(base)) continue;
      final (titulo, corpo) = switch (tipo) {
        TipoNotificacao.liturgia => textoLiturgia(dia),
        TipoNotificacao.terco => (
          'Hora do terço',
          'Reza o terço de hoje com as tuas intenções.',
        ),
        TipoNotificacao.exame => (
          'Exame da noite',
          'Revê o dia diante de Deus antes de dormir.',
        ),
      };
      plano.add(
        NotificacaoPlanejada(
          id: idNotificacao(tipo, d),
          quando: quando,
          titulo: titulo,
          corpo: corpo,
        ),
      );
    }
  }
  return plano;
}

class NotificacoesDabar {
  NotificacoesDabar._();
  static final instancia = NotificacoesDabar._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _inicializado = false;

  bool get _suportado =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> _inicializar() async {
    if (_inicializado || !_suportado) return;
    try {
      tz_dados.initializeTimeZones();
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      _inicializado = true;
    } catch (_) {
      // Sem notificação neste aparelho; o resto segue normal.
    }
  }

  Future<bool> pedirPermissao() async {
    if (!_suportado) return false;
    await _inicializar();
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        return await _plugin
                .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin
                >()
                ?.requestNotificationsPermission() ??
            false;
      }
      return await _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, badge: true, sound: true) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static const _detalhes = NotificationDetails(
    android: AndroidNotificationDetails(
      'dabar_diario',
      'Liturgia e oração',
      channelDescription: 'Liturgia do dia, terço e exame da noite',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  /// Cancela a fila antiga e agenda a atual. Chamado ao abrir o app
  /// e a cada mudança nas Configurações.
  Future<void> reagendar([PreferenciasNotificacao? prefs]) async {
    if (!_suportado) return;
    await _inicializar();
    if (!_inicializado) return;
    try {
      for (final tipo in TipoNotificacao.values) {
        for (var d = 0; d < 31; d++) {
          await _plugin.cancel(id: idNotificacao(tipo, d));
        }
      }
      final plano = planejarNotificacoes(
        prefs ?? await PreferenciasNotificacao.carregar(),
      );
      for (final n in plano) {
        await _plugin.zonedSchedule(
          id: n.id,
          scheduledDate: tz.TZDateTime.from(n.quando, tz.local),
          notificationDetails: _detalhes,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: n.titulo,
          body: n.corpo,
        );
      }
    } catch (_) {
      // Permissão negada ou plugin indisponível: sem travar o app.
    }
  }

  /// Teste na hora, a partir das Configurações: pede permissão e
  /// mostra a Liturgia de hoje agora. `false` = sem permissão.
  Future<bool> testarAgora() async {
    if (!await pedirPermissao()) return false;
    await _inicializar();
    if (!_inicializado) return false;
    try {
      final (titulo, corpo) = textoLiturgia(DateTime.now());
      await _plugin.show(
        id: 919999,
        title: titulo,
        body: corpo,
        notificationDetails: _detalhes,
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// Configurações → Notificações: liga/desliga e horário de cada
/// aviso, com teste na hora. Sem letrinha miúda.
class NotificacoesScreen extends StatefulWidget {
  const NotificacoesScreen({super.key});

  @override
  State<NotificacoesScreen> createState() => _NotificacoesScreenState();
}

class _NotificacoesScreenState extends State<NotificacoesScreen> {
  PreferenciasNotificacao _prefs = const PreferenciasNotificacao();
  bool _carregado = false;

  @override
  void initState() {
    super.initState();
    PreferenciasNotificacao.carregar().then((prefs) {
      if (mounted) {
        setState(() {
          _prefs = prefs;
          _carregado = true;
        });
      }
    });
  }

  Future<void> _aplicar(PreferenciasNotificacao prefs) async {
    setState(() => _prefs = prefs);
    await prefs.salvar();
    await NotificacoesDabar.instancia.reagendar(prefs);
  }

  Future<void> _alternar(TipoNotificacao tipo, bool ligado) async {
    if (ligado) {
      final permitiu = await NotificacoesDabar.instancia.pedirPermissao();
      if (!permitiu && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permita as notificações para ser avisado'),
          ),
        );
        return;
      }
    }
    await _aplicar(switch (tipo) {
      TipoNotificacao.liturgia => _prefs.copiar(liturgia: ligado),
      TipoNotificacao.terco => _prefs.copiar(terco: ligado),
      TipoNotificacao.exame => _prefs.copiar(exame: ligado),
    });
  }

  Future<void> _escolherHora(TipoNotificacao tipo) async {
    final minutos = _prefs.hora(tipo);
    final escolhida = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutos ~/ 60, minute: minutos % 60),
    );
    if (escolhida == null) return;
    final total = escolhida.hour * 60 + escolhida.minute;
    await _aplicar(switch (tipo) {
      TipoNotificacao.liturgia => _prefs.copiar(horaLiturgia: total),
      TipoNotificacao.terco => _prefs.copiar(horaTerco: total),
      TipoNotificacao.exame => _prefs.copiar(horaExame: total),
    });
  }

  Widget _linha(TipoNotificacao tipo, String nome, IconData icone, Color cor) {
    final ligada = _prefs.ligada(tipo);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .04),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cor.withValues(alpha: .45)),
      ),
      padding: const EdgeInsets.fromLTRB(18, 8, 8, 8),
      child: Row(
        children: [
          Icon(icone, color: cor),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              nome,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
          TextButton(
            onPressed: ligada ? () => _escolherHora(tipo) : null,
            child: Text(
              formatarHora(_prefs.hora(tipo)),
              style: const TextStyle(fontSize: 17),
            ),
          ),
          Switch(
            value: ligada,
            onChanged: _carregado ? (v) => _alternar(tipo, v) : null,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Cabecalho(titulo: 'Notificações'),
              const SizedBox(height: 18),
              _linha(
                TipoNotificacao.liturgia,
                'Liturgia do dia',
                Icons.menu_book,
                ShemaColors.dourado,
              ),
              const SizedBox(height: 12),
              _linha(
                TipoNotificacao.terco,
                'Terço',
                Icons.favorite,
                ShemaColors.vinho,
              ),
              const SizedBox(height: 12),
              _linha(
                TipoNotificacao.exame,
                'Exame da noite',
                Icons.nightlight_round,
                ShemaColors.azul,
              ),
              const Spacer(),
              BotaoPrincipal(
                texto: 'Testar agora',
                icone: Icons.notifications_active,
                cor: ShemaColors.oliva,
                onPressed: () async {
                  final ok = await NotificacoesDabar.instancia.testarAgora();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok
                            ? 'Notificação enviada — confere a barra de cima'
                            : 'Permita as notificações para ser avisado',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
