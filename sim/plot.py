import csv
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

rows = list(csv.DictReader(open("results/nominal.csv")))
col = lambda k: [float(r[k]) for r in rows]
t = col("t")
fig, ax = plt.subplots(3, 1, figsize=(9, 8), sharex=True)
ax[0].plot(t, col("ref"), "--", label="reference")
ax[0].plot(t, col("speed"), label="speed")
ax[0].set_ylabel("rad/s"); ax[0].legend()
ax[1].plot(t, col("current")); ax[1].set_ylabel("current [A]")
ax[2].plot(t, col("load")); ax[2].set_ylabel("load torque [Nm]"); ax[2].set_xlabel("time [s]")
ax[0].set_title("Pallet pickup at t = 3 s (C controller, software-in-the-loop)")
for a in ax: a.grid(True)
plt.tight_layout(); plt.savefig("results/nominal.png", dpi=130)
