#!/usr/bin/env python3
"""
Amigo de Aço — Gerador de Sprites Pixel Art
============================================
Gera os sprites de ATOM e ZEUS como arquivos PNG de 32×56 pixels.
O Godot os exibe 4× maiores = 128×224 pixels na tela.

Uso:
    pip install Pillow
    python3 tools/generate_sprites.py

Depois abra/reabra o Godot para importar os novos PNGs automaticamente.
"""

import os
from PIL import Image, ImageDraw

OUTPUT_DIR = os.path.join(os.path.dirname(__file__), "..", "src", "assets", "sprites")


def r(draw: ImageDraw.ImageDraw, x: int, y: int, w: int, h: int, color: tuple) -> None:
    """Atalho: desenha um retângulo sólido (sem anti-aliasing)."""
    if w > 0 and h > 0:
        draw.rectangle([x, y, x + w - 1, y + h - 1], fill=color)


# ══════════════════════════════════════════════════════════════════════════════
#  ATOM  —  Prata / Cromo
#  Inspirado no visual do Atom do filme Real Steel.
#  Postura de guarda com o braço DIREITO levantado (lado do inimigo).
# ══════════════════════════════════════════════════════════════════════════════
def create_atom() -> Image.Image:
    W, H = 32, 56
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    # ── Paleta ────────────────────────────────────────────────────────────────
    hi = (222, 236, 246)   # prata brilho máximo (reflexo)
    s1 = (182, 200, 214)   # prata claro
    s2 = (138, 158, 174)   # prata base
    s3 = (90,  108, 122)   # prata sombra
    s4 = (52,  64,  76)    # prata escuro (atrás)
    dk = (18,  24,  32)    # preto (juntas, gaps)
    cy = (0,   210, 255)   # ciano visor
    cg = (165, 246, 255)   # ciano glow
    cd = (0,   118, 162)   # ciano borda

    # ── ANTENA ────────────────────────────────────────────────────────────────
    r(d, 14,  0,  2,  1,  cg)   # ponta luminosa
    r(d, 14,  1,  2,  1,  cy)
    r(d, 14,  2,  2,  2,  s4)   # haste

    # ── CABEÇA ────────────────────────────────────────────────────────────────
    # Base da cabeça
    r(d,  7,  4, 16, 12,  s2)
    # Sombra lateral esquerda (atrás)
    r(d,  7,  4,  3, 12,  s3)
    r(d,  7,  4,  1, 12,  s4)
    # Brilho lateral direita (guarda)
    r(d, 21,  4,  2, 12,  s1)
    r(d, 22,  4,  1, 12,  hi)
    # Topo da cabeça (brilho superior — reflexo crômico)
    r(d,  9,  4, 12,  2,  s1)
    r(d, 11,  4,  8,  1,  hi)
    # Linha do queixo
    r(d,  7, 15, 16,  1,  dk)

    # Visor ciano — a marca registrada do Atom
    r(d,  9,  9, 12,  4,  cd)   # fundo do visor (borda escura)
    r(d, 10,  9, 10,  4,  cy)   # visor ciano
    r(d, 11, 10,  8,  2,  cg)   # brilho central do visor
    r(d, 10,  9,  1,  4,  cd)   # borda esquerda
    r(d, 19,  9,  1,  4,  cd)   # borda direita

    # Detalhe: costura central da cabeça
    r(d, 15,  4,  1,  4,  s3)

    # ── PESCOÇO ───────────────────────────────────────────────────────────────
    r(d, 12, 16,  7,  4,  s3)
    r(d, 13, 16,  5,  4,  s2)
    r(d, 14, 16,  3,  4,  s1)   # frente do pescoço (brilho)

    # ── TORSO ─────────────────────────────────────────────────────────────────
    # Corpo principal
    r(d,  7, 20, 16, 14,  s2)
    # Sombra esquerda (lado de trás)
    r(d,  7, 20,  4, 14,  s3)
    r(d,  7, 20,  1, 14,  s4)
    # Brilho direita (lado da guarda)
    r(d, 19, 20,  4, 14,  s1)
    r(d, 22, 20,  1, 14,  hi)

    # Placa do peito
    r(d,  9, 22, 12,  8,  s1)   # placa: brilho externo
    r(d, 10, 23, 10,  6,  s2)   # placa: base
    r(d, 11, 24,  8,  4,  s3)   # placa: interior (gravado)

    # Reator de energia (núcleo ciano — coração do Atom)
    r(d, 12, 25,  6,  3,  cy)
    r(d, 13, 26,  4,  1,  cg)   # brilho do reator
    r(d, 14, 25,  2,  3,  cg)   # ponto central máximo

    # ── OMBROS ────────────────────────────────────────────────────────────────
    r(d,  3, 19,  5,  6,  s3)   # ombro esquerdo (atrás, escuro)
    r(d,  3, 19,  1,  6,  s4)
    r(d, 22, 19,  5,  6,  s1)   # ombro direito (guarda, brilhante)
    r(d, 25, 19,  2,  3,  hi)   # destaque máximo no ombro da guarda

    # ── BRAÇO ESQUERDO — atrás, mais baixo ───────────────────────────────────
    r(d,  2, 22,  4, 11,  s3)   # braço superior
    r(d,  2, 22,  1, 11,  s4)   # borda mais escura
    r(d,  1, 33,  5,  3,  s2)   # cotovelo
    r(d,  2, 36,  4,  9,  s3)   # antebraço
    r(d,  1, 45,  5,  4,  s4)   # PUNHO (atrás, escuro, menos detalhado)
    r(d,  1, 48,  5,  1,  dk)   # linha inferior do punho

    # ── BRAÇO DIREITO — guarda levantada em direção ao inimigo ───────────────
    r(d, 24, 19,  4, 11,  s2)   # braço superior
    r(d, 26, 19,  2, 11,  s1)   # brilho (voltado para frente)
    r(d, 24, 30,  5,  3,  hi)   # cotovelo (brilho — em movimento)
    r(d, 24, 18,  4, 12,  s2)   # antebraço (levantado)
    r(d, 26, 18,  2, 12,  s1)   # brilho no antebraço
    # PUNHO DA GUARDA — destaque máximo (o ponto mais proeminente)
    r(d, 23,  9,  6,  9,  s2)
    r(d, 25,  9,  4,  9,  s1)
    r(d, 26,  9,  2,  9,  hi)   # brilho frontal do punho
    r(d, 23, 17,  6,  1,  dk)   # linha inferior do punho

    # ── QUADRIL ───────────────────────────────────────────────────────────────
    r(d,  8, 34, 14,  4,  s3)
    r(d,  9, 34, 12,  2,  s2)   # topo
    r(d,  8, 37, 14,  1,  dk)   # costura inferior

    # ── COXAS ─────────────────────────────────────────────────────────────────
    r(d,  8, 38,  6,  9,  s2)   # coxa esquerda
    r(d, 15, 38,  6,  9,  s3)   # coxa direita (sombra)
    r(d, 13, 38,  1,  9,  dk)   # separação central

    # ── CANELAS ───────────────────────────────────────────────────────────────
    r(d,  8, 47,  6,  6,  s2)
    r(d, 15, 47,  6,  6,  s3)
    r(d,  8, 47,  1,  6,  s3)   # aresta esquerda
    r(d, 20, 47,  1,  6,  s1)   # aresta direita (brilho)

    # ── PÉS ───────────────────────────────────────────────────────────────────
    r(d,  7, 53,  7,  2,  s3)   # pé esquerdo
    r(d, 15, 53,  8,  2,  s2)   # pé direito (guarda)
    r(d, 17, 53,  4,  2,  s1)   # destaque pé direito
    r(d,  7, 54,  7,  1,  dk)   # sola esquerda
    r(d, 15, 54,  8,  1,  s4)   # sola direita

    return img


# ══════════════════════════════════════════════════════════════════════════════
#  ZEUS  —  Preto / Dourado
#  O campeão imponente. Mais largo, mais intimidador.
#  Olhos vermelhos, coroa de picos dourados, frisos em todo o corpo.
# ══════════════════════════════════════════════════════════════════════════════
def create_zeus() -> Image.Image:
    W, H = 32, 56
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    # ── Paleta ────────────────────────────────────────────────────────────────
    go = (255, 202, 10)    # dourado brilhante
    gm = (198, 152,  0)    # dourado médio
    gd = (118,  88,  0)    # dourado escuro
    bk = (22,   22,  30)   # corpo preto (com tom azulado frio)
    db = (12,   12,  18)   # preto profundo
    kk = (5,     5,   8)   # sombra máxima
    re = (255,  22,  8)    # vermelho dos olhos
    rl = (255, 155, 145)   # brilho vermelho

    # ── COROA DE PICOS ────────────────────────────────────────────────────────
    # Zeus é o campeão — a coroa define seu status
    r(d, 14,  0,  2,  5,  go)   # pico central (o mais alto)
    r(d, 11,  1,  2,  4,  gm)   # pico esquerdo
    r(d, 17,  1,  2,  4,  gm)   # pico direito
    r(d,  8,  2,  2,  3,  gd)   # pico externo esquerdo
    r(d, 20,  2,  2,  3,  gd)   # pico externo direito

    # ── CABEÇA ────────────────────────────────────────────────────────────────
    r(d,  5,  5, 20, 11,  bk)   # base da cabeça
    # Profundidade nas laterais
    r(d,  5,  5,  3, 11,  db)
    r(d,  5,  5,  1, 11,  kk)
    r(d, 22,  5,  3, 11,  bk)
    # Frisos dourados — marca registrada do Zeus
    r(d,  5,  5,  1, 11,  go)   # friso esquerdo
    r(d, 24,  5,  1, 11,  gm)   # friso direito
    r(d,  5, 15, 20,  1,  go)   # linha dourada do queixo

    # OLHOS VERMELHOS — olhar intimidador (sem visor, só aqueles olhos)
    r(d,  7,  9,  6,  3,  re)   # olho esquerdo
    r(d,  8, 10,  4,  1,  rl)   # glow esquerdo
    r(d,  9, 10,  2,  1,  (255, 220, 218))  # ponto de luz
    r(d, 17,  9,  6,  3,  re)   # olho direito
    r(d, 18, 10,  4,  1,  rl)   # glow direito
    r(d, 19, 10,  2,  1,  (255, 220, 218))  # ponto de luz

    # ── PESCOÇO ───────────────────────────────────────────────────────────────
    r(d, 11, 16,  8,  4,  bk)
    r(d, 11, 16,  1,  4,  go)   # friso esquerdo
    r(d, 18, 16,  1,  4,  gm)   # friso direito
    r(d, 12, 17,  6,  2,  go)   # anel dourado do pescoço

    # ── OMBROS LARGOS ─────────────────────────────────────────────────────────
    r(d,  0, 20,  7,  7,  db)   # ombro esquerdo
    r(d,  0, 20,  1,  7,  go)   # friso dourado
    r(d, 23, 20,  7,  7,  bk)   # ombro direito (guarda)
    r(d, 29, 20,  1,  7,  gm)   # friso dourado

    # ── TORSO ─────────────────────────────────────────────────────────────────
    r(d,  7, 20, 16, 16,  bk)   # corpo principal
    r(d,  7, 20,  4, 16,  db)   # sombra esquerda
    r(d,  7, 20,  1, 16,  kk)   # profundidade máxima
    r(d, 19, 20,  4, 16,  bk)   # sombra direita
    # Frisos dourados verticais
    r(d,  7, 20,  1, 16,  go)   # friso esquerdo
    r(d, 22, 20,  1, 16,  gm)   # friso direito

    # Placa de peito dourada — o emblema do campeão
    r(d,  9, 22, 12,  9,  gd)   # placa: dourado escuro (base)
    r(d, 10, 23, 10,  7,  gm)   # placa: dourado médio
    r(d, 12, 25,  6,  4,  go)   # placa: dourado brilhante
    r(d, 14, 27,  2,  1,  (255, 244, 130))  # ponto de brilho máximo

    # ── BRAÇO ESQUERDO — atrás ────────────────────────────────────────────────
    r(d,  1, 22,  5, 12,  db)   # braço superior
    r(d,  1, 22,  1, 12,  kk)   # borda escura
    r(d,  0, 34,  6,  4,  gd)   # cotovelo dourado
    r(d,  1, 38,  5,  9,  db)   # antebraço
    r(d,  0, 47,  6,  4,  db)   # punho
    r(d,  0, 47,  6,  2,  gd)   # friso dourado do punho
    r(d,  0, 50,  6,  1,  kk)   # base do punho

    # ── BRAÇO DIREITO — GUARDA, Zeus ataca com força total ───────────────────
    r(d, 24, 20,  6, 12,  bk)   # braço superior
    r(d, 28, 20,  2, 12,  db)   # sombra interior
    # COTOVELO DOURADO — detalhe dominante, visual marcante
    r(d, 24, 32,  7,  4,  go)
    r(d, 25, 32,  5,  2,  (255, 230, 80))  # reflexo no cotovelo
    r(d, 24, 36,  6,  9,  bk)   # antebraço
    r(d, 28, 36,  2,  9,  db)
    # PUNHO — o golpe do campeão
    r(d, 23, 44,  8,  6,  bk)
    r(d, 27, 44,  4,  6,  db)
    r(d, 23, 44,  8,  2,  go)   # friso dourado superior do punho
    r(d, 23, 49,  8,  1,  kk)   # base do punho

    # ── QUADRIL ───────────────────────────────────────────────────────────────
    r(d,  8, 36, 14,  4,  bk)
    r(d,  8, 36, 14,  2,  go)   # faixa dourada do quadril (separação visual)
    r(d,  8, 39, 14,  1,  kk)   # costura inferior

    # ── COXAS ─────────────────────────────────────────────────────────────────
    r(d,  8, 40,  6,  8,  db)   # coxa esquerda
    r(d,  8, 40,  1,  8,  gd)   # friso esquerdo
    r(d, 16, 40,  6,  8,  bk)   # coxa direita
    r(d, 21, 40,  1,  8,  gd)   # friso direito
    r(d, 13, 40,  2,  8,  kk)   # separação central

    # ── CANELAS ───────────────────────────────────────────────────────────────
    r(d,  8, 48,  6,  5,  db)
    r(d,  8, 48,  1,  5,  gd)   # friso esquerdo
    r(d, 16, 48,  6,  5,  bk)
    r(d, 21, 48,  1,  5,  gd)   # friso direito

    # ── PÉS ───────────────────────────────────────────────────────────────────
    r(d,  7, 53,  7,  2,  db)   # pé esquerdo
    r(d, 15, 53,  8,  2,  bk)   # pé direito (guarda)
    r(d,  7, 54,  7,  1,  go)   # sola dourada esquerda
    r(d, 15, 54,  8,  1,  gm)   # sola dourada direita

    return img


# ══════════════════════════════════════════════════════════════════════════════
#  MAIN
# ══════════════════════════════════════════════════════════════════════════════
def main() -> None:
    os.makedirs(OUTPUT_DIR, exist_ok=True)

    sprites = [
        ("atom.png", create_atom, "Atom  (prata/cromo)"),
        ("zeus.png", create_zeus, "Zeus  (preto/dourado)"),
    ]

    for filename, fn, label in sprites:
        img = fn()
        path = os.path.join(OUTPUT_DIR, filename)
        img.save(path)
        print(f"✓ {label:30s} → {path}  ({img.width}×{img.height}px)")

    print()
    print("Pronto! Agora:")
    print("  1. Abra o Godot (ou traga a janela para frente)")
    print("  2. Ele importa os PNGs automaticamente")
    print("  3. Pressione F5 para rodar")


if __name__ == "__main__":
    main()
