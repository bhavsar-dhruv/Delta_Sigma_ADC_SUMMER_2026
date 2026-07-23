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