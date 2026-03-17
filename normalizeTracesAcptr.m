


function data = normalizeTracesAcptr (filename)
%% load the .mat file with traces from TracesView
load (filename, 'traces')
%% collect only the acptr part of those traces
numtraces = size(traces,2);
data = cell(1,numtraces);

%% Normalize each trace by the maximum acceptor value in that trace
for trace = 1:numtraces
    currentTrace = traces(trace).acptr;
    maximum = max (currentTrace);
    length = size(currentTrace,1);
    normalizedAcptrTrace = zeros(length,1);
    dummyTrace = zeros(length,1);
    
    %%% Creates dummy data so that the "acceptor/donor+acceptor"
    %%% calculation is an identity operator (the "FRET output" is equal to
    %%% the normalized acceptor signal)
    for x = 1:length
        normalizedAcptrTrace(x) = currentTrace(x)/maximum;
        dummyTrace(x) = 1-currentTrace(x)/maximum;
    end
    data(trace)={[dummyTrace, normalizedAcptrTrace]};
    
end
%%% appends prefix to the filename and saves new file of .mat traces with
%%% normalize PIFE data for input into vbFRET
outputname = strcat('norm', filename);
save (outputname , 'data', 'traces')
