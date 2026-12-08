clear all;
clc;
close all;

pbf_500KHz_61coeffs  = importdata('pbf_500KHz_61coeffs.coe');
lpf_250KHz_200coeffs = importdata('lpf_250KHz_200coeffs.fcf');
N = 32;
fs = 7.2e6;
f1 = 1.5e6;
f2 = 1.6e6;
f = (f1 + f2) / 2;
fc = f / fs;

arg1 = fc*(0:N-1)*2*pi;

shift = exp(-1j*arg1)';
shift_cos_arg1 = real(shift);
shift_sin_arg1 = imag(shift);


coeffs = ComplexFir(f1, f2, fs, lpf_250KHz_200coeffs);
WriteCoeffs('FIR_500KHz', coeffs);

arg2 = mod(arg1, 2*pi);
shift_cos_arg2 = cos(arg2)';
shift_sin_arg2 = sin(arg2)';

arg3 = [arg1 - arg2; (0:N-1)];
