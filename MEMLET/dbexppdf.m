function values = dbexppdf (xvalues, params, tmin)

A = params(1);
k1 = params(2);
k2 = params(3);
values = zeros(length(xvalues),1);

for i = 1:length(xvalues)
    values(i) = (A*k1*exp(-k1*xvalues(i))+(1-A)*k2*exp(-k2*xvalues(i)))/(A*exp(-k1*tmin)+(1-A)*exp(-k2*tmin));
end
end



