/// Data/hora da celebração, aviso, escrita da própria parte e leitura
/// em fonte grande para usar na celebração.
///
/// Regras da casa: pt-BR, noite e dourado, sem letrinha miúda, sem
/// rolagem vertical, uma decisão por tela.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'avisos.dart';
import 'models.dart';
import 'preparacao_data.dart';
import 'theme.dart';

// ---------------------------------------------------------------------------
// Data e aviso
// ---------------------------------------------------------------------------

/// Chip de vidro sem borda: o escolhido acende na cor viva, ganha
/// check e sombra colorida; os outros são vidro escuro translúcido.
class _ChipVidro extends StatelessWidget {
  const _ChipVidro({
    required this.texto,
    required this.selecionado,
    required this.corSelecionado,
    required this.onTap,
  });

  final String texto;
  final bool selecionado;
  final Color corSelecionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cor = selecionado
        ? corSelecionado
        : ShemaColors.superficieLimpa;
    final frente = selecionado
        ? corTextoSobre(corSelecionado)
        : ShemaColors.marfim;
    final raio = BorderRadius.circular(999);
    return Semantics(
      button: true,
      selected: selecionado,
      label: texto,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: raio,
          child: Ink(
            decoration: decoracaoVidro(
              cor: cor,
              raio: raio,
              // Selecionado preenchido chapado, como o chip
              // das intenções; demais na superfície escura.
              alphaTopo: selecionado ? null : .88,
              alphaBase: selecionado ? null : .88,
              elevacao: selecionado ? 1.15 : .55,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selecionado) ...[
                    Icon(Icons.check, size: 16, color: frente),
                    const SizedBox(width: 5),
                  ],
                  Text(
                    texto,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                      color: frente,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Os dois marcos da preparação: o encontro para preparar e a
/// celebração — cada um com data, horário, aviso e responsáveis.
class DataCelebracaoScreen extends StatefulWidget {
  const DataCelebracaoScreen({
    super.key,
    required this.preparacao,
    required this.aoSalvar,
  });

  final Preparacao preparacao;
  final VoidCallback aoSalvar;

  @override
  State<DataCelebracaoScreen> createState() => _DataCelebracaoScreenState();
}

class _DataCelebracaoScreenState extends State<DataCelebracaoScreen> {
  Preparacao get preparacao => widget.preparacao;

  @override
  Widget build(BuildContext context) {
    final encontro = preparacao.encontroDataHora;
    final proxima = proximaCelebracaoMarcada([preparacao]);
    final marcada = preparacao.celebracoes
        .where((c) => c.dataHora != null)
        .firstOrNull;
    final destaque = proxima?.celebracao ?? marcada;
    final responsaveisCelebracao = {
      for (final parte in preparacao.partes)
        if (parte.responsavel.isNotEmpty) parte.responsavel,
    }.length;
    final tarefasComResponsavel = preparacao.encontroTarefas
        .where((t) => t.responsavel.isNotEmpty)
        .length;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelOliva,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Datas'),
              const SizedBox(height: 8),
              Expanded(
                child: _cardMarco(
                  icone: Icons.groups,
                  titulo: 'Encontro de preparação',
                  linha: encontro == null
                      ? 'Marcar data'
                      : '${formatarDataHora(encontro)} · '
                            '${contagemCurta(encontro)}',
                  selo: preparacao.encontroTarefas.isEmpty
                      ? null
                      : '$tarefasComResponsavel/${preparacao.encontroTarefas.length} '
                            'tarefas com responsável',
                  avisoLigado:
                      preparacao.avisoEncontroLigado && encontro != null,
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => EncontroPreparacaoScreen(
                          preparacao: preparacao,
                          aoSalvar: widget.aoSalvar,
                        ),
                      ),
                    );
                    if (mounted) setState(() {});
                  },
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: _cardMarco(
                  icone: Icons.church,
                  titulo: preparacao.celebracoes.length == 1
                      ? 'Celebração'
                      : 'Celebrações',
                  linha: destaque == null
                      ? 'Marcar data'
                      : '${formatarDataHora(destaque.dataHora!)} · '
                            '${contagemCurta(destaque.dataHora!)}',
                  selo: responsaveisCelebracao == 0
                      ? null
                      : responsaveisCelebracao == 1
                      ? '1 responsável'
                      : '$responsaveisCelebracao responsáveis',
                  avisoLigado: preparacao.avisoLigado && destaque != null,
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _CelebracoesDataScreen(
                          preparacao: preparacao,
                          aoSalvar: widget.aoSalvar,
                        ),
                      ),
                    );
                    if (mounted) setState(() {});
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardMarco({
    required IconData icone,
    required String titulo,
    required String linha,
    required String? selo,
    required bool avisoLigado,
    required VoidCallback onTap,
  }) {
    return ShemaCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          MedallhaoArea(icone: icone, cor: ShemaColors.oliva, tamanho: 44),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  titulo,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: estiloTitulo(20),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    linha,
                    maxLines: 1,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: ShemaColors.douradoClaro,
                    ),
                  ),
                ),
                if (selo != null) ...[
                  const SizedBox(height: 8),
                  Selo(
                    texto: selo,
                    cor: ShemaColors.superficieAlta,
                    icone: Icons.handshake,
                  ),
                ],
              ],
            ),
          ),
          Icon(avisoLigado ? Icons.notifications_active : Icons.chevron_right),
        ],
      ),
    );
  }
}

/// Encontro de preparação: data, horário, aviso e quem faz o quê.
class EncontroPreparacaoScreen extends StatefulWidget {
  const EncontroPreparacaoScreen({
    super.key,
    required this.preparacao,
    required this.aoSalvar,
  });

  final Preparacao preparacao;
  final VoidCallback aoSalvar;

  @override
  State<EncontroPreparacaoScreen> createState() =>
      _EncontroPreparacaoScreenState();
}

class _EncontroPreparacaoScreenState extends State<EncontroPreparacaoScreen> {
  int _pagina = 0;

  Preparacao get preparacao => widget.preparacao;

  Future<void> _marcarData() async {
    final dataHora = await _escolherDataHora(
      context,
      preparacao.encontroDataHora,
    );
    if (dataHora == null || !mounted) return;
    preparacao.encontroDataHora = dataHora;
    widget.aoSalvar();
    setState(() {});
    if (preparacao.avisoEncontroLigado && dataHora.isAfter(DateTime.now())) {
      final permitiu = await AvisosCelebracao.instancia.pedirPermissao();
      if (!permitiu && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permita as notificações para ser avisado'),
          ),
        );
      }
    }
    await AvisosCelebracao.instancia.reagendarPreparacao(preparacao);
  }

  Future<void> _novaTarefa() async {
    final tarefa = await _pedirTextoCurto(
      context,
      'Nova tarefa',
      'Ex.: levar a Bíblia',
    );
    if (tarefa == null || tarefa.trim().isEmpty || !mounted) return;
    final nova = TarefaEncontro(tarefa: tarefa.trim());
    preparacao.encontroTarefas.add(nova);
    widget.aoSalvar();
    setState(() {});
    await _escolherResponsavel(nova);
  }

  Future<void> _escolherResponsavel(TarefaEncontro tarefa) async {
    final escolhido = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(tarefa.tarefa),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final membro in preparacao.membros)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(membro),
                  tileColor: ShemaColors.superficieAlta.withValues(alpha: .5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  onTap: () => Navigator.of(context).pop(membro),
                ),
              ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Escrever outro nome'),
              tileColor: ShemaColors.superficieAlta.withValues(alpha: .5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              onTap: () => Navigator.of(context).pop('__outro__'),
            ),
          ],
        ),
      ),
    );
    if (escolhido == null || !mounted) return;
    var nome = escolhido;
    if (nome == '__outro__') {
      nome = await _pedirTextoCurto(context, 'Responsável', 'Nome') ?? '';
    }
    if (nome.trim().isEmpty || !mounted) return;
    tarefa.responsavel = nome.trim();
    widget.aoSalvar();
    setState(() {});
    await AvisosCelebracao.instancia.reagendarPreparacao(preparacao);
  }

  @override
  Widget build(BuildContext context) {
    final encontro = preparacao.encontroDataHora;
    final tarefas = preparacao.encontroTarefas;
    final deitado = MediaQuery.sizeOf(context).height < 520;
    final porPagina = deitado ? 2 : 4;
    final paginas = tarefas.isEmpty ? 1 : (tarefas.length / porPagina).ceil();
    final pagina = _pagina.clamp(0, paginas - 1);
    final visiveis = tarefas.skip(pagina * porPagina).take(porPagina);
    final cartaoData = ShemaCard(
      cor: ShemaColors.pastelDourado,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      onTap: _marcarData,
      child: Row(
        children: [
          const Icon(Icons.event, color: ShemaColors.douradoClaro, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              encontro == null
                  ? 'Marcar data e horário'
                  : '${formatarDataHora(encontro)} · '
                        '${contagemCurta(encontro)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
            ),
          ),
          if (encontro != null)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Tirar a data',
              onPressed: () async {
                preparacao.encontroDataHora = null;
                widget.aoSalvar();
                setState(() {});
                await AvisosCelebracao.instancia.reagendarPreparacao(
                  preparacao,
                );
              },
            )
          else
            const Icon(Icons.chevron_right),
        ],
      ),
    );
    final cartaoAviso = ShemaCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Row(
        children: [
          const Icon(
            Icons.notifications_active,
            color: ShemaColors.douradoClaro,
            size: 28,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Avisar 1 dia e 2h antes',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
            ),
          ),
          Switch(
            value: preparacao.avisoEncontroLigado,
            trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
            activeTrackColor: ShemaColors.dourado.withValues(alpha: .7),
            activeThumbColor: ShemaColors.marfim,
            inactiveTrackColor: ShemaColors.superficieAlta.withValues(
              alpha: .55,
            ),
            inactiveThumbColor: ShemaColors.areia,
            onChanged: (ligado) async {
              preparacao.avisoEncontroLigado = ligado;
              widget.aoSalvar();
              setState(() {});
              if (ligado &&
                  encontro != null &&
                  encontro.isAfter(DateTime.now())) {
                await AvisosCelebracao.instancia.pedirPermissao();
              }
              await AvisosCelebracao.instancia.reagendarPreparacao(preparacao);
            },
          ),
        ],
      ),
    );
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelOliva,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            children: [
              Vidro(
                cor: Color.lerp(
                  ShemaColors.superficie,
                  TemaLiturgicoScope.de(context).acento,
                  .16,
                )!,
                raio: BorderRadius.circular(999),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, size: 30),
                      color: ShemaColors.douradoClaro,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    Expanded(
                      child: Text(
                        'Encontro de preparação',
                        style: estiloTitulo(22),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              if (deitado)
                Row(
                  children: [
                    Expanded(child: cartaoData),
                    const SizedBox(width: 10),
                    Expanded(child: cartaoAviso),
                  ],
                )
              else ...[
                cartaoData,
                const SizedBox(height: 10),
                cartaoAviso,
              ],
              if (!deitado) ...[
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Quem faz o quê', style: estiloTitulo(20)),
                ),
              ],
              const SizedBox(height: 8),
              Expanded(
                child: tarefas.isEmpty
                    ? const Center(
                        child: Text(
                          'Nenhuma tarefa ainda',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                            color: ShemaColors.areia,
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          for (final tarefa in visiveis)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: ShemaCard(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 4,
                                  ),
                                  onTap: () => _escolherResponsavel(tarefa),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.handshake,
                                        color: ShemaColors.oliva,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: deitado
                                            ? Text(
                                                tarefa.responsavel.isEmpty
                                                    ? tarefa.tarefa
                                                    : '${tarefa.tarefa} · ${tarefa.responsavel}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 16,
                                                ),
                                              )
                                            : Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    tarefa.tarefa,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                  if (tarefa
                                                      .responsavel
                                                      .isNotEmpty)
                                                    Text(
                                                      tarefa.responsavel,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        fontSize: 15,
                                                        color:
                                                            tarefa
                                                                .responsavel
                                                                .isEmpty
                                                            ? ShemaColors.areia
                                                            : ShemaColors
                                                                  .douradoClaro,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.close, size: 20),
                                        tooltip: 'Tirar a tarefa',
                                        onPressed: () async {
                                          preparacao.encontroTarefas.remove(
                                            tarefa,
                                          );
                                          widget.aoSalvar();
                                          setState(() {});
                                          await AvisosCelebracao.instancia
                                              .reagendarPreparacao(preparacao);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
              Row(
                children: [
                  if (paginas > 1) ...[
                    IconButton(
                      icon: const Icon(Icons.chevron_left, size: 30),
                      onPressed: pagina == 0
                          ? null
                          : () => setState(() => _pagina = pagina - 1),
                    ),
                    Text('${pagina + 1} de $paginas'),
                    IconButton(
                      icon: const Icon(Icons.chevron_right, size: 30),
                      onPressed: pagina >= paginas - 1
                          ? null
                          : () => setState(() => _pagina = pagina + 1),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: BotaoPrincipal(
                      texto: 'Nova tarefa',
                      icone: Icons.add,
                      altura: 54,
                      cor: ShemaColors.oliva,
                      onPressed: _novaTarefa,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dia e depois hora, uma decisão por tela.
Future<DateTime?> _escolherDataHora(
  BuildContext context,
  DateTime? atual,
) async {
  final dia = await Navigator.of(context).push<DateTime>(
    MaterialPageRoute<DateTime>(
      builder: (_) => _EscolherDiaScreen(inicial: atual),
    ),
  );
  if (dia == null || !context.mounted) return null;
  final hora = await Navigator.of(context).push<({int hora, int minuto})>(
    MaterialPageRoute<({int hora, int minuto})>(
      builder: (_) => _EscolherHoraScreen(inicial: atual),
    ),
  );
  if (hora == null) return null;
  return DateTime(dia.year, dia.month, dia.day, hora.hora, hora.minuto);
}

Future<String?> _pedirTextoCurto(
  BuildContext context,
  String titulo,
  String dica,
) async {
  final controlador = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      title: Text(titulo),
      content: Vidro(
        raio: BorderRadius.circular(18),
        child: TextField(
          controller: controlador,
          autofocus: true,
          maxLength: 60,
          decoration: InputDecoration(
            hintText: dica,
            counterText: '',
            filled: true,
            fillColor: ShemaColors.superficie.withValues(alpha: .35),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Voltar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            elevation: 8,
            shadowColor: const Color(0x80000000),
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          onPressed: () => Navigator.of(context).pop(controlador.text.trim()),
          child: const Text('Salvar'),
        ),
      ],
    ),
  );
}

/// Marcar a data de cada celebração (teminha: uma; temão: as quatro)
/// e ligar/desligar o aviso da celebração.
class _CelebracoesDataScreen extends StatefulWidget {
  const _CelebracoesDataScreen({
    required this.preparacao,
    required this.aoSalvar,
  });

  final Preparacao preparacao;
  final VoidCallback aoSalvar;

  @override
  State<_CelebracoesDataScreen> createState() => _CelebracoesDataScreenState();
}

class _CelebracoesDataScreenState extends State<_CelebracoesDataScreen> {
  Preparacao get preparacao => widget.preparacao;

  Future<void> _marcar(int indice) async {
    final dataHora = await _escolherDataHora(
      context,
      preparacao.celebracoes[indice].dataHora,
    );
    if (dataHora == null || !mounted) return;
    preparacao.marcarData(indice, dataHora);
    widget.aoSalvar();
    setState(() {});
    // Permissão só agora: data futura marcada e aviso ligado.
    if (preparacao.avisoLigado && dataHora.isAfter(DateTime.now())) {
      final permitiu = await AvisosCelebracao.instancia.pedirPermissao();
      if (!permitiu && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permita as notificações para ser avisado'),
          ),
        );
      }
    }
    await AvisosCelebracao.instancia.reagendarPreparacao(preparacao);
  }

  Future<void> _limpar(int indice) async {
    preparacao.marcarData(indice, null);
    widget.aoSalvar();
    setState(() {});
    await AvisosCelebracao.instancia.reagendarPreparacao(preparacao);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelOliva,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Data da celebração'),
              const SizedBox(height: 8),
              Expanded(
                child: Column(
                  children: [
                    for (var i = 0; i < preparacao.celebracoes.length; i++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _linhaCelebracao(i),
                        ),
                      ),
                  ],
                ),
              ),
              ShemaCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.notifications_active,
                      color: ShemaColors.douradoClaro,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Avisar 1 dia e 2h antes',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                        ),
                      ),
                    ),
                    Switch(
                      value: preparacao.avisoLigado,
                      trackOutlineColor: const WidgetStatePropertyAll(
                        Colors.transparent,
                      ),
                      activeTrackColor: ShemaColors.dourado.withValues(
                        alpha: .7,
                      ),
                      activeThumbColor: ShemaColors.marfim,
                      inactiveTrackColor: ShemaColors.superficieAlta.withValues(
                        alpha: .55,
                      ),
                      inactiveThumbColor: ShemaColors.areia,
                      onChanged: (ligado) async {
                        preparacao.avisoLigado = ligado;
                        widget.aoSalvar();
                        setState(() {});
                        if (ligado &&
                            preparacao.celebracoes.any(
                              (c) =>
                                  c.dataHora != null &&
                                  c.dataHora!.isAfter(DateTime.now()),
                            )) {
                          await AvisosCelebracao.instancia.pedirPermissao();
                        }
                        await AvisosCelebracao.instancia.reagendarPreparacao(
                          preparacao,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _linhaCelebracao(int indice) {
    final celebracao = preparacao.celebracoes[indice];
    final dataHora = celebracao.dataHora;
    if (MediaQuery.sizeOf(context).height < 520) {
      // Deitado: uma linha só, nada cortado.
      return ShemaCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        onTap: () => _marcar(indice),
        child: Row(
          children: [
            const Icon(Icons.event, color: ShemaColors.douradoClaro),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                celebracao.titulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ),
            Text(
              dataHora == null
                  ? 'Marcar data'
                  : '${formatarDataHora(dataHora)} · '
                        '${contagemCurta(dataHora)}',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: dataHora == null
                    ? ShemaColors.areia
                    : ShemaColors.douradoClaro,
              ),
            ),
            if (dataHora != null)
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Tirar a data',
                onPressed: () => _limpar(indice),
              )
            else
              const Icon(Icons.chevron_right),
          ],
        ),
      );
    }
    return ShemaCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      onTap: () => _marcar(indice),
      child: Row(
        children: [
          MedallhaoArea(
            icone: Icons.event,
            cor: ShemaColors.oliva,
            tamanho: 40,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  celebracao.titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                  ),
                ),
                Text(
                  dataHora == null
                      ? 'Marcar data'
                      : '${formatarDataHora(dataHora)} · '
                            '${contagemCurta(dataHora)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: dataHora == null
                        ? ShemaColors.areia
                        : ShemaColors.douradoClaro,
                  ),
                ),
              ],
            ),
          ),
          if (dataHora != null)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Tirar a data',
              onPressed: () => _limpar(indice),
            )
          else
            const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

const _mesesLongos = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

class _EscolherDiaScreen extends StatefulWidget {
  const _EscolherDiaScreen({this.inicial});
  final DateTime? inicial;

  @override
  State<_EscolherDiaScreen> createState() => _EscolherDiaScreenState();
}

class _EscolherDiaScreenState extends State<_EscolherDiaScreen> {
  late DateTime _mes = () {
    final base = widget.inicial ?? DateTime.now();
    return DateTime(base.year, base.month);
  }();

  @override
  Widget build(BuildContext context) {
    final hoje = DateTime.now();
    final hojeDia = DateTime(hoje.year, hoje.month, hoje.day);
    final primeiro = DateTime(_mes.year, _mes.month, 1);
    // Semana começando no domingo, como no calendário daqui.
    final recuo = primeiro.weekday % 7;
    final diasNoMes = DateTime(_mes.year, _mes.month + 1, 0).day;
    final celulas = recuo + diasNoMes;
    final semanas = (celulas / 7).ceil();
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelOliva,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Que dia?'),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, size: 32),
                    tooltip: 'Mês anterior',
                    onPressed: () => setState(
                      () => _mes = DateTime(_mes.year, _mes.month - 1),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${_mesesLongos[_mes.month - 1]} de ${_mes.year}',
                      textAlign: TextAlign.center,
                      style: estiloTitulo(22),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, size: 32),
                    tooltip: 'Mês seguinte',
                    onPressed: () => setState(
                      () => _mes = DateTime(_mes.year, _mes.month + 1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  for (final d in const ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'])
                    Expanded(
                      child: Text(
                        d,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: ShemaColors.douradoClaro,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Column(
                  children: [
                    for (var semana = 0; semana < semanas; semana++)
                      Expanded(
                        child: Row(
                          children: [
                            for (var coluna = 0; coluna < 7; coluna++)
                              Expanded(
                                child: _celulaDia(
                                  semana * 7 + coluna - recuo + 1,
                                  diasNoMes,
                                  hojeDia,
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _celulaDia(int dia, int diasNoMes, DateTime hojeDia) {
    if (dia < 1 || dia > diasNoMes) return const SizedBox.shrink();
    final data = DateTime(_mes.year, _mes.month, dia);
    final passado = data.isBefore(hojeDia);
    final ehHoje = data == hojeDia;
    final escolhido =
        widget.inicial != null &&
        DateTime(
              widget.inicial!.year,
              widget.inicial!.month,
              widget.inicial!.day,
            ) ==
            data;
    // Sem anel: o dia escolhido acende em dourado vivo com sombra
    // colorida; hoje brilha tingido de dourado claro e ganha um ponto
    // sob o número; passado é vidro bem apagado.
    final cor = escolhido
        ? ShemaColors.dourado
        : ehHoje
        ? Color.lerp(ShemaColors.superficie, ShemaColors.douradoClaro, .38)!
        : ShemaColors.superficie;
    final raio = BorderRadius.circular(14);
    return Padding(
      padding: const EdgeInsets.all(3),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: raio,
          onTap: passado ? null : () => Navigator.of(context).pop(data),
          child: Ink(
            decoration: decoracaoVidro(
              cor: cor,
              raio: raio,
              alphaTopo: escolhido
                  ? .95
                  : ehHoje
                  ? .82
                  : passado
                  ? .32
                  : .62,
              alphaBase: escolhido
                  ? .86
                  : ehHoje
                  ? .66
                  : passado
                  ? .24
                  : .48,
              elevacao: escolhido || ehHoje ? 1.25 : .55,
            ),
            child: Stack(
              children: [
                Center(
                  child: Text(
                    '$dia',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: escolhido
                          ? ShemaColors.tinta
                          : passado
                          ? ShemaColors.areia.withValues(alpha: 0.5)
                          : ShemaColors.marfim,
                    ),
                  ),
                ),
                if (ehHoje)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 5,
                    child: Center(
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: escolhido
                              ? ShemaColors.tinta
                              : ShemaColors.douradoClaro,
                          boxShadow: [
                            BoxShadow(
                              color: ShemaColors.douradoClaro.withValues(
                                alpha: .8,
                              ),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EscolherHoraScreen extends StatefulWidget {
  const _EscolherHoraScreen({this.inicial});
  final DateTime? inicial;

  @override
  State<_EscolherHoraScreen> createState() => _EscolherHoraScreenState();
}

class _EscolherHoraScreenState extends State<_EscolherHoraScreen> {
  late int _hora = widget.inicial?.hour ?? 19;
  late int _minuto = widget.inicial?.minute ?? 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelOliva,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Que hora?'),
              Text(
                formatarHora(DateTime(2000, 1, 1, _hora, _minuto)),
                style: estiloTitulo(44, cor: ShemaColors.douradoClaro),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Column(
                  children: [
                    for (var linha = 0; linha < 4; linha++)
                      Expanded(
                        child: Row(
                          children: [
                            for (var coluna = 0; coluna < 6; coluna++)
                              Expanded(child: _celulaHora(linha * 6 + coluna)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final minuto in const [0, 15, 30, 45])
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: _ChipVidro(
                          texto: ':${minuto.toString().padLeft(2, '0')}',
                          selecionado: _minuto == minuto,
                          corSelecionado: ShemaColors.dourado,
                          onTap: () => setState(() => _minuto = minuto),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              BotaoPrincipal(
                texto: 'Confirmar',
                icone: Icons.check,
                cor: ShemaColors.oliva,
                onPressed: () =>
                    Navigator.of(context).pop((hora: _hora, minuto: _minuto)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _celulaHora(int hora) {
    final escolhida = hora == _hora;
    // Sem anel: a hora escolhida acende em dourado vivo, com sombra
    // colorida e ponto sob o número; as outras são vidro escuro.
    final raio = BorderRadius.circular(14);
    return Padding(
      padding: const EdgeInsets.all(3),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: raio,
          onTap: () => setState(() => _hora = hora),
          child: Ink(
            decoration: decoracaoVidro(
              cor: escolhida ? ShemaColors.dourado : ShemaColors.superficie,
              raio: raio,
              alphaTopo: escolhida ? .95 : .62,
              alphaBase: escolhida ? .86 : .48,
              elevacao: escolhida ? 1.25 : .55,
            ),
            child: Stack(
              children: [
                Center(
                  child: Text(
                    '${hora}h',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: escolhida ? ShemaColors.tinta : ShemaColors.marfim,
                    ),
                  ),
                ),
                if (escolhida)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 5,
                    child: Center(
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: ShemaColors.tinta,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Escrever a própria parte
// ---------------------------------------------------------------------------

/// Editor da parte: escreve a monição/catequese/anotação, salva sozinho
/// (debounce) e partilha pela sala no mesmo salvamento da preparação.
class EditorTextoScreen extends StatefulWidget {
  const EditorTextoScreen({
    super.key,
    required this.titulo,
    required this.textoInicial,
    required this.aoMudar,
    this.dica = 'Escreva aqui…',
  });

  final String titulo;
  final String textoInicial;
  final String dica;

  /// Chamado com o texto atual a cada salvamento (debounce e ao sair).
  final ValueChanged<String> aoMudar;

  @override
  State<EditorTextoScreen> createState() => _EditorTextoScreenState();
}

class _EditorTextoScreenState extends State<EditorTextoScreen> {
  late final TextEditingController _controlador = TextEditingController(
    text: widget.textoInicial,
  );
  Timer? _debounce;
  bool _salvo = true;

  void _aoDigitar(String texto) {
    setState(() => _salvo = false);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 700), _salvarAgora);
  }

  void _salvarAgora() {
    _debounce?.cancel();
    widget.aoMudar(_controlador.text);
    if (mounted) setState(() => _salvo = true);
  }

  @override
  void dispose() {
    // Sair da tela nunca perde o que foi escrito.
    if (!_salvo) widget.aoMudar(_controlador.text);
    _debounce?.cancel();
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palavras = contarPalavras(_controlador.text);
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelOliva,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            children: [
              Cabecalho(titulo: widget.titulo),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Selo(
                    texto: palavras == 1 ? '1 palavra' : '$palavras palavras',
                    cor: ShemaColors.superficieAlta,
                    icone: Icons.edit_note,
                  ),
                  const SizedBox(width: 8),
                  Selo(
                    texto: _salvo ? 'Salvo' : 'Salvando…',
                    cor: _salvo
                        ? ShemaColors.pastelOliva
                        : ShemaColors.pastelDourado,
                    icone: Icons.check,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Vidro(
                  raio: BorderRadius.circular(20),
                  alphaTopo: .58,
                  alphaBase: .44,
                  child: TextField(
                    controller: _controlador,
                    onChanged: _aoDigitar,
                    expands: true,
                    maxLines: null,
                    minLines: null,
                    textAlignVertical: TextAlignVertical.top,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    style: const TextStyle(fontSize: 19, height: 1.45),
                    decoration: InputDecoration(
                      hintText: widget.dica,
                      alignLabelWithHint: true,
                      filled: true,
                      fillColor: Colors.transparent,
                      contentPadding: const EdgeInsets.all(18),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              BotaoPrincipal(
                texto: 'Ler na celebração',
                icone: Icons.menu_book,
                cor: ShemaColors.dourado,
                onPressed: _controlador.text.trim().isEmpty
                    ? null
                    : () {
                        _salvarAgora();
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => LeituraParteScreen(
                              titulo: widget.titulo,
                              texto: _controlador.text,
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

// ---------------------------------------------------------------------------
// Ler na celebração: fonte grande, paginado, tela acesa
// ---------------------------------------------------------------------------

class LeituraParteScreen extends StatefulWidget {
  const LeituraParteScreen({
    super.key,
    required this.titulo,
    required this.texto,
  });

  final String titulo;
  final String texto;

  @override
  State<LeituraParteScreen> createState() => _LeituraParteScreenState();
}

class _LeituraParteScreenState extends State<LeituraParteScreen> {
  int _pagina = 0;
  double _fonte = 30;

  @override
  void initState() {
    super.initState();
    // A tela não apaga no meio da monição.
    WakelockPlus.enable().catchError((_) {});
  }

  @override
  void dispose() {
    WakelockPlus.disable().catchError((_) {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelOliva,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
          child: Column(
            children: [
              Vidro(
                cor: Color.lerp(
                  ShemaColors.superficie,
                  TemaLiturgicoScope.de(context).acento,
                  .16,
                )!,
                raio: BorderRadius.circular(999),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, size: 30),
                      color: ShemaColors.douradoClaro,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    Expanded(
                      child: Text(
                        widget.titulo,
                        style: estiloTitulo(22),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.text_decrease, size: 28),
                          tooltip: 'Letra menor',
                          onPressed: _fonte <= 22
                              ? null
                              : () => setState(() {
                                  _fonte -= 2;
                                  _pagina = 0;
                                }),
                        ),
                        IconButton(
                          icon: const Icon(Icons.text_increase, size: 28),
                          tooltip: 'Letra maior',
                          onPressed: _fonte >= 42
                              ? null
                              : () => setState(() {
                                  _fonte += 2;
                                  _pagina = 0;
                                }),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, limites) {
                    final porLinha = ((limites.maxWidth) / (_fonte * 0.50))
                        .floor();
                    final linhas = (limites.maxHeight / (_fonte * 1.42))
                        .floor();
                    final paginas = paginarTexto(
                      widget.texto,
                      maxCaracteres: porLinha * linhas,
                    );
                    final pagina = _pagina.clamp(0, paginas.length - 1);
                    return Column(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapUp: (detalhes) {
                              final direita =
                                  detalhes.localPosition.dx >
                                  limites.maxWidth / 2;
                              setState(() {
                                _pagina = direita
                                    ? (pagina + 1).clamp(0, paginas.length - 1)
                                    : (pagina - 1).clamp(0, paginas.length - 1);
                              });
                            },
                            child: Align(
                              alignment: Alignment.topLeft,
                              child: Text(
                                paginas[pagina],
                                style: TextStyle(
                                  fontSize: _fonte,
                                  height: 1.42,
                                  fontWeight: FontWeight.w600,
                                  color: ShemaColors.marfim,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: BotaoPrincipal(
                                texto: 'Anterior',
                                icone: Icons.chevron_left,
                                altura: 54,
                                cor: ShemaColors.azul,
                                onPressed: pagina == 0
                                    ? null
                                    : () =>
                                          setState(() => _pagina = pagina - 1),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              child: Text(
                                '${pagina + 1} de ${paginas.length}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 17,
                                ),
                              ),
                            ),
                            Expanded(
                              child: BotaoPrincipal(
                                texto: 'Próxima',
                                icone: Icons.chevron_right,
                                altura: 54,
                                cor: ShemaColors.dourado,
                                onPressed: pagina >= paginas.length - 1
                                    ? null
                                    : () =>
                                          setState(() => _pagina = pagina + 1),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
