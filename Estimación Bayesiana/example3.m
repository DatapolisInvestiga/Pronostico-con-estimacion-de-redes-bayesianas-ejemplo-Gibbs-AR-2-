clear; clc;
addpath('functions');

%% =========================================================
% 1. CARGA DE DATOS
%% =========================================================
Tdata = readtable('data/inflacion.xlsx');

% Verificar columnas
disp(Tdata.Properties.VariableNames);

% Extraer inflación
Y = Tdata.Inflacion;
Y = Y(:);                     % vector columna

T_hist = length(Y);           % observaciones históricas

%% =========================================================
% 2. MATRIZ DE REGRESORES AR(2)
%% =========================================================
X = [ones(T_hist,1) lag0(Y,1) lag0(Y,2)];

% Eliminar observaciones perdidas por rezagos
Y = Y(3:end);
X = X(3:end,:);
T = length(Y);                % tamaño efectivo

%% =========================================================
% 3. PRIORS
%% =========================================================
% Priors para B
B0 = [0; 0; 0];
SigmaB0 = eye(3);

% Prior para sigma2
T0 = 1;
D0 = 0.1;

% Prior para rho
rho0 = 0;
SigmaR0 = 1;

%% =========================================================
% 4. VALORES INICIALES
%% =========================================================
B = B0;
rho = rho0;
sigma2 = 1;

%% =========================================================
% 5. CONFIGURACIÓN GIBBS
%% =========================================================
reps = 25000;
burn = 24000;
T_forecast = 12;              % 12 trimestres

outY = [];    % trayectorias inflación (hist + forecast)
outB = [];
outR = [];
outS = [];

%% =========================================================
% 6. GIBBS SAMPLER
%% =========================================================
for i = 1:reps

    %% ---- STEP 1: SAMPLE B | sigma2, rho ----
    ystar = Y - rho * lag0(Y,1);
    xstar = X - rho * lag0(X,1);

    ystar = ystar(2:end);
    xstar = xstar(2:end,:);

    V = inv(inv(SigmaB0) + (1/sigma2)*(xstar'*xstar));
    M = V*(inv(SigmaB0)*B0 + (1/sigma2)*(xstar'*ystar));

    stable = false;
    while ~stable
        B = M + chol(V,'lower')*randn(3,1);
        A = [B(2) B(3); 1 0];
        if max(abs(eig(A))) < 1
            stable = true;
        end
    end

    %% ---- STEP 2: SAMPLE rho | B, sigma2 ----
    e = Y - X*B;
    e_lag = lag0(e,1);

    y_r = e(2:end);
    x_r = e_lag(2:end);

    V_r = inv(inv(SigmaR0) + (1/sigma2)*(x_r'*x_r));
    M_r = V_r*(inv(SigmaR0)*rho0 + (1/sigma2)*(x_r'*y_r));

    stable = false;
    while ~stable
        rho = M_r + sqrt(V_r)*randn;
        if abs(rho) < 1
            stable = true;
        end
    end

    %% ---- STEP 3: SAMPLE sigma2 | B, rho ----
    res = ystar - xstar*B;
    T1 = T0 + length(res);
    D1 = D0 + res'*res;

    sigma2 = D1 / sum(randn(T1,1).^2);

    %% ---- STEP 4: FORECAST ----
    if i > burn
        yhat = zeros(T_forecast+2,1);
        vhat = zeros(T_forecast+2,1);

        yhat(1:2) = Y(end-1:end);
        cfactor = sqrt(sigma2);

        for h = 3:T_forecast+2
            vhat(h) = rho*vhat(h-1) + cfactor*randn;
            yhat(h) = [1 yhat(h-1) yhat(h-2)]*B + vhat(h);
        end

        outY = [outY [Y; yhat(3:end)]];
        outB = [outB; B'];
        outR = [outR; rho];
        outS = [outS; sigma2];
    end
end

%% =========================================================
% 7. INTERVALOS DE CREDIBILIDAD
%% =========================================================
percentiles = [10 20 30 40 50 60 70 80 90];
outx = prctile(outY', percentiles)';

%% =========================================================
% 8. VECTOR DE TIEMPO TRIMESTRAL (1992–2025)
%% =========================================================
n_total = size(outx,1);

start_year = 1992;
start_quarter = 1;

labels = strings(n_total,1);
for t = 1:n_total
    q = start_quarter + t - 1;
    year = start_year + floor((q-1)/4);
    quarter = mod(q-1,4) + 1;
    labels(t) = sprintf('%dQ%d',year,quarter);
end

%% =========================================================
% 9. PLOT FINAL
%% =========================================================
figure
plot(outx,'LineWidth',1.5)
grid on
xlabel('Trimestre')
ylabel('Inflación')
title('Pronóstico Bayesiano AR(2) – Intervalos de Credibilidad')

xticks(1:8:n_total)
xticklabels(labels(1:8:n_total))
xtickangle(45)
legend('10%','20%','30%','40%','50%','60%','70%','80%','90%','Location','best')

%% =========================================================
% 10. GUARDAR RESULTADOS
%% =========================================================
save output.mat outB outR outS outY
