%% 2nd and 3rd order using delsig toolbox (ABCD workaround for MEX issue)
clear; clc; close all;

OSR = 128;
order = 3;              % change this to 2 for 2nd order
N = 8192;
amp = 0.5;
fin_bin = 21;
nlev = 2;                


NTF = synthesizeNTF(order, OSR, 1);


form = 'CRFB';                          % Cascade-of-Resonators, FeedBack form (standard choice)
[a, g, b, c] = realizeNTF(NTF, form);   % get loop-filter coefficients from the NTF
ABCD = stuffABCD(a, g, b, c, form);     % build the state-space ABCD matrix


[ABCD, umax] = scaleABCD(ABCD, nlev);
fprintf('Max stable input amplitude for this modulator: %.3f\n', umax);


fin = fin_bin/N;
u = amp*sin(2*pi*fin*(0:N-1));


v = simulateDSM(u, ABCD, nlev);


window = hann(N)';
spec = fft(v.*window)/(N/4);
f_axis = (0:N-1)/N;
figure;
plotSpectrum(spec(1:N/2), fin_bin, 'b');
title(sprintf('%dth order DSM spectrum, OSR=%d', order, OSR));


fB = ceil(N/(2*OSR));

snr = calculateSNR(spec(1:fB), fin_bin);
ENOB = (snr - 1.76)/6.02;
fprintf('Order=%d, OSR=%d --> SNR=%.2f dB, ENOB=%.2f bits\n', order, OSR, snr, ENOB);






