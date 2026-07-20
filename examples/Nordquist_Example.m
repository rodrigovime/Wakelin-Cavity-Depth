% Nordquist_Example
% Reproduce the Wakelin prediction used as one literature correlation in:
%
%   Nordquist, A., Kumbhat, N., Jonsson, L., and Jonsson, P. (2006).
%   The Effect of Nozzle Diameter, Lance Height and Flow Rate on Penetration
%   Depth in a Top-blown Water Model. steel research international, 77(2),
%   82-90. https://doi.org/10.1002/srin.200606358
%
% Nordquist et al. list Wakelin's correlation in their Table 4 as Eq. III
% with K2 = 6.4. They compare several literature equations against their
% water-model measurements. Their raw measured data are plotted but not
% tabulated. This script reproduces the Wakelin curve over the jet momentum
% number range shown in their dimensionless plots.

clear; clc; close all;

scriptFolder = fileparts(mfilename('fullpath'));
addpath(fullfile(scriptFolder, '..', 'src'));

K2 = 6.4;
P_star = 1.0;

% Normalized inputs. With h = rho_l = g = 1, P is the jet momentum number
% P/(rho_l*g*h^3) used by the Wakelin equation.
h = 1.0;
rho_l = 1.0;
g = 1.0;

jetMomentumNumber = linspace(0, 0.012, 200);
H_over_h = zeros(size(jetMomentumNumber));
wakelinOrdinate = zeros(size(jetMomentumNumber));

for i = 1:numel(jetMomentumNumber)
    [~, H_over_h(i), wakelinOrdinate(i)] = wakelinCavityDepth( ...
        h, jetMomentumNumber(i), rho_l, g, P_star, K2);
end

% One dimensional scaling example from the paper's reported experimental
% range. Figure 8 uses a 2.0 mm nozzle and a 16.9 cm lance height.
% The script maps dimensionless Wakelin predictions back to depth in metres.
lanceHeight = 0.169;
selectedMomentum = [0.002; 0.004; 0.006; 0.008; 0.010; 0.012];
selectedHOverH = zeros(size(selectedMomentum));

for i = 1:numel(selectedMomentum)
    [~, selectedHOverH(i), ~] = wakelinCavityDepth( ...
        h, selectedMomentum(i), rho_l, g, P_star, K2);
end

selectedDepth_m = selectedHOverH * lanceHeight;
selectedDepth_cm = selectedDepth_m * 100;

results = table(selectedMomentum, selectedHOverH, selectedDepth_m, selectedDepth_cm, ...
    'VariableNames', {'JetMomentumNumber', 'H_over_h', 'H_m', 'H_cm'});

disp('Nordquist et al. (2006), Table 4 Eq. III Wakelin reproduction');
disp(results);
fprintf('Dimensional example uses lance height h = %.1f cm from their Fig. 8 setup.\n', ...
    lanceHeight * 100);

figure('Name', 'Nordquist 2006 Wakelin prediction');
tiledlayout(1, 2, 'TileSpacing', 'compact');

nexttile;
plot(jetMomentumNumber, H_over_h, 'k-', 'LineWidth', 1.5);
hold on;
plot(selectedMomentum, selectedHOverH, 'ko', 'MarkerFaceColor', 'w');
grid on;
xlabel('P / (\rho_l g h^3)');
ylabel('H/h');
title('Dimensionless prediction');

nexttile;
plot(jetMomentumNumber, H_over_h * lanceHeight * 100, 'k-', 'LineWidth', 1.5);
hold on;
plot(selectedMomentum, selectedDepth_cm, 'ko', 'MarkerFaceColor', 'w');
grid on;
xlabel('P / (\rho_l g h^3)');
ylabel('H (cm), h = 16.9 cm');
title('Dimensional scaling example');

