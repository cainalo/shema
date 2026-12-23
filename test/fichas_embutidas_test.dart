import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shema/ficha_canto.dart';
import 'package:shema/fichas_embutidas.dart';

/// Asset falso em memória: manifesto + uma ficha completa.
Future<String> leitorFalso(String caminho) async {
  final digital = FichaDigital(
    titulo: 'Canto Embutido',
    bis: const [
      BisDigital(
        rotulo: 'BIS',
        coluna: 0,
        blocoInicio: 0,
        linhaInicio: 0,
        blocoFim: 0,
        linhaFim: 0,
      ),
    ],
    colunas: [
      [
        BlocoDigital(
          indicacao: 'S.',
          linhas: [LinhaDigital(texto: 'Verso embutido')],
        ),
      ],
    ],
  );
  final arquivos = <String, String>{
    'assets/fichas_b64/manifest.json': jsonEncode({
      'versao': 1,
      'fichas': [
        {
          'slug': 'canto-embutido',
          'nome': 'Canto Embutido',
          'temEscaneada': true,
          'temDigital': true,
          'temTranscrita': true,
        },
      ],
    }),
    'assets/fichas_b64/canto-embutido.jpg.b64': base64Encode([1, 2, 3]),
    'assets/fichas_b64/canto-embutido.json': digital.toJsonString(),
    'assets/fichas_b64/canto-embutido.txt': 'Verso embutido',
  };
  final conteudo = arquivos[caminho];
  if (conteudo == null) throw StateError('sem asset $caminho');
  return conteudo;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('manifesto real do repo carrega (começa vazio ou não)', () async {
    final infos = await listarFichasEmbutidas();
    for (final info in infos) {
      expect(info.slug, isNotEmpty);
      expect(info.nome, isNotEmpty);
    }
  });

  test('lê escaneada, digital e transcrita embutidas', () async {
    final embutida = await carregarFichaEmbutida(
      'canto-embutido',
      leitor: leitorFalso,
    );
    expect(embutida, isNotNull);
    expect(embutida!.imagemBytes, [1, 2, 3]);
    expect(embutida.digital!.titulo, 'Canto Embutido');
    expect(embutida.texto, 'Verso embutido');
    expect(await slugsFichasEmbutidasCompletas(leitor: leitorFalso), {
      'canto-embutido',
    });
    expect(
      await carregarFichaEmbutida('nao-existe', leitor: leitorFalso),
      isNull,
    );
  });

  test('quem baixa já recebe a ficha pronta, sem escanear', () async {
    final base = await Directory.systemTemp.createTemp('dabar-embutida');
    addTearDown(() => base.delete(recursive: true));
    final ficha = await carregarFicha('Canto Embutido', base, leitorFalso);
    expect(ficha, isNotNull);
    expect(ficha!.digital, isNotNull);
    expect(ficha.texto, 'Verso embutido');
    expect(fichaPendenteIa(ficha), isFalse);
  });

  test('ficha do aparelho manda; embutida completa o que falta', () async {
    final base = await Directory.systemTemp.createTemp('dabar-embutida');
    addTearDown(() => base.delete(recursive: true));
    // Escaneou no aparelho, ainda sem reconstrução: a embutida
    // completa Digital/Transcrita, foto continua a dele.
    await guardarFicha(
      'Canto Embutido',
      Uint8List.fromList([9, 9, 9]),
      '',
      base,
    );
    final ficha = await carregarFicha('Canto Embutido', base, leitorFalso);
    expect(ficha!.imagemBytes, [9, 9, 9]);
    expect(ficha.digital, isNotNull);
    expect(ficha.texto, 'Verso embutido');
  });

  test('local antiga sem BIS recebe a embutida nova com BIS', () async {
    final base = await Directory.systemTemp.createTemp('dabar-embutida');
    addTearDown(() => base.delete(recursive: true));
    // Ficha completa antiga no aparelho, mesmos versos, sem BIS
    // (o caso da Cabana na 2.29.0: BIS não chegou).
    final antiga = FichaDigital(
      titulo: 'Canto Embutido',
      pagina: '27',
      colunas: [
        [
          BlocoDigital(
            indicacao: 'S.',
            linhas: [
              LinhaDigital(texto: 'Verso embutido'),
              // BIS como verso, como na Digital antiga do
              // aparelho dele (A ti levanto meus olhos).
              LinhaDigital(texto: 'BIS A.'),
            ],
          ),
        ],
      ],
    );
    await guardarFicha(
      'Canto Embutido',
      Uint8List.fromList([9, 9, 9]),
      'Verso embutido\nBIS A.',
      base,
      antiga,
    );
    final ficha = await carregarFicha('Canto Embutido', base, leitorFalso);
    expect(ficha!.digital!.bis, hasLength(1));
    expect(ficha.imagemBytes, [9, 9, 9]);
  });

  test('correção dele nunca é sobrescrita pela embutida', () async {
    final base = await Directory.systemTemp.createTemp('dabar-embutida');
    addTearDown(() => base.delete(recursive: true));
    final antiga = FichaDigital(
      titulo: 'Canto Embutido',
      colunas: [
        [
          BlocoDigital(
            indicacao: 'S.',
            linhas: [LinhaDigital(texto: 'Verso corrigido por ele')],
          ),
        ],
      ],
    );
    final guardada = await guardarFicha(
      'Canto Embutido',
      Uint8List.fromList([9, 9, 9]),
      'Verso corrigido por ele',
      base,
      antiga,
    );
    await salvarCorrecaoFicha(
      nomeCanto: 'Canto Embutido',
      atual: guardada,
      versosEditados: 'Verso corrigido por ele',
      base: base,
    );
    final ficha = await carregarFicha('Canto Embutido', base, leitorFalso);
    expect(ficha!.texto, contains('corrigido por ele'));
    expect(ficha.digital!.bis, isEmpty);
  });

  test('apagar vale também para a embutida naquele aparelho', () async {
    final base = await Directory.systemTemp.createTemp('dabar-embutida');
    addTearDown(() => base.delete(recursive: true));
    await apagarFicha('Canto Embutido', base);
    expect(await carregarFicha('Canto Embutido', base, leitorFalso), isNull);
  });
}
