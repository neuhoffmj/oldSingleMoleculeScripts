function output = crosscorrelation(array1, array2,maxOffset)
    if nargin==2
        a=size(array1);
        maxOffset=floor(a(1)/2);
    end
    if size(array1)~=size(array2)
         disp('arrays not same length in cross correlation')
    end
    output = zeros(1,maxOffset);
    mu1=mean(array1);
    mu2=mean(array2);
    arraysize=max(size(array1,1),size(array1,2));
    for lag=1:maxOffset
        sum=0;
        for i=1:arraysize-lag
            sum = sum + (array1(i)-mu1)*(array2(i+lag)-mu2);
        end
        output(lag+1)=sum /(arraysize-lag)/sqrt(var(array1)*var(array2));
    end
    output=output(2:size(output,2));
end