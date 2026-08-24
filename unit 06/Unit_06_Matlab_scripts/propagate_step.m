%		propagate_step.m
%		does a first-order upwind differencing method
%		calculation of pure advection of a step
%		function in a linear domain
%
tyr=24*3600*365.25; dx=50000; dt=200000; u=.02;
nt=5*tyr/dt;nx=500;
%			weights
w0=1-u*dt/dx;
wm=u*dt/dx;
%			Initialize arrays
c=zeros(nx,1); cold=c; x=dx*[1:nx]/1.e6;
cold(2:5)=1;
oldnow=0;
figure
for i=1:nt
	now=ceil(i*dt/tyr);
	if now ~= oldnow
		subplot(2,2,1)
		p=plot(x,cold,'r'); set(p,'LineWidth',2); hold on
		xlabel('Distance');ylabel('Concentration');
        axis([0 5 0 1])
		subplot(2,2,2);
		p=plot(x,cold,'r'); set(p,'LineWidth',2);
		xlabel('Distance');ylabel('Concentration');		
        axis([0 5 0 1])
		pause(1);
		oldnow=now;
	end
c(2:nx)=cold(2:nx)*w0 + cold(1:nx-1)*wm;
cold=c;
end
subplot(2,2,1); set(gca,'LineWidth',2,'FontSize',16);
axis([0 5 0 1])
subplot(2,2,2); set(gca,'LineWidth',2,'FontSize',16);
axis([0 5 0 1])

