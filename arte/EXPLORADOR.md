# Explorador de Ascension of Worlds
La primera integración del concepto aprobado por Kuro usa una malla 3D
texturizada por todo el contorno, con once huesos que reciben los movimientos
del controlador original. No es una imagen pegada a la cámara. Las mangas y
piernas siguen los codos y rodillas con pesos de deformación.

- `explorador.glb` contiene la geometría, el rig y la textura empaquetada.
- `crear_explorador.py` es la fuente editable; puede regenerar el atlas desde
  la lámina de frente y espalda de ZASKAR. Blender no se necesita para jugar.
- Godot usa el mismo controlador de movimiento, cámara, guardado y escenario
  que la rama de origen. Solo se le añadió el enlace entre los pivotes y el rig.

Regeneración opcional, desde el directorio raíz del juego:

```sh
python3 arte/crear_explorador.py --atlas /ruta/AOW-Aventurero-Concepto-Anime.png
blender -b --python-exit-code 1 -P arte/crear_explorador.py
```

Las solapas, el ribete de los faldones, la correa y su bolso, los dedos,
las suelas y los cierres de las botas son geometría. El faldón y los
ribetes comparten los pesos de las piernas para conservar su forma al correr.

El modelado del rostro, la piel y los mechones utiliza superficies separadas
con una textura común. El sombreado cel se ajusta por superficie y el
contorno se añade únicamente al cabello, sin tocar el rig ni el mundo.

El primer comando necesita Pillow, NumPy y SciPy. El PNG de trabajo se
incorpora al GLB y no se necesita en el juego.
