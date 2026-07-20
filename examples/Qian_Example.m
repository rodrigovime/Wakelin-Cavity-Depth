% Qian_Example
% Reproduce the Wakelin comparison curve used by:
%
%   Qian, F., Mutharasan, R., and Farouk, B. (1996). Studies of interface
%   deformations in single- and multi-layered liquid baths due to an
%   impinging gas jet. Metallurgical and Materials Transactions B, 27(6),
%   911-920. https://doi.org/10.1007/s11663-996-0004-0
%
% Qian et al. compare single-layer bath penetration data with earlier
% correlations in Figs. 10 and 11. Their broken line is Wakelin's model
% with K2 = 6.4. Their solid comparison line uses K2 = 7.5, associated with
% the Cheslak/Qian form. The raw plotted experimental points are not
% tabulated in the paper, so this script reproduces the model lines.

clear; clc; close all;

scriptFolder = fileparts(mfilename('fullpath'));
addpath(fullfile(scriptFolder, '..', 'src'));

P_star = 1.0;

% Normalized inputs. With h = rho_l = g = 1, the input P is the
% dimensionless jet momentum M/(rho_l*g*h^3).
h = 1.0;
rho_l = 1.0;
g = 1.0;

dimensionlessMomentum = linspace(0, 0.025, 250);
K2Values = [6.4, 7.5];
labels = {'Wakelin, K2 = 6.4', 'Cheslak/Qian, K2 = 7.5'};

H_over_h = zeros(numel(dimensionlessMomentum), numel(K2Values));
wakelinOrdinate = zeros(numel(dimensionlessMomentum), numel(K2Values));

for j = 1:numel(K2Values)
    for i = 1:numel(dimensionlessMomentum)
        [~, H_over_h(i, j), wakelinOrdinate(i, j)] = wakelinCavityDepth( ...
            h, dimensionlessMomentum(i), rho_l, g, P_star, K2Values(j));
    end
end

% Qian et al. state that the single-layer comparison used dj = 1.2 cm with
% h = 3 to 7 cm in Fig. 10, and dj = 2.3 cm with h = 3 to 9 cm in Fig. 11.
% The normalized Wakelin curve itself is independent of dj. Dimensional
% depths below show what the Wakelin line predicts at representative h.
representativeMomentum = [0.002; 0.006; 0.010; 0.015; 0.020; 0.025];
representativeHeights = [0.03, 0.05, 0.07, 0.09];
dimensionlessDepth = zeros(size(representativeMomentum));

for i = 1:numel(representativeMomentum)
    [~, dimensionlessDepth(i), ~] = wakelinCavityDepth( ...
        h, representativeMomentum(i), rho_l, g, P_star, 6.4);
end

dimensionalDepths = dimensionlessDepth .* representativeHeights;
results = array2table([representativeMomentum, dimensionlessDepth, dimensionalDepths], ...
    'VariableNames', {'M_over_rho_l_g_h3', 'H_over_h', ...
    'H_at_h_3cm_m', 'H_at_h_5cm_m', 'H_at_h_7cm_m', 'H_at_h_9cm_m'});

disp('Qian et al. (1996), Figs. 10-11 Wakelin comparison reproduction');
disp(results);
disp('The 7.5 line is included because Qian et al. plot it with the 6.4 Wakelin line.');

figure('Name', 'Qian 1996 Wakelin comparison');
tiledlayout(1, 2, 'TileSpacing', 'compact');

nexttile;
plot(dimensionlessMomentum, H_over_h(:, 1), 'k--', 'LineWidth', 1.5);
hold on;
plot(dimensionlessMomentum, H_over_h(:, 2), 'k-', 'LineWidth', 1.5);
grid on;
xlabel('M / (\rho_l g h^3)');
ylabel('H/h');
legend(labels, 'Location', 'northwest');
title('Penetration-depth prediction');

nexttile;
plot(dimensionlessMomentum, wakelinOrdinate(:, 1), 'k--', 'LineWidth', 1.5);
hold on;
plot(dimensionlessMomentum, wakelinOrdinate(:, 2), 'k-', 'LineWidth', 1.5);
grid on;
xlabel('M / (\rho_l g h^3)');
ylabel('(H/h)(1 + H/h)^2');
legend(labels, 'Location', 'northwest');
title('Linearized Wakelin relation');

