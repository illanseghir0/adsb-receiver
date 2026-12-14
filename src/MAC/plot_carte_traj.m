function plot_carte_traj(lon, lat, imgPath, bbox)

    % Verif args
    if nargin < 3 || isempty(imgPath), imgPath = 'fond.png'; end
    if nargin < 4 || isempty(bbox),   bbox    = [-1.20 0.60 44.45 45.15]; end

    lon = lon(:);  
    lat = lat(:);
    if numel(lon) ~= numel(lat)
        error('lon et lat doivent être de même dimension.');
    end

    % Boxing image
    lonW = bbox(1); 
    lonE = bbox(2); 
    latS = bbox(3); 
    latN = bbox(4);

    figure(1); 
    clf; 
    hold on;

    % Fond
    if exist(imgPath,'file')
        I = imread(imgPath);
        image('CData', I, 'XData', [lonW lonE], 'YData', [latN latS]);  % first image row = north
        set(gca,'YDir','normal');   % North up
    else
        warning('Image %s introuvable. Affichage sans fond.', imgPath);
    end
    xlim([lonW lonE]); ylim([latS latN]);

    lat0 = (latS + latN)/2;
    daspect([1 cosd(lat0) 1]);

    % Trajectoire
    if ~isempty(lon)
        plot(lon, lat, 'b-', 'LineWidth', 1.5);
        plot(lon(end), lat(end), 'o', 'MarkerSize', 8, 'MarkerFaceColor','r', 'Color','r');
        text(lon(end)+0.03, lat(end), 'Actual pos', 'FontWeight','bold');
    end

    grid on; 
    box on;
    xlabel('Longitude (°)'); 
    ylabel('Latitude (°)');
end
