clear;clc;
addpath('../PHY');

%% Paramètres
fe = 20e6;
Ts = 1e-6;
Fse = round(Ts/(1/fe));
Nd = 112;
sp = get_preamble(Fse);
Np = length(sp);

fprintf('=== SOUS-TÂCHE 1 - Vérification sans bruit ===\n');

%% Test 
fprintf('=== Test ===\n');
for test_iter = 1:5
    delta_t_test = randi([0, 100]);
    delta_f_test = (rand() * 2000) - 1000;

    bits = randi([0 1], 1, 20);
    s_data = modulatePPM(bits, Fse);
    s = [sp, s_data];

    s_delayed = [zeros(1, delta_t_test), s];
    t = (0:length(s_delayed)-1)/fe;
    y = s_delayed .* exp(-1j*2*pi*delta_f_test*t);

    % Synchronisation temporelle
    [delta_t_hat, ~, ~] = synchronisation_temporelle(y, sp, fe);

    delta_t_est = round(delta_t_hat * fe);

    fprintf('Délai temporel: vrai=%d échantillons, estimé=%d échantillons\n', ...
            delta_t_test, delta_t_est);

    % Synchronisation fréquentielle
    [delta_f_hat, y_compense] = synchronisation_frequentielle(y, sp, fe, delta_t_hat);

    fprintf('Décalage freq: vrai=%.1f, estimé=%.1f, erreur=%.1f Hz\n', ...
            delta_f_test, delta_f_hat, abs(delta_f_hat - delta_f_test));
    

end
%% Test statistique
fprintf('\n--- Test statistique ---\n');
nb_tests = 30;
success_count = 0;

for i = 1:nb_tests
    delta_f = (rand() * 2000) - 1000; 
    delta_t = randi([0, 100]);
    
    bits = randi([0 1], 1, 20);
    s_data = modulatePPM(bits, Fse);
    s = [sp, s_data];
    
    s_delayed = [zeros(1, delta_t), s];
    t = (0:length(s_delayed)-1)/fe;
    y = s_delayed .* exp(-1j*2*pi*delta_f*t);
    
    [delta_t_hat, ~, ~] = synchronisation_temporelle(y, sp, fe);
    [delta_f_hat, ~] = synchronisation_frequentielle(y, sp, fe, delta_t_hat);
    
    if abs(delta_f_hat - delta_f) < 0.5
        success_count = success_count + 1;
    end
end

fprintf('Tests réussis: %d/%d (%.1f%%)\n', success_count, nb_tests, 100*success_count/nb_tests);

if success_count == nb_tests
    fprintf('Estimation parfaite de delta_f sans bruit!\n');
end

%% Simulation avec désynchronisations temporelles ET fréquentielles
fprintf('\n=== SOUS-TÂCHE 2 - Performance avec bruit et désynchronisations ===\n');

