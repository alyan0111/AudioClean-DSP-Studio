function [xMono, fs, info] = load_and_validate_audio(filePath)
% LOAD_AND_VALIDATE_AUDIO Load an audio file, convert to mono, and extract metadata.
%
%   [xMono, fs, info] = load_and_validate_audio(filePath)
%
%   Inputs:
%       filePath - Path to a WAV (or MATLAB-supported) audio file.
%
%   Outputs:
%       xMono    - Double-precision mono audio column vector (N x 1).
%       fs       - Sampling frequency in Hz.
%       info     - Struct containing audio metadata and signal checks:
%                  .fileName, .filePath, .fs, .numSamples, .durationSec,
%                  .originalChannels, .peakAmp, .rmsLevel, .wasStereo

    if ~isfile(filePath)
        error('AudioCleanDSP:FileNotFound', ...
            'Audio file not found: %s', filePath);
    end

    [xRaw, fs] = audioread(filePath);

    if isempty(xRaw)
        error('AudioCleanDSP:EmptyAudio', ...
            'The selected audio file contains no samples.');
    end

    xRaw = double(xRaw);
    originalChannels = size(xRaw, 2);

    % Convert multi-channel audio to mono by averaging across channels:
    % x_mono[n] = (1 / C) * sum_{c=1}^{C} x_c[n]
    if originalChannels > 1
        xMono = mean(xRaw, 2);
        wasStereo = true;
    else
        xMono = xRaw(:);
        wasStereo = false;
    end

    % Remove any non-finite samples if present and check for silence
    if any(~isfinite(xMono))
        warning('AudioCleanDSP:NonFiniteSamples', ...
            'Non-finite samples detected and replaced with zeros.');
        xMono(~isfinite(xMono)) = 0;
    end

    peakAmp = max(abs(xMono));
    if peakAmp == 0
        error('AudioCleanDSP:SilentAudio', ...
            'The selected audio file is completely silent (all zeros).');
    end

    numSamples = numel(xMono);
    durationSec = numSamples / fs;
    rmsLevel = sqrt(mean(xMono.^2));

    [~, namePart, extPart] = fileparts(filePath);

    info = struct();
    info.fileName = [namePart, extPart];
    info.filePath = filePath;
    info.fs = fs;
    info.numSamples = numSamples;
    info.durationSec = durationSec;
    info.originalChannels = originalChannels;
    info.wasStereo = wasStereo;
    info.peakAmp = peakAmp;
    info.rmsLevel = rmsLevel;
end
