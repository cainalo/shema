/// Aviso local no aparelho quando a celebração estiver chegando.
///
/// Sem servidor: [FlutterLocalNotificationsPlugin] agenda no próprio
/// aparelho 1 dia antes e 2h antes de cada celebração marcada, se a
/// preparação estiver com o aviso ligado. Reagendar é idempotente (ids
/// estáveis por preparação/celebração/momento), então pode ser chamado
/// ao abrir o app, ao marcar data e ao receber a preparação pela sala.
///
/// Android usa agendamento inexato de propósito: dispensa a permissão
/// de alarme exato e o aviso pode atrasar alguns minutos no modo de
/// economia — para "amanhã" e "daqui a pouco" isso não muda nada.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_dados;
import 'package:timezone/timezone.dart' as tz;

import 'models.dart';
import 'preparacao_data.dart';

class AvisosCelebracao {
  AvisosCelebracao._();
  static final instancia = AvisosCelebracao._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _inicializado = false;

  bool get _suportado =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> inicializar() async {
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
      // Sem aviso neste aparelho; o resto do app segue normal.
    }
  }

  /// Pede a permissão de notificação. Só chamar no momento certo:
  /// quando a pessoa marca uma data futura com o aviso ligado.
  Future<bool> pedirPermissao() async {
    if (!_suportado) return false;
    await inicializar();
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

  /// Cancela os avisos de uma preparação e agenda os atuais.
  /// Celebrações além das atuais também são canceladas (índices até 7),
  /// para data apagada ou preparação trocada não deixar aviso órfão.
  Future<void> reagendarPreparacao(Preparacao preparacao) async {
    if (!_suportado) return;
    await inicializar();
    if (!_inicializado) return;
    try {
      // Índices 0-7: celebrações; 8: encontro de preparação.
      for (var c = 0; c < 9; c++) {
        for (var m = 0; m < 2; m++) {
          await _plugin.cancel(id: idAviso(preparacao.id, c, m));
        }
      }
      if (preparacao.avisoEncontroLigado &&
          preparacao.encontroDataHora != null) {
        final dataHora = preparacao.encontroDataHora!;
        final momentos = momentosAviso(dataHora);
        final quem = [
          for (final t in preparacao.encontroTarefas)
            if (t.responsavel.isNotEmpty) '${t.tarefa}: ${t.responsavel}',
        ].join(' · ');
        for (var m = 0; m < momentos.length; m++) {
          final momento = momentos[m];
          await _plugin.zonedSchedule(
            id: idAviso(preparacao.id, 8, m),
            scheduledDate: tz.TZDateTime.from(momento.quando, tz.local),
            notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(
                'celebracoes',
                'Celebrações',
                channelDescription:
                    'Aviso quando a preparação ou a celebração '
                    'estiver chegando',
                importance: Importance.high,
                priority: Priority.high,
              ),
              iOS: DarwinNotificationDetails(),
            ),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            title: momento.rotulo == 'amanhã'
                ? 'Preparação amanhã'
                : 'Preparação daqui a pouco',
            body:
                '${preparacao.nome} · ${formatarDataHora(dataHora)}'
                '${quem.isEmpty ? '' : ' · $quem'}',
            payload: preparacao.id,
          );
        }
      }
      if (!preparacao.avisoLigado) return;
      for (var c = 0; c < preparacao.celebracoes.length; c++) {
        final celebracao = preparacao.celebracoes[c];
        final dataHora = celebracao.dataHora;
        if (dataHora == null) continue;
        final momentos = momentosAviso(dataHora);
        for (var m = 0; m < momentos.length; m++) {
          final momento = momentos[m];
          await _plugin.zonedSchedule(
            id: idAviso(preparacao.id, c, m),
            // TZDateTime.from preserva o instante; o fuso local do
            // aparelho já está embutido no DateTime de origem.
            scheduledDate: tz.TZDateTime.from(momento.quando, tz.local),
            notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(
                'celebracoes',
                'Celebrações',
                channelDescription:
                    'Aviso quando a celebração estiver chegando',
                importance: Importance.high,
                priority: Priority.high,
              ),
              iOS: DarwinNotificationDetails(),
            ),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            title: momento.rotulo == 'amanhã'
                ? 'Celebração amanhã'
                : 'Celebração daqui a pouco',
            body:
                '${preparacao.nome} · ${celebracao.titulo} · '
                '${formatarDataHora(dataHora)}',
            payload: preparacao.id,
          );
        }
      }
    } catch (_) {
      // Permissão negada ou plugin indisponível: sem aviso, sem travar.
    }
  }

  /// Apaga os avisos de uma preparação excluída, sem deixar órfão.
  Future<void> cancelarPreparacao(String preparacaoId) async {
    if (!_suportado) return;
    await inicializar();
    if (!_inicializado) return;
    try {
      for (var c = 0; c < 9; c++) {
        for (var m = 0; m < 2; m++) {
          await _plugin.cancel(id: idAviso(preparacaoId, c, m));
        }
      }
    } catch (_) {
      // Sem plugin ou sem permissão: nada a cancelar.
    }
  }

  Future<void> reagendarTodas(List<Preparacao> preparacoes) async {
    for (final p in preparacoes) {
      await reagendarPreparacao(p);
    }
  }
}
