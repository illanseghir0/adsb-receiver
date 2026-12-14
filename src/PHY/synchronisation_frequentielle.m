function [delta_f_hat, y_compense] = synchronisation_frequentielle(y, sp, Fe, delta_t_hat)
    Te = 1/Fe;
    
    % get preambule
    start_idx = round(delta_t_hat * Fe) + 1;
    if start_idx + length(sp) - 1 > length(y)
        delta_f_hat = 0;
        y_compense = y;
        return;
    end
    y_preamble = y(start_idx:start_idx + length(sp) - 1);
    
    % recherche correlation max
    f_grand = linspace(-2000, 2000, 400); % pas gros
    corr_grand = zeros(size(f_grand));
    for k = 1:length(f_grand)
        phase_comp = exp(1j*2*pi*f_grand(k)*(0:length(sp)-1)*Te);
        corr_grand(k) = abs(sum(conj(sp).*y_preamble.*phase_comp));
    end
    [~, idx_max] = max(corr_grand);
    f0 = f_grand(idx_max);

    f_fine = linspace(f0-10, f0+10, 200); %pas fine
    corr_fine = zeros(size(f_fine));
    for k = 1:length(f_fine)
        phase_comp = exp(1j*2*pi*f_fine(k)*(0:length(sp)-1)*Te);
        corr_fine(k) = abs(sum(conj(sp).*y_preamble.*phase_comp));
    end
    [~, idx_max] = max(corr_fine);
    delta_f_hat = f_fine(idx_max);
    
    % Compensation
    t = (0:length(y)-1) * Te;
    y_compense = y .* exp(1j * 2 * pi * delta_f_hat * t);
end