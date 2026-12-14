function [b, a, filterInfo] = design_notch_filter(fNotchHz, fs, poleRadius)
% DESIGN_NOTCH_FILTER Design a 2nd-order IIR digital notch filter.
%
%   [b, a, filterInfo] = design_notch_filter(fNotchHz, fs, poleRadius)
%
%   Mathematical derivation:
%       omega_0 = 2 * pi * fNotchHz / fs
%       Zeros on the unit circle at z = exp(+/- j * omega_0):
%           B_raw(z) = 1 - 2*cos(omega_0)*z^-1 + z^-2
%       Poles inside the unit circle at z = r * exp(+/- j * omega_0):
%           A(z)     = 1 - 2*r*cos(omega_0)*z^-1 + r^2*z^-2
%       DC unity-gain normalization:
%           G = (1 - 2*r*cos(omega_0) + r^2) / (2 * (1 - cos(omega_0)))
%       Transfer function:
%           H(z) = G * (1 - 2*cos(omega_0)*z^-1 + z^-2) / ...
%                      (1 - 2*r*cos(omega_0)*z^-1 + r^2*z^-2)
%
%   Stability condition:
%       Causal IIR filter is BIBO stable iff all poles satisfy |p| = r < 1.
%
%   Inputs:
%       fNotchHz   - Notch center frequency in Hz (0 < fNotchHz < fs/2).
%       fs         - Sampling frequency in Hz.
%       poleRadius - Pole radius r in (0, 1), e.g. 0.98 (default).
%                    Approximate -3 dB bandwidth: bw_Hz ~= (1 - r) * fs / pi.
%
%   Outputs:
%       b, a       - Numerator and denominator coefficient vectors [1 x 3].
%       filterInfo - Struct with .omega0, .zeros, .poles, .isStable,
%                    .bw3dBHz, .freqHz, .magDb, .phaseDeg, .notchDepthDb.

    if nargin < 3 || isempty(poleRadius)
        poleRadius = 0.98;
    end

    nyquistHz = fs / 2;
    if ~isscalar(fNotchHz) || ~isfinite(fNotchHz) || fNotchHz <= 0 || fNotchHz >= nyquistHz
        error('AudioCleanDSP:InvalidNotchFreq', ...
            'Notch frequency must be strictly between 0 and Nyquist (%.1f Hz).', nyquistHz);
    end

    if ~isscalar(poleRadius) || ~isfinite(poleRadius) || poleRadius <= 0 || poleRadius >= 1
        error('AudioCleanDSP:InvalidPoleRadius', ...
            'Pole radius r must satisfy 0 < r < 1 for BIBO stability.');
    end

    omega0 = 2 * pi * fNotchHz / fs;
    cosW0 = cos(omega0);

    % Unity-gain normalization at DC (z = 1)
    denomDC = 2 * (1 - cosW0);
    if abs(denomDC) < 1e-12
        gainG = (1 + poleRadius^2) / 2;
    else
        gainG = (1 - 2 * poleRadius * cosW0 + poleRadius^2) / denomDC;
    end

    b = gainG * [1, -2 * cosW0, 1];
    a = [1, -2 * poleRadius * cosW0, poleRadius^2];

    % Compute poles, zeros, and verify stability |p| < 1
    zZeros = roots(b);
    zPoles = roots(a);
    maxPoleMag = max(abs(zPoles));
    isStable = maxPoleMag < 1.0;

    % Approximate -3 dB notch bandwidth in Hz
    bw3dBHz = (1 - poleRadius) * fs / pi;

    % Evaluate frequency response H(e^{j*omega}) over [0, fs/2] (4096 points)
    numPts = 4096;
    freqHz = linspace(0, nyquistHz, numPts).';
    omegaVec = 2 * pi * freqHz / fs;
    zInv = exp(-1j * omegaVec);
    zInv2 = zInv .^ 2;

    H = (b(1) + b(2) * zInv + b(3) * zInv2) ./ ...
        (a(1) + a(2) * zInv + a(3) * zInv2);

    magLinear = abs(H);
    magDb = 20 * log10(magLinear + 1e-12);
    phaseDeg = rad2deg(unwrap(angle(H)));

    % Exact depth at fNotchHz
    z0Inv = exp(-1j * omega0);
    H0 = (b(1) + b(2) * z0Inv + b(3) * z0Inv^2) / ...
         (a(1) + a(2) * z0Inv + a(3) * z0Inv^2);
    notchDepthDb = 20 * log10(abs(H0) + 1e-12);

    filterInfo = struct();
    filterInfo.fNotchHz = fNotchHz;
    filterInfo.fs = fs;
    filterInfo.omega0 = omega0;
    filterInfo.poleRadius = poleRadius;
    filterInfo.gainG = gainG;
    filterInfo.b = b;
    filterInfo.a = a;
    filterInfo.zeros = zZeros;
    filterInfo.poles = zPoles;
    filterInfo.maxPoleMag = maxPoleMag;
    filterInfo.isStable = isStable;
    filterInfo.bw3dBHz = bw3dBHz;
    filterInfo.freqHz = freqHz;
    filterInfo.magLinear = magLinear;
    filterInfo.magDb = magDb;
    filterInfo.phaseDeg = phaseDeg;
    filterInfo.notchDepthDb = notchDepthDb;
end
