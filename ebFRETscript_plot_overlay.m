files = dir('plotsave*.mat')
howmanyeventsgraphed = .95


for file = files'
    load(file.name)
    figure()
    plot (X_low, F_low, 'ks', 'MarkerSize',10, 'LineWidth', 1)
    hold on
    plotVarx=linspace(0,max(X_low),10000)';
    plot(plotVarx(~isnan(fitteddl)),fittedCDFl,'b', 'LineWidth', 4)
    hold on
    txt = {strcat('A: ' , num2str(round(statlowd(1),3))) ...
        strcat('k1: ' , num2str(round(statlowd(2),3))) strcat('k2: ' , num2str(round(statlowd(3),3)))};
    xlabel('Time (s) for 5Hz') 
    ylabel('Cumulative Probability')
    [~, closestIndex] = min(abs(howmanyeventsgraphed - F_low.'));
    set(gca, 'YScale', 'log')
    set(gcf,'color','w');
    title(file.name)
    hold on
    
    plot (X_high, F_high, 'ko', 'MarkerSize',10, 'LineWidth', 1)
    hold on
    plotVarx=linspace(0,max(X_high),10000)';
    plot(plotVarx(~isnan(fitteddh)),fittedCDFh,'r', 'LineWidth', 4)
    hold on
    txt = {strcat('A: ' , num2str(round(stathighd(1),3))) ...
        strcat('k1: ' , num2str(round(stathighd(2),3))) strcat('k2: ' , num2str(round(stathighd(3),3)))};
    xlabel('Time (s) for 5Hz') 
    ylabel('Cumulative Probability')
    [~, closestIndex] = min(abs(howmanyeventsgraphed - F_high.'));
    set(gca, 'YScale', 'log')
    set(gcf,'color','w');
    %axis([-.05*X_high(closestIndex) X_high(closestIndex) F_high(2)/1.3 1.4]) 
    axis([-1 23 .008 1.4])
    %%legend ('Closing data', 'closing fit' , 'opening data', 'opening')
    hold on
   
    
    %axis([-.05*X_low(closestIndex) X_low(closestIndex) F_low(2)/1.3 1]) 
end