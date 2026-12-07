function [xClean, fs, outFilePath] = generate_sample_audio(outputDir, fs, durationSec)
% GENERATE_SAMPLE_AUDIO Create a reproducible clean multi-harmonic test WAV file.
%
%   [xClean, fs, outFilePath] = generate_sample_audio(outputDir, fs, durationSec)
%
%   Generates a clean, speech-like harmonic + envelope test audio signal
%   (without the 1000 Hz narrowband interferer) so Stage 2 audio loading,
%   playback, and later controlled experiments are 100% reproducible.
%
%   Default parameters match project_config.mat:
%       fs = 16000 Hz, durationSec = 5 s

    if nargin < 2 || isempty(fs)
        fs = 16000;
    end
    if nargin < 3 || isempty(durationSec)
        durationSec = 5;
    end

    if ~isfolder(outputDir)
        mkdir(outputDir);
    end

    N = round(fs * durationSec);
    t = (0:N-1).' / fs;

    % Phrase-like amplitude envelope (three clean spoken-cadence bursts)
    env = 0.55 * exp(-((t - 1.0) / 0.45).^2) + ...
          0.75 * exp(-((t - 2.5) / 0.55).^2) + ...
          0.60 * exp(-((t - 4.0) / 0.45).^2);

    % Fundamental + low-order harmonics (kept away from 1000 Hz test tone)
    f0 = 180 + 25 * sin(2 * pi * 0.8 * t);  % Gentle pitch modulation (Hz)
    phase = 2 * pi * cumsum(f0) / fs;

    rawSignal = 0.50 * sin(phase) + ...
                0.28 * sin(2 * phase) + ...
                0.15 * sin(3 * phase) + ...
                0.08 * sin(4 * phase);

    xClean = env .* rawSignal;

    % Normalize clean signal peak to 0.55 so adding 0.3 interference later
    % will not clip beyond [-1, 1]
    xClean = 0.55 * (xClean / max(abs(xClean)));

    outFilePath = fullfile(outputDir, 'clean_sample_16k.wav');
    audiowrite(outFilePath, xClean, fs);
end
