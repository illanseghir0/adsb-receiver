function [encodedBits] = encodeCRC(bits)
    %entree bits vecteur de 88 bits 

    %sortie encodeBits vecteur de 112 bits (vecteur + CRC)
    
    %polunome generateur
    poly = [1 1 1 1 1 1 1 1 1 1 1 1 1 0 1 0 0 0 0 0 0 1 0 0 1];
    msg = [bits, zeros(1,24)];   % message + 24 zéros
    
    %division
    for i = 1:length(bits)
        if msg(i) == 1
            msg(i:i+24) = xor(msg(i:i+24), poly);
        end
    end
    
    % Le reste (24 bits)
    crc = msg(end-23:end);
    
    % Message + CRC
    encodedBits = [bits crc];
end



