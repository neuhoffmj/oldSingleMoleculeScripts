
function aggregate_data (template_string)

if isempty(template_string)
    template_string = 'norm*catcut.mat';
end


files = dir(template_string);
a = 1;

for file = files'
load(file.name)
if a == 1
    agreggatedata = data;
    agreggatetraces = traces;
else
dataold = agreggatedata;
tracesold = agreggatetraces;
agreggatedata = [dataold, data];
agreggatetraces = [tracesold, traces];
end
save('agreggatecatcut.mat', 'agreggatedata', 'agreggatetraces')
load('agreggatecatcut.mat')
a = a+1
end
data = agreggatedata
traces = agreggatetraces
save('agreggatecatcut.mat', 'data', 'traces')