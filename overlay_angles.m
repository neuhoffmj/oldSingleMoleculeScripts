function overlay_angles()
files = dir('plot*.mat');
figure(1)
figure(2)
for file = files'
name = file.name;
load(name, 'xopt', 'BinCenter', 'BinHeight');
mu1=xopt(1);
sigma1=xopt(2);
mu2=xopt(3);
sigma2=xopt(4);
a = xopt(5);
b = xopt(6);
mu3 = xopt(7);
sigma3 = xopt(8);

binwidth = BinCenter(2)-BinCenter(1);
x=0:1:180;      %specify the x domain
Z=1/binwidth;
y1=b.*(a./sqrt(2.*pi.*sigma1.^2).*exp(-(x-mu1).^2./(2.*sigma1.^2)))/Z;
y2=b.*((1-a)./sqrt(2.*pi.*sigma2.^2).*exp(-(x-mu2).^2./(2.*sigma2.^2)))/Z;
y3= (1-b)./sqrt(2.*pi.*sigma3.^2).*exp(-(x-mu3).^2./(2.*sigma3.^2))/Z;

y1y2y3= y1+y2+y3;

figure(1)
plot (x, y1y2y3)
legend(files.name);
hold on
% Do some stuff

figure(2)
stairs(BinCenter,BinHeight)
legend(files.name);
hold on
end

end
