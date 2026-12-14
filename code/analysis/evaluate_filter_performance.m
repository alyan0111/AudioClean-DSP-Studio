function metrics = evaluate_filter_performance(xInput, yFiltered, fs, fNotchHz, b, a, xClean)
% EVALUATE_FILTER_PERFORMANCE Compute suppression, SNR, and distortion metrics.
%
%   metrics = evaluate_filter_performance(xInput, yFiltered, fs, fNotchHz, b, a, xClean)
%
%   Computes:
%     1. Spectral tone attenuation at fNotchHz (works with or without xClean):
%          Attenuation_dB = M_in_dB(fNotch) - M_out_dB(fNotch)
%     2. When clean reference xClean is provided (Controlled Experiment Mode):
%          - Input SNR (dB), Output SNR (dB), SNR Improvement (dB)
%          - Desired-audio distortion (%) by passing xClean through H(z)
%          - Desired-audio Signal-to-Distortion Ratio (SDR, dB)
%          - Waveform correlation coefficient with xClean
%
%   Inputs:
%       xInput    - Input (corrupted or unseen) signal vector.
%       yFiltered - Filtered output signal vector.
%       fs        - Sampling frequency in Hz.
%       fNotchHz  - Notch center frequency in Hz.
%       b, a      - Notch filter coefficients.
%       xClean    - Optional clean reference signal ([] if unseen demo mode).
%
%   Output:
%       metrics   - Struct with all measured values and residual error vectors.

    if isempty(xInput) || isempty(yFiltered)
        error('AudioCleanDSP:MissingSignals', ...
            'Both input and filtered signals are required.');
    end

    xInput = double(xInput(:));
    yFiltered = double(yFiltered(:));

    % 1. Spectral Attenuation around fNotchHz (+/- 5 Hz window)
    [fHz, ~, magInDb, sInfo] = compute_fft_spectrum(xInput, fs, 'Hann');
    [~, ~, magOutDb] = compute_fft_spectrum(yFiltered, fs, 'Hann', sInfo.nfft);

    bandMask = abs(fHz - fNotchHz) <= 5.0;
    if ~any(bandMask)
        [~, nearestIdx] = min(abs(fHz - fNotchHz));
        bandMask = false(size(fHz));
        bandMask(nearestIdx) = true;
    end

    toneBeforeDb = max(magInDb(bandMask));
    toneAfterDb = max(magOutDb(bandMask));
    toneAttenuationDb = toneBeforeDb - toneAfterDb;

    metrics = struct();
    metrics.fNotchHz = fNotchHz;
    metrics.toneBeforeDb = toneBeforeDb;
    metrics.toneAfterDb = toneAfterDb;
    metrics.toneAttenuationDb = toneAttenuationDb;
    metrics.hasCleanRef = false;
    metrics.inputSnrDb = NaN;
    metrics.outputSnrDb = NaN;
    metrics.snrImprovementDb = NaN;
    metrics.distortionPercent = NaN;
    metrics.desiredSdrDb = NaN;
    metrics.correlation = NaN;
    metrics.residualError = yFiltered - xInput;

    % 2. Reference-based SNR & Desired-Signal Distortion (when xClean exists)
    if nargin >= 7 && ~isempty(xClean) && numel(xClean) == numel(yFiltered)
        xClean = double(xClean(:));
        cleanEnergy = sum(xClean .^ 2);

        if cleanEnergy > 0
            metrics.hasCleanRef = true;

            errIn = xInput - xClean;
            errOut = yFiltered - xClean;
            inNoiseEnergy = sum(errIn .^ 2);
            outNoiseEnergy = sum(errOut .^ 2);

            if inNoiseEnergy > 0
                metrics.inputSnrDb = 10 * log10(cleanEnergy / inNoiseEnergy);
            else
                metrics.inputSnrDb = Inf;
            end

            if outNoiseEnergy > 0
                metrics.outputSnrDb = 10 * log10(cleanEnergy / outNoiseEnergy);
            else
                metrics.outputSnrDb = Inf;
            end

            if isfinite(metrics.inputSnrDb) && isfinite(metrics.outputSnrDb)
                metrics.snrImprovementDb = metrics.outputSnrDb - metrics.inputSnrDb;
            end

            % Isolate pure filter distortion on desired audio: y_clean = H(z)*x_clean
            yCleanFiltered = filter(b, a, xClean);
            distErr = yCleanFiltered - xClean;
            distEnergy = sum(distErr .^ 2);

            metrics.distortionPercent = 100 * sqrt(distEnergy / cleanEnergy);
            if distEnergy > 0
                metrics.desiredSdrDb = 10 * log10(cleanEnergy / distEnergy);
            else
                metrics.desiredSdrDb = Inf;
            end

            % Normalized correlation between filtered output and clean audio
            xc = xClean - mean(xClean);
            yf = yFiltered - mean(yFiltered);
            denom = norm(xc) * norm(yf);
            if denom > 0
                metrics.correlation = dot(xc, yf) / denom;
            end

            metrics.residualError = errOut;
        end
    end
end
