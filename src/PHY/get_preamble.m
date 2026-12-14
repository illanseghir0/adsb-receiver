function [preamble] = get_preamble(Fse)
    %duree de preamble 
    T_total = 8;

    %nombres total d echantillons
    N_total= T_total*Fse;

    %initialisation
    preamble=zeros(1,N_total);

    %impulsion 0.0 0.5
    start1=1;
    end1=start1+Fse/2 -1;
    preamble(start1:end1)=1;

    %impulsion 1 1.5
    start2= Fse +1;
    end2=start2+Fse/2 -1;
    preamble(start2:end2)=1;

    %impulsion 3.5 4
    start3=3.5*Fse +1;
    end3=start3+Fse/2 -1;
    preamble(start3:end3)=1;

    %impulsion 4.5 5
    start4=4.5*Fse+1;
    end4=start4+Fse/2 -1;
    preamble(start4:end4)=1;

end

