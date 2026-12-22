from collections import deque
import sys
from pathlib import Path
from PIL import Image

CANVAS_SIZE = 512
TARGET_WIDTH = 440
BOTTOM_PADDING = 24


def defringe_and_bleed(img: Image.Image, bleed_radius: int = 8) -> Image.Image:
    """Replace edge RGB fringes with nearby opaque RGB and dilate RGB outward into alpha=0 pixels."""
    rgba = img.convert("RGBA")
    w, h = rgba.size
    px = rgba.load()

    # Step 1: De-fringe semi-transparent edge pixels (0 < a < 255)
    # using the average RGB of nearby opaque (a >= 240) pixels.
    updates = []
    for y in range(h):
        for x in range(w):
            _, _, _, a = px[x, y]
            if 0 < a < 255:
                sr = sg = sb = cnt = 0
                for radius in (1, 2):
                    for dy in range(-radius, radius + 1):
                        ny = y + dy
                        if ny < 0 or ny >= h:
                            continue
                        for dx in range(-radius, radius + 1):
                            if dx == 0 and dy == 0:
                                continue
                            nx = x + dx
                            if 0 <= nx < w:
                                nr, ng, nb, na = px[nx, ny]
                                if na >= 240:
                                    sr += nr
                                    sg += ng
                                    sb += nb
                                    cnt += 1
                    if cnt > 0:
                        break
                if cnt > 0:
                    updates.append((x, y, sr // cnt, sg // cnt, sb // cnt, a))
    for x, y, r, g, b, a in updates:
        px[x, y] = (r, g, b, a)

    # Step 2: Iteratively bleed RGB outward into transparent (a == 0) pixels
    # so LANCZOS downscaling and GPU bilinear filtering never sample black (0,0,0).
    has_rgb = [[px[x, y][3] > 0 for x in range(w)] for y in range(h)]
    frontier = []
    for y in range(h):
        for x in range(w):
            if not has_rgb[y][x]:
                for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and has_rgb[ny][nx]:
                        frontier.append((x, y))
                        break

    for _ in range(bleed_radius):
        if not frontier:
            break
        next_updates = []
        seen = set()
        next_frontier = []
        for x, y in frontier:
            if has_rgb[y][x]:
                continue
            sr = sg = sb = cnt = 0
            for dy in (-1, 0, 1):
                ny = y + dy
                if ny < 0 or ny >= h:
                    continue
                for dx in (-1, 0, 1):
                    if dx == 0 and dy == 0:
                        continue
                    nx = x + dx
                    if 0 <= nx < w and has_rgb[ny][nx]:
                        nr, ng, nb, _ = px[nx, ny]
                        sr += nr
                        sg += ng
                        sb += nb
                        cnt += 1
            if cnt > 0:
                next_updates.append((x, y, sr // cnt, sg // cnt, sb // cnt))
        for x, y, r, g, b in next_updates:
            px[x, y] = (r, g, b, 0)
            has_rgb[y][x] = True
        for x, y, _, _, _ in next_updates:
            for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and not has_rgb[ny][nx] and (nx, ny) not in seen:
                    seen.add((nx, ny))
                    next_frontier.append((nx, ny))
        frontier = next_frontier

    return rgba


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
        r, g, b, _ = pixels[cx, cy]
        pixels[cx, cy] = (r, g, b, 0)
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
    cropped = defringe_and_bleed(cropped, bleed_radius=6)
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
        # Resize RGB and Alpha separately to prevent black-edge premultiplication.
        rgb_resized = cropped.convert("RGB").resize((new_w, new_h), Image.Resampling.LANCZOS)
        a_resized = cropped.getchannel("A").resize((new_w, new_h), Image.Resampling.LANCZOS)
        resized = Image.merge("RGBA", (*rgb_resized.split(), a_resized))

    canvas = Image.new("RGBA", (CANVAS_SIZE, CANVAS_SIZE), (206, 206, 210, 0))
    paste_x = (CANVAS_SIZE - new_w) // 2
    paste_y = CANVAS_SIZE - BOTTOM_PADDING - new_h
    canvas.paste(resized, (paste_x, paste_y))
    canvas = defringe_and_bleed(canvas, bleed_radius=8)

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
