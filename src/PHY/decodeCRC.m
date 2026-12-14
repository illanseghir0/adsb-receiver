function [decodedBits,error] = decodeCRC(bits)
%entree bits vecteur 112 bits msg 88 + crc 24

%sortie decodeBits vecteur 88 bits 
%error 0 si on a pas d'erreur 1 si on a 

    %polunome generateur
    poly = [1 1 1 1 1 1 1 1 1 1 1 1 1 0 1 0 0 0 0 0 0 1 0 0 1];

    msg= bits;

    %division
    for i = 1:(length(bits)-24) % 88 bits
        if msg(i) == 1
            msg(i:i+24) = xor(msg(i:i+24), poly);
        end
    end
    
    %verification
    remainder = msg(end-23:end);
    error=any(remainder);

    decodedBits=bits(1:88);


end

