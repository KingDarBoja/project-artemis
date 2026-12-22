# Convención de Direcciones y Verificación — Assets Lunares

Este documento resume las direcciones isométricas asumidas para generar los tiles modulares bajo `assets/textures/lunar/` según las reglas de `.agents/skills/lunar-iso-assets/SKILL.md`, junto con la tabla de verificación de la Fase 1 y su resumen técnico.

## 1. Convención de direcciones isométricas

Cada tile 1×1 se proyecta como un rombo isométrico ortográfico 2:1 (ejes a 30°). Los cuatro vértices cardinales (`N`, `S`, `E`, `W`) y los cuatro bordes rectos (`NW`, `NE`, `SW`, `SE`) se asignan así:

```text
               N (arriba)
               /\
    NW        /  \        NE
 (sup.-izq.) /    \ (sup.-der.)
            /      \
  W (izq.) <        > E (der.)
            \      /
    SW       \    /       SE
 (inf.-izq.)  \  /  (inf.-der.)
               \/
               S (abajo)
```

- **Rutas rectas (`nw_se`, `sw_ne`):** el sufijo indica los **dos bordes opuestos** que conecta la vía de borde a borde.
  - `nw_se`: une el borde superior-izquierdo (`NW`) con el borde inferior-derecho (`SE`).
  - `sw_ne`: une el borde inferior-izquierdo (`SW`) con el borde superior-derecho (`NE`).
- **Esquinas (`north`, `south`, `east`, `west`):** el sufijo indica el **vértice exterior** hacia el que apunta el codo de la curva (los 4 ángulos de un circuito cerrado). Cada esquina conecta los dos bordes adyacentes al vértice opuesto:
  - `north` (`N`): curva exterior hacia arriba; conecta los bordes frontales `SW` ↔ `SE`.
  - `south` (`S`): curva exterior hacia abajo; conecta los bordes traseros `NW` ↔ `NE`.
  - `east` (`E`): curva exterior hacia la derecha; conecta los bordes izquierdos `NW` ↔ `SW`.
  - `west` (`W`): curva exterior hacia la izquierda; conecta los bordes derechos `NE` ↔ `SE`.
- **Iluminación direccional fija:** la escena usa una fuente de luz desde **arriba a la izquierda**, por lo que la cara vertical inferior izquierda (`SW`, ~`#B6B9C3`) siempre debe ser más clara que la cara vertical inferior derecha (`SE`, ~`#9EA2AE`). Por este motivo cada orientación se genera de forma independiente y `scripts/normalize_tiles.py` **no** aplica espejado horizontal.

## 2. Verificación de los 6 tiles — Fase 1

| Asset | Conexiones |
| :--- | :--- |
| `roads/straight/road_lunar_straight_nw_se.png` | `NW` ↔ `SE` (recta diagonal superior-izquierda a inferior-derecha) |
| `roads/straight/road_lunar_straight_sw_ne.png` | `SW` ↔ `NE` (recta diagonal inferior-izquierda a superior-derecha) |
| `roads/corners/road_lunar_corner_north.png` | `SW` ↔ `SE` (curva exterior hacia vértice `N`) |
| `roads/corners/road_lunar_corner_south.png` | `NW` ↔ `NE` (curva exterior hacia vértice `S`) |
| `roads/corners/road_lunar_corner_east.png` | `NW` ↔ `SW` (curva exterior hacia vértice `E`) |
| `roads/corners/road_lunar_corner_west.png` | `NE` ↔ `SE` (curva exterior hacia vértice `W`) |

## 3. Resumen de tamaño, modo y BBox

Los seis archivos normalizados comparten exactamente un lienzo de **512×512 px** en modo **RGBA** con fondo transparente limpio (las cuatro esquinas del lienzo tienen `alpha = 0` y no existen píxeles transparentes perforando el interior). El contenido útil de cada tile ocupa un **bounding box idéntico de `440×285 px`**, ubicado en `(36, 203) → (476, 488)`: centrado horizontalmente a partir de `TARGET_WIDTH = 440 px` y anclado a la base con `BOTTOM_PADDING = 24 px` (`bottom = 488`), lo que permite que futuros edificios, rampas y puentes más altos sobresalgan hacia arriba sin descuadrar la grilla isométrica.

Asimismo, se verificó en los seis tiles la ausencia total de pintura amarilla (`0` píxeles amarillos), la presencia de las luces indicadoras LED en cian (`9`–`30` píxeles según la cara visible) y la coherencia de iluminación en las paredes inferiores del bloque (luminancia izquierda `184.4`–`187.4` frente a derecha `131.4`–`135.2` en todos los casos).
