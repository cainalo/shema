"""Elementos a mais da ficha (BIS, etapa, rodapé, diagramas).

Cainã, 2026-12-22 20:41: "Tem como adicionar o BIS, entre
outros elementos que as fichas contenham a mais?" A Digital é
réplica fiel da escaneada, então tudo que a ficha impressa
traz além de título/referência/página/versos/acordes/rótulos
precisa ser capturado:

- `etapa`: cabeçalho de etapa acima do título
  (ex.: "PRÉ-CATECUMENATO" abrindo a etapa);
- `bis`: BIS lateral com traço — lista de
  {rotulo, coluna, blocoInicio, linhaInicio, blocoFim,
  linhaFim} com a abrangência exata dos versos repetidos.
  BIS nunca entra como verso;
- `notasRodape`: notas do pé da folha
  (ex.: "* Pode-se substituir por Sol# dim 7");
- `diagramas`: diagramas de acorde do pé da folha —
  {nome, cordas} com 6 valores da corda aguda para a grave:
  casa do dedo, 0 solta, -1 silenciada marcada com X,
  null não tocar sem marca;
- `posicaoDiagramas`: "direita" (padrão) ou "centro".

Usado por tool/ponte_fichas.py (entregar) e
tool/embalar_ficha.py para validar antes de entregar/embalar.
"""
import re

_RE_BIS_VERSO = re.compile(r"^BIS(\s+[SA]\.)?$")


def validar_elementos_digital(dados: dict) -> None:
    """Levanta ValueError se algum elemento estiver inválido."""
    etapa = dados.get("etapa")
    if etapa is not None and not isinstance(etapa, str):
        raise ValueError(f"etapa inválida: {etapa!r}")

    colunas = dados.get("colunas") or []
    for coluna in colunas:
        for bloco in coluna or []:
            for linha in (bloco or {}).get("linhas") or []:
                texto = (linha or {}).get("texto", "").strip()
                if _RE_BIS_VERSO.match(texto):
                    raise ValueError(
                        "BIS entrou como verso; capture no campo "
                        f"`bis` com a abrangência: {texto!r}"
                    )

    bis = dados.get("bis") or []
    if not isinstance(bis, list):
        raise ValueError("bis não é lista")
    for item in bis:
        if not isinstance(item, dict) or not str(
            item.get("rotulo", "")
        ).strip():
            raise ValueError(f"BIS sem rótulo: {item!r}")
        try:
            coluna = int(item["coluna"])
            bloco_ini = int(item["blocoInicio"])
            linha_ini = int(item["linhaInicio"])
            bloco_fim = int(item["blocoFim"])
            linha_fim = int(item["linhaFim"])
        except (KeyError, TypeError, ValueError):
            raise ValueError(f"BIS sem abrangência completa: {item!r}")
        if not (0 <= coluna < len(colunas)):
            raise ValueError(f"BIS em coluna inexistente: {item!r}")
        blocos = colunas[coluna] or []
        for bloco, linha in ((bloco_ini, linha_ini), (bloco_fim, linha_fim)):
            if not (0 <= bloco < len(blocos)):
                raise ValueError(f"BIS em bloco inexistente: {item!r}")
            linhas = (blocos[bloco] or {}).get("linhas") or []
            if not (0 <= linha < len(linhas)):
                raise ValueError(f"BIS em verso inexistente: {item!r}")
        if (bloco_fim, linha_fim) < (bloco_ini, linha_ini):
            raise ValueError(f"BIS com fim antes do início: {item!r}")

    notas = dados.get("notasRodape") or []
    if not isinstance(notas, list) or not all(
        isinstance(n, str) and n.strip() for n in notas
    ):
        raise ValueError(f"notasRodape inválidas: {notas!r}")

    diagramas = dados.get("diagramas") or []
    if not isinstance(diagramas, list):
        raise ValueError("diagramas não é lista")
    for diagrama in diagramas:
        if not isinstance(diagrama, dict) or not str(
            diagrama.get("nome", "")
        ).strip():
            raise ValueError(f"Diagrama sem nome: {diagrama!r}")
        cordas = diagrama.get("cordas")
        if not isinstance(cordas, list) or len(cordas) != 6:
            raise ValueError(
                f"Diagrama {diagrama.get('nome')!r} precisa de "
                f"6 cordas: {cordas!r}"
            )
        for valor in cordas:
            if valor is not None and (
                not isinstance(valor, int) or not -1 <= valor <= 12
            ):
                raise ValueError(
                    f"Corda inválida no diagrama "
                    f"{diagrama.get('nome')!r}: {valor!r} "
                    "(casa, 0 solta, -1 X, null sem marca)"
                )

    posicao = dados.get("posicaoDiagramas", "direita")
    if posicao not in ("direita", "centro"):
        raise ValueError(f"posicaoDiagramas inválida: {posicao!r}")
