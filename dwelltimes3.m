function [onRate, offRate, fractionHighAll] = dwelltimes3(varargin)

% --------This is a modified version of dwelltimes
% --------This function does the same thing as 'dwelltimes', except that
% this one keeps all the single point spikes

% --------Note from the original function:   
%    ********************   NOTE   ************************************
%    This function read the vbFRET saved file 'fname', calculate the
%    dwelltimes for each trace and save new varables 'path' and
%    'dwelltimes' in the original file.
%    ******************************************************************

includeSingleSpikes=false;
showPlots=true;
binSizeLow=10;
binSizeHigh=10;
secPerFrame=.075;
cutOffForFitting=1;% 1 for no cutoff. Fraction of events to keep. Keeps the shortest events 
%Here we find the newest .mat file if one is not provided as an argument
%--------------------------
if nargin<1
    fname=getNewestFile();
end
if nargin==1
    if isnumeric(varargin{1})
        secPerFrame=varargin{1};
        fname=getNewestFile();
    else
        fname=varargin{1};
    end
end
if nargin==2
    secPerFrame=varargin{2};
    fname=varargin{1};
end
    

load (fname,'path');   % load idealized traces stored in .mat file

%--------------------------
numTracesNotFluct=0; % I want to count the number of traces that vbFRET found no fluctuations in.
%now I go through and count Tlow and Thigh so I can make a histogram
tlow(50)=0;
thigh(50)=0; %these are the durations of the low fret and high fret states (in frames)
nTlow=0;
nThigh=0;%counters for the number of high and low states

%%%These variables are for comparing traces
tracesLow=zeros(10,2); %these store the average low time (frames) of traces i in (i,1)
                %and the error in the mean of the low time in (i,2)
tracesHigh=zeros(10,2); %same as above with high times.

%This is for storing the fraction of framse that are high fret
%and the weights which are the lengths of the traces in frames.  
fractionHigh=zeros(1,size(path,2));
weightsFractionHigh=zeros(1,size(path,2));

for traceInd=1:size(path,2)
    %These are for getting average fraction high values
    totalPoints=0;
    totalHighPoints=0;
    nTlowFromThisTrace=0; %used to figure out if this trace fluctuated at all
    maxFRET=max(path{traceInd});
    minFRET=min(path{traceInd});
    
    currentState=0;%fret states are 1(low) or 2(high).  0 is what I'm calling the initial state (not included in statistics)
    lastChange=0;%index of frame where there was a state change 111222 -> lastChange=4
    
    tmpTraceLow=zeros(40,1);%these are arrays that hold all the low times for this trace. 
                %It is used to build tracesLow and is re-written for each
                %trace during the loop.
    tmpTraceHigh=zeros(40,1);
    nTmpTraceLow=0; %Same purpose as nTLow and nTHigh except for tmpTraceLow
    nTmpTraceHigh=0;
    
    for timeInd=2:size(path{traceInd},1)
        totalPoints=totalPoints+1;
        if path{traceInd}(timeInd)== maxFRET
            totalHighPoints=totalHighPoints+1;
        end
        if path{traceInd}(timeInd)~=path{traceInd}(timeInd-1)&&... %This is a change index
                    ((includeSingleSpikes)||...  %and we're including single spikes
                     (timeInd-lastChange>1))  %or if the change is greater than one
            if currentState==minFRET %change from a low state.
                nTlow=nTlow+1;
                nTlowFromThisTrace=nTlowFromThisTrace+1;
                tlow(nTlow)=timeInd-lastChange;
                
                nTmpTraceLow=nTmpTraceLow+1;
                tmpTraceLow(nTmpTraceLow)=timeInd-lastChange;
            end
            
            if currentState==maxFRET % changing from a high state
                nThigh=nThigh+1;
                thigh(nThigh)=timeInd-lastChange;
                
                nTmpTraceHigh=nTmpTraceHigh+1;
                tmpTraceHigh(nTmpTraceHigh)=timeInd-lastChange;
            end
           currentState=path{traceInd}(timeInd);
           lastChange=timeInd;
        end
    end
    %now adding this trace's statistics to tracesLow and tacesHigh
    tracesLow(traceInd,1)=mean(tmpTraceLow);
    tracesLow(traceInd,2)=std(tmpTraceLow)/sqrt(nTmpTraceLow);
    tracesLow(traceInd,3)=nTmpTraceLow;
    tracesHigh(traceInd,1)=mean(tmpTraceHigh);
    tracesHigh(traceInd,2)=std(tmpTraceHigh)/sqrt(nTmpTraceHigh);
    tracesHigh(traceInd,3)=nTmpTraceHigh;
    
    %now collecting statistics to find fraction high for this trace
    fractionHigh(traceInd)=double(totalHighPoints)/double(totalPoints);
    weightsFractionHigh(traceInd)=totalPoints;
    
    %if this was not a fluctuating trace add to 
    if nTlowFromThisTrace==0;
        numTracesNotFluct=numTracesNotFluct+1;
    end
end

[tmp,sortedInd]=sort(tracesLow(:,3));
tracesLow=tracesLow(sortedInd,:);
[tmp,sortedInd]=sort(tracesHigh(:,3));
tracesHigh=tracesHigh(sortedInd,:);

%calculating fraction of points that are high for all traces
fractionHighAll=sum(fractionHigh.*weightsFractionHigh)/sum(weightsFractionHigh);
errFractionHighAll=sum(...
    ((fractionHigh-fractionHighAll).*weightsFractionHigh).^2)...
    /sum(weightsFractionHigh.^2);



save(fname, 'path','thigh','tlow','-append');     % add tlow and thigh to orignal file
histTlow=hist(tlow,max(tlow));

histThigh=hist(thigh,max(thigh));
%title('high fret times');

%fitting to get on/off rates.  
%I'm going to fit to the integral of the histogram because that removes the
%whole concept of binning 

%now I do numerical integration on the histogram 
[cumTlow,cumTlowX]=integrateHist(histTlow);%'X' refers to x-axis. This will be used in the fit allong with cumTlow
[cumThigh,cumThighX]=integrateHist(histThigh);

% the model function is the integral of A*exp(-k*x)
ft=fittype('A/k*(1-exp(-k*x))','independent','x','dependent','y');
opts = fitoptions( 'Method', 'NonlinearLeastSquares' );
opts= fitoptions(opts,'Lower',[0,0]);
opts.StartPoint = [50,100];
opts.Display = 'Off';

%doing the actual fits and getting errors (68% confidence intervals)
[fitresultLow,gof]=fit(cumTlowX', cumTlow', ft, opts);
ci=confint(fitresultLow,.68);
errLow=ci(2,2)-fitresultLow.k;
%and again for the high
[fitresultHigh,gof]=fit(cumThighX', cumThigh', ft, opts);
ci=confint(fitresultHigh,.68);
errHigh=ci(2,2)-fitresultHigh.k;
%writing Kon Koff to file
resultString=sprintf('Koff=%d +/-%d \nKon=%d +/-%d\n given in "1/seconds"\nALow=%d AHigh=%d\nTotal fraction high points=%d +/-%d\nNum traces not fluct= %d'...
    ,fitresultLow.k/secPerFrame,errLow/secPerFrame,fitresultHigh.k/secPerFrame...
    ,errHigh/secPerFrame,fitresultLow.A,fitresultHigh.A,fractionHighAll,errFractionHighAll,numTracesNotFluct);

%plotting histogram integrals
if showPlots
    figure
    plot(cumTlowX', cumTlow'/max(cumTlow));
    hold on
end
lowIntFunc= @(x) fitresultLow.A/fitresultLow.k*(1-exp(-1*fitresultLow.k*x));
if showPlots
    plot(cumTlowX',lowIntFunc(cumTlowX)/max(cumTlow),'r');
    title('low fret times in frames');
    figure
    plot(cumThighX', cumThigh'/max(cumThigh));
    hold on
end
highIntFunc= @(x) fitresultHigh.A/fitresultHigh.k*(1-exp(-1*fitresultHigh.k*x));
if showPlots
    plot(cumThighX',highIntFunc(cumThighX)/max(cumThigh),'r');
    title('high fret times in frames');
end
%if there's a data and fits directory here make fname refer to it
%if not create it and do the same
if size(dir('data and fits'),1)<1
    mkdir('data and fits');
end
fname=fullfile(pwd(),'data and fits',fname);
disp(resultString);
fid=fopen([fname,'_output.txt'],'w');
fprintf(fid,resultString);
fclose(fid);


%now plotting the histogrmas
if showPlots
    figure
end
binsTo=max(tlow);
binCenters=(0:binSizeLow:binsTo)+ones(size((0:binSizeLow:binsTo)))*1.4;
histLow=hist(tlow,binCenters);
if showPlots
    hist(tlow,binCenters)
	title('low fret times in frames');
	hold on
end
xLow=1:max(tlow);
yLow=binSizeLow*fitresultLow.A*exp(-fitresultLow.k*xLow);
if showPlots
    plot(xLow,yLow,'r');
end

csvwrite_with_headers([fname,'_dataLow.csv'],horzcat(binCenters'*secPerFrame,histLow'),{'dataLow(sec)','countsLow'});

csvwrite_with_headers([fname,'_fitLow.csv'],horzcat(xLow'*secPerFrame,yLow'),{'xFitLow(sec)','yFitLow'});
if showPlots
    hold off
    figure
end
binsTo=max(thigh);
binCenters=(0:binSizeHigh:binsTo)+ones(size((0:binSizeHigh:binsTo)))*1.4;
histHigh=hist(thigh,binCenters);
if showPlots
    hist(thigh,binCenters)
    title('high fret times in frames');
    hold on
end
xHigh=1:max(thigh);
yHigh=binSizeHigh*fitresultHigh.A*exp(-fitresultHigh.k*xHigh);
if showPlots; plot(xHigh,yHigh,'r'); end

csvwrite_with_headers([fname,'_dataHigh.csv'],horzcat(binCenters'*secPerFrame,histHigh'),{'dataHigh(sec)','countsHigh'});

csvwrite_with_headers([fname,'_fitHigh.csv'],horzcat(xHigh'*secPerFrame,yHigh'),{'xFitHigh','yFitHigh'});
csvwrite_with_headers([fname,'_cumSumHigh.csv'],horzcat(cumThighX'*secPerFrame,...
                                                    cumThigh'/max(cumThigh),...
                                                    highIntFunc(cumThighX)'/max(cumThigh)),...
                                                    {'cumThighX (s)','cumThigh','fit'});
csvwrite_with_headers([fname,'_cumSumLow.csv'],horzcat(cumTlowX'*secPerFrame,...
                                                    cumTlow'/max(cumTlow),...
                                                    lowIntFunc(cumTlowX)'/max(cumTlow)),...
                                                    {'cumTlowX (s)','cumTlow','fit'});
onRate=fitresultHigh.k/secPerFrame;
offRate=fitresultLow.k/secPerFrame;
end

function [cumT, cumTX]=integrateHist(hist)
    %now I do numerical integration on the histogram 
    cumT=zeros(size(hist));
    cumTX=zeros(size(hist)); %'X' refers to x-axis. This will be used in the fit allong with cumTlow
    cumT(1)=0;
    dataPointCount=1; %temporary var that counts non-zero histogram entries
    for i=2:size(hist,2)
        if hist(i)>0
            dataPointCount=dataPointCount+1;
            cumT(dataPointCount)=cumT(dataPointCount-1)+hist(i);
            cumTX(dataPointCount)=i;
        end
    end
    cumT=cumT(1:dataPointCount);
    cumTX=cumTX(1:dataPointCount);
end 





%Fitting to the integral of two exponentials
% opts.StartPoint = [1000,-,0,];
% opts= fitoptions(opts,'Lower',[-1000,-1000,-1000,-100,-100,-100]);
% opts=fitoptions(opts,'Upper',[100,1000,1000,1000]);
% ft3=fittype(...
%     ['A*(1-',...
%     '(-k12pk21pk23 + sqrt(-4*k12k23+k12pk21pk23^2))',...
%     '/(2*sqrt(-4*k12k23+k12pk21pk23^2))',...
%     '*exp(0.5*(-k12pk21pk23 - sqrt(-4*k12k23+k12pk21pk23^2))*t)',...
%     '+ ',...
%     '(1-',...
%       '(-k12pk21pk23 + sqrt(-4*k12k23+k12pk21pk23^2))',...
%       '/(2*sqrt(-4*k12k23+k12pk21pk23^2))',...
%     ')',...
%     '*exp(0.5*(-k12pk21pk23 + sqrt(-4*k12k23+k12pk21pk23^2))*t)',...
%     ')'],....
%     'independent','t','dependent','y');
% [fitresultHigh3,gof]=fit((1:size(cumThigh,2))', cumThigh', ft3, opts);
% %now I take the constants a1,a2,eigV1, eigV2 to find the rates.
% %see mathematica notebook
% a1=fitresultHigh3.a1;
% a2=fitresultHigh.a2;
% eigV1=fitresultHigh.eigV1;
% eigV2=fitresultHigh.eigV2;
% k12=-(1+a1+a2)*eigV1*eigV2/(a1*eigV1+a2*eigV2);
% k21=-(a1*eigV1-eigV2-a1*eigV2)*(eigV1 + a2*eigV1 - a2*eigV2)/...
%     ((1 + a1 + a2)*(a1*eigV1 + a2*eigV2));
% k23=(-a1*eigV1-a2*eigV2)/(1+a1+a2);

%Now that we have the eigenvalues we can solve for the actual rates
% det(M-eigV*I)=0  -> k12*k23*k32 + k23*(k32-k12)*eigV
%                        -(k12+k21+k23)*eigV^2 + eigV^3 = 0
%three equations three unknowns since the k
% [fitresultLow3, gof]=fit((1:size(cumTlow,2))', cumTlow', ftV4, opts);
% ci=confint(fitresultHigh,.68);
% errHigh=ci(2,2)-fitresultHigh.k;

%output results
% resultString=[resultString, sprintf('High:\nk12=%d\nk21=%d\nk23=%d\nLow:\nk32=%d\nk23=%d\nk21=%d\n',...
%     fitresultHighV4.k12, fitresultHighV4.k21, fitresultHighV4.k23, ...
%     fitresultLowV4.k12, fitresultLowV4.k21, fitresultLowV4.k23)];
