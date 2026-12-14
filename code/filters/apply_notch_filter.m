function [yFiltered, outInfo] = apply_notch_filter(xInput, b, a, fs, saveDir, filterLabel)
% APPLY_NOTCH_FILTER Filter audio with the designed 2nd-order IIR notch filter.
%
%   [yFiltered, outInfo] = apply_notch_filter(xInput, b, a, fs, saveDir, filterLabel)
%
%   Implements the causal difference equation:
%       y[n] = b0*x[n] + b1*x[n-1] + b2*x[n-2] - a1*y[n-1] - a2*y[n-2]
%   via MATLAB's base filter(b, a, xInput) function.
%
%   Inputs:
%       xInput      - Input (corrupted or unseen) mono audio vector (N x 1).
%       b, a        - Notch filter numerator and denominator coefficients.
%       fs          - Sampling frequency in Hz.
%       saveDir     - Optional directory to save filtered WAV output.
%       filterLabel - Optional tag for output filename (e.g. '1000Hz').
%
%   Outputs:
%       yFiltered   - Filtered mono audio column vector (N x 1).
%       outInfo     - Struct with .numSamples, .peakAmp, .rmsLevel,
%                     .wasClipped, .savedPath.

    if isempty(xInput)
        error('AudioCleanDSP:EmptyInput', ...
            'Input audio is empty. Load or corrupt audio first.');
    end

    if isempty(b) || isempty(a)
        error('AudioCleanDSP:NoFilter', ...
            'Filter coefficients are empty. Design the notch filter first.');
    end

    if max(abs(roots(a))) >= 1.0
        error('AudioCleanDSP:UnstableFilter', ...
            'Filter is unstable (pole magnitude >= 1). Adjust pole radius r < 1.');
    end

    xInput = double(xInput(:));
    yFiltered = filter(b, a, xInput);

    peakAmp = max(abs(yFiltered));
    rmsLevel = sqrt(mean(yFiltered .^ 2));
    wasClipped = peakAmp > 1.0;

    savedPath = '';
    if nargin >= 5 && ~isempty(saveDir)
        if ~isfolder(saveDir)
            mkdir(saveDir);
        end
        if nargin < 6 || isempty(filterLabel)
            filterLabel = 'notch';
        end
        fileName = sprintf('cleaned_%s.wav', filterLabel);
        savedPath = fullfile(saveDir, fileName);

        if wasClipped
            audiowrite(savedPath, yFiltered / peakAmp, fs);
        else
            audiowrite(savedPath, yFiltered, fs);
        end
    end

    outInfo = struct();
    outInfo.numSamples = numel(yFiltered);
    outInfo.peakAmp = peakAmp;
    outInfo.rmsLevel = rmsLevel;
    outInfo.wasClipped = wasClipped;
    outInfo.savedPath = savedPath;
end
