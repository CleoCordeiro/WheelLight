#!/usr/bin/env python3
"""Gera o ícone e a tela de abertura do WheelLight (volante de corrida). Precisa do Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw

LARANJA, BRANCO, FUNDO = (255, 106, 0, 255), (255, 255, 255, 255), (18, 24, 38, 255)
AQUI = Path(__file__).resolve().parent


def volante(lado: int) -> Image.Image:
    """Aro branco, três raios e a marca laranja no topo, em fundo transparente."""
    s = lado * 4
    im = Image.new("RGBA", (s, s))
    d = ImageDraw.Draw(im)
    p = lambda *v: [x * s for x in v]
    d.ellipse(p(.04, .04, .96, .96), outline=BRANCO, width=round(.13 * s))
    d.rectangle(p(.12, .43, .88, .57), fill=BRANCO)
    d.rectangle(p(.43, .5, .57, .9), fill=BRANCO)
    d.ellipse(p(.34, .34, .66, .66), fill=LARANJA)
    d.arc(p(.04, .04, .96, .96), 250, 290, fill=LARANJA, width=round(.13 * s))
    return im.resize((lado, lado), Image.LANCZOS)


def icone(lado: int) -> Image.Image:
    im = Image.new("RGBA", (lado, lado), FUNDO)
    v = volante(round(lado * .8))
    im.alpha_composite(v, ((lado - v.width) // 2,) * 2)
    return im


icone(80).save(AQUI / "icon.png")
icone(130).save(AQUI / "icon_large.png")
abertura = Image.new("RGBA", (1920, 1080), FUNDO)
v = volante(300)
abertura.alpha_composite(v, ((1920 - 300) // 2, (1080 - 300) // 2))
abertura.save(AQUI / "splash.png")
