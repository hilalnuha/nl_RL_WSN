# nl_RL_WSN — Non-linear Reward Functions for RL-based Energy-Efficient Routing in WSNs

This repository contains the MATLAB results and plotting script for the paper:

> H. H. Nuha, H. R. P. Sailellah, Md. J. Hossen, and Sutiyo, "Non-linear reward functions for Reinforcement Learning-based Energy-Efficient Routing in Wireless Sensor Networks," *ICT Express*, 2026. doi: [10.1016/j.icte.2026.12.007](https://doi.org/10.1016/j.icte.2026.12.007)

## Abstract

Wireless Sensor Networks (WSNs) suffer from limited operating lifetime due to constrained energy resources. This paper proposes two non-linear residual-energy reward mappings for Reinforcement Learning-based Energy-Efficient Routing (EER-RL), namely Sinusoid EER-RL (SEER-RL) and Quadratic EER-RL (QEER-RL). The methods are evaluated with 25 to 100 nodes over 5000 rounds against EER-RL, LEACH, and PEGASIS. For 100 nodes, SEER-RL retains 35 operating nodes at the final round and an average of 76.1 operating nodes. Sensitivity, measurement-noise, and communication-quality analyses reveal distinct trade-offs among node survival, energy consumption, and communication performance.

## Repository contents

| File | Description |
|---|---|
| `runall.m` | Loads the saved results and plots consumed energy, dead nodes, and operating nodes per round |
| `eerl0_res.mat` | Results of the original EER-RL (linear reward) |
| `eerl2_res.mat` | Results of the quadratic-reward EER-RL (QEER-RL) |
| `eerl5_res.mat` | Results of the sinusoid/cosine-reward EER-RL (SEER-RL) |
| `leach_res.mat` | Results of the LEACH baseline |
| `pegasis_res.mat` | Results of the PEGASIS baseline |

## Usage

1. Clone or download this repository.
2. Open MATLAB (R2021a or newer) in the repository folder.
3. Run `runall` to reproduce the comparison figures:
   - Figure 6: consumed energy per round
   - Figure 7: dead nodes per round
   - Figure 8: operating nodes per round

## Citation

If you use this code or these results, please cite:

```bibtex
@article{nuha2026nonlinear,
  author  = {Nuha, Hilal H. and Sailellah, Hassan Rizky Putra and Hossen, Md. Jakir and Sutiyo},
  title   = {Non-linear reward functions for Reinforcement Learning-based Energy-Efficient Routing in Wireless Sensor Networks},
  journal = {ICT Express},
  year    = {2026},
  doi     = {10.1016/j.icte.2026.12.007},
  note    = {In press}
}
```

The EER-RL baseline follows V. K. Mutombo, S. Lee, J. Lee, and J. Hong, "EER-RL: Energy-efficient routing based on reinforcement learning," *Mobile Information Systems*, vol. 2021, art. 5589145, 2021.

## Contact

Hilal H. Nuha, School of Computing, Telkom University, Bandung, Indonesia — hilalnuha@telkomuniversity.ac.id
