function [adjdelG, deltaTm] = adjdeltaG(mgconc, naconc, oligoconc, oligoseq)


%%oligoseq = cell2mat(inputdlg('Please enter the oligo sequence'));

prop = oligoprop(oligoseq, 'PRIMERCONC',oligoconc/2, 'SALT',  1); %%for self-binding, we divide the true concentration by 2 to acquire eff conc. Note that delG is not conc dependent but Tm is.

initTm = prop.Tm(5) + 273.15 %%Tm(5) is calculated with Nearest-neighbor (SantaLucia Jr., 1998)
R = sqrt(mgconc)/naconc;

if R < 0.22
    correction = (((4.29*prop.GC/100)-3.95)*log(naconc)+ 0.94*(log(naconc)^2))*10^-5;
else
    a = 3.92;
    d = 1.42;
    g = 8.31;
    if R < 6
        a = 3.92 * (0.843-0.352*sqrt(naconc) * log(naconc));
        d = 1.42 * (1.279 -4.03*(10^-3)*log(naconc) -8.03*(10^-3)*log(naconc)^2);
        g = 8.31 * (0.486 -0.258*log(naconc) + 5.25* (10^-3)*log(naconc)^3);
    end
    correction1 =( a - 0.911*log(mgconc)) ;
    correction2 = prop.GC/100*(6.26 + d * log(mgconc)); %%prop.GC is the GC content as a percent (between 0-100)
    correction3 = (1/(2*(length(oligoseq)-1)) * (-48.2 + 52.5 * log(mgconc) + g * log(mgconc)^2));
    correction = (correction1+correction2+correction3)* 10^-5;
end


adjTm = (1.0/((1.0/initTm)+ correction ) )
deltaTm = adjTm - initTm

deldelS = prop.Thermo(3,1)/adjTm - prop.Thermo(3,1)/initTm; %%prop.Thermo(3,1) is the enthalpy computed with SantaLucia Jr., 1998
R = .001987; %%kcal * K-1 / mole
RT = 273.15+25; %%room temp in kelvin
deldelG = -RT *deldelS
adjdelG = prop.Thermo(3,3) + deldelG %%prop.Thermo(3,3) is delta G computed with SantaLucia Jr., 1998

end
