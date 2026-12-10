from reels import *
import reels

def ui_cards(clip):
    f, w = evf(clip, 'fail'), evf(clip, 'win')
    make_ui_png(clip, f + 12, 719, 773, f'{clip}_failcard')
    make_ui_png(clip, w + 12, 682, 737, f'{clip}_wincard')

def r1():
    c = 'w12'; ui_cards(c); r = Reel('r1'); e = ev(c)
    roll1, fail1, tweak = evf(c, 'roll'), evf(c, 'fail'), evf(c, 'tweak')
    roll2, win = evf(c, 'roll', 1), evf(c, 'win'); end = e['frames']
    r.seg(c, 0, roll1)
    r.ov('r1_hook1', 540, HOOK_Y, 0.05, 6.1)
    for k, n in enumerate(['n3', 'n2', 'n1']):
        r.ov(n, 540, BELOW_Y, 0.45 + k * 0.68, 0.45 + (k + 1) * 0.68 - 0.02, sfx='tap')
    tr = r.seg(c, roll1, fail1 + 40)
    r.ov(f'{c}_failcard', 540, BELOW_Y, tr + (fail1 - roll1) / FPS, r.t + 0.05)
    tt = r.seg(c, tweak + 6, roll2)
    r.ov('r1_hook2', 540, HOOK_Y, tt, r.t + 1.2)
    tw = r.seg(c, roll2, win)
    tz = r.seg(c, win, end, z0=1.0, z1=1.045)
    r.ov(f'{c}_wincard', 540, BELOW_Y + 10, tz, r.t)
    r.ov('r1_hook3', 540, HOOK_Y, tz, r.t)
    end_card(r, 3.0)
    return r

def r2():
    c = 'c97'; ui_cards(c); r = Reel('r2'); e = ev(c)
    roll1, fail1, tweak = evf(c, 'roll'), evf(c, 'fail'), evf(c, 'tweak')
    roll2, win = evf(c, 'roll', 1), evf(c, 'win'); end = e['frames']
    ts = r.split((c, roll1 + 3), (c, roll2 + 3), 3.4, mag=(300, 180, 38))
    r.ov('r2_hook1', 540, HOOK_Y, 0.05, ts + 3.4)
    r.ov('lab_a', 270 - 150, 1150, 0.35, ts + 3.4, sfx='tap')
    r.ov('lab_b', 810 - 150, 1150, 0.7, ts + 3.4, sfx='tap')
    r.ov('r2_q', 540, 1580, 1.1, ts + 3.4, pulse=True)
    ta = r.seg(c, 30, fail1 + 40)
    r.ov('r2_hooka', 540, HOOK_Y, ta, r.t)
    r.ov('lab_a', 175, 470, ta, r.t, scale=0.8)
    r.ov(f'{c}_failcard', 540, BELOW_Y, ta + (fail1 - 30) / FPS, r.t + 0.05)
    tb = r.seg(c, tweak + 6, win)
    r.ov('r2_hookb', 540, HOOK_Y, tb, r.t)
    r.ov('lab_b', 175, 470, tb + (evf(c, 'tap', 0, kind='rotate') - tweak - 6) / FPS, r.t + 2.3, scale=0.8)
    tz = r.seg(c, win, end, z0=1.0, z1=1.045)
    r.ov(f'{c}_wincard', 540, BELOW_Y + 10, tz, r.t)
    r.ov('r2_hookend', 540, HOOK_Y, tz, r.t)
    end_card(r, 3.0)
    return r

if __name__ == '__main__':
    import sys
    for name in sys.argv[1:]:
        r = globals()[name](); print(name, 'duration', round(len(r.items) / FPS, 2)); r.render(f'{OUTD}/{name}.mp4')
