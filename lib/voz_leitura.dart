/// Vozes de leitura do Dabar: síntese de voz do próprio aparelho,
/// sem servidor e sem enviar texto para fora. No Android, a ponte
/// nativa usa o TextToSpeech instalado; as vozes reais dependem do
/// aparelho, e os perfis abaixo ajustam tom e ritmo sobre elas.
library;

import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import 'oracoes.dart';

class PerfilVoz {
  const PerfilVoz({
    required this.id,
    required this.nome,
    required this.tom,
    required this.ritmo,
    required this.personagem,
    required this.descricao,
  });

  final String id;
  final String nome;

  /// Multiplicadores do TTS: 1 é o padrão do aparelho.
  final double tom;
  final double ritmo;

  /// Personagem que apresenta a voz na tela.
  final String personagem;

  /// Feminina profunda ou masculina profunda.
  final String descricao;
}

const perfisVoz = <PerfilVoz>[
  // As duas vozes boas de antes, gravadas e profundas: Serena
  // feminina e Forte masculina. O tom/ritmo abaixo só vale para
  // o texto sem gravação (mistérios, intenções, latim), na mesma
  // direção profunda, sem distorcer.
  PerfilVoz(
    id: 'serena',
    nome: 'Serena',
    tom: 0.90,
    ritmo: 0.88,
    personagem: 'peregrina',
    descricao: 'Feminina profunda',
  ),
  PerfilVoz(
    id: 'forte',
    nome: 'Forte',
    tom: 0.80,
    ritmo: 0.86,
    personagem: 'profeta',
    descricao: 'Masculina profunda',
  ),
];

PerfilVoz perfilVozPorId(String? id) =>
    perfisVoz.firstWhere((p) => p.id == id, orElse: () => perfisVoz.first);

class VozDoAparelho {
  const VozDoAparelho({
    required this.nome,
    required this.idioma,
    this.qualidade = 0,
  });

  final String nome;
  final String idioma;
  final int qualidade;

  String get rotulo {
    final limpo = nome
        .replaceAll(RegExp(r'[-_]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return limpo.isEmpty ? idioma : limpo;
  }
}

/// Contrato da voz, trocável em teste e print.
abstract interface class VozLeitura {
  Future<List<VozDoAparelho>> vozes();
  Future<bool> falar({
    required String texto,
    required IdiomaOracao idioma,
    required PerfilVoz perfil,
    String vozAparelho = '',
    String? oracaoId,
  });
  Future<void> parar();
}

/// Perfis com voz gravada embutida (português): Serena e Forte.
/// O latim usa a voz do aparelho, sem distorcer o tom.
const perfisComVozGravada = {'serena', 'forte'};

/// Orações com gravação embutida. As demais (Imaculada,
/// Providência e as que entrarem) são lidas pela voz do aparelho.
const oracoesComVozGravada = {
  'pai-nosso',
  'ave-maria',
  'gloria',
  'credo',
  'salve-rainha',
  'anjo-de-deus',
  'vinde-espirito-santo',
  'alma-de-cristo',
  'lembrai-vos',
  'ato-de-contricao',
  'sinal-da-cruz',
  'oh-meu-jesus',
};

String? caminhoVozGravada({
  required PerfilVoz perfil,
  required IdiomaOracao idioma,
  String? oracaoId,
}) {
  if (idioma != IdiomaOracao.portugues || oracaoId == null) return null;
  if (!perfisComVozGravada.contains(perfil.id)) return null;
  if (!oracoesComVozGravada.contains(oracaoId)) return null;
  return 'audio/oracoes/${perfil.id}-$oracaoId.ogg';
}

class VozLeituraAparelho implements VozLeitura {
  VozLeituraAparelho([MethodChannel? canal])
    : _canal = canal ?? const MethodChannel('br.com.cainalo.shema/voz');

  final MethodChannel _canal;

  /// Um único tocador para o app inteiro: cada tela criava a sua
  /// instância e o "Parar" parava um tocador diferente do que estava
  /// falando (bug relatado no aparelho em 2026-12-21).
  static final AudioPlayer _gravada = AudioPlayer();

  /// Geração da leitura: parar (ou começar outra) invalida qualquer
  /// "falar" ainda em andamento, para nada começar depois do Parar.
  static int _geracao = 0;

  @override
  Future<List<VozDoAparelho>> vozes() async {
    try {
      final resposta = await _canal.invokeListMethod<dynamic>('vozes');
      final lista = <VozDoAparelho>[
        for (final item in resposta ?? const [])
          if (item is Map)
            VozDoAparelho(
              nome: '${item['nome'] ?? ''}',
              idioma: '${item['idioma'] ?? ''}',
              qualidade: (item['qualidade'] as num?)?.toInt() ?? 0,
            ),
      ]..removeWhere((v) => v.nome.isEmpty);
      lista.sort((a, b) {
        final idioma = a.idioma.compareTo(b.idioma);
        if (idioma != 0) return idioma;
        return b.qualidade.compareTo(a.qualidade);
      });
      return lista;
    } on MissingPluginException {
      return const [];
    } on PlatformException catch (e) {
      debugPrint('Dabar voz: ${e.message}');
      return const [];
    }
  }

  @override
  Future<bool> falar({
    required String texto,
    required IdiomaOracao idioma,
    required PerfilVoz perfil,
    String vozAparelho = '',
    String? oracaoId,
  }) async {
    final geracao = ++_geracao;
    await _pararTudo();
    if (geracao != _geracao) return false;
    final gravada = caminhoVozGravada(
      perfil: perfil,
      idioma: idioma,
      oracaoId: oracaoId,
    );
    if (gravada != null) {
      try {
        await _gravada.play(AssetSource(gravada));
        if (geracao != _geracao) {
          await _gravada.stop();
          return false;
        }
        return true;
      } catch (e) {
        debugPrint('Dabar voz gravada: $e');
      }
    }
    final limpo = textoParaVoz(texto);
    if (limpo.isEmpty) return false;
    try {
      return await _canal.invokeMethod<bool>('falar', {
            'texto': limpo,
            'idioma': idioma.codigoVoz,
            'voz': vozAparelho,
            'tom': perfil.tom,
            'ritmo': perfil.ritmo,
          }) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException catch (e) {
      debugPrint('Dabar voz: ${e.message}');
      return false;
    }
  }

  Future<void> _pararTudo() async {
    try {
      await _gravada.stop();
    } catch (_) {
      // Parar nunca quebra a oração.
    }
    try {
      await _canal.invokeMethod<void>('parar');
    } on MissingPluginException {
      // Sem ponte nativa (teste/print), nada a parar.
    } on PlatformException {
      // Parar nunca quebra a oração.
    }
  }

  @override
  Future<void> parar() async {
    _geracao++;
    await _pararTudo();
  }
}

/// Limpa marcas de leitura (versículo/resposta, quebras) para a voz
/// não soletrar símbolos.
String textoParaVoz(String texto) => texto
    .replaceAll('℣.', '')
    .replaceAll('℟.', '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Vozes úteis para a tela de escolha: só português e latim.
/// Voz de outra língua lendo português soa estranha (relato de
/// 2026-12-21), então italiano/espanhol não aparecem mais aqui.
List<VozDoAparelho> vozesParaEscolha(List<VozDoAparelho> todas) {
  int prioridade(VozDoAparelho v) {
    final idioma = v.idioma.toLowerCase();
    if (idioma.startsWith('pt')) return 0;
    if (idioma.startsWith('la')) return 1;
    return 2;
  }

  final filtradas = [
    for (final v in todas)
      if (prioridade(v) < 2) v,
  ];
  filtradas.sort((a, b) {
    final p = prioridade(a).compareTo(prioridade(b));
    if (p != 0) return p;
    return b.qualidade.compareTo(a.qualidade);
  });
  return filtradas;
}
