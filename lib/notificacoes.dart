/// Notificações do Dabar, por tipos: Orações (rotina do dia),
/// Liturgia, Fichas (aviso de ficha pronta quando a reconstrução
/// volta pela ponte — Cainã, 2026-12-22) e Atualização (aviso
/// de versão nova disponível — Cainã, 2026-12-23).
///
/// Rotina de orações recomendada (Cainã, 2026-12-22): guia ao
/// longo do dia com horários tradicionais — Angelus às 06:00,
/// 12:00 e 18:00 (no Tempo Pascal, Regina Caeli), Hora da
/// Misericórdia às 15:00 — sem ser Liturgia das Horas. Só o
/// Angelus do meio-dia nasce ligado, como ele pediu; o resto do
/// plano vem marcado como recomendado, desligado, para ele ligar
/// o que quiser. Liturgia do dia (07:00) já nascia ligada.
///
/// Sem servidor: agenda os próximos 30 dias no próprio aparelho
/// (o corpo da Liturgia e o Angelus/Regina Caeli mudam com o dia)
/// e reagenda a cada abertura do app, então a fila nunca acaba.
/// Agendamento inexato de propósito, como nos avisos de
/// celebração. Tocando no aviso, abre direto a oração.
library;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_dados;
import 'package:timezone/timezone.dart' as tz;

import 'liturgia.dart';
import 'theme.dart';

/// Tipos agendáveis. Os três primeiros já existiam — a ordem não
/// muda, porque o índice entra no id da notificação.
enum TipoNotificacao {
  liturgia,
  terco,
  exame,
  oferecimento,
  angelusManha,
  angelusMeioDia,
  misericordia,
  angelusTarde,
}

extension TipoNotificacaoRotina on TipoNotificacao {
  /// Nome na rotina do dia.
  String get nome => switch (this) {
    TipoNotificacao.liturgia => 'Liturgia do dia',
    TipoNotificacao.terco => 'Terço',
    TipoNotificacao.exame => 'Exame da noite',
    TipoNotificacao.oferecimento => 'Oferecimento do dia',
    TipoNotificacao.angelusManha => 'Angelus da manhã',
    TipoNotificacao.angelusMeioDia => 'Angelus',
    TipoNotificacao.misericordia => 'Hora da Misericórdia',
    TipoNotificacao.angelusTarde => 'Angelus da tarde',
  };

  /// Oração que o item abre ao tocar (null = tela própria).
  String? get oracaoId => switch (this) {
    TipoNotificacao.oferecimento => 'oferecimento-do-dia',
    TipoNotificacao.angelusManha ||
    TipoNotificacao.angelusMeioDia ||
    TipoNotificacao.angelusTarde => 'angelus',
    TipoNotificacao.misericordia => 'hora-da-misericordia',
    TipoNotificacao.exame => 'exame-da-noite',
    TipoNotificacao.liturgia || TipoNotificacao.terco => null,
  };

  bool get ehAngelus =>
      this == TipoNotificacao.angelusManha ||
      this == TipoNotificacao.angelusMeioDia ||
      this == TipoNotificacao.angelusTarde;

  /// Item do plano recomendado (marcado na rotina). Os Angelus
  /// da manhã e da tarde são opcionais: o do meio-dia é o que o
  /// Cainã pediu ligado, e às 18:00 o plano traz o Terço.
  bool get recomendado => switch (this) {
    TipoNotificacao.angelusManha || TipoNotificacao.angelusTarde => false,
    _ => true,
  };
}

/// No Tempo Pascal o Angelus dá lugar ao Regina Caeli.
bool ehTempoPascal(DateTime dia) => liturgiaDoDia(dia).tempo == 'Tempo Pascal';

class PreferenciasNotificacao {
  const PreferenciasNotificacao({
    this.liturgia = true,
    this.terco = false,
    this.exame = false,
    this.oferecimento = false,
    this.angelusManha = false,
    this.angelusMeioDia = true,
    this.misericordia = false,
    this.angelusTarde = false,
    this.fichaPronta = true,
    this.atualizacaoDisponivel = true,
    this.horaLiturgia = 7 * 60,
    this.horaTerco = 18 * 60,
    this.horaExame = 21 * 60 + 30,
    this.horaOferecimento = 6 * 60 + 30,
    this.horaAngelusManha = 6 * 60,
    this.horaAngelusMeioDia = 12 * 60,
    this.horaMisericordia = 15 * 60,
    this.horaAngelusTarde = 18 * 60,
  });

  final bool liturgia;
  final bool terco;
  final bool exame;
  final bool oferecimento;
  final bool angelusManha;
  final bool angelusMeioDia;
  final bool misericordia;
  final bool angelusTarde;

  /// Avisa quando a ficha reconstruída volta pela ponte e o app
  /// salva Digital+Transcrita na página do canto.
  final bool fichaPronta;

  /// Avisa quando há versão nova do Dabar para baixar.
  final bool atualizacaoDisponivel;

  /// Minutos desde a meia-noite.
  final int horaLiturgia;
  final int horaTerco;
  final int horaExame;
  final int horaOferecimento;
  final int horaAngelusManha;
  final int horaAngelusMeioDia;
  final int horaMisericordia;
  final int horaAngelusTarde;

  bool ligada(TipoNotificacao tipo) => switch (tipo) {
    TipoNotificacao.liturgia => liturgia,
    TipoNotificacao.terco => terco,
    TipoNotificacao.exame => exame,
    TipoNotificacao.oferecimento => oferecimento,
    TipoNotificacao.angelusManha => angelusManha,
    TipoNotificacao.angelusMeioDia => angelusMeioDia,
    TipoNotificacao.misericordia => misericordia,
    TipoNotificacao.angelusTarde => angelusTarde,
  };

  int hora(TipoNotificacao tipo) => switch (tipo) {
    TipoNotificacao.liturgia => horaLiturgia,
    TipoNotificacao.terco => horaTerco,
    TipoNotificacao.exame => horaExame,
    TipoNotificacao.oferecimento => horaOferecimento,
    TipoNotificacao.angelusManha => horaAngelusManha,
    TipoNotificacao.angelusMeioDia => horaAngelusMeioDia,
    TipoNotificacao.misericordia => horaMisericordia,
    TipoNotificacao.angelusTarde => horaAngelusTarde,
  };

  PreferenciasNotificacao copiar({
    bool? liturgia,
    bool? terco,
    bool? exame,
    bool? oferecimento,
    bool? angelusManha,
    bool? angelusMeioDia,
    bool? misericordia,
    bool? angelusTarde,
    bool? fichaPronta,
    bool? atualizacaoDisponivel,
    int? horaLiturgia,
    int? horaTerco,
    int? horaExame,
    int? horaOferecimento,
    int? horaAngelusManha,
    int? horaAngelusMeioDia,
    int? horaMisericordia,
    int? horaAngelusTarde,
  }) => PreferenciasNotificacao(
    liturgia: liturgia ?? this.liturgia,
    terco: terco ?? this.terco,
    exame: exame ?? this.exame,
    oferecimento: oferecimento ?? this.oferecimento,
    angelusManha: angelusManha ?? this.angelusManha,
    angelusMeioDia: angelusMeioDia ?? this.angelusMeioDia,
    misericordia: misericordia ?? this.misericordia,
    angelusTarde: angelusTarde ?? this.angelusTarde,
    fichaPronta: fichaPronta ?? this.fichaPronta,
    atualizacaoDisponivel: atualizacaoDisponivel ?? this.atualizacaoDisponivel,
    horaLiturgia: horaLiturgia ?? this.horaLiturgia,
    horaTerco: horaTerco ?? this.horaTerco,
    horaExame: horaExame ?? this.horaExame,
    horaOferecimento: horaOferecimento ?? this.horaOferecimento,
    horaAngelusManha: horaAngelusManha ?? this.horaAngelusManha,
    horaAngelusMeioDia: horaAngelusMeioDia ?? this.horaAngelusMeioDia,
    horaMisericordia: horaMisericordia ?? this.horaMisericordia,
    horaAngelusTarde: horaAngelusTarde ?? this.horaAngelusTarde,
  );

  PreferenciasNotificacao copiarTipo(
    TipoNotificacao tipo, {
    bool? ligado,
    int? hora,
  }) => switch (tipo) {
    TipoNotificacao.liturgia => copiar(liturgia: ligado, horaLiturgia: hora),
    TipoNotificacao.terco => copiar(terco: ligado, horaTerco: hora),
    TipoNotificacao.exame => copiar(exame: ligado, horaExame: hora),
    TipoNotificacao.oferecimento => copiar(
      oferecimento: ligado,
      horaOferecimento: hora,
    ),
    TipoNotificacao.angelusManha => copiar(
      angelusManha: ligado,
      horaAngelusManha: hora,
    ),
    TipoNotificacao.angelusMeioDia => copiar(
      angelusMeioDia: ligado,
      horaAngelusMeioDia: hora,
    ),
    TipoNotificacao.misericordia => copiar(
      misericordia: ligado,
      horaMisericordia: hora,
    ),
    TipoNotificacao.angelusTarde => copiar(
      angelusTarde: ligado,
      horaAngelusTarde: hora,
    ),
  };

  static Future<PreferenciasNotificacao> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferenciasNotificacao(
      liturgia: prefs.getBool('notif_liturgia') ?? true,
      terco: prefs.getBool('notif_terco') ?? false,
      exame: prefs.getBool('notif_exame') ?? false,
      oferecimento: prefs.getBool('notif_oferecimento') ?? false,
      angelusManha: prefs.getBool('notif_angelus_manha') ?? false,
      angelusMeioDia: prefs.getBool('notif_angelus_meio_dia') ?? true,
      misericordia: prefs.getBool('notif_misericordia') ?? false,
      angelusTarde: prefs.getBool('notif_angelus_tarde') ?? false,
      fichaPronta: prefs.getBool('notif_ficha_pronta') ?? true,
      atualizacaoDisponivel:
          prefs.getBool('notif_atualizacao_disponivel') ?? true,
      horaLiturgia: prefs.getInt('notif_hora_liturgia') ?? 7 * 60,
      horaTerco: prefs.getInt('notif_hora_terco') ?? 18 * 60,
      horaExame: prefs.getInt('notif_hora_exame') ?? 21 * 60 + 30,
      horaOferecimento: prefs.getInt('notif_hora_oferecimento') ?? 6 * 60 + 30,
      horaAngelusManha: prefs.getInt('notif_hora_angelus_manha') ?? 6 * 60,
      horaAngelusMeioDia:
          prefs.getInt('notif_hora_angelus_meio_dia') ?? 12 * 60,
      horaMisericordia: prefs.getInt('notif_hora_misericordia') ?? 15 * 60,
      horaAngelusTarde: prefs.getInt('notif_hora_angelus_tarde') ?? 18 * 60,
    );
  }

  Future<void> salvar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notif_liturgia', liturgia);
    await prefs.setBool('notif_terco', terco);
    await prefs.setBool('notif_exame', exame);
    await prefs.setBool('notif_oferecimento', oferecimento);
    await prefs.setBool('notif_angelus_manha', angelusManha);
    await prefs.setBool('notif_angelus_meio_dia', angelusMeioDia);
    await prefs.setBool('notif_misericordia', misericordia);
    await prefs.setBool('notif_angelus_tarde', angelusTarde);
    await prefs.setBool('notif_ficha_pronta', fichaPronta);
    await prefs.setBool('notif_atualizacao_disponivel', atualizacaoDisponivel);
    await prefs.setInt('notif_hora_liturgia', horaLiturgia);
    await prefs.setInt('notif_hora_terco', horaTerco);
    await prefs.setInt('notif_hora_exame', horaExame);
    await prefs.setInt('notif_hora_oferecimento', horaOferecimento);
    await prefs.setInt('notif_hora_angelus_manha', horaAngelusManha);
    await prefs.setInt('notif_hora_angelus_meio_dia', horaAngelusMeioDia);
    await prefs.setInt('notif_hora_misericordia', horaMisericordia);
    await prefs.setInt('notif_hora_angelus_tarde', horaAngelusTarde);
  }
}

class NotificacaoPlanejada {
  const NotificacaoPlanejada({
    required this.id,
    required this.quando,
    required this.titulo,
    required this.corpo,
    required this.payload,
    this.oracao = false,
  });
  final int id;
  final DateTime quando;
  final String titulo;
  final String corpo;

  /// Para onde o toque leva: `oracao:<id>`, `liturgia`, `terco`.
  final String payload;

  /// Canal próprio das orações da rotina.
  final bool oracao;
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

/// Título, corpo e destino de um item da rotina num dia dado.
/// No Tempo Pascal, os horários do Angelus viram Regina Caeli.
(String, String, String) textoRotina(TipoNotificacao tipo, DateTime dia) {
  if (tipo.ehAngelus && ehTempoPascal(dia)) {
    return (
      'Regina Caeli',
      'Rainha do céu, alegrai-vos, aleluia.',
      'oracao:regina-caeli',
    );
  }
  return switch (tipo) {
    TipoNotificacao.liturgia => (
      textoLiturgia(dia).$1,
      textoLiturgia(dia).$2,
      'liturgia',
    ),
    TipoNotificacao.terco => (
      'Hora do terço',
      'Reza o terço de hoje com as tuas intenções.',
      'terco',
    ),
    TipoNotificacao.exame => (
      'Exame da noite',
      'Revê o dia diante de Deus antes de dormir.',
      'oracao:exame-da-noite',
    ),
    TipoNotificacao.oferecimento => (
      'Oferecimento do dia',
      'Oferece a Deus as orações, obras, alegrias e sofrimentos de hoje.',
      'oracao:oferecimento-do-dia',
    ),
    TipoNotificacao.angelusManha ||
    TipoNotificacao.angelusMeioDia ||
    TipoNotificacao.angelusTarde => (
      'Angelus',
      'O anjo do Senhor anunciou a Maria.',
      'oracao:angelus',
    ),
    TipoNotificacao.misericordia => (
      'Hora da Misericórdia',
      'Jesus, eu confio em vós.',
      'oracao:hora-da-misericordia',
    ),
  };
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
      final (titulo, corpo, payload) = textoRotina(tipo, dia);
      plano.add(
        NotificacaoPlanejada(
          id: idNotificacao(tipo, d),
          quando: quando,
          titulo: titulo,
          corpo: corpo,
          payload: payload,
          oracao: tipo != TipoNotificacao.liturgia,
        ),
      );
    }
  }
  plano.sort((a, b) => a.quando.compareTo(b.quando));
  return plano;
}

/// Versão já avisada na notificação de atualização, para não
/// repetir o mesmo aviso a cada abertura.
const chaveVersaoAtualizacaoAvisada = 'notif_atualizacao_versao_avisada';

class NotificacoesDabar {
  NotificacoesDabar._();
  static final instancia = NotificacoesDabar._();

  /// Quem abre a página do canto ao tocar no aviso de ficha
  /// pronta (o main registra com o navegador dele). Recebe o
  /// nome exato do canto.
  static void Function(String nomeCanto)? aoTocarFichaPronta;

  /// Quem abre a oração ao tocar no aviso da rotina. Recebe o
  /// id da oração (`angelus`, `regina-caeli`, ...).
  static void Function(String oracaoId)? aoTocarOracao;

  /// Quem abre a Liturgia / o terço ao tocar no aviso.
  static void Function()? aoTocarLiturgia;
  static void Function()? aoTocarTerco;

  /// Quem abre a tela de atualização ao tocar no aviso de
  /// versão nova. Recebe a versão avisada (ex.: `2.32.0+62`).
  static void Function(String versao)? aoTocarAtualizacao;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _inicializado = false;
  String? _payloadInicial;

  bool get _suportado =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  void _despachar(String payload) {
    if (payload.startsWith('canto:')) {
      aoTocarFichaPronta?.call(payload.substring('canto:'.length));
    } else if (payload.startsWith('oracao:')) {
      aoTocarOracao?.call(payload.substring('oracao:'.length));
    } else if (payload == 'liturgia') {
      aoTocarLiturgia?.call();
    } else if (payload == 'terco') {
      aoTocarTerco?.call();
    } else if (payload.startsWith('atualizacao:')) {
      aoTocarAtualizacao?.call(payload.substring('atualizacao:'.length));
    }
  }

  Future<void> _inicializar() async {
    if (_inicializado || !_suportado) return;
    try {
      tz_dados.initializeTimeZones();
      await _plugin.initialize(
        onDidReceiveNotificationResponse: (resposta) {
          _despachar(resposta.payload ?? '');
        },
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
      // App aberto pelo toque num aviso: guarda o destino para o
      // main processar depois de registrar quem abre cada tela.
      final lancamento = await _plugin.getNotificationAppLaunchDetails();
      if (lancamento?.didNotificationLaunchApp ?? false) {
        _payloadInicial = lancamento?.notificationResponse?.payload;
      }
    } catch (_) {
      // Sem notificação neste aparelho; o resto segue normal.
    }
  }

  /// Abre o destino do aviso que lançou o app, se houve. O main
  /// chama depois de registrar os `aoTocar...`.
  Future<void> processarToqueInicial() async {
    await _inicializar();
    final payload = _payloadInicial;
    _payloadInicial = null;
    if (payload != null && payload.isNotEmpty) _despachar(payload);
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

  static const _detalhesLiturgia = NotificationDetails(
    android: AndroidNotificationDetails(
      'dabar_diario',
      'Liturgia do dia',
      channelDescription: 'Liturgia diária com celebração e Evangelho',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  static const _detalhesOracoes = NotificationDetails(
    android: AndroidNotificationDetails(
      'dabar_oracoes',
      'Orações do dia',
      channelDescription: 'Rotina de orações ao longo do dia',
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
          notificationDetails: n.oracao ? _detalhesOracoes : _detalhesLiturgia,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: n.titulo,
          body: n.corpo,
          payload: n.payload,
        );
      }
    } catch (_) {
      // Permissão negada ou plugin indisponível: sem travar o app.
    }
  }

  /// Aviso imediato de ficha pronta (retorno da ponte salvo no
  /// aparelho). Respeita a preferência e a permissão já dada —
  /// nunca pede permissão aqui; pedir é só nas Configurações.
  /// Tocando, abre a página do canto (payload com o nome).
  Future<void> avisarFichaPronta(String nomeCanto) async {
    if (!_suportado) return;
    final prefs = await PreferenciasNotificacao.carregar();
    if (!prefs.fichaPronta) return;
    await _inicializar();
    if (!_inicializado) return;
    try {
      final permitido = defaultTargetPlatform == TargetPlatform.android
          ? await _plugin
                    .resolvePlatformSpecificImplementation<
                      AndroidFlutterLocalNotificationsPlugin
                    >()
                    ?.areNotificationsEnabled() ??
                false
          : (await _plugin
                        .resolvePlatformSpecificImplementation<
                          IOSFlutterLocalNotificationsPlugin
                        >()
                        ?.checkPermissions())
                    ?.isEnabled ??
                false;
      if (!permitido) return;
      await _plugin.show(
        // Um aviso por canto: repetir a mesma entrega troca o
        // aviso em vez de empilhar outro.
        id: 920000 + (nomeCanto.hashCode & 0x3ffff),
        title: 'Ficha pronta',
        body: nomeCanto,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'dabar_fichas',
            'Fichas dos cantos',
            channelDescription: 'Ficha reconstruída pronta na página do canto',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        payload: 'canto:$nomeCanto',
      );
    } catch (_) {
      // Sem permissão/plugin: a ficha já está salva, sem travar.
    }
  }

  /// Id fixo do aviso de atualização: versão nova troca o aviso
  /// em vez de empilhar outro, e atualizar cancela o mesmo id.
  static const idAvisoAtualizacao = 930000;

  Future<bool> _permitido() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.areNotificationsEnabled() ??
          false;
    }
    return (await _plugin
                .resolvePlatformSpecificImplementation<
                  IOSFlutterLocalNotificationsPlugin
                >()
                ?.checkPermissions())
            ?.isEnabled ??
        false;
  }

  /// Aviso imediato de atualização disponível. Respeita a
  /// preferência e a permissão já dada — nunca pede permissão
  /// aqui; pedir é só nas Configurações. Tocando, abre a tela
  /// de atualização. `true` só quando o aviso foi mostrado,
  /// para quem chama marcar a versão como já avisada.
  Future<bool> avisarAtualizacaoDisponivel(String versao) async {
    if (!_suportado) return false;
    final prefs = await PreferenciasNotificacao.carregar();
    if (!prefs.atualizacaoDisponivel) return false;
    await _inicializar();
    if (!_inicializado) return false;
    try {
      if (!await _permitido()) return false;
      await _plugin.show(
        id: idAvisoAtualizacao,
        title: 'Atualização disponível',
        body: 'Versão ${versao.split('+').first} do Dabar',
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'dabar_atualizacao',
            'Atualização do Dabar',
            channelDescription: 'Versão nova do Dabar para baixar',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        payload: 'atualizacao:$versao',
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Tira o aviso de atualização da barra: já atualizou, ou a
  /// versão avisada não é mais a mais nova.
  Future<void> cancelarAvisoAtualizacao() async {
    if (!_suportado) return;
    await _inicializar();
    if (!_inicializado) return;
    try {
      await _plugin.cancel(id: idAvisoAtualizacao);
    } catch (_) {
      // Sem plugin: nada a cancelar.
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
        notificationDetails: _detalhesLiturgia,
        payload: 'liturgia',
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// Cor e ícone de cada item da rotina.
(IconData, Color) _visualTipo(TipoNotificacao tipo) => switch (tipo) {
  TipoNotificacao.liturgia => (Icons.menu_book, ShemaColors.dourado),
  TipoNotificacao.terco => (Icons.favorite, ShemaColors.vinho),
  TipoNotificacao.exame => (Icons.nightlight_round, ShemaColors.azul),
  TipoNotificacao.oferecimento => (Icons.wb_sunny, ShemaColors.terracota),
  TipoNotificacao.angelusManha => (Icons.wb_twilight, ShemaColors.douradoClaro),
  TipoNotificacao.angelusMeioDia => (
    Icons.notifications_active,
    ShemaColors.dourado,
  ),
  TipoNotificacao.misericordia => (Icons.favorite_border, ShemaColors.tijolo),
  TipoNotificacao.angelusTarde => (Icons.nights_stay, ShemaColors.ceu),
};

/// Nome do item hoje: no Tempo Pascal, Angelus vira Regina Caeli.
String nomeTipoHoje(TipoNotificacao tipo, [DateTime? dia]) {
  if (tipo.ehAngelus && ehTempoPascal(dia ?? DateTime.now())) {
    return 'Regina Caeli';
  }
  return tipo.nome;
}

/// Configurações → Notificações, por tipos: Orações (rotina do
/// dia), Liturgia, Fichas e Atualização. Sem letrinha miúda.
class NotificacoesScreen extends StatefulWidget {
  const NotificacoesScreen({
    super.key,
    this.aoAbrirOracao,
    this.aoAbrirLiturgia,
    this.aoAbrirTerco,
  });

  /// Abre a oração pelo id (quem chama conhece as telas).
  final void Function(String oracaoId)? aoAbrirOracao;
  final void Function()? aoAbrirLiturgia;
  final void Function()? aoAbrirTerco;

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

  Future<bool> _permitiu() async {
    final permitiu = await NotificacoesDabar.instancia.pedirPermissao();
    if (!permitiu && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Permita as notificações para ser avisado'),
        ),
      );
    }
    return permitiu;
  }

  Future<void> _alternar(TipoNotificacao tipo, bool ligado) async {
    if (ligado && !await _permitiu()) return;
    await _aplicar(_prefs.copiarTipo(tipo, ligado: ligado));
  }

  Future<void> _escolherHora(TipoNotificacao tipo) async {
    final minutos = _prefs.hora(tipo);
    final escolhida = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutos ~/ 60, minute: minutos % 60),
    );
    if (escolhida == null) return;
    await _aplicar(
      _prefs.copiarTipo(tipo, hora: escolhida.hour * 60 + escolhida.minute),
    );
  }

  Widget _secao(String titulo) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
    child: Text(
      titulo,
      textAlign: TextAlign.center,
      style: estiloTitulo(19, cor: ShemaColors.douradoClaro),
    ),
  );

  Widget _linha(TipoNotificacao tipo) {
    final (icone, cor) = _visualTipo(tipo);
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
              nomeTipoHoje(tipo),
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

  Widget _linhaFichaPronta() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .04),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ShemaColors.oliva.withValues(alpha: .45)),
      ),
      padding: const EdgeInsets.fromLTRB(18, 8, 8, 8),
      child: Row(
        children: [
          const Icon(Icons.library_music, color: ShemaColors.oliva),
          const SizedBox(width: 14),
          const Expanded(
            child: Text(
              'Ficha pronta',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
          Switch(
            value: _prefs.fichaPronta,
            onChanged: _carregado
                ? (ligado) async {
                    if (ligado && !await _permitiu()) return;
                    await _aplicar(_prefs.copiar(fichaPronta: ligado));
                  }
                : null,
          ),
        ],
      ),
    );
  }

  Widget _linhaAtualizacao() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .04),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ShemaColors.dourado.withValues(alpha: .45)),
      ),
      padding: const EdgeInsets.fromLTRB(18, 8, 8, 8),
      child: Row(
        children: [
          const Icon(Icons.system_update, color: ShemaColors.dourado),
          const SizedBox(width: 14),
          const Expanded(
            child: Text(
              'Atualização disponível',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
          Switch(
            value: _prefs.atualizacaoDisponivel,
            onChanged: _carregado
                ? (ligado) async {
                    if (ligado && !await _permitiu()) return;
                    await _aplicar(
                      _prefs.copiar(atualizacaoDisponivel: ligado),
                    );
                    if (!ligado) {
                      await NotificacoesDabar.instancia
                          .cancelarAvisoAtualizacao();
                    }
                  }
                : null,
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
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _secao('Orações'),
                      BotaoPrincipal(
                        texto: 'Rotina de orações',
                        icone: Icons.schedule,
                        cor: ShemaColors.vinho,
                        onPressed: _carregado
                            ? () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => RotinaOracoesScreen(
                                    prefs: _prefs,
                                    aoAplicar: _aplicar,
                                    aoAbrirOracao: widget.aoAbrirOracao,
                                    aoAbrirLiturgia: widget.aoAbrirLiturgia,
                                    aoAbrirTerco: widget.aoAbrirTerco,
                                  ),
                                ),
                              )
                            : null,
                      ),
                      _secao('Liturgia'),
                      _linha(TipoNotificacao.liturgia),
                      _secao('Fichas'),
                      _linhaFichaPronta(),
                      _secao('Atualização'),
                      _linhaAtualizacao(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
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

/// Rotina de orações: o plano recomendado ao longo do dia, em
/// linha do tempo. Cada item liga/desliga, o horário muda por
/// toque e tocar no nome abre a oração.
class RotinaOracoesScreen extends StatefulWidget {
  const RotinaOracoesScreen({
    super.key,
    required this.prefs,
    required this.aoAplicar,
    this.aoAbrirOracao,
    this.aoAbrirLiturgia,
    this.aoAbrirTerco,
  });

  final PreferenciasNotificacao prefs;
  final Future<void> Function(PreferenciasNotificacao) aoAplicar;
  final void Function(String oracaoId)? aoAbrirOracao;
  final void Function()? aoAbrirLiturgia;
  final void Function()? aoAbrirTerco;

  @override
  State<RotinaOracoesScreen> createState() => _RotinaOracoesScreenState();
}

class _RotinaOracoesScreenState extends State<RotinaOracoesScreen> {
  late PreferenciasNotificacao _prefs = widget.prefs;

  Future<void> _aplicar(PreferenciasNotificacao prefs) async {
    setState(() => _prefs = prefs);
    await widget.aoAplicar(prefs);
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
    await _aplicar(_prefs.copiarTipo(tipo, ligado: ligado));
  }

  Future<void> _escolherHora(TipoNotificacao tipo) async {
    final minutos = _prefs.hora(tipo);
    final escolhida = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutos ~/ 60, minute: minutos % 60),
    );
    if (escolhida == null) return;
    await _aplicar(
      _prefs.copiarTipo(tipo, hora: escolhida.hour * 60 + escolhida.minute),
    );
  }

  void _abrir(TipoNotificacao tipo) {
    final oracaoId = tipo.oracaoId;
    if (oracaoId != null) {
      // No Tempo Pascal, o Angelus abre o Regina Caeli.
      final id = tipo.ehAngelus && ehTempoPascal(DateTime.now())
          ? 'regina-caeli'
          : oracaoId;
      widget.aoAbrirOracao?.call(id);
    } else if (tipo == TipoNotificacao.liturgia) {
      widget.aoAbrirLiturgia?.call();
    } else if (tipo == TipoNotificacao.terco) {
      widget.aoAbrirTerco?.call();
    }
  }

  Widget _item(TipoNotificacao tipo, {required bool ultimo}) {
    final (icone, cor) = _visualTipo(tipo);
    final ligada = _prefs.ligada(tipo);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Linha do dia: fio dourado com o ponto de cada hora.
          SizedBox(
            width: 34,
            child: Column(
              children: [
                Container(
                  width: 13,
                  height: 13,
                  margin: const EdgeInsets.only(top: 22),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ligada ? cor : Colors.transparent,
                    border: Border.all(color: cor, width: 2),
                  ),
                ),
                if (!ultimo)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: ShemaColors.dourado.withValues(alpha: .35),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: ligada ? .06 : .03),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: cor.withValues(alpha: ligada ? .55 : .25),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(16, 2, 6, 2),
                child: Row(
                  children: [
                    Icon(icone, color: cor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: () => _abrir(tipo),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  nomeTipoHoje(tipo),
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (tipo.recomendado)
                                const Text(
                                  'Recomendado',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: ShemaColors.douradoClaro,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: ligada ? () => _escolherHora(tipo) : null,
                      child: Text(
                        formatarHora(_prefs.hora(tipo)),
                        style: const TextStyle(fontSize: 17),
                      ),
                    ),
                    Switch(value: ligada, onChanged: (v) => _alternar(tipo, v)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final itens = [...TipoNotificacao.values]
      ..sort((a, b) => _prefs.hora(a).compareTo(_prefs.hora(b)));
    return Scaffold(
      body: FundoShema(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Cabecalho(titulo: 'Rotina de orações'),
              const SizedBox(height: 18),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      for (var i = 0; i < itens.length; i++)
                        _item(itens[i], ultimo: i == itens.length - 1),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
