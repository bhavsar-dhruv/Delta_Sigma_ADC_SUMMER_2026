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