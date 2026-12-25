# nl_RL_WSN

MATLAB results and plotting script for non-linear reward mappings in RL-based energy-efficient routing (EER-RL) for WSNs.

## Core formulas

For node $i$ with residual energy $e_i$, distance $d_i$ to the sink, and radio range $R$:

```math
\varepsilon_i = \frac{e_i - e^{\downarrow}}{e^{\uparrow} - e^{\downarrow}}, \qquad h_i = \left\lceil \frac{d_i}{R} \right\rceil
```

$\varepsilon_i \in [0,1]$ is the min–max normalized energy and $h_i$ is the estimated number of hops.

```math
\mathcal{R}_i = w\phi(\varepsilon_i) + \frac{1-w}{h_i}, \qquad
\phi(\varepsilon) \in \left\{\ \varepsilon,\ \ \sin\left(\tfrac{\pi}{2}\varepsilon\right),\ \ \varepsilon^2 \right\}
```

The reward mixes energy and hop terms with weight $w$. The three choices of $\phi$ give the linear baseline (EER-RL), the concave sine mapping (SEER-RL), and the convex quadratic mapping (QEER-RL).

```math
V_i \leftarrow (1-\eta)V_i + \eta\left[\mathcal{R}_i + \beta \max_{j} V_j\right]
```

$V$ is the routing value, $\eta$ the learning rate, $\beta$ the discount factor, and $j$ the candidate next hops. Only $\phi$ changes; the rest of EER-RL is unchanged.

## Files

| File | Content |
|---|---|
| `runall.m` | Plots consumed energy, dead nodes, and operating nodes per round |
| `eerl0_res.mat` | EER-RL (linear) |
| `eerl2_res.mat` | QEER-RL (quadratic) |
| `eerl5_res.mat` | SEER-RL (sine) |
| `leach_res.mat` | LEACH |
| `pegasis_res.mat` | PEGASIS |
| `sim_eerrl.py` | Simple Python simulation of EER-RL, SEER-RL, QEER-RL |
| `sim_eerrl.m` | Same simple simulation in MATLAB/Octave |

Run `runall` in MATLAB from the repository folder.

## Simple simulation (Python / MATLAB)

`sim_eerrl.py` and `sim_eerrl.m` are simple, self-contained simulations of the three mappings (simplified model, so numbers differ from the paper).

```bash
pip install numpy matplotlib
python sim_eerrl.py                      # 100 nodes, 5000 rounds
python sim_eerrl.py --nodes 50 --seed 2  # other settings
```

```matlab
sim_eerrl                 % 100 nodes, 5000 rounds
sim_eerrl(50, 3000, 2)    % nodes, rounds, seed
```

Both print FND, operating nodes, and mean energy per round for each mapping, and save a figure (`sim_result.png` / `sim_result_matlab.png`).

## Citation

```bibtex
@article{nuha2026nonlinear,
  author  = {Nuha, Hilal H. and Sailellah, Hassan Rizky Putra and Hossen, Md Jakir and Sutiyo},
  title   = {Non-linear reward functions for Reinforcement Learning-based Energy-Efficient Routing in Wireless Sensor Networks},
  journal = {ICT Express},
  year    = {2026},
  doi     = {10.1016/j.icte.2026.12.007}
}
```

## Contact

Hilal H. Nuha — hilalhnuha2@gmail.com
