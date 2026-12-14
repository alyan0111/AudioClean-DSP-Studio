%% Experiment 3: Suppression vs. Desired-Audio Distortion Across Interference Levels
% Controlled variables:
%   Input audio : audio/input/clean_sample_16k.wav (fs = 16000 Hz)
%   Tone f0     : 1000 Hz
% Independent variables:
%   Amplitude A = [0.05, 0.15, 0.30, 0.60], comparing r = 0.90 vs r = 0.98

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
amps = [0.05, 0.15, 0.30, 0.60];
radii = [0.90, 0.98];

rows = [];
for r = radii
    for amp = amps
        [xCorrupt, ~, ~] = add_sinusoidal_interference(xClean, fs, f0, amp);
        [fAxis, magLin, magDb] = compute_fft_spectrum(xCorrupt, fs, 'Hann');
        det = detect_interference_tone(fAxis, magLin, magDb, fs);

        [b, a, fInfo] = design_notch_filter(det.fDetectedHz, fs, r);
        [yOut, ~] = apply_notch_filter(xCorrupt, b, a, fs);
        m = evaluate_filter_performance(xCorrupt, yOut, fs, det.fDetectedHz, b, a, xClean);

        rows = [rows; table(r, fInfo.bw3dBHz, amp, det.fDetectedHz, ...
            m.toneAttenuationDb, m.inputSnrDb, m.outputSnrDb, ...
            m.snrImprovementDb, m.distortionPercent, m.desiredSdrDb, m.correlation, ...
            'VariableNames', {'PoleRadius_r','Bandwidth_Hz','Amplitude_A', ...
            'DetectedFreq_Hz','ToneAttenuation_dB','InputSNR_dB','OutputSNR_dB', ...
            'SNRImprovement_dB','Distortion_Pct','DesiredSDR_dB','Correlation'})]; %#ok<AGROW>
    end
end

disp('=== Experiment 3 Results: Suppression vs. Distortion ===');
disp(rows);
writetable(rows, fullfile(expDir, 'exp3_results.csv'));

figDir = fullfile(projectRoot, 'results', 'figures');
if ~isfolder(figDir); mkdir(figDir); end

fig = figure('Color', 'w', 'Position', [100 100 880 420]);
idx90 = rows.PoleRadius_r == 0.90;
idx98 = rows.PoleRadius_r == 0.98;

subplot(1, 2, 1);
plot(rows.Amplitude_A(idx90), rows.SNRImprovement_dB(idx90), '-o', 'LineWidth', 1.6);
hold on;
plot(rows.Amplitude_A(idx98), rows.SNRImprovement_dB(idx98), '-s', 'LineWidth', 1.6);
hold off;
grid on;
legend({'r = 0.90 (Wide)', 'r = 0.98 (Narrow)'}, 'Location', 'northwest');
title('Experiment 3: SNR Gain vs. Interference Amplitude');
xlabel('Interference Amplitude A');
ylabel('SNR Improvement (dB)');

subplot(1, 2, 2);
plot(rows.Amplitude_A(idx90), rows.OutputSNR_dB(idx90), '-o', 'LineWidth', 1.6);
hold on;
plot(rows.Amplitude_A(idx98), rows.OutputSNR_dB(idx98), '-s', 'LineWidth', 1.6);
hold off;
grid on;
legend({'r = 0.90 (Wide)', 'r = 0.98 (Narrow)'}, 'Location', 'southwest');
title('Experiment 3: Final Output SNR vs. Amplitude');
xlabel('Interference Amplitude A');
ylabel('Output SNR (dB)');

exportgraphics(fig, fullfile(figDir, 'exp3_suppression_vs_distortion.png'), 'Resolution', 200);
fprintf('Saved Experiment 3 CSV and figure.\n');
