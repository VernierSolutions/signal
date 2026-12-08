function coefs = ComplexFir(f1, f2, fs, lpf_coeffs)

    N = length(lpf_coeffs);
    f = (f1 + f2) / 2;
    fc = f / fs;
    
    shift = exp(-1j*fc*(0:N-1)*2*pi)';
    coefs = lpf_coeffs .* shift;

end