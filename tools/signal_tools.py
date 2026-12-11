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

# Gnerates a matrix with N samples from a psbr with length l
def gen_psbr_samples(l, samples, bits, seed, dec_factor=1):

    # How many samples repeated the dither to avoid a triangular signal
    # and achieve a rectangular signal
    # dec_factor = 10
    samples_ = np.copy(samples)
    samples = int(np.ceil(samples/dec_factor))
    if bits > 0:
        taps = poly[l-4] # To get the charasteristic polynomial
        chunks = int(np.ceil(samples/2**l))
        samples_mtx = np.zeros((chunks, samples)).astype(np.uint32)
        samples_mtx[0] = c_galois_lfsr(l, samples, taps[1], seed)
        for i in range(1, chunks):
            # Last value generated from the psbr is used as the seed for the new chunk
            seed = samples_mtx[i-1, samples-i-1]
            samples_mtx[i] = c_galois_lfsr(l, samples, taps[1], seed)
        
        
        samples_signed = (samples_mtx.astype(np.int32) >> l-bits).astype(np.int8)
        samples_signed = np.round(samples_signed - np.mean(samples_signed)).astype(np.int8)
        samples_signed[samples_signed == 16] = 0
        samples_signed = np.repeat(samples_signed.flatten(), dec_factor)
        return samples_signed[0:samples_]
    else:
        return 0
            
    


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
    signal_plot = np.copy(signal)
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
    plt.plot(t_axis, signal_plot)
    plt.grid()