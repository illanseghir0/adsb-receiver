function s = modulatePPM(bits, Fse)
    Ns = 2 * Fse;  % Longueur d'un symbole
    s = zeros(1, length(bits) * Ns);
    
    for i = 1:length(bits)
        start_idx = (i-1)*Ns + 1;
        if bits(i) == 0
            % Bit 0
            s(start_idx:start_idx + Fse - 1) = 1;
        else
            % Bit 1  
            s(start_idx + Fse:start_idx + 2*Fse - 1) = 1;
        end
    end
end

