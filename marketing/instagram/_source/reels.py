import sys
from comp import *
OUTD = '/home/claude/pm/out'; os.makedirs(OUTD, exist_ok=True)
HOOK_Y = 272; BELOW_Y = 1600

def end_card(r, secs=3.0, cta='end_cta'):
    t0 = r.card(secs, 'end_bg')
    r.ov('end_icon', 540, 560, t0 + 0.0, t0 + secs, fadeout=False, sfx='tap')
    r.ov('end_title', 540, 830, t0 + 0.15, t0 + secs, fadeout=False)
    r.ov('end_tag', 540, 945, t0 + 0.3, t0 + secs, fadeout=False)
    r.ov('end_chips', 540, 1070, t0 + 0.45, t0 + secs, fadeout=False)
    r.ov(cta, 540, 1260, t0 + 0.65, t0 + secs, fadeout=False, pulse=True, sfx='tap')
    r.ov('end_handle', 540, 1440, t0 + 0.8, t0 + secs, fadeout=False)

def evf(clip, typ, nth=0, **kw):
    es = [e for e in ev(clip)['events'] if e['type'] == typ and all(e.get(k) == v for k, v in kw.items())]
    return es[nth]['frame']

def r1():
    c = 'w12'; r = Reel('r1'); e = ev(c)
    roll1, fail1, tweak = evf(c, 'roll'), evf(c, 'fail'), evf(c, 'tweak')
    roll2, win = evf(c, 'roll', 1), evf(c, 'win'); end = e['frames']
    t = r.seg(c, 0, roll1)                       # 2.5 s planning
    r.ov('r1_hook1', 540, HOOK_Y, 0.05, 6.1)
    for k, n in enumerate(['n3', 'n2', 'n1']):
        r.ov(n, 540, BELOW_Y, 0.45 + k * 0.68, 0.45 + (k + 1) * 0.68 - 0.02, sfx='tap')
    tr = r.seg(c, roll1, fail1 + 38)             # run -> miss
    tf = tr + (fail1 - roll1) / FPS
    r.ov('r1_nope', 540, BELOW_Y, tf, r.t + 0.05)
    tt = r.seg(c, tweak + 6, roll2)              # tweak: select + rotate fan
    sel = tt + (evf(c, 'tap', 0, kind='select', gadget='fan') - tweak - 6) / FPS if False else tt
    r.ov('r1_hook2', 540, HOOK_Y, tt, r.t + 1.2)
    tw = r.seg(c, roll2, end)                    # run -> win
    twin = tw + (win - roll2) / FPS
    r.ov('r1_win', 540, BELOW_Y, twin, r.t)
    r.ov('r1_hook3', 540, HOOK_Y, twin, r.t)
    end_card(r, 3.0)
    return r

if __name__ == '__main__':
    for name in sys.argv[1:]:
        r = globals()[name]()
        print(name, 'duration', round(len(r.items) / FPS, 2))
        r.render(f'{OUTD}/{name}.mp4')
