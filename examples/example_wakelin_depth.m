% Example calculation for cavity depth using the Wakelin correlation.
% Replace these values with experimental or design values from the system
% being analyzed.

clear; clc;

scriptFolder = fileparts(mfilename('fullpath'));
addpath(fullfile(scriptFolder, '..', 'src'));

h = 0.1;           % Nozzle clearance/height [m]
P = 2.5;           % Jet momentum flux, expressed as force [N]
rho_l = 7850;      % Liquid density [kg/m^3], representative of liquid steel
g = 9.81;          % Gravitational acceleration [m/s^2]
P_star = 1.0;      % Dimensionless Wakelin model factor [-]
K2 = 6.4;          % Wakelin constant [-]

[Hj, Hj_over_h, rhsValue] = wakelinCavityDepth(h, P, rho_l, g, P_star, K2);

fprintf('Wakelin RHS value: %.6g\n', rhsValue);
fprintf('Dimensionless cavity depth, Hj/h: %.6f\n', Hj_over_h);
fprintf('Cavity depth, Hj: %.6f m\n', Hj);

