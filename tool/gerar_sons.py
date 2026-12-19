#!/usr/bin/env python3
"""Gera os sons originais do Shema por síntese própria.

Nenhum sample, canto ou melodia de terceiros é usado: todos os sons são
compostos aqui, a partir de ondas senoidais com envelope (pads, dedilhados
e sinos sintetizados) e um sopro de ruído filtrado gerado com semente fixa.

Uso:
    python3 tool/gerar_sons.py

Saída: assets/audio/*.ogg (Vorbis, via ffmpeg). Se o ffmpeg não estiver
disponível, os arquivos são gravados como .wav (PCM 16 bits) no mesmo lugar.

Clima sonoro: "manhã de Páscoa" — Ré maior luminoso, acordes abertos
(Dmaj9 – Bm7 – Gmaj7 – Aadd9), dedilhado calmo e brilhos suaves.
"""

from __future__ import annotations

import math
import random
import shutil
import struct
import subprocess
import wave
from pathlib import Path

SR = 44_100  # taxa de amostragem (Hz)
ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "assets" / "audio"


def freq(midi: float) -> float:
    """Nota MIDI -> frequência em Hz (A4 = 69 = 440 Hz)."""
    return 440.0 * 2.0 ** ((midi - 69) / 12.0)


class Mixer:
    """Buffer estéreo de floats com soma circular opcional (para loops)."""

    def __init__(self, duration: float, circular: bool = False) -> None:
        self.n = int(round(duration * SR))
        self.left = [0.0] * self.n
        self.right = [0.0] * self.n
        self.circular = circular

    def _add(self, index: int, sample_l: float, sample_r: float) -> None:
        if self.circular:
            index %= self.n
        elif not 0 <= index < self.n:
            return
        self.left[index] += sample_l
        self.right[index] += sample_r

    def tone(
        self,
        start: float,
        duration: float,
        midi: float,
        amp: float = 0.2,
        pan: float = 0.0,
        attack: float = 0.01,
        decay: float = 3.0,
        harmonics: tuple[tuple[float, float], ...] = ((1.0, 1.0), (2.0, 0.35), (3.0, 0.12)),
        glide_to: float | None = None,
        vibrato_hz: float = 0.0,
        vibrato_depth: float = 0.0,
        sustain: bool = False,
        release: float = 0.3,
    ) -> None:
        """Soma uma nota senoidal com harmônicos e envelope.

        sustain=False: envelope percussivo (ataque curto + queda exponencial).
        sustain=True:  envelope de pad (ataque/release suaves, nível constante).
        decay: taxa da queda exponencial (maior = some mais rápido).
        """
        f0 = freq(midi)
        f1 = freq(glide_to) if glide_to is not None else f0
        start_i = int(round(start * SR))
        count = int(round(duration * SR))
        # Pan com potência constante.
        angle = (pan + 1.0) * math.pi / 4.0
        gain_l, gain_r = math.cos(angle), math.sin(angle)
        phase = 0.0
        for i in range(count):
            t = i / SR
            frac = i / max(count - 1, 1)
            # Frequência instantânea (glissando exponencial + vibrato).
            f = f0 * (f1 / f0) ** frac
            if vibrato_hz:
                f *= 1.0 + vibrato_depth * math.sin(2.0 * math.pi * vibrato_hz * t)
            phase += 2.0 * math.pi * f / SR
            # Envelope.
            if sustain:
                env = 1.0
                if t < attack:
                    env = 0.5 - 0.5 * math.cos(math.pi * t / attack)
                tail = duration - t
                if tail < release:
                    env *= 0.5 - 0.5 * math.cos(math.pi * max(tail, 0.0) / release)
            else:
                env = math.exp(-decay * t)
                if t < attack:
                    env *= 0.5 - 0.5 * math.cos(math.pi * t / attack)
                # Fade final curtinho para nunca clicar.
                tail = duration - t
                if tail < 0.02:
                    env *= max(tail, 0.0) / 0.02
            sample = 0.0
            for ratio, h_amp in harmonics:
                sample += h_amp * math.sin(phase * ratio)
            sample *= amp * env
            self._add(start_i + i, sample * gain_l, sample * gain_r)

    def bell(self, start: float, midi: float, amp: float = 0.5, duration: float = 3.5) -> None:
        """Sino sintetizado: parciais inarmônicos, cada um com sua queda."""
        partials = (
            (0.5, 0.55, 1.1),   # suboitava suave
            (1.0, 1.00, 1.5),   # fundamental
            (2.02, 0.55, 2.4),
            (2.74, 0.38, 3.6),
            (3.76, 0.22, 5.2),
            (5.40, 0.10, 8.0),
        )
        for ratio, p_amp, p_decay in partials:
            self.tone(
                start,
                duration,
                midi + 12.0 * math.log2(ratio),
                amp=amp * p_amp,
                attack=0.004,
                decay=p_decay,
                harmonics=((1.0, 1.0),),
            )

    def whoosh(self, start: float, duration: float, amp: float = 0.12, seed: int = 7) -> None:
        """Sopro de ar: ruído branco determinístico com passa-baixas simples."""
        rng = random.Random(seed)
        start_i = int(round(start * SR))
        count = int(round(duration * SR))
        smoothed = 0.0
        for i in range(count):
            t = i / SR
            frac = i / max(count - 1, 1)
            # Coeficiente sobe e desce: o sopro "abre" e depois fecha.
            alpha = 0.02 + 0.30 * math.sin(math.pi * frac) ** 2
            smoothed += alpha * (rng.uniform(-1.0, 1.0) - smoothed)
            env = math.sin(math.pi * frac) ** 1.5
            sample = amp * env * smoothed * 3.0
            # Leve movimento da esquerda para a direita.
            pan = -0.35 + 0.7 * frac
            angle = (pan + 1.0) * math.pi / 4.0
            self._add(start_i + i, sample * math.cos(angle), sample * math.sin(angle))

    def render(self, peak: float) -> bytes:
        """Normaliza para o pico pedido e devolve PCM 16 bits estéreo."""
        current = max(
            max((abs(s) for s in self.left), default=0.0),
            max((abs(s) for s in self.right), default=0.0),
        )
        gain = peak / current if current > 0 else 1.0
        frames = bytearray()
        for l_sample, r_sample in zip(self.left, self.right):
            l_int = int(max(-1.0, min(1.0, l_sample * gain)) * 32767)
            r_int = int(max(-1.0, min(1.0, r_sample * gain)) * 32767)
            frames += struct.pack("<hh", l_int, r_int)
        return bytes(frames)


# ---------------------------------------------------------------------------
# Composições (todas originais, escritas para este app)
# ---------------------------------------------------------------------------

def trilha_home() -> Mixer:
    """Loop ambiente de 24 s: 4 acordes de 6 s, dedilhado e motivo esparso.

    A soma é circular (o rabo do último acorde continua no início), então
    o loop fecha sem clique nem buraco.
    """
    mix = Mixer(24.0, circular=True)
    # (baixo, notas do pad, notas do dedilhado) — Dmaj9, Bm7, Gmaj7, Aadd9.
    chords = [
        (38, [50, 57, 66, 73], [62, 66, 69, 73, 76]),
        (35, [47, 54, 62, 69], [59, 62, 66, 69, 74]),
        (43, [55, 59, 66, 71], [59, 62, 66, 71, 74]),
        (33, [45, 52, 61, 71], [57, 61, 64, 71, 76]),
    ]
    pans = [-0.45, -0.15, 0.15, 0.45]
    for bar, (bass, pad, arp) in enumerate(chords):
        t0 = bar * 6.0
        # Baixo quente, quase só fundamental.
        mix.tone(t0, 6.8, bass + 12, amp=0.16, attack=0.9, release=1.6,
                 sustain=True, harmonics=((1.0, 1.0), (2.0, 0.18)))
        # Pad aberto e respirando devagar.
        for j, note in enumerate(pad):
            mix.tone(t0, 7.2, note, amp=0.075, pan=pans[j], attack=1.6,
                     release=2.0, sustain=True,
                     harmonics=((1.0, 1.0), (2.0, 0.22), (3.0, 0.05)),
                     vibrato_hz=0.18 + 0.05 * j, vibrato_depth=0.0012)
        # Dedilhado calmo: sobe e desce pelo acorde, a cada 0,75 s.
        pattern = [0, 1, 2, 3, 4, 3, 2, 1]
        for step, idx in enumerate(pattern):
            mix.tone(t0 + 0.375 + step * 0.75, 2.2, arp[idx] + 12, amp=0.085,
                     pan=-0.5 + step * (1.0 / 7.0), attack=0.008, decay=2.1,
                     harmonics=((1.0, 1.0), (2.0, 0.30), (3.0, 0.08)))
    # Motivo melódico esparso e original (três notas por acorde, bem suaves).
    motif = [
        (0.75, 78), (2.25, 76), (3.75, 74),      # sobre Dmaj9
        (6.75, 74), (8.25, 71), (9.75, 74),      # sobre Bm7
        (12.75, 71), (14.25, 74), (15.75, 78),   # sobre Gmaj7
        (18.75, 76), (20.25, 73), (21.75, 74),   # sobre Aadd9 (volta ao Ré)
    ]
    for start, note in motif:
        mix.tone(start, 2.6, note, amp=0.11, pan=0.1, attack=0.02, decay=1.5,
                 harmonics=((1.0, 1.0), (2.0, 0.18)),
                 vibrato_hz=4.6, vibrato_depth=0.0025)
        # Brilho uma oitava acima, bem baixinho.
        mix.tone(start, 1.8, note + 12, amp=0.022, pan=-0.2, attack=0.01, decay=2.6,
                 harmonics=((1.0, 1.0),))
    return mix


def abrir_area() -> Mixer:
    """Abrir uma área: sopro de ar + subida Ré–Fá#–Lá dedilhada."""
    mix = Mixer(0.85)
    mix.whoosh(0.0, 0.7, amp=0.10)
    for i, note in enumerate([62, 66, 69, 74]):
        mix.tone(0.05 + i * 0.09, 0.55, note, amp=0.20, pan=-0.3 + i * 0.2,
                 attack=0.006, decay=5.0,
                 harmonics=((1.0, 1.0), (2.0, 0.32), (3.0, 0.10)))
    return mix


def confirmar() -> Mixer:
    """Confirmar: duas notas quentes e resolvidas (Lá -> Ré)."""
    mix = Mixer(0.7)
    mix.tone(0.0, 0.45, 69, amp=0.30, attack=0.006, decay=6.0,
             harmonics=((1.0, 1.0), (2.0, 0.35), (3.0, 0.10)))
    mix.tone(0.11, 0.58, 74, amp=0.34, attack=0.006, decay=4.6,
             harmonics=((1.0, 1.0), (2.0, 0.35), (3.0, 0.10)))
    mix.tone(0.11, 0.58, 86, amp=0.05, attack=0.006, decay=6.5,
             harmonics=((1.0, 1.0),))
    return mix


def votar() -> Mixer:
    """Votar: toque de madeira + blip curto e claro."""
    mix = Mixer(0.4)
    # Toque: senoide curta com altura caindo (corpo de madeira).
    mix.tone(0.0, 0.16, 81, amp=0.42, attack=0.002, decay=26.0,
             harmonics=((1.0, 1.0), (2.7, 0.25)), glide_to=69)
    mix.tone(0.045, 0.32, 78, amp=0.22, attack=0.004, decay=9.0,
             harmonics=((1.0, 1.0), (2.0, 0.30)))
    return mix


def vitoria() -> Mixer:
    """Vitória: fanfarra gentil em Ré maior, com acorde final brilhando."""
    mix = Mixer(2.2)
    notes = [(0.00, 62), (0.14, 66), (0.28, 69), (0.42, 74), (0.62, 78)]
    for start, note in notes:
        mix.tone(start, 1.1, note, amp=0.26, pan=-0.25 + start * 0.6,
                 attack=0.008, decay=3.4,
                 harmonics=((1.0, 1.0), (2.0, 0.38), (3.0, 0.14), (4.0, 0.05)))
    # Acorde de chegada (Ré–Fá#–Lá–Dó#) sustentado e suave.
    for j, note in enumerate([62, 66, 69, 73, 78]):
        mix.tone(0.62, 1.55, note, amp=0.13, pan=-0.4 + j * 0.2,
                 attack=0.05, release=0.9, sustain=True,
                 harmonics=((1.0, 1.0), (2.0, 0.25), (3.0, 0.06)))
    # Chuva de brilhos descendo devagar.
    for i, note in enumerate([90, 88, 86, 83, 81]):
        mix.tone(0.75 + i * 0.13, 0.8, note, amp=0.045, pan=0.4 - i * 0.2,
                 attack=0.005, decay=5.5, harmonics=((1.0, 1.0),))
    return mix


def moeda() -> Mixer:
    """Moeda: dois pings cristalinos subindo (Lá -> Ré agudo)."""
    mix = Mixer(0.65)
    mix.tone(0.0, 0.22, 81, amp=0.30, attack=0.003, decay=14.0,
             harmonics=((1.0, 1.0), (3.0, 0.18)))
    mix.tone(0.09, 0.55, 86, amp=0.32, attack=0.003, decay=6.0,
             harmonics=((1.0, 1.0), (2.0, 0.22), (3.0, 0.10)))
    mix.tone(0.09, 0.4, 98, amp=0.05, attack=0.003, decay=9.0,
             harmonics=((1.0, 1.0),))
    return mix


def recolhimento() -> Mixer:
    """Recolhimento: um único sino suave em Ré, com cauda longa."""
    mix = Mixer(4.0)
    mix.bell(0.05, 62, amp=0.42, duration=3.9)
    return mix


def build_all() -> dict[str, tuple[Mixer, float]]:
    """Nome -> (mixer, pico de normalização)."""
    return {
        "trilha_home": (trilha_home(), 0.58),
        "abrir_area": (abrir_area(), 0.80),
        "confirmar": (confirmar(), 0.85),
        "votar": (votar(), 0.85),
        "vitoria": (vitoria(), 0.88),
        "moeda": (moeda(), 0.85),
        "recolhimento": (recolhimento(), 0.82),
    }


def write_wav(path: Path, pcm: bytes) -> None:
    with wave.open(str(path), "wb") as wav:
        wav.setnchannels(2)
        wav.setsampwidth(2)
        wav.setframerate(SR)
        wav.writeframes(pcm)


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    ffmpeg = shutil.which("ffmpeg")
    for name, (mix, peak) in build_all().items():
        wav_path = OUT_DIR / f"{name}.wav"
        write_wav(wav_path, mix.render(peak))
        if ffmpeg:
            ogg_path = OUT_DIR / f"{name}.ogg"
            subprocess.run(
                [ffmpeg, "-y", "-v", "error", "-i", str(wav_path),
                 "-c:a", "libvorbis", "-q:a", "3", str(ogg_path)],
                check=True,
            )
            wav_path.unlink()
            final = ogg_path
        else:
            final = wav_path
        seconds = mix.n / SR
        print(f"{final.name}: {seconds:.2f}s, {final.stat().st_size} bytes")


if __name__ == "__main__":
    main()
