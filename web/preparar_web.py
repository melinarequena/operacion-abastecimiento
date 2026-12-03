"""Prepara la exportación de Godot para Sites y un ZIP Web portable."""

from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile
import gzip
import shutil


proyecto = Path(__file__).resolve().parents[1]
sitio = proyecto / "publicacion-web"
salida = sitio / "dist"
wasm = salida / "index.wasm"
contenido = wasm.read_bytes()
if contenido.startswith(b"\x1f\x8b"):
    contenido = gzip.decompress(contenido)
assert contenido.startswith(b"\x00asm"), "La exportación no contiene un módulo WebAssembly válido"

# El motor comprimido cumple el límite de archivos del alojamiento.
# El navegador lo descomprime antes de ejecutarlo.
wasm.write_bytes(gzip.compress(contenido, compresslevel=9, mtime=0))
(salida / "_headers").write_text(
    "/index.wasm\n  Content-Encoding: gzip\n  Content-Type: application/wasm\n",
    encoding="utf-8",
)
for archivo in ("PixelifySans.ttf", "PixelifySans-OFL.txt"):
    shutil.copyfile(proyecto / "assets" / archivo, salida / archivo)
shutil.copyfile(proyecto / "web" / "favicon.svg", salida / "favicon.svg")

# Este ZIP conserva el motor sin precompresión para subirlo también a itch.io.
paquete = proyecto / "dist" / "Operacion-Abastecimiento-Web.zip"
with ZipFile(paquete, "w", ZIP_DEFLATED) as zip_web:
    for archivo in sorted(salida.iterdir()):
        if archivo.is_file() and archivo.name != "_headers":
            if archivo.name == "index.wasm":
                zip_web.writestr(archivo.name, contenido)
            else:
                zip_web.write(archivo, arcname=archivo.name)
print(f"Sitio preparado: {salida}")
print(f"Motor Web comprimido: {wasm.stat().st_size:,} bytes")
print(f"ZIP portable: {paquete}")
