function [ecg, fs, t] = load_ecg(record_name, num_samples)
% LOAD_ECG Load the first lead of an MIT-BIH record from its .dat and .hea files
%   The MIT-BIH Arrhythmia recordings are stored in WFDB format 212: two
%   12-bit two's-complement samples (one per lead) packed into 3 bytes.

    if nargin < 1
        record_name = '100';
    end
    
    % Load header to get info
    hea_file = [record_name '.hea'];
    dat_file = [record_name '.dat'];
    if ~exist(hea_file, 'file') || ~exist(dat_file, 'file')
        error('Record %s not found. Make sure %s and %s are in the folder.', ...
              record_name, dat_file, hea_file);
    end
    if isempty(regexp(fileread(hea_file), '\.dat\s+212\s', 'once'))
        error('Record %s is not stored in format 212.', record_name);
    end
    
    % Each row holds 3 bytes = one sample from each of the 2 leads
    fid = fopen(dat_file, 'r');
    raw = fread(fid, [3, inf], 'uint8')';
    fclose(fid);

    % First lead: byte 1 is the low 8 bits, low nibble of byte 2 the high 4 bits
    val = raw(:,1) + 256 * bitand(raw(:,2), 15);
    val(val > 2047) = val(val > 2047) - 4096;   % 12-bit two's complement

    % Convert to mV (gain = 200 adu/mV, zero level = 1024, from the .hea file)
    ecg = (val - 1024) / 200;
    ecg = ecg(:);                     % Make sure it's a column vector
    
    fs = 360;                         % Sampling frequency
    
    if nargin > 1 && num_samples > 0
        ecg = ecg(1:min(num_samples, length(ecg)));
    end
    
    t = (0:length(ecg)-1)' / fs;
    
    fprintf('✅ Successfully loaded Record %s\n', record_name);
    fprintf('   Length: %d samples (%.2f seconds)\n', length(ecg), length(ecg)/fs);
    fprintf('   Sampling Rate: %d Hz\n', fs);
end