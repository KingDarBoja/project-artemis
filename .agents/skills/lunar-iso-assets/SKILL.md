---
name: lunar-iso-assets
description: Genera y normaliza a 512x512 px assets 2D isométricos en estilo 3D estilizado tipo diorama limpio para un city-builder lunar (terrenos, rutas de rovers modulares, rampas, puentes y edificios) manteniendo consistencia exacta con el set base. Úsala cuando el usuario pida crear o regenerar tiles de terreno, vías o edificios lunares.
---

# Generador de Assets Isométricos Lunares

Esta skill define las reglas visuales, geométricas y de post-procesado para generar assets modulares 2D isométricos usando el motor de imagen (Nano Banana) y normalizarlos a **512x512 píxeles** con fondo transparente listos para el motor del juego.

## 1. Referencias Visuales Obligatorias

Antes de generar cualquier imagen, toma como referencia directa de estilo, paleta y escala las imágenes en `references/building_lunar_hq.png` y `references/terrain_lunar_empty.png`.

* **Herramienta obligatoria:** Para crear cada imagen `.png`, debes invocar SIEMPRE tu herramienta nativa de generación/edición de imágenes (`generate_image`), adjuntando las imágenes de `references/` como entrada visual. Nunca intentes dibujar los sprites mediante código Python.

## 2. Reglas de Estilo y Renderizado (Style Lock)

* **Proyección:** Isométrica ortográfica estricta (ángulo de 30° en ejes X/Y, proporción 2:1).
* **Estilo de Arte:** 3D estilizado tipo diorama limpio (*stylized 3D game asset*), con superficies suaves ligeramente esculpidas, bordes biselados definidos y sombreado mate limpio. **EVITAR** patrones triangulares marcados en el piso o ruido fotorrealista excesivo.
* **Base del Tile (Block Plinth):** Todo tile estándar (1x1) es un bloque cúbico isométrico de base cuadrada con grosor de corteza rocosa lunar visible en sus dos caras frontales (izquierda y derecha). La cara frontal izquierda es ligeramente más clara que la derecha por la dirección de la luz.
* **Iluminación:** Luz direccional suave desde arriba a la izquierda, generando oclusión ambiental limpia y sombras suaves sin proyectar sombras fuera del bloque base.
* **Paleta de Colores:**
  * **Suelo lunar virgen (Regolito):** Gris claro frío (`#D8DAE0` a `#C2C5CE`), cara lateral izquierda `#B6B9C3`, cara lateral derecha `#9EA2AE`, con micro-relieves y pequeños cráteres esculpidos.
  * **Carriles de rodadura (Regolito transitado):** Gris lunar medio compactado (`#B8BCC6` a `#A4A8B4`), ligeramente más oscuro que el suelo virgen, con surcos o huellas paralelas sutiles de neumáticos de rovers y acumulación suave de polvo lunar en los bordes. **PROHIBIDO usar asfalto negro o pintura vial amarilla.**
  * **Mediana central (Separador de carriles):** Franja estrecha y ligeramente elevada de **roca/regolito lunar natural** (`#D0D3DC`) con pequeñas piedras esculpidas separando ambos sentidos de circulación.
  * **Estructuras y andenes (Aceras):** Blanco hueso/gris técnico (`#E6E8ED`), paneles gris medio (`#8E94A0`), detalles oscuros (`#3A3E47`) y luces LED indicadoras puntuales en cian (`#4CE8E0`), verde (`#4CD964`) o rojo (`#FF3B30`).
* **Fondo:** Transparente nativo (`transparent background`). Si el modelo devuelve fondo blanco sólido, el script `scripts/normalize_tiles.py` se encargará automáticamente de eliminarlo y convertirlo a canal alfa limpio.

## 3. Reglas Geométricas para Rutas de Rovers, Puentes y Rampas

Para que los tiles encajen perfectamente en el motor del city-builder (*seamless tiling*) y los edificios queden pegados a las vías:

1. **Sin pintura vial:** Elimina por completo cualquier línea amarilla o blanca pintada en el suelo (ni en el centro ni en los bordes). La separación entre carriles es física (mediana central estrecha de roca lunar) y la delimitación lateral es directamente el bordillo segmentado del andén con sus luces indicadoras en cian.
2. **Ancho máximo y margen lunar:** La vía completa (dos carriles de regolito transitado + mediana central de roca + dos andenes laterales estrechos) debe ocupar alrededor del 75% - 80% del ancho del tile, llegando de borde a borde en los lados donde conecta y dejando visible un pequeño margen de suelo lunar en los extremos laterales.
3. **Corteza base de regolito lunar obligatoria:** Todos los tiles estándar (carreteras rectas, esquinas, intersecciones y bases de rampas/puentes) DEBEN conservar la misma corteza rocosa lunar esculpida (`terrain_lunar_empty.png`) en sus dos caras laterales inferiores y en los márgenes exteriores. Nunca reemplazar las paredes verticales del bloque por concreto liso.
4. **Orientación Isométrica (Ejes):**
   * `nw_se`: Conecta el borde superior-izquierdo con el inferior-derecho.
   * `sw_ne`: Conecta el borde inferior-izquierdo con el superior-derecho.
   * `north` / `south` / `east` / `west`: Representan las 4 esquinas del rombo isométrico (arriba, abajo, derecha, izquierda).
5. **Rampas (`ramp_up`):** Deben elevarse desde el nivel del suelo en un borde hasta alcanzar 1 nivel de altura completa (aprox. +35% de la altura del bloque base) en el borde opuesto, manteniendo el mismo estilo de ruta de regolito con mediana rocosa y andenes con luces cian, sostenidas por muros laterales de contención sci-fi en blanco/gris técnico sobre la base lunar.
6. **Puentes (`bridge`):** Deben mantenerse elevados a 1 nivel de altura completa de extremo a extremo, sostenidos por pilares estructurales sci-fi robustos que descansan sobre el suelo lunar del tile, dejando espacio libre debajo del tablero.
7. **Extremos sin salida / Vista previa (`end` y `bridge_end`):** La vía entra por un único borde del tile y termina aproximadamente al 75% del recorrido dentro del bloque, rodeada en su extremo cerrado por el mismo bordillo continuo del andén técnico con luces LED indicadoras (en tono ámbar o rojo tenue de fin de vía, o cian coherente con el bordillo), dejando suelo lunar natural frente al cierre. En `bridge_end`, el tablero elevado termina con un tope estructural sci-fi y soporte de pilar bajo el extremo.

## 4. Flujo de Generación y Normalización Automática

1. **Generación individual con luz coherente:** Invoca `generate_image` de forma independiente para cada archivo `.png` solicitado (nunca uses espejo horizontal para no invertir la luz direccional arriba-izquierda), respetando exactamente la ruta y el nombre dentro de `assets/textures/lunar/` (clasificados en `terrain/`, `buildings/`, `bridges/`, `ramps/`, `roads` con sus subcarpetas `straight/`, `corners/`, `intersections/` y `ends/`), pasando siempre las imágenes de `references/` como contexto visual.
2. **Paso obligatorio de normalización:** Una vez generadas las imágenes, ejecuta el script `scripts/normalize_tiles.py` sobre la carpeta raíz para procesar recursivamente todas las subcarpetas y entregar todos los archivos en **512x512 px** con fondo transparente anclados a su base:

   ```bash
   python .agents/skills/lunar-iso-assets/scripts/normalize_tiles.py assets/textures/lunar/
   ```
