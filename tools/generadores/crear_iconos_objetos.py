"""Íconos propios para objetos de misión que antes reutilizaban otra imagen.

Parte de los sprites originales del equipo (mismo estilo) y agrega variaciones dibujadas:
color, sellos, etiquetas y trazos. Uso: python tools/generadores/crear_iconos_objetos.py
Salida: assets/sprites/objetos/*.png (RGBA, 256 px).
"""
import os
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter, ImageOps

RAIZ = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "sprites")
SALIDA = os.path.join(RAIZ, "objetos")


def abrir(nombre):
    return Image.open(os.path.join(RAIZ, nombre)).convert("RGBA")


def lienzo(im):
    base = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    base.paste(im, ((256 - im.width) // 2, (256 - im.height) // 2), im)
    return base


def teñir(im, color, fuerza=0.65):
    gris = ImageOps.grayscale(im).convert("RGBA")
    color_img = Image.new("RGBA", im.size, color + (255,))
    mezcla = Image.blend(gris, color_img, fuerza)
    mezcla = ImageEnhance.Contrast(mezcla).enhance(1.25)
    mezcla.putalpha(im.getchannel("A"))
    return mezcla


def sello(d, centro, texto, color, ancho=96, alto=34, giro_txt=None):
    x, y = centro
    d.rectangle([x - ancho // 2, y - alto // 2, x + ancho // 2, y + alto // 2], outline=color, width=4)
    d.text((x - ancho // 2 + 8, y - 8), texto, fill=color)


def guardar(im, nombre):
    os.makedirs(SALIDA, exist_ok=True)
    im.save(os.path.join(SALIDA, nombre))
    print("ok", nombre)


def llave_servicio():
    llave = teñir(abrir("llave.png"), (150, 165, 175), 0.55)
    im = lienzo(llave)
    d = ImageDraw.Draw(im)
    # Etiqueta roja de conserjería colgando del ojo de la llave.
    d.line([(78, 70), (52, 40)], fill=(60, 40, 30, 255), width=3)
    d.polygon([(20, 18), (64, 10), (72, 46), (28, 54)], fill=(176, 48, 40, 255), outline=(70, 20, 16, 255))
    d.text((30, 26), "SERV.", fill=(245, 230, 210, 255))
    return im


def grabacion():
    im = lienzo(abrir("usb.png"))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([60, 172, 236, 238], radius=10, fill=(14, 22, 26, 235), outline=(110, 220, 170, 255), width=3)
    puntos = []
    for i in range(34):
        x = 70 + i * 4.7
        amp = [6, 14, 22, 9, 26, 12, 18, 4][i % 8]
        puntos.append((x, 205 + (amp if i % 2 else -amp)))
    d.line(puntos, fill=(120, 240, 180, 255), width=3)
    d.ellipse([196, 180, 210, 194], fill=(230, 60, 50, 255))
    d.text((150, 180), "REC", fill=(230, 230, 220, 255))
    return im


def reporte_cierre():
    exp = abrir("expediente.png")
    im = lienzo(exp)
    d = ImageDraw.Draw(im)
    d.rectangle([66, 150, 196, 196], outline=(40, 110, 60, 255), width=5)
    d.text((80, 164), "CIERRE DE TURNO", fill=(40, 110, 60, 255))
    d.line([(70, 210), (186, 214)], fill=(30, 30, 40, 255), width=2)
    return im


def archivo_001():
    exp = abrir("expediente.png")
    viejo = teñir(exp, (140, 105, 60), 0.45)
    viejo = viejo.filter(ImageFilter.GaussianBlur(0.4))
    im = lienzo(viejo)
    d = ImageDraw.Draw(im)
    for x, y, r in [(70, 190, 10), (150, 90, 7), (180, 200, 12), (95, 120, 5)]:
        d.ellipse([x - r, y - r, x + r, y + r], fill=(70, 50, 30, 110))
    d.rectangle([150, 40, 214, 76], fill=(232, 222, 196, 255), outline=(60, 50, 40, 255), width=2)
    d.text((158, 52), "No. 001", fill=(120, 30, 30, 255))
    return im


def acta_sellada():
    im = lienzo(abrir("expediente.png"))
    d = ImageDraw.Draw(im)
    d.ellipse([150, 150, 214, 214], fill=(150, 26, 30, 255), outline=(90, 10, 14, 255), width=4)
    d.ellipse([164, 164, 200, 200], outline=(210, 120, 110, 255), width=3)
    d.text((171, 175), "UT", fill=(240, 210, 200, 255))
    return im


def nota_banca():
    papeles = abrir("papeles.png")
    hoja = papeles.crop((40, 30, 220, 215)).rotate(-8, expand=True, resample=Image.BICUBIC)
    im = lienzo(hoja)
    d = ImageDraw.Draw(im)
    for i in range(6):
        y = 92 + i * 18
        d.line([(78, y), (178 - (i % 3) * 14, y + 3)], fill=(40, 50, 90, 230), width=2)
    d.text((80, 70), "NO SALIERON", fill=(150, 30, 30, 255))
    return im


if __name__ == "__main__":
    guardar(llave_servicio(), "llave_servicio.png")
    guardar(grabacion(), "grabacion_recuperada.png")
    guardar(reporte_cierre(), "reporte_cierre.png")
    guardar(archivo_001(), "archivo_001.png")
    guardar(acta_sellada(), "acta_sellada.png")
    guardar(nota_banca(), "nota_banca.png")
