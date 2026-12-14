# AudioClean DSP Studio — Intelligent Audio Interference Removal System

**Course:** Digital Signal Processing (DSP)  
**Institution:** COMSATS University Islamabad, Abbottabad Campus  
**Project:** P19 — Remove an Unwanted Tone from Audio  
**Platform:** MATLAB R2024b (App Designer + modular `.m` DSP functions)

---

## Overview

AudioClean DSP Studio is a dark-themed MATLAB App Designer engineering dashboard for analyzing audio recordings, injecting controlled narrowband sinusoidal interference for validation experiments, computing FFT spectra, automatically detecting unwanted tones, suppressing them with a second-order IIR digital notch filter, and measuring quantitative suppression and distortion metrics.

---

## Development Status

### Completed (Stages 1–9)
- [x] **Stage 1 — Dashboard & Navigation UI:** `AudioCleanDSP.mlapp` dark engineering dashboard with `HeaderPanel`, `SidebarPanel` (6-page navigation), `DashboardPagePanel` (4 status/metric cards + 3 labeled dark axes), and `MainPanel`.
- [x] **Stage 2 — Audio Input & Playback:** `code/analysis/load_and_validate_audio.m`, `code/analysis/generate_sample_audio.m`, waveform visualization, and `audioplayer` playback/stop with clean `CloseRequestFcn` shutdown.
- [x] **Stage 3 — Controlled Interference Injection:** `code/analysis/add_sinusoidal_interference.m` with Nyquist validation, baseline Input SNR (dB) calculation, waveform overlay, and corrupted WAV export.
- [x] **Stage 4 — FFT Analysis & Visualization:** `code/detection/compute_fft_spectrum.m` (Hann/Hamming/Rectangular windows, coherent-gain normalization, linear & dB scaling, clean-spectrum overlay, and Dashboard sync).
- [x] **Stage 5 — Automatic Tone Frequency Detection:** `code/detection/detect_interference_tone.m` using moving-median local spectral prominence and 3-point parabolic sub-bin interpolation ($\hat{f}_0$, $\hat{\omega}_0$).
- [x] **Stage 6 — Second-Order IIR Notch Filter Design:** `code/filters/design_notch_filter.m` with DC unity-gain normalization, BIBO stability verification ($|p| = r < 1$), magnitude response, and Z-plane pole-zero plot.
- [x] **Stage 7 — Filtering & Validation:** `code/filters/apply_notch_filter.m` implementing causal IIR filtering (`filter(b, a, x)`), before/after time and FFT comparisons, audio playback, and WAV export to `audio/output/`.
- [x] **Stage 8 — Quantitative Performance Analysis:** `code/analysis/evaluate_filter_performance.m` computing tone attenuation (dB), Input/Output SNR, SNR improvement, desired-signal distortion (%), correlation, residual plots, and CSV logging (`results/measurements/performance_log.csv`).
- [x] **Stage 9 — Controlled Experiments 1–3:** Reproducible scripts in `experiments/experiment_1..3/` generating `exp1_results.csv`, `exp2_results.csv`, `exp3_results.csv`, and labeled figures in `results/figures/`.

### Remaining (Stages 10–11)
- [ ] **Stage 10 — Final UI Polish & Unseen-Tone Challenge Verification**
- [ ] **Stage 11 — 6–10 Page Technical Report, Engineering Notebook, AI-Use Disclosure & Viva Demo**

---

## Project Structure

```text
Audio_Interference_Removal/
├── audio/
│   ├── input/          # Clean input WAV files (includes reproducible clean_sample_16k.wav)
│   ├── corrupted/      # Generated corrupted WAV clips (ignored by Git except .gitkeep)
│   └── output/         # Filtered output WAV clips (ignored by Git except .gitkeep)
├── code/
│   ├── main/           # AudioCleanDSP.mlapp (MATLAB App Designer UI)
│   ├── analysis/       # Audio loading, test generation, interference injection & performance metrics
│   ├── detection/      # FFT computation and automatic tone frequency detection
│   └── filters/        # 2nd-order IIR notch filter design & filtering functions
├── config/
│   └── project_config.mat
├── experiments/        # Reproducible scripts & CSV results for Experiments 1, 2, and 3
├── results/
│   ├── figures/        # High-resolution labeled experiment plots (.png)
│   └── measurements/   # App performance log CSV
└── report/             # Technical report deliverables
```

---

## How to Run (MATLAB R2024b)

1. Open **MATLAB R2024b** and open `code/main/AudioCleanDSP.mlapp` in **App Designer**.
2. Click **Run**. The app automatically resolves the project root and adds `code/` to the MATLAB path.
3. **Controlled Experiment Workflow:** **Audio Input** -> **Generate Sample Audio** -> **Add Interference Tone** -> **FFT Analysis** -> **Detect Tone** -> **Filter Design** -> **Use Detected** -> **Design Filter** -> **Audio Processing** -> **Apply Notch Filter** -> **Performance** -> **Evaluate Performance**.
4. **Unseen-Tone Workflow:** **Audio Input** -> **Load Audio (.wav)** (skipping Add Interference) -> **FFT Analysis** -> **Detect Tone** -> **Filter Design** -> **Audio Processing** -> **Performance**.
