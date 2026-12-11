#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Created on Sun Dec  6 08:21:24 2026

@author: verniersolutions
"""

import sympy as sp
import numpy as np
import math
from signal_tools import gen_psbr_samples

# PSBR Generation with caracherystic polynomial
# seed = np.uint32(0xFFFFFFFF)
# l = poly[12, 0]
# p = poly[12, 1]

x_sym = sp.symbols('x')
sp.init_printing(use_unicode=True)
fx_map  = ['cos(x)', 'sin(x)']
fx_syms = [sp.cos(x_sym), sp.sin(x_sym)]

def gen_lut(snr_bits, depth):
    
    start = 0
    stop = 2*np.pi
    num  = int(2**depth)
    t = np.linspace(start, stop, num)
    cos_lut = np.cos(t)
    sin_lut = np.sin(t)
    
    # cos_lut = np.round((2**(snr_bits-1)) * np.cos(t))
    # sin_lut = np.round((2**(snr_bits-1)) * np.sin(t))
    return [cos_lut, sin_lut]

def NCO_std(FS, F, snr, bits_dither, bits_amp, dec_factor):
    
    # 6.02 dB for each bit for SNR
    db_bit = 20*np.log10(2)
    snr_bits = int(np.ceil(snr / db_bit))
    # Gen Sin/Cos LUT
    B_lut  = 16 # np.ceil(snr/ db_bit)
    nco_lut = gen_lut(snr_bits, B_lut)
    
    B_acc = 32 # Phase acc. bits
    
    # Calculate phase step acc
    delta_phase = np.uint32(np.floor((2**B_acc) * (F/FS)))
    
    delta_f = FS / (2**B_acc)
    f_out = FS * delta_phase/(2**B_acc)
    
    # Calculate how many bits of integer and decimal part
    int_range = int(B_acc - B_lut)
    
    # Samples generated from the NCO and from the PSBR in order
    # to add dither: ups the SFDR
    samples = int(np.round(FS / 1))
    seed = 2 ** B_acc - 1
    psbr_phase = gen_psbr_samples(B_acc, samples, bits_dither, seed, dec_factor=dec_factor)
    psbr_amp = gen_psbr_samples(snr_bits, samples, bits_amp, seed-25)
    
    # Gen idx for LUT addressing
    start = 0
    stop = FS / 1
    idx_acc = np.arange(start, stop, 1).astype(np.uint32)
    idx_lut = (delta_phase * idx_acc) >> int_range
    idx_lut = idx_lut + psbr_phase # [0:len(idx_lut)];
    idx_lut[idx_lut < 0] = 2 ** B_lut + idx_lut[idx_lut < 0]
    idx_lut[idx_lut > 2**B_lut-1] = idx_lut[idx_lut > 2 ** B_lut-1] - 2 ** B_lut-1
    # Reading LUT for tone generation
    # phase_ditter = np.zeros_like(idx_lut)
    # phase_ditter = idx_lut+psbr_phase
    # phase_ditter[phase_ditter > 2**B_lut-1] = 2**B_lut - 2**phase_ditter[phase_ditter > 2**B_lut-1] - 1
    tone = nco_lut[1][idx_lut]
    tone_amp_dither = tone + psbr_amp
    
    print("Frequency out    = %.3e" % f_out)
    print("Delta frequenycy = %.3e" % delta_f)
    return tone_amp_dither
    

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

