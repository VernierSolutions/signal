clear all;
clc;
close all;

pbf_500KHz_61coeffs  = importdata('pbf_500KHz_61coeffs.coe');
lpf_250KHz_200coeffs = importdata('lpf_250KHz_200coeffs.fcf');

fs = 57.6e6;
f1 = 15e6;
f2 = 15e6;

coeffs = ComplexFir(f1, f2, fs, lpf_250KHz_200coeffs);
[h,w] = freqz(imag(coeffs), 1, 'whole',2001);

plot(w, 20 * log10(abs(h)))