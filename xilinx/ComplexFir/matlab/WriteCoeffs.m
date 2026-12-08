function [] = WriteCoeffs(fname, coeffs)

    fir_real = real(coeffs);
    fir_imag = imag(coeffs);
    N = length(fir_real);
    
    filename = strcat(fname, '_real.coe');
    fid = fopen(filename,'w');              % open file for writing (overwrite if necessary)
    for i = 1:N
        fprintf(fid,'%.25f',fir_real(i));   % Write the char array, interpret newline as new line
        if i < N
            fprintf(fid, ',\n');
        else
            fprintf(fid, ';');
        end
    end
    fclose(fid);   

    filename = strcat(fname, '_imag.coe');
    fid = fopen(filename,'w');              % open file for writing (overwrite if necessary)
    for i = 1:N
        fprintf(fid,'%.25f',fir_imag(i));   % Write the char array, interpret newline as new line
        if i < N
            fprintf(fid, ',\n');
        else
            fprintf(fid, ';');
        end
    end

end