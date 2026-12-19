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
samples = 2**23
def test_std_nco(FS, F, SNR, bits_dither, bits_amp, dec_factor):
    tone = std_nco.NCO_std(FS, F, B_lut, SNR, bits_dither, bits_amp, dec_factor, samples)
    
    SFDR = signal_tools.calc_sfdr(tone, FS, guard_bins=5)
    print("SFDR             = %.3f" % SFDR[0])
    
    signal_tools.print_fft(FS, F, tone)
    return tone, SFDR

# The test itself
def test_pnn(FS, l, samples, bits, seed, dec_factor):
    pnn = signal_tools.gen_psbr_samples(l, samples, bits, seed, dec_factor=dec_factor)
    signal_tools.print_fft(FS, 0, pnn)
    return pnn

B_acc = 32
B_lut = 8

run_test_pnn    = False
run_test_taylor = False
run_test_nco    = True
run_test_loop   = False

# %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% #
#           PNn Test               #
####################################

if run_test_pnn == True:
    FS          = 5e6
    l           = 32
    samples     = 2048
    bits_dither = 0
    seed        = 15579234 
    pnn         = test_pnn(FS, l, samples, bits_dither, seed, dec_factor=1)

if run_test_taylor == True:
    # %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% #
    #        Taylor series test        #
    ####################################
    FS = 150e6
    F  = 4e3
    bits_dither = (B_acc - B_lut) + 2
    bits_amp    = 0
    dec_factor  = 1 # int(FS/F)
    delta_phase = np.uint32(np.floor((2**B_acc) * (F/FS)))
    idx_lust, resto = std_nco.gen_idx_acc(B_acc, B_lut, delta_phase, samples, bits_dither, 0xAB1470ED, dec_factor=dec_factor)
    
    taylor_serie = std_nco.taylor('cos(x)', 0, 6)
    int_range = int(B_acc - B_lut)
    
if run_test_nco == True:
    # %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% #
    #           Std NCO Test           #
    ####################################
    FS   = 150e6
    F    = 12.5e3
    SNR  = 126
    bits_dither = B_acc - B_lut + 2
    bits_amp    = 0
    dec_factor  = 12 # int(FS/F)
    tone, SFDR = test_std_nco(FS, F, SNR, bits_dither, bits_amp, dec_factor=dec_factor)


if run_test_loop == True:
    # %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    #                   Std Loop NCO Test                           #
    # Finds the best SFDR iterating over the number of dither bits  #
    # and the decimation factor of the dither noise to achieve      #
    # a rectangular pulse                                           #
    #################################################################
    FS   = 2.5e6
    F    = 500e3
    SNR  = 126
    bits_amp = 0
    sfdr_dither = np.zeros((9,9))
    k = 0
    for i in range(1, 10):
        bits_dither = i
        for j in range(1, 10):
            dec_factor = j
            tone, SFDR = test_std_nco(FS, F, SNR, bits_dither, bits_amp, dec_factor=dec_factor)
            sfdr_dither[i-1, j-1] = SFDR[0]
            print("Dither bits      = %i" % i)
            print("Dec factor       = %i" % j)
            print("------------------------------------")

