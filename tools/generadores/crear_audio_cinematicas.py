"""Genera los sonidos de respaldo de las cinemáticas y los créditos (síntesis original del equipo).

Uso: python tools/generadores/crear_audio_cinematicas.py
Salida: assets/audio/sintetizados/*.wav y assets/cinematicas/musica_menu.wav (mono, 22 050 Hz, 16 bits).
Cualquier archivo con el mismo nombre en assets/audio/personalizados/ lo sustituye en el juego.
"""
import os
import wave
import numpy as np

SR = 22050
SALIDA = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "audio", "sintetizados")
rng = np.random.default_rng(7)


def t(seg):
    return np.arange(int(SR * seg)) / SR


def env(n, ataque=0.01, caida=0.2):
    e = np.ones(n)
    a = max(1, int(SR * ataque))
    c = max(1, int(SR * caida))
    e[:a] = np.linspace(0, 1, a)
    e[-c:] *= np.linspace(1, 0, c)
    return e


def ruido(seg):
    return rng.uniform(-1, 1, int(SR * seg))


def pasa_bajos(x, alfa):
    y = np.zeros_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc += alfa * (v - acc)
        y[i] = acc
    return y


def guardar(nombre, x, ganancia=0.8):
    x = np.asarray(x, dtype=float)
    pico = np.max(np.abs(x)) or 1.0
    datos = (x / pico * ganancia * 32767).astype(np.int16)
    with wave.open(os.path.join(SALIDA, nombre + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(datos.tobytes())
    print("ok", nombre)


def motor(seg=8.0):
    tt = t(seg)
    rpm = 32 + 10 * np.clip(tt / seg, 0, 1) - 14 * np.clip((tt - seg * 0.78) / (seg * 0.22), 0, 1)
    fase = 2 * np.pi * np.cumsum(rpm) / SR
    base = np.sin(fase) + 0.6 * np.sin(2 * fase) + 0.35 * np.sign(np.sin(0.5 * fase))
    grave = pasa_bajos(base + 0.4 * ruido(seg), 0.08)
    volumen = np.clip(tt / 2.0, 0.15, 1.0) * (1 - 0.6 * np.clip((tt - seg * 0.8) / (seg * 0.2), 0, 1))
    return grave * volumen * env(len(tt), 0.3, 0.6)


def frenado():
    tt = t(1.8)
    chirrido = np.sin(2 * np.pi * (900 - 200 * tt) * tt) * 0.25 * np.exp(-tt * 2)
    apagado = pasa_bajos(ruido(1.8), 0.05) * np.exp(-tt * 1.5)
    return chirrido + apagado


def portazo():
    tt = t(0.7)
    golpe = pasa_bajos(ruido(0.7), 0.12) * np.exp(-tt * 18)
    cuerpo = np.sin(2 * np.pi * 70 * tt) * np.exp(-tt * 10)
    return golpe + 0.8 * cuerpo


def pluma():
    tt = t(2.2)
    zumbido = np.sin(2 * np.pi * (140 + 30 * tt) * tt) + 0.4 * np.sin(2 * np.pi * 280 * tt)
    clac = np.zeros_like(tt)
    clac[-int(SR * 0.15):] = pasa_bajos(ruido(0.15), 0.3) * np.exp(-np.linspace(0, 6, int(SR * 0.15)))
    return zumbido * 0.4 * env(len(tt), 0.1, 0.3) + clac * 1.4


def tic():
    tt = t(0.09)
    return pasa_bajos(ruido(0.09), 0.5) * np.exp(-tt * 90) + np.sin(2 * np.pi * 2400 * tt) * np.exp(-tt * 120) * 0.5


def campanada():
    tt = t(5.0)
    x = np.zeros_like(tt)
    for f, a, d in [(220, 1.0, 0.7), (440, 0.55, 1.0), (523, 0.35, 1.4), (660, 0.3, 1.8), (880, 0.2, 2.5), (1170, 0.12, 3.0)]:
        x += a * np.sin(2 * np.pi * f * tt) * np.exp(-tt * d)
    return x * env(len(tt), 0.005, 1.0)


def apagon():
    tt = t(2.4)
    golpe = pasa_bajos(ruido(2.4), 0.04) * np.exp(-tt * 2.2)
    caida = np.sin(2 * np.pi * (120 * np.exp(-tt * 1.4)) * tt) * np.exp(-tt * 1.2)
    return golpe + caida


def zumbido():
    tt = t(4.0)
    x = np.sin(2 * np.pi * 120 * tt) + 0.5 * np.sin(2 * np.pi * 240 * tt) + 0.2 * np.sin(2 * np.pi * 360 * tt)
    return x * (0.85 + 0.15 * np.sin(2 * np.pi * 0.7 * tt))


def estruendo():
    tt = t(3.0)
    grave = pasa_bajos(ruido(3.0), 0.02) * 3
    tono = np.sin(2 * np.pi * 55 * tt) * 0.8 + np.sin(2 * np.pi * 58 * tt) * 0.6
    return (grave + tono) * env(len(tt), 0.02, 2.2)


def titulo():
    tt = t(3.5)
    x = np.zeros_like(tt)
    for f in (65.4, 98.0, 130.8, 155.6):
        x += np.sin(2 * np.pi * f * tt) * np.exp(-tt * 0.9)
    return x + pasa_bajos(ruido(3.5), 0.03) * np.exp(-tt * 1.2) * 2


def tecla():
    tt = t(0.05)
    return pasa_bajos(ruido(0.05), 0.6) * np.exp(-tt * 140)


def coro():
    tt = t(9.0)
    x = np.zeros_like(tt)
    for f in (261.6, 329.6, 392.0, 523.3, 659.3):
        vib = 1 + 0.004 * np.sin(2 * np.pi * 5.1 * tt + f)
        x += np.sin(2 * np.pi * f * vib * tt) * (0.5 + 0.5 * np.sin(2 * np.pi * 0.11 * tt + f))
    return x * env(len(tt), 2.5, 3.0)


def amanecer():
    tt = t(8.0)
    x = pasa_bajos(ruido(8.0), 0.02) * 0.4
    for inicio in (0.8, 2.1, 3.3, 4.9, 6.0):
        n = int(SR * 0.35)
        i = int(SR * inicio)
        tt2 = np.arange(n) / SR
        trino = np.sin(2 * np.pi * (2600 + 900 * np.sin(2 * np.pi * 14 * tt2)) * tt2) * np.exp(-tt2 * 9)
        x[i:i + n] += trino * 0.5
    return x * env(len(tt), 1.5, 1.5)


def tema(seg=40.0, base=55.0, oscuro=True):
    """Música ambiental original: dron grave, pulso de reloj y notas aisladas."""
    tt = t(seg)
    dron = np.sin(2 * np.pi * base * tt) + 0.5 * np.sin(2 * np.pi * base * 1.5 * tt) + 0.3 * np.sin(2 * np.pi * base * 2.01 * tt)
    dron *= 0.6 + 0.4 * np.sin(2 * np.pi * 0.05 * tt)
    x = dron * 0.5 + pasa_bajos(ruido(seg), 0.01) * 1.2
    escala = [1, 1.189, 1.335, 1.498, 1.782] if oscuro else [1, 1.26, 1.5, 1.68, 2.0]
    for k in range(int(seg / 2.5)):
        inicio = int(SR * (k * 2.5 + 0.3))
        n = int(SR * 2.2)
        if inicio + n > len(x):
            break
        tt2 = np.arange(n) / SR
        f = base * 4 * escala[(k * 3) % len(escala)]
        x[inicio:inicio + n] += np.sin(2 * np.pi * f * tt2) * np.exp(-tt2 * 1.8) * 0.35
    return x * env(len(tt), 3.0, 4.0)


def menu_bucle(seg=24.0, base=55.0):
    """Música del menú en bucle sin cortes: todas las frecuencias completan ciclos enteros en `seg`."""
    tt = t(seg)
    def f_ent(f):
        return round(f * seg) / seg
    b = f_ent(base)
    dron = np.sin(2 * np.pi * b * tt) + 0.5 * np.sin(2 * np.pi * f_ent(b * 1.5) * tt) + 0.25 * np.sin(2 * np.pi * f_ent(b * 2.003) * tt)
    dron *= 0.65 + 0.35 * np.sin(2 * np.pi * (1.0 / seg) * tt)
    viento = pasa_bajos(ruido(seg), 0.012)
    # Fundido cruzado del ruido consigo mismo para que el final empate con el inicio.
    m = int(SR * 2.0)
    viento[:m] = viento[:m] * np.linspace(0, 1, m) + viento[-m:] * np.linspace(1, 0, m)
    viento = viento[:len(tt)]
    x = dron * 0.5 + viento * 1.1
    # Pulso de reloj lejano cada segundo.
    for k in range(int(seg)):
        i = int(SR * k)
        n = int(SR * 0.06)
        x[i:i + n] += pasa_bajos(ruido(0.06), 0.5) * np.exp(-np.linspace(0, 9, n)) * 0.25
    escala = [1, 1.189, 1.335, 1.498, 1.782]
    secuencia = [0, 3, 1, 4, 2, 0, 3, 1]
    for k, grado in enumerate(secuencia):
        inicio = int(SR * (k * 3.0 + 0.4))
        n = int(SR * 2.4)
        tt2 = np.arange(n) / SR
        f = b * 4 * escala[grado]
        nota = (np.sin(2 * np.pi * f * tt2) + 0.3 * np.sin(2 * np.pi * f * 2 * tt2)) * np.exp(-tt2 * 1.6) * 0.32
        fin = min(len(x), inicio + n)
        x[inicio:fin] += nota[:fin - inicio]
    return x


def guardar_en(ruta, x, ganancia=0.8, sr=SR):
    x = np.asarray(x, dtype=float)
    pico = np.max(np.abs(x)) or 1.0
    datos = (x / pico * ganancia * 32767).astype(np.int16)
    with wave.open(ruta, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(sr)
        w.writeframes(datos.tobytes())
    print("ok", os.path.basename(ruta))


if __name__ == "__main__":
    os.makedirs(SALIDA, exist_ok=True)
    guardar("cine_auto_motor", motor(), 0.7)
    guardar("cine_auto_frenado", frenado(), 0.6)
    guardar("cine_puerta_auto", portazo(), 0.8)
    guardar("cine_pluma", pluma(), 0.55)
    guardar("cine_reloj_tic", tic(), 0.5)
    guardar("cine_campanada", campanada(), 0.7)
    guardar("cine_apagon", apagon(), 0.85)
    guardar("cine_zumbido_lampara", zumbido(), 0.25)
    guardar("cine_estruendo", estruendo(), 0.9)
    guardar("ui_titulo", titulo(), 0.7)
    guardar("ui_tecla", tecla(), 0.35)
    guardar("final_ecos_coro", coro(), 0.5)
    guardar("final_amanecer", amanecer(), 0.5)
    guardar("musica_intro", tema(40.0, 55.0, True), 0.55)
    guardar("musica_final", tema(40.0, 65.4, False), 0.5)
    cinematicas = os.path.join(SALIDA, "..", "..", "cinematicas")
    guardar_en(os.path.join(cinematicas, "musica_menu.wav"), menu_bucle(), 0.55)
