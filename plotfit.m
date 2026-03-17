function  [] = plotfit(frequency, highorlow, tlow, thigh, fittedVals2)


histTlow=hist(tlow,max(tlow));
histThigh=hist(thigh,max(thigh));
cumTlow=zeros(size(histTlow));
cumTlow(1)=histTlow(1);
for i=2:size(histTlow,2)
    cumTlow(i)=cumTlow(i-1)+histTlow(i);
end
%and again for high
cumThigh=zeros(size(histThigh));
cumThigh(1)=histThigh(1);
for i=2:size(histThigh,2)
    cumThigh(i)=cumThigh(i-1)+histThigh(i);
end

if (strcmp('high', highorlow ));
    fitresultHigh.A = fittedVals2(1)
    fitresultHigh.k1 = fittedVals2(2)*frequency
    fitresultHigh.k2 = fittedVals2(3)*frequency
    figure
    semilogy((1:size(cumThigh,2))'/frequency, 1-cumThigh'/(cumThigh(size(cumThigh,2))));
    hold on
    highIntFunc= @(x) 1-(fitresultHigh.A*fitresultHigh.k1*(exp(-1*fitresultHigh.k1*x)) + ...
                            (1-fitresultHigh.A)*fitresultHigh.k2*(exp(-1*fitresultHigh.k2*x)));
    semilogy((1:size(cumThigh,2))'/frequency,1-highIntFunc((1:size(cumThigh,2))/frequency),'r');
    title('high fret times in seconds');
elseif (strcmp('low', highorlow ));
    fitresultlow.A = fittedVals2(1);
    fitresultlow.k1 = fittedVals2(2)*frequency;
    fitresultlow.k2 = fittedVals2(3)*frequency;
    figure
    semilogy((1:size(cumTlow,2))'/frequency, 1-cumTlow'/(cumTlow(size(cumTlow,2))));
    hold on
    lowIntFunc= @(x) (fitresultlow.A*fitresultlow.k1*(exp(-1*fitresultlow.k1*x)) + ...
                            (1-fitresultlow.A)*fitresultlow.k2*(exp(-1*fitresultlow.k2*x)));
    semilogy((1:size(cumTlow,2))'/frequency,1-lowIntFunc((1:size(cumTlow,2))/frequency),'r');
    title('high fret times in seconds');
end
