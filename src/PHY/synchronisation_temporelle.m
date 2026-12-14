function [delta_t_hat, rho, y_synchronise] = synchronisation_temporelle(y, sp, Fe)
    % Vérification des longueurs
    if length(y) < length(sp)
        delta_t_hat = 0;
        rho = [];
        y_synchronise = y;
        return;
    end
    
    max_corr = 0;
    delta_t_hat_samples = 0;
    rho = zeros(1, length(y) - length(sp) + 1);
    
    % Pré-calcul de la norme du préambule
    norm_sp = sqrt(sum(abs(sp).^2));
    
    % Recherche de correlation max 
    for n = 1:(length(y) - length(sp) + 1)
        % Extraction du segment à tester
        y_segment = y(n:n + length(sp) - 1);
        
        correlation_complexe = sum(conj(sp) .* y_segment);
        norm_y_segment = sqrt(sum(abs(y_segment).^2));
        
        % Métrique normalisée selon la formule théorique
        if norm_sp > 0 && norm_y_segment > 0
            rho(n) = abs(correlation_complexe) / (norm_sp * norm_y_segment);
        else
            rho(n) = 0;
        end
        
        % Mise à jour du maximum
        if rho(n) > max_corr
            max_corr = rho(n);
            delta_t_hat_samples = n - 1;
        end
    end
    
    % Conversion en secondes
    delta_t_hat = delta_t_hat_samples / Fe;
    
    % Synchronisation du signal
    start_idx = delta_t_hat_samples + 1;
    if start_idx <= length(y)
        y_synchronise = y(start_idx:end);
    else
        y_synchronise = [];
    end
end