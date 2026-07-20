function [Hj, Hj_over_h, rhsValue] = wakelinCavityDepth(h, P, rho_l, g, P_star, K2)
%WAKELINCAVITYDEPTH Calculate cavity depth using the Wakelin correlation.
%
%   [Hj, Hj_over_h, rhsValue] = wakelinCavityDepth(h, P, rho_l, g, P_star)
%   calculates the dimensionless cavity depth Hj/h from the implicit
%   Wakelin relationship:
%
%       (Hj/h) * (1 + Hj/h)^2 =
%       (2*K2^2/pi) * P_star * (P/(rho_l*g*h^3))
%
%   The optional constant K2 defaults to 6.4 when it is omitted or passed
%   as an empty value.
%
%   Inputs:
%       h       - Nozzle clearance/height [m]
%       P       - Jet momentum flux, expressed as force [N]
%       rho_l   - Liquid density [kg/m^3]
%       g       - Gravitational acceleration [m/s^2]
%       P_star  - Dimensionless Wakelin model factor [-]
%       K2      - Wakelin constant, optional. Default = 6.4
%
%   Outputs:
%       Hj        - Cavity depth [m]
%       Hj_over_h - Dimensionless cavity depth, Hj/h [-]
%       rhsValue  - Right-hand side value of the Wakelin equation [-]
%
%   Notes:
%       The function enforces scalar, real, finite, physically meaningful
%       inputs. It does not check whether the supplied values lie inside the
%       experimental range for which the Wakelin correlation was derived.
%       That validity check must be made by the user.

    if nargin < 6 || isempty(K2)
        K2 = 6.4;
    end

    validateattributes(h, {'numeric'}, {'real', 'finite', 'positive', 'scalar'}, mfilename, 'h');
    validateattributes(P, {'numeric'}, {'real', 'finite', 'nonnegative', 'scalar'}, mfilename, 'P');
    validateattributes(rho_l, {'numeric'}, {'real', 'finite', 'positive', 'scalar'}, mfilename, 'rho_l');
    validateattributes(g, {'numeric'}, {'real', 'finite', 'positive', 'scalar'}, mfilename, 'g');
    validateattributes(P_star, {'numeric'}, {'real', 'finite', 'nonnegative', 'scalar'}, mfilename, 'P_star');
    validateattributes(K2, {'numeric'}, {'real', 'finite', 'positive', 'scalar'}, mfilename, 'K2');

    rhsValue = (2*K2^2/pi) * P_star * (P/(rho_l*g*h^3));

    if ~isfinite(rhsValue)
        error('wakelinCavityDepth:NonFiniteRHS', ...
            'The Wakelin right-hand side is not finite. Check the input scale.');
    end

    % Let x = Hj/h. Then x*(1 + x)^2 = rhsValue, or:
    % x^3 + 2*x^2 + x - rhsValue = 0.
    % For rhsValue >= 0, x*(1 + x)^2 is monotonic for x >= 0, so there is
    % exactly one physically meaningful nonnegative real solution.
    polynomialCoefficients = [1, 2, 1, -rhsValue];
    candidateRoots = roots(polynomialCoefficients);

    realTolerance = 1e-10;
    positiveRealRoots = real(candidateRoots( ...
        abs(imag(candidateRoots)) < realTolerance & real(candidateRoots) >= 0));

    if isempty(positiveRealRoots)
        error('wakelinCavityDepth:NoPhysicalRoot', ...
            'No nonnegative real solution was found for Hj/h.');
    end

    Hj_over_h = min(positiveRealRoots);
    Hj = Hj_over_h * h;
end

