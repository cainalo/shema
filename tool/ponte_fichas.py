#!/usr/bin/env python3
"""Ponte das fichas — lado do Muse.

O Dabar sobe a ficha escaneada pendente para a caixa postal da
ponte no Netlify do Cainã (shem-ia.netlify.app, sem Lovable);
aqui o Muse lista/baixa, reconstrói e transcreve (olhando a
imagem), e devolve Digital + Transcrita para o app salvar sozinho
na página do canto. Depois de entregar, embalar também no código
(tool/embalar_ficha.py) para quem baixar o app já receber pronta.

Autenticação: cada pedido vai assinado (Ed25519) com a chave
privada em ~/.config/dabar-ponte/chave-privada.pem (fora do
repositório, nunca no app); o servidor guarda só a chave pública,
então não há segredo para configurar no Netlify nem no Lovable.

Uso:
  python3 tool/ponte_fichas.py listar
  python3 tool/ponte_fichas.py sombra   # acumulado do reconhecedor local
  python3 tool/ponte_fichas.py baixar <slug> <assinatura>
  python3 tool/ponte_fichas.py entregar <slug> <assinatura> \
      --digital ficha.json --transcrita ficha.txt

Citação (Cainã, 2026-12-22): a fonte primária é a citação
marcada na própria ficha reconstruída/transcrita. Reconstruir
inclui lê-la da ficha e gravá-la em `referencia` na Digital
(ou passar --referencia "Ct 1,2-8" lido da ficha). A entrega
valida livro/capítulo/versículos contra a Bíblia embutida; o
app transforma em ligação canto ↔ leitura nos dois sentidos
sozinho. Citação ausente/ilegível/ambígua para a entrega para
revisão — só segue com --sem-citacao-confirmado, registrado,
sem inventar ligação.

Elementos a mais (Cainã, 2026-12-22 20:41): capturar tudo
que a ficha impressa traz — etapa, BIS lateral com traço e
abrangência (nunca como verso), notas de rodapé e diagramas
de acorde do pé da folha (ver tool/elementos_ficha.py). A
entrega valida esses campos.

O acumulado do reconhecedor local em modo sombra sobe como
estado "sombra" (slug sombra-local, só números da medição,
nenhum verso/foto): `sombra` baixa o mais recente e resume
contra o critério de troca do plano (30 fichas reais, título
100%, >=99% dos caracteres, >=98% dos acordes na posição,
linha inventada/perdida em <=2% das fichas). Até o critério
fechar, IA/ponte continua o caminho principal.

Ficha já pronta no aparelho sincroniza como estado
"sincronizada" (cópia escaneada/Digital/Transcrita + citação):
listar mostra, baixar grava os três arquivos e confere a
citação marcada para ligar/embalar. Nada volta para
sobrescrever o aparelho.
"""

import argparse
import base64
import hashlib
import http.client
import json
import os
import subprocess
import sys
import tempfile
import time
import urllib.parse
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from citacao_ficha import analisar_citacao, conferir_citacao_da_digital  # noqa: E402
from elementos_ficha import validar_elementos_digital  # noqa: E402

BASE = os.environ.get("PONTE_URL", "https://shem-ia.netlify.app").rstrip("/")
PASTA = Path.home() / "workspace" / "dabar-ponte-fichas"
CHAVE = Path.home() / ".config" / "dabar-ponte" / "chave-privada.pem"


def assinar(metodo: str, caminho: str, corpo: bytes) -> dict:
    """Assina método/caminho/timestamp/hash do corpo (Ed25519)."""
    if not CHAVE.exists():
        sys.exit(f"Sem chave da ponte: crie {CHAVE} (Ed25519).")
    timestamp = str(int(time.time()))
    mensagem = (
        f"{metodo}\n{caminho}\n{timestamp}\n"
        f"{hashlib.sha256(corpo).hexdigest()}"
    ).encode()
    # Ed25519 no openssl é operação de uma vez só: precisa de
    # arquivo de entrada, não aceita stdin em pipe.
    with tempfile.TemporaryDirectory() as pasta:
        entrada = Path(pasta) / "mensagem"
        saida = Path(pasta) / "assinatura"
        entrada.write_bytes(mensagem)
        proc = subprocess.run(
            [
                "openssl", "pkeyutl", "-sign", "-inkey", str(CHAVE),
                "-rawin", "-in", str(entrada), "-out", str(saida),
            ],
            capture_output=True,
        )
        if proc.returncode != 0 or not saida.exists():
            sys.exit("Não consegui assinar o pedido da ponte (openssl).")
        assinatura = saida.read_bytes()
    return {
        "X-Ponte-Timestamp": timestamp,
        "X-Ponte-Assinatura": base64.b64encode(assinatura).decode(),
    }


def chamar(metodo: str, caminho: str, corpo=None):
    dados = json.dumps(corpo).encode() if corpo is not None else b""
    req = urllib.request.Request(
        f"{BASE}{caminho}",
        method=metodo,
        headers={
            **assinar(metodo, caminho, dados),
            "Content-Type": "application/json",
        },
        data=dados if corpo is not None else None,
    )
    try:
        with urllib.request.urlopen(req, timeout=120) as resp:
            try:
                corpo_resp = resp.read()
            except http.client.IncompleteRead as e:
                # O Netlify às vezes fecha sem o terminador do
                # último chunk, mas o corpo já veio inteiro:
                # só aceita o parcial se for JSON válido.
                corpo_resp = e.partial
            return json.loads(corpo_resp.decode())
    except urllib.error.HTTPError as e:
        try:
            detalhe = e.read().decode(errors="replace")[:300]
        except Exception:
            detalhe = "(sem corpo legível; rota provavelmente não publicada)"
        sys.exit(f"Ponte respondeu {e.code}: {detalhe}")
    except urllib.error.URLError as e:
        sys.exit(f"Sem acesso à ponte: {e}")


def listar(_args):
    dados = chamar("GET", "/api/public/ponte/muse/fichas")
    fichas = dados.get("fichas", [])
    if not fichas:
        print("Nenhuma ficha aguardando nem sincronizada na ponte.")
        return
    for f in fichas:
        estado = f.get("estado", "aguardando")
        referencia = f.get("referencia") or ""
        extra = f"  citação marcada: {referencia}" if referencia else ""
        print(f"{f['slug']}  {f['assinatura']}  [{estado}]  "
              f"{f.get('nome', '')}  desde {f.get('criado_em', '')}{extra}")


def baixar(args):
    q = urllib.parse.urlencode(
        {"slug": args.slug, "assinatura": args.assinatura}
    )
    dados = chamar("GET", f"/api/public/ponte/muse/fichas?{q}")
    destino = PASTA / args.slug
    destino.mkdir(parents=True, exist_ok=True)
    imagem = base64.b64decode(dados.get("imagem_base64") or "")
    if imagem:
        (destino / "escaneada.jpg").write_bytes(imagem)
    meta = {k: dados.get(k) for k in
            ("slug", "nome", "assinatura", "mime", "estado",
             "referencia", "criado_em")}
    (destino / "meta.json").write_text(
        json.dumps(meta, ensure_ascii=False, indent=2)
    )
    print(f"{destino} ({len(imagem)} bytes de foto) — "
          f"{meta.get('nome', '')} [{meta.get('estado', '')}]")
    if dados.get("estado") in ("sincronizada", "pronta"):
        # Já reconstruída no aparelho: grava Digital/Transcrita e
        # confere a citação marcada nela (fonte primária) para
        # ligar canto ↔ leitura e embalar no código.
        digital = dados.get("digital") or {}
        (destino / "digital.json").write_text(
            json.dumps(digital, ensure_ascii=False, indent=2)
        )
        (destino / "transcrita.txt").write_text(
            (dados.get("poema") or "").strip() + "\n"
        )
        referencia = dados.get("referencia") or digital.get("referencia")
        passagens, revisao = analisar_citacao(referencia)
        if revisao:
            print(f"Citação marcada EM REVISÃO: {revisao}")
        else:
            ligadas = ", ".join(p["referencia"] for p in passagens)
            print(f"Citação marcada na ficha, válida: {ligadas}")
        print("Pronta para embalar: tool/embalar_ficha.py "
              f"--nome \"{meta.get('nome', '')}\" "
              f"--escaneada {destino / 'escaneada.jpg'} "
              f"--digital {destino / 'digital.json'} "
              f"--transcrita {destino / 'transcrita.txt'}")


def normalizar_digital(digital):
    """Mesmos tipos que o app grava (FichaDigital.toJsonString).

    Defeito de 2026-12-22: as 9 primeiras entregas foram com
    `pagina` como número (27) e o app, que esperava texto,
    descartava a entrega pronta como se ainda estivesse
    aguardando — selo preso, ficha nunca salva. Normaliza
    aqui e valida antes de entregar, para não repetir.
    """
    for campo in ("titulo", "referencia", "pagina"):
        valor = digital.get(campo)
        if isinstance(valor, (int, float)):
            digital[campo] = str(int(valor)) if float(valor).is_integer() \
                else str(valor)
        elif valor is not None and not isinstance(valor, str):
            sys.exit(f"Digital com {campo} inválido: {valor!r}")
    if not isinstance(digital.get("colunas"), list):
        sys.exit("Digital sem colunas: não entrego.")
    try:
        validar_elementos_digital(digital)
    except ValueError as erro:
        sys.exit(f"Digital com elemento inválido, não entrego: {erro}")
    return digital


def entregar(args):
    digital = normalizar_digital(json.loads(Path(args.digital).read_text()))
    if args.referencia:
        digital["referencia"] = args.referencia
    passagens, revisao = conferir_citacao_da_digital(
        digital, sem_citacao_confirmado=args.sem_citacao_confirmado
    )
    poema = Path(args.transcrita).read_text().strip()
    colunas = digital.get("colunas") or []
    versos = sum(
        len(bloco.get("linhas") or [])
        for coluna in colunas
        for bloco in (coluna or [])
    )
    if versos == 0 or not poema:
        sys.exit("Digital sem versos ou transcrita vazia: não entrego.")
    dados = chamar(
        "POST",
        "/api/public/ponte/muse/fichas",
        {
            "slug": args.slug,
            "assinatura": args.assinatura,
            "digital": digital,
            "poema": poema,
        },
    )
    if revisao:
        print(f"Entregue SEM ligação (revisão registrada): {revisao}")
    else:
        ligadas = ", ".join(p["referencia"] for p in passagens)
        print(f"Citação ligada nos dois sentidos: {ligadas}")
    print(f"Entregue: {dados}")


def sombra(_args):
    """Acumulado da sombra local: resumo contra o critério."""
    dados = chamar("GET", "/api/public/ponte/muse/fichas")
    entradas = [f for f in dados.get("fichas", [])
                if f.get("estado") == "sombra"]
    if not entradas:
        print("Nenhum acumulado da sombra na ponte ainda — a "
              "primeira medição real só existe depois de ele "
              "instalar a versão com a sombra ligada e uma ficha "
              "nova passar pela ponte/IA.")
        return
    ultima = entradas[-1]
    q = urllib.parse.urlencode(
        {"slug": ultima["slug"], "assinatura": ultima["assinatura"]}
    )
    detalhe = chamar("GET", f"/api/public/ponte/muse/fichas?{q}")
    registros = detalhe.get("sombra") or []
    # Mesma régua do app (resumoSombraLocal): só a medição mais
    # recente de cada canto conta; reescanear não vira ficha nova.
    recentes = {}
    for r in registros:
        if r.get("slug"):
            recentes[r["slug"]] = r
    medicoes = list(recentes.values())
    caracteres = sum(r.get("caracteresGabarito") or 0 for r in medicoes)
    erros = sum(r.get("errosCaracteres") or 0 for r in medicoes)
    acordes = sum(r.get("acordesGabarito") or 0 for r in medicoes)
    posicao = sum(r.get("acordesPosicaoCerta") or 0 for r in medicoes)
    titulos = sum(1 for r in medicoes if r.get("tituloCerto"))
    linha_errada = sum(
        1 for r in medicoes
        if (r.get("versosPerdidos") or 0) + (r.get("versosInventados") or 0) > 0
    )
    tempos = [r["tempoMs"] for r in medicoes
              if isinstance(r.get("tempoMs"), (int, float))]
    print(f"Sombra local: {len(medicoes)} ficha(s) medida(s) "
          f"({len(registros)} registro(s) no histórico), "
          f"desde {ultima.get('criado_em', '')}")
    for r in sorted(medicoes, key=lambda r: r["slug"]):
        print(f"  {r['slug']}: título {'certo' if r.get('tituloCerto') else 'ERRADO'}, "
              f"caracteres {r.get('errosCaracteres')}/{r.get('caracteresGabarito')} erros, "
              f"acordes na posição {r.get('acordesPosicaoCerta')}/{r.get('acordesGabarito')}, "
              f"versos perdidos {r.get('versosPerdidos')} inventados "
              f"{r.get('versosInventados')}, confiança baixa "
              f"{r.get('tokensBaixaConfianca')} token(s) em "
              f"{r.get('faixasBaixaConfianca')} faixa(s), "
              f"{r.get('tempoMs')} ms")
    frac_car = 1 - erros / caracteres if caracteres else 1
    frac_aco = posicao / acordes if acordes else 1
    print(f"Títulos {titulos}/{len(medicoes)}; caracteres certos "
          f"{frac_car:.2%} (critério >=99%); acordes na posição "
          f"{frac_aco:.2%} (critério >=98%); fichas com linha "
          f"errada {linha_errada}/{len(medicoes)} (critério <=2%)"
          + (f"; tempo médio {sum(tempos)//len(tempos)} ms" if tempos else ""))
    faltas = []
    if len(medicoes) < 30:
        faltas.append(f"só {len(medicoes)} fichas (critério: pelo menos 30)")
    if titulos < len(medicoes):
        faltas.append("título errado em alguma ficha (critério: 100%)")
    if frac_car < 0.99:
        faltas.append("caracteres abaixo de 99%")
    if frac_aco < 0.98:
        faltas.append("acordes na posição abaixo de 98%")
    if medicoes and linha_errada / len(medicoes) > 0.02:
        faltas.append("linha inventada/perdida em mais de 2% das fichas")
    if faltas:
        print("Ainda NÃO troca o padrão — falta: " + "; ".join(faltas)
              + ". IA/ponte continua o caminho principal.")
    else:
        print("Critério numérico fechado; ainda faltam teste cego "
              "contra a IA e tempo no aparelho antes de trocar.")


def apagar(args):
    dados = chamar(
        "POST",
        "/api/public/ponte/muse/fichas",
        {"slug": args.slug, "assinatura": args.assinatura, "apagar": True},
    )
    print(f"Apagada da ponte: {dados}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="comando", required=True)
    sub.add_parser("listar").set_defaults(func=listar)
    sub.add_parser("sombra").set_defaults(func=sombra)
    p = sub.add_parser("baixar")
    p.add_argument("slug")
    p.add_argument("assinatura")
    p.set_defaults(func=baixar)
    p = sub.add_parser("entregar")
    p.add_argument("slug")
    p.add_argument("assinatura")
    p.add_argument("--digital", required=True)
    p.add_argument("--transcrita", required=True)
    p.add_argument(
        "--referencia",
        help='citação impressa na ficha, ex.: "Ct 1,2-8" '
        "(preenche a Digital se ela veio sem)",
    )
    p.add_argument(
        "--sem-citacao-confirmado",
        action="store_true",
        help="a ficha não traz citação utilizável (confirmado "
        "olhando a imagem); entrega sem ligação, para revisão",
    )
    p.set_defaults(func=entregar)
    p = sub.add_parser("apagar")
    p.add_argument("slug")
    p.add_argument("assinatura")
    p.set_defaults(func=apagar)
    args = parser.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()
