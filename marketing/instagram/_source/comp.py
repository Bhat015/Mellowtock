"""Reel compositor: real captured game frames + overlays + audio -> 1080x1920 MP4."""
import cv2, numpy as np, json, os, subprocess, math
from PIL import Image

W, H, FPS = 1080, 1920, 30
CLIPS = '/home/claude/pm/clips'
OV = '/home/claude/pm/edit/ov'
AUD = '/mnt/user-data/uploads/Mellowtock/games/pocket_mayhem/build/web/assets/assets/audio'
FR = 3  # capture device pixel ratio
# board region in viewport logical px
BX0, BY0, BX1, BY1 = 14, 102, 376, 573
S = 2.3  # logical -> canvas
BW, BH = round((BX1 - BX0) * S), round((BY1 - BY0) * S)
BXC, BYC = (W - BW) // 2, 410

_ev = {}
def ev(clip):
    if clip not in _ev:
        d = json.load(open(f'{CLIPS}/{clip}/events.json'))
        es = d['events']; si = next((i for i, e in enumerate(es) if e['type'] == 'start'), 0)
        d['events'] = es[si:]; _ev[clip] = d
    return _ev[clip]

def frame(clip, i):
    return cv2.imread(f'{CLIPS}/{clip}/{i:05d}.jpg')

def rounded_mask(w, h, r):
    m = np.zeros((h, w), np.uint8)
    cv2.rectangle(m, (r, 0), (w - r, h), 255, -1); cv2.rectangle(m, (0, r), (w, h - r), 255, -1)
    for cx, cy in [(r, r), (w - r, r), (r, h - r), (w - r, h - r)]:
        cv2.circle(m, (cx, cy), r, 255, -1, cv2.LINE_AA)
    return m

def make_bg():
    bg = np.zeros((H, W, 3), np.uint8); bg[:] = (232, 242, 247)[::-1] and (235, 244, 247)
    # warm paper base with soft radial light (BGR)
    yy, xx = np.mgrid[0:H, 0:W]
    d = np.sqrt(((xx - W / 2) / W) ** 2 + ((yy - H * 0.45) / H) ** 2)
    base = np.array([239, 247, 247], np.float32)  # BGR of #f7f7ef
    edge = np.array([214, 230, 226], np.float32)  # BGR soft mint edge
    t = np.clip(d * 1.6, 0, 1)[..., None]
    bg = (base * (1 - t) + edge * t).astype(np.uint8)
    return bg

BG = make_bg()
_masks = {}
def board_layer(img, z=1.0):
    w, h = round(BW * z), round(BH * z)
    key = (w, h)
    if key not in _masks:
        m = rounded_mask(w + 24, h + 24, 52)
        sh = np.zeros((h + 140, w + 140), np.uint8)
        sh[70:70 + h + 24, 70:70 + w + 24] = m
        sh = cv2.GaussianBlur(sh, (0, 0), 22)
        _masks[key] = (m, rounded_mask(w, h, 40), sh)
    return _masks[key]

OFFS = {'t24': 24}
def put_board(canvas, img, z=1.0, cx=None, cy=None, scale_override=None, off=0):
    """img: full captured frame. Draw cropped board centred at (cx,cy)."""
    w, h = round(BW * z), round(BH * z)
    if cx is None: cx = W // 2
    if cy is None: cy = BYC + BH // 2
    crop = img[(BY0 + off) * FR:(BY1 + off) * FR, BX0 * FR:BX1 * FR]
    crop = cv2.resize(crop, (w, h), interpolation=cv2.INTER_AREA)
    frame_m, m, sh = board_layer(img, z)
    x0, y0 = cx - w // 2, cy - h // 2
    # shadow
    sx0, sy0 = x0 - 12 - 70, y0 - 12 - 70 + 18
    blend_alpha(canvas, np.zeros((sh.shape[0], sh.shape[1], 3), np.uint8), (sh * 0.22).astype(np.uint8), sx0, sy0)
    # white frame
    white = np.full((h + 24, w + 24, 3), (248, 254, 255), np.uint8)
    blend_alpha(canvas, white, frame_m, x0 - 12, y0 - 12)
    blend_alpha(canvas, crop, m, x0, y0)
    return x0, y0, w, h

def blend_alpha(canvas, img, alpha, x, y):
    h, w = alpha.shape[:2]
    X0, Y0, X1, Y1 = max(x, 0), max(y, 0), min(x + w, W), min(y + h, H)
    if X1 <= X0 or Y1 <= Y0: return
    sub = canvas[Y0:Y1, X0:X1]
    a = alpha[Y0 - y:Y1 - y, X0 - x:X1 - x].astype(np.uint16)[..., None]
    src = img[Y0 - y:Y1 - y, X0 - x:X1 - x].astype(np.uint16)
    sub[:] = ((src * a + sub.astype(np.uint16) * (255 - a)) // 255).astype(np.uint8)

_png = {}
def png(name):
    if name not in _png:
        im = cv2.imread(f'{OV}/{name}.png', cv2.IMREAD_UNCHANGED)
        if im.shape[2] == 3: im = np.dstack([im, np.full(im.shape[:2], 255, np.uint8)])
        _png[name] = im
    return _png[name]

def ease_out_back(t):
    c1 = 1.70158; c3 = c1 + 1
    return 1 + c3 * (t - 1) ** 3 + c1 * (t - 1) ** 2

def draw_overlay(canvas, o, t):
    """o: dict(name, x (centre), y (centre), t0, t1, anim)"""
    t0, t1 = o['t0'], o['t1']
    if t < t0 or t > t1: return
    im = png(o['name'])
    a_in = min(1, (t - t0) / 0.22) if o.get('anim', 'pop') != 'none' else 1
    a_out = min(1, (t1 - t) / 0.15) if o.get('fadeout', True) else 1
    alpha = max(0, min(a_in, a_out))
    sc = o.get('scale', 1.0)
    if o.get('anim', 'pop') == 'pop':
        sc *= 0.6 + 0.4 * ease_out_back(min(1, (t - t0) / 0.3))
    dy = 0
    if o.get('anim') == 'slide':
        dy = (1 - ease_out_back(min(1, (t - t0) / 0.35))) * 60
    if o.get('pulse'):
        sc *= 1 + 0.03 * math.sin((t - t0) * 6)
    h, w = im.shape[:2]
    nw, nh = max(1, round(w * sc)), max(1, round(h * sc))
    imr = cv2.resize(im, (nw, nh), interpolation=cv2.INTER_AREA if sc < 1 else cv2.INTER_LINEAR)
    al = (imr[..., 3].astype(np.float32) * alpha).astype(np.uint8)
    blend_alpha(canvas, imr[..., :3], al, round(o['x'] - nw / 2), round(o['y'] - nh / 2 + dy))

def draw_ripple(canvas, x, y, age):
    if age < 0 or age > 0.5: return
    p = age / 0.5
    r = int(22 + 70 * p)
    ov = canvas.copy()
    cv2.circle(ov, (int(x), int(y)), r, (255, 255, 255), -1, cv2.LINE_AA)
    cv2.circle(ov, (int(x), int(y)), r, (61, 72, 35), 6, cv2.LINE_AA)
    a = 0.55 * (1 - p)
    cv2.addWeighted(ov, a, canvas, 1 - a, 0, canvas)
    if age < 0.25:  # fingertip dot
        ov = canvas.copy(); cv2.circle(ov, (int(x), int(y)), 26, (61, 72, 35), -1, cv2.LINE_AA)
        cv2.addWeighted(ov, 0.35 * (1 - age / 0.25), canvas, 1 - 0.35 * (1 - age / 0.25), 0, canvas)

def world_to_canvas(wx, wy, bx, by, z=1.0):
    lx = 13.7 + 0.904 * wx; ly = 101.6 + 0.906 * wy
    return bx + (lx - BX0) * S * z, by + (ly - BY0) * S * z

def crop_ui(img, ly0, ly1, lx0=18, lx1=372, scale=S):
    c = img[int(ly0 * FR):int(ly1 * FR), int(lx0 * FR):int(lx1 * FR)]
    return cv2.resize(c, (round((lx1 - lx0) * scale), round((ly1 - ly0) * scale)), interpolation=cv2.INTER_AREA)

class Reel:
    def __init__(self, name):
        self.name = name; self.items = []  # per output frame: (kind, data)
        self.overlays = []; self.sfx = []; self.ripples = []; self.uipops = []
    @property
    def t(self): return len(self.items) / FPS
    def seg(self, clip, f0, f1, speed=1.0, z0=1.0, z1=1.0, ripples=True, sfx=True):
        """Play clip frames f0..f1 (inclusive start, exclusive end) at speed."""
        e = ev(clip); n = max(1, int(round((f1 - f0) / speed)))
        start_t = self.t
        for k in range(n):
            fi = min(f1 - 1, int(f0 + k * speed))
            z = z0 + (z1 - z0) * (k / max(1, n - 1))
            self.items.append(('board', clip, fi, z))
        # map events in range
        for x in e['events']:
            if f0 <= x['frame'] < f1:
                tt = start_t + (x['frame'] - f0) / speed / FPS
                if sfx:
                    if x['type'] == 'tap' and x.get('kind') == 'rotate': self.sfx.append(('click', tt, 0.9))
                    elif x['type'] == 'tap' and x.get('kind') in ('select', 'spot'): self.sfx.append(('tap', tt, 0.8))
                    elif x['type'] == 'roll': self.sfx.append(('launch', tt, 1.0))
                    elif x['type'] == 'win': self.sfx.append(('win', tt, 1.0))
                    elif x['type'] == 'fail': self.sfx.append(('miss', tt, 1.0))
                if ripples and x['type'] == 'tap' and 'wx' in x:
                    self.ripples.append((tt, clip, x['wx'], x['wy']))
                if ripples and x['type'] == 'tap' and x['name'] == 'Let it roll':
                    self.uipops.append(('roll', tt, clip, x['frame']))
        return start_t
    def hold(self, clip, fi, secs, z=1.0):
        st = self.t
        for _ in range(int(round(secs * FPS))): self.items.append(('board', clip, fi, z))
        return st
    def card(self, secs, bgname=None):
        st = self.t
        for _ in range(int(round(secs * FPS))): self.items.append(('card', bgname))
        return st
    def split(self, a, b, secs, mag=None):
        st = self.t
        for _ in range(int(round(secs * FPS))): self.items.append(('split', a, b, mag))
        return st
    def ov(self, name, x, y, t0, t1, **kw):
        self.overlays.append(dict(name=name, x=x, y=y, t0=t0, t1=t1, **kw))
    def render(self, out, music_gain=0.55, music_offset=0.0):
        n = len(self.items); dur = n / FPS
        tmpv = out + '.v.mp4'
        p = subprocess.Popen(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'bgr24', '-s', f'{W}x{H}', '-r', str(FPS), '-i', '-',
                              '-c:v', 'libx264', '-preset', 'fast', '-crf', '17', '-pix_fmt', 'yuv420p', tmpv], stdin=subprocess.PIPE)
        cache = {}
        for i in range(len(self.items)):
            canvas = self.draw(i, cache)
            p.stdin.write(canvas.tobytes())
        p.stdin.close(); p.wait()
        self.mix_audio(out + '.a.wav', dur, music_gain, music_offset)
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', tmpv, '-i', out + '.a.wav', '-c:v', 'copy', '-af', 'loudnorm=I=-15:TP=-1.5:LRA=11', '-ar', '44100', '-c:a', 'aac', '-b:a', '192k',
                        '-movflags', '+faststart', '-shortest', out], check=True)
        os.remove(tmpv); os.remove(out + '.a.wav')

    def draw(self, i, cache):
        it = self.items[i]
        t = i / FPS
        canvas = BG.copy()
        if it[0] == 'board':
            _, clip, fi, z = it
            key = (clip, fi)
            img = cache.get(key)
            if img is None:
                img = frame(clip, fi); cache.clear(); cache[key] = img
            bx, by, bw, bh = put_board(canvas, img, z, off=OFFS.get(clip, 0))
            for (tt, rc, wx, wy) in self.ripples:
                if rc == clip and 0 <= t - tt <= 0.5:
                    x, y = world_to_canvas(wx, wy, bx, by, z); draw_ripple(canvas, x, y, t - tt)
            for (kind, tt, rc, rf) in self.uipops:
                if rc == clip and -0.35 <= t - tt <= 0.55:
                    btn = crop_ui(frame(rc, max(0, rf - 1)), 784, 830, scale=2.2)
                    a = min(1, (t - tt + 0.35) / 0.15) * min(1, (0.55 - (t - tt)) / 0.15)
                    pressed = 0 <= t - tt <= 0.18
                    s2 = 0.95 if pressed else 1.0
                    bh2, bw2 = btn.shape[:2]
                    b2 = cv2.resize(btn, (round(bw2 * s2), round(bh2 * s2)))
                    m = rounded_mask(b2.shape[1], b2.shape[0], b2.shape[0] // 2)
                    bx2 = W // 2 - b2.shape[1] // 2; by2 = by + bh + 40
                    blend_alpha(canvas, b2, (m * a).astype(np.uint8), bx2, by2)
                    if t - tt >= 0: draw_ripple(canvas, W // 2, by2 + b2.shape[0] // 2, t - tt)
        elif it[0] == 'card':
            if it[1]:
                c = png(it[1]); canvas[:] = c[..., :3]
        elif it[0] == 'split':
            (ca, fa), (cb, fb), mag = it[1], it[2], it[3]
            for (clip, fi), cx, ring in [((ca, fa), W // 4 + 4, (90, 135, 220)), ((cb, fb), 3 * W // 4 - 4, (90, 138, 94))]:
                img = frame(clip, fi)
                bx, by, bw, bh = put_board(canvas, img, 0.62, cx=cx, cy=780)
                if mag:
                    wx, wy, rl = mag
                    lx = 13.7 + 0.904 * wx; ly = 101.6 + 0.906 * wy
                    px, py, rp = int(lx * FR), int(ly * FR), int(rl * FR)
                    crop = img[py - rp:py + rp, px - rp:px + rp]
                    D = 300; crop = cv2.resize(crop, (D, D), interpolation=cv2.INTER_CUBIC)
                    m = np.zeros((D, D), np.uint8); cv2.circle(m, (D // 2, D // 2), D // 2 - 2, 255, -1, cv2.LINE_AA)
                    mx, my = cx - D // 2, by + bh + 50
                    cv2.circle(canvas, (cx, my + D // 2 + 8), D // 2 + 10, (200, 215, 210), -1, cv2.LINE_AA)
                    blend_alpha(canvas, crop, m, mx, my)
                    cv2.circle(canvas, (cx, my + D // 2), D // 2 + 4, ring, 12, cv2.LINE_AA)
                    # leader line from board fan to magnifier
                    fx, fy = world_to_canvas(wx, wy, bx, by, 0.62)
                    cv2.circle(canvas, (int(fx), int(fy)), int(rl * S * 0.62), ring, 6, cv2.LINE_AA)
        for o in self.overlays: draw_overlay(canvas, o, t)

        return canvas

    def still(self, t, path):
        cv2.imwrite(path, self.draw(int(t * FPS), {}))

    def mix_audio(self, out, dur, music_gain, music_offset):
        sr = 44100
        def load(name):
            a, _ = _read_wav(f'{AUD}/{name}.wav', sr); return a
        mix = np.zeros(int(dur * sr) + sr, np.float32)
        music = load('workshop')
        # loop music
        reps = int(math.ceil((dur + music_offset) * sr / len(music))) + 1
        mus = np.tile(music, reps)[int(music_offset * sr):int(music_offset * sr) + len(mix)]
        env = np.ones(len(mix), np.float32)
        fi, fo = int(0.4 * sr), int(1.2 * sr); L = int(dur * sr)
        env[:fi] = np.linspace(0, 1, fi); env[L - fo:L] = np.linspace(1, 0, fo); env[L:] = 0
        mix += mus * env * music_gain
        for name, tt, g in self.sfx:
            s = load(name); i = int(tt * sr)
            if i < len(mix): mix[i:i + len(s)] += s[:len(mix) - i] * g * 1.5
        for o in self.overlays:
            if o.get('sfx'):
                s = load(o['sfx']); i = int(o['t0'] * sr)
                if i < len(mix): mix[i:i + len(s)] += s[:len(mix) - i] * 0.9
        mix = mix[:L]
        peak = np.max(np.abs(mix)) or 1
        if peak > 0.95: mix *= 0.95 / peak
        import wave
        with wave.open(out, 'wb') as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr)
            w.writeframes((mix * 32767).astype(np.int16).tobytes())

_wav = {}
def _read_wav(path, sr):
    if path in _wav: return _wav[path]
    raw = subprocess.run(['ffmpeg', '-loglevel', 'error', '-i', path, '-f', 'f32le', '-ac', '1', '-ar', str(sr), '-'], capture_output=True, check=True).stdout
    a = np.frombuffer(raw, np.float32).copy(); _wav[path] = (a, sr); return _wav[path]

def make_ui_png(clip, fi, ly0, ly1, name, scale=2.2, lx0=14, lx1=376):
    """Crop a real UI band from a captured frame into a rounded card overlay."""
    img = frame(clip, fi)
    c = crop_ui(img, ly0, ly1, lx0, lx1, scale)
    h, w = c.shape[:2]; pad = 22
    out = np.zeros((h + 2 * pad + 30, w + 2 * pad + 30, 4), np.uint8)
    sh = np.zeros(out.shape[:2], np.uint8)
    sh[15 + 10:15 + 10 + h + 2 * pad, 15:15 + w + 2 * pad] = rounded_mask(w + 2 * pad, h + 2 * pad, 40)
    sh = cv2.GaussianBlur(sh, (0, 0), 10)
    out[..., 3] = (sh * 0.25).astype(np.uint8)
    m = rounded_mask(w + 2 * pad, h + 2 * pad, 40)
    bgc = img[int(ly0 * FR) + 2, int(lx0 * FR) + 2]
    card = np.zeros((h + 2 * pad, w + 2 * pad, 3), np.uint8); card[:] = bgc
    card[pad:pad + h, pad:pad + w] = c
    y0, x0 = 15, 15
    region = out[y0:y0 + h + 2 * pad, x0:x0 + w + 2 * pad]
    a = m.astype(np.float32)[..., None] / 255
    region[..., :3] = (card * a + region[..., :3] * (1 - a)).astype(np.uint8)
    region[..., 3] = np.maximum(region[..., 3], m)
    cv2.imwrite(f'{OV}/{name}.png', out)
    return name
