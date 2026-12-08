function [I_filt, Q_filt] = ComplexFirFPGA(coeffs, I, Q)

    Xr = I;
    Xi = Q;
    Hr = real(coeffs);
    Hi = imag(coeffs);
    
    XrHr = conv(Xr, Hr);
    XiHr = conv(Xi, Hr);
    XrHi = conv(Xr, Hi);
    XiHi = conv(Xi, Hi);
    
    I_filt = XrHr - XiHi;
    Q_filt = XrHi + XiHr;

end