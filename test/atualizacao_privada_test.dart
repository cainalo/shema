// Rota privada de atualização (transição para o repositório
// privado): manifesto do backend vira AtualizacaoInfo com
// download pelo proxy e novidades do mesmo corpo da release;
// sessão só vai para a origem do backend, nunca para URL
// pública. Nenhum token do GitHub existe no app.
import 'package:flutter_test/flutter_test.dart';
import 'package:shema/ficha_ia.dart';
import 'package:shema/update.dart';

void main() {
  const config = ConfigIa(
    url: 'https://backend.exemplo',
    supabaseUrl: 'https://supabase.exemplo',
    supabaseKey: 'sb_publishable_x',
  );

  test('manifesto privado: versão, proxy de download e novidades', () {
    final info = atualizacaoDoManifestoPrivado({
      'versao': '2.27.0+53',
      'corpo': 'Shema-Version: 2.27.0+53\n'
          'Shema-Novidades:\n'
          '- Ficha na fila | Reconstrói sozinha | assets/novidades/fila.webp\n'
          '- Arte de Natal | Tema da época |\n',
    }, config: config);
    expect(info, isNotNull);
    expect(info!.versao, '2.27.0+53');
    expect(info.fonte, 'privada');
    expect(
      info.urlDownload,
      'https://backend.exemplo/api/public/atualizacao/apk',
    );
    expect(info.novidades.map((n) => n.titulo), [
      'Ficha na fila',
      'Arte de Natal',
    ]);
  });

  test('manifesto torto não vira atualização', () {
    expect(atualizacaoDoManifestoPrivado({}, config: config), isNull);
    expect(
      atualizacaoDoManifestoPrivado({'versao': 'nova'}, config: config),
      isNull,
    );
    expect(
      atualizacaoDoManifestoPrivado({'versao': '2.27.0'}, config: config),
      isNull,
    );
  });

  test('sessão só para a origem do backend privado', () {
    expect(
      urlEhBackendPrivado(
        'https://backend.exemplo/api/public/atualizacao/apk',
        config: config,
      ),
      isTrue,
    );
    expect(
      urlEhBackendPrivado(
        'https://github.com/cainalo/shema/releases/download/x/Shema.apk',
        config: config,
      ),
      isFalse,
    );
    expect(
      urlEhBackendPrivado('http://backend.exemplo/apk', config: config),
      isFalse,
    );
    expect(urlEhBackendPrivado('não é url', config: config), isFalse);
  });

  test('endpoints da rota privada saem da mesma base da IA', () {
    expect(
      config.endpointAtualizacao,
      'https://backend.exemplo/api/public/atualizacao',
    );
    expect(
      config.endpointAtualizacaoPrint('fila b64.b64'),
      'https://backend.exemplo/api/public/atualizacao/print'
      '?nome=fila+b64.b64',
    );
  });
}
