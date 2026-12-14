clear; close all; clc;
addpath('../PHY');

%% Paramètres
Ts = 1e-6;
fe = 20e6;
Te = 1/fe;
Fse = round(Ts/Te);

fprintf('=== TEST SYNCHRONISATION TEMPORELLE ===\n');

%% 1. Génération du préambule
sp = get_preamble(Fse);  
Np = length(sp);
fprintf('Préambule: %d éch, durée = %.1f µs\n', Np, Np*Te*1e6);

%% 2. Trame de test
bits_data = randi([0, 1], 1, 10); 
s_data = modulatePPM(bits_data, Fse);
s_full = [sp, s_data];

%% 3. Distorsions 
delta_t_samples = randi([0, 100]);
delta_f = 0;  
phi0 = 0;

fprintf('Distorsions: δt=%d éch (%.2f µs)\n', delta_t_samples, delta_t_samples*Te*1e6);

% Application distorsions
y_distorted = [zeros(1, delta_t_samples), s_full];

%% 4. Synchronisation temporelle
[delta_t_hat, rho, y_sync] = synchronisation_temporelle(y_distorted, sp, fe);
delta_t_est = round(delta_t_hat * fe);

fprintf('\n=== RÉSULTATS SYNCHRONISATION TEMPORELLE ===\n');
fprintf('Délai réel:    %d échantillons\n', delta_t_samples);
fprintf('Délai estimé:  %d échantillons\n', delta_t_est);
fprintf('Erreur:        %d échantillon(s)\n', abs(delta_t_est - delta_t_samples));
fprintf('Corrélation max: %.4f\n', max(rho));


%% 5. Visualisation
figure('Position', [100, 100, 1000, 400]);

% Graphique 1: Corrélation
subplot(1,3,1);
t_corr = (0:length(rho)-1) * Te * 1e6;
plot(t_corr, rho, 'g-', 'LineWidth', 2); hold on;
[max_rho, idx_max] = max(rho);
plot(t_corr(idx_max), max_rho, 'ro', 'MarkerSize', 8, 'LineWidth', 2);
plot(delta_t_samples*Te*1e6, max(rho), 'kx', 'MarkerSize', 10, 'LineWidth', 2);
xlabel('Délai (µs)'); ylabel('|ρ(δ''_t)|'); 
title('Corrélation Normalisée');
legend('Corrélation', 'Max estimé', 'Délai réel', 'Location', 'best'); 
grid on; ylim([0, 1.1]);

% Graphique 2: Préambules comparés
subplot(1,3,2);
t = (0:Np-1) * Te * 1e6;
plot(t, sp, 'b-', 'LineWidth', 2, 'DisplayName', 'Préambule émis'); hold on;
if ~isempty(y_sync) && length(y_sync) >= Np
    plot(t, y_sync(1:Np), 'r--', 'LineWidth', 1.5, 'DisplayName', 'Préambule sync');
end
xlabel('Temps (µs)'); ylabel('Amplitude'); 
title('Alignement Préambules');
legend; grid on;

% Graphique 3: Performance
subplot(1,3,3);
bar([1, 2, 3], [delta_t_samples, delta_t_est, abs(delta_t_est - delta_t_samples)]);
set(gca, 'XTickLabel', {'δt réel', 'δt estimé', 'Erreur'});
ylabel('Échantillons');
title('Performance Synchronisation');
grid on;

% Ajouter valeurs sur les barres
text(1, delta_t_samples, sprintf('%d', delta_t_samples), ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontWeight', 'bold');
text(2, delta_t_est, sprintf('%d', delta_t_est), ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontWeight', 'bold');
text(3, abs(delta_t_est - delta_t_samples), sprintf('%d', abs(delta_t_est - delta_t_samples)), ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontWeight', 'bold');

%% 6. Test statistique
fprintf('\n=== TEST STATISTIQUE ===\n');
success_count = 0;
total_tests = 10;

for i = 1:total_tests
    delta_t_test = randi([0, 100]);
    y_test = [zeros(1, delta_t_test), s_full];
    [delta_t_hat_test, rho_test, ~] = synchronisation_temporelle(y_test, sp, fe);
    delta_t_est_test = round(delta_t_hat_test * fe);
    
    if abs(delta_t_est_test - delta_t_test) <= 1
        success_count = success_count + 1;
    end
end

fprintf('Réussite: %d/%d tests (%.1f%%)\n', success_count, total_tests, 100*success_count/total_tests);

