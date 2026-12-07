#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Created on Sun Dec  6 08:21:24 2026

@author: verniersolutions
"""

import sympy as sp
import numpy as np
import math
from matplotlib import pyplot as plt

x_sym = sp.symbols('x')
sp.init_printing(use_unicode=True)
fx_map  = ['cos(x)', 'sin(x)']
fx_syms = [sp.cos(x_sym), sp.sin(x_sym)]

def gen_lut(depth, sfdr):
    db_bit = 20*np.log10(2)
    nbits  = np.ceil(sfdr/ db_bit)
    
    start = 0
    stop = 2*np.pi
    num  = int(2**depth - 1)
    t = np.linspace(start, stop, num)
    cos_lut = np.round((2**(nbits-1)) * np.cos(t))
    sin_lut = np.round((2**(nbits-1)) * np.sin(t))
    return [cos_lut, sin_lut]

def phase_calc(FS, F, depth):
    step = (2**depth-1) * F / FS
    return np.round(step)
    # if step < 1:
    #     diff_phase = np.floor(1/step)
    # else:
    #     diff_phase = np.round(step)
    # return diff_phase

def NCO_std(FS, F, sfdr):
    
    depth_lut = 14
    depth_acc = 32
    
    nco_lut  = gen_lut(depth_lut, sfdr)
    step_acc = phase_calc(FS, F, depth_acc)
    
    phase_acc = 0
    
    start = 0
    stop  = 2*FS
    num   = int(2 * FS/step_acc)
    int_range = depth_acc - depth_lut
    array_acc = np.linspace(start, stop, num).astype(np.int32)
    int_array_acc = array_acc >> int_range
    
    tone = nco_lut[0][int_array_acc]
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

# %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% #
#            Tone Gen              #
####################################
FS      = 150e6
F       = 1
samples = 2

# %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% #
#             LUT Test             #
####################################
depth = 14
sfdr  = 120
cos_sin_lut = gen_lut(depth, sfdr)

# %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% #
#             Phase Test           #
####################################
depth = 16
phase = phase_calc(150e6, 1, 14)


# %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% #
#           Std NCO Test           #
####################################
tone = NCO_std(FS, 3e3, sfdr)
plt.plot(tone)

# %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% #
#            Taylor Test           #
####################################
# fx     = 'cos(x)'
# x      = np.pi/4
# points = 5

# taylor_series = taylor(fx, x, points)
# print(taylor_series)

# taylor_res = taylor_series.subs({x_sym: x})
# teor_res   = np.cos(x)
# error      = abs(taylor_res - teor_res)
# print(error)

# %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% #
#            Tone Gen              #
####################################
# start = 0
# stop  = samples/F
# step  = 1/FS

# t = np.linspace(0, samples/F, samples*int(FS/F))
# t = np.arange(start, stop, step)
# tone = np.cos(2*np.pi*F*t)

# plt.grid()
# plt.plot(tone)