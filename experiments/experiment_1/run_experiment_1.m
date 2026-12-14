%% Experiment 1: Vary Interference Frequency (f0)
% Controlled variables:
%   Input audio : audio/input/clean_sample_16k.wav (fs = 16000 Hz)
%   Amplitude A : 0.30
%   Pole radius : r = 0.98 (-3 dB BW ~= 101.9 Hz)
% Independent variable:
%   Interference frequency f0 = [300, 1000, 2500, 5000] Hz

clear; clc; close all;

expDir = fileparts(mfilename('fullpath'));
projectRoot = fileparts(fileparts(expDir));
addpath(genpath(fullfile(projectRoot, 'code')));

cleanPath = fullfile(projectRoot, 'audio', 'input', 'clean_sample_16k.wav');
if ~isfile(cleanPath)
    generate_sample_audio(fullfile(projectRoot, 'audio', 'input'), 16000, 5);
end
[xClean, fs] = load_and_validate_audio(cleanPath);

freqsHz = [300, 1000, 2500, 5000];
amp = 0.30;
r = 0.98;

nCases = numel(freqsHz);
detectedHz = zeros(nCases, 1);
freqErrHz = zeros(nCases, 1);
omega0Rad = zeros(nCases, 1);
attenDb = zeros(nCases, 1);
snrInDb = zeros(nCases, 1);
snrOutDb = zeros(nCases, 1);
snrGainDb = zeros(nCases, 1);
distPct = zeros(nCases, 1);
corrVal = zeros(nCases, 1);

for k = 1:nCases
    f0 = freqsHz(k);
    [xCorrupt, ~, ~] = add_sinusoidal_interference(xClean, fs, f0, amp);
    [fAxis, magLin, magDb] = compute_fft_spectrum(xCorrupt, fs, 'Hann');
    det = detect_interference_tone(fAxis, magLin, magDb, fs);

    [b, a, fInfo] = design_notch_filter(det.fDetectedHz, fs, r);
    [yOut, ~] = apply_notch_filter(xCorrupt, b, a, fs);
    m = evaluate_filter_performance(xCorrupt, yOut, fs, det.fDetectedHz, b, a, xClean);

    detectedHz(k) = det.fDetectedHz;
    freqErrHz(k) = abs(det.fDetectedHz - f0);
    omega0Rad(k) = fInfo.omega0;
    attenDb(k) = m.toneAttenuationDb;
    snrInDb(k) = m.inputSnrDb;
    snrOutDb(k) = m.outputSnrDb;
    snrGainDb(k) = m.snrImprovementDb;
    distPct(k) = m.distortionPercent;
    corrVal(k) = m.correlation;
end

T1 = table(freqsHz.', detectedHz, freqErrHz, omega0Rad, attenDb, ...
    snrInDb, snrOutDb, snrGainDb, distPct, corrVal, ...
    'VariableNames', {'TrueFreq_Hz','DetectedFreq_Hz','DetectionError_Hz', ...
    'Omega0_rad','ToneAttenuation_dB','InputSNR_dB','OutputSNR_dB', ...
    'SNRImprovement_dB','Distortion_Pct','Correlation'});

disp('=== Experiment 1 Results: Varying Interference Frequency ===');
disp(T1);
writetable(T1, fullfile(expDir, 'exp1_results.csv'));

% Save labeled figure to results/figures/
figDir = fullfile(projectRoot, 'results', 'figures');
if ~isfolder(figDir); mkdir(figDir); end

fig = figure('Color', 'w', 'Position', [100 100 880 420]);
subplot(1, 2, 1);
bar(categorical(string(freqsHz)), snrGainDb, 'FaceColor', [0.15 0.45 0.78]);
grid on;
title('Experiment 1: SNR Improvement vs. Interference Frequency');
xlabel('Interference Frequency f_0 (Hz)');
ylabel('SNR Improvement (dB)');

subplot(1, 2, 2);
bar(categorical(string(freqsHz)), distPct, 'FaceColor', [0.85 0.45 0.15]);
grid on;
title('Experiment 1: Desired-Audio Distortion vs. Frequency');
xlabel('Interference Frequency f_0 (Hz)');
ylabel('Desired-Audio Distortion (%)');

exportgraphics(fig, fullfile(figDir, 'exp1_frequency_sweep.png'), 'Resolution', 200);
fprintf('Saved Experiment 1 CSV and figure.\n');
