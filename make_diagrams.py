"""Stock-and-flow systems diagrams for Models 1-4 (crowd crushes at exits).
New elements in each model are drawn in the accent colour."""
import sys
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch, Circle, Polygon

OUT = sys.argv[1]
INK = "#222222"
OLD = "#6b6b6b"
NEW = "#c2410c"   # Model 2 accent (same colours tag the terms of each model in the report's equations)
FILL_OLD = "#f2f2f2"
FILL_NEW = "#fde7da"
C2 = ("#c2410c", "#fde7da")   # Model 2: orange
C3 = ("#1f5ea8", "#dfeaf7")   # Model 3: blue
C4 = ("#338c4d", "#e0f2e5")   # Model 4: green
ACC = [C2]                    # accent in use
FS = [1.0]                    # font scale (the wide Models 3-4 panel is drawn larger)
plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 10})


INHERIT = [False]   # when True, everything drawn counts as inherited (grey)


def col(new):
    return ACC[0] if (new and not INHERIT[0]) else (OLD, FILL_OLD)


def stock(ax, x, y, w, h, text, new=False):
    ec, fc = col(new)
    ax.add_patch(FancyBboxPatch((x - w / 2, y - h / 2), w, h, boxstyle="round,pad=0.02,rounding_size=0.06",
                                ec=ec, fc=fc, lw=1.8))
    ax.text(x, y, text, ha="center", va="center", color=INK, fontsize=10 * FS[0])


def cloud(ax, x, y, text):
    ax.add_patch(Circle((x, y), 0.4, ec=OLD, fc="white", lw=1.2, ls=(0, (2, 2))))
    ax.text(x, y, text, ha="center", va="center", color=OLD, fontsize=7.6 * FS[0])


def flow(ax, x0, y0, x1, y1, label=None, new=False, lab_dy=0.22):
    ec, _ = col(new)
    ax.add_patch(FancyArrowPatch((x0, y0), (x1, y1), arrowstyle="-|>,head_width=0.35,head_length=0.5",
                                 mutation_scale=12, lw=3.2, color=ec, shrinkA=0, shrinkB=0))
    # valve (bow-tie) at midpoint
    mx, my = (x0 + x1) / 2, (y0 + y1) / 2
    s = 0.11
    ax.add_patch(Polygon([[mx - s, my + s], [mx + s, my - s], [mx + s, my + s], [mx - s, my - s]],
                         closed=True, fc="white", ec=ec, lw=1.4, zorder=3))
    if label:
        ax.text(mx, my + lab_dy, label, ha="center", va="bottom", fontsize=8.8 * FS[0], color=INK)


def info(ax, x0, y0, x1, y1, sign, new=False, rad=0.25, sx=0, sy=0):
    ec, _ = col(new)
    ax.add_patch(FancyArrowPatch((x0, y0), (x1, y1), connectionstyle=f"arc3,rad={rad}",
                                 arrowstyle="-|>,head_width=0.25,head_length=0.4", mutation_scale=10,
                                 lw=1.3, ls=(0, (4, 2.5)), color=ec))
    mx, my = (x0 + x1) / 2 + sx, (y0 + y1) / 2 + sy
    ax.text(mx, my, sign, ha="center", va="center", fontsize=11 * FS[0], fontweight="bold", color=ec,
            bbox=dict(boxstyle="circle,pad=0.1", fc="white", ec="none"))


def note(ax, x, y, text, new=False, fs=8.5, ha="center"):
    ax.text(x, y, text, ha=ha, va="center", fontsize=fs * FS[0], color=ACC[0][0] if (new and not INHERIT[0]) else OLD, style="italic")


def frame(ax, title, sub):
    ax.set_xlim(0, 10)
    ax.set_ylim(0, 6)
    ax.set_aspect("equal")
    ax.axis("off")
    ax.text(0.1, 5.75, title, fontsize=12.5 * FS[0], fontweight="bold", color=INK, va="top")
    ax.text(0.1, 5.3, sub, fontsize=9.5 * FS[0], color=OLD, va="top")


def model1(ax, new_ok=True):
    cloud(ax, 0.38, 3.0, "arrivals")
    stock(ax, 2.0, 3.0, 1.35, 0.85, "queue Q\n(waits)")
    flow(ax, 0.75, 3.0, 1.32, 3.0, None)
    stock(ax, 4.65, 3.0, 2.3, 1.05, "approach zone\ndensity ρ")
    cloud(ax, 9.3, 3.0, "exited")
    flow(ax, 2.68, 3.0, 3.5, 3.0, "entry $(\\Lambda+Q/\\tau_q)\\,E(\\rho)$", lab_dy=0.66)
    flow(ax, 5.8, 3.0, 8.9, 3.0, None)
    ax.text(7.45, 2.82, "exit flow\n$w\\,v_d\\,\\rho$", ha="left", va="top", fontsize=8.8 * FS[0], color=INK)
    info(ax, 4.9, 2.45, 7.2, 2.85, "", rad=0.35)
    info(ax, 4.3, 2.45, 3.0, 2.85, "", rad=-0.35)
    for x, sg in ((6.3, "+"), (3.55, "−")):
        ax.text(x, 2.12, sg, ha="center", va="center", fontsize=13 * FS[0], fontweight="bold", color=OLD)
    note(ax, 2.6, 1.5, "entry blocked only near close\npacking; blocked people stay in Q", fs=9.5)
    note(ax, 7.6, 1.5, "exit flow rises with ρ\n(Nicolas 2017 fit)", fs=9.5)


def model2(ax):
    model1(ax)
    ax.add_patch(plt.Rectangle((7.4, 2.2), 1.5, 0.65, fc="white", ec="none", zorder=4))
    ax.text(7.45, 2.82, "exit flow\n$w\\,v_d\\,\\rho\\,(1-cK)$", ha="left", va="top", fontsize=8.8 * FS[0], color=INK, zorder=5)
    stock(ax, 7.3, 4.55, 1.7, 0.8, "blockage K\n(falls)", new=True)
    info(ax, 5.2, 3.5, 6.5, 4.4, "+", new=True, rad=-0.25, sx=-0.25, sy=0.1)
    info(ax, 7.3, 4.12, 7.3, 3.2, "−", new=True, rad=0.0, sx=-0.3)
    note(ax, 9.1, 4.55, "falls above\ncrush\ndensity $\\rho_c$", new=True, fs=9.5)
    note(ax, 4.0, 4.65, "R: crush loop\nρ↑ → K↑ → exit flow↓ → ρ↑", new=True, fs=9.5)


def model3(ax):
    for y, i in ((4.25, 1), (1.75, 2)):
        stock(ax, 5.0, y, 1.9, 0.9, f"zone {i}\ndensity $\\rho_{i}$")
        cloud(ax, 9.3, y, f"exit {i}")
        flow(ax, 5.95, y, 8.98, y, f"$w\\,v_d\\,\\rho_{i}(1-cK_{i})$", lab_dy=(-0.45 if i == 1 else 0.16))
        yk = y + (0.75 if i == 1 else -0.75)
        stock(ax, 7.47, yk, 0.8, 0.45, f"$K_{i}$")
        info(ax, 7.47, yk - (0.23 if i == 1 else -0.23), 7.47, y + (0.12 if i == 1 else -0.12), "", rad=0.0)
        info(ax, 5.95, y + (0.3 if i == 1 else -0.3), 7.07, yk, "", rad=(-0.3 if i == 1 else 0.3))   # rho_i drives K_i
    stock(ax, 0.75, 3.0, 1.05, 0.8, "queue Q")
    cloud(ax, 0.75, 4.75, "arrivals")
    flow(ax, 0.75, 4.43, 0.75, 3.42, None)
    flow(ax, 1.3, 3.2, 4.0, 4.2, None, new=True)
    flow(ax, 1.3, 2.8, 4.0, 1.8, None, new=True)
    ax.text(1.75, 4.0, "$p\\,I\\,E(\\rho_1)$", fontsize=8.5 * FS[0], color=INK, ha="center")
    ax.text(1.75, 1.85, "$(1-p)\\,I\\,E(\\rho_2)$", fontsize=8.5 * FS[0], color=INK, ha="center")
    stock(ax, 2.85, 3.0, 1.15, 0.6, "choice p", new=True)
    info(ax, 2.85, 3.3, 2.65, 3.72, "", new=True, rad=0.0)    # p sets the split at both entry valves
    info(ax, 2.85, 2.7, 2.65, 2.28, "", new=True, rad=0.0)
    # lag chain: perceived difference passes through m stages before it reaches the choice
    for j, xj in enumerate((6.55, 5.6, 4.65)):
        stock(ax, xj, 3.0, 0.62, 0.45, ["$y_1$", "…", "$y_m$"][j], new=True)
    for x0, x1 in ((6.24, 5.91), (5.29, 4.96)):
        info(ax, x0, 3.0, x1, 3.0, "", new=True, rad=0.0)
    info(ax, 4.34, 3.0, 3.43, 3.0, "", new=True, rad=0.0)
    info(ax, 5.6, 3.78, 6.6, 3.24, "", new=True, rad=-0.2)
    info(ax, 5.6, 2.22, 6.6, 2.76, "", new=True, rad=0.2)
    note(ax, 7.45, 3.0, "lag chain:\n$\\rho_1-\\rho_2$ seen\nwith delay $\\tau$", new=True, fs=7.5, ha="left")
    note(ax, 0.1, 0.55, "$I = \\Lambda + Q/\\tau_q$;  $p = \\sigma(k\\,y_m + b)$:  k>0 herding,  k<0 avoidance;  $K_1, K_2$ as in Model 2", new=True, fs=8, ha="left")


def model4_extras(ax, levers=True):
    import numpy as np
    xs = np.linspace(1.35, 2.35, 60)
    ax.plot(xs, 4.75 + 0.13 * np.sin(2 * np.pi * (xs - 1.35) / 0.34), color=ACC[0][0], lw=1.8)
    note(ax, 1.3, 5.25, "trains: $\\Lambda = \\Lambda_0[1 + A\\sin(2\\pi t/T_h)]$", new=True, fs=8, ha="left")
    info(ax, 1.3, 4.75, 1.2, 4.75, "", new=True, rad=0.0)
    if levers:
        note(ax, 0.1, 0.12, "design levers: $w$ (width), $A$ (smoothing), $k$ (signage), $\\tau$ (displays)", new=True, fs=8, ha="left")


def model4(ax):
    INHERIT[0] = True
    model3(ax)
    INHERIT[0] = False
    model4_extras(ax)


def save(fn, title, sub, draw):
    fig, ax = plt.subplots(figsize=(7.2, 4.3))
    frame(ax, title, sub)
    draw(ax)
    fig.savefig(f"{OUT}/{fn}.png", dpi=220, bbox_inches="tight")
    fig.savefig(f"{OUT}/{fn}.pdf", bbox_inches="tight")
    plt.close(fig)


save("sys1_model1", "Model 1 — one exit", "stock = approach-zone density; flows in persons per second", model1)
save("sys2_model2", "Model 2 — + falls and blockage", "new: blockage stock K and a reinforcing crush loop (orange)", model2)
save("sys3_model3", "Model 3 — + two exits, choice and lag", "new: choice p driven by a lagged density difference (orange)", model3)
save("sys4_model4", "Model 4 — + pulsed arrivals", "new: train pulses (orange); everything else inherited (grey)", model4)

# combined figure for the report: Models 1 and 2 on top, Models 3 and 4 in one wide panel below.
# Accent colours match the colours that tag each model's terms in the report's equations.
W, H = 12.0, 8.5
fig = plt.figure(figsize=(W, H))
top_h = 2.95
for j, (t, sub, d, acc) in enumerate([("Model 1: one exit", "stock-and-flow core", model1, C2),
                                       ("Model 2: + falls and blockage", "orange: reinforcing crush loop", model2, C2)]):
    ax = fig.add_axes([j * 0.5, 1 - top_h / H, 0.5, top_h / H])
    ACC[0] = acc
    FS[0] = 1.1
    frame(ax, t, sub)
    ax.set_ylim(1.0, 5.92)
    d(ax)
ax = fig.add_axes([0, 0, 1, 1 - top_h / H - 0.02])
FS[0] = 1.3
ACC[0] = C3
ax.set_xlim(-1.75, 11.75)
ax.set_ylim(-0.1, 5.9)
ax.set_aspect("equal")
ax.axis("off")
ax.text(0.1, 5.75, "Models 3 and 4: + two exits, choice and lag (blue); + pulsed arrivals (green)", fontsize=12.5 * 1.1, fontweight="bold", color=INK, va="top")
model3(ax)
ACC[0] = C4
model4_extras(ax)
ACC[0] = C2
FS[0] = 1.0
fig.savefig(f"{OUT}/fig_sys_all.png", dpi=200, bbox_inches="tight")
fig.savefig(f"{OUT}/fig_sys_all.pdf", bbox_inches="tight")
print("ok")
