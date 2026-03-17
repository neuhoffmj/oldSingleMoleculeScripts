function []=analyzeQuench()
sampleIDs={};

fileList = dir('*1.dat');
fileNameList{size(fileList,1)}='';
for i=1:size(fileList,1)
    fileNameList{i}=fileList(i).name;
end
signalLetters={'A','B','C','D','E','F'};
blankLetters={'K','L','M','N','O','P'};
for i=1:size(fileList,1)
   name=fileList(i).name;
   %if the file is a signal
   if ismember(name(1),signalLetters)
       %get the letter and number before the '1.dat' or 'c31.dat'. This is the sampleID
       if strfind(name,'c')
           sampleID=name(1:size(name,2)-7);
       else
           sampleID=name(1:size(name,2)-5);
       end
       %if we haven't seen this ID before add it to sampleIDs
       if ~ismember(sampleID,sampleIDs)
            sampleIDs{size(sampleIDs,2)+1}=sampleID;
       end
       %now we have an integer index for this sample
       sampleIndex=find(strcmp(sampleID,sampleIDs));
       if strfind(name,'c3')%changed a 5 to a 3 bd
           cy5SignalFiles{sampleIndex}=name;
       else
           signalFiles{sampleIndex}=name;
       end
       %typically the sample number is the concentration
       if strfind(name,'c')
            Conc(sampleIndex)=str2double(name(2:size(name,2)-7));
       else
            Conc(sampleIndex)=str2double(name(2:size(name,2)-5));
       end
       %I have a convention of putting a leading zero before the number
       %when I want to have a decimal point 03 = 0.3
       if Conc(sampleIndex)>0 && strcmp(name(2),'0')
           Conc(sampleIndex)=Conc(sampleIndex)/10;
           if strcmp(name(3),'0')
                Conc(sampleIndex)=Conc(sampleIndex)/10;
           end
       end

       %put in the blank data
       %Two cases for if we're using 'c3' and 'cy5' or if we're not
       if isempty(strfind(name,'c'))
           %do we have a blank specific to this letter?
           thisBlankLetter=blankLetters{find(strcmp(signalLetters,sampleID(1)))};
           %if we do have a specific blank
           blankFileName=[thisBlankLetter,sampleID(2:end),'1.dat'];
           if ismember( blankFileName,fileNameList)
               blankFiles{sampleIndex}=blankFileName;
           %if we don't have a specific blank 
           else
               blankFileName=['K',sampleID(2:end),'1.dat'];
               if ismember( blankFileName,fileNameList)
                blankFiles{sampleIndex}=blankFileName;
               else
                   display('Cant find blank file for ');
                   display(blankFileName);
               end
           end
       else
           donOrAcc=name(strfind(name,'c')+1);
           %do we have a blank specific to this letter?
           thisBlankLetter=blankLetters{find(strcmp(signalLetters,sampleID(1)))};
           %if we do have a specific blank
           blankFileName=[thisBlankLetter,sampleID(2:end),'c',donOrAcc,'1.dat'];
           if ismember( blankFileName,fileNameList)
               if donOrAcc=='5' %3->5 bd
                    blankFiles{sampleIndex}=blankFileName;
               else
                    cy3BlankFiles{sampleIndex}=blankFileName;
               end
           %if we don't have a specific blank 
           else
               blankFileName=['K',sampleID(2:end),'c',donOrAcc,'1.dat'];
               if ismember( blankFileName,fileNameList)
                    if donOrAcc=='5'
                        blankFiles{sampleIndex}=blankFileName;
                    else
                        cy3BlankFiles{sampleIndex}=blankFileName;
                    end
               else
                   display('Cant find blank file for ');
                   display(blankFileName);
               end
           end
       end
       
   end
end
numSamples=size(Conc,2);


for i = 1:numSamples
try
%----------------------DONOR Excitation Data------------------------------
    
    % Open signal File
    fid = fopen(signalFiles{i});
    if fid==-1;
        disp(strcat('file not found: ',signalFiles{i}))
    end;
    fgetl(fid);
    fgetl(fid);
    signal = fscanf(fid, '%f %f %f %f %f %f %f %f', [8 inf])';
    fclose(fid);
    
    % Open blank File
    fid = fopen(blankFiles{i});
    if fid ~= -1;
        fgetl(fid);
        fgetl(fid);
        blank = fscanf(fid, '%f %f %f %f %f %f %f %f', [8 inf])';
        fclose(fid);
    else
        blank = [signal(:,1),ones(length(signal),1),zeros(length(signal),1)];
        'No DonExBnk file'
    end
    
    %open cy3 signal file if it exists
    cy3Signal=[];
    if exist('cy3SignalFiles','var'); %5->3 bd
        fid = fopen(cy3SignalFiles{i});%5->3 bd
        if fid~=-1;
            fgetl(fid);
            fgetl(fid);
            cy3Signal = fscanf(fid, '%f %f %f %f %f %f %f %f', [8 inf])';
            fclose(fid);
            %now open the cy3 blank file
            fid = fopen(cy3BlankFiles{i});
            if fid~=-1;
                fgetl(fid);
                fgetl(fid);
                cy3Blank = fscanf(fid, '%f %f %f %f %f %f %f %f', [8 inf])';
                fclose(fid);
            end
        end
    end
    
    % Corrected Donor Signal - Corrected Blank (Sc/Rc)
    signalBG = horzcat(signal(:,1),signal(:,4)-blank(:,4));
    
    donorEmissionSection=signalBG(signalBG(:,1)>=660 & signalBG(:,1) <=680,:);
    
    I(i)=mean(donorEmissionSection(:,2));
    
    %scaling 'I' by the intensity of the cy5%3BD signal
    if  ~isempty(cy3Signal)
        cy3SignalBG = horzcat(cy3Signal(:,1),cy3Signal(:,4)-cy3Blank(:,4));
        accEmissionSection=cy3SignalBG(cy3SignalBG(:,1)>=660 & cy3SignalBG(:,1) <=676,:);
        cy3ScalingFactor=mean(accEmissionSection(:,2));
        I(i)=I(i)/cy3ScalingFactor;
    end
    
    
catch err
    display(['error on ',sampleIDs{i}]);
    display(err);
end
end
I=I';

fid = fopen('output.txt','w');
fprintf(fid,'%-15s %-30s %-15s %-15s %-15s %-15s \n','date','sample','sampleID','conc','I');
for i = 1:size(Conc,2) 
    fprintf(fid,'%-15s %-15d %-15.3d \n',sampleIDs{i},Conc(i),I(i));
end
%----------------------
%grouping concentrations to get fret efficiency means and errors for
%each concentration.  concOut, meanFretOut, errorFretOut are output data
%arrays that can be used to create a fret vs concentration graph with error
%bars.  fretLists is a cell array of arrays with each cell associated with
%one concentration and the array in that cell containg the fret efficencies
%of each data point take.  
concOut=[];
meanIOut=[];
errorIOut=[];
weightsOut=[];
ILists={};
for i=1:size(Conc,2)
    if ~ismember(Conc(i),concOut)
        concOut=cat(1,concOut,Conc(i));
        ILists=cat(1,ILists,{[]});
    end
    concOutInd=find(concOut==Conc(i));
    ILists{concOutInd}=cat(2,ILists{concOutInd},I(i));
end
for i=1:size(concOut,1)
    meanIOut(i)=mean(ILists{i});
    errorIOut(i)=sqrt(var(ILists{i})) / sqrt(size(ILists{i},2));
    weightsOut(i)=1 /( errorIOut(i) )^2;
    if( errorIOut(i)==0 )
        weightsOut(i)=1;
    end
    
end
fprintf(fid,'%-15s %-15s %-15s \n','Concentration','mean','error in mean');
for i = 1:size(concOut,1) 
    fprintf(fid,'%-15d %-15.3d %-15.3d \n',concOut(i), meanIOut(i)/min(meanIOut), errorIOut(i)/min(meanIOut) );
end
%-------------------------------------
outputList={};
%outputList is a cell array.  It contains one row for each
%titration. The first column is the arrays of concentrations for that
%titration, and the second column is the array of fret values for that
%titration.
outputList{size(signalLetters,2),2}=[];
for i=1:numSamples
    currentID=char(sampleIDs(i));
    currentTitration=currentID(1);
    titrationIndex=find(ismember(signalLetters,currentTitration));
    outputList{titrationIndex,1}=[outputList{titrationIndex,1},Conc(i)];
    outputList{titrationIndex,2}=[outputList{titrationIndex,2},I(i)];
end
%% normalize each titration by itself
for i = 1:titrationIndex
    outputList{i,2} = outputList{i,2}/max(outputList{i,2});
end
%----Fitting------------------------------------
% for fit plots 
[path, dirname]=fileparts(pwd);
figure(1);
Kd=[];
errorKd=[];

a=[];%fit parameter result arrays
b=[];%fit parameter result arrays
fitLineSpec={'r-','g-','b-','c-','m-','k-'};
dataLineSpec={'ro','go','bo','co','mo','ko'};
for i=1:size(signalLetters,2)
    if (isempty(outputList{i,1}))
        continue;
    end
    [xData, yData] = prepareCurveData( outputList{i,1}, outputList{i,2} )
    
    % Set up fittype and options.
    ft = fittype( '1 - a./((kd./x) + 1);', 'independent', 'x', 'dependent', 'y' );
    opts = fitoptions( 'Method', 'NonlinearLeastSquares' );
    opts.Display = 'Off';
    opts.StartPoint = [0.812949396081727 0.815035606300394];

    % Fit model to data.
    [fitresult, gof] = fit( xData, yData, ft, opts);
    %get 1 sigma confidence bounds
    ci=confint(fitresult,.68);
    %append results to appropriate result arrays
    errorKd=[errorKd,ci(2,2)-fitresult.kd]; 
    Kd=[Kd,fitresult.kd];
    a=[a,fitresult.a];
    
    
    % Plot fit with data.
    thePlot=plot(fitresult,cell2mat(fitLineSpec(i)), xData, yData, cell2mat(dataLineSpec(i)));
    set(get(thePlot(1),'Parent'), 'XScale', 'log')
    text(0,1.4,dirname);
    hold on

    %result to output file
    resultString=sprintf('Kd=%d +/-:%d at .68 confidence',fitresult.kd,errorKd(i));
    
    fprintf(fid,[resultString,'\n']);
    %plotting dat

    hgsave(gcf,['output ',int2str(i),'.fig']);
end


answer = inputdlg('What is the name of your titrant?');
    
xlbl = strcat ('[', answer, '] nM');
xlabel(xlbl,'FontSize',32)
ylabel('Cy5 Emission','FontSize',32)
title(strcat(['Cy5 Quenching of ' answer]), 'FontSize',32)


meanKd=sum(Kd./(errorKd.^2))/sum(1./(errorKd.^2));% weighted average given 68% confidence intervals
if size(Kd,2)==1
    degOfFree=1;
else
    degOfFree=size(Kd,2)-1;
end
errMeanKd=sqrt(...
    1/(sum(1./(errorKd.^2)))*...
    1/degOfFree*...
    sum((Kd-meanKd).^2./errorKd.^2)   );%error in weighted mean
meanA=mean(a);
meanB=mean(b);
resultString=sprintf(['Kd average=%d +/-%d\n',...
    'a=%d  b=%d'],meanKd,errMeanKd,meanA,meanB);
disp(resultString);
fprintf(fid,resultString);
save('output.mat');
fclose(fid);

%now I want to save the fit data and scaled data points so they can be plotted later
%concentration ranges from 
fid=fopen('fitOutput.csv','w');
%first few lines are going to be the scaled data
maxI=1+meanB;
minI=1-meanA+meanB;
fprintf(fid,'%-15s, %-15s, %-15s \n','Concentration','NormFret','NormError');
for i = 1:size(concOut,1) 
    fprintf(fid,'%-15d, %-15.3d, %-15.3d \n',concOut(i), ...
        meanIOut(i)/max(I), ...
        errorIOut(i)/max(I) );
end
fprintf(fid,'\n');
%now for the fits
npoints=100;
maxConc=30000;
minConc=.01;
fprintf(fid,['concentration,fit,normailzedFit','\n']);
line=sprintf('0,%d ,1',1+meanB);
fprintf(fid,[line,'\n']);
for i=0:npoints
    conc=minConc*exp(i*log(maxConc/minConc)/npoints);
    fitPoint=1 - meanA/((meanKd/conc) + 1)  + meanB;
    normFit=fitPoint/min(I);
    line=sprintf('%d,%d,%d',conc,fitPoint,normFit);
    fprintf(fid,[line,'\n']);
end
fclose(fid);

% try making a plot of all spectra on top of each other. 
xDatacell = outputList(:,1);
yDatacell = outputList(:,2);
[xData, yData] = prepareCurveData( mean(cell2mat(xDatacell)), mean(cell2mat(yDatacell)) );
yData = yData/max(yData);
f=figure(2);

set(gcf,'color','white')

e = errorbar(xData, yData, std(cell2mat(yDatacell))/max(mean(cell2mat(yDatacell))) , 'o');
e.LineWidth = 2;
e.MarkerSize = 12;
hold on

e.Parent.XScale = 'log';
axis([min(xData), max(xData), 0, 1.1]);
[fitresult, gof] = fit( xData, yData, ft, opts);
p = plot(fitresult, xData, yData);
p(2).LineWidth = 2;
end




