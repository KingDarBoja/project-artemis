# Project Artemis

Learning Lua + Love2D basics for making a 2D city builder game.

## Getting Started

### Prerequisites

- [LÖVE (Love2D)](https://love2d.org/) installed and added to your system `PATH`.

Verify the installation from a terminal:

```sh
love --version
```

### Running the Project

From the repository root, run:

```sh
love .
```

### Running Tests

Run the headless unit test suite from the repository root:

```sh
lovec . --test
```

*(On macOS/Linux, use `love . --test`.)*

### Linting & Formatting

- **Lint:** `luacheck .` (configured in `.luacheckrc`)
- **Format check:** `stylua --check .` (configured in `stylua.toml`)

> [!NOTE]
> If you launch the project from VS Code using the `pixelbyte-studios.pixelbyte-love2d` extension on Windows with `love` in `PATH`, set `"pixelbyte.love2d.path": "love"` in `.vscode/settings.json`.

## Useful Resources

Thanks to each of the below resources, I managed to make my way into Lua and
game development with Love2D.

### Tutorials

Helpful tutorials and documentation that I followed / used in this project.

- [Love2D](https://love2d.org/wiki/Main_Page)
- [Tilemaps for Beginners with Lua and Love2D](https://www.youtube.com/watch?v=pmXchmajhmQ).
- [Hexagonal Grids](https://www.redblobgames.com/grids/hexagons/) *(reference resource; the project currently uses diamond isometric grids)*

### Lua Libraries

Reference libraries kept for potential future exploration (the current prototype uses diamond isometric grids):

- [libhex](https://codeberg.org/alexjgriffith/libhex) *(reference resource)*
