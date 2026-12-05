"""Build the wardrobe's CC BY-SA 4.0 raster layers from the bundled AVD art.

Run with Python and Pillow from any directory. The curves use the 420 x 720
AVD canvas so the new layers share the exact alignment of the originals.
"""
from pathlib import Path
import re

from PIL import Image, ImageChops, ImageDraw

ASSETS = Path(__file__).resolve().parents[1] / 'assets/ui/avd'
SIZE = (420, 720)
SCALE = 3
SHEET = tuple(n * SCALE for n in SIZE)
CASTS = {
    'brunet': ('#9d694a', '#593723', '#c3936d', '#301f17'),
    'blond': ('#c0a176', '#8a6748', '#e3c8a1', '#4b3826'),
    'tan': ('#413938', '#272024', '#75625c', '#1c171b'),
    'bubblegum': ('#b57291', '#754356', '#dfa1b9', '#4c2c3b'),
    'black': ('#443d36', '#292322', '#736656', '#1f1b1a'),
}


def path(spec):
    """Sample the absolute M/L/C curves at artwork resolution."""
    tokens = iter(re.findall(r'[MLCZ]|-?\d+(?:\.\d+)?', spec))
    points = []
    for command in tokens:
        if command == 'Z':
            points.append(points[0])
        elif command in ('M', 'L'):
            points.append((float(next(tokens)), float(next(tokens))))
        else:
            x, y = points[-1]
            a, b, c, d, ex, ey = (float(next(tokens)) for _ in range(6))
            for step in range(1, 23):
                t = step / 22
                u = 1 - t
                points.append((
                    u**3*x + 3*u*u*t*a + 3*u*t*t*c + t**3*ex,
                    u**3*y + 3*u*u*t*b + 3*u*t*t*d + t**3*ey,
                ))
    return [(round(x*SCALE), round(y*SCALE)) for x, y in points]


def shape(canvas, spec, fill, outline=None, width=1):
    points = path(spec)
    draw = ImageDraw.Draw(canvas)
    draw.polygon(points, fill=fill)
    if outline:
        draw.line(points, fill=outline, width=round(width*SCALE), joint='curve')


def stroke(canvas, spec, color, width=1):
    ImageDraw.Draw(canvas).line(path(spec), fill=color, width=round(width*SCALE), joint='curve')


def ellipse(canvas, box, fill, outline=None, width=1):
    ImageDraw.Draw(canvas).ellipse(tuple(round(n*SCALE) for n in box),
                                  fill, outline, round(width*SCALE))


def art():
    return Image.new('RGBA', SHEET)


def flattened(canvas):
    return canvas.resize(SIZE, Image.Resampling.LANCZOS)


def save(canvas, name):
    flattened(canvas).save(ASSETS / f'{name}.png', optimize=True)


# Each preset is drawn in three tones using the source cast's palette.
# These are full silhouettes, with a separate rear layer for longer cuts.
HAIR = {
    'sidePart': (
        'M126 181 C116 151 114 119 128 96 C139 72 159 64 180 67 C198 52 241 64 264 86 C292 111 285 152 267 188 C263 185 259 176 259 167 C261 145 246 123 228 113 C208 104 191 100 179 88 C167 105 147 111 140 128 C133 143 132 171 140 183 L136 199 C131 193 129 187 126 181 Z',
        'M126 181 C120 153 123 131 135 111 C146 95 168 89 179 88 C168 106 151 115 140 129 C134 147 132 172 140 183 L136 199 Z',
        'M185 83 C213 69 248 84 263 103 C242 90 214 86 185 83 Z',
        ['M179 88 C208 79 244 97 261 122', 'M170 87 C152 92 136 111 131 127', 'M207 89 C239 96 269 121 273 150'],
    ),
    'cropped': (
        'M120 184 C115 158 115 140 122 124 L117 129 C117 110 126 101 132 94 L125 96 C137 77 152 70 164 69 L160 63 L181 66 C200 52 221 63 230 67 L239 64 L238 72 C253 76 268 83 275 99 L278 92 C290 118 286 140 281 150 L281 142 C277 164 271 183 262 194 L258 181 C264 168 267 149 264 136 L257 146 L251 132 L245 141 L230 124 L233 142 L215 130 L209 147 L196 131 L189 141 L169 124 L162 139 L149 130 C142 138 137 145 135 153 L139 184 L135 200 C129 197 125 188 120 184 Z',
        'M131 116 C148 107 157 109 169 124 L162 139 L149 130 C141 140 138 152 137 160 L139 185 L135 198 C121 187 118 144 131 116 Z',
        'M166 86 C189 70 223 73 250 90 L233 88 L239 96 L215 88 L220 100 L197 89 L184 103 L180 92 Z',
        ['M160 107 C171 115 179 124 190 131', 'M219 97 C232 102 245 115 252 131', 'M267 107 C274 128 270 144 267 153'],
    ),
    'curls': (
        'M128 191 C112 185 112 172 115 160 C103 154 111 137 118 130 C108 117 119 102 129 100 C125 84 143 75 154 77 C156 60 174 60 187 65 C196 51 216 53 228 64 C241 59 258 66 261 81 C279 79 290 96 284 109 C298 116 298 133 290 142 C297 156 288 171 277 174 C279 187 267 198 255 195 C265 181 265 164 260 150 C249 158 232 157 225 144 C210 155 194 153 184 141 C172 156 157 155 146 144 C135 150 131 163 137 179 C140 187 138 195 135 199 Z',
        'M119 148 C130 149 136 142 135 129 C143 143 153 150 166 148 C176 145 179 139 183 132 C196 150 212 151 225 141 C237 149 254 153 260 143 C271 159 270 182 256 193 C271 197 280 184 277 173 C290 167 296 151 288 141 C292 151 283 153 279 151 C280 139 277 130 273 126 C261 143 242 139 233 126 C221 139 198 137 189 123 C179 137 159 138 151 122 C143 134 126 137 119 148 Z',
        'M144 94 C148 83 164 82 173 91 C161 89 153 91 144 94 Z',
        ['M162 111 C166 97 180 93 190 102', 'M203 89 C209 78 226 78 236 92', 'M236 115 C244 101 259 104 265 114', 'M120 124 C124 112 134 110 143 114', 'M268 130 C275 131 281 128 284 124'],
    ),
    'sweptBack': (
        'M123 186 C110 158 121 124 128 111 C145 83 153 72 175 64 L169 74 C189 52 223 51 240 58 L230 65 C249 60 271 70 279 82 L267 80 C285 91 291 113 286 134 C284 157 274 179 262 193 L257 182 C263 169 267 147 265 135 C260 117 246 105 231 101 C210 95 190 106 170 110 C148 115 136 135 135 157 L140 188 L136 200 C130 197 126 192 123 186 Z',
        'M123 186 C116 168 121 147 130 132 C140 119 158 111 170 110 C154 118 141 131 136 151 C132 169 139 180 140 188 L136 200 Z',
        'M142 113 C168 79 210 66 245 70 C213 75 192 83 174 96 C164 102 154 105 142 113 Z',
        ['M138 122 C161 103 202 91 235 91 C261 91 280 111 280 132', 'M162 87 C183 72 210 63 233 65', 'M205 87 C230 78 255 83 270 98'],
    ),
    'bob': (
        'M112 204 C105 177 106 139 116 113 C131 72 164 56 193 61 C225 47 264 67 281 94 C294 115 302 163 294 202 C289 229 272 247 257 253 C265 231 266 213 261 190 C269 167 266 149 263 139 C248 151 218 158 196 151 C179 147 166 138 156 126 C151 141 147 151 144 167 C140 190 148 221 149 245 C130 240 119 227 112 204 Z',
        'M121 210 C116 171 126 131 147 109 C141 132 139 157 141 180 C141 204 150 227 149 245 C137 242 127 231 121 210 Z',
        'M153 93 C175 71 227 64 262 94 C242 83 226 83 211 84 C186 84 166 90 153 93 Z',
        ['M157 118 C176 126 206 148 240 142', 'M171 107 C202 118 229 133 254 126', 'M280 111 C294 151 292 201 270 229', 'M124 147 C120 179 126 207 137 226'],
    ),
    'waves': (
        'M124 175 C109 144 115 111 130 88 C149 62 175 54 196 67 C221 49 271 68 286 96 C304 129 284 174 281 189 C275 212 288 224 284 248 C279 274 258 296 266 331 C249 327 241 308 247 288 C251 268 261 254 252 232 C246 216 252 200 259 184 C270 160 266 137 257 119 C244 141 222 144 201 135 C183 129 173 120 170 111 C161 129 147 137 138 151 C131 168 138 185 145 200 C153 223 139 242 145 263 C153 275 162 287 157 309 C146 305 134 295 129 281 C120 263 125 247 130 226 C136 208 127 189 124 175 Z',
        'M133 151 C127 173 136 184 145 201 C154 226 139 242 145 263 C150 277 160 284 157 309 C151 307 146 304 143 301 C149 288 133 276 133 260 C129 237 145 220 136 204 C129 187 120 166 133 151 Z',
        'M171 98 C180 81 192 74 204 77 C216 70 246 77 269 98 C247 91 226 84 208 89 C197 87 184 91 171 98 Z',
        ['M171 111 C149 118 130 145 127 163', 'M205 85 C215 111 244 119 260 112', 'M277 128 C281 152 267 185 264 206 C261 228 278 237 268 267', 'M140 202 C145 220 133 236 132 253'],
    ),
    'lowPony': (
        'M123 184 C108 144 118 107 137 86 C155 65 185 60 206 66 C232 67 262 77 275 97 C292 117 284 152 269 183 L259 198 L255 187 C260 165 273 143 263 123 C257 116 249 111 242 108 C233 124 213 141 189 144 C167 150 145 145 138 158 C135 167 135 179 141 188 L136 201 C130 195 125 190 123 184 Z',
        'M125 185 C116 158 130 132 147 123 C165 119 192 119 215 107 C197 127 175 134 154 140 C143 145 136 151 136 167 C135 176 139 184 141 188 L136 201 Z',
        'M147 99 C178 73 218 71 252 92 C225 84 193 83 173 92 Z',
        ['M146 126 C171 113 224 111 242 92', 'M195 96 C221 86 251 90 270 116', 'M264 118 C283 143 266 172 262 184'],
    ),
    'twinBuns': (
        'M128 182 C114 157 116 131 125 109 C118 110 104 102 102 86 C97 67 109 51 125 47 C146 41 161 53 165 70 C185 61 211 57 238 66 C246 46 267 42 281 50 C303 52 312 73 303 91 C298 104 290 109 277 110 C288 137 279 164 266 191 C263 195 257 196 254 201 C261 182 267 160 260 144 C247 145 224 139 210 128 L213 145 C199 145 183 140 171 127 L173 146 C166 149 153 149 145 144 C137 155 136 173 141 185 C145 196 145 207 142 215 C134 210 129 197 128 182 Z',
        'M108 73 C106 85 113 97 124 101 L130 111 C116 111 104 101 102 87 C100 78 102 72 105 65 Z',
        'M252 63 C264 49 281 52 292 62 C272 56 264 62 252 63 Z',
        ['M112 78 C115 59 135 53 149 66', 'M107 90 C117 98 134 91 147 79', 'M252 83 C261 65 283 64 296 78', 'M270 89 C285 91 295 86 302 77', 'M159 104 C177 77 224 70 255 91', 'M197 101 C212 123 242 132 260 130'],
    ),
}

REAR = {
    'bob': 'M115 104 C142 72 240 63 277 105 C290 146 280 181 290 211 C288 232 272 254 254 261 C224 269 181 260 151 255 C128 250 113 238 107 211 C112 172 103 143 115 104 Z',
    'waves': 'M132 106 C160 66 233 59 276 107 C303 143 288 200 296 236 C312 273 291 300 313 338 C322 355 321 379 303 391 C305 377 298 367 290 357 C283 378 266 388 245 385 C251 375 230 369 227 344 L169 363 C161 387 136 398 111 391 C115 387 113 376 112 369 C101 383 83 387 75 378 C93 373 84 342 96 324 C111 305 102 282 110 259 C117 239 105 211 116 188 C128 158 111 138 132 106 Z',
    'lowPony': 'M257 178 C277 163 299 171 307 193 C323 224 303 248 315 275 C324 294 335 310 326 331 C314 316 295 316 280 299 C260 279 277 258 271 237 C269 217 249 208 257 178 Z',
}


def build_hair():
    for cast, (base, shade, shine, ink) in CASTS.items():
        original_dir = ASSETS if cast == 'brunet' else ASSETS / cast
        original = Image.open(original_dir / 'neutral.png').convert('RGBA')
        # New hair covers the temples. This small painted forehead fills the
        # gap left when the baked-in AVD bangs are clipped away.
        skin = original.getpixel((195, 174))
        for name, (silhouette, shadow, highlight, strands) in HAIR.items():
            if name in REAR:
                back = art()
                shape(back, REAR[name], shade, ink, 1.35)
                if name != 'bob':
                    stroke(back, 'M275 189 C286 221 279 243 292 268 C305 292 297 315 311 337', base, 1.75)
                if name == 'waves':
                    stroke(back, 'M117 201 C110 229 123 254 112 279 C103 301 113 322 98 352', base, 2)
                    stroke(back, 'M275 253 C292 281 274 305 290 333 C296 347 300 359 302 372', base, 1.45)
                if name == 'lowPony':
                    shape(back, 'M261 179 C266 172 275 172 281 176 L284 189 C272 188 265 191 260 197 Z', '#506f62', ink)
                save(back, f'wardrobe_back_{cast}_{name}')
            front = art()
            shape(front, 'M133 142 C135 112 162 81 191 79 C231 76 265 104 270 144 L273 177 L261 179 L246 179 L228 175 L208 173 L195 176 L174 172 L160 158 L152 150 L145 156 L139 172 L140 186 L131 194 Z', skin)
            hair_mask = Image.new('L', SHEET)
            shape(hair_mask, silhouette, 255)
            hair_color = art()
            true_base = Image.new('RGB', (1, 1), base)
            true_shade = Image.new('RGB', (1, 1), shade)
            true_shine = Image.new('RGB', (1, 1), shine)
            brush = ImageDraw.Draw(hair_color)
            for y in range(37 * SCALE, 333 * SCALE):
                height = y / SCALE
                highlight_mix = max(0, 1 - abs(height - 92) / 57) * .16
                shadow_mix = min(.32, max(0., (height - 105) / 205))
                color = Image.blend(Image.blend(true_base, true_shine, highlight_mix),
                                    true_shade, shadow_mix).getpixel((0, 0))
                brush.line((0, y, SHEET[0], y), fill=color)
            front.paste(hair_color, mask=hair_mask)
            stroke(front, silhouette, ink, 1.35)
            shape(front, shadow, shade)
            if name == 'twinBuns':
                shape(front, 'M157 79 C179 68 212 67 234 72 C213 75 189 76 171 87 Z', shine)
            shape(front, highlight, shine)
            for strand in strands:
                stroke(front, strand, shade, 1.45)
            for strand in strands[:2]:
                points = path(strand)
                ImageDraw.Draw(front).line([(x+2, y-4) for x, y in points[2:-2]],
                                           fill=shine, width=2)
            save(front, f'wardrobe_hair_{cast}_{name}')


COATS = {
    'varsity': ('#354951', '#b5a38d', '#28383c', '#ddd2ba'),
    'denim': ('#5a7b97', '#6486a0', '#354e66', '#93a9b8'),
    'cardigan': ('#95776d', '#95776d', '#5f4946', '#c4a398'),
    'labCoat': ('#e6e1d7', '#ddd8cc', '#8c9093', '#f8f3e8'),
    'windbreaker': ('#567b70', '#365b62', '#243d44', '#9db0a1'),
}
COAT_SHIRT = 'M166 285 C161 316 159 359 164 396 C176 467 183 495 177 544 L174 645 L101 665 L97 687 L337 692 L329 657 L255 646 C255 604 250 535 248 485 C252 451 257 407 257 363 C257 323 252 296 247 284 L237 271 L179 269 Z'


def build_coats():
    template = Image.open(ASSETS / 'hoodie_sterillo.png').convert('RGBA')
    mask = template.getchannel('A')
    shirt = Image.new('L', SHEET)
    shape(shirt, COAT_SHIRT, 255)
    mask = ImageChops.subtract(mask, flattened(shirt.convert('RGBA')).convert('L'))
    # Exclude jeans. The coat adds to the player's chosen shirt and scarf.
    ImageDraw.Draw(mask).rectangle((0, 685, 420, 720), fill=0)
    # Keep the original drape, with subtler shaded folds under the new seams.
    source = template.convert('L')
    for name, (body, sleeves, seam, highlight) in COATS.items():
        layer = art()
        shape(layer, 'M0 0 L420 0 L420 720 L0 720 Z', body)
        shape(layer, 'M0 0 L125 0 L125 289 C110 313 110 347 103 382 C97 420 100 477 94 519 L111 720 L0 720 Z', sleeves)
        shape(layer, 'M420 0 L298 0 L293 291 C308 313 323 352 330 365 C339 413 334 449 334 489 L320 720 L420 720 Z', sleeves)
        coat = flattened(layer)
        pixels = coat.load()
        for y in range(270, 685):
            for x in range(35, 368):
                shade = source.getpixel((x, y))
                rgb = pixels[x, y][:3]
                factor = .79 + .31 * shade / 255
                pixels[x, y] = (*[round(v*factor) for v in rgb], 255)
        details = art()
        # Shape-specific collar, chest seams, and fasteners.
        if name == 'varsity':
            shape(details, 'M146 293 L174 277 C163 301 163 329 166 350 L153 346 C146 325 143 310 146 293 Z', seam)
            shape(details, 'M238 275 L260 285 C270 307 268 330 265 350 L253 353 C257 324 251 298 238 275 Z', seam)
            for offset in (3, 7):
                stroke(details, f'M{150+offset} 292 C{146+offset} 315 {150+offset} 333 {154+offset} 345', highlight, 1.1)
                stroke(details, f'M{248+offset} 285 C{257+offset} 308 {257+offset} 330 {253+offset} 350', highlight, 1.1)
            shape(details, 'M278 342 L291 342 L291 362 L278 362 Z', highlight, seam)
            stroke(details, 'M281 347 L288 347 L282 355 L288 355', seam, 1)
        elif name == 'denim':
            shape(details, 'M174 277 L155 287 L142 322 L160 319 L166 333 L177 293 Z', sleeves, seam)
            shape(details, 'M237 275 L264 288 L278 319 L262 318 L252 332 L239 297 Z', sleeves, seam)
            stroke(details, 'M91 325 L143 336 L161 332', seam, 1.7)
            stroke(details, 'M261 333 L279 337 L325 320', seam, 1.7)
            for x in (124, 277):
                shape(details, f'M{x} 349 L{x+22} 347 L{x+22} 370 L{x+11} 376 L{x} 372 Z', body, seam)
                shape(details, f'M{x} 349 L{x+22} 347 L{x+22} 353 L{x+11} 359 L{x} 355 Z', sleeves, seam)
                ellipse(details, (x+10, 352, x+13, 355), '#d7c7a2')
        elif name == 'cardigan':
            shape(details, 'M175 277 C160 300 151 343 160 388 L172 388 C165 353 164 318 181 280 Z', seam)
            shape(details, 'M236 275 C258 299 267 341 257 398 L246 395 C252 366 255 316 230 279 Z', seam)
            stroke(details, 'M163 296 C154 333 157 357 163 381', highlight, 1.3)
            stroke(details, 'M246 289 C259 315 258 347 254 379', highlight, 1.3)
            for y, x in ((335, 160), (354, 161), (373, 164)):
                ellipse(details, (x, y, x+5, y+5), '#e2c9b4', seam)
        elif name == 'labCoat':
            shape(details, 'M175 275 L148 286 L137 319 L151 328 L146 340 L164 373 L157 335 L176 295 Z', highlight, seam)
            shape(details, 'M237 275 L268 286 L281 318 L267 331 L270 341 L253 372 L259 334 L238 295 Z', highlight, seam)
            shape(details, 'M279 344 L307 342 L306 369 L295 375 L280 372 Z', body, seam)
            stroke(details, 'M281 348 L305 346', highlight, 1.35)
            stroke(details, 'M286 347 L284 338', '#496d80', 2.1)
        else:
            shape(details, 'M84 331 L146 350 L157 370 L78 351 Z', highlight, seam)
            shape(details, 'M267 354 L327 329 L337 347 L264 371 Z', highlight, seam)
            shape(details, 'M174 279 L151 292 L156 334 L164 343 L178 292 Z', seam, '#293c43')
            shape(details, 'M236 275 L262 290 L264 330 L253 343 L237 289 Z', seam, '#293c43')
            stroke(details, 'M162 344 L163 369 L164 378', highlight, 1.5)
            ellipse(details, (159, 345, 163, 351), highlight)
        coat.alpha_composite(flattened(details))
        # Collars and lapels may extend slightly into the open shirt.
        coat.putalpha(ImageChops.lighter(mask, flattened(details).getchannel('A')))
        coat.save(ASSETS / f'wardrobe_coat_{name}.png', optimize=True)


def build_faces():
    for cast in CASTS:
        directory = ASSETS if cast == 'brunet' else ASSETS / cast
        for name, source in {
            'triumphant': 'happylaugh', 'focused': 'smile', 'refreshed': 'happy',
            'tired': 'relieved', 'dismayed': 'sad', 'moved': 'blushsmile',
        }.items():
            source_file = directory / f'{source}.png'
            if not source_file.exists():
                source_file = directory / 'happy.png'
            original = Image.open(source_file).convert('RGBA')
            skin = original.getpixel((183, 216))
            lip = original.getpixel((200, 243))
            shadow = Image.blend(Image.new('RGB', (1, 1), skin[:3]),
                                 Image.new('RGB', (1, 1), '#a45d59'), .34).getpixel((0, 0))
            ink = '#3e2826' if cast != 'black' and cast != 'tan' else '#211716'
            face = art()
            if name == 'triumphant':
                for x, y in ((146, 196), (249, 197)):
                    shape(face, f'M{x} {y-4} L{x+2} {y} L{x+5} {y+2} L{x+2} {y+3} L{x} {y+7} L{x-2} {y+3} L{x-5} {y+2} L{x-2} {y} Z',
                          '#fff1b7', '#c59058', .65)
                # The original laugh provides the teeth and open mouth shading.
                stroke(face, 'M152 206 L156 203', shadow, .85)
                stroke(face, 'M245 206 L241 203', shadow, .85)
            elif name == 'focused':
                shape(face, 'M187 219 L218 220 L219 239 L187 239 Z', skin)
                stroke(face, 'M193 231 C202 232 208 231 214 228', ink, 1.05)
                stroke(face, 'M200 235 L210 234', shadow, .72)
                stroke(face, 'M151 174 C155 166 169 165 182 172', ink, 1.35)
                stroke(face, 'M216 170 C230 162 246 166 250 173', ink, 1.25)
            elif name == 'refreshed':
                ellipse(face, (185, 219, 223, 241), lip)
                shape(face, 'M192 224 C201 232 208 232 216 222 C214 236 199 241 192 224 Z', '#7c443f', ink)
                shape(face, 'M196 228 C204 232 209 229 213 227 C211 234 202 237 196 228 Z', '#c48077')
                stroke(face, 'M155 195 C159 197 168 196 174 193', shadow, 1.05)
                stroke(face, 'M221 192 C228 196 235 196 242 193', shadow, 1.05)
            elif name == 'tired':
                ellipse(face, (186, 220, 223, 240), skin)
                shape(face, 'M148 180 C156 171 175 171 184 180 C177 178 161 178 152 184 Z', skin)
                shape(face, 'M211 178 C220 169 240 169 252 177 C242 178 227 175 215 181 Z', skin)
                stroke(face, 'M151 183 C159 176 175 176 182 180', ink, 1.35)
                stroke(face, 'M214 180 C223 175 241 175 249 178', ink, 1.35)
                shape(face, 'M193 230 C199 225 209 225 215 230 C211 234 198 236 193 230 Z', '#955f58', ink, .85)
                stroke(face, 'M157 198 C163 201 172 202 179 198', shadow, 1.2)
                stroke(face, 'M218 198 C226 201 234 201 241 197', shadow, 1.2)
                stroke(face, 'M161 202 L173 204', shadow, .85)
                stroke(face, 'M223 204 L236 202', shadow, .85)
            elif name == 'dismayed':
                ellipse(face, (185, 219, 223, 242), skin)
                shape(face, 'M195 233 C198 226 210 221 214 228 C215 232 213 234 210 233 C205 231 200 234 195 233 Z', '#784d52', ink, .9)
                stroke(face, 'M149 195 C154 199 162 200 167 199', shadow, 1.15)
                stroke(face, 'M233 198 C240 199 246 197 250 193', shadow, 1.2)
            else:
                for x, y in ((151, 195), (247, 193)):
                    shape(face, f'M{x} {y} C{x-3} {y+5} {x-4} {y+10} {x} {y+12} C{x+4} {y+11} {x+3} {y+5} {x} {y} Z', '#98c3d0', '#666c75', .65)
                    stroke(face, f'M{x} {y+4} C{x-1} {y+6} {x-2} {y+8} {x-1} {y+9}', '#e8f8f7', 1)
            original.alpha_composite(flattened(face))
            original.save(directory / f'reaction_{name}.png', optimize=True)


if __name__ == '__main__':
    build_hair()
    build_coats()
    build_faces()
