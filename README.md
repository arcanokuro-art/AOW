# Ascension of Worlds

Prototipo jugable del primer piso. Desarrollado por **ZASKAR** para exploración individual, con interfaz en español y guardado local.

## Instalar

La prueba actual es **P.0.0.4**. Las versiones de prueba usan un prefijo de letras seguido de tres números, separados por puntos. Debian agrega un identificador de compilación para ordenar las actualizaciones y Android usa también un código entero interno.

Descarga el artefacto correspondiente desde [GitHub Actions](https://github.com/arcanokuro-art/AOW/actions) y extrae el instalador del ZIP.

- **Debian / Ubuntu, x86-64.** Instala con `sudo apt install ./AOW-P.0.0.4-Linux.deb` y abre **Ascension of Worlds** desde el menú. Para desinstalar, usa `sudo apt remove ascension-of-worlds`.
- **Windows de 64 bits.** Extrae el ZIP y abre `AOW-P.0.0.4-Windows.exe`. El ejecutable es portátil.
- **Android, ARM de 32 o 64 bits.** Abre `AOW-P.0.0.4-Android.apk` en el teléfono o tablet y autoriza la instalación desde la aplicación que abre el archivo. La firma de prueba se genera en cada ejecución de CI. Android puede exigir desinstalar una compilación anterior firmada con otra clave. Desinstalar borra la partida local.

## Jugar

Selecciona **Iniciar prueba**, elige una semilla numérica opcional y entra en **Creativo** o **Supervivencia**.

| Acción | Linux y Windows | Android |
|---|---|---|
| Mover | WASD | Joystick izquierdo |
| Mirar | Ratón | Arrastrar en la mitad derecha |
| Saltar o ascender | Espacio | Saltar o Subir |
| Correr | Mayús | Correr |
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
bash exportacion/debian.sh dist/ascension-of-worlds dist/AOW-P.0.0.4-Linux.deb 0+prueba.0+P.0.0.4
```

En GitHub Actions, **Compilar AOW** exporta el .deb, el APK y el ejecutable portátil de Windows. Para repetir localmente la exportación Android, configura el JDK, SDK y almacén de claves de prueba en Godot y ejecuta `godot --headless --export-debug Android dist/AOW-P.0.0.4-Android.apk`.

## Guardado

Godot guarda `primer-piso.dat` y `ajustes.dat` bajo `user://` (normalmente `~/.local/share/godot/app_userdata/Ascension of Worlds` en Linux y almacenamiento privado de la app en Android). La partida guarda la semilla, posición global, modo y un índice disperso de alturas modificadas por coordenada. Las opciones se escriben aparte. Los archivos usan diccionarios binarios de Godot, con un archivo temporal y una copia de la última escritura como respaldo. Se conserva una partida activa.

Consulta el [informe técnico](INFORME.md) para conocer las pruebas y el alcance de la implementación.
