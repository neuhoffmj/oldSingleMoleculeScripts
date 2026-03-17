function RawToVBFRET( fname )
%This function reads a .mat file 'fname' which has the 'traces'
%construct and convert the donor and acceptor traces to vbFRET-readable file.

% 'traces' construct in file 'fname' must already have the field 'donr' & 'acptr' in
% it
corr = 1.1;                           % donor correction factor 

    if nargin<1
        fname='*sel.mat';
    end
files=dir(fname);
 

for file=transpose(files)
    if ~strcmp(file.name(1:3),'vbr')
        sname = ['vbr_',file.name];

        load(file.name);
        
        

        N = size(traces,2);    % total number of traces in the input file
        len = length(traces(1).donr);
        data = cell(1,N);

        for i = 1:N
            %donor and acceptor "backgrounds"  
%             BGD = min(traces(i).donr)- 10;
%             BGA = min(traces(i).acptr) - 10;
%             traces(i).FRET = (traces(i).acptr-BGA)./((traces(i).acptr-BGA)+corr*(traces(i).donr-BGD));
%            traces(i).donr
             
             data(i)={[ones(len,1), traces(i).donr]};
        end

        save(sname,'data');
        
    end

end
end

