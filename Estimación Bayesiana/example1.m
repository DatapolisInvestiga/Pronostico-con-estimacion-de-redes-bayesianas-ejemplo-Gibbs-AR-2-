%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% EXAMPLE 1
% Applied Bayesian Econometrics for Central Bankers
% Blake & Mumtaz (AR(2) for US inflation)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

clear; clc;

% -------------------------------------------------------------------------
% Add path containing auxiliary functions (e.g. lag0.m)
% -------------------------------------------------------------------------
addpath('functions');

% -------------------------------------------------------------------------
% Load inflation data
% Y_t : inflation series (T x 1)
% -------------------------------------------------------------------------
Y = xlsread('data/inflacion.xls');

% Number of observations
T = size(Y,1);
%% 

% -------------------------------------------------------------------------
% Construct regressors for AR(2) model
% X_t = [1, Y_{t-1}, Y_{t-2}]
% -------------------------------------------------------------------------
X = [ ...
    ones(T,1), ...      % constant
    lag0(Y,1), ...      % first lag
    lag0(Y,2)           % second lag
    ];

% -------------------------------------------------------------------------
% Remove missing observations due to lags
% -------------------------------------------------------------------------
Y = Y(3:end);
X = X(3:end,:);
T = size(Y,1);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% STEP 1: Set priors and starting values
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% -------------------------------------------------------------------------
% Priors for regression coefficients B
%
% B ~ N(B0, Sigma0)
%
% B = [ alpha
%       B1
%       B2 ]
%
% Sigma0 =
% [ Sigma_alpha   0            0
%   0             Sigma_B1     0
%   0             0            Sigma_B2 ]
% -------------------------------------------------------------------------

B0 = [0; 0; 0];          % Prior mean
Sigma0 = eye(3);         % Prior variance-covariance matrix
Sigma0_inv = inv(Sigma0);

% -------------------------------------------------------------------------
% Priors for variance sigma^2 (Inverse-Gamma)
%
% sigma^2 ~ IG(T0/2, theta0/2)
% -------------------------------------------------------------------------
T0     = 1;
theta0 = 0.1;

% -------------------------------------------------------------------------
% Starting values
% -------------------------------------------------------------------------
b      = B0;     % Initial draw for B
sigma2 = 1;      % Initial draw for sigma^2

% -------------------------------------------------------------------------
% Gibbs sampler settings
% -------------------------------------------------------------------------
reps = 5000;     % Total Gibbs iterations
burn = 4000;     % Burn-in

% Storage
out1 = [];       % Store draws of B
out2 = [];       % Store draws of sigma^2

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% GIBBS SAMPLER
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

for i = 1:reps

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % STEP 2: Draw B | sigma^2, Y
    %
    % Posterior:
    % B | sigma^2, Y ~ N(M*, V*)
    %
    % M* = (Sigma0^{-1} + (1/sigma^2) X'X)^{-1}
    %      (Sigma0^{-1} B0 + (1/sigma^2) X'Y)
    %
    % V* = (Sigma0^{-1} + (1/sigma^2) X'X)^{-1}
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    Vstar = inv(Sigma0_inv + (1/sigma2)*(X'*X));
    Mstar = Vstar * (Sigma0_inv*B0 + (1/sigma2)*(X'*Y));

    % ---------------------------------------------------------------------
    % Draw from multivariate normal with stability check
    % ---------------------------------------------------------------------
    chck = -1;

    while chck < 0

        % Draw B from N(M*, V*)
        B = Mstar + chol(Vstar,'lower') * randn(3,1);

        % -----------------------------------------------------------------
        % Stability check for AR(2)
        % Characteristic polynomial:
        % 1 - B1*z - B2*z^2 = 0
        % -----------------------------------------------------------------
        ARpoly = [1 -B(2) -B(3)];
        eigvals = roots(ARpoly);

        if max(abs(eigvals)) <= 1
            chck = 1;
        end
    end

    b = B;

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % STEP 3: Draw sigma^2 | B, Y
    %
    % sigma^2 ~ IG( (T0+T)/2 , (theta0 + e'e)/2 )
    %
    % where e = Y - X*B
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    e = Y - X*b;

    Tstar     = T0 + T;
    thetastar = theta0 + (e'*e);

    sigma2 = 1 ./ gamrnd(Tstar/2, 2/thetastar);

    % ---------------------------------------------------------------------
    % Store draws after burn-in
    % ---------------------------------------------------------------------
    if i > burn
        out1 = [out1; b'];
        out2 = [out2; sigma2];
    end
end



figure;

subplot(2,2,1);
histogram(out1(:,1),50);
axis tight;
title('Constante (\alpha)');

subplot(2,2,2);
histogram(out1(:,2),50);
axis tight;
title('\beta_1');

subplot(2,2,3);
histogram(out1(:,3),50);
axis tight;
title('\beta_2');

subplot(2,2,4);
histogram(out2,50);
axis tight;
title('\sigma^2');

MB = mean(out1);     % posterior mean of B
MS = mean(out2);     % posterior mean of sigma^2
VB = std(out1);      % posterior std of B
VS = std(out2);      % posterior std of sigma^2
EB = prctile(out1,[5 95]);     % B credible intervals
ES = prctile(out2,[5 95]);     % sigma^2 credible interval
