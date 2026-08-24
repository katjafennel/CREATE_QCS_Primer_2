% 1. load data
load 4900093

% 2. plot oxygen data at about 90 m depth (level 10)
% 2.1 restrict variables to layer of interest only
pres = pres(:,10);
doxy = doxy(:,10);
% 2.2 quality control pressure and oxygen data (replace 99999 with NaNs)
bad = find(pres==99999);
pres(bad) = nan;
doxy(bad) = nan;
% 2.3 remove negative oxygen values
bad = find(doxy<0);
doxy(bad) = nan;
% 2.4 plot
N0 = datenum([1950 1 1]);
Ntimes = time+N0;
figure
plot(Ntimes,doxy,'o-')
% do fit from time = 19350 to 19645
hold on
plot([19350 19350]+N0,[195 220],'k:','Linewidth',2)
plot([19645 19645]+N0,[195 220],'k:','Linewidth',2)
ylabel('Dissolved oxygen (mmol/kg)')
tick_dates = [2003 1 1;
              2003 7 1;
              2004 1 1;
              2004 7 1;
              2005 1 1;
              2005 7 1];
Nticks = datenum(tick_dates);
Nticklabels = datestr(Nticks,12);
set(gca,'XTick',Nticks,'XTickLabel',Nticklabels)

% 3. determine linear fit for first summer
% 3.1 prepare x and y vectors by picking only elements within
% the desired timeframe
ind = find(time>=19350 & time<=19645);
x = time(ind);
y = doxy(ind);
% 3.2 do unweighted fit
a = linfit(x,y,0);
% 3.3 plot result
figure
plot(x+N0,y,'o-')
hold on
plot(x+N0,a(1)+a(2)*x,'-','Linewidth',3)
% Question: What is the unit on a(2)?
ylabel('Dissolved oxygen (mmol/kg)')
tick_dates = [2003 1 1;
              2003 3 1;
              2003 5 1;
              2003 7 1;
              2003 9 1;
              2003 11 1];
Nticks = datenum(tick_dates);
Nticklabels = datestr(Nticks,12);
set(gca,'XTick',Nticks,'XTickLabel',Nticklabels)


