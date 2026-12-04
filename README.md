# Ascension of Worlds

Prototipo jugable del primer piso. Desarrollado por **ZASKAR** para exploración individual, con interfaz en español y guardado local.

## Instalar

La prueba actual es **P.0.0.8**. Las versiones de prueba usan un prefijo de letras seguido de tres números, separados por puntos. Debian agrega un identificador de compilación para ordenar las actualizaciones y Android usa también un código entero interno.

Descarga el artefacto correspondiente desde [GitHub Actions](https://github.com/arcanokuro-art/AOW/actions) y extrae el instalador del ZIP.

- **Debian / Ubuntu, x86-64.** Instala con `sudo apt install ./AOW-P.0.0.8-Linux.deb` y abre **Ascension of Worlds** desde el menú. Para desinstalar, usa `sudo apt remove ascension-of-worlds`.
- **Windows de 64 bits.** Extrae el ZIP y abre `AOW-P.0.0.8-Windows.exe`. El ejecutable es portátil.
- **Android, ARM de 32 o 64 bits.** Abre `AOW-P.0.0.8-Android.apk` en el teléfono o tablet y autoriza la instalación desde la aplicación que abre el archivo. La firma de prueba se genera en cada ejecución de CI. Android puede exigir desinstalar una compilación anterior firmada con otra clave. Desinstalar borra la partida local.


## Ciudad de los Inicios

Las partidas nuevas comienzan en la plaza central de una ciudad circular de 3 km de diámetro. Las cuatro avenidas principales comunican la plaza con las puertas Norte, Sur, Este y Oeste. La muralla rodea barrios con viviendas, jardines y faroles. La plaza tiene fuentes, bancos y puestos de mercado. Las fachadas y el mobiliario son parte del paisaje de esta prueba.

Fuera de la ciudad hay llanuras, bosques mixtos, un río y un lago. El mar se extiende visualmente hasta el horizonte en el borde del primer piso. El área recorrible conserva el límite de 100 km de diámetro.

Al abrir por primera vez un guardado anterior a la ciudad, si su posición cae en la nueva zona urbana el personaje se traslada a la plaza. Las modificaciones anteriores dentro de la zona quedan almacenadas y la capa de ciudad prevalece al mostrarse. La edición de terreno continúa disponible fuera de la ciudad.

## Jugar

Selecciona **Iniciar prueba**, elige una semilla numérica opcional y entra en **Creativo** o **Supervivencia**.

| Acción | Linux y Windows | Android |
|---|---|---|
| Mover | WASD o flechas | Joystick izquierdo, WASD o flechas con teclado |
| Mirar | Ratón | Arrastrar en la mitad derecha |
| Saltar o ascender | Espacio | Saltar o Subir |
| Correr | R para alternar o Mayús mientras se mantiene pulsada | Toca Correr para alternar y mueve el joystick |
| Descender en creativo | Ctrl | Bajar |
| Excavar y añadir en creativo | Clic izquierdo y derecho | Excavar y Añadir |
| Cambiar vista | V o menú de pausa | Cambiar vista o menú de pausa |
| Pausar y guardar | Esc, luego Guardar | Pausar, luego Guardar |

## Compilar y comprobar

Abre `project.godot` con **Godot 4.5.1** y ejecuta el proyecto. Desde la terminal, tras instalar las plantillas oficiales:

```sh
mkdir -p dist
godot --headless --editor --import --quit
godot --headless --script res://pruebas/primer_piso.gd
godot --headless --export-release Linux dist/ascension-of-worlds
bash exportacion/debian.sh dist/ascension-of-worlds dist/AOW-P.0.0.8-Linux.deb 0+prueba.0+P.0.0.8
```

En GitHub Actions, **Compilar AOW** exporta el .deb, el APK y el ejecutable portátil de Windows. Para repetir localmente la exportación Android, configura el JDK, SDK y almacén de claves de prueba en Godot y ejecuta `godot --headless --export-debug Android dist/AOW-P.0.0.8-Android.apk`.

## Guardado

Godot guarda `primer-piso.dat` y `ajustes.dat` bajo `user://` (normalmente `~/.local/share/godot/app_userdata/Ascension of Worlds` en Linux y almacenamiento privado de la app en Android). La partida guarda la semilla, posición global, modo y un índice disperso de alturas modificadas por coordenada. Las opciones se escriben aparte. Los archivos usan diccionarios binarios de Godot, con un archivo temporal y una copia de la última escritura como respaldo. Se conserva una partida activa.

Consulta el [informe técnico](INFORME.md) para conocer las pruebas y el alcance de la implementación.

El modelo masculino de prueba se genera con Blender. El archivo fuente es [arte/crear_aventurero.py](arte/crear_aventurero.py). Su geometría y materiales se exportan a glTF y los pivotes conservan la animación de Godot.
