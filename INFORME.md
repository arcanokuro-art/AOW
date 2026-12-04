# Informe técnico del primer piso

## Implementación

- Terreno procedural determinista de radio lógico de 50 km, en regiones de 48 m. El jugador tiene un límite circular y las regiones se generan alrededor de su posición. En el borde, la geometría de las últimas regiones puede verse más allá del límite. El origen local se desplaza al recorrer 768 m y el guardado conserva coordenadas absolutas.
- Relieve triangular con material de grano pixelado, canales de agua a nivel fijo, depresiones, costa exterior, vegetación instanciada e iluminación con niebla. Los árboles y arbustos son modelos geométricos originales.
- Editor de altura superficial con reconstrucción de colisiones en las regiones afectadas. El intervalo de roca madre de −1,010 a −1,000 m y el techo de 5,000 m se definen en el sistema de coordenadas. Las ediciones no bajan la superficie de −1,000 m.
- Exploración en primera persona, vuelo creativo, daño por caída en supervivencia, interfaz en español, controles táctiles y guardado local. Los ajustes modifican distancia de dibujo, sombras y densidad vegetal. Compilación con Godot 4.5.1 y renderizador de compatibilidad.

## Alcance pendiente

El terreno se representa con una altura por punto. Quedan pendientes el volumen de la corteza, la malla continua de roca madre, las cuevas, la excavación volumétrica, los estratos de materiales y la extracción de superficies voxel suavizadas. Los canales comparten la cota de agua y carecen de un modelo de pendientes fluviales. Quedan pendientes la simulación de nubes, una pasada artística de detalle y los niveles de detalle por distancia. El ajuste de volumen se conserva y aplica al bus de audio, todavía sin pistas de sonido.

Se consideró una extensión de terreno voxel para Godot. Para esta entrega parcial se eligió GDScript y plantillas oficiales para mantener la exportación Linux y Android en el mismo flujo. La próxima etapa técnica es validar en Android un subsuelo editable construido con regiones volumétricas cerca del jugador y medir su costo antes de ampliar la distancia de dibujo.

## Comprobaciones

En el entorno de desarrollo se generó `AOW-Prueba-Linux.deb`, se verificaron sus metadatos y contenido y arrancó el ejecutable extraído en modo sin interfaz gráfica. También se generó `AOW-Prueba-Android.apk`, se verificaron sus firmas v2 y v3 y se inspeccionó el manifiesto para confirmar que no solicita permiso de Internet. Estas comprobaciones no incluyen una instalación o ejecución en un teléfono.

La prueba automatizada abre la escena principal, genera terreno, verifica las dimensiones declaradas y la semilla, comprueba que el jugador aterriza, carga y descarga regiones, mueve el origen, edita la superficie y escribe y recupera un guardado. Comprueba también que el editor rechaza cambios a nivel de roca madre. Quedan pendientes pruebas en dispositivos físicos, controles táctiles con varios dedos y mediciones de memoria y FPS en hardware de 4 GB.

[Descargas y resultados de compilación en GitHub Actions](https://github.com/arcanokuro-art/AOW/actions).
