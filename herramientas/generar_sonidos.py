"""Genera la música y los efectos originales del juego. Requiere NumPy."""

from pathlib import Path
import wave

import numpy as np


FRECUENCIA = 22050
DESTINO = Path(__file__).resolve().parents[1] / "assets" / "sonidos"


def guardar(nombre, muestras):
    """WAV mono de 16 bits, sin saturación."""
    muestras = np.clip(muestras, -0.95, 0.95)
    datos = (muestras * 32767).astype("<i2").tobytes()
    with wave.open(str(DESTINO / nombre), "wb") as archivo:
        archivo.setnchannels(1)
        archivo.setsampwidth(2)
        archivo.setframerate(FRECUENCIA)
        archivo.writeframes(datos)


def tiempo(segundos):
    return np.arange(round(segundos * FRECUENCIA)) / FRECUENCIA


def nota(midi, duracion, volumen=1.0, triangular=False):
    t = tiempo(duracion)
    frecuencia = 440 * 2 ** ((midi - 69) / 12)
    fase = t * frecuencia
    onda = 2 / np.pi * np.arcsin(np.sin(2 * np.pi * fase)) if triangular else np.sin(2 * np.pi * fase)
    ataque = np.minimum(t / 0.025, 1)
    salida = np.minimum((duracion - t) / 0.12, 1)
    return onda * ataque * salida * np.exp(-t * 1.3) * volumen


def generar_melodia_final(nombre, eventos, acorde):
    """Melodía de tres segundos que termina en silencio, sin repetición."""
    muestras = np.zeros(FRECUENCIA * 3)
    for inicio, tono, duracion in eventos:
        sonido = nota(tono, duracion, 0.30, True)
        desde = round(inicio * FRECUENCIA)
        muestras[desde:desde + sonido.size] += sonido
    for tono in acorde:
        sonido = nota(tono, 1.50, 0.10, True)
        desde = round(1.38 * FRECUENCIA)
        muestras[desde:desde + sonido.size] += sonido
    guardar(nombre, muestras)


def generar():
    DESTINO.mkdir(parents=True, exist_ok=True)
    t = tiempo(0.045)
    guardar("clic.wav", np.sin(2 * np.pi * (1150 * t - 4200 * t * t)) * np.sin(np.pi * t / 0.045) * 0.42)

    # Tres pulsos descendentes: una advertencia de peligro, no una confirmación.
    t = tiempo(0.60)
    pulso = np.mod(t, 0.20)
    tono = np.where(pulso < 0.075, 960, 720)
    fase = np.cumsum(tono) / FRECUENCIA
    envolvente = np.minimum(pulso / 0.005, 1) * np.clip((0.15 - pulso) / 0.025, 0, 1)
    alarma = np.sin(2 * np.pi * fase) + 0.18 * np.sin(6 * np.pi * fase)
    guardar("alerta.wav", alarma * envolvente * 0.40)

    t = tiempo(0.48)
    ruido = np.random.default_rng(35).normal(0, 1, t.size)
    ruido_grave = np.convolve(ruido, np.ones(12) / 12, mode="same")
    golpe = np.sin(2 * np.pi * (95 * t - 55 * t * t))
    explosion = (ruido_grave * 0.95 + golpe * 0.35) * np.exp(-t * 9) * np.minimum(t / 0.004, 1)
    guardar("explosion.wav", explosion)

    # Acción retro a 132 BPM: ocho compases con bajo, arpegios y percusión.
    pulso = 60 / 132
    musica = np.zeros(round(FRECUENCIA * pulso * 32))

    def agregar(inicio, muestras):
        desde = round(inicio * FRECUENCIA)
        hasta = min(desde + muestras.size, musica.size)
        musica[desde:hasta] += muestras[:hasta - desde]

    t = tiempo(0.22)
    bombo = np.sin(2 * np.pi * (48 * t + 90 * (1 - np.exp(-t * 35)) / 35)) * np.exp(-t * 22) * 0.38
    azar = np.random.default_rng(132)
    t = tiempo(0.14)
    ruido = azar.normal(0, 1, t.size)
    agudos = ruido - np.convolve(ruido, np.ones(9) / 9, mode="same")
    redoblante = (agudos * 0.11 + np.sin(2 * np.pi * 185 * t) * 0.12) * np.exp(-t * 28)
    t = tiempo(0.045)
    platillo = azar.normal(0, 0.05, t.size) * np.exp(-t * 95)

    acordes = [(50, 57, 65), (46, 53, 62), (53, 60, 69), (48, 55, 64)]
    melodia = [(74, 77, 81, 77), (74, 77, 70, 74), (77, 81, 84, 81), (76, 79, 72, 73)]
    patron = [0, 1, 2, 1, 0, 1, 2, 1]
    for compas in range(8):
        acorde = acordes[compas % 4]
        inicio = compas * 4 * pulso
        for golpe in range(4):
            agregar(inicio + golpe * pulso, bombo if golpe % 2 == 0 else redoblante)
        for paso in range(8):
            instante = inicio + paso * pulso / 2
            agregar(instante, nota(acorde[0] - 12 + (12 if paso % 4 == 3 else 0), pulso * 0.40, 0.20, True))
            agregar(instante, nota(acorde[patron[paso]] + 12, pulso * 0.32, 0.12, True))
            agregar(instante, platillo * (1.0 if paso % 2 == 0 else 0.65))
        if compas >= 4:
            for paso, tono in enumerate(melodia[compas % 4]):
                agregar(inicio + (paso + 0.5) * pulso, nota(tono, pulso * 0.62, 0.18, True))
    # Ataques y salidas cortas evitan chasquidos al repetirse el bucle.
    borde = round(FRECUENCIA * 0.004)
    musica[:borde] *= np.linspace(0, 1, borde)
    musica[-borde:] *= np.linspace(1, 0, borde)
    guardar("recorrido.wav", musica)

    # Fanfarria ascendente en mayor al ganar; melodía descendente en menor al perder.
    generar_melodia_final("victoria.wav", [
        (0.0, 72, 0.17), (0.20, 76, 0.17), (0.40, 79, 0.17),
        (0.60, 84, 0.32), (1.04, 79, 0.22), (1.38, 84, 1.50),
    ], [48, 60, 64, 67])
    generar_melodia_final("derrota.wav", [
        (0.0, 67, 0.30), (0.38, 65, 0.30), (0.76, 63, 0.50),
        (1.38, 60, 1.50),
    ], [36, 48, 51, 55])
    for archivo in DESTINO.glob("*.wav"):
        print(f"{archivo.name}: {archivo.stat().st_size} bytes")


if __name__ == "__main__":
    generar()
