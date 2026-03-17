function [output_args] = colocalize12(fname,shutteropen, blinkfilter)
%colocalize10: finds time protein spends on and off DNA. Outputs these as
%onlist and offlist, respectively. 
%colocalize12: filters one second low states (events that are blinking)
load(fname);
numfluor = size(traces,2); %how many fluorophores?
signoisedif = zeros(numfluor,1);
trans_time = zeros(numfluor,10);
onmatrix = zeros(numfluor,10); %%%% matrix of time on DNA
offmatrix = zeros(numfluor,10);%%%% matrix of time off DNA
bind = zeros(numfluor,10); %this will be filled with where binding events happen
release = zeros(numfluor,10);%this will be filled with where relase events happen
transition = zeros(numfluor,1);
numbind = zeros(numfluor,1);
numrelease = zeros(numfluor,1); 
onmatrix = zeros(numfluor,10);
offmatrix = zeros(numfluor,10);
blinklist = zeros(numfluor,3);
variancelist = zeros(numfluor,1);
for k = 1:numfluor; 


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%% remove all points before shutter is opened %%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%% user specifies how many frames to cut %%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
for i = 1:shutteropen;
traces(k).donr(i) = 0; %make traces to be cut into 0s.
%assignin('base','traces',traces);
end 
traces(k).donr(traces(k).donr==0)=[]; %cut all 0s. 
frames = size(traces(k).donr,1);%%%establish size of trace after cut


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%% and before making ideal traces, try subtracting bg from each plot %%%%    
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
donrmin = min(traces(k).donr);
for i = 1:frames;
    traces(k).donr(i)=traces(k).donr(i)-donrmin; 
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% plot %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%if you wanna plot each trace



%disp(k)
%}

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%% load idealize Trace for trace K $$$$$$$$$$$$$$$$$$$$$$$$$$$$
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
disp(k); 
idealdonr = analyzeTrace2(traces(k).donr); %this is definitely inefficient
idlmax = max(idealdonr);
idlmin= min(idealdonr);
signoisedif(k) = idlmax-idlmin;

%assignin('base','idlmax',idlmax);
%assignin('base','idlmin',idlmin);
%assignin('base','signoisedif',signoisedif);



%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%% how many states did analyzeTraces2 use? %%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%{
vals = unique(idealdonr);
    %disp(length(vals));
if length(vals) == 3;
        disp('fitting to three states');
        if vals(3)-vals(2)>(.5*vals(3))%% if second state is larger than biggest state, it is high state
        high = [vals(3)];
        low= [vals(2),vals(1)];
        else
            high = [vals(3),vals(2)];
            low = [vals(1)];
        end
else
    disp('fitting to two states');
    high=max(idealdonr);
    low=min(idealdonr);
end %end if statement
%}
idealdonr = analyzeTrace2(traces(k).donr);
vals = unique(idealdonr);
    %disp(length(vals));
    if length(vals) == 3;
        valadj3 = vals(3)-vals(1);
        valadj2 = vals(2)-vals(1);
        valadj1 = 0;
        disp(vals(3));
        disp(vals(2));
        disp(vals(1));
        disp('fitting to three states');
        if valadj3-valadj2>(.5*valadj3)
        high = [vals(3)];
        low= [vals(2),vals(1)];
        disp('3 high, 1 and 2 low');
        else
            high = [vals(3),vals(2)];
            low = [vals(1)];
            disp('2,3 high; 1 low');
        end
else
    disp('fitting to two states');
    high=max(idealdonr);
    low=min(idealdonr);
end %end if statement

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%% find all transition events %%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
m=1;
n=1;
for i=1:(frames-1);%find binding events
    if ismember(idealdonr(i),low) && ismember(idealdonr(i+1),high);
       if i == 1 || (ismember(idealdonr(i-1), high) && blinkfilter);
            idealdonr(i) = high;
            continue
       end
       bind(k,m) = i;
       m = m+1;
       %disp('bind!!!!')
       %save(filename, 'bind', '-ascii', '-double', '-append')
       %assignin('base','bind', bind);
    end
    
end
%assignin('base','bind',bind);
for ii = 1:(frames-1)
    if ismember(idealdonr(ii),high)&&ismember(idealdonr(ii+1),low);
        if ii == (frames-1) || (ismember(idealdonr(ii+2), high) && blinkfilter);
            continue
        end
        release(k,n) = ii;
        n=n+1;
       % disp('release!!!!')
    %save(filename, 'bind', '-ascii', '-double', '-append')
    %assignin('base','bind',bind);
    %assignin('base','release', release);
    end  
end
%assignin('base','bind',bind)
%save('bind_values.mat','bind','-append')
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%% find number of bind/release events for each trace %%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
bindrow1 = bind(k,:);
release1 = release(k,:);
bind_row = bindrow1(find(bindrow1~=0));
bind_release = release1(find(release1~=0));
numbind(k) = length(bind_row);
numrelease(k) = length(bind_release);
%assignin('base','numbind',numbind);
%assignin('base', 'lenrelease', lenrelease); 

lenbind = length(bind_row);
lenrelease = length(bind_release);

if lenbind == 0 || lenrelease == 0
    continue
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%find dwell times%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%bind>release-->start low, bind(max)>release --> end high%%%%%%%%%%%%%%%%
%%%checked 10/24/16 I think this is correct%%%%
t=1;
r=1;
trace = traces(k).donr;

plot(trace); hold on;
plot(idealdonr, 'g');
hold off;
pause(1);

if bind(k,1)<release(k,1)&&max(bind(k,:))>max(release(k,:));
    disp('starts unbound, ends bound');
    x=['num of binding events = ', num2str(length(bind_row))];
    y=['num of release events = ',num2str(length(bind_release))];
    disp(x);
    disp(y);
    variancelist(k) = std(trace(1:bind(k,1)));
    z = ['(lenbind,lenrelease)', num2str(lenbind),num2str(lenrelease)];
    disp(z);
    for i = 1:(lenrelease);
        onmatrix(k,t) = release(k,i)-bind(k,i);
        t=t+1;
        %assignin('base','onmatrix',onmatrix);
    end
    for i = 2:(lenbind);
        offmatrix(k,t) = bind(k,i) - release(k,i-1);
        r=r+1;
        %assignin('base','offmatrix',offmatrix);
    end
end
%bindvalues = bind(k,:);
%releasevalues = release(k,:);

%%% starts high (first transition is down), Ends high b/c last transition is
%%% high checked 10/24 think this is also correct
r=1;
t=1;
if bind(k,1)>release(k,1)&&max(bind(k,:))>max(release(k,:));
    disp('starts hi, ends hi');
    x=['num of binding events = ', num2str(length(bind_row))];
    y=['num of release events = ',num2str(length(bind_release))];
    disp(x);
    disp(y);
    disp( bind(k,1));
    disp(release(k,1));
    variancelist(k) = std(trace(release(k,1):bind(k,1)));
    for i = 1:(lenbind-1);
        onmatrix(k,t) = release(k,(i+1))-bind(k,i);
        t=t+1;
        %assignin('base','onmatrix',onmatrix);
    end
    for i = 1:(lenbind);
        offmatrix(k,r) = bind(k,i)-release(k,i);
        r=r+1;
        %assignin('base','offmatrix',offmatrix);
    end
end
%%%%start low (first event is binding event), end low (last event is a
%%%%release)  %%10/24 good
t=1;
r=1;
if bind(k,1)<release(k,1)&&max(bind(k,:))<max(release(k,:));
    disp('starts unbound, end unbound');
    x=['num of binding events = ', num2str(length(bind_row))];
    y=['num of release events = ',num2str(length(bind_release))];
    disp(x);
    disp(y);
    variancelist(k) = std(trace(1:bind(k,1)));
    for i = 1:(lenbind);
        onmatrix(k,t) = release(k,i)-bind(k,i);
        t=t+1;
        %assignin('base','onmatrix',onmatrix);
    end
    
    for i = 2:(lenbind)
        %disp(j); disp(i);
        offmatrix(k,r) = bind(k,i)-release(k,i-1);
        r=r+1;
        %assignin('base','offmatrix',offmatrix);
    end
    

end
%start high (release before bind), ends low (last release is after last bind)%% 
t=1;
r=1;
if bind(k,1)>release(k,1)&&max(bind(k,:))<max(release(k,:));
    disp('starts bound, ends unbound');
    x=['num of binding events = ', num2str(length(bind_row))];
    y=['num of release events = ',num2str(length(bind_release))];
    disp(x);
    disp(y);
    variancelist(k) = std(trace(release(k,1):bind(k,1)));
    for i = 1:(lenbind);
        onmatrix(k,t) = release(k,(i+1))-bind(k,i);
        t=t+1;
       %assignin('base','onmatrix',onmatrix);
    end
    for i = 1:(lenbind);
        offmatrix(k,r) = bind(k,i)-release(k,i);
        r=r+1;
       % assignin('base','offmatrix',offmatrix);
    end

    end 
%assignin('base','bind',bind)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%an attempt to sort out bad traces: if difference between states is < 2 
%%%%%standard deviations in unbound fluorescence, get rid of it%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if signoisedif(k) < variancelist(k) * 2 ;
    x =['throw out trace', num2str(k), 'sig2noise=', num2str(signoisedif(k)), 'stddev=', num2str(variancelist(k))]
    signoisedif(k) = 0; 
    disp(x);
end%%% will use this list to delete traces after this kloop is over
%%What about if sig2noise is 0, try refitting with more states??

end%end k for loop

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%% Look at spots without DNA, do I see fluctuations? %%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%the hard thing about this is that I only have intensities from 
%maketracesdual2 which uses a textfile of points generated from imageJ. 
%%all other points are ignored, unfortunately. I would need to run a bunch
%%of random points through MakeTracesDual2 first. I guess try this?
%%% with this method, need to make a text file of points 'fnamerandom.txt'
%{
fname2 = strrep(fname, '(sel).mat', 'random.tif'); 
MakeTracesDual2(fname2);
%}




%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%



%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%% Get rid of low signal - noise dif %%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%{
bindingevents = signoisedif(find(signoisedif~=0));
alltraces = length(signoisedif);
ratio = bindingevents/alltraces;

x = [num2str(ratio), ' of DNA bind protein (with current threshold)']
%}


for i=1:numfluor;
    if signoisedif(i) == 0;
        onmatrix(i,:) = 0;
        offmatrix(i,:) = 0;
        %x = ['Deleted Trace ', num2str(i)]
    end
   % assignin('base','onmatrix',onmatrix);
    %assignin('base','offmatrix',offmatrix);
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%*******NOTE: this only turns all rows of onmatrix and offmatrix to 0.%%%%%
%%%%%%%% Below, all 0s are deleted from when the matricies are turned %%%%%
%%%%%%%% into a vector %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%% find size of matricies %%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

[lOfM,wOfM] =size(offmatrix);
[lOnM,wOnM] =size(onmatrix);

totOnM = lOnM*wOnM;
totOfM = lOfM*wOfM;

onlist = reshape(onmatrix,totOnM,1);
offlist = reshape(offmatrix,totOfM,1);

onlist = onlist(find(onlist~=0)); 
offlist = offlist(find(offlist~=0));
disp(onlist)
%assignin('base','onlist',onlist);
%assignin('base','offlist',offlist);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%% count number of blinks ('fluctuations') %%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
for i = 1:numfluor
blinklist(i,1) = sum(offmatrix(i,:)~=0);
blinklist(i,2) = sum(onmatrix(i,:)~=0);
%blinklist(i,3) = sum(TFrelease(i,:)~=0)
i = i+1
%assignin('base','blinklist', blinklist);
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%% plot dwell times %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

figure
subplot(2,1,1)
histfit(onlist,30,'exponential');
title('Dwell Times');
%TextBox = uicontrol('style','text');
%set(TextBox, 'String', 'Hello World');
subplot(2,1,2)
histfit(offlist,30,'exponential');
title('Off times')

fitdist(onlist,'exponential')
fitdist(offlist,'exponential')

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%% save variables to mat file %%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%make new structure 

results.onlist = onlist;
results.offlist = offlist;
results.signoisedif = signoisedif;
x = [fname,' results.mat'];
save(x,'-struct','results')

end %end function

