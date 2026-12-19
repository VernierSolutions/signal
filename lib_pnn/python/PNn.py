#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Created on Sun May 17 03:19:18 2026

@author: lvsystem
"""
from numba import njit
import numpy as np
import os

data_loc  = os.environ.get("DATA_LOCATION")
poly_file = os.path.join(data_loc, 'taps_lfsr_4to32_bits.dat')
poly      = np.loadtxt(poly_file, dtype=np.int32)

def galois_lfsr(l, samples, taps, seed): 
    # d = 2**l
    res = np.zeros(samples, np.uint32)
    # hres = np.array(res, str)
    res[0] = seed
    # hres[0] = hex(seed)
    
    for i in range(1, samples):
        bo_ = res[i-1] & 1
        bo = bo_ << (l - 1)
        xor_mask = (bo - bo_) & taps
        res[i] = bo | ((res[i-1] >> 1) ^ xor_mask)
        # hres[i] = hex(res[i])
    return res #, hres

@njit
def c_galois_lfsr(l, samples, taps, seed):
    d = 2**l
    mask = d - 1
    res = np.zeros(samples, np.uint32)
    res[0] = seed & mask
    # hres[0] = hex(seed)
    
    for i in range(1, samples):
        bo_ = res[i-1] & 1
        bo = bo_ << (l - 1)
        xor_mask = (bo - bo_) & taps
        res[i] = (bo | ((res[i-1] >> 1) ^ xor_mask)) & mask
        # hres[i] = hex(res[i])
    return res #, hres


'''
seed = np.uint32(0xFFFFFFFF)
poly = np.loadtxt('taps_lfsr_4to32_bits.dat', dtype=np.int32)
poly = poly[0:23, :]
cres = []
for T, P in zip(poly[:,0], poly[:,1]):
    l = T
    taps = P
    seq = c_galois_lfsr(l, taps, seed)
    idx = np.where(seq == seq[0])[0]
    prim = False
    if (len(idx) == 2):
        if idx[1] == (2**T) - 1:
            prim = True
    cres.append \
    ({\
      'period': T,\
      'taps': P,\
      'primitive': prim,\
      'sequence' :seq\
    })
'''
'''
l = 9
seed = 0x0AB
taps = int('000010000', 2)
# res = galois_lfsr(l, taps, seed)
# res = galois_lfsr(l, taps, seed)
cres = c_galois_lfsr(l, taps, seed)
# cres = c_galois_lfsr(l, taps, seed)
# plt.plot(res)
'''