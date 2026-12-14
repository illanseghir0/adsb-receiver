%% PROJET TS229 : SEGHIR illan & BOUSSENNA Mohamed Amine
addpath('src/PHY', 'src/MAC');  % functions in the root folder take precedence


%% Tâche 1) Couche physique ADS-B & Prise en main de la chaine de communication ADSB :

close all;
clear;
clc;


% Paramètres communs 5) et 6)
Ts  = 1e-6;
fe  = 20e6;
Te  = 1/fe;
Fse = round(Ts/Te);
p1 = [ones(Fse/2,1); zeros(Fse/2,1)]; % PPM
p0 = [zeros(Fse/2,1); ones(Fse/2,1)];
Ep = sum(p1.^2);

% Paramètres sous-tâche 5) : séquence de bit donnée :
bits = [1 0 0 1 0];
Nbits = length(bits);

% Paramètres sous-tâche 6) : échantillon randomsisé :
% Nbits = 1000;         
% bits  = randi([0 1], 1, Nbits);


% signal émis s[n]
s = modulatePPM(bits, Fse);

% BBG
sigma2 = 0.1; 
n = sqrt(sigma2)*randn(size(s));

y = s; % +n si on veut ajouter le bruit

% filtre adapté
h  = flipud(p1);
rl = conv(y, h);

% Energie de l'impulsion
v0 = Ep;

% Extraction des corrélations par symbole 
Y  = reshape(y, Fse, Nbits);
rk = [ (p1.'*Y).'  (p0.'*Y).' ];

% Décision
bits_hat = demodulatePPM(y, Fse);

Kshow = Nbits;
L = Kshow*Fse;
t = (0:L-1)*Te*1e6;

% Affichage figures sous-tâche 5)
figure; 
plot(t, s(1:L)); 
xlabel('Temps (\mus)'); ylabel('s[n]'); 
title('Signal émis s_l(t)'); grid on;


figure; 
plot(rl); 
xlabel('n (échantillons)'); ylabel('r_l[n]'); 
title('Sortie du filtre adapté r_l(t)'); grid on;


figure; 
stem(0:Kshow-1, rk(1:Kshow,1), 'filled'); hold on;
stem(0:Kshow-1, rk(1:Kshow,2), 'filled'); 
xlabel('Indice symbole k'); ylabel('r_m');
legend('r_{2k}','r_{2k+1}'); 
title('Échantillons r_m'); grid on;


Nb_errors = sum(bits ~= bits_hat);
fprintf('Nombre de bits erronés : %d sur %d\n', Nb_errors, length(bits));
figure;
stairs(0:length(bits)-1, bits, 'LineWidth', 1.5); hold on;
stairs(0:length(bits_hat)-1, bits_hat, '--', 'LineWidth', 1.5);
xlabel('Indice du bit'); ylabel('Valeur du bit');
legend('Bits émis','Bits décodés');
title(sprintf('Comparaison bits émis vs bits décodés (%d erreurs)', Nb_errors));
grid on;



% sous-tâche 6) : Modélisation du TEB simulée vs théorique :

% Paramètres supplémentaires
EbN0dB = 0:10;
TEB_sim = TEBPPM(Fse, Nbits, EbN0dB);
TEB_th  = 0.5*erfc( sqrt(10.^(EbN0dB/10))/sqrt(2) );

% tracé TEB
figure;
semilogy(EbN0dB, TEB_sim, 'o-'); hold on;
semilogy(EbN0dB, TEB_th, 'x--');
grid on; xlabel('E_b/N_0 (dB)'); ylabel('TEB');
legend('Simulé','Théorique Q(\surd(E_b/N_0))');
title('PPM binaire : TEB simulé vs théorique');



%% Tâche 2) : Couche physique ADS-B Densité spectrale de puissance :

close all;
clear;
clc;

% Paramètres
Ts  = 1e-6;
fe  = 20e6;
Te  = 1/fe;
Fse = round(Ts/Te);

% Longueur Welch
Nfft   = 256;
Lmin   = 100;
Ns_min = Lmin * Nfft;
Nbits  = ceil(Ns_min / Fse);

% modulation PPM
bits = randi([0 1], 1, Nbits);
s    = modulatePPM(bits, Fse);

% Retrait de la moyenne
s0 = s - 0.5;

% Estimation DSP
[Xest,  f ] = Mon_Welch (s0, Nfft, fe);

% centrage par repli des axes de fréquence
fc  = f;   fc(fc>=fe/2)  = fc(fc>=fe/2)  - fe;   [fc,  i1] = sort(fc);   Xc   = Xest(i1);

% DSP théorique sur l’axe fc
arg = (fc*Ts)/2;
sinc0 = @(x) (sin(pi*x) + (x==0)) ./ (pi*x + (x==0));  % sinc without the Signal Processing Toolbox
Pf2 = (pi^2*(fc.^2)*Ts^4/16) .* (sinc0(arg).^4);
Sth = (1/Ts) * Pf2;

% Tracé
figure;
plot(fc/1e6,  Xc,   'o-'); hold on;
plot(fc/1e6,  Sth,  'r--','LineWidth',1.2);
grid on; xlabel('f (MHz)'); ylabel('DSP');
legend('Welch (simu)','Théorie (sans raie DC)','Location','best');
title('DSP de s_l(t) : Welch vs théorie');



%% TÂCHE 6 : Couche MAC ADS-B Implémentation de la couche MAC :

clear;
close all;
clc;


% sous-tâche 1) : 
% 
% Position vol FTC = [9, 18] U [20,22] ; 
% Identification FTC= [1,4]

% sous-tâche 2 & 3

% Position ENSEIRB-Matmeca
refLon = -0.606629;
refLat = 44.806884;

% loading trames
S = load('adsb_msgs.mat');
fn = fieldnames(S);
frames = S.(fn{1});
N = size(frames, 2);

% Initialisations tabs
lats = nan(1,N); 
lons = nan(1,N); 
alts = nan(1,N);
types = nan(1,N); 
callsign = '';


% Décodage trames
for i = 1:N
    pkt = frames(:,i).';
    reg = bit2registre(pkt, refLon, refLat);

    if ~isempty(reg.format)
        types(i) = reg.type;

        if ~isempty(reg.nom) && isempty(callsign)
            callsign = reg.nom;
        end

        if ~isempty(reg.altitude)
            alts(i) = double(reg.altitude);
        end

        if ~isempty(reg.latitude) && ~isempty(reg.longitude)
            lats(i) = double(reg.latitude);
            lons(i) = double(reg.longitude);
        end
    end
end



% Construction trajectoire
idx = ~isnan(lats) & ~isnan(lons);
lats_trk = lats(idx);
lons_trk = lons(idx);

% Image de fond
imgPath = 'fond.png';
Bornes    = [-1.20 0.60 44.45 45.15];

% Print
if isempty(lats_trk)
    figure(1); 
    clf; 
    plot(0,0,'.'); 
    axis off;
    if ~isempty(callsign)
        title(sprintf('Aucune position décodée pour %s', callsign));
    else
        title('Aucune position décodée');
    end
else
    plot_carte_traj(lons_trk(:), lats_trk(:), imgPath, Bornes);
    if ~isempty(callsign)
        title(sprintf('Trajectoire %s (%d points)', callsign, numel(lats_trk)));
    else
        title(sprintf('Trajectoire (%d points)', numel(lats_trk)));
    end
end