 clear all
import ebfret.analysis.*

cd 'Y:\Darcy\DNA Origami\2019 smHinge\3.3.0 6bp\'

 files = dir('*catcut.mat')
filecounter = 1;
pan = panel();
Ahigh = [];
Alow = [];
k1high = [];
k1low = [];
k2high = [];
k2low = [];
pan.pack(3, 5);

for file = files'
    
    %file.namedat = strcat(char(file.name),'.dat')
    %formatEB(char(file.name) ,file.namedat);%% ebFRET part
    
    
    
    save_name = strcat(file.name, 'save.dat')
    
    K_values = [2];
    
    restarts = 3;
    
    num_cpu = 4;
    
    
    
    % options for loading and stripping traces
    
    opts.load_fret = load_fret_defaults();
    
    opts.load_fret.min_length = 50;
    
    opts.load_fret.max_outliers = 1;
    
    opts.load_fret.strip_first = true;
    
    opts.load_fret.remove_bleaching = true;
    
    
    
    % options for vbem algorithm
    
    opts.eb = eb_defaults();
    [data, raw] = load_fret(file.name, 'variable', 'data');
    
    
    
    runs = eb_fret(data.fret, K_values, restarts...
        , 'eb', opts.eb, 'num_cpu', num_cpu);
    delete(gcp('nocreate'))
    dummy = struct2table(runs.vit);
    
    for i = 1:length(dummy.z)
        cellpaths{i,1} = i*ones(length(cell2mat(dummy.x(i))),1);
        cellpaths{i,2} = cell2mat(dummy.x(i));
    end
    
    paths = cell2mat(cellpaths);
    save(save_name, 'paths', '-ascii')
    
    
    pan(filecounter, 1).select();
    %plot Transition Density Plot from eb_FRET fitted traces
    
    plot_TDP_panel(save_name)
    
    
   %%% [rep, par] = hmm.report ({runs.vit}, runs.u, runs.u0)
    
    %%%print (rep(:).Parameters.Transition_Matrix.Mean)
    %%%print (rep(:).Parameters.Transition_Matrix.std)
   [thigh, tlow, histTlow, histThigh, cumtlow, cumthigh] = eb_dwelltimes(cellpaths(:,2));
    
    
    pan(filecounter, 2).select();
    %%% PLOT CUMULATIVE DISTRIBUTION
    
    [F, X] = ecdf(thigh);
    plot (X, F, 'ko')
    hold on
    
    %%% PLOT DOUBLE EXPONENTIAL FIT
    [userPDF, dataVar, fitVar, lb,ub, guess]=PDFList('Double Exp (Independent)', 'all', 0);
    ub = '1,100,100';
    guess = '0.5,1,0.1';
    annealTemp=5;  
    
    
    [stathighd, oriLLH]= MEMLETCL(thigh', userPDF, dataVar, fitVar, lb,ub, guess,annealTemp)
    if (stathighd(2) < stathighd(3))
        stathighd(1) = 1- stathighd(1)
        stathighd([2 3]) = stathighd([3 2])
    end
    plotVarx=linspace(0,max(thigh),10000)'; %create variables for plotting along x
   
    fitteddh=dbexppdfnotmin(plotVarx,stathighd);  
    fittedCDF=cumtrapz(fitteddh(~isnan(fitteddh))); %take out any NaNs when doing cumulative (maybe at x=0?) 
    fittedCDF=fittedCDF/max(fittedCDF); %normalize CDF
     
    plot(plotVarx(~isnan(fitteddh)),fittedCDF,'r', 'LineWidth', 2)
    
    hold on
    %%% PLOT SINGLE EXPONENTIAL FIT 
    [userPDF, dataVar, fitVar, lb,ub, guess]=PDFList('Single Exp', 'all', 0);
    annealTemp=5;
    guess = '1';
    
    [stathigh, logLikli]= MEMLETCL(thigh', userPDF, dataVar, fitVar, lb,ub, guess,annealTemp)
    
    
    plotVarx=linspace(0,max(thigh),10000)'; %create variables for plotting along x
    
    fittedsh= exppdfcalcnotmin(plotVarx, stathigh) ;
    fittedCDF1=cumtrapz(fittedsh(~isnan(fittedsh))); %take out any NaNs when doing cumulative (maybe at x=0?) 
    fittedCDF2=fittedCDF1/max(fittedCDF1); %normalize CDF
    
    %plot(plotVarx(~isnan(fittedsh)),fittedCDF2)
    
    title('High Dwell Times  ')
    delDF = 2; %% two constraints on double exp yields single exp, hence 2
    RLL=2*(oriLLH-logLikli); % the log of the ratio of  the likelihoods 

    p=1-chi2cdf(RLL,delDF) %calculate a p-value from the chi2cdf
    if p == 1
        p = '> 1 - 1e-16';
    elseif p == 0
        p = '< 1e-16';
    else
        p = num2str(p);
    end
    txt = {strcat('A: ' , num2str(round(stathighd(1),3))) ...
        strcat('k1: ' , num2str(round(stathighd(2),3))) strcat('k2: ' , num2str(round(stathighd(3),3)))...
        ' ' strcat('k: ', num2str(round(stathigh,3))) strcat('P-value: ', p)};
    axis([-1 5 0 1])    
    %text('string', txt , 'units', 'normalized', 'position', [0.5 0.5])
    xlabel('Time (s) for 5Hz')
    %max(thigh),0.5
    
    set(gca, 'YScale', 'log')
    
    
    hold off
    
    
    %%%%%%% LOW DWELL TIMES %%%%%%
    
    pan(filecounter, 3).select();
    %%PLOT CUMULATIVE DISTRIBUTION

    [F, X] = ecdf(tlow)
    plot (X,F, 'ko')
    hold on
    %%% PLOT DOUBLE EXPONENTIAL FIT
    [userPDF, dataVar, fitVar, lb,ub, guess]=PDFList('Double Exp (Independent)', 'all', 0);
    ub = '1,100,100';
    guess = '0.5,1,0.1';
    annealTemp=5;  
    
    
    [statlowd, oriLLH]= MEMLETCL(tlow', userPDF, dataVar, fitVar, lb,ub, guess,annealTemp)
    plotVarx=linspace(0,max(tlow),10000)'; %create variables for plotting along x
    if (statlowd(2) < statlowd(3))
        statlowd(1) = 1- statlowd(1)
        statlowd([2 3]) = statlowd([3 2])
    end
    
    fitteddl=dbexppdfnotmin(plotVarx,statlowd);  
    fittedCDF=cumtrapz(fitteddl(~isnan(fitteddl))); %take out any NaNs when doing cumulative (maybe at x=0?) 
    fittedCDF=fittedCDF/max(fittedCDF); %normalize CDF
   
    plot(plotVarx(~isnan(fitteddl)),fittedCDF,'r', 'LineWidth', 2)
    hold on
    
    %%%PLOT SINGLE EXPONENTIAL FIT
    [userPDF, dataVar, fitVar, lb,ub, guess]=PDFList('Single Exp', 'all', 0);
    guess = '1';
    annealTemp=5; 
    [statlow, logLikli]= MEMLETCL(tlow', userPDF, dataVar, fitVar, lb,ub, guess,annealTemp)
    
    plotVarx=linspace(0,max(tlow),10000)'; %create variables for plotting along x
    
    fittedsl= exppdfcalcnotmin(plotVarx, statlow) ;
    fittedCDF1=cumtrapz(fittedsl(~isnan(fittedsl))); %take out any NaNs when doing cumulative (maybe at x=0?) 
    fittedCDF2=fittedCDF1/max(fittedCDF1); %normalize CDF
    
    %plot(plotVarx(~isnan(fittedsl)),fittedCDF2)
    title('Low Dwell Times')
    
    delDF = 2; %% two constraints on double exp yields single exp, hence 2
    RLL=2*(oriLLH-logLikli); % the log of the ratio of  the likelihoods 

    p=1-chi2cdf(RLL,delDF) %calculate a p-value from the chi2cdf
    if p == 1
        p = '> 1 - 1e-16';
    elseif p == 0
        p = '< 1e-16';
    else
        p = num2str(p);
    end
    
    txt = {strcat('A: ' , num2str(round(statlowd(1),3))) ...
        strcat('k1: ' , num2str(round(statlowd(2),3))) strcat('k2: ' , num2str(round(statlowd(3),3)))...
        ' ' strcat('k: ', num2str(round(statlow,3))) strcat('P-value: ', p)};
    axis([-1 5 0 1])
    ax = gca;
    
    %text('string', txt , 'units', 'normalized', 'position', [0.5 0.5])
    xlabel('Time (s) for 5Hz')
    %max(thigh),0.5
    
    set(gca, 'YScale', 'log')
    hold off
    pan(filecounter, 4).select();
    bar(find(histThigh)/5, histThigh(find(histThigh))/max(cumthigh)*5, 1)
    hold on
    semilogy(plotVarx(~isnan(fitteddh)), fitteddh,'color', [0.8500 0.3250 0.0980], 'LineWidth', 2)
    set(gca, 'YScale', 'log')
    %semilogy(plotVarx(~isnan(fittedsh)), fittedsh, 'color', [0.9290 0.6940 0.1250])
    
    
    axis([-1  5 .01 1])
    title(strcat('High Dwell Times Semilog Histogram'))
    xlabel('Time (s) for 5Hz')
    ylabel('Normalized Counts')
    hold off
    
    pan(filecounter, 5).select();
    bar(find(histTlow)/5, histTlow(find(histTlow))/max(cumtlow)*5, 1 )
    hold on
    semilogy(plotVarx(~isnan(fitteddl)), fitteddl, 'color', [0.8500 0.3250 0.0980], 'LineWidth', 2)
    set(gca, 'YScale', 'log')
    %semilogy(plotVarx(~isnan(fittedsl)), fittedsl, 'color', [0.9290 0.6940 0.1250])
    
   
    axis([-1 5 .01 1])
    title(strcat('Low Dwell Times Semilog Histogram'))
    xlabel('Time (s) for 5Hz')
    ylabel('Normalized Counts')
    
    
    hold off
    
    if mod(filecounter,3) == 0
        pan = panel();
        pan.pack(3, 5);
        filecounter = 1
    else
        filecounter = filecounter + 1
    end
    if strcmp(p,'< 1e-16')
        Ahigh(end + 1) = stathighd(1)
        Alow(end + 1) = statlowd(1)
        k1high(end + 1) = max([stathighd(2), stathighd(3)])
        k2high(end + 1) = min([stathighd(2), stathighd(3)])
        k1low(end + 1) = max([statlowd(2), statlowd(3)])
        k2low(end + 1) = min([statlowd(2), statlowd(3)])
    else
        display('p-value to reject null hypothesis >1E-16')
    end
    set(gcf, 'Color', [1,1,1]);
    clear data paths cellpaths dummy runs
end
disp( strcat('High dwell amplitude mean:', num2str(mean(Ahigh(1:(end-1)))) ,' std: ' ,num2str(std(Ahigh(1:(end-1))))))
disp( strcat('High dwell k1 mean:', num2str(mean(k1high(1:(end-1)))) ,' std: ' ,num2str(std(k1high(1:(end-1))) ) ))
disp( strcat('High dwell k2 mean:', num2str(mean(k2high(1:(end-1)))) ,' std: ' ,num2str(std(k2high(1:(end-1))) ) ))
disp( strcat('Low Dwell amplitude mean:',num2str(mean(Alow(1:(end-1)))) ,' std: ', num2str(std(Alow(1:(end-1))) )))
disp( strcat('Low dwell k1 mean:',num2str(mean(k1low(1:(end-1)))) ,' std: ' ,num2str(std(k1low(1:(end-1))))))
disp( strcat('Low dwell k1 mean:',num2str(mean(k2low(1:(end-1)))) ,' std: ' ,num2str(std(k2low(1:(end-1))))))
