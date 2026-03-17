function values = dbexppdfnotminoneminus(xvalues, params) 
    A = params(1);
    k1 = params(2);
    k2 = params(3);
    values = zeros(length(xvalues),1);
    
    for i = 1:length(xvalues)
        values(i) = A*(exp(-k1*xvalues(i)) - exp(-k2*xvalues(i)))+exp(-k2*xvalues(i));
    end
end



