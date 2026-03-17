files = dir('5nMagreggatecatcut.mat')

for file = files'
    
    eb_raw = dlmread(strcat(file.name, 'save.dat'));

    q = 1;
    m = 1;
    eb_data = zeros (1000, 1);
    eb_traces = {};
    for i = 1:length(eb_raw)
        if eb_raw(i, 1)  ==   q
            eb_data(m) = eb_raw(i, 2);
            m = m+1;
        else
            eb_traces(q) = {eb_data};
            eb_data = zeros(1000,1);
            eb_data(1) = eb_raw(i, 2);
            q = q +1;
            m = 2;
        end

    end
    eb_traces(q) = {eb_data};
    fraction_closed = [];
    i = 1;
    for trace = eb_traces
        n = 1;
        dummy_trace = [];
        array_trace = trace{1};
        for data = 1:length(array_trace)
       
            if array_trace(data) > mean(array_trace, 'all')
                dummy_trace(n) = 1;
            else
                dummy_trace(n) = 0;
            end
            
            n = n +1;
        end
        if abs(array_trace(data) - mean(array_trace, 'all'))< .0001
            continue
        end
        fraction_closed(i) = double(mean(dummy_trace, 'all'));  
        i = i+1;
    end
    fraction_closed;
    mean(fraction_closed)
end
