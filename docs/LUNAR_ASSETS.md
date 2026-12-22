# Convención de Direcciones y Verificación — Assets Lunares

Este documento resume las direcciones isométricas asumidas para el pack modular completo de **29 tiles** bajo `assets/textures/lunar/` según las reglas de `.agents/skills/lunar-iso-assets/SKILL.md`, junto con la tabla de verificación completa y su resumen técnico.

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

- **Rutas rectas (`nw_se`, `sw_ne`) y puentes (`bridge_nw_se`, `bridge_sw_ne`):** el sufijo indica los **dos bordes opuestos** que conecta la vía de borde a borde. Los puentes mantienen la calzada elevada a `+1` nivel completo con pilares estructurales y paso inferior despejado.
- **Esquinas (`north`, `south`, `east`, `west`):** el sufijo indica el **vértice exterior** hacia el que apunta el codo de la curva (`north`: `SW` ↔ `SE`, `south`: `NW` ↔ `NE`, `east`: `NW` ↔ `SW`, `west`: `NE` ↔ `SE`).
- **Intersecciones (`4way`, `3way_t_<dir>`):** `4way` abre los cuatro bordes; en `3way_t_<dir>`, el sufijo indica el **ramal en T** (borde abierto perpendicular) mientras el borde opuesto permanece cerrado con andén continuo y pared sólida. Todas las intersecciones respetan el margen exterior ~15% de regolito virgen de las rectas.
- **Rampas (`ramp_up_<dir>`):** el sufijo indica el **borde elevado (`+1` nivel)** hacia donde asciende la rampa de forma continua y suave desde el borde opuesto a nivel `0`, alcanzando la altura de tablero de los puentes.
- **Terminales a nivel de suelo (`roads/ends/road_lunar_end_<dir>`):** el sufijo indica el **borde cerrado** hacia el que apunta el fin de vía (entra desde el borde opuesto y cierra con bordillo técnico en U y luces LED sutiles).
- **Puentes terminales elevados (`bridges/road_lunar_bridge_end_<dir>`):** el sufijo indica el **borde cerrado** donde el tablero elevado a `+1` nivel termina con tope estructural sci-fi y soporte de pilar.
- **Terrenos y edificios:** `terrain_lunar_empty_v2.png` y `terrain_lunar_empty_v3.png` están calibrados exactamente al tono medio de regolito de `terrain_lunar_empty.png`. `building_lunar_hq.png` conserva su pad amarillo original de referencia.
- **Iluminación direccional fija:** luz desde **arriba a la izquierda**, por lo que la cara frontal izquierda (`SW`, ~`#B6B9C3`) siempre es más clara que la derecha (`SE`, ~`#9EA2AE`). Cada orientación se genera de forma independiente y `scripts/normalize_tiles.py` **no** aplica espejado horizontal.

## 2. Verificación completa del pack (29 tiles)

| Asset | Tipo / Conexiones | BBox (`bottom=488`) |
| :--- | :--- | :--- |
| `terrain/terrain_lunar_empty.png` | Terreno base (referencia) | `440×285` |
| `terrain/terrain_lunar_empty_v2.png` | Terreno (cráteres en `NW`/`SE`, tono igualado) | `440×285` |
| `terrain/terrain_lunar_empty_v3.png` | Terreno (cráter central/esquinas, tono igualado) | `440×285` |
| `roads/straight/road_lunar_straight_nw_se.png` | Recta `NW` ↔ `SE` | `440×285` |
| `roads/straight/road_lunar_straight_sw_ne.png` | Recta `SW` ↔ `NE` | `440×285` |
| `roads/corners/road_lunar_corner_north.png` | Esquina `SW` ↔ `SE` (curva hacia `N`) | `440×285` |
| `roads/corners/road_lunar_corner_south.png` | Esquina `NW` ↔ `NE` (curva hacia `S`) | `440×285` |
| `roads/corners/road_lunar_corner_east.png` | Esquina `NW` ↔ `SW` (curva hacia `E`) | `440×285` |
| `roads/corners/road_lunar_corner_west.png` | Esquina `NE` ↔ `SE` (curva hacia `W`) | `440×285` |
| `roads/intersections/road_lunar_intersection_4way.png` | Cruce 4 vías (`NW`, `NE`, `SW`, `SE`) | `440×285` |
| `roads/intersections/road_lunar_intersection_3way_t_ne.png` | T (`NW` ↔ `SE` + `NE`; `SW` cerrada) | `440×285` |
| `roads/intersections/road_lunar_intersection_3way_t_nw.png` | T (`SW` ↔ `NE` + `NW`; `SE` cerrada) | `440×285` |
| `roads/intersections/road_lunar_intersection_3way_t_se.png` | T (`SW` ↔ `NE` + `SE`; `NW` cerrada) | `440×284` |
| `roads/intersections/road_lunar_intersection_3way_t_sw.png` | T (`NW` ↔ `SE` + `SW`; `NE` cerrada) | `440×285` |
| `roads/ends/road_lunar_end_ne.png` | Terminal suelo: entra `SW`, cierra hacia `NE` | `440×285` |
| `roads/ends/road_lunar_end_nw.png` | Terminal suelo: entra `SE`, cierra hacia `NW` | `440×284` |
| `roads/ends/road_lunar_end_se.png` | Terminal suelo: entra `NW`, cierra hacia `SE` | `440×285` |
| `roads/ends/road_lunar_end_sw.png` | Terminal suelo: entra `NE`, cierra hacia `SW` | `440×284` |
| `ramps/road_lunar_ramp_up_ne.png` | Rampa `SW` (`0`) → `NE` (`+1`) | `440×316` |
| `ramps/road_lunar_ramp_up_nw.png` | Rampa `SE` (`0`) → `NW` (`+1`) | `440×316` |
| `ramps/road_lunar_ramp_up_se.png` | Rampa `NW` (`0`) → `SE` (`+1`) | `440×284` |
| `ramps/road_lunar_ramp_up_sw.png` | Rampa `NE` (`0`) → `SW` (`+1`) | `440×284` |
| `bridges/road_lunar_bridge_nw_se.png` | Puente elevado `+1` (`NW` ↔ `SE`) | `440×322` |
| `bridges/road_lunar_bridge_sw_ne.png` | Puente elevado `+1` (`SW` ↔ `NE`) | `440×319` |
| `bridges/road_lunar_bridge_end_ne.png` | Puente terminal: entra `SW`, cierra hacia `NE` | `440×320` |
| `bridges/road_lunar_bridge_end_nw.png` | Puente terminal: entra `SE`, cierra hacia `NW` | `440×342` |
| `bridges/road_lunar_bridge_end_se.png` | Puente terminal: entra `NW`, cierra hacia `SE` | `440×322` |
| `bridges/road_lunar_bridge_end_sw.png` | Puente terminal: entra `NE`, cierra hacia `SW` | `440×319` |
| `buildings/building_lunar_hq.png` | Edificio HQ (referencia, con pad amarillo HQ) | `440×305` |

## 3. Resumen de tamaño, modo, BBox y juntas

Los **29 archivos normalizados** comparten un lienzo de **512×512 px** en modo **RGBA** con fondo transparente limpio (`corners = [0, 0, 0, 0]`), centrados horizontalmente en **`TARGET_WIDTH = 440 px`** (`x = 36 → 476`) y anclados a la base en **`bottom = 488`** (`BOTTOM_PADDING = 24 px`). La altura útil varía únicamente por la elevación vertical: `284–285 px` en terrenos, rectas, esquinas, intersecciones y terminales a suelo; `284–316 px` en rampas (`up_ne`/`up_nw` elevan `+32 px` para empalmar con los puentes de `+35`–`+38 px`); `305 px` en `building_lunar_hq.png`; y `319–342 px` en puentes y puentes terminales (el tope sci-fi de `bridge_end_nw` sobresale en la parte superior trasera).

Para eliminar los bordes negros en las juntas, `normalize_tiles.py` aplica `defringe_and_bleed()` (sustituye RGB de píxeles semitransparentes y dilata el color del borde hacia afuera en `alpha = 0`), redimensiona RGB y Alpha por separado con `LANCZOS` y realiza el pegado RGBA directo sin premultiplicar contra negro. Se verificó `dark_aa_NW = 0` en los **28 tiles no-HQ** y la coherencia de iluminación izquierda > derecha (`L > R`) en los **29 / 29** archivos.
