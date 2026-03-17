function E=RatioAc2Yi(filename)

[Date,Sample,Titrant,Conc,DonExWav,DonExSig,DonExBnk,AccExWav,AccExSig ...
    ,AccExBnk,DonCorSig,DonCorBnk,DonCorR1,DonCorR2,DonAbsCo,AccAbsCo,RaIntR1,RaIntR2]= ... 
    textread(filename,'%d %s %s %s %d %s %s %d %s %s %s %s %d %d %s %s %d %d','headerlines',2);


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

PIFE=zeros(length(size(Date,1)));

for i = 1:size(Date,1)
    i
%----------------------DONOR Excitation Data------------------------------
    
    % Open DonExSig File
    fid = fopen(DonExSig{i});
    if fid ~= -1;
        fgets(fid);
        fgets(fid);
        fseek(fid, 0,'cof');
        DS = fscanf(fid, '%f %f %f %f %f %f %f %f', [8 inf])';
        fclose(fid);
    else
        'No DonExSig file'
        fseek(fid ,11, 'bof');
    end
    
    
    % Open DonExBnk File
    fid = fopen(DonExBnk{i});
    if fid ~= -1;
        fgets(fid);
        fgets(fid);
        fseek(fid, 0,'cof');
        DB = fscanf(fid, '%f %f %f %f %f %f %f %f', [8 inf])';
        fclose(fid);
    else
        DB = [DS(:,1),ones(length(DS),1),zeros(length(DS),1)];
        'No DonExBnk file'
    end
    

%--------------------Acceptor Excitation Data-----------------------------    
    
    % Open AccExSig File
    fid = fopen(AccExSig{i});
    if fid ~= -1;
        fgets(fid);
        fgets(fid);
        fseek(fid, 0,'cof');
        AS = fscanf(fid, '%f %f %f %f %f %f %f %f', [8 inf])';
        fclose(fid);
    else
        'No AccExSig file'
        fseek(fid, 11, 'bof');
    end
    
    % Open AccExBnk File
    fid = fopen(AccExBnk{i});
    if fid ~= -1;
        fgets(fid);
        fgets(fid);
        fseek(fid,0,'cof');
        AB = fscanf(fid, '%f %f %f %f %f %f %f %f', [8 inf])';
        fclose(fid);
    else
        AB = [AS(:,1),ones(length(AS),1),zeros(length(AS),1)];
        'No AccExBnk file'
    end


%-----------------Donor Correction Signal Data----------------------------


    % Open DonCorSig File
    fid = fopen(DonCorSig{i});
    if fid ~= -1;
        fgets(fid);
        fgets(fid);
        fseek(fid, 0,'cof');
        DC = fscanf(fid, '%f %f %f %f %f %f %f %f', [8 inf])';
        fclose(fid);
    else
        DC = [DS(:,1),ones(length(DS),1),zeros(length(DS),1),zeros(length(DS),1),zeros(length(DS),1)];
        'No DocCorSig file'
    end
    
    
    % Open DonCorBnk File
    fid = fopen(DonCorBnk{i});
    if fid ~= -1;
        fgets(fid);
        fgets(fid);
        fseek(fid, 0,'cof');
        DD = fscanf(fid, '%f %f %f %f %f %f %f %f', [8 inf])';
        fclose(fid); 
    else
        DD = [DC(:,1),ones(length(DC),1),zeros(length(DC),1),zeros(length(DS),1),zeros(length(DS),1)];
        'No DonCorBnk file'
    end
    
    
     
    % Open Donor Molar Extenction Coefficient File
    fid = fopen(DonAbsCo{i});
    DE = fscanf(fid, '%f %f', [2 inf])';
    fclose(fid);

    
    % Open Donor Molar Extenction Coefficient File
    fid = fopen(AccAbsCo{i});
    AE = fscanf(fid, '%f %f', [2 inf])';
    fclose(fid);
    
%--------------Signal Correction Calculations-----------------------------    
    
    % step size between wavelengths
    ST=DS(2,1)-DS(1,1);   
    
    % Corrected Donor Signal - Corrected Blank (Sc/Rc)
    P1=DS(:,4)-DB(:,4);     %1D array of blanked donor sig (BDS) MG
    D1 = horzcat(DS(:,1),P1);  %2D array of wavelengths with BDS in second column MG
    
    if i==1;
        DonNorm = max(D1(:,2)); %normalization factor, does not appear to be used MG
    end

    
    % Donor Correction Signal - Blank  (with Ref Signal Correction)
    P2=DC(:,4)-DD(:,4);    %pure cy3 minus it's background MG
    D2 = horzcat(DC(:,1),P2); %2D array of wavelength and blanked pure cy3 signal MG
    
    
    % Acceptor Direct Excite Signal - Blank  (with Ref Signal Correction)
    P3=AS(:,4)-AB(:,4); 
    D3 = horzcat(AS(:,1),P3);
    
    if i==1;
        AccNorm = max(D3(:,2)); %norm factor, not used MG
    end
    
    % Scaled Donor Only Signal
    if max(D2(:,2))==0;
        'No Donor Only Signal'
        S1 = [DS(:,1),zeros(length(D2),1)];
    else
        PIFE(i)=sum(D1([find(D1(:,1)==DonCorR1(i)):find(D1(:,1)==DonCorR2(i))],2))/sum(D2([find(D2(:,1)==DonCorR1(i)):find(D2(:,1)==DonCorR2(i))],2));
        S1=horzcat(D1(:,1),PIFE(i)*D2(:,2));
    end
    % Correced Acceptor FRET Signal
    PI = max([D1(1,1),S1(1,1)]);
    PE = min([D1(end,1),S1(end,1)]);
    
    S2 = horzcat(D1(find(D1(:,1)==PI):find(D1(:,1)==PE),1),D1(find(D1(:,1)==PI):find(D1(:,1)==PE),2)-S1(find(S1(:,1)==PI):find(S1(:,1)==PE),2));
    
    
    % Integrate over Acceptor due to direct excitation(AccInt) and
    % Integrate over Acceptor due to FRET from donor (DonInt)
    if i==1;
        AccIntI = sum((D3([find(D3(:,1)==RaIntR1(i)):ST:find(D3(:,1)==RaIntR2(i))],2)));
    
    end

    AccInt = sum((D3([find(D3(:,1)==RaIntR1(i)):find(D3(:,1)==RaIntR2(i))],2)));
    
    DonInt = sum((S2([find(S2(:,1)==RaIntR1(i)):find(S2(:,1)==RaIntR2(i))],2)));     
    
    
    % Ratio A
    RA = DonInt/AccInt;  
 
  
 
    % Fret Efficiency

    E(i) = (RA*AE(find(AE(:,1)==AccExWav(i)),2)-AE(find(AE(:,1)==DonExWav(i)),2))/DE(find(DE(:,1)==DonExWav(i)),2);
    
   
    
    
    h=figure('name',[num2str(Date(i)),'  ',Sample{i},'  ',Titrant{i},'  ',Conc{i}]);
    %Donor Excite plot
    subplot(3,1,1), plot(D1(:,1),D1(:,2),'k-'), title(['Direct Donor Excitation (',num2str(DonExWav(i)),' nm)']),...
       xlabel('wavelength (nm)'), ylabel('cps'),...
       text(0,1.4,[num2str(Date(i)),'  ',Sample{i},'  ',Titrant{i},'  ',Conc{i},'  E=',num2str(E(i))],'units','normalized')
   
    % Donor only fit to Donor Excitation plot
    subplot(3,1,2), plot(D1(:,1),D1(:,2),'k-'), hold on, plot(S1(:,1),S1(:,2),'r-'),... 
        title(['Donor only fit to Direct Donor Excitation (',num2str(DonExWav(i)),' nm)']), xlabel('wavelength (nm)'),...
        ylabel('cps'), legend('D+A','D') 
        
    % Extracted acceptor via fret and acceptor direct excite

    subplot(3,1,3), plot(D3(:,1),D3(:,2),'k-'), hold on, plot(S2(:,1),S2(:,2),'b-'),...
        title(['Acceptor Excitation via FRET and Direct Excitation  (',num2str(AccExWav(i)),' nm)']), xlabel('wavelength (nm)'),...
        ylabel('cps'), legend('Dir Ex','FRET') 
    
    hgsave(h,[filename(1:end-4),num2str(i)]);
    pause(1);
    close(h);

    outfile = [filename(1:end-4),'Sample',num2str(i),'_out.txt'];
    fid = fopen(outfile,'w');
    fprintf(fid,'%-15s %-60s %-15s %-15s %-15s \n','date','sample','titrant','conc','E');
    fprintf(fid,'%-15d %-60s %-15s %-15s %-15.3d \n',Date(i),Sample{i},Titrant{i},Conc{i},E(i));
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
    
    
end
E=E'

fid = fopen('output.txt','w');
fprintf(fid,'%-15s %-60s %-15s %-15s %-15s %-15s \n','date','sample','titrant','conc','FRETeff','PIFEmultipl');
for i = 1:size(Date,1) 
    fprintf(fid,'%-15d %-60s %-15s %-15s %-15.3d %-15.3d \n',Date(i),Sample{i},Titrant{i},Conc{i},E(i),PIFE(i));
end
    fclose(fid);
    
    
    
    
    
    
