/// Aviso de atualização disponível (Cainã, 2026-12-23): quando
/// sai versão nova do Dabar, uma notificação local avisa uma
/// vez só por versão; tocando, abre direto a tela de
/// atualização. Linha própria em Configurações → Notificações,
/// ligada por padrão; permissão nunca é pedida fora dali.
///
/// Sem servidor de push, quem detecta é o próprio app: ao
/// abrir, ao voltar para ele, de tempos em tempos com ele
/// aberto e, com ele fechado, numa checagem periódica do
/// Android (WorkManager, a cada 6 horas, só com internet, em
/// horário inexato que o sistema escolhe para não gastar
/// bateria). Se o Android adiar a checagem, o aviso espera a
/// próxima — nunca sai duplicado.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import 'notificacoes.dart';
import 'update.dart';

/// Versão já avisada, para não repetir o mesmo aviso.
const _kVersaoAvisada = chaveVersaoAtualizacaoAvisada;

/// Última checagem feita com o app aberto/voltando, para não
/// consultar a release a cada troca de tela.
const _kUltimaChecagem = 'notif_atualizacao_ultima_checagem';

/// Intervalo mínimo entre checagens com o app aberto.
const intervaloChecagemAtualizacao = Duration(hours: 6);

/// Deve avisar? Só versão mais nova que a instalada, ainda não
/// avisada, com a preferência ligada. Puro e testável.
bool deveAvisarAtualizacao({
  required String versaoNova,
  required String versaoInstalada,
  required String versaoAvisada,
  required bool ligada,
}) {
  if (!ligada) return false;
  if (compararVersoes(versaoNova, versaoInstalada) <= 0) return false;
  return versaoAvisada != versaoNova;
}

/// A checagem já pode rodar de novo? Sem registro, pode.
bool checagemAtualizacaoVencida({
  required int ultimaChecagemMs,
  required DateTime agora,
  Duration intervalo = intervaloChecagemAtualizacao,
}) {
  if (ultimaChecagemMs <= 0) return true;
  return agora.millisecondsSinceEpoch - ultimaChecagemMs >=
      intervalo.inMilliseconds;
}

/// Confere se há versão nova e, havendo, manda o aviso uma vez
/// só por versão. Sem versão nova (já atualizou), cancela aviso
/// velho e limpa a marca. Devolve a atualização encontrada, se
/// houver, para quem chama poder abrir a tela dela.
///
/// [release] e [avisar] são só para teste; no app vale a busca
/// de verdade e a notificação local.
Future<AtualizacaoInfo?> verificarEAvisarAtualizacao({
  AtualizacaoInfo? release,
  bool buscarSeNulo = true,
  Future<bool> Function(String versao)? avisar,
  Future<void> Function()? cancelarAviso,
}) async {
  final info = await PackageInfo.fromPlatform();
  final instalada = '${info.version}+${info.buildNumber}';
  final encontrada =
      release ?? (buscarSeNulo ? await buscarReleaseMaisRecente() : null);
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt(_kUltimaChecagem, DateTime.now().millisecondsSinceEpoch);
  if (encontrada == null) return null;
  if (compararVersoes(encontrada.versao, instalada) <= 0) {
    // Já está na versão mais nova: nada de aviso velho na barra.
    final avisada = prefs.getString(_kVersaoAvisada) ?? '';
    if (avisada.isNotEmpty && compararVersoes(avisada, instalada) <= 0) {
      await prefs.remove(_kVersaoAvisada);
      await (cancelarAviso ??
          NotificacoesDabar.instancia.cancelarAvisoAtualizacao)();
    }
    return null;
  }
  final preferencias = await PreferenciasNotificacao.carregar();
  final deve = deveAvisarAtualizacao(
    versaoNova: encontrada.versao,
    versaoInstalada: instalada,
    versaoAvisada: prefs.getString(_kVersaoAvisada) ?? '',
    ligada: preferencias.atualizacaoDisponivel,
  );
  if (deve) {
    final mostrou =
        await (avisar ??
            NotificacoesDabar.instancia.avisarAtualizacaoDisponivel)(
          encontrada.versao,
        );
    // Só marca como avisada se o aviso saiu de verdade: sem
    // permissão, a próxima checagem tenta de novo.
    if (mostrou) await prefs.setString(_kVersaoAvisada, encontrada.versao);
  }
  return encontrada;
}

/// Checagem leve ao voltar para o app / com ele aberto: só
/// consulta a release se a última foi há 6 horas ou mais.
Future<void> verificarAtualizacaoSeVencida() async {
  try {
    final prefs = await PreferenciasNotificacao.carregar();
    if (!prefs.atualizacaoDisponivel) return;
    final compartilhadas = await SharedPreferences.getInstance();
    if (!checagemAtualizacaoVencida(
      ultimaChecagemMs: compartilhadas.getInt(_kUltimaChecagem) ?? 0,
      agora: DateTime.now(),
    )) {
      return;
    }
    await verificarEAvisarAtualizacao();
  } catch (_) {
    // Checagem em segundo plano nunca derruba o app.
  }
}

/// Nome da tarefa periódica no Android.
const tarefaChecagemAtualizacao = 'dabar-checar-atualizacao';

/// Entrada da checagem com o app fechado. Roda num isolate
/// próprio do WorkManager; só consulta a release e avisa.
@pragma('vm:entry-point')
void despachanteChecagemAtualizacao() {
  Workmanager().executeTask((tarefa, dados) async {
    WidgetsFlutterBinding.ensureInitialized();
    try {
      await verificarEAvisarAtualizacao();
    } catch (_) {
      // Sem internet ou sem permissão: a próxima checagem tenta.
    }
    return true;
  });
}

/// Agenda a checagem periódica com o app fechado: a cada 6
/// horas, só com internet, horário inexato do Android. Chamar
/// a cada abertura mantém a mesma tarefa, sem duplicar.
Future<void> agendarChecagemAtualizacao() async {
  try {
    await Workmanager().initialize(despachanteChecagemAtualizacao);
    await Workmanager().registerPeriodicTask(
      tarefaChecagemAtualizacao,
      tarefaChecagemAtualizacao,
      frequency: intervaloChecagemAtualizacao,
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
  } catch (_) {
    // Aparelho sem WorkManager: vale a checagem ao abrir/voltar.
  }
}
