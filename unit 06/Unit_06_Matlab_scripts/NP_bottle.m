clear % clear the workspace before we do anything

% set constants
del_t  = 0.4;   % in days
k_N    = 0.75;  % in muM
mu_max = 1.2;   % in days-1
r      = 0.1;   % in days-1
n_max  = 100;    % maximum number of timesteps

% initialize state variables N and P  (and time -- only for plotting
% purposes)
N(1) = 5.0;  % in muM; N at t0
P(1) = 0.1;   % in muM; P at t0
t(1) = 0;     % in days; t0

% calculate numerical solution from t0 to t_end
for n=2:n_max
    t(n) = t(n-1)+del_t;
    uptake = mu_max*N(n-1)/(k_N+N(n-1));
    P(n) = P(n-1) + del_t*( uptake - r)*P(n-1);
    N(n) = N(n-1) + del_t*(-uptake + r)*P(n-1);
end

% plot solution
figure
hp=plot(t,N,'r.:',t,P,'g.:');
set(hp,'MarkerSize',16)
set(gca,'FontSize',16)
xlabel('time (day)')
ylabel('concentration of N and P (muM)')
legend('N','P')

