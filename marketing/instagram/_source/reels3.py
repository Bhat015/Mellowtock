from reels2 import *

def r3():
    c = 'f144'; r = Reel('r3'); e = ev(c); end = e['frames']
    f0 = evf(c, 'fail'); make_ui_png(c, f0 + 12, 719, 773, f'{c}_failcard')
    w = evf(c, 'win'); make_ui_png(c, w + 12, 682, 737, f'{c}_wincard')
    rolls = [x['frame'] for x in e['events'] if x['type'] == 'roll']
    fails = [x['frame'] for x in e['events'] if x['type'] == 'fail']
    tweaks = [x['frame'] for x in e['events'] if x['type'] == 'tweak']
    chips = ['r3_a1', 'r3_a2', 'r3_a3', 'r3_a4']
    r.seg(c, 15, rolls[0]); r.ov(chips[0], 540, 405, 0.1, None or 99, )
    r.overlays[-1]['t1'] = 0  # placeholder fixed below
    a_t = [0.0]
    for i in range(len(rolls)):
        if i > 0:
            a_t.append(r.seg(c, tweaks[i - 1] + 6, rolls[i], speed=2.0))
        tr = r.seg(c, rolls[i], (fails[i] + 32) if i < len(fails) else w)
        if i < len(fails):
            r.ov(f'{c}_failcard', 540, BELOW_Y, tr + (fails[i] - rolls[i]) / FPS, r.t + 0.05)
    r.overlays = [o for o in r.overlays if o['name'] != 'r3_a1']
    tz = r.seg(c, w, end, z0=1.0, z1=1.045)
    for i, t0 in enumerate(a_t):
        t1 = a_t[i + 1] if i + 1 < len(a_t) else tz
        r.ov(chips[i], 540, 418, t0 + 0.05, t1, sfx='tap' if i else None)
    r.ov('r3_hook', 540, HOOK_Y, 0.05, tz)
    r.ov(f'{c}_wincard', 540, BELOW_Y + 10, tz, r.t)
    r.ov('r3_final', 540, HOOK_Y, tz, r.t)
    end_card(r, 3.0)
    return r

TOUR = [('t24', 1), ('t48', 2), ('t72', 3), ('t96', 4), ('t120', 5), ('f144', 6)]
def tour_seg(r, clip, wi, run_speed=1.35, lead=10, tail=36, chip='w'):
    roll = evf(clip, 'roll', -1 if clip == 'f144' else 0) if clip != 'f144' else [x['frame'] for x in ev(clip)['events'] if x['type'] == 'roll'][-1]
    win = evf(clip, 'win')
    t0 = r.seg(clip, roll - lead, roll)
    r.seg(clip, roll, win - 12, speed=run_speed)
    r.seg(clip, win - 12, win)
    r.seg(clip, win, min(win + tail, ev(clip)['frames']), z0=1.0, z1=1.03)
    return t0, r.t

def r4():
    r = Reel('r4')
    spans = []
    for clip, wi in TOUR:
        spans.append((wi,) + tour_seg(r, clip, wi))
    for wi, t0, t1 in spans:
        if wi == 1:
            r.ov('r4_hook', 540, HOOK_Y, 0.05, 1.9)
            r.ov('w1', 540, HOOK_Y, 1.9, t1)
        else:
            r.ov(f'w{wi}', 540, HOOK_Y, t0 + 0.02, t1, sfx='tap')
    r.ov('r4_end', 540, BELOW_Y + 40, spans[-1][1] + (spans[-1][2] - spans[-1][1]) * 0.55, spans[-1][2])
    end_card(r, 3.0)
    return r

def ad():
    r = Reel('ad'); c = 'c97'
    tweak, roll2, win, end = evf(c, 'tweak'), evf(c, 'roll', 1), evf(c, 'win'), ev(c)['frames']
    t0 = r.seg(c, tweak + 2, roll2)
    r.ov('ad_hook1', 540, HOOK_Y, 0.02, r.t + 0.5, anim='none')
    tr = r.seg(c, roll2, win)
    r.ov('ad_hook2', 540, HOOK_Y, tr + 0.5, r.t)
    tz = r.seg(c, win, win + 30, z0=1.0, z1=1.04)
    r.ov(f'{c}_wincard', 540, BELOW_Y + 10, tz, r.t)
    m0 = r.t
    for clip, wi in [('t48', 2), ('t96', 4), ('t120', 5), ('f144', 6)]:
        rolls = [x['frame'] for x in ev(clip)['events'] if x['type'] == 'roll']
        w = evf(clip, 'win')
        s0 = r.seg(clip, max(rolls[-1], w - 50), w, speed=1.0)
        r.seg(clip, w, w + 16)
        r.ov(f'wc{wi}', 540, BELOW_Y - 30, s0, r.t)
    r.ov('ad_hook3', 540, HOOK_Y, m0, m0 + (r.t - m0) / 2)
    r.ov('ad_hook4', 540, HOOK_Y, m0 + (r.t - m0) / 2, r.t)
    end_card(r, 3.2)
    return r

if __name__ == '__main__':
    import sys
    for name in sys.argv[1:]:
        r = globals()[name](); print(name, 'duration', round(len(r.items) / FPS, 2)); r.render(f'{OUTD}/{name}.mp4')
