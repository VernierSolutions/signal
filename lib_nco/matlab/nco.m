% close all;
% clc;
% clear;

file = '../python/150M_500k_17_1.txt';
fid = fopen(file, 'r');
text = fread(fid, '*char')';
text_regexp = regexprep(text, '(^|\r?\n)\.', '$1');
data = sscanf(text_regexp, '%f');
fclose(fid);

fs = 150e6;


SNR_nco = snr(data, fs);
SFDR_nco = sfdr(data, fs);

% Convertir el texto a números (double)
