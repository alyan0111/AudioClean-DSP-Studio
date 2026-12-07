function [freqHz, magLinear, magDb, specInfo] = compute_fft_spectrum(x, fs, windowType, nfft)
% COMPUTE_FFT_SPECTRUM Compute the single-sided FFT magnitude spectrum of a signal.
%
%   [freqHz, magLinear, magDb, specInfo] = compute_fft_spectrum(x, fs, windowType, nfft)
%
%   Mathematical formulation:
%       x_w[n] = x[n] * w[n]
%       X[k]   = sum_{n=0}^{Nfft-1} x_w[n] * exp(-j*2*pi*k*n/Nfft)
%       f[k]   = k * (fs / Nfft),   k = 0, 1, ..., floor(Nfft/2)
%
%   Single-sided amplitude normalization uses window coherent gain sum(w)
%   and doubles non-DC/non-Nyquist bins so a pure sinusoid of amplitude A
%   exhibits a linear peak near A.
%
%   Inputs:
%       x          - Real mono audio vector (N x 1).
%       fs         - Sampling frequency in Hz.
%       windowType - 'Hann' (default), 'Hamming', or 'Rectangular'.
%       nfft       - FFT length (default: max(2^nextpow2(N), 16384)).
%
%   Outputs:
%       freqHz     - Single-sided frequency axis in Hz (0 to fs/2).
%       magLinear  - Normalized single-sided linear magnitude.
%       magDb      - Magnitude in dB: 20 * log10(magLinear + 1e-12).
%       specInfo   - Struct with .nfft, .numSamples, .df, .windowType, .nyquistHz.

    if isempty(x)
        error('AudioCleanDSP:EmptySignal', 'Input signal is empty.');
    end

    if nargin < 3 || isempty(windowType)
        windowType = 'Hann';
    end

    x = double(x(:));
    N = numel(x);

    if nargin < 4 || isempty(nfft)
        nfft = max(2^nextpow2(N), 16384);
    end

    % Remove any DC offset before windowing so DC leakage does not mask low tones
    xZeroMean = x - mean(x);

    % Build analysis window without external toolbox dependencies
    n = (0:N-1).';
    switch lower(strtrim(windowType))
        case 'hann'
            if N > 1
                w = 0.5 * (1 - cos(2 * pi * n / (N - 1)));
            else
                w = 1;
            end
            winLabel = 'Hann';
        case 'hamming'
            if N > 1
                w = 0.54 - 0.46 * cos(2 * pi * n / (N - 1));
            else
                w = 1;
            end
            winLabel = 'Hamming';
        case 'rectangular'
            w = ones(N, 1);
            winLabel = 'Rectangular';
        otherwise
            error('AudioCleanDSP:InvalidWindow', ...
                'Unsupported window type "%s". Use Hann, Hamming, or Rectangular.', windowType);
    end

    xWin = xZeroMean .* w;
    coherentGainSum = sum(w);

    % Compute FFT and extract single-sided spectrum (0 to Nyquist)
    X = fft(xWin, nfft);
    numUniquePts = floor(nfft / 2) + 1;
    Xss = X(1:numUniquePts);

    magLinear = abs(Xss) / coherentGainSum;

    % Double interior bins (exclude DC bin 1, and Nyquist bin if nfft is even)
    if rem(nfft, 2) == 0
        if numUniquePts > 2
            magLinear(2:end-1) = 2 * magLinear(2:end-1);
        end
    else
        if numUniquePts > 1
            magLinear(2:end) = 2 * magLinear(2:end);
        end
    end

    freqHz = (0:numUniquePts-1).' * (fs / nfft);
    magDb = 20 * log10(magLinear + 1e-12);

    specInfo = struct();
    specInfo.nfft = nfft;
    specInfo.numSamples = N;
    specInfo.df = fs / nfft;
    specInfo.windowType = winLabel;
    specInfo.nyquistHz = fs / 2;
end
