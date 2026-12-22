from collections import deque
import sys
from pathlib import Path
from PIL import Image

CANVAS_SIZE = 512
TARGET_WIDTH = 440
BOTTOM_PADDING = 24


def remove_white_background(img: Image.Image) -> Image.Image:
    rgba = img.convert("RGBA")
    w, h = rgba.size
    pixels = rgba.load()

    corners = [
        pixels[0, 0][:3],
        pixels[w - 1, 0][:3],
        pixels[0, h - 1][:3],
        pixels[w - 1, h - 1][:3],
    ]
    if not all(min(c) >= 225 and (max(c) - min(c)) <= 20 for c in corners):
        return rgba

    br = sum(c[0] for c in corners) / 4.0
    bg = sum(c[1] for c in corners) / 4.0
    bb = sum(c[2] for c in corners) / 4.0

    def is_bg_pixel(r: int, g: int, b: int) -> bool:
        return (
            min(r, g, b) >= 215
            and (max(r, g, b) - min(r, g, b)) <= 24
            and max(abs(r - br), abs(g - bg), abs(b - bb)) <= 24
        )

    visited = [[False] * w for _ in range(h)]
    queue = deque()

    for x in range(w):
        for y in (0, h - 1):
            r, g, b, _ = pixels[x, y]
            if not visited[y][x] and is_bg_pixel(r, g, b):
                visited[y][x] = True
                queue.append((x, y))
    for y in range(1, h - 1):
        for x in (0, w - 1):
            r, g, b, _ = pixels[x, y]
            if not visited[y][x] and is_bg_pixel(r, g, b):
                visited[y][x] = True
                queue.append((x, y))

    cleared = []
    while queue:
        cx, cy = queue.popleft()
        pixels[cx, cy] = (0, 0, 0, 0)
        cleared.append((cx, cy))
        for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
            if 0 <= nx < w and 0 <= ny < h and not visited[ny][nx]:
                r, g, b, _ = pixels[nx, ny]
                if is_bg_pixel(r, g, b):
                    visited[ny][nx] = True
                    queue.append((nx, ny))

    edge_checked = set()
    for cx, cy in cleared:
        for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
            if 0 <= nx < w and 0 <= ny < h and not visited[ny][nx]:
                if (nx, ny) in edge_checked:
                    continue
                edge_checked.add((nx, ny))
                r, g, b, a = pixels[nx, ny]
                dist = max(abs(r - br), abs(g - bg), abs(b - bb))
                if min(r, g, b) >= 210 and (max(r, g, b) - min(r, g, b)) <= 20 and dist < 45:
                    new_a = int(round(a * (dist / 45.0)))
                    pixels[nx, ny] = (r, g, b, new_a)

    return rgba


def normalize_image(file_path: Path):
    img = Image.open(file_path).convert("RGBA")
    if img.getchannel("A").getextrema()[0] == 255:
        img = remove_white_background(img)

    alpha = img.getchannel("A")
    cleaned_alpha = alpha.point(lambda p: p if p > 16 else 0)
    img.putalpha(cleaned_alpha)
    bbox = cleaned_alpha.getbbox()
    if not bbox:
        return

    cropped = img.crop(bbox)
    orig_w, orig_h = cropped.size

    scale = TARGET_WIDTH / float(orig_w)
    new_w = TARGET_WIDTH
    new_h = int(round(orig_h * scale))

    if new_h > CANVAS_SIZE - BOTTOM_PADDING:
        scale = (CANVAS_SIZE - BOTTOM_PADDING) / float(orig_h)
        new_h = CANVAS_SIZE - BOTTOM_PADDING
        new_w = int(round(orig_w * scale))

    if orig_w == new_w and orig_h == new_h:
        resized = cropped
    else:
        resized = cropped.resize((new_w, new_h), Image.Resampling.LANCZOS)

    canvas = Image.new("RGBA", (CANVAS_SIZE, CANVAS_SIZE), (0, 0, 0, 0))
    paste_x = (CANVAS_SIZE - new_w) // 2
    paste_y = CANVAS_SIZE - BOTTOM_PADDING - new_h
    canvas.paste(resized, (paste_x, paste_y), resized)

    canvas.save(file_path, "PNG")
    print(f"Normalizado a 512x512: {file_path.name}")


def main():
    if len(sys.argv) < 2:
        print("Uso: python normalize_tiles.py <carpeta_raiz_assets>")
        sys.exit(1)

    folder = Path(sys.argv[1])
    # Horizontal mirroring is intentionally avoided because it reverses the
    # upper-left directional lighting on the two isometric front plinth faces.
    for png_file in sorted(folder.rglob("*.png")):
        normalize_image(png_file)


if __name__ == "__main__":
    main()
