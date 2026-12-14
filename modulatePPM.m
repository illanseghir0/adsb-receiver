function s = modulatePPM(bits, Fse)
    p1 = [ones(Fse/2,1); zeros(Fse/2,1)];
    p0 = [zeros(Fse/2,1); ones(Fse/2,1)];
    P  = [p0 p1];
    S  = P(:, bits+1);
    s  = S(:).';
end
