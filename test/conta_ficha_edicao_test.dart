import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:shema/cantos_caminho.dart';
import 'package:shema/conta_dabar.dart';
import 'package:shema/ficha_canto.dart';
import 'package:shema/ficha_ia.dart';
import 'package:shema/main.dart';
import 'package:shema/store.dart';
import 'package:shema/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ClienteFake extends ClienteIaFicha {
  _ClienteFake({this.tem = false});
  bool tem;
  String? criado;
  String? entrou;

  @override
  Future<bool> temSessao() async => tem;

  @override
  Future<void> criarConta(String email, String senha) async {
    criado = email;
    tem = true;
  }

  @override
  Future<void> entrar(String email, String senha) async {
    entrou = email;
    tem = true;
  }
}

const _digital = FichaDigital(
  titulo: 'A CORDEIRA DE DEUS',
  referencia: 'Mateus 1, 18ss',
  colunas: [
    [
      BlocoDigital(
        indicacao: 'S.',
        linhas: [
          LinhaDigital(
            texto: 'Era a Virgem Maria prometida de José,',
            acordes: [AcordeDigital(texto: 'Mi-')],
          ),
          LinhaDigital(
            texto: 'porque não havia lugar para eles no albergue.',
            acordes: [AcordeDigital(texto: 'Do')],
          ),
        ],
      ),
      BlocoDigital(
        indicacao: 'A.',
        linhas: [
          LinhaDigital(texto: 'QUE AMARGA É A ÁGUA, MARIA!'),
          LinhaDigital(texto: 'CORDEIRA DE DEUS, HUMILDE CORDEIRA'),
        ],
      ),
    ],
  ],
);

void main() {
  testesReconhecimento();
  TestWidgetsFlutterBinding.ensureInitialized();

  test('corrigir nos Versos sincroniza a Digital e salva local', () async {
    final base = Directory.systemTemp.createTempSync('shema-correcao');
    addTearDown(() => base.deleteSync(recursive: true));
    final atual = await guardarFicha(
      'A cordeira de Deus',
      Uint8List.fromList([1, 2, 3]),
      transcricaoDaFichaDigital(_digital),
      base,
      _digital,
    );
    final corrigida = await salvarCorrecaoFicha(
      nomeCanto: 'A cordeira de Deus',
      atual: atual,
      versosEditados: atual.texto.replaceAll('albergue', 'hospedaria'),
      base: base,
    );
    expect(corrigida.texto, contains('hospedaria'));
    final linha = corrigida.digital!.colunas.single.first.linhas.last;
    expect(linha.texto, contains('hospedaria'));
    expect(linha.acordes.single.texto, 'Do');
    expect(corrigida.digital!.colunas.single.first.indicacao, 'S.');
    final relida = await carregarFicha('A cordeira de Deus', base);
    expect(relida?.texto, contains('hospedaria'));
    expect(relida?.imagemBytes, isNotNull);
  });

  test('corrigir na Digital regenera os Versos e salva local', () async {
    final base = Directory.systemTemp.createTempSync('shema-correcao2');
    addTearDown(() => base.deleteSync(recursive: true));
    final atual = await guardarFicha(
      'A cordeira de Deus',
      Uint8List.fromList([1, 2, 3]),
      transcricaoDaFichaDigital(_digital),
      base,
      _digital,
    );
    final editada = aplicarTranscricaoEditada(
      _digital,
      transcricaoDaFichaDigital(_digital)
          .replaceAll('prometida de José', 'prometida a José'),
    );
    final corrigida = await salvarCorrecaoFicha(
      nomeCanto: 'A cordeira de Deus',
      atual: atual,
      digitalEditada: editada,
      base: base,
    );
    expect(corrigida.texto, contains('prometida a José'));
    expect(corrigida.texto, isNot(contains('Mi-')));
    final relida = await carregarFicha('A cordeira de Deus', base);
    expect(relida?.texto, contains('prometida a José'));
  });

  testWidgets('Corrigir frase pelas configurações, sem barra na página', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final base = Directory.systemTemp.createTempSync('shema-corrigir-ui');
    addTearDown(() => base.deleteSync(recursive: true));
    const canto = CantoCaminho(
      nome: 'A cordeira de Deus',
      etapa: 'Pré-catecumenato',
      cor: 'Branco',
    );
    var chamouIa = 0;
    await tester.runAsync(() async {
      final foto = img.Image(width: 80, height: 100);
      img.fill(foto, color: img.ColorRgb8(245, 240, 225));
      await guardarFicha(
        canto.nome,
        Uint8List.fromList(img.encodeJpg(foto)),
        transcricaoDaFichaDigital(_digital),
        base,
        _digital,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: FichaCantoScreen(
            canto: canto,
            base: base,
            reconstrutorIa: (bytes, {aoStatus}) async {
              chamouIa++;
              throw const FormatException('não devia chamar');
            },
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await tester.pump();
    await tester.tap(find.text('Transcrita'));
    await tester.pump();
    // Sem barra de ferramentas na página do canto.
    expect(find.bySemanticsLabel('Corrigir frase'), findsNothing);
    expect(find.text('Galeria'), findsNothing);
    // Configurações do canto chamam o método público do painel.
    final painel = tester.state<FichaCantoPainelState>(
      find.byType(FichaCantoPainel),
    );
    painel.corrigirFrase().ignore();
    await tester.pumpAndSettle();
    expect(find.text('Salvar correção'), findsOneWidget);
    final campo = find.byType(TextField).last;
    final textoAtual = tester
        .widget<TextField>(campo)
        .controller!
        .text
        .replaceAll('albergue', 'hospedaria');
    await tester.enterText(campo, textoAtual);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BotaoPrincipal).last);
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      if (find
          .byWidgetPredicate(
            (w) =>
                w is SelectableText &&
                (w.data?.contains('hospedaria') ?? false),
            skipOffstage: false,
          )
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }
    expect(
      find.byWidgetPredicate(
        (w) => w is SelectableText && (w.data?.contains('hospedaria') ?? false),
        skipOffstage: false,
      ),
      findsWidgets,
    );
    expect(find.text('A. · Refrão', skipOffstage: false), findsOneWidget);
    expect(chamouIa, 0);
    await tester.tap(find.text('Digital'));
    await tester.pump();
    expect(find.bySemanticsLabel('Corrigir frase'), findsNothing);
    expect(find.text('Galeria'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('conta na entrada: criar uma vez, campos sem sobrepor', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cliente = _ClienteFake();
    var entrou = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: ContaDabarScreen(cliente: cliente, aoEntrar: () => entrou = true),
      ),
    );
    await tester.pump();
    expect(find.text('Criar tua conta'), findsOneWidget);
    expect(find.text('Agora não'), findsNothing);
    // Rótulo acima da caixa, sem sobrepor o campo.
    final rotuloEmail = tester.getRect(find.text('E-mail'));
    final campoEmail = tester.getRect(find.byType(TextField).first);
    expect(rotuloEmail.bottom, lessThanOrEqualTo(campoEmail.top));
    final rotuloSenha = tester.getRect(find.text('Senha'));
    final campoSenha = tester.getRect(find.byType(TextField).last);
    expect(rotuloSenha.bottom, lessThanOrEqualTo(campoSenha.top));
    expect(campoEmail.bottom, lessThan(rotuloSenha.top));
    await tester.enterText(find.byType(TextField).first, 'a@b.com');
    await tester.enterText(find.byType(TextField).last, 'segredo');
    await tester.tap(find.text('Criar conta e entrar'));
    await tester.pump();
    expect(cliente.criado, 'a@b.com');
    expect(entrou, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('login salvo abre direto, sem pedir conta', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ShemaApp(
        store: ShemaStore(),
        clienteConta: _ClienteFake(tem: true),
        checagemAbertura: (_, _) async {},
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Entrar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Criar tua conta'), findsNothing);
    expect(find.text('Entrar no Dabar'), findsNothing);
  });

  testWidgets('modal do Dabar com campo sem sobreposição', (tester) async {
    final controlador = TextEditingController();
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: Scaffold(
          body: ModalDabar(
            titulo: 'Responsável',
            icone: Icons.edit_outlined,
            conteudo: CampoDabar(
              rotulo: 'Nome',
              controller: controlador,
              dica: 'Nome',
            ),
            acoes: [
              BotaoPrincipal(
                texto: 'Salvar',
                altura: 54,
                cor: ShemaColors.dourado,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    final rotulo = tester.getRect(find.text('Nome').first);
    final campo = tester.getRect(find.byType(TextField));
    expect(rotulo.bottom, lessThanOrEqualTo(campo.top));
    expect(tester.takeException(), isNull);
  });
}

void testesReconhecimento() {
  test('reconhece o canto da ficha pelo título', () {
    expect(
      reconhecerCantoDaFicha('A CORDEIRA DE DEUS')?.canto.nome,
      'A cordeira de Deus',
    );
    expect(
      reconhecerCantoDaFicha('a cordeira de deus')?.confianca,
      greaterThan(0.9),
    );
    expect(reconhecerCantoDaFicha('')?.canto, isNull);
  });
}
