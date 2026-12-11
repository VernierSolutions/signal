#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Created on Mon Dec  7 10:05:54 2026

@author: verniersolutions
"""

import signal_tools
import numpy as np
import std_nco

# The test itself
def test_std_nco(FS, F, SNR, bits_dither, bits_amp):
    tone = std_nco.NCO_std(FS, F, SNR, bits_dither, bits_amp)
    
    SFDR = signal_tools.calc_sfdr(tone, FS, guard_bins=5)
    print("SFDR             = %.3f" % SFDR[0])
    
    signal_tools.print_fft(FS, F, tone)
    return tone, SFDR

# The test itself
def test_pnn(FS, l, samples, bits, seed):
    pnn = signal_tools.gen_psbr_samples(l, samples, bits, seed)
    signal_tools.print_fft(FS, 0, pnn)
    return pnn

# %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% #
#           Std NCO Test           #
####################################
FS          = 5e6
l           = 32
samples     = 2048
bits_dither = 3
seed        = 15579234 
pnn         = test_pnn(FS, l, samples, bits_dither, seed)

test_nco = True
if test_nco == True:
    # %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% #
    #           Std NCO Test           #
    ####################################
    FS   = 5e6
    F    = 100
    SNR  = 126
    bits_dither = 16
    bits_amp    = 0
    tone, SFDR = test_std_nco(FS, F, SNR, bits_dither, bits_amp)

