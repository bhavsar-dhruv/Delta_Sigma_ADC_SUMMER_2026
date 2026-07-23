%% 1st order Delta-Sigma modulator - basic simulation
clear; clc; close all;

% --- Parameters ---
global OSR;
global N;
global fin_bin;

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
function [v,error] = firstorderDSM(u)
    global N;
    integ_state=0;
    v = zeros(1,N); 
    error = zeros(1,N); 
         % integrator memory
    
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
        error(n)=integ_state-v(n);
    end
    
end 

[v1,error1] = firstorderDSM(u);
[v2,error2] = firstorderDSM(-error1);

[v3,error3] = firstorderDSM(-error2);


function printENOB(v)
    global OSR;
    global N;
    global fin_bin;

    window = hann(N)';
    V = fft(v.*window);
    signal_bin = fin_bin + 1;   % MATLAB is 1-indexed, so add 1
    Vmag = abs(V(1:N/2)).^2;    % power spectrum (one-sided)
    
    signal_power = sum(Vmag(signal_bin-1:signal_bin+1));  % signal + a bit of leakage
    
    noise_power = sum(Vmag(1:round(N/(2*OSR)))) - signal_power;  % only count in-band noise (up to fB)
    
    SNDR_dB = 10*log10(signal_power/noise_power);
    ENOB = (SNDR_dB - 1.76)/6.02;
    
    fprintf('SNDR = %.2f dB, ENOB = %.2f bits\n', SNDR_dB, ENOB);
end

printENOB(v1);
 printENOB(v2);
 printENOB(v3);


Y1 = v1;

% 2. First derivative of v2: (1 - z^-1)
v2_d1 = [0, v2(1:end-1)];        % v2 delayed by 1 cycle
Y2 = v2 - v2_d1;

% 3. Second derivative of v3: (1 - z^-1)^2  =>  1 - 2z^-1 + z^-2
v3_d1 = [0, v3(1:end-1)];        % v3 delayed by 1 cycle
v3_d2 = [0, 0, v3(1:end-2)];     % v3 delayed by 2 cycles
Y3 = v3 - 2*v3_d1 + v3_d2;

Y_final = Y1 - Y2 + Y3;

%% Test the Final MASH Output
fprintf('\n--- FINAL MASH 1-1-1 OUTPUT ---\n');
printENOB(Y_final);








