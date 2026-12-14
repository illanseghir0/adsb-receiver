function bits_hat = demodulatePPM(y, Fse)
    Ns = 2 * Fse;
    Nb_bits = floor(length(y) / Ns);
    bits_hat = zeros(1, Nb_bits);
    
    for k = 1:Nb_bits
        start_idx = (k-1)*Ns + 1;
        segment = y(start_idx:start_idx + Ns - 1);
        
        % Énergie dans chaque demi-slot
        E0 = sum(segment(1:Fse).^2);
        E1 = sum(segment(Fse+1:end).^2);
        
        bits_hat(k) = (E1 > E0);
    end
end
