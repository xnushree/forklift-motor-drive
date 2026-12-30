"""Draw results/forklift.gif from the nominal-load simulation data."""
import csv
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.animation import FuncAnimation, PillowWriter
from mpl_toolkits.mplot3d.art3d import Poly3DCollection

D = np.array([[float(v) for v in r.values()] for r in csv.DictReader(open("results/nominal.csv"))])
T, REF, W, I, LOAD = D[:, 0], D[:, 1], D[:, 2], D[:, 3], D[:, 5]
# normal speed, slow motion around the pallet pickup
times = np.r_[np.arange(0, 2.8, .1), np.arange(2.8, 3.7, .025), np.arange(3.7, 6, .1)]
dist = np.cumsum(np.interp(times, T, W) * np.diff(times, prepend=0)) * .012

fig = plt.figure(figsize=(7.2, 4.6), dpi=100)
ax = fig.add_axes([-.08, -.2, 1.16, 1.3], projection="3d")

def box(x, y, z, dx, dy, dz, color):
    p = np.array([[x + a*dx, y + b*dy, z + c*dz] for a in (0, 1) for b in (0, 1) for c in (0, 1)])
    faces = [(0,1,3,2), (4,5,7,6), (0,1,5,4), (2,3,7,6), (0,2,6,4), (1,3,7,5)]
    ax.add_collection3d(Poly3DCollection([p[list(f)] for f in faces], facecolor=color,
                                         edgecolor="#222", linewidth=.4))

def wheel(x, r, y, angle):
    a = np.linspace(0, 2*np.pi, 24)
    pts = np.c_[x + r*np.cos(a), np.full(24, y), r + r*np.sin(a)]
    ax.add_collection3d(Poly3DCollection([pts], facecolor="#23272e", edgecolor="#000"))
    if y < 0: ax.plot([x - .8*r*np.cos(angle), x + .8*r*np.cos(angle)], [y - .02]*2,
            [r - .8*r*np.sin(angle), r + .8*r*np.sin(angle)], color="white", lw=2, zorder=20)

def frame(k):
    t = times[k]
    ax.cla(); ax.set_axis_off()
    ax.set_xlim(-2.2, 3.2); ax.set_ylim(-2.2, 2.2); ax.set_zlim(0, 3.2)
    ax.set_box_aspect((5.4, 4.4, 3.2)); ax.view_init(elev=14, azim=-68)
    lift = .35*np.clip((t - 3)/.4, 0, 1)
    gap = max(0, 3 - t)*.5
    box(-1.7, -.6, .35, 2.3, 1.2, .7, "#f2a11b")          # body
    box(-1.7, -.6, 1.05, .6, 1.2, .35, "#f2a11b")         # counterweight
    for x in (-1.0, .25):
        box(x, .45, 1.05, .08, .08, 1.3, "#333")
    box(-1.05, -.55, 2.35, 1.45, 1.1, .08, "#333")        # roof
    for y in (-.45, .35):
        box(.68, y, .2, .1, .1, 2.4, "#444")              # mast
    box(.82, -.55, .1 + lift, .1, 1.1, .6, "#444")        # carriage
    for y in (-.4, .22):
        box(.92, y, .08 + lift, 1.2, .18, .08, "#444")    # forks
    x = 1.0 + gap
    box(x, -.55, .17 + lift, 1.0, 1.1, .1, "#b58250")     # pallet
    box(x + .1, -.45, .27 + lift, .8, .9, .65, "#d8b77e") # load
    for y in (-.72, .72):
        wheel(.3, .45, y, dist[k]/.45)
        wheel(-1.3, .32, y, dist[k]/.32)
    for n in range(6):                                    # moving floor marks
        m = (n*.9 - dist[k]) % 5.4 - 2.2
        ax.plot([m, m + .4], [-1.3, -1.3], [0, 0], color="#8b94a3", lw=3)
    w, ref, i, tl = (np.interp(t, T, s) for s in (W, REF, I, LOAD))
    stage = ("1. Speeding up" if t < 2 else "2. Cruising, light load" if t < 3 else
             "3. Pallet picked up (slow motion)" if t < 3.6 else "4. Recovered, carrying the load")
    for txt in fig.texts[:]:
        txt.remove()
    fig.text(.03, .93, stage, fontsize=14, weight="bold")
    fig.text(.03, .05, f"time {t:4.2f} s     speed {w:6.1f} rad/s (target {ref:3.0f})     "
             f"current {i:3.0f} A     load {tl:4.1f} Nm", fontsize=10, family="monospace")

FuncAnimation(fig, frame, frames=len(times)).save("results/forklift.gif", writer=PillowWriter(fps=12))
