/// Atualização obrigatória com modal bonito e tour depois de atualizar,
/// como nos outros apps do Cainã. Fonte: releases do GitHub cainalo/shema.
library;

import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'store.dart';
import 'theme.dart';

class AtualizacaoInfo {
  const AtualizacaoInfo({required this.versao, required this.urlDownload});
  final String versao;
  final String urlDownload;
}

int compararVersoes(String a, String b) {
  List<int> partes(String v) => [
    for (final p in v.split(RegExp(r'[.+]'))) int.tryParse(p) ?? 0,
  ];
  final pa = partes(a);
  final pb = partes(b);
  for (var i = 0; i < 4; i++) {
    final va = i < pa.length ? pa[i] : 0;
    final vb = i < pb.length ? pb[i] : 0;
    if (va != vb) return va.compareTo(vb);
  }
  return 0;
}

Future<AtualizacaoInfo?> verificarAtualizacao() async {
  try {
    final info = await PackageInfo.fromPlatform();
    final atual = '${info.version}+${info.buildNumber}';
    final cliente = HttpClient()
      ..connectionTimeout = const Duration(seconds: 8);
    final requisicao = await cliente.getUrl(
      Uri.parse('https://api.github.com/repos/cainalo/shema/releases/latest'),
    );
    requisicao.headers.set('Accept', 'application/vnd.github+json');
    final resposta = await requisicao.close();
    if (resposta.statusCode != 200) return null;
    final corpo = await resposta.transform(utf8.decoder).join();
    final dados = (jsonDecode(corpo) as Map).cast<String, dynamic>();
    final texto = dados['body'] as String? ?? '';
    final versao = RegExp(r'Shema-Version:\s*([0-9]+\.[0-9]+\.[0-9]+\+[0-9]+)')
        .firstMatch(texto)
        ?.group(1);
    if (versao == null || compararVersoes(versao, atual) <= 0) return null;
    String? url;
    for (final asset in (dados['assets'] as List? ?? [])) {
      final mapa = (asset as Map).cast<String, dynamic>();
      if (mapa['name'] == 'Shema.apk') {
        url = mapa['browser_download_url'] as String?;
      }
    }
    if (url == null) return null;
    return AtualizacaoInfo(versao: versao, urlDownload: url);
  } catch (_) {
    return null;
  }
}

/// Mostra o modal bloqueante se houver atualização; tour se a versão mudou.
Future<void> checarAtualizacaoETour(
  BuildContext context,
  ShemaStore store,
) async {
  final info = await PackageInfo.fromPlatform();
  final atual = '${info.version}+${info.buildNumber}';
  if (!context.mounted) return;

  if (store.perfil.versaoVista.isNotEmpty &&
      store.perfil.versaoVista != atual) {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _TourDialog(versao: info.version),
    );
  }
  store.perfil.versaoVista = atual;
  store.atualizar();

  final atualizacao = await verificarAtualizacao();
  if (atualizacao == null || !context.mounted) return;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => PopScope(
      canPop: false,
      child: AlertDialog(
        backgroundColor: ShemaColors.superficie,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: ShemaColors.dourado, width: 2.4),
        ),
        title: Column(
          children: [
            const SimboloShema(tamanho: 110),
            const SizedBox(height: 8),
            Text(
              'Tem Shemá novo!',
              style: estiloTitulo(26),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        content: Text(
          'A versão ${atualizacao.versao.split('+').first} já saiu. '
          'Baixe para continuar partilhando com a turma — instala por cima, sem perder nada.',
          textAlign: TextAlign.center,
        ),
        actions: [
          BotaoPrincipal(
            texto: 'Baixar atualização',
            icone: Icons.download_rounded,
            onPressed: () => launchUrl(
              Uri.parse(atualizacao.urlDownload),
              mode: LaunchMode.externalApplication,
            ),
          ),
        ],
      ),
    ),
  );
}

class _TourDialog extends StatefulWidget {
  const _TourDialog({required this.versao});
  final String versao;

  @override
  State<_TourDialog> createState() => _TourDialogState();
}

class _TourDialogState extends State<_TourDialog> {
  int _pagina = 0;
  static const _paginas = [
    (
      'Agora é Shemá, com acento',
      'O nome foi corrigido em todo o app: Shemá, escuta. Repositório e instalação continuam os mesmos.',
      Icons.record_voice_over_rounded,
    ),
    (
      'Liturgia Diária',
      'Tempo, cor, leituras, salmo, antífonas, reflexão e propósito de cada dia, com navegação entre dias.',
      Icons.menu_book_rounded,
    ),
    (
      'Sala por QR',
      'Crie a sala do encontro, a turma entra pelo QR, monta o personagem e vota no roteiro.',
      Icons.qr_code_2_rounded,
    ),
    (
      'Festival e desafios',
      'Compita cantando e fotografando, com votação da turma e autor anônimo até o resultado.',
      Icons.emoji_events_rounded,
    ),
    (
      'Respeito sempre',
      'Consentimento para foto e vídeo, e modo recolhimento durante a celebração.',
      Icons.favorite_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final (tituloPagina, texto, icone) = _paginas[_pagina];
    final ultima = _pagina == _paginas.length - 1;
    return AlertDialog(
      backgroundColor: ShemaColors.superficie,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: ShemaColors.dourado, width: 2.4),
      ),
      title: Column(
        children: [
          const SimboloShema(tamanho: 90),
          const SizedBox(height: 6),
          Text('Versão ${widget.versao}', style: estiloTitulo(18)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 54, color: ShemaColors.tijolo),
          const SizedBox(height: 10),
          Text(
            tituloPagina,
            style: estiloTitulo(22),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(texto, textAlign: TextAlign.center),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _paginas.length; i++)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _pagina ? 22 : 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: i == _pagina
                        ? ShemaColors.tijolo
                        : ShemaColors.areia,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: ShemaColors.douradoClaro,
                      width: 1.5,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      actions: [
        BotaoPrincipal(
          texto: ultima ? 'Começar' : 'Próximo',
          cor: ShemaColors.oliva,
          onPressed: () {
            if (ultima) {
              Navigator.of(context).pop();
            } else {
              setState(() => _pagina++);
            }
          },
        ),
      ],
    );
  }
}
