function [xCorrupt, interferenceTone, info] = add_sinusoidal_interference(xClean, fs, fInterf, ampInterf, saveDir)
% ADD_SINUSOIDAL_INTERFERENCE Corrupt clean mono audio with a sinusoidal tone.
%
%   [xCorrupt, interferenceTone, info] = add_sinusoidal_interference(xClean, fs, fInterf, ampInterf, saveDir)
%
%   Mathematical model:
%       i[n]        = A * sin(2 * pi * f0 * n / fs)
%       x_corrupt[n] = x_clean[n] + i[n]
%
%   Inputs:
%       xClean    - Clean mono audio column vector.
%       fs        - Sampling frequency in Hz.
%       fInterf   - Interference frequency f0 in Hz (0 < f0 < fs/2).
%       ampInterf - Interference amplitude A (> 0).
%       saveDir   - Optional directory to save corrupted WAV file.
%
%   Outputs:
%       xCorrupt         - Corrupted audio vector (N x 1).
%       interferenceTone - Pure sinusoidal interference vector i[n] (N x 1).
%       info             - Struct with Nyquist check, input SNR (dB),
%                          clipping status, and optional saved WAV path.

    if isempty(xClean)
        error('AudioCleanDSP:NoCleanAudio', ...
            'Clean audio is empty. Load or generate audio first.');
    end

    nyquistHz = fs / 2;
    if ~isscalar(fInterf) || ~isfinite(fInterf) || fInterf <= 0 || fInterf >= nyquistHz
        error('AudioCleanDSP:InvalidFrequency', ...
            'Interference frequency must be strictly between 0 and Nyquist (%.1f Hz).', nyquistHz);
    end

    if ~isscalar(ampInterf) || ~isfinite(ampInterf) || ampInterf <= 0
        error('AudioCleanDSP:InvalidAmplitude', ...
            'Interference amplitude must be a positive number.');
    end

    xClean = xClean(:);
    N = numel(xClean);
    n = (0:N-1).';

    % Generate discrete-time sinusoidal interference: i[n] = A * sin(2*pi*f0*n/fs)
    interferenceTone = ampInterf * sin(2 * pi * fInterf * (n / fs));
    xCorrupt = xClean + interferenceTone;

    % Check for clipping beyond [-1, 1] before optional WAV export
    peakCorrupt = max(abs(xCorrupt));
    wasClipped = peakCorrupt > 1.0;

    % Compute true input SNR before filtering:
    % SNR_in = 10 * log10( sum(x_clean^2) / sum(i^2) )
    cleanPower = sum(xClean .^ 2);
    interfPower = sum(interferenceTone .^ 2);
    if interfPower > 0
        inputSnrDb = 10 * log10(cleanPower / interfPower);
    else
        inputSnrDb = Inf;
    end

    savedPath = '';
    if nargin >= 5 && ~isempty(saveDir)
        if ~isfolder(saveDir)
            mkdir(saveDir);
        end
        fileName = sprintf('corrupted_%dHz_A%.2f.wav', round(fInterf), ampInterf);
        savedPath = fullfile(saveDir, fileName);

        % Scale down only the exported WAV if it would clip audiowrite
        if wasClipped
            audiowrite(savedPath, xCorrupt / peakCorrupt, fs);
        else
            audiowrite(savedPath, xCorrupt, fs);
        end
    end

    info = struct();
    info.fInterf = fInterf;
    info.ampInterf = ampInterf;
    info.nyquistHz = nyquistHz;
    info.peakCorrupt = peakCorrupt;
    info.wasClipped = wasClipped;
    info.inputSnrDb = inputSnrDb;
    info.savedPath = savedPath;
end
