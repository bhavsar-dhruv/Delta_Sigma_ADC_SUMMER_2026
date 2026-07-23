clear; clc; close all;   % absolutely critical - wipes any stale N/v/bits_01 from earlier work

order = 2; OSR = 512; CIC_stages = 3; Wout = 20;
num_output_samples = 50;
N = OSR * num_output_samples;      % MUST be exactly 25600 - print and verify below

amp = 0.5;
N = 25600;
fB_bins = floor(N/(2*OSR));
fin_bin = round(fB_bins/2);   % = 13

fprintf('Using N = %d \n', N);   % sanity check before proceeding

v = generateDSMOutput(order, OSR, N, amp, fin_bin);
bits_01 = double(v > 0);
fprintf('bits_01 length = %d \n', length(bits_01));

fid = fopen('modulator_bitstream.txt', 'w');
for i = 1:length(bits_01)
    fprintf(fid, '%d\n', bits_01(i));
end
fclose(fid);

golden_out = cic_decimator_fixedpoint(bits_01, OSR, CIC_stages, Wout);
fprintf('golden_out length = %d \n', length(golden_out));

fid = fopen('golden_output.txt', 'w');
for i = 1:length(golden_out)
    fprintf(fid, '%d\n', golden_out(i));
end
fclose(fid);

fprintf('First 20 bits: ');
fprintf('%d ', bits_01(1:20));
fprintf('\n');


function out20 = cic_decimator_fixedpoint(bitstream_01, R, N_stages, Wout)


    % bitstream_01: your raw 0/1 bitstream
    % R: decimation factor, N_stages: CIC order, Wout: desired output bits (20)

    x = int64(bitstream_01)*2 - 1;   % map 0/1 -> -1/+1, as int64 (plenty of headroom to inspect)

    % --- Integrators (full precision int64, just like an oversized register) ---
    for i = 1:N_stages
        x = cumsum(x);              % values will visibly grow toward R^N_stages here
    end

    fprintf('Max accumulator value before decimation: %d (needs %d bits)\n', ...
             max(abs(x)), ceil(log2(double(max(abs(x)))+1))+1);

    % --- Decimate ---
    x = x(R:R:end);

    % --- Combs ---
    for i = 1:N_stages
        x = [x(1), diff(x)];
    end

    % --- Output stage: shift down to Wout bits directly (NOT full R^N division) ---
    growth_bits = N_stages * log2(R);
    shift_amount = round(growth_bits - (Wout - 1));
    rounding_const = int64(2^(shift_amount-1));
    out20 = bitshift(x + rounding_const, -shift_amount);   % this IS the hardware shift-and-round
end


function v = generateDSMOutput(order, OSR, N, amp, fin_bin)



    NTF = synthesizeNTF(order, OSR, 1);
    form = 'CRFB';
    [a, g, b, c] = realizeNTF(NTF, form);
    ABCD = stuffABCD(a, g, b, c, form);
    [ABCD, ~] = scaleABCD(ABCD, 2);   % nlev=2
    fin = fin_bin/N;
    u = amp*sin(2*pi*fin*(0:N-1));
    v = simulateDSM(u, ABCD, 2);
end