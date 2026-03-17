function values = exppdfcalcnotmin (xvalues, param)


k1 = param;
values = zeros(length(xvalues),1);

for i = 1:length(xvalues)
    values(i) = k1*exp(-k1*xvalues(i));
end

end