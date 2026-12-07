# AudioClean DSP Studio — Intelligent Audio Interference Removal System

**Course:** Digital Signal Processing (DSP)  
**Institution:** COMSATS University Islamabad, Abbottabad Campus  
**Project:** P19 — Remove an Unwanted Tone from Audio  
**Platform:** MATLAB R2024b (App Designer + modular `.m` DSP functions)

---

## Overview

AudioClean DSP Studio is a dark-themed MATLAB App Designer engineering dashboard for analyzing audio recordings, injecting controlled narrowband sinusoidal interference for validation experiments, computing FFT spectra, detecting unwanted tones, and suppressing them with a second-order IIR digital notch filter.

---

## Current Development Status

### Completed (Stages 1–4)
- [x] **Stage 1 — Dashboard & Navigation UI:** `AudioCleanDSP.mlapp` dark engineering dashboard with `HeaderPanel`, `SidebarPanel` (6-page navigation with active selection state), `DashboardPagePanel` (4 status/metric cards + 3 labeled dark axes), and `MainPanel`.
- [x] **Stage 2 — Audio Input & Playback:**
  - `code/analysis/load_and_validate_audio.m`: loads WAV/audio files, averages stereo channels to mono, validates non-empty/non-silent samples, and computes duration, peak, and RMS metadata.
  - `code/analysis/generate_sample_audio.m`: generates a reproducible clean multi-harmonic test signal (`audio/input/clean_sample_16k.wav` at `16,000 Hz`, `5 s`).
  - Playback and stop controls with clean shutdown handling (`CloseRequestFcn`).
- [x] **Stage 3 — Controlled Interference Injection:**
  - `code/analysis/add_sinusoidal_interference.m`: generates $i[n] = A \sin(2\pi f_0 n / f_s)$, enforces Nyquist bounds ($0 < f_0 < f_s/2$), computes pre-filter Input SNR (dB), overlays clean vs. corrupted waveforms, and saves reproducible corrupted WAV clips.
- [x] **Stage 4 — FFT Analysis & Visualization:**
  - `code/detection/compute_fft_spectrum.m`: zero-mean single-sided FFT with selectable Hann, Hamming, or Rectangular windowing, coherent-gain amplitude normalization, linear and decibel (dB) scaling, clean-reference spectral overlay, and live Dashboard spectrum updates.

### Planned (Stages 5–11)
- [ ] **Stage 5 — Automatic Interference Frequency Detection** (spectral peak detection & tone estimation $\hat{f}_0$)
- [ ] **Stage 6 — Second-Order IIR Notch Filter Design** (transfer function derivation, stability check $|r| < 1$, magnitude/phase/pole-zero visualization)
- [ ] **Stage 7 — Filtering & Audio Playback**
- [ ] **Stage 8 — Quantitative Performance Analysis** (SNR improvement, tone attenuation in dB, desired-signal distortion)
- [ ] **Stage 9 — Controlled Experiments 1–3** (varying interference frequency, notch bandwidth, and suppression vs. distortion trade-offs)
- [ ] **Stage 10 — Integration & Full UI Polish**
- [ ] **Stage 11 — Technical Report, Results Tables & Viva Demonstration**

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
│   ├── analysis/       # Audio loading, test generation, and interference injection functions
│   ├── detection/      # FFT computation and (planned) tone frequency estimation
│   └── filters/        # (Planned) 2nd-order IIR notch filter design & filtering functions
├── config/
│   └── project_config.mat
├── experiments/        # Experiment 1, 2, and 3 data and scripts
├── results/            # Figures and quantitative measurement tables
└── report/             # Technical report deliverables
```

---

## How to Run (MATLAB R2024b)

1. Open **MATLAB R2024b**.
2. Open `code/main/AudioCleanDSP.mlapp` in **App Designer** (or run `AudioCleanDSP` from the MATLAB Command Window while in `code/main/`).
3. Click **Run** in App Designer. On startup, the app automatically resolves the project root and adds `code/` to the MATLAB path.
4. Use **Audio Input** -> **Generate Sample Audio** (or **Load Audio (.wav)**) -> **Add Interference Tone**, then open **FFT Analysis** -> **Compute FFT** to inspect the spectrum.
