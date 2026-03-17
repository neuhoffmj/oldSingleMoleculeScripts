


function data = normalizeTraces (filename)
%% load the .mat file with traces from TracesView
load (filename, 'traces')
%% collect only the donr part of those traces
numtraces = size([traces.donr],2);
data = cell(1,numtraces);

%% Normalize each trace by the maximum donor value in that trace
for trace = 1:numtraces
    currentTrace = traces(trace).donr;
    maximum = max (currentTrace);
    length = size(currentTrace,1);
    normalizedDonrTrace = zeros(length,1);
    dummyTrace = zeros(length,1);
    
    %%% Creates dummy data so that the "acceptor/donor+acceptor"
    %%% calculation is an identity operator (the "FRET output" is equal to
    %%% the normalized donor signal
    for x = 1:length
        normalizedDonrTrace(x) = currentTrace(x)/maximum;
        dummyTrace(x) = 1-currentTrace(x)/maximum;
    end
    data(trace)={[dummyTrace, normalizedDonrTrace]};
    
end
%%% appends prefix to the filename and saves new file of .mat traces with
%%% normalize PIFE data for input into vbFRET
outputname = strcat('norm', filename);
save (outputname , 'data')
