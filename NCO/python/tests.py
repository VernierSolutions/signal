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
def test_std_nco(FS, F, SNR):
    tone = std_nco.NCO_std(FS, F, SNR, dither=True)
    
    SFDR = signal_tools.calc_sfdr(tone, FS, guard_bins=5)
    print("SFDR             = %.3f" % SFDR[0])
    
    signal_tools.print_fft(FS, F, tone)
    return tone, SFDR
    

# %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% #
#           Std NCO Test           #
####################################
FS   = 5e6
F    = 48e3
SNR  = 126
tone, SFDR = test_std_nco(FS, F, SNR)

