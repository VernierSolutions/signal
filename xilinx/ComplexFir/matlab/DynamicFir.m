
clc;
clear all;

N = 61;
N = (0:N-1);
piN = 2*pi*N;
fc = 0.2;


arg1 = piN*fc;
arg2 = arg1(2:end) - arg1(1:end-1);

cos_1 = cos(arg1);
cos_2 = cos(arg2);