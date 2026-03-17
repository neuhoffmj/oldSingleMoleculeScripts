%%% prob calculation
NStrands = 5;
lnZ = NStrands * log(1 + exp(38) + exp(40) + exp(79) + exp(97));


Closed = 0;

for x = 1:NStrands
    for y = 0:(NStrands-x)
        for z = 0:(NStrands-x-y)
            for q = 0:(NStrands-x-y-z)
                Closed = Closed + exp(97*x) + exp(79*y) + exp(40*z) + exp(38*q)
                
            end
        end
    end
end
lnClosed = log (Closed)
Prob = exp(lnClosed) / exp(lnZ)

