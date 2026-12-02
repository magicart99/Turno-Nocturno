"""Ícono del juego (ventana, ejecutable de Windows y página web).

Usa el arte original del Archivero sobre fondo nocturno con las iniciales del juego.
Uso: python tools/generadores/crear_icono.py
Salida: assets/sprites/ui/icono.png (256 px) e icono.ico (16–256 px).
"""
import os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

RAIZ = os.path.join(os.path.dirname(__file__), "..", "..", "assets")
fondo = Image.new("RGBA", (256, 256), (10, 14, 24, 255))
halo = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
ImageDraw.Draw(halo).ellipse([20, 40, 236, 256], fill=(120, 18, 22, 150))
fondo = Image.alpha_composite(fondo, halo.filter(ImageFilter.GaussianBlur(28)))
archivero = Image.open(os.path.join(RAIZ, "sprites", "archivero", "walk_down_01.png")).convert("RGBA")
bbox = archivero.getbbox()
archivero = archivero.crop(bbox)
escala = 300 / archivero.height
archivero = archivero.resize((int(archivero.width * escala), 300), Image.LANCZOS)
sombra = Image.new("RGBA", fondo.size, (0, 0, 0, 0))
sombra.paste(archivero, ((256 - archivero.width) // 2, 34), archivero)
brillo = sombra.filter(ImageFilter.GaussianBlur(6))
fondo = Image.alpha_composite(fondo, brillo)
fondo = Image.alpha_composite(fondo, sombra)
d = ImageDraw.Draw(fondo)
fuente = ImageFont.truetype(os.path.join(RAIZ, "fuentes", "SpecialElite-Regular.ttf"), 54)
d.rectangle([0, 196, 256, 256], fill=(6, 8, 12, 235))
d.text((128, 226), "TN", font=fuente, fill=(236, 228, 210, 255), anchor="mm")
d.line([(70, 252), (186, 252)], fill=(184, 69, 58, 255), width=3)
d.rectangle([0, 0, 255, 255], outline=(184, 69, 58, 255), width=4)
destino = os.path.join(RAIZ, "sprites", "ui")
fondo.save(os.path.join(destino, "icono.png"))
fondo.save(os.path.join(destino, "icono.ico"), sizes=[(16, 16), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
print("ok icono")
