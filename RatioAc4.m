function RatioAc4()
%This is different from RatioAc2 in that it takes each titration, fits it
%to get a Kd and averages the resulting Kd's 

%This function used to read in a bunch of data from a file that the user
%would have to update each time.  I came up with a convention for naming
%the files that would allow you to not do this.  The convention is:

%A1000c3d1.dat

%the A,B,C in the first position specifies which triplicate measurement
%we're in.  If you're just doing one titration, just put A
%the number is the concentration of the titrant or just 1,2,3. Whatever you
%want.  It doesn't need to be any fixed number of digits.
%There is always a lower case 'c'
%There is always '1.dat' at the end.  The fluorometer puts it there so I
%left it.  
PrintCue = 0;
Date={};
Sample={};
Conc=[];
DonExSig={};
DonExBnk={};
AccExSig={};
AccExBnk={};

sampleIDs={};
sampleName='theSample';
titrantName='theTitrant';
donExWav=510; %used to be 510 bd
accExWav=610;
donCorSig='donorCorrSig.dat';
donCorBnk='donorCorrBlank.dat';
donCorR1=560;
donCorR2=580;
donAbsCo='donorAbsCoef.txt';
accAbsCo='acceptorAbsCoef.txt';
raIntR1=656;
raIntR2=674;

%I want to get a sense of how good or bad a particular blank is, so I
%integrate the donor correlationsignal and the donor signal over these wavelengths (DC
%and DS)and take the difference.  If the blank is good,these regions shoul
%line up pretty well.  They should be outside of the ratioA integration
%region and outside the donor correlaiton scaling region
%(donCorR1,donCorR2)
blankDiscRangeStart=620;
blankDiscRangeEnd=630;

%  Date - date that the measurement was taken  %d
%  Sample - name of the sample %s
%  Titrant - additional chemical added to systme  %s
%  Conc - concentration of titrant %s

%  DonExWav - Donor Excitation Wavelength in nm %d
%  DonExSig - Text File where the donor excitation data is stored %s
%  DonExBnk - Text File where the Blank excited at DonExWav is stored %s

%  AccExWav - Accptor Excitation Wavelength in nm %d
%  AccExSig - Text File where the Acceptor excitation data is stored %s
%  AccExBnk - Text File where the Blank excited at AccExWav is stored %s

%  DonCorSig - Text File where the donor only correction data is stored %s 
%  DonCorBnk - Text File where the donor only blank excited at DonExWav is stored %s
%  DonCorR1 - beginning of wavelength range in nm over whilch DonCorSig
%             will be fit to correct the Donor Excitiation data. 
%  DonCorR2 - end of wavelength range in nm over whilch DonCorSig
%             will be fit to correct the Donor Excitiation data. 

%  DonAbsCo - Text file where the Donor molar extiction coefficients are stored %s 
%  AccAbsCo - Text file where the Accoptor molar extinction coefficients are stored %s

%  RaIntR1 - beginning of integration range in nm for Ratio A method %d
%  RaIntR2 - end of integration rang ein nm for Ratio A method %d

%Example:
% A100c5d1.dat
%   sampleLetter = A
%   sampleNumber = 100
%   sampleID = A100
%   sampleIndex is the position of the sample in sampleIDs and the index of
%   all the AccExSig, DonCorBnk cell arrays.  This would be the row in the
%   previously used 
%go through all the *1.dat files in the directory 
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
       %get the letter and number before the 'c'. This is the sampleID
       sampleID=name(1:strfind(name,'c')-1);
       %if we haven't seen this ID before addd it to sampleIDs
       if ~ismember(sampleID,sampleIDs)
            sampleIDs{size(sampleIDs,2)+1}=sampleID;
       end
       %now we have an integer index for this sample
       sampleIndex=find(strcmp(sampleID,sampleIDs));
       
       %typically the sample number is the concentration
       Conc(sampleIndex)=str2double(name(2:strfind(name,'c')-1));
       %I have a convention of putting a leading zero before the number
       %when I want to have a decimal point 03 = 0.3
       if Conc(sampleIndex)>0 && strcmp(name(2),'0')
           Conc(sampleIndex)=Conc(sampleIndex)/10;
           if strcmp(name(3),'0')
                Conc(sampleIndex)=Conc(sampleIndex)/10;
           end
       end
       
       
       %add in the date
       Date{sampleIndex}=fileList(i).date;
       %donOrAcc is '3' for the donor '5' for acceptor
       donOrAcc=name(strfind(name,'c')+1);
       if donOrAcc=='3'
             DonExSig{sampleIndex}=name;  %add this filename to the DonExSig list at the sample index
       else if donOrAcc=='5'
             AccExSig{sampleIndex}=name;
           else
              display('error: file found not matching format') 
           end
       end
       %put in the blank data
       %do we have a blank specific to this letter?
       thisBlankLetter=blankLetters{find(strcmp(signalLetters,sampleID(1)))};
       %if we do have a specific blank
       blankFileName=[thisBlankLetter,sampleID(2:end),'c',donOrAcc,'1.dat'];
       if ismember( blankFileName,fileNameList)
            if donOrAcc=='3'
                    DonExBnk{sampleIndex}=blankFileName;
              else if donOrAcc=='5'
                    AccExBnk{sampleIndex}=blankFileName;
                  else
                     display('error file found not matching format') 
                  end
            end
       %if we don't have a specific blank 
       else
           blankFileName=['K',sampleID(2:end),'c',donOrAcc,'1.dat'];
           if ismember( blankFileName,fileNameList)
                if donOrAcc=='3'
                    DonExBnk{sampleIndex}=blankFileName;
              else if donOrAcc=='5'
                    AccExBnk{sampleIndex}=blankFileName;
                  else
                     display('error file found not matching format') 
                  end
                end
           else
               display('Cant find blank file for ');
               display(blankFileName);
           end
       end
       
   end
end
numSamples=size(Date,2);


for i = 1:numSamples
try
%----------------------DONOR Excitation Data------------------------------
    
    % Open DonExSig File
    fid = fopen(DonExSig{i});
    if fid==-1;
        disp(strcat('file not found: ',DonExSig{i}))
    end;
    fgetl(fid);
    fgetl(fid);
    DS = fscanf(fid, '%f %f %f %f %f %f %f %f', [8 inf])';
    fclose(fid);
    
    
    % Open DonExBnk File
    fid = fopen(DonExBnk{i});
    if fid ~= -1;
        fgetl(fid);
        fgetl(fid);
        DB = fscanf(fid, '%f %f %f %f %f %f %f %f', [8 inf])';
        fclose(fid);
    else
        DB = [DS(:,1),ones(length(DS),1),zeros(length(DS),1)];
        'No DonExBnk file'
    end
    

%--------------------Acceptor Excitation Data-----------------------------    
    
    % Open AccExSig File
    fid = fopen(AccExSig{i});
    fgetl(fid);
    fgetl(fid);
    AS = fscanf(fid, '%f %f %f %f %f %f %f %f', [8 inf])';
    fclose(fid);
    
    
    % Open AccExBnk File
    fid = fopen(AccExBnk{i});
    if fid ~= -1;
        fgetl(fid);
        fgetl(fid);
        AB = fscanf(fid, '%f %f %f %f %f %f %f %f', [8 inf])';
        fclose(fid);
    else
        AB = [AS(:,1),ones(length(AS),1),zeros(length(AS),1)];
        'No AccExBnk file'
    end


%-----------------Donor Correction Signal Data----------------------------


    % Open DonCorSig File
    fid = fopen(donCorSig);
     if fid == -1
        fid=fopen(['../',donCorSig]);
    end
    if fid ~= -1;
        fgetl(fid);
        DC = fscanf(fid, '%f %f %f %f %f %f %f %f', [5 inf])';
        fclose(fid);
    else
        DC = [DS(:,1),ones(length(DS),1),zeros(length(DS),1),zeros(length(DS),1),zeros(length(DS),1)];
    end
    
    
    % Open DonCorBnk File
    fid = fopen(donCorBnk);
    if fid == -1
        fid=fopen(['../',donCorBnk]);
    end
    if fid ~= -1;
        fgetl(fid);
        DD = fscanf(fid, '%f %f %f %f %f %f %f %f', [5 inf])';
        fclose(fid);  
    else
        DD = [DC(:,1),ones(length(DC),1),zeros(length(DC),1),zeros(length(DS),1),zeros(length(DS),1)];
        'No DonCorBnk file'
    end
    
    
     
    % Open Donor Molar Extenction Coefficient File
    fid = fopen(donAbsCo);
    if fid == -1
        fid=fopen(['../',donAbsCo]);
    end
    DE = fscanf(fid, '%f %f', [2 inf])';
    fclose(fid);

    
    % Open Donor Molar Extenction Coefficient File
    fid = fopen(accAbsCo);
     if fid == -1
        fid=fopen(['../',accAbsCo]);
    end
    AE = fscanf(fid, '%f %f', [2 inf])';
    fclose(fid);
    
%--------------Signal Correction Calculations-----------------------------    
    
    % step size between wavelengths
    ST=DS(2,1)-DS(1,1);   
    
    % Corrected Donor Signal - Corrected Blank (Sc/Rc)
    P1=DS(:,4)-DB(:,4);
    D1 = horzcat(DS(:,1),P1);
    
    if i==1;
        DonNorm = max(D1(:,2));
    end

    
    % Donor Correction Signal - Blank  (with Ref Signal Correction)
    P2=DC(:,4)-DD(:,4);    
    D2 = horzcat(DC(:,1),P2);
    
    
    % Acceptor Direct Excite Signal - Blank  (with Ref Signal Correction)
    P3=AS(:,4)-AB(:,4);
    D3 = horzcat(AS(:,1),P3);
    
    if i==1;
        AccNorm = max(D3(:,2));
    end
    
    % Scaled Donor Only Signal
    if max(D2(:,2))==0;
        'No Donor Only Signal'
        S1 = [DS(:,1),zeros(length(D2),1)];
    else
        S1=horzcat(D1(:,1),sum(D1([find(D1(:,1)==donCorR1):find(D1(:,1)==donCorR2)],2))/sum(D2([find(D2(:,1)==donCorR1):find(D2(:,1)==donCorR2)],2))*D2(:,2));
    end
    
    %Saving the 'goodness of blank' metric
    %I want to get a sense of how good or bad a particular blank is, so I
    %integrate the donor correlationsignal and the donor signal over these wavelengths (DC
    %and DS)and take the difference.  If the blank is good,these regions shoul
    %line up pretty well.  They should be outside of the ratioA integration
    %region and outside the donor correlaiton scaling region
    %(donCorR1,donCorR2)
    startInd=find(D1(:,1)==blankDiscRangeStart);
    endInd=find(D1(:,1)==blankDiscRangeEnd);
    donorSignalIntegrated=sum(D1(startInd:endInd,2));
    
    startInd=find(S1(:,1)==blankDiscRangeStart);
    endInd=find(S1(:,1)==blankDiscRangeEnd);
    donorCorrIntegrated=sum(S1(startInd:endInd,2));
    
    goodnessOfBlank(i)=donorSignalIntegrated-donorCorrIntegrated;
    
    
    % Correced Acceptor FRET Signal
    PI = max([D1(1,1),S1(1,1)]);
    PE = min([D1(end,1),S1(end,1)]);
    
    S2 = horzcat(D1(find(D1(:,1)==PI):find(D1(:,1)==PE),1),D1(find(D1(:,1)==PI):find(D1(:,1)==PE),2)-S1(find(S1(:,1)==PI):find(S1(:,1)==PE),2));
    
    
    % Integrate over Acceptor due to direct excitation(AccInt) and
    % Integrate over Acceptor due to FRET from donor (DonInt)
    if i==1;
        AccIntI = sum((D3([find(D3(:,1)==raIntR1):ST:find(D3(:,1)==raIntR2)],2)));
    
    end

    AccInt = sum((D3([find(D3(:,1)==raIntR1):find(D3(:,1)==raIntR2)],2)));
    
    DonInt = sum((S2([find(S2(:,1)==raIntR1):find(S2(:,1)==raIntR2)],2)));     
    
    
    % Ratio A
    RA = DonInt/AccInt;  
 
  
 
    % Fret Efficiency

    E(i) = (RA*AE(find(AE(:,1)==accExWav),2)-AE(find(AE(:,1)==donExWav),2))/DE(find(DE(:,1)==donExWav),2);
    
   
    
    
    h=figure('name',[Date{i},'  ',sampleName,'  ',titrantName,'  ',sampleIDs{i}]);
    %Donor Excite plot
    subplot(3,1,1), plot(D1(:,1),D1(:,2),'k-'), title(['Direct Donor Excitation (',num2str(donExWav),' nm)']),...
       xlabel('wavelength (nm)'), ylabel('cps'),...
       text(0,1.4,[Date{i},'  ',sampleName,'  ',titrantName,'  ',sampleIDs{i},'  E=',num2str(E(i))],'units','normalized');
   
    % Donor only fit to Donor Excitation plot
    subplot(3,1,2), plot(D1(:,1),D1(:,2),'k-'), hold on, plot(S1(:,1),S1(:,2),'r-'),... 
        title(['Donor only fit to Direct Donor Excitation (',num2str(donExWav),' nm)']), xlabel('wavelength (nm)'),...
        ylabel('cps'), legend('D+A','D') 
        
    % Extracted acceptor via fret and acceptor direct excite

    subplot(3,1,3), plot(D3(:,1),D3(:,2),'k-'), hold on, plot(S2(:,1),S2(:,2),'b-'),...
        title(['Acceptor Excitation via FRET and Direct Excitation  (',num2str(accExWav),' nm)']), xlabel('wavelength (nm)'),...
        ylabel('cps'), legend('Dir Ex','FRET') 
    
    if PrintCue==1
        print(h);
    end
    hgsave(h,sampleIDs{i});
    pause(1);
    close(h);

    outfile = [sampleIDs{i},num2str(i),'_out.txt'];
    fid = fopen(outfile,'w');
    fprintf(fid,'%-15s %-60s %-15s %-15s %-15s \n','date','sample','titrant','conc','E');
    fprintf(fid,'%-15s %-60s %-15s %-15d %-15.3d \n',Date{i},sampleName,titrantName,Conc(i),E(i));
    fprintf(fid,'\n');
    fprintf(fid,'Acceptor Excite Norm Factor from 1st sample = %-10d\n\n',AccIntI);
    fprintf(fid,'Acceptor Excite Norm Factor from this sample = %-10d\n\n',AccInt);
    fprintf(fid,'All traces are normalized by Raw_Data*AccIntI/AccInt\n');
    fprintf(fid,'1st set = Norm D+A Donor Excite, \n2nd set = Norm D+A Acceptor Excite, \n3rd set = Norm D-only subtracted D+A Dornor Excite, \n4th set = Norm Scaled D-only Donor Excite\n\n');
  
    FO = zeros(max([size(D1,1),size(D3,1),size(S2,1),size(S1,1)]),8);
    FO(1:size(D1,1),1:2)=[D1(:,1),D1(:,2)];
    FO(1:size(D3,1),3:4)=[D3(:,1),D3(:,2)];
    FO(1:size(S2,1),5:6)=[S2(:,1),S2(:,2)];
    FO(1:size(S1,1),7:8)=[S1(:,1),S1(:,2)];
    fprintf(fid,'%-5d %-10.9f %-5d %-10.9f %-5d %-10.9f %-5d %-10.9f\n',FO');
    fclose(fid);
    
catch err
    display(['error on ',sampleIDs{i}]);
    display(err);
end
end
E=E';

fid = fopen('output.txt','w');
fprintf(fid,'%-15s %-30s %-15s %-15s %-15s %-15s \n','date','sample','sampleID','conc','E','goodnessOfBlank (lower is better)');
for i = 1:size(Date,2) 
    fprintf(fid,'%-15s %-30s %-15s %-15d %-15.3d %-15d \n',Date{i},sampleName,sampleIDs{i},Conc(i),E(i),goodnessOfBlank(i));
end



%----------------------
%grouping concentrations to get fret efficiency means and errors for
%each concentration.  concOut, meanFretOut, errorFretOut are output data
%arrays that can be used to create a fret vs concentration graph with error
%bars.  fretLists is a cell array of arrays with each cell associated with
%one concentration and the array in that cell containg the fret efficencies
%of each data point take.  
concOut=[];
meanFretOut=[];
errorFretOut=[];
weightsOut=[];
fretLists={};
for i=1:size(Date,2)
    if ~ismember(Conc(i),concOut)
        concOut=cat(1,concOut,Conc(i));
        fretLists=cat(1,fretLists,{[]});
    end
    concOutInd=find(concOut==Conc(i));
    fretLists{concOutInd}=cat(2,fretLists{concOutInd},E(i));
end
for i=1:size(concOut,1)
    meanFretOut(i)=mean(fretLists{i});
    errorFretOut(i)=sqrt(var(fretLists{i})) / sqrt(size(fretLists{i},2));
    weightsOut(i)=1 /( errorFretOut(i) )^2;
    if( errorFretOut(i)==0 )
        weightsOut(i)=1;
    end
    
end
fprintf(fid,'%-15s %-15s %-15s \n','Concentration','mean','error in mean');
for i = 1:size(concOut,1) 
    fprintf(fid,'%-15d %-15.3d %-15.3d \n',concOut(i), meanFretOut(i), errorFretOut(i) );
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
    outputList{titrationIndex,2}=[outputList{titrationIndex,2},E(i)];
end


%----Fitting------------------------------------
% for fit plots 
[path, dirname]=fileparts(pwd);
figure( 'Name', dirname );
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
    [xData, yData] = prepareCurveData( outputList{i,1}, outputList{i,2} );

    % Set up fittype and options.
    ft = fittype( '1 - a./((kd./x) + 1)  + b;', 'independent', 'x', 'dependent', 'y' );
    opts = fitoptions( 'Method', 'NonlinearLeastSquares' );
    opts.Display = 'Off';
    opts.StartPoint = [0.812949396081727 0.815035606300394 0.913375856139019];

    % Fit model to data.
    [fitresult, gof] = fit( xData, yData, ft, opts);
    %get 1 sigma confidence bounds
    ci=confint(fitresult,.68);
    %append results to appropriate result arrays
    errorKd=[errorKd,ci(2,3)-fitresult.kd]; 
    Kd=[Kd,fitresult.kd];
    a=[a,fitresult.a];
    b=[b,fitresult.b];
    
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
maxFRET=1+meanB;
minFRET=1-meanA+meanB;
fprintf(fid,'%-15s, %-15s, %-15s \n','Concentration','NormFret','NormError');
for i = 1:size(concOut,1) 
    fprintf(fid,'%-15d, %-15.3d, %-15.3d \n',concOut(i), ...
        (meanFretOut(i)-minFRET)/(maxFRET-minFRET), ...
        errorFretOut(i)/(maxFRET-minFRET) );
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
    normFit=1-1/((meanKd/conc) + 1);
    line=sprintf('%d,%d,%d',conc,fitPoint,normFit);
    fprintf(fid,[line,'\n']);
end
fclose(fid);
end