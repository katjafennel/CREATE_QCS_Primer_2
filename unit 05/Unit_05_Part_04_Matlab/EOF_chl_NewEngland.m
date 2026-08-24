% load chl data
load SeaWiFS_chl_NewEngland

% animation of chl fields: 
figure
for t=1:size(chl,1)
    pcolor(lon,lat,squeeze(chl(t,:,:)))
    shading interp
    plotnewengland
    caxis([0 5])
    colorbar
    title(date_str{t})
    pause(0.2)
end

% let's look at all the cloudy pixels
test_clouds = sum(chl,1);

figure
pcolor(lon,lat,squeeze(test_clouds))
shading interp
plotnewengland
title('show cloudy pixels')

% EOF analysis:
% 1) transform 3D chl array into 2D data matrix and remove NaNs
% 1.1) determine land and cloud points (NaNs)
good_ind = ~isnan(test_clouds(:));
% 1.2) create 2D data matrix without NaNs
chl2D = nan(size(chl,1),sum(good_ind));
for t=1:size(chl,1)
    x = chl(t,:);
    chl2D(t,:) = x(good_ind);
end
% 1.3) dimensions of our data matrix are:
[M, N] = size(chl2D);

% 2) calculate anomalies
chl2D_mn = mean(chl2D,1); % means along time dimension
chl2D_an = chl2D - ones(M,1)*chl2D_mn; % anomalies

% 3) calculate eigenvalues and eigenvectors
%
% Approach A: calculate SVD of data matrix X
% (we proved in the lecture that this approach will give 
% you the same result as approach B below; this one saves
% you a big of calculationg and is preferrable for really 
% big data matrices)
%
% 3.1) calculate SVD of X
tic
[U,S,V] = svd(chl2D_an,0);
toc
disp('(for SVD only)')
% 3.2) force S to be square by omitting columns > M and 
% let's not forget to take the square to convert singular values
% to eigen values
S(:,M+1:end) = [];
S = S.*S; % S now contains the eigenvalues of the covariance matrix of X

% for comparison, take time for simple math on matrix of same size as C
time_ex_var = 10*ones(size(chl2D_an));
tic
time_ex_var = time_ex_var.^2 + 4;
toc
disp('(for basic math)')

% Approach B: calculate eigenvalues and eigenvectors 
% directly from the covariance matrix
% (this approach would not be ideal when your data 
% matrix is really big; for those cases Approach A 
% would be better because you save on calculation time)
%
% 3.1) calculate covariance matrix
C = chl2D_an'*chl2D_an/(M-1);
% 3.2) calculate eigenvalues and eigenvectors directly (and take the time)
tic
[V2,D] = eig(C);
toc
disp('(for EIG only)')
% Note: The EIG command orders the eigenvalues and corresponding
% eigenvectors from smallest to largest (SVD does the opposite for 
% the singular values). We need to keep this difference in mind below.

% You can compare the computation time between methods A (for SVD) and B
% (for EIG). On my computer, EIG takes about 30% longer and one would also
% have to add the time it takes to calcualte the covariance matrix. For a
% bigger data set the difference will be even larger.

% 4) look at the first 4 EOFs, variance explained and scores
% 4.1) turn back into 2D matrices and plot EOFs

% first for Approach A
chl_dims = size(chl);
EOF = cell(1,4);
for i=1:4
    tmp = NaN(chl_dims(2),chl_dims(3));
    tmp(good_ind) = V(:,i);
    EOF{i}(:,:) = tmp;
end

figure
for i=1:4
    subplot(2,2,i)
    pcolor(lon,lat,squeeze(EOF{i}(:,:)))
    shading interp
    caxis([-0.08 0.08])
    plotnewengland, colorbar
    title(['EOF ' num2str(i) ' Approach A'])
end

% then for Approach B
EOF2 = cell(1,4);
for i=1:4
    ii = N+1-i; % because the EIG command orders its output
    % from smallest to largest eigenvalue/eigenvector
    tmp = NaN(chl_dims(2),chl_dims(3));
    tmp(good_ind) = V2(:,ii);
    EOF2{i}(:,:) = tmp;
end

figure
for i=1:4
    subplot(2,2,i)
    pcolor(lon,lat,squeeze(EOF2{i}(:,:)))
    shading interp
    caxis([-0.08 0.08])
    plotnewengland, colorbar
    title(['EOF ' num2str(i) ' Approach B'])
end

% Do you get the same result with Methods A and B?
% Let me know on Slack, so we can discuss.

% 4.2) look at variance explained
% first for Approach A
var_explained = diag(S)/trace(S);
figure
plot(var_explained(1:10)*100, 'o-', 'Linewidth',2)
set(gca, 'XLim', [1,10]);
ylabel('variance explained [%] Approach A')
xlabel('EOF #')

% then for Approach B
var_explained2 = diag(D)/trace(D);
figure
plot(var_explained2(end:-1:end-10)*100, 'o-', 'Linewidth',2)
set(gca, 'XLim', [1,10]);
ylabel('variance explained [%] Approach B')
xlabel('EOF #')

% 4.3) look at EOF amplitude through time (i.e. PC scores)
% first for Approach A
score = cell(1,4);
for i=1:4
    score{i} = chl2D_an*V(:,i);
end
figure
hold on
plot(0:length(score{1})-1, score{1},'b-','linewidth',2)
plot(0:length(score{2})-1, score{2},'r-','linewidth',2)
line([0, length(score{1})-1], [0, 0], 'Color', 'k');
set(gca, 'XLim', [0, length(score{1})-1], 'XTick', 0:6:length(score{1}));
legend('1','2','Location','SouthWest')
xlabel(['month since ' date_str{1}])
ylabel('Principal Component Score (Approach A)')

% then for Approach B
score2 = cell(1,4);
for i=1:4
    ii = N+1-i; % strat at the end because the EIG command orders its output
    % from smallest to largest eigenvalue/eigenvector
    score2{i} = chl2D_an*V2(:,ii);
end
figure
hold on
plot(0:length(score2{1})-1, score2{1},'b-','linewidth',2)
plot(0:length(score2{2})-1, score2{2},'r-','linewidth',2)
line([0, length(score2{1})-1], [0, 0], 'Color', 'k');
set(gca, 'XLim', [0, length(score2{1})-1], 'XTick', 0:6:length(score2{1}));
legend('1','2','Location','SouthWest')
xlabel(['month since ' date_str{1}])
ylabel('Principal Component Score (Approach B)')

% Did you get the same result for Approaches A and B?
% Does everything make sense?
% Let me know what you think on Slack.

% 5) demonstrate the EOF reconstruction for the first 4 principal components
% just for method A
figure
chl_mn = squeeze(nanmean(chl,1));

for t=1:size(chl,1)
    subplot(2,2,1)
    pcolor(lon,lat,squeeze(chl(t,:,:)))
    shading interp
    plotnewengland
    caxis([0 5])
    colorbar
    title(['True Data - ',date_str{t}])
    
    subplot(2,2,2)
    pcolor(lon,lat,score{1}(t)*EOF{1}+chl_mn)
    shading interp
    plotnewengland
    caxis([0 5])
    colorbar
    title('EOF 1')
    
    subplot(2,2,3)
    pcolor(lon,lat,score{1}(t)*EOF{1}+score{2}(t)*EOF{2}+chl_mn)
    shading interp
    plotnewengland
    caxis([0 5])
    colorbar
    title('EOFs 1 and 2')
    
    subplot(2,2,4)
    pcolor(lon,lat,score{1}(t)*EOF{1}+score{2}(t)*EOF{2}+score{3}(t)*EOF{3}+score{4}(t)*EOF{4}+chl_mn)
    shading interp
    plotnewengland
    caxis([0 5])
    colorbar
    title('EOFs 1 to 4')
    
    pause(0.2)

end