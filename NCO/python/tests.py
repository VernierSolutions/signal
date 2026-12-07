#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Created on Mon Dec  7 10:05:54 2026

@author: verniersolutions
"""

import numpy as np
from numpy.fft import fft, fftshift
from matplotlib import pyplot as plt

import std_nco

# Just a helper function to plot the FFT and temporal signal
def print_fft(FS, F, signal):
    
    t_axis = np.linspace(0, len(signal)/FS, len(signal))
    fft_y = 20*np.log10(abs(fftshift(fft(signal))))
    fft_x = np.linspace(-FS/2, FS/2, len(signal))
    
    max_left  = fft_x[int(np.argmax(fft_y[0:int(len(fft_y)/2)]))]
    max_right = np.argmax(fft_y[int(len(fft_y)/2):int(len(fft_y))])
    max_right = fft_x[int(max_right + len(fft_y)/2)]
    
    plt.figure()
    plt.title("F1@%.3f, F2@%.3f" % (max_left, max_right))
    plt.subplot(2,1,1)
    plt.plot(fft_x, fft_y)
    plt.grid()
    plt.subplot(2,1,2)
    plt.plot(t_axis, signal)
    plt.grid()

# The test itself
def test_std_nco(FS, F, SFDR):
    tone = std_nco.NCO_std(FS, F, SFDR)
    print_fft(FS, F, tone)
    return tone
    

# %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% #
#           Std NCO Test           #
####################################
FS   = 5e6
F    = 3e3
SFDR = 96
tone = test_std_nco(FS, F, SFDR)

