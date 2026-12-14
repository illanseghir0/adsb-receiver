clear; clc;
addpath('../PHY');

%% Paramètres
Ts = 1e-6;
Fs = 20e6; 
Fse = round(Ts/(1/Fs));

fprintf('=== TÂCHES 5 & 6 - SYNCHRONISATION ===\n');

%% Génération du signal
sp = get_preamble(Fse);
bits = randi([0, 1], 1, 20);
s_data = modulatePPM(bits, Fse);
s_full = [sp, s_data];

%% Application des distorsions
delta_t = randi([0, 100]);
delta_f = (rand() * 2000) - 1000;
phi0 = rand() * 2 * pi;

fprintf('Délai appliqué: %d échantillons\n', delta_t);

% Signal avec distorsions
if delta_t > 0
    s_delayed = [zeros(1, delta_t), s_full];
else
    s_delayed = s_full;
end
t = (0:length(s_delayed)-1)/Fs;
y = s_delayed .* exp(-1j*(2*pi*delta_f.*t + phi0));

%% Synchronisation
[delta_t_hat, rho, y_sync] = synchronisation_temporelle(y, sp, Fs);
delta_t_est = round(delta_t_hat * Fs);

fprintf('Délai estimé: %d échantillons\n', delta_t_est);
fprintf('Erreur: %d échantillons\n', abs(delta_t_est - delta_t));

%% Vérification sans bruit
fprintf('\n--- Vérification sans bruit ---\n');

nb_tests = 30;
success_count = 0;

for i = 1:nb_tests
    bits_test = randi([0, 1], 1, 20);
    s_data_test = modulatePPM(bits_test, Fse);
    s_full_test = [sp, s_data_test];
    
    delta_t_test = randi([0, 100]);
    delta_f_test = (rand() * 2000) - 1000;
    phi0_test = rand() * 2 * pi;
    
    if delta_t_test > 0
        s_delayed_test = [zeros(1, delta_t_test), s_full_test];
    else
        s_delayed_test = s_full_test;
    end
    t_test = (0:length(s_delayed_test)-1)/Fs;
    y_test = s_delayed_test .* exp(-1j*(2*pi*delta_f_test.*t_test + phi0_test));
    
    [delta_t_hat_test, ~, ~] = synchronisation_temporelle(y_test, sp, Fs);
    delta_t_est_test = round(delta_t_hat_test * Fs);
    
    if delta_t_est_test == delta_t_test
        success_count = success_count + 1;
    end
end

fprintf('Tests réussis: %d/%d\n', success_count, nb_tests);

