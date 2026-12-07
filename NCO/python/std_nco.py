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

def gen_lut(depth, sfdr):
    db_bit = 20*np.log10(2)
    nbits  = np.ceil(sfdr/ db_bit)
    
    start = 0
    stop = 2*np.pi
    num  = int(2**depth)
    t = np.linspace(start, stop, num)
    cos_lut = np.round((2**(nbits-1)) * np.cos(t))
    sin_lut = np.round((2**(nbits-1)) * np.sin(t))
    return [cos_lut, sin_lut]

def phase_calc(FS, F, depth):
    step = (2**depth-1) * F / FS
    return np.uint32(np.round(step))

def NCO_std(FS, F, sfdr):
    
    depth_lut = 14 # 2**14
    depth_acc = 32 # 2**32
    
    # Gen Sin/Cos LUT
    nco_lut  = gen_lut(depth_lut, sfdr)
    # Calculate phase step acc
    step_acc = phase_calc(FS, F, depth_acc)
    
    # Calculate how many bits of integer and decimal part
    int_range = depth_acc - depth_lut
    
    # Gen idx for LUT addressing
    start = 0
    stop  = 2 * FS/F
    if stop < 2**16:
        stop = 2**16
    else:
        stop = 2**np.ceil(np.log2(stop))
            
    idx_acc = np.arange(start, stop, 1).astype(np.uint32)
    idx_lut = (step_acc * idx_acc) >> int_range
    
    # Reading LUT for tone generation
    tone = nco_lut[0][idx_lut]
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

