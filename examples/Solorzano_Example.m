% Solorzano_Example
% Reproduce the Wakelin correlation curve used by:
%
%   Solorzano-Lopez, J., Zenit, R., and Ramirez-Argaez, M. A. (2011).
%   Mathematical and physical simulation of the interaction between a gas jet
%   and a liquid free surface. Applied Mathematical Modelling, 35(10),
%   4991-5005. https://doi.org/10.1016/j.apm.2011.04.012
%
% The paper compares measured and CFD-predicted cavity depths with Wakelin's
% semi-empirical correlation in Fig. 7a. The plotted coordinates are
%
%   y = (H/z) * ((H + z)/z)^2 = (H/z) * (1 + H/z)^2
%   X = Jz/(g*rho_l*z^3)
%
% The paper reports good agreement with Wakelin's correlation for
% X <= 0.006 and dispersion above that value. The individual plotted points
% are not tabulated in the paper, so this script reproduces the Wakelin line
% and computes Wakelin predictions for the paper's published X range.

clear; clc; close all;

scriptFolder = fileparts(mfilename('fullpath'));
addpath(fullfile(scriptFolder, '..', 'src'));

K2 = 6.4;
P_star = 1.0;

% Normalized inputs. With h = rho_l = g = 1, the input P is exactly the
% dimensionless group X = Jz/(g*rho_l*z^3).
h = 1.0;
rho_l = 1.0;
g = 1.0;

dimensionlessMomentum = linspace(0, 0.014, 200);
H_over_z = zeros(size(dimensionlessMomentum));
wakelinY = zeros(size(dimensionlessMomentum));

for i = 1:numel(dimensionlessMomentum)
    P = dimensionlessMomentum(i);
    [~, H_over_z(i), wakelinY(i)] = wakelinCavityDepth( ...
        h, P, rho_l, g, P_star, K2);
end

agreementLimit = 0.006;
[~, H_over_z_limit, wakelinY_limit] = wakelinCavityDepth( ...
    h, agreementLimit, rho_l, g, P_star, K2);

referenceX = [0.002; 0.004; 0.006; 0.008; 0.010; 0.012; 0.014];
referenceHOverZ = zeros(size(referenceX));
referenceY = zeros(size(referenceX));

for i = 1:numel(referenceX)
    [~, referenceHOverZ(i), referenceY(i)] = wakelinCavityDepth( ...
        h, referenceX(i), rho_l, g, P_star, K2);
end

results = table(referenceX, referenceHOverZ, referenceY, ...
    'VariableNames', {'Jz_over_g_rho_z3', 'H_over_z', 'Wakelin_LHS'});

disp('Solorzano-Lopez et al. (2011), Fig. 7a Wakelin curve reproduction');
disp(results);
fprintf('Reported agreement limit: X = %.4f\n', agreementLimit);
fprintf('At that limit, H/z = %.6f and y = %.6f\n', ...
    H_over_z_limit, wakelinY_limit);

figure('Name', 'Solorzano 2011 Wakelin correlation');
tiledlayout(1, 2, 'TileSpacing', 'compact');

nexttile;
plot(dimensionlessMomentum, wakelinY, 'k-', 'LineWidth', 1.5);
hold on;
xline(agreementLimit, '--', 'X = 0.006', 'LabelVerticalAlignment', 'bottom');
plot(referenceX, referenceY, 'ko', 'MarkerFaceColor', 'w');
grid on;
xlabel('J_z / (g \rho_l z^3)');
ylabel('(H/z)(1 + H/z)^2');
title('Fig. 7a ordinate');

nexttile;
plot(dimensionlessMomentum, H_over_z, 'k-', 'LineWidth', 1.5);
hold on;
xline(agreementLimit, '--', 'X = 0.006', 'LabelVerticalAlignment', 'bottom');
plot(referenceX, referenceHOverZ, 'ko', 'MarkerFaceColor', 'w');
grid on;
xlabel('J_z / (g \rho_l z^3)');
ylabel('H/z');
title('Predicted cavity depth');

