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


function [ENOB, SNDR] = measureENOB(bitstream, decimationFilterFn, fs_mod, fB)
    % 1. Run the bitstream through the time-domain decimation filter
    decimated_sig = decimationFilterFn(bitstream);
    
    % Force row vector
    decimated_sig = decimated_sig(:)'; 
    
    % 2. Setup FFT for the slow, downsampled signal
    N_new = length(decimated_sig);
    window = blackmanharris(N_new)';
    
    % 3. Take FFT
    V = fft(decimated_sig .* window);
    Vmag = abs(V(1:floor(N_new/2))).^2;
    
    % 4. Locate the signal bin dynamically (ignore DC bins 1-3)
    [~, max_idx] = max(Vmag(4:end));
    signal_bin = max_idx + 3; 
    
    % 5. Compute SNDR (Signal vs Everything else excluding DC)
    signal_power = sum(Vmag(signal_bin-4 : signal_bin+4));
    total_power = sum(Vmag(4:end)); 
    noise_power = total_power - signal_power;
    
    % Prevent log of zero/negative if filter is too perfect
    if noise_power <= 0; noise_power = 1e-12; end 
    
    SNDR = 10*log10(signal_power / noise_power);
    
    % 6. Convert to ENOB
    ENOB = (SNDR - 1.76) / 6.02;
end



function y = idealDecimate(bitstream, OSR)
    factors = factor(OSR);   % e.g. factor(724) = [2 2 181]
    y = bitstream;
    for i = 1:length(factors)
        y = decimate(y, factors(i), 'fir');
    end
end

function out = cic_decimator(bitstream, R, N_stages)
   
     doesn't truncate the math.
    x = double(bitstream);
    
    
    for i = 1:N_stages
        x = cumsum(x);
    end
    
    
    x = x(1:R:end);
    
   
    for i = 1:N_stages
        % diff(x) takes the derivative. We pad with x(1) to keep array size consistent.
        x = [x(1), diff(x)]; 
    end
    
   
    out = x / (R^N_stages);
end

function [v,error] = firstorderDSM(u,N)
  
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

function v=mesh_3( OSR, N, amp, fin_bin);
    fin = fin_bin/N;
    u = amp*sin(2*pi*fin*(0:N-1));

[v1,error1] = firstorderDSM(u,N);
[v2,error2] = firstorderDSM(-error1,N);

[v3,error3] = firstorderDSM(-error2,N);

Y1 = v1;

% 2. First derivative of v2: (1 - z^-1)
v2_d1 = [0, v2(1:end-1)];        % v2 delayed by 1 cycle
Y2 = v2 - v2_d1;

% 3. Second derivative of v3: (1 - z^-1)^2  =>  1 - 2z^-1 + z^-2
v3_d1 = [0, v3(1:end-1)];        % v3 delayed by 1 cycle
v3_d2 = [0, 0, v3(1:end-2)];     % v3 delayed by 2 cycles
Y3 = v3 - 2*v3_d1 + v3_d2;

v = Y1 - Y2 + Y3;
end


orders = [1 2 3];                    
OSR_list = [512 724 1024 1448 2048];
fs_mod = 2.048e6;
amp = 0.5;

ENOB_results = zeros(length(orders), length(OSR_list));

for oi = 1:length(orders)
    order = orders(oi);
    for ki = 1:length(OSR_list)
        OSR = OSR_list(ki);
        
        N = OSR * 2048;                     
        fB_bins = floor(N/(2*OSR)); 
        fin_bin = 17;


        v = generateDSMOutput(order, OSR, N, amp, fin_bin);
       
         fB_hz = fs_mod/(2*OSR);            % actual signal bandwidth in Hz for this OSR
         decimationFilterFn = @(bitstream) idealDecimate(bitstream, OSR);
         [ENOB, ~] = measureENOB(v, decimationFilterFn, fs_mod, fB_hz);
        % 
        %hardware_cic_filter = @(x) cic_decimator(x, OSR, 3);
        %[ENOB, ~] = measureENOB(v, hardware_cic_filter, fs_mod, fB_hz);
         ENOB_results(oi, ki) = ENOB;
         fprintf('Order=%d, OSR=%d (fs_out=%.0f Hz) --> ENOB=%.2f\n', ...
                  order, OSR, fs_mod/(2*OSR), ENOB);
    end
end


    for ki = 1:length(OSR_list)
        OSR = OSR_list(ki);
        N = OSR * 2048;                     
        fB_bins = floor(N/(2*OSR)); 
        fin_bin = 17;
        v=mesh_3( OSR, N, amp, fin_bin);
        fB_hz = fs_mod/(2*OSR); 
        hardware_cic_filter = @(x) cic_decimator(x, OSR, 3);
        [ENOB, ~] = measureENOB(v, hardware_cic_filter, fs_mod, fB_hz);
         ENOB_results(oi, ki) = ENOB;
         fprintf('Order=Mash 1-1-1, OSR=%d (fs_out=%.0f Hz) --> ENOB=%.2f\n', ...
                  OSR, fs_mod/(2*OSR), ENOB); 
    end



    