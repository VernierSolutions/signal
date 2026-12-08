# -*- coding: utf-8 -*-
"""
Created on Mon Sep 11 09:59:38 2023

@author: druiz
"""

import numpy as np
from scipy import signal
import matplotlib.pyplot as plt

def bpf(Fs, F, bits):

    lpf = np.loadtxt("lpf_125KHz_130KHz_200coeffs.fcf")[:-1]
    N = len(lpf)
    ax_N = np.arange(0, N)
    norm = 2 ** (bits - 1)
    
    Fc = F / Fs
    Fc = np.reshape(np.repeat(Fc, N), [len(F), N]).T
    
    arg = np.reshape(np.repeat(-1j*2*np.pi*ax_N, np.shape(Fc)[1]), [N, len(F)])
    arg = np.exp(arg * Fc)
    
    lpf = np.reshape(np.repeat(lpf, len(F)), [N, len(F)])
    bpf = np.round(norm * np.sum(lpf * arg, 1))
    
    coeff_arr_r = np.zeros(256, dtype=np.int32)
    coeff_arr_i = np.zeros(256, dtype=np.int32)
    coeff_arr_r[0:len(bpf)] = np.real(bpf).astype(np.int32)
    coeff_arr_i[0:len(bpf)] = np.imag(bpf).astype(np.int32)
    coeffs = [coeff_arr_r, coeff_arr_i]
    
    # fxd_bpf_fc2 = np.round(bpf * norm)
    
    '''
    bpf_fc1 = np.exp(-1j*2*np.pi*ax_N*Fc_1) * lpf
    bpf_fc2 = np.exp(-1j*2*np.pi*ax_N*Fc_2) * lpf    
    
    norm = 2 ** (bits - 1)
    fxd_bpf_fc1 = np.round(bpf_fc1 * norm)
    fxd_bpf_fc2 = np.round(bpf_fc2 * norm)
    bpf = fxd_bpf_fc1 + fxd_bpf_fc2
    
    coeff_arr_r = np.zeros(256, dtype=np.int32)
    coeff_arr_i = np.zeros(256, dtype=np.int32)
    
    coeff_arr_r[0:len(bpf)] = np.real(bpf).astype(np.int32)
    coeff_arr_i[0:len(bpf)] = np.imag(bpf).astype(np.int32)
    coeffs = [coeff_arr_r, coeff_arr_i]
    '''
    return coeffs, arg

def write_coeffs(coeffs, base="bin"):
    i = 0
    if base == "bin":
        coeffs_ri = np.zeros(len(coeffs[0]), dtype=object)
    else:
        coeffs_ri = np.zeros(len(coeffs[0]), dtype=np.int64)
    
    for coef_r, coef_i in zip(coeffs[0], coeffs[1]):
        coef_r_bin = int2bin(coef_r, nbits=16, bstring="")
        coef_i_bin = int2bin(coef_i, nbits=16, bstring="")
        if base == "bin":
            coeffs_ri[i] = coef_r_bin + coef_i_bin
        else:
            coeffs_ri[i] = int(coef_r_bin + coef_i_bin, 2)
        i = i + 1
    return coeffs_ri

def int2bin(x, nbits=32, bstring=""):
    xbin = bin(x if x >= 0 else x + (1 << nbits))[2::]    
    fill = ""
    if len(xbin) < nbits:
        if x >= 0:
            fill = (nbits - len(xbin)) * "0"
        else:
            fill = (nbits - len(xbin)) * "1"            
    xbin = fill + xbin
    return xbin

def plot_filt(Fs, coeffs):
    # w, h = signal.freqz(np.real(coeffs), worN=2**15, fs=Fs)
    w, h = signal.freqz(np.real(coeffs), worN=2**15, fs=Fs)
    fig, ax1 = plt.subplots()
    ax1.set_title('Digital filter frequency response')
    
    ax1.plot(w, 20 * np.log10(abs(h)), 'b')
    ax1.set_ylabel('Amplitude [dB]', color='b')
    ax1.set_xlabel('Frequency [rad/sample]')
    
    ax2 = ax1.twinx()
    angles = np.unwrap(np.angle(h))
    ax2.plot(w, angles, 'g')
    ax2.set_ylabel('Angle (radians)', color='g')
    ax2.grid(True)
    ax2.axis('tight')
    plt.show()

base = "bin"
Fs = 15.84e6
f1 = 2e6
f2 = 1.1e6
f3 = 2.88e6
Fg = 650e3
ch = 4

# coeffs = bpf(Fs, f1, f2, 17)

lpf = np.loadtxt("lpf_125KHz_130KHz_200coeffs.fcf")[:-1]
F = np.array([f1, f2])
coeffs, arg = bpf(Fs, F, 17)
coeffs_ri = write_coeffs(coeffs, base=base)
plot_filt(Fs, coeffs[1])
plot_filt(Fs, lpf)
np.savetxt("bpf_real.coe", coeffs[0], fmt='%i')
np.savetxt("bpf_imag.coe", coeffs[1], fmt='%i')
# print(np.log2(max(coeffs_ri)))