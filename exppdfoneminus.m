function values = exppdfoneminus(xvalues, params) 
    k1 = params;
    values = zeros(length(xvalues),1);
    for i = 1:length(xvalues)
        values(i) = exp(-k1*xvalues(i));
    end
end
