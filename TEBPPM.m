function TEB_sim = TEBPPM(Fse, Nb, EbN0dB)
    p1 = [ones(Fse/2,1); zeros(Fse/2,1)];
    Ep = sum(p1.^2);

    TEB_sim = nan(size(EbN0dB));
    for i = 1:numel(EbN0dB)
        gamma_b = 10^(EbN0dB(i)/10);
        sigma2  = Ep / (2*gamma_b);

        err_cnt = 0; 
        bit_cnt = 0;

        while err_cnt < 100
            bits_mc = randi([0 1], 1, Nb);
            s_mc    = modulatePPM(bits_mc, Fse);
            y_mc    = s_mc + sqrt(sigma2)*randn(size(s_mc));
            bits_hat_mc = demodulatePPM(y_mc, Fse);

            err_cnt = err_cnt + sum(bits_hat_mc ~= bits_mc);
            bit_cnt = bit_cnt + Nb;

            if bit_cnt > 2e6, break; end
        end

        TEB_sim(i) = err_cnt / bit_cnt;
        fprintf('Eb/N0 = %2d dB : BER_sim = %.3g (sur %d bits, %d erreurs)\n', EbN0dB(i), TEB_sim(i), bit_cnt, err_cnt);
    end
end
