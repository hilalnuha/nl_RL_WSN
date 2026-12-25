"""
Simple Python simulation of EER-RL with linear, sine, and quadratic
residual-energy mappings (EER-RL, SEER-RL, QEER-RL).

This is a lightweight, simplified model for illustration. It is not the
MATLAB implementation used to produce the results in the paper, so the
numbers will differ.

Usage:
    python sim_eerrl.py                 # default: 100 nodes, 5000 rounds
    python sim_eerrl.py --nodes 50 --rounds 3000 --seed 2
"""
import argparse
import numpy as np
import matplotlib.pyplot as plt

# ---------------- radio model (first-order) ----------------
E_ELEC = 50e-9      # J/bit
E_AMP = 100e-12     # J/bit/m^2
E_DA = 5e-9         # J/bit, aggregation
K = 4000            # bits per packet

MAPPINGS = {
    "EER-RL (linear)": lambda e: e,
    "SEER-RL (sine)": lambda e: np.sin(np.pi * e / 2),
    "QEER-RL (quadratic)": lambda e: e ** 2,
}


def e_tx(d):
    return E_ELEC * K + E_AMP * K * d ** 2


def e_rx():
    return E_ELEC * K


def run(phi, n=100, rounds=5000, side=100.0, e0=2.0, r_range=20.0,
        w=0.5, eta=1.0, beta=0.95, p_ch=0.05, seed=1):
    rng = np.random.default_rng(seed)
    pos = rng.uniform(0, side, size=(n, 2))
    sink = np.array([side / 2, side / 2])
    d_sink = np.linalg.norm(pos - sink, axis=1)
    d_nn = np.linalg.norm(pos[:, None, :] - pos[None, :, :], axis=2)
    hops = np.maximum(1, np.ceil(d_sink / r_range))

    energy = np.full(n, e0)
    e_lo, e_hi = 0.0, e0                       # normalization bounds

    def reward(idx):
        eps = np.clip((energy[idx] - e_lo) / (e_hi - e_lo), 0, 1)
        return w * phi(eps) + (1 - w) / hops[idx]

    V = reward(np.arange(n))                   # initial routing values
    alive_hist = np.zeros(rounds, dtype=int)
    energy_hist = np.zeros(rounds)

    for t in range(rounds):
        alive = energy > 0
        if not alive.any():
            alive_hist[t:] = 0
            break
        e_start = energy.sum()
        ids = np.flatnonzero(alive)

        # --- cluster-head selection: highest current reward among alive nodes ---
        n_ch = max(1, int(round(p_ch * ids.size)))
        order = ids[np.argsort(-reward(ids))]
        chs = []
        for i in order:
            if all(d_nn[i, j] > r_range / 2 for j in chs):
                chs.append(i)
            if len(chs) == n_ch:
                break
        chs = np.array(chs)

        # --- members join nearest CH ---
        members = np.setdiff1d(ids, chs)
        if members.size:
            nearest = chs[np.argmin(d_nn[np.ix_(members, chs)], axis=1)]
            energy[members] -= e_tx(d_nn[members, nearest])
            load = np.bincount(nearest, minlength=n)
            energy -= load * (e_rx() + E_DA * K)

        # --- CHs forward to sink, directly or via a CH closer to sink ---
        for c in chs:
            cand = chs[(d_sink[chs] < d_sink[c]) & (d_nn[c, chs] <= r_range)]
            cand = cand[energy[cand] > 0]
            if cand.size:
                nxt = cand[np.argmax(V[cand])]
                energy[c] -= e_tx(d_nn[c, nxt])
                energy[nxt] -= e_rx()
                future = V[nxt]
            else:
                energy[c] -= e_tx(d_sink[c])
                future = 0.0
            # Q-learning style update of the routing value
            V[c] = (1 - eta) * V[c] + eta * (reward(c) + beta * future)

        # members refresh their value from current energy
        V[members] = reward(members)
        energy = np.maximum(energy, 0)
        V[energy <= 0] = -100                  # exclude depleted nodes

        alive_hist[t] = (energy > 0).sum()
        energy_hist[t] = e_start - energy.sum()

    return alive_hist, energy_hist


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--nodes", type=int, default=100)
    ap.add_argument("--rounds", type=int, default=5000)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--e0", type=float, default=2.0, help="initial energy (J)")
    args = ap.parse_args()

    fig, ax = plt.subplots(1, 2, figsize=(11, 4))
    for name, phi in MAPPINGS.items():
        alive, en = run(phi, n=args.nodes, rounds=args.rounds,
                        e0=args.e0, seed=args.seed)
        fnd = int(np.argmax(alive < args.nodes)) if (alive < args.nodes).any() else args.rounds
        print(f"{name:22s} FND={fnd:5d}  alive@end={alive[-1]:3d}  "
              f"mean alive={alive.mean():6.1f}  mean energy/round={en[en > 0].mean():.4f} J")
        ax[0].plot(alive, label=name)
        ax[1].plot(en, label=name, lw=0.8)

    ax[0].set(xlabel="Round", ylabel="Operating nodes", title="Node survival")
    ax[1].set(xlabel="Round", ylabel="Energy (J)", title="Energy per round")
    for a in ax:
        a.grid(alpha=0.3)
        a.legend()
    fig.tight_layout()
    fig.savefig("sim_result.png", dpi=150)
    print("Saved figure: sim_result.png")


if __name__ == "__main__":
    main()
