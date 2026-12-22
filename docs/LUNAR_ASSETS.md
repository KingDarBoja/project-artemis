# Convención de Direcciones y Verificación — Assets Lunares

Este documento resume las direcciones isométricas asumidas para generar el pack modular completo de **21 tiles** bajo `assets/textures/lunar/` según las reglas de `.agents/skills/lunar-iso-assets/SKILL.md`, junto con la tabla de verificación completa (Fase 1 + Fase 2) y su resumen técnico.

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
- **Esquinas (`north`, `south`, `east`, `west`):** el sufijo indica el **vértice exterior** hacia el que apunta el codo de la curva (los 4 ángulos de un circuito cerrado). Cada esquina conecta los dos bordes adyacentes al vértice opuesto:
  - `north` (`N`): curva exterior hacia arriba; conecta `SW` ↔ `SE`.
  - `south` (`S`): curva exterior hacia abajo; conecta `NW` ↔ `NE`.
  - `east` (`E`): curva exterior hacia la derecha; conecta `NW` ↔ `SW`.
  - `west` (`W`): curva exterior hacia la izquierda; conecta `NE` ↔ `SE`.
- **Intersecciones (`4way`, `3way_t_<dir>`):**
  - `4way`: abre los cuatro bordes (`NW`, `NE`, `SW`, `SE`) hacia el cruce central abierto.
  - `3way_t_<dir>`: el sufijo indica el **ramal en T** (borde abierto perpendicular). El borde opuesto permanece cerrado con andén continuo y pared sólida.
- **Rampas (`ramp_up_<dir>`):** el sufijo indica el **borde elevado (`+1` nivel)** hacia donde asciende la rampa; el borde opuesto inicia a nivel de suelo (`0`).
- **Terrenos y edificios:** variantes 1×1 con el mismo plinto de regolito lunar esculpido; `building_lunar_hq.png` conserva su plataforma amarilla original de referencia.
- **Iluminación direccional fija:** fuente de luz desde **arriba a la izquierda**, por lo que la cara vertical inferior izquierda (`SW`, ~`#B6B9C3`) siempre es más clara que la derecha (`SE`, ~`#9EA2AE`). Por este motivo cada orientación se genera de forma independiente y `scripts/normalize_tiles.py` **no** aplica espejado horizontal.

## 2. Verificación completa del pack (21 tiles)

### Fase 1 — Carreteras rectas y esquinas (6)

| Asset | Conexiones | BBox (`bottom=488`) |
| :--- | :--- | :--- |
| `roads/straight/road_lunar_straight_nw_se.png` | `NW` ↔ `SE` (recta) | `440×284` |
| `roads/straight/road_lunar_straight_sw_ne.png` | `SW` ↔ `NE` (recta) | `440×284` |
| `roads/corners/road_lunar_corner_north.png` | `SW` ↔ `SE` (curva exterior hacia `N`) | `440×284` |
| `roads/corners/road_lunar_corner_south.png` | `NW` ↔ `NE` (curva exterior hacia `S`) | `440×284` |
| `roads/corners/road_lunar_corner_east.png` | `NW` ↔ `SW` (curva exterior hacia `E`) | `440×285` |
| `roads/corners/road_lunar_corner_west.png` | `NE` ↔ `SE` (curva exterior hacia `W`) | `440×285` |

### Fase 2 — Terrenos, intersecciones, rampas, puentes y edificios (15)

| Asset | Tipo / Conexiones | BBox (`bottom=488`) |
| :--- | :--- | :--- |
| `terrain/terrain_lunar_empty.png` | Terreno base (referencia) | `440×285` |
| `terrain/terrain_lunar_empty_v2.png` | Terreno (cráteres en `NW` y `SE`) | `440×285` |
| `terrain/terrain_lunar_empty_v3.png` | Terreno (llanura con cráter suave) | `440×285` |
| `roads/intersections/road_lunar_intersection_4way.png` | Cruce 4 vías (`NW`, `NE`, `SW`, `SE`) | `440×284` |
| `roads/intersections/road_lunar_intersection_3way_t_ne.png` | T (`NW` ↔ `SE` + ramal `NE`; `SW` cerrada) | `440×284` |
| `roads/intersections/road_lunar_intersection_3way_t_nw.png` | T (`SW` ↔ `NE` + ramal `NW`; `SE` cerrada) | `440×284` |
| `roads/intersections/road_lunar_intersection_3way_t_se.png` | T (`SW` ↔ `NE` + ramal `SE`; `NW` cerrada) | `440×284` |
| `roads/intersections/road_lunar_intersection_3way_t_sw.png` | T (`NW` ↔ `SE` + ramal `SW`; `NE` cerrada) | `440×284` |
| `ramps/road_lunar_ramp_up_ne.png` | Rampa `SW` (`0`) → `NE` (`+1`) | `440×303` |
| `ramps/road_lunar_ramp_up_nw.png` | Rampa `SE` (`0`) → `NW` (`+1`) | `440×302` |
| `ramps/road_lunar_ramp_up_se.png` | Rampa `NW` (`0`) → `SE` (`+1`) | `440×283` |
| `ramps/road_lunar_ramp_up_sw.png` | Rampa `NE` (`0`) → `SW` (`+1`) | `440×282` |
| `bridges/road_lunar_bridge_nw_se.png` | Puente elevado `+1` (`NW` ↔ `SE`, paso libre) | `440×322` |
| `bridges/road_lunar_bridge_sw_ne.png` | Puente elevado `+1` (`SW` ↔ `NE`, paso libre) | `440×319` |
| `buildings/building_lunar_hq.png` | Edificio HQ (referencia, con pad amarillo HQ) | `440×302` |

## 3. Resumen de tamaño, modo y BBox

Los **21 archivos normalizados** comparten un lienzo de **512×512 px** en modo **RGBA** con fondo transparente limpio (las cuatro esquinas tienen `alpha = 0` y se eliminan píxeles residuales `alpha <= 16` antes del recorte en `normalize_tiles.py`). Todo el pack está centrado horizontalmente a **`TARGET_WIDTH = 440 px`** (`x = 36 → 476`) y anclado a la base en **`bottom = 488`** (`BOTTOM_PADDING = 24 px`). La altura útil (`H`) varía únicamente según la elevación vertical del asset: `284–285 px` en terrenos, rectas, esquinas e intersecciones; `282–303 px` en rampas; `302 px` en `building_lunar_hq.png`; y `319–322 px` en los puentes elevados.

En los **20 tiles no-HQ** se verificó la ausencia total de pintura amarilla (`0` píxeles amarillos), mientras que `building_lunar_hq.png` mantiene intacta la señalización de su pad de referencia (`335` píxeles). Asimismo, todos los tiles del pack (`21 / 21`) cumplen la coherencia de iluminación direccional izquierda > derecha en sus paredes frontales (`L = 183.1–188.5` frente a `R = 129.7–144.0`).
