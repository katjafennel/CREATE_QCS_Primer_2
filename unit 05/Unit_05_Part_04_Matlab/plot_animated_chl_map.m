% load chl images for the northwest North Atlantic from 2012
load chl_nwna_2012

% define tick locations and labels
% 1. pick ticks
lons = -80:5:-55;
lats = 36:2:50;

% 2. initialize a cell array (an empty array that can hold strings) 
xticklbs = cell(size(lons));
yticklbs = cell(size(lats));

% 3. build tick labels with units
for m=1:length(lons)
    xticklbs{m} = sprintf('%d^{o}E',lons(m));
end
for n=1:length(lats)
    yticklbs{n} = sprintf('%d^{o}N',lats(n));
end
    
% next, plot chl image in a loop
figure
for i=1:size(CHL,3)
    % plot chl (log-transformed)
    pcolorjw(LON,LAT,log10(CHL(:,:,i))), shading interp, caxis([log10(0.1),log10(20)])
    plotnewengland % plots the coastline
    xticks(lons); yticks(lats); % define tick locations
    set(gca,'xticklabels',xticklbs); % add tick labels
    set(gca,'yticklabels',yticklbs);
    cb = colorbar; % add colorbar
    % and make sure labels are also log-transfomed 
    set(cb,'ticks',[log10(0.1),log10(0.2),log10(0.5),log10(1),log10(2),log10(5),log10(10),log10(20)])
    set(cb,'ticklabels',{'0.1','0.2','0.5','1','2','5','10','20'})
    title([sprintf('Chl (mg/m^{3})\n'),datestr(datenum(2012,1,0)+YDAY(i))])
    set(gca,'FontSize',16)
    pause(0.2) % a brief pause 
    % print(gcf,sprintf('figures/sat_chl_%d',i),'-dpng')
end


% pick location for a time series plot
x = 30; y = 120;

% plot location in the prvious image
hold on
plot(LON(x,y),LAT(x,y),'m*','LineWidth',2)

% define dates for ticks and tick labels
dates = [2012 1 1;
         2012 4 1;
         2012 7 1;
         2012 10 1;
         2013 1 1];

% plot
figure
plot(datenum(2012,1,0)+YDAY,squeeze(CHL(x,y,:)),'LineWidth',3)
xticks(datenum(dates))
set(gca,'xticklabels',datestr(datenum(dates),2))
ylabel('Chl (mg/m^{3})')
set(gca,'FontSize',16)



