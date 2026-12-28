import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/atualizacao_aviso.dart';
import 'package:shema/notificacoes.dart';
import 'package:shema/update.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Dabar',
      packageName: 'br.com.cainalo.shema',
      version: '2.31.4',
      buildNumber: '61',
      buildSignature: '',
    );
  });

  test('aviso de atualização ligado por padrão e copiável', () {
    const prefs = PreferenciasNotificacao();
    expect(prefs.atualizacaoDisponivel, isTrue);
    expect(
      prefs.copiar(atualizacaoDisponivel: false).atualizacaoDisponivel,
      isFalse,
    );
  });

  test('só avisa versão mais nova, uma vez, com preferência ligada', () {
    bool deve({
      String nova = '2.32.0+62',
      String avisada = '',
      bool ligada = true,
    }) => deveAvisarAtualizacao(
      versaoNova: nova,
      versaoInstalada: '2.31.4+61',
      versaoAvisada: avisada,
      ligada: ligada,
    );
    expect(deve(), isTrue);
    expect(deve(avisada: '2.32.0+62'), isFalse);
    expect(deve(nova: '2.31.4+61'), isFalse);
    expect(deve(nova: '2.31.3+60'), isFalse);
    expect(deve(ligada: false), isFalse);
    // Versão ainda mais nova depois da avisada avisa de novo.
    expect(deve(nova: '2.33.0+63', avisada: '2.32.0+62'), isTrue);
  });

  test('checagem com app aberto só de 6 em 6 horas', () {
    final agora = DateTime(2026, 12, 23, 18);
    expect(
      checagemAtualizacaoVencida(ultimaChecagemMs: 0, agora: agora),
      isTrue,
    );
    expect(
      checagemAtualizacaoVencida(
        ultimaChecagemMs: agora
            .subtract(const Duration(hours: 5))
            .millisecondsSinceEpoch,
        agora: agora,
      ),
      isFalse,
    );
    expect(
      checagemAtualizacaoVencida(
        ultimaChecagemMs: agora
            .subtract(const Duration(hours: 6))
            .millisecondsSinceEpoch,
        agora: agora,
      ),
      isTrue,
    );
  });

  test('detecta, avisa uma vez só e não repete na próxima checagem', () async {
    SharedPreferences.setMockInitialValues({});
    var avisos = 0;
    Future<bool> avisar(String versao) async {
      avisos++;
      expect(versao, '2.32.0+62');
      return true;
    }

    const release = AtualizacaoInfo(
      versao: '2.32.0+62',
      urlDownload: 'https://exemplo.invalid/Shema.apk',
    );
    final achada = await verificarEAvisarAtualizacao(
      release: release,
      avisar: avisar,
    );
    expect(achada?.versao, '2.32.0+62');
    expect(avisos, 1);

    await verificarEAvisarAtualizacao(release: release, avisar: avisar);
    expect(avisos, 1);
  });

  test('sem permissão não marca como avisada e tenta de novo', () async {
    SharedPreferences.setMockInitialValues({});
    var tentativas = 0;
    Future<bool> avisar(String versao) async {
      tentativas++;
      return tentativas > 1;
    }

    const release = AtualizacaoInfo(
      versao: '2.32.0+62',
      urlDownload: 'https://exemplo.invalid/Shema.apk',
    );
    await verificarEAvisarAtualizacao(release: release, avisar: avisar);
    await verificarEAvisarAtualizacao(release: release, avisar: avisar);
    expect(tentativas, 2);
    await verificarEAvisarAtualizacao(release: release, avisar: avisar);
    expect(tentativas, 2);
  });

  test('preferência desligada não avisa', () async {
    SharedPreferences.setMockInitialValues({
      'notif_atualizacao_disponivel': false,
    });
    var avisos = 0;
    await verificarEAvisarAtualizacao(
      release: const AtualizacaoInfo(
        versao: '2.32.0+62',
        urlDownload: 'https://exemplo.invalid/Shema.apk',
      ),
      avisar: (_) async {
        avisos++;
        return true;
      },
    );
    expect(avisos, 0);
  });

  test('já atualizou: cancela aviso velho e limpa a marca', () async {
    SharedPreferences.setMockInitialValues({
      chaveVersaoAtualizacaoAvisada: '2.31.4+61',
    });
    var cancelou = false;
    final achada = await verificarEAvisarAtualizacao(
      release: const AtualizacaoInfo(
        versao: '2.31.4+61',
        urlDownload: 'https://exemplo.invalid/Shema.apk',
      ),
      avisar: (_) async => true,
      cancelarAviso: () async => cancelou = true,
    );
    expect(achada, isNull);
    expect(cancelou, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(chaveVersaoAtualizacaoAvisada), isNull);
  });
}
