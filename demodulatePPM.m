function bits_hat = demodulatePPM(y, Fse)
    p1 = [ones(Fse/2,1); zeros(Fse/2,1)];
    p0 = [zeros(Fse/2,1); ones(Fse/2,1)];
    Nbits = numel(y)/Fse;
    Y = reshape(y, Fse, Nbits);
    r1 = p1.' * Y;
    r0 = p0.' * Y;
    bits_hat = r1 > r0;
end
