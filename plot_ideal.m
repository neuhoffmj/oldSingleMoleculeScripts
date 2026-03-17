function [ output_args ] = plot_ideal(fn)
%UNTITLED3 Summary of this function goes here
%   Detailed explanation goes here
%start by going through all the traces. categorize all traces you wanna
%plot with an 'r'

%then load all of these traces and make a nice plot that shows the traces
%and its HMM fit.
best = load(fn);

trace = best.traces;
good_trace = zeros(length(trace),1);
%{

for i = 1:length(trace)
    if trace(i).catagory == 'r'
        disp(i);
        good_trace(i) = i;
        
    end
end
good_trace = good_trace(find(good_trace~=0));
assignin('base','good_trace',good_trace);
%}
%okay now I have a list of the traces I wanna plot. a nice plot of these

%just plot all traces 


for i = 1:length(good_trace);
rawd = trace(i).donr;
ideald = analyzeTrace2(trace(i).donr);

rawa = trace(i).acptr;
ideala = analyzeTrace2(trace(i).acptr);
%disp('max')
%

%figure('rend','painters','pos',[300 300 900 200])
subplot(2,1,2)
plot(ideald,'r','LineWidth',2);
hold on;
plot(rawd,'LineWidth', .15,'color','black');
hold off;
subplot(2,1,1)
plot(ideala,'b','LineWidth',2);
hold on;
plot(rawa,'LineWidth', .15,'color','black');
hold off;
ax(i)=gca;

pause(3);

allplots(i).ideald = ideald;
allplots(i).rawd = rawd;
allplots(i).ideala = ideala;
allplots(i).rawa = rawa;
assignin('base','allplots',allplots);
%set(gca,'xtick',[])
%set(gca,'ytick',[])
%{
if max(ideal)-min(ideal)<30
    disp('fail');
    disp(i);
end
%}
%{
if max(ideal)/min(ideal)<1.3
    disp('fail');
    disp(i);
end
%}
end

%{
%Hold off on this until you get the top working for two color
%now figure out how to save save all subplots to a file .
N = length(good_trace);
K=input('How many figures in a row do you want to have? \n');
if isempty(K)
    K=2;
end
assignin('base','ax',ax)

figure;
for i=1:N
    % create and get handle to the subplot axes
    s(i) = subplot(ceil(N/K),K,i); 
    % get handle to all the children in the figure
    aux=get(ax(i),'children');
    for j=1:size(aux)
        fig(i) = aux(j);
        copyobj(fig(i),s(i)); 
        hold on
    end
    % copy children to new parent axes i.e. the subplot axes
    xlab=get(get(ax(i),'xlabel'),'string');
    ylab=get(get(ax(i),'ylabel'),'string');
    tit=get(get(ax(i),'title'),'string');
    xlabel(xlab);ylabel(ylab);title(tit);
    set(gca,'xtick',[])
    set(gca,'ytick',[])
%}
%}

end



