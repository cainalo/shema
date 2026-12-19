/// Sons do Shemá em canal de mídia (nunca som de toque), com mudo lembrado.
library;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class ShemaSom {
  ShemaSom._();
  static final ShemaSom instancia = ShemaSom._();

  final AudioPlayer _efeitos = AudioPlayer();
  final AudioPlayer _trilha = AudioPlayer();
  bool ligado = true;
  bool _contextoPronto = false;

  Future<void> _preparar() async {
    if (_contextoPronto) return;
    _contextoPronto = true;
    final contexto = AudioContext(
      android: const AudioContextAndroid(
        isSpeakerphoneOn: false,
        stayAwake: false,
        contentType: AndroidContentType.music,
        usageType: AndroidUsageType.media,
        audioFocus: AndroidAudioFocus.gainTransientMayDuck,
      ),
      iOS: AudioContextIOS(category: AVAudioSessionCategory.playback),
    );
    await _efeitos.setAudioContext(contexto);
    await _trilha.setAudioContext(contexto);
    await _trilha.setReleaseMode(ReleaseMode.loop);
    await _trilha.setVolume(0.35);
  }

  Future<void> tocar(String nome) async {
    if (!ligado) return;
    try {
      await _preparar();
      await _efeitos.stop();
      await _efeitos.play(AssetSource('audio/$nome.ogg'));
    } catch (_) {
      // Som nunca quebra o fluxo.
    }
  }

  Future<void> trilhaHome() async {
    if (!ligado) return;
    try {
      await _preparar();
      if (_trilha.state == PlayerState.playing) return;
      await _trilha.play(AssetSource('audio/trilha_home.ogg'));
    } catch (_) {}
  }

  Future<void> pararTrilha() async {
    try {
      await _trilha.stop();
    } catch (_) {}
  }

  void vibrarLeve() => HapticFeedback.lightImpact();
  void vibrarConfirmar() => HapticFeedback.mediumImpact();
}
