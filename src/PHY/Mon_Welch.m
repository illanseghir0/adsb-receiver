function [Xavg, f] = Mon_Welch(x, Nfft, Fe)
    x = x(:);
    L = floor(length(x)/Nfft);
    if L < 1
        error('signal trop court Nfft = %d', Nfft);
    end
    x = x(1:L*Nfft);
    Xseg = reshape(x, Nfft, L);

    Y = fft(Xseg, Nfft, 1);
    P = (abs(Y).^2) / (Fe * Nfft);

    Xavg = mean(P, 2);

    f = (0:Nfft-1).' * (Fe/Nfft);
end
