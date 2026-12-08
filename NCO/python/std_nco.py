#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Created on Sun Dec  6 08:21:24 2026

@author: verniersolutions
"""

import sympy as sp
import numpy as np
import math

x_sym = sp.symbols('x')
sp.init_printing(use_unicode=True)
fx_map  = ['cos(x)', 'sin(x)']
fx_syms = [sp.cos(x_sym), sp.sin(x_sym)]

def gen_lut(depth, snr):
    # 6.02 dB for each bit for SNR
    db_bit = 20*np.log10(2)
    nbits  = np.ceil(snr/ db_bit)
    
    start = 0
    stop = 2*np.pi
    num  = int(2**depth)
    t = np.linspace(start, stop, num)
    cos_lut = np.round((2**(nbits-1)) * np.cos(t))
    sin_lut = np.round((2**(nbits-1)) * np.sin(t))
    return [cos_lut, sin_lut]

def NCO_std(FS, F, snr):
    
    # Gen Sin/Cos LUT
    B_lut = 14 # LUT bits
    nco_lut = gen_lut(B_lut, snr)
    
    # Calculate phase step acc
    B_acc = 32 # Phase acc. bits
    delta_phase = np.uint32(np.floor((2**B_acc) * (F/FS)))
    
    delta_f = FS / (2**B_acc)
    f_out = FS * delta_phase/(2**B_acc)
    
    # Calculate how many bits of integer and decimal part
    int_range = B_acc - B_lut
    
    # Gen idx for LUT addressing
    start = 0
    stop = FS / 1
    idx_acc = np.arange(start, stop, 1).astype(np.uint32)
    idx_lut = (delta_phase * idx_acc) >> int_range
    
    # Reading LUT for tone generation
    tone = nco_lut[1][idx_lut]
    
    print("Frequency out    = %.3e" % f_out)
    print("Delta frequenycy = %.3e" % delta_f)
    return tone
    

def taylor(fx, x, points):
    derivs   = np.zeros(points, dtype=object)
    subs_x   = np.zeros(points, dtype=object)
    constant = np.array(derivs)
    serie    = 0
    if fx in fx_map:
        print('The function to evaluate is: %s' % fx)
        expr        = fx_syms[fx_map.index(fx)]
        derivs[0]   = expr
        constant[0] = expr.subs({x_sym: x})
        subs_x[0]   = constant[0]
        serie       = subs_x[0] * constant[0]
        for i in range(1, points):
            derivs[i]   = sp.diff(derivs[i-1], x_sym)
            subs_x[i]   = derivs[i].subs({x_sym: x})
            constant[i] = (constant[i-1] * x_sym) / math.factorial(i)
            serie       = serie + (subs_x[i] * constant[i])
    else:
        print('The function %s has not been found.' % fx)
    return serie

