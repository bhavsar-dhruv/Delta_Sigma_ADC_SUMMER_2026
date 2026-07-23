%% 1st order Delta-Sigma modulator - basic simulation
clear; clc; close all;

% --- Parameters ---
OSR = 128;
N = 8192;
fB = 1;
fs = 2*fB*OSR;
fin_bin = 17;
fin = fin_bin/N*fs;
amp = 0.5;

t = 0:N-1;
u = amp*sin(2*pi*fin*t/fs);

% --- 1st order DSM loop ---
v = zeros(1,N);      % output bitstream (+1 or -1)
integ_state = 0;     % integrator memory

for n = 1:N
    if n == 1
        fb = 0;                     % no feedback yet on first sample
    else
        fb = v(n-1);                % feedback = previous output
    end
    integ_state = integ_state + u(n) - fb;   % integrator: accumulate (input - feedback)
    if integ_state >= 0
        v(n) = 1;
    else
        v(n) = -1;
    end
end

% --- Look at it ---
figure;
subplot(2,1,1);
stairs(t(1:200), v(1:200)); ylim([-1.5 1.5]);
title('1st order DSM output bitstream (zoomed in)');

subplot(2,1,2);
window = hann(N)';
V = fft(v.*window);
f_axis = (0:N-1)/N*fs;
semilogx(f_axis(1:N/2), 20*log10(abs(V(1:N/2))));
xlabel('Frequency'); ylabel('dB'); title('Output spectrum'); grid on;




%% ENOB measurement (quick check)
signal_bin = fin_bin + 1;   % MATLAB is 1-indexed, so add 1
Vmag = abs(V(1:N/2)).^2;    % power spectrum (one-sided)

signal_power = sum(Vmag(signal_bin-1:signal_bin+1));  % signal + a bit of leakage
noise_power = sum(Vmag(1:round(N/(2*OSR)))) - signal_power;  % only count in-band noise (up to fB)

SNDR_dB = 10*log10(signal_power/noise_power);
ENOB = (SNDR_dB - 1.76)/6.02;

fprintf('SNDR = %.2f dB, ENOB = %.2f bits\n', SNDR_dB, ENOB);



