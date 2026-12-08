from PIL import Image

for look, f in (('f04', 'e'), ('m03', 'a')):
    im = Image.open(f'assets/ui/wataokiba/result/{look}-{f}.png').convert('RGBA')
    w, h = im.size
    px = im.load()
    # Find sclera (bright white inside face) and dark iris pixels in face box (x=215..365, y=95..220)
    # Specifically detect white sclera pixels surrounded by skin/iris to pinpoint exact eye centers!
    white_pts = []
    for y in range(100, 215):
        for x in range(215, 365):
            r, g, b, a = px[x, y]
            if a > 220 and r > 240 and g > 235 and b > 235:
                white_pts.append((x, y))
    left = [p for p in white_pts if p[0] < 288]
    right = [p for p in white_pts if p[0] >= 288]
    def stats(pts):
        if not pts: return (0, 0, 0, 0)
        xs = [p[0] for p in pts]
        ys = [p[1] for p in pts]
        return (sum(xs)/len(xs), sum(ys)/len(ys), max(xs)-min(xs), max(ys)-min(ys))
    print(look, f'{w}x{h}', 'L(cx,cy,bw,bh)=', stats(left), 'R(cx,cy,bw,bh)=', stats(right))
