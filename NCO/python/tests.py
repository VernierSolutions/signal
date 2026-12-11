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
def test_std_nco(FS, F, SNR, bits_dither, bits_amp, dec_factor):
    tone = std_nco.NCO_std(FS, F, SNR, bits_dither, bits_amp, dec_factor)
    
    SFDR = signal_tools.calc_sfdr(tone, FS, guard_bins=5)
    print("SFDR             = %.3f" % SFDR[0])
    
    # signal_tools.print_fft(FS, F, tone)
    return tone, SFDR

# The test itself
def test_pnn(FS, l, samples, bits, seed, dec_factor):
    pnn = signal_tools.gen_psbr_samples(l, samples, bits, seed, dec_factor=dec_factor)
    signal_tools.print_fft(FS, 0, pnn)
    return pnn

# %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% #
#           PNn Test               #
####################################
tes_pnn = False
if test_pnn == True:
    FS          = 5e6
    l           = 32
    samples     = 2048
    bits_dither = 2
    seed        = 15579234 
    pnn         = test_pnn(FS, l, samples, bits_dither, seed, dec_factor=15)

test_nco = False
if test_nco == True:
    # %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% #
    #           Std NCO Test           #
    ####################################
    FS   = 5e6
    F    = 1e6
    SNR  = 126
    bits_dither = 5
    bits_amp    = 0
    tone, SFDR = test_std_nco(FS, F, SNR, bits_dither, bits_amp, dec_factor=8)

test_loop = True
if test_loop == True:
    # %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    #                   Std Loop NCO Test                           #
    # Finds the best SFDR iterating over the number of dither bits  #
    # and the decimation factor of the dither noise to achieve      #
    # a rectangular pulse                                           #
    #################################################################
    FS   = 2.5e6
    F    = 100
    SNR  = 126
    bits_amp = 0
    sfdr_dither = np.zeros(48)
    k = 0
    for i in range(8, 15):
        bits_dither = i
        for j in range(15, 32):
            dec_factor = j
            tone, SFDR = test_std_nco(FS, F, SNR, bits_dither, bits_amp, dec_factor=dec_factor)
            sfdr_dither[k] = SFDR[0]
            print("Dither bits      = %i" % i)
            print("Dec factor       = %i" % j)
            print("------------------------------------")
            k = k + 1

