#!/usr/bin/env python3
"""Trata o fundo das imagens de avatar para a aba 'Fundo' (2026-12-23).

O fundo real da imagem era a folha dourada ornamentada atrás do
personagem. Em vez de gerar uma imagem nova por personagem x
acessório x cor (18 x 5 x 13 = 1170 imagens), cada imagem é
tratada uma única vez:

- a máscara do personagem vem do U²-Net (modelo silueta, via
  onnxruntime), que separa bem cabelo, véu e roupa clara da
  folha dourada — cor sozinha não separa (blusa creme tem a
  mesma cor do ouro);
- o personagem fica opaco, com a cor original;
- a folha vira sombreamento: RGB preto e alfa conforme a
  luminância da textura (gravura escura = alfa maior). No app,
  o degradê da cor escolhida é pintado atrás e a folha escurece
  por cima, preservando textura e auréola em qualquer cor, sem
  halo dourado.

Uso (originais guardados fora do repo, em shema-apk/):

    python3 tool/processar_fundo_avatares.py \
        --origem ~/workspace/shema-apk/avatares-originais-b64 \
        --destino assets/avatares_b64 \
        --modelo ~/.cache/avatar-modelos/silueta.onnx

Requer: pillow, numpy, onnxruntime. O modelo silueta.onnx vem
dos releases do rembg (github.com/danielgatis/rembg).
"""

import argparse
import base64
import io
import os
import sys

import numpy as np
from PIL import Image, ImageFilter


def mascara_personagem(sessao, entrada, imagem):
    pequeno = imagem.resize((320, 320), Image.LANCZOS)
    a = np.asarray(pequeno).astype(np.float32) / 255
    a = (a - np.array([0.485, 0.456, 0.406])) / np.array(
        [0.229, 0.224, 0.225]
    )
    x = a.transpose(2, 0, 1)[None].astype(np.float32)
    saida = sessao.run(None, {entrada: x})[0][0, 0]
    m = (saida - saida.min()) / (saida.max() - saida.min() + 1e-9)
    m = Image.fromarray((m * 255).astype(np.uint8)).resize(
        imagem.size, Image.BILINEAR
    )
    return np.asarray(m).astype(np.float32) / 255


def tratar(imagem, mascara):
    a = np.asarray(imagem).astype(np.float32) / 255
    # alfa do fundo: 1 onde é folha, 0 onde é personagem, com
    # transição curta na fronteira (sem franja dourada).
    fundo = 1 - np.clip((mascara - 0.40) / 0.28, 0, 1)
    lum = 0.299 * a[..., 0] + 0.587 * a[..., 1] + 0.114 * a[..., 2]
    # Suavizar um fio a textura da folha: comprime bem melhor e
    # no tamanho de exibição (até 185) não se percebe.
    lum = (
        np.asarray(
            Image.fromarray((lum * 255).astype(np.uint8)).filter(
                ImageFilter.GaussianBlur(0.7)
            )
        ).astype(np.float32)
        / 255
    )
    fator = np.clip(0.32 + 1.08 * lum, 0.30, 1.0)
    alfa = (1 - fundo) + fundo * (1 - fator)
    rgb = a * (1 - fundo[..., None])  # folha com RGB preto
    return Image.fromarray(
        np.dstack([rgb * 255, alfa * 255]).astype(np.uint8), "RGBA"
    )


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--origem", required=True)
    ap.add_argument("--destino", required=True)
    ap.add_argument("--modelo", required=True)
    args = ap.parse_args()

    import onnxruntime as ort

    sessao = ort.InferenceSession(
        args.modelo, providers=["CPUExecutionProvider"]
    )
    entrada = sessao.get_inputs()[0].name

    origem = os.path.expanduser(args.origem)
    destino = os.path.expanduser(args.destino)
    os.makedirs(destino, exist_ok=True)
    arquivos = sorted(f for f in os.listdir(origem) if f.endswith(".b64"))
    total_antes = total_depois = 0
    for nome in arquivos:
        bruto = base64.b64decode(open(os.path.join(origem, nome)).read())
        imagem = Image.open(io.BytesIO(bruto)).convert("RGB")
        mascara = mascara_personagem(sessao, entrada, imagem)
        tratada = tratar(imagem, mascara)
        buf = io.BytesIO()
        tratada.save(buf, "WEBP", quality=72, alpha_quality=70, method=6)
        codificado = base64.b64encode(buf.getvalue()).decode()
        with open(os.path.join(destino, nome), "w") as f:
            f.write(codificado)
        total_antes += len(bruto)
        total_depois += len(buf.getvalue())
        print(
            f"{nome}: personagem {mascara.mean():.2f} "
            f"{len(bruto)} -> {len(buf.getvalue())} bytes",
            flush=True,
        )
    print(
        f"TOTAL {len(arquivos)} imagens: {total_antes} -> "
        f"{total_depois} bytes (binário; em b64 x4/3)"
    )


if __name__ == "__main__":
    sys.exit(main())
