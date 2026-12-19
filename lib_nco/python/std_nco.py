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

def gen_idx_acc(B_acc, B_lut, phase_step, samples, bits_dither, seed, dec_factor):
    
    # Calculate how many bits of integer and decimal part
    shift_int = np.uint32(B_acc - B_lut)
    mask_dec  = np.uint32(2 ** shift_int - 1)
    mask_int  = np.uint32(~mask_dec)
    
    # Samples generated from the NCO and from the PSBR in order to add dither: ups the SFDR
    psbr_phase = gen_psbr_samples(B_acc, samples, bits_dither, seed, dec_factor=dec_factor)
    
    # Gen idx for LUT addressing
    start = 0
    stop = samples;
    acc_no_dither = (np.arange(start, stop, 1).astype(np.uint32)) * phase_step
    acc_dither = acc_no_dither + psbr_phase
    
    # Dec part from phase acc.
    dec_part =  acc_dither & mask_dec 
    # Integer part from phase acc.
    idx_lut  = ((acc_dither & mask_int) >> shift_int).astype(np.uint32)
    
    return idx_lut, dec_part

def NCO_std(FS, F, B_lut, snr, bits_dither, bits_amp, dec_factor, samples=int(2**20)):
    
    # 6.02 dB for each bit for SNR
    db_bit = 20*np.log10(2)
    snr_bits = int(np.ceil(snr / db_bit))
    # Gen Sin/Cos LUT
    # B_lut  = 14 # np.ceil(snr/ db_bit)
    nco_lut = gen_lut(snr_bits, B_lut)
    
    B_acc = 32 # Phase acc. bits
    
    # Calculate phase step acc
    delta_phase = np.uint32(np.floor((2**B_acc) * (F/FS)))
    
    delta_f = FS / (2**B_acc)
    f_out = FS * delta_phase/(2**B_acc)
    
    seed = 2 ** B_acc - 1
    idx_lut, resto = gen_idx_acc(B_acc, B_lut, delta_phase, samples, bits_dither, seed, dec_factor=dec_factor)
    
    psbr_amp = 0 # gen_psbr_samples(snr_bits, samples, bits_amp, seed-25)
    
    tone = nco_lut[1][idx_lut]
    tone_amp_dither = tone + (psbr_amp / 2**16)
    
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

