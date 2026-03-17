function plot_angle_histogram_2gauss()
files = dir('plot2gaussfixed_14bp.mat');
for file = files'
name = file.name;
load(name, 'xopt', 'BinCenter', 'BinHeight');
mu1=xopt(1);
sigma1=xopt(2);
mu2=xopt(3);
sigma2=xopt(4);
a = xopt(5);


binwidth = BinCenter(2)-BinCenter(1)
x=0:1:180;      %specify the x domain
Z=1/binwidth;
y1=(a./sqrt(2.*pi.*sigma1.^2).*exp(-(x-mu1).^2./(2.*sigma1.^2)))/Z;
y2=((1-a)./sqrt(2.*pi.*sigma2.^2).*exp(-(x-mu2).^2./(2.*sigma2.^2)))/Z;
y1y2= y1+y2;
figure()
set(gcf,'color','w');

hold on
% plot (x, y1, 'g', 'LineWidth', 3)
% % hold on
 plot (x, y2, 'b', 'LineWidth', 3)
%plot (x, y1y2, 'r', 'LineWidth', 3)

%legend(name);
hold on
% Do some stuff
stairs(BinCenter-binwidth/2,BinHeight, 'k', 'LineWidth', 3)
%sum(BinHeight)
%sum(y1y2/binwidth)
%legend('Open Fit', 'Closed Fit', 'Data');
axis ([0 180 0 .25]);
set(gca,'linewidth',3)
set(gca,'fontsize', 16)
xlabel('Angle (deg)')
ylabel('Counts (normalized)')
title(name)
hold on
xticks([0 40 80 120 160])
end

end
