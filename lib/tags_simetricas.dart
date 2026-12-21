import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Filtros/categorias em UMA linha só, com rolagem horizontal
/// (pedido do Cainã, 2026-12-21): em vez de duas fileiras
/// gastando altura da tela, os chips ficam lado a lado e a
/// pessoa rola para o lado para escolher. Se couberem todos,
/// a linha fica centrada; se não, rola e o último aparece
/// cortado na borda, convidando a rolar.
class FiltrosUmaLinha extends StatelessWidget {
  const FiltrosUmaLinha({super.key, required this.children, this.espaco = 8});

  final List<Widget> children;
  final double espaco;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, limites) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: limites.maxWidth),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(width: espaco),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Fileiras de tags/chips simétricas, regra do Cainã para o app
/// inteiro: o alinhamento preenche a largura de ponta a ponta
/// antes de quebrar a linha.
///
/// Em vez de um [Wrap] com larguras soltas e sobra à direita (ou
/// uma fileira rolável com tag cortada), as tags se dividem em
/// fileiras equilibradas e cada fileira estica as suas tags em
/// colunas iguais até encostar nas duas bordas. A última fileira
/// também preenche a largura, mesmo com menos tags.
///
/// [larguraMinima] é a menor largura aceitável por tag: é ela que
/// decide quantas colunas cabem antes de quebrar a linha.
class TagsSimetricas extends StatelessWidget {
  const TagsSimetricas({
    super.key,
    required this.children,
    this.larguraMinima = 118,
    this.espaco = 9,
    this.espacoFileiras = 9,
  });

  final List<Widget> children;
  final double larguraMinima;
  final double espaco;
  final double espacoFileiras;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, limites) {
        final largura = limites.maxWidth;
        if (!largura.isFinite || largura <= 0) {
          return Wrap(
            spacing: espaco,
            runSpacing: espacoFileiras,
            children: children,
          );
        }
        // Quantas colunas cabem sem apertar, e depois o equilíbrio:
        // com 9 tags e espaço para 4, são 3 fileiras de 3, não
        // 4 + 4 + 1 sobrando.
        final cabem = math.max(
          1,
          ((largura + espaco) / (larguraMinima + espaco)).floor(),
        );
        final fileiras = (children.length / cabem).ceil();
        final colunas = (children.length / fileiras).ceil();
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var f = 0; f < fileiras; f++) ...[
              if (f > 0) SizedBox(height: espacoFileiras),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (
                      var i = f * colunas;
                      i < math.min(children.length, (f + 1) * colunas);
                      i++
                    ) ...[
                      if (i > f * colunas) SizedBox(width: espaco),
                      Expanded(child: children[i]),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
