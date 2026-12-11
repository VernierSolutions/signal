#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Created on Tue Dec  8 05:07:17 2026

@author: verniersolutions
"""

import numpy as np
from numpy.fft import fft, fftshift, fftfreq, rfft
from matplotlib import pyplot as plt
from scipy.signal import windows

# Library for generate a PBSR with Galois LSFR
from PNn import c_galois_lfsr, poly

# Generates a PSBR of l bits with initial seed and config in taps array
def gen_psbr(l, taps, seed):
    psbr = c_galois_lfsr(l, taps, seed)
    return psbr


# Calc the SFDR of a signal
def calc_sfdr(signal, fs, guard_bins=5):
    n = len(signal)
    win = windows.blackmanharris(n)
    spec_db = 20 * np.log10(np.abs(rfft(signal * win)) + 1e-15)

    # DC excluded
    spec_search = spec_db.copy()
    spec_search[:guard_bins + 1] = -np.inf

    idx_fund = int(np.argmax(spec_search))
    fund_db = spec_search[idx_fund]

    # Main lobule excluded
    lo = max(0, idx_fund - guard_bins)
    hi = min(len(spec_search), idx_fund + guard_bins + 1)
    spec_search[lo:hi] = -np.inf

    spur_db = float(np.max(spec_search))
    return fund_db - spur_db, idx_fund, spur_db

# Just a helper function to plot the FFT and temporal signal
def print_fft(FS, F, signal):
    
    t_axis = np.linspace(0, len(signal) / FS, len(signal))
    
    flat_top = windows.flattop(len(signal))
    signal = signal * flat_top
    
    fft_y = 20 * np.log10(abs(fftshift(fft(signal*flat_top))))
    fft_x = fftshift(fftfreq(len(signal), d=1 / FS))
    
    
    max_left  = int(np.argmax(fft_y[0:int(len(fft_y) / 2)]))
    max_right = np.argmax(fft_y[int(len(fft_y) /2):int(len(fft_y))])
    max_right = int(max_right + len(fft_y) / 2)
    
    f1 = fft_x[max_left]
    f2 = fft_x[max_right]
    
    plt.figure()
    
    plt.subplot(2,1,1)
    plt.plot(fft_x, fft_y)
    plt.grid()
    plt.title("Frequencies at: F1 @ %.3f Hz, F2 @ %.3f Hz" % (f1, f2))
    
    plt.subplot(2,1,2)
    plt.plot(t_axis, signal)
    plt.grid()