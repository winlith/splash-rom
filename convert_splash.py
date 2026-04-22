from PIL import Image

def parse_palette(gpl_path):
    """Parse a GIMP palette file, returning a dict of (r, g, b) -> index (int)."""
    palette = {}
    index = 0
    with open(gpl_path) as f:
        for line in f:
            line = line.rstrip('\n')
            # Skip header lines
            if line.startswith('GIMP') or line.startswith('Name:') or line.startswith('Columns:') or line.startswith('#'):
                continue
            parts = line.split()
            if len(parts) < 3:
                continue
            try:
                r, g, b = int(parts[0]), int(parts[1]), int(parts[2])
            except ValueError:
                continue
            # Only store first occurrence of each RGB (in case of duplicates)
            if (r, g, b) not in palette:
                palette[(r, g, b)] = index
            index += 1
    return palette

def convert(image_path, palette_path, output_path):
    palette = parse_palette(palette_path)
    img = Image.open(image_path).convert('RGB')
    pixels = img.load()
    width, height = img.size

    indices = []
    for y in range(height):
        for x in range(width):
            rgb = pixels[x, y]
            if rgb not in palette:
                raise ValueError(f"Pixel at ({x},{y}) has color {rgb} not found in palette")
            indices.append(palette[rgb])

    # Build C header
    guard = output_path.upper().replace('.', '_').replace('/', '_')
    rows = ['    ' + ', '.join(f'0x{b:02X}' for b in indices[i:i+width])
            for i in range(0, len(indices), width)]

    with open(output_path, 'w') as out:
        out.write(f'#ifndef {guard}\n')
        out.write(f'#define {guard}\n\n')
        out.write(f'#define IMAGE_WIDTH  {width}\n')
        out.write(f'#define IMAGE_HEIGHT {height}\n')
        out.write(f'#define IMAGE_LENGTH {width * height}\n\n')
        out.write('static const unsigned char image_data[IMAGE_LENGTH] = {\n')
        out.write(',\n'.join(rows))
        out.write('\n};\n\n')
        out.write(f'#endif /* {guard} */\n')

    print(f"Written {width * height} pixel indices to '{output_path}'")

if __name__ == '__main__':
    convert('splash.png', 'palette.gpl', 'splash.h')
