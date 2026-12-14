%% bit2registre
% bit2registre est une fonciton qui prend un paquet lu sur le canal et en
% extrait les informations.
%
% La syntaxte est la suivante : registre = decodeADSB(bitPacketCRC)
%
% bitPacketCRC est le message re�u (sans le pr�ambule), c'est un message
% binaire de 112 bits
%
% la sortie est un registre contenant ...

function registre = bit2registre(bitPacketCRC,refLon,refLat)


% Var
registre = struct('adresse',[], 'format',[], 'type',[], 'nom',[], 'altitude',[], 'timeFlag',[], 'cprFlag',[], 'latitude',[], 'longitude',[]);

% Vérification format
if numel(bitPacketCRC) ~= 112 
    return;
end
b = logical(bitPacketCRC(:).');

% Découpe champs
DF = b(1:5);
CA = b(6:8);
AA = b(9:32);
ME = b(33:88);
PI = b(89:112);

% CRC
[~, crc_err] = decodeCRC(b);
if crc_err
    return;
end

registre.format  = bin2int(DF);
registre.adresse = AA;
FTC              = bin2int(ME(1:5));
registre.type    = FTC;

% Cas FTC
if FTC >= 1 && FTC <= 4
    sixbits = reshape(ME(9:56), 6, []).';
    codes   = bin2int(sixbits);
    nom = '';
    for i = 1:length(codes)
        idx = codes(i);
        if idx >= 1 && idx <= 26
            nom = [nom, char('A' + idx - 1)];
        elseif idx >= 48 && idx <= 57
            nom = [nom, char('0' + (idx - 48))];
        else
            nom = [nom, ' '];
        end
    end
    registre.nom = strtrim(nom);

elseif (FTC >= 9 && FTC <= 18) || (FTC >= 20 && FTC <= 22)
    alt_bits          = ME(9:20);
    registre.altitude = bin2int(alt_bits);
    registre.timeFlag = ME(21);
    registre.cprFlag  = ME(22);

    if ~isnan(refLat) && ~isnan(refLon)
        latCPR = bin2int(ME(23:39));
        lonCPR = bin2int(ME(40:56));
        [lat, lon] = cpr_local_decode(latCPR, lonCPR, registre.cprFlag, refLat, refLon);
        registre.latitude  = lat;
        registre.longitude = lon;
    end

elseif FTC >= 5 && FTC <= 8
    registre.timeFlag = ME(21);
    registre.cprFlag  = ME(22);

    if ~isnan(refLat) && ~isnan(refLon)
        latCPR = bin2int(ME(23:39));
        lonCPR = bin2int(ME(40:56));
        [lat, lon] = cpr_local_decode(latCPR, lonCPR, registre.cprFlag, refLat, refLon);
        registre.latitude  = lat;
        registre.longitude = lon;
    end
end
end






function [lat, lon] = cpr_local_decode(latCPR, lonCPR, cprFlag, refLat, refLon)

NZ = 15;
if cprFlag==0
    Dlat = 360/(4*NZ);
else
    Dlat = 360/(4*NZ - 1);
end
yz = latCPR / 131072;
xz = lonCPR / 131072;

j = floor(refLat / Dlat) + floor(0.5 + (mod(refLat, Dlat)/Dlat) - yz);
lat = Dlat * (j + yz);
if lat > 90,  lat = lat - 180; end
if lat < -90, lat = lat + 180; end

NL = cprNL(lat);
if NL - cprFlag > 0
    Dlon = 360 / (NL - cprFlag);
else
    Dlon = 360;
end
m = floor(refLon / Dlon) + floor(0.5 + (mod(refLon, Dlon)/Dlon) - xz);
lon = Dlon * (m + xz);
if lon > 180,  lon = lon - 360; end
if lon < -180, lon = lon + 360; end
end

function nl = cprNL(lat)
NZ = 15;
if abs(lat) >= 87
    nl = 1;
else
    a = 1 - cos(pi/(2*NZ));
    c = cosd(lat).^2;
    nl = floor(2*pi ./ acos(1 - a./c));
    nl = max(nl, 1);
end
end

function v = bin2int(B)
% MSB-first binary rows to integers (same as bi2de(B,'left-msb'), without the Communications Toolbox)
v = double(B) * (2.^(size(B,2)-1:-1:0)).';
end
