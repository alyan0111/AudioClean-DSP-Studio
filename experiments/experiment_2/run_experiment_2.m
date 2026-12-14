%% Experiment 2: Vary Notch Width (Pole Radius r)
% Controlled variables:
%   Input audio : audio/input/clean_sample_16k.wav (fs = 16000 Hz)
%   Tone f0     : 1000 Hz, Amplitude A = 0.30
% Independent variable:
%   Pole radius r = [0.85, 0.92, 0.96, 0.98, 0.995]

clear; clc; close all;

expDir = fileparts(mfilename('fullpath'));
projectRoot = fileparts(fileparts(expDir));
addpath(genpath(fullfile(projectRoot, 'code')));

cleanPath = fullfile(projectRoot, 'audio', 'input', 'clean_sample_16k.wav');
if ~isfile(cleanPath)
    generate_sample_audio(fullfile(projectRoot, 'audio', 'input'), 16000, 5);
end
[xClean, fs] = load_and_validate_audio(cleanPath);

f0 = 1000;
amp = 0.30;
radii = [0.85, 0.92, 0.96, 0.98, 0.995];

[xCorrupt, ~, ~] = add_sinusoidal_interference(xClean, fs, f0, amp);
[fAxis, magLin, magDb] = compute_fft_spectrum(xCorrupt, fs, 'Hann');
det = detect_interference_tone(fAxis, magLin, magDb, fs);

nCases = numel(radii);
bwHz = zeros(nCases, 1);
attenDb = zeros(nCases, 1);
snrGainDb = zeros(nCases, 1);
distPct = zeros(nCases, 1);
corrVal = zeros(nCases, 1);

for k = 1:nCases
    r = radii(k);
    [b, a, fInfo] = design_notch_filter(det.fDetectedHz, fs, r);
    [yOut, ~] = apply_notch_filter(xCorrupt, b, a, fs);
    m = evaluate_filter_performance(xCorrupt, yOut, fs, det.fDetectedHz, b, a, xClean);

    bwHz(k) = fInfo.bw3dBHz;
    attenDb(k) = m.toneAttenuationDb;
    snrGainDb(k) = m.snrImprovementDb;
    distPct(k) = m.distortionPercent;
    corrVal(k) = m.correlation;
end

T2 = table(radii.', bwHz, attenDb, snrGainDb, distPct, corrVal, ...
    'VariableNames', {'PoleRadius_r','Bandwidth3dB_Hz', ...
    'ToneAttenuation_dB','SNRImprovement_dB','Distortion_Pct','Correlation'});

disp('=== Experiment 2 Results: Varying Pole Radius (Notch Width) ===');
disp(T2);
writetable(T2, fullfile(expDir, 'exp2_results.csv'));

figDir = fullfile(projectRoot, 'results', 'figures');
if ~isfolder(figDir); mkdir(figDir); end

fig = figure('Color', 'w', 'Position', [100 100 880 420]);
subplot(1, 2, 1);
plot(radii, bwHz, '-o', 'LineWidth', 1.6, 'Color', [0.15 0.45 0.78]);
grid on;
title('Experiment 2: -3 dB Bandwidth vs. Pole Radius r');
xlabel('Pole Radius r (dimensionless)');
ylabel('-3 dB Notch Bandwidth (Hz)');

subplot(1, 2, 2);
yyaxis left
plot(radii, snrGainDb, '-o', 'LineWidth', 1.6);
ylabel('SNR Improvement (dB)');
yyaxis right
plot(radii, distPct, '-s', 'LineWidth', 1.6);
ylabel('Desired-Audio Distortion (%)');
grid on;
title('Experiment 2: Suppression vs. Distortion Trade-off');
xlabel('Pole Radius r (dimensionless)');

exportgraphics(fig, fullfile(figDir, 'exp2_pole_radius_sweep.png'), 'Resolution', 200);
fprintf('Saved Experiment 2 CSV and figure.\n');
