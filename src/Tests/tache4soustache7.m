clear; clc;
addpath('../PHY');

%% Paramètres
fe = 20e6;
Ts = 1e-6;
Fse = round(Ts/(1/fe));
Nd = 112;
sp = get_preamble(Fse);
Np = length(sp);


%% sim
EbN0_dB = 0:10;


p1 = [ones(Fse/2,1); zeros(Fse/2,1)];
Ep = sum(p1.^2);

TEB_sim = nan(size(EbN0_dB));
for i = 1:numel(EbN0_dB)
    gamma_b = 10^(EbN0_dB(i)/10);
    sigma2  = Ep / (2*gamma_b);

    err_cnt = 0; 
    bit_cnt = 0;

    while err_cnt < 100
        bits_mc = randi([0 1], 1, Nd);
        s_data = modulatePPM(bits_mc, Fse);
        s_mc = [sp, s_data];
        % desynch
        delta_t = randi([0, 100]);
        delta_f = 0;
        phi0 = 0;%rand() * 2 * pi;

        % signal recu
        if delta_t > 0
            s_delayed = [zeros(1, delta_t), s_mc];
        else
            s_delayed = s_mc;
        end
        t = (0:length(s_delayed)-1)/fe;
        y = s_delayed .* exp(-1j*(2*pi*delta_f*t + phi0));
        bruit = sqrt(sigma2/3) * (randn(size(y)) + 1j*randn(size(y)));
        y_mc = y + bruit;

        % synch
        [delta_hat, rho, y_sync] = synchronisation_temporelle(y_mc, sp, fe);

        needed = Np + length(s_data);
        if length(y_sync) < needed
            padlen = needed - length(y_sync);
            y_sync = [y_sync, zeros(1, padlen)];
            fprintf('Zero padding appliqué : %d échantillons ajoutés (y_sync trop court)\n', padlen);
        end
    
        % Extraction des données
        y_data = real(y_sync(Np+1 : needed));

        bits_hat_mc = demodulatePPM(y_data, Fse);

        err_cnt = err_cnt + sum(bits_hat_mc ~= bits_mc);
        bit_cnt = bit_cnt + Nd;

        if bit_cnt > 2e6, break; end
    end

        TEB_sim(i) = err_cnt / bit_cnt;
        fprintf('Eb/N0 = %2d dB : BER_sim = %.3g (sur %d bits, %d erreurs)\n', EbN0_dB(i), TEB_sim(i), bit_cnt, err_cnt);
end

%% theo
EbN0lin = 10.^(EbN0_dB/10);
TEB_Theo = 0.5 * exp(-EbN0lin/2);

%% TEB = 1e-3
% target = 1e-3;
% safe = max(TEB_sim, 1e-6);
% EbN0_sim = interp1(log10(safe), EbN0_dB, log10(target), 'linear', 'extrap');
% EbN0_theo = 10*log10(-2*log(2*target));
% lost_dB = EbN0_sim - EbN0_theo;
% 
% fprintf('Performance à TEB=10^-3:\n');
% fprintf('  - Théorique: %.2f dB\n', EbN0_theo);
% fprintf('  - Simulé:    %.2f dB\n', EbN0_sim);
% fprintf('  - Perte:     %.2f dB\n', lost_dB);

%% figure
figure;
semilogy(EbN0_dB, TEB_sim, 'bo-', 'LineWidth', 1.3, 'MarkerSize', 6);
hold on
semilogy(EbN0_dB, TEB_Theo, 'g-', 'LineWidth', 1.5);
xlabel('Rapport E_b/N_0 (dB)'); 
ylabel('Taux d''Erreur Binaire (TEB)');
legend('Résultats simulation', 'Courbe théorique PPM', 'Location', 'northeast');
title('Performance du système avec désynchronisations');

