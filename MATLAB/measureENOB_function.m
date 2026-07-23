


function [ENOB, SNDR] = measureENOB(bitstream, decimationFilterFn, fs_mod, fB)

    decimated_sig = decimationFilterFn(bitstream);

    decimated_sig = decimated_sig(:)'; 

    N_new = length(decimated_sig);
    window = hann(N_new)';
    
  
    V = fft(decimated_sig .* window);
    Vmag = abs(V(1:floor(N_new/2))).^2;
    

    [~, max_idx] = max(Vmag(4:end));
    signal_bin = max_idx + 3; 
    
     % Compute SNDR (Signal vs Everything else excluding DC)
    signal_power = sum(Vmag(signal_bin-1 : signal_bin+1));
    total_power = sum(Vmag(4:end)); 
    noise_power = total_power - signal_power;
    
 
    if noise_power <= 0; noise_power = 1e-12; end 
    
    SNDR = 10*log10(signal_power / noise_power);
    
    
    ENOB = (SNDR - 1.76) / 6.02;
end