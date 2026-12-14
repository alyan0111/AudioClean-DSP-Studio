function result = detect_interference_tone(freqHz, magLinear, magDb, fs, fMinHz, fMaxHz)
% DETECT_INTERFERENCE_TONE Estimate dominant narrowband tone frequency from FFT.
%
%   result = detect_interference_tone(freqHz, magLinear, magDb, fs, fMinHz, fMaxHz)
%
%   Uses local spectral prominence (peak magnitude above a moving-median
%   spectral floor) within [fMinHz, fMaxHz] to locate narrowband sinusoidal
%   interference, followed by 3-point parabolic (quadratic) interpolation
%   for sub-bin frequency precision and conversion to digital angular
%   frequency:
%       omega_0 = 2 * pi * f_detected / fs   (rad/sample)
%
%   Inputs:
%       freqHz    - Single-sided FFT frequency vector (Hz).
%       magLinear - Single-sided linear FFT magnitude.
%       magDb     - Single-sided FFT magnitude in dB.
%       fs        - Sampling frequency in Hz.
%       fMinHz    - Minimum search frequency in Hz (default: 50 Hz).
%       fMaxHz    - Maximum search frequency in Hz (default: fs/2 - 20 Hz).
%
%   Output:
%       result    - Struct with fields:
%                   .fDetectedHz, .fBinHz, .omega0, .peakMagLinear,
%                   .peakMagDb, .localFloorDb, .prominenceDb,
%                   .confidence, .topFreqsHz, .topProminenceDb,
%                   .searchRangeHz

    if isempty(freqHz) || isempty(magDb)
        error('AudioCleanDSP:EmptySpectrum', ...
            'FFT spectrum is empty. Compute FFT before running detection.');
    end

    nyquistHz = fs / 2;
    if nargin < 5 || isempty(fMinHz)
        fMinHz = 50;
    end
    if nargin < 6 || isempty(fMaxHz)
        fMaxHz = max(fMinHz + 10, nyquistHz - 20);
    end

    freqHz = freqHz(:);
    magLinear = magLinear(:);
    magDb = magDb(:);

    df = freqHz(2) - freqHz(1);

    % Estimate broadband/speech spectral floor using a moving median (~120 Hz wide)
    halfWinBins = max(12, round(60 / df));
    winLen = 2 * halfWinBins + 1;
    floorDb = movmedian(magDb, winLen);

    % Compute narrowband prominence (dB above local spectral floor)
    prominenceVec = magDb - floorDb;

    % Restrict search to [fMinHz, fMaxHz] and ignore tiny numerical-noise floors
    inBand = (freqHz >= fMinHz) & (freqHz <= fMaxHz);
    if ~any(inBand)
        error('AudioCleanDSP:EmptySearchBand', ...
            'No FFT bins fall inside [%.1f, %.1f] Hz.', fMinHz, fMaxHz);
    end

    bandMaxDb = max(magDb(inBand));
    significantMask = inBand & (magDb >= (bandMaxDb - 45)) & (magDb > -90);
    if ~any(significantMask)
        significantMask = inBand;
    end

    % Score candidates by prominence among significant spectral peaks
    maskedScore = -Inf(size(prominenceVec));
    maskedScore(significantMask) = prominenceVec(significantMask);

    [~, peakIdx] = max(maskedScore);
    fBinHz = freqHz(peakIdx);

    % 3-point parabolic interpolation on magDb around peakIdx for sub-bin accuracy
    delta = 0;
    if peakIdx > 1 && peakIdx < numel(magDb)
        alpha = magDb(peakIdx - 1);
        beta  = magDb(peakIdx);
        gamma = magDb(peakIdx + 1);
        denom = alpha - 2 * beta + gamma;
        if abs(denom) > 1e-12 && denom < 0
            delta = 0.5 * (alpha - gamma) / denom;
            delta = max(-0.5, min(0.5, delta));
        end
    end

    fDetectedHz = ((peakIdx - 1) + delta) * df;
    omega0 = 2 * pi * fDetectedHz / fs;

    peakMagLinear = magLinear(peakIdx);
    peakMagDb = magDb(peakIdx);
    localFloorDb = floorDb(peakIdx);
    prominenceDb = prominenceVec(peakIdx);

    if prominenceDb >= 20
        confidence = 'High (Clear narrowband tone)';
    elseif prominenceDb >= 10
        confidence = 'Moderate (Possible tone)';
    else
        confidence = 'Low (Weak or broadband peak)';
    end

    % Collect top 3 well-separated candidate peaks (min 30 Hz spacing) for diagnostics
    minSepBins = max(1, round(30 / df));
    workScore = maskedScore;
    topFreqsHz = zeros(0, 1);
    topProminenceDb = zeros(0, 1);
    for c = 1:3
        [val, idxC] = max(workScore);
        if ~isfinite(val) || val <= 0
            break;
        end
        topFreqsHz(end+1, 1) = freqHz(idxC); %#ok<AGROW>
        topProminenceDb(end+1, 1) = val; %#ok<AGROW>
        lo = max(1, idxC - minSepBins);
        hi = min(numel(workScore), idxC + minSepBins);
        workScore(lo:hi) = -Inf;
    end

    result = struct();
    result.fDetectedHz = fDetectedHz;
    result.fBinHz = fBinHz;
    result.omega0 = omega0;
    result.peakMagLinear = peakMagLinear;
    result.peakMagDb = peakMagDb;
    result.localFloorDb = localFloorDb;
    result.prominenceDb = prominenceDb;
    result.confidence = confidence;
    result.topFreqsHz = topFreqsHz;
    result.topProminenceDb = topProminenceDb;
    result.searchRangeHz = [fMinHz, fMaxHz];
end
