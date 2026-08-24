% plotting a coastline

% load data
load coastline_GSL_SS_labrador.dat

% extract longitude and latitude
lon = coastline_GSL_SS_labrador(:,1);
lat = coastline_GSL_SS_labrador(:,2);

% plot figure with defined dimensions
figure
plot(lon,lat,'k-')
xlabel('longitude [^o E]')
ylabel('latitude [^o N]')

% save figure
% print(gcf,'coastline_GSL_SS_labrador','-dpng')
