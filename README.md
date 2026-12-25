# 6G TURING Wireless Networks: Simulation Code

This folder is the clean, public-release package for the simulation case study
in the manuscript **"6G TURING Wireless Networks: A Digital-Twin-Enabled
Trinity of Communication, Perception, and Jamming for Low-Altitude Economy"**
by Zhuoran Li, Zhen Gao, Chun Hu, Xiao Liang, Zhongliang Zhao, Yu Su, Xiaomei
Wu, Sheng Chen, Dezhi Zheng, and Jun Zhang.

The manuscript has been submitted to *Science China Information Sciences*.
A link to the paper will be added here once it becomes available.

The paper reviews the **Trinity of commUnication, peRceptIon, aNd jamminG
(TURING)** paradigm for low-altitude wireless networks, discusses
differentiable/neural ray-tracing-enabled wireless digital twins, and studies
the coupling introduced when communication, authorized countermeasures, and
perception share the same multi-antenna infrastructure. In the paper's
Section 5 case study, a TURING base station serves legitimate UAVs at 6.8 GHz
while using 5.8 GHz signals for unauthorized-UAV suppression and dual-band
echo perception. Five zero-forcing beamforming schemes are compared through
their transmit power and angular Cramer-Rao lower bound (CRLB).

This repository implements the simplified numerical model in Section 5.2. It
does not implement the forward/inverse DRT or NeRT workflow discussed in the
survey; that material is conceptual in the paper.

## Scenarios and key concepts

**Deployment scenario.** A TURING base station coordinates communication with
legitimate UAVs, aerial-target perception, jamming of unauthorized UAVs, and
GNSS spoofing within one infrastructure. The diagram also includes external
sensing and physical-interception options for operations around a restricted
area.

<p align="center">
  <img src="Fig/Scene.png" alt="TURING-enabled low-altitude deployment scenario" width="100%">
</p>

<p align="center"><em><strong>Figure 1.</strong> TURING-enabled low-altitude
deployment scenario. A TURING BS uses communication, jamming, GNSS spoofing,
and multi-modal sensing to serve legitimate UAVs while protecting a restricted
area from unauthorized UAVs.</em></p>

**Digital twin.** Forward NeRT renders channels and echoes from virtual scene
parameters, while inverse NeRT uses real-world RF measurements and visual
priors to update those parameters. This measurement-and-rendering loop
supports both perception and downstream communication/countermeasure design.

<p align="center">
  <img src="Fig/NeRT.png" alt="NeRT-enabled wireless digital twin" width="100%">
</p>

<p align="center"><em><strong>Figure 3.</strong> NeRT-enabled wireless digital
twin. Forward NeRT maps scene parameters to delay-Doppler-angle spectra, and
inverse NeRT infers virtual scene parameters from real-world RF measurements
under visual-prior and rendering-loss constraints.</em></p>

**Design evolution and trade-off.** The transition from manual or separate
equipment to non-cooperative and cooperative TURING BSs couples communication,
perception, and jamming more tightly. Stricter communication-rate and
jamming-SINR requirements can lower the perception CRLB but require higher
transmit power.

<p align="center">
  <img src="Fig/InDepthSummary.png" alt="TURING design evolution and perception-power trade-off" width="100%">
</p>

<p align="center"><em><strong>Figure 6.</strong> (a) Evolution from manual and
separate communication, perception, and jamming systems to non-cooperative and
cooperative TURING BSs. (b) Perception-CRLB and transmit-power trade-off
surfaces under different jamming-SINR and communication-rate thresholds.</em></p>

## What the code computes

The model uses line-of-sight channels and five illustrative zero-forcing
schemes:

- Communication carrier: 6.8 GHz, bandwidth 1 MHz.
- Countermeasure carrier: 5.8 GHz.
- Baseline array and training settings: `N_tx = N_rx = 128`,
  `N_pilot = 100`, `N_LU = N_UU = 2`.
- Baseline thresholds: communication rate 10 bit/s/Hz and unauthorized-UAV
  SINR `-20 dB`.
- Target RCS: `0.01 m^2`; receive-noise density: `-174 dBm/Hz`.
- Monte Carlo study: 1000 independent channel-phase and known-pilot
  realizations per grid point, with deterministic seed 996.

For every realization, the code constructs the receive-noise-expected Fisher
information matrix, treats the complex echo amplitudes as nuisance
parameters, eliminates them by a Schur complement, and returns per-target
angular CRLBs. The reported curves average the target bounds and then the
Monte Carlo realizations. Power is reported in dBm using
`10*log10(P/1 mW)`.

## Paper figures and release outputs

The thumbnails below follow the layout of the manuscript figures and link to
their full-resolution PNG files.

### Fig. 6(b): Communication-perception-power trade-off

<p align="center">
  <a href="results/figures/Fig6b_Corrected_CRLB.png">
    <img src="results/figures/Fig6b_Corrected_CRLB.png" alt="Perception CRLB trade-off surface" width="430">
  </a>
</p>

<p align="center"><em>Top: perception CRLB versus jamming-SINR and
communication-rate thresholds.</em></p>

<p align="center">
  <a href="results/figures/Fig6b_Corrected_Power.png">
    <img src="results/figures/Fig6b_Corrected_Power.png" alt="Transmit-power trade-off surface" width="430">
  </a>
</p>

<p align="center"><em>Bottom: total transmit power over the same threshold
grid.</em></p>

<p align="center"><em><strong>Figure 6(b).</strong> Perception-CRLB and
transmit-power surfaces for Scheme 5 under different jamming-SINR and
communication-rate requirements.</em></p>

### Fig. 8: CRLB and transmit power under different configurations

| | | |
|:---:|:---:|:---:|
| <a href="results/figures/Distance.png"><img src="results/figures/Distance.png" alt="Distance sweep" width="360"></a> | <a href="results/figures/Fig8b_RandomAngle_200m.png"><img src="results/figures/Fig8b_RandomAngle_200m.png" alt="Randomized-angle comparison" width="360"></a> | <a href="results/figures/Tx.png"><img src="results/figures/Tx.png" alt="Transmit-antenna sweep" width="360"></a> |
| **&#40;a&#41;** Distance sweep | **&#40;b&#41;** Randomized angles at 200 m | **&#40;c&#41;** Transmit-antenna sweep |
| <a href="results/figures/Rx.png"><img src="results/figures/Rx.png" alt="Receive-antenna sweep" width="360"></a> | <a href="results/figures/SINR.png"><img src="results/figures/SINR.png" alt="SINR-threshold sweep" width="360"></a> | <a href="results/figures/Rate.png"><img src="results/figures/Rate.png" alt="Rate-threshold sweep" width="360"></a> |
| **&#40;d&#41;** Receive-antenna sweep | **&#40;e&#41;** SINR-threshold sweep | **&#40;f&#41;** Rate-threshold sweep |

<p align="center"><em><strong>Figure 8.</strong> CRLB and transmit-power
performance: &#40;a&#41; distance; &#40;b&#41; Scheme 1 versus Scheme 5 with
randomized target angles at 200 m; &#40;c&#41; number of transmit antennas;
&#40;d&#41; number of receive antennas; &#40;e&#41; jamming-SINR threshold;
and &#40;f&#41; communication-rate threshold. Angles remain fixed in all
sweeps except &#40;b&#41;.</em></p>

Full-resolution files:

| Manuscript result | Generated PNG |
|---|---|
| Fig. 6(b), perception CRLB trade-off | `results/figures/Fig6b_Corrected_CRLB.png` |
| Fig. 6(b), transmit-power trade-off | `results/figures/Fig6b_Corrected_Power.png` |
| Fig. 8(a), distance sweep | `results/figures/Distance.png` |
| Fig. 8(b), randomized target angles | `results/figures/Fig8b_RandomAngle_200m.png` |
| Fig. 8&#40;c&#41;, transmit-antenna sweep | `results/figures/Tx.png` |
| Fig. 8(d), receive-antenna sweep | `results/figures/Rx.png` |
| Fig. 8(e), SINR-threshold sweep | `results/figures/SINR.png` |
| Fig. 8(f), rate-threshold sweep | `results/figures/Rate.png` |

The release also contains diagnostic/extended results:

- `Fig8b_FixedAngle_200m.png`: fixed-angle 200 m comparison of Schemes 1 and
  5. This is a separate diagnostic experiment, not the final Fig. 8(b)
  protocol in the manuscript.
- `UU_CRLB.png`, `UU_Power.png`, `LU_CRLB.png`, `LU_Power.png`: additional
  sweeps over the numbers of unauthorized and legitimate UAVs.
- The corresponding power panels accompany the distance, antenna, SINR, and
  rate curves in the paper's Fig. 8.

Simulation results are distributed only as PNG. The selected scenario and
concept diagrams under `Fig/` are provided as PNG for README display together
with their original PDF sources. MAT simulation data, FIG development files,
revision notes, and backups are excluded.

## Repository structure

```text
.
|-- run_all.m                    # One-command full reproduction
|-- Fig/                         # Scenario/concept diagrams (PNG and PDF)
|-- Main/
|   |-- ParaClass.m              # Channels, pilots, beamformers, noise scaling
|   |-- SimulateSweep.m          # Seven one-dimensional parameter sweeps
|   |-- SimulateFig8b.m          # Fixed-angle 200 m comparison
|   |-- SimulateFig8bRandomAngle.m
|   |-- SimulateTradeoff.m       # 17 x 17 rate-SINR trade-off with checkpoints
|   `-- GenerateSeparatedAngles.m
|-- Func/
|   |-- ObtainPowerCRLB.m        # FIM, nuisance elimination, power and CRLB
|   |-- ObtainDerivative_*.m     # Analytic channel derivatives
|   `-- Judge*.m, ObtainFIMindex.m
|-- Plot/
|   |-- ExportCorrectedFigures.m # Paper sweeps and extended UU/LU figures
|   |-- ExportCorrectedTradeoff.m
|   |-- ExportCorrectedFig8b*.m
|   `-- P_1_5_*.m                # Figure styling and data selection
`-- results/
    `-- figures/                 # 13 PNG previews; regenerated by run_all
```

Generated simulation data are written to `Data/`, which is ignored by Git.

## Requirements

- MATLAB R2024a or later. The release was verified with MATLAB R2024a.
- Parallel Computing Toolbox is optional. The code automatically falls back
  to serial execution when it is unavailable.
- No external data files, MEX files, or third-party MATLAB packages are
  required.

## One-command reproduction

Open MATLAB in this repository folder and run:

```matlab
run_all
```

With no arguments, `run_all` performs the full 1000-realization study, starts
up to ten local workers when Parallel Computing Toolbox is available, writes
the simulation data to `Data/`, and regenerates all 13 PNG figures in
`results/figures/`.

The full run is computationally intensive because it includes the complete
17-by-17 rate-SINR trade-off surface in addition to all Monte Carlo sweeps.
The trade-off simulation checkpoints each completed grid point and resumes
when interrupted.

Useful overrides:

```matlab
% Run the full study serially without Parallel Computing Toolbox.
run_all(1000, 0)

% One quick experiment with one realization per point (25 realizations total).
run_all(1, 0, "sinr")

% Reproduce only the randomized-angle Fig. 8(b) experiment.
run_all(1000, 0, "fig8b_random")
```

Valid subset names are `uu`, `lu`, `sinr`, `rate`, `tx`, `rx`, `distance`,
`fig8b_fixed`, `fig8b_random`, and `tradeoff`. A subset writes only its
required MAT data. PNG export runs automatically once the complete data set
is present.

For an end-to-end smoke test of every experiment and every exporter:

```matlab
run_all(1, 0)
```

This command does not reproduce the paper's Monte Carlo averages; it verifies
the complete execution path in a short run.

## Reproducibility notes

- The RNG seed is 996. Channels and pilots are generated in deterministic
  batches of ten before parallel evaluation, so using fewer workers changes
  wall-clock time but not the random stream.
- Parameter sweeps keep target angles fixed. Only the randomized-angle
  Fig. 8(b) experiment redraws the four angles in `[-60, 60]` degrees with
  pairwise separation greater than 10 degrees.
- Fig. 6(b) uses Scheme 5 over SINR thresholds `-24:0.5:-16` dB and rate
  thresholds `6:0.5:14` bit/s/Hz.
- Output data are regenerated locally and are intentionally not distributed.

When using this code, please cite the corresponding manuscript.
