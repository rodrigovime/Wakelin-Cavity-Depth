# Wakelin Cavity Depth

This repository contains a MATLAB implementation of Wakelin's
empirical cavity-depth correlation for an impinging gas jet deforming a liquid
surface.

The code solves the implicit equation

```text
(Hj/h) * (1 + Hj/h)^2 = (2*K2^2/pi) * P_star * (P/(rho_l*g*h^3))
```

where `Hj` is the cavity depth and `h` is the nozzle clearance or lance height.
The unknown is the normalized cavity depth `Hj/h`.

## Repository Structure

```text
wakelin-cavity-depth/
  README.md
  .gitignore
  src/
    wakelinCavityDepth.m
  examples/
    example_wakelin_depth.m
    Solorzano_Example.m
    Qian_Example.m
    Nordquist_Example.m
  tests/
    test_wakelinCavityDepth.m
```


## Requirements

- MATLAB R2019b or later is recommended for the plotting examples because they
  use `tiledlayout`.
- The main function uses only base MATLAB functionality.
- No toolbox is required for the core calculation.

The package was prepared and runs with MATLAB R2024a.

## Quick Start

From MATLAB, open the repository folder and run:

```matlab
addpath("src")

h = 0.1;           % nozzle clearance or lance height [m]
P = 2.5;           % jet momentum flux, expressed as force [N]
rho_l = 7850;      % liquid density [kg/m^3]
g = 9.81;          % gravitational acceleration [m/s^2]
P_star = 1.0;      % dimensionless Wakelin factor [-]
K2 = 6.4;          % Wakelin constant [-]

[Hj, Hj_over_h, rhsValue] = wakelinCavityDepth(h, P, rho_l, g, P_star, K2)
```

You can also run the basic example:

```matlab
run("examples/example_wakelin_depth.m")
```

## Function Reference

```matlab
[Hj, Hj_over_h, rhsValue] = wakelinCavityDepth(h, P, rho_l, g, P_star)
[Hj, Hj_over_h, rhsValue] = wakelinCavityDepth(h, P, rho_l, g, P_star, K2)
```

Inputs:

| Input | Unit | Rule | Meaning |
| --- | --- | --- | --- |
| `h` | m | finite positive scalar | Nozzle clearance or lance height. |
| `P` | N | finite nonnegative scalar | Jet momentum flux, expressed as force. |
| `rho_l` | kg/m^3 | finite positive scalar | Liquid density. |
| `g` | m/s^2 | finite positive scalar | Gravitational acceleration. |
| `P_star` | dimensionless | finite nonnegative scalar | Wakelin model factor supplied by the user. |
| `K2` | dimensionless | finite positive scalar | Optional empirical constant. Default is `6.4`. |

Outputs:

| Output | Unit | Meaning |
| --- | --- | --- |
| `Hj` | m | Dimensional cavity depth. |
| `Hj_over_h` | dimensionless | Normalized cavity depth. |
| `rhsValue` | dimensionless | Right-hand side of the Wakelin equation. |

## Algorithm

The function sets

```text
x = Hj/h
```

and solves

```text
x * (1 + x)^2 = rhsValue
```

which expands to the cubic polynomial

```text
x^3 + 2*x^2 + x - rhsValue = 0
```

For `rhsValue >= 0`, the left-hand side is monotonic for `x >= 0`. Therefore,
there is one physically meaningful nonnegative real solution under the validated
input conditions.

## Examples

The `examples` folder contains one basic numerical example and three literature
comparison scripts.

| Script | Purpose |
| --- | --- |
| `example_wakelin_depth.m` | Runs one dimensional cavity-depth calculation. |
| `Solorzano_Example.m` | Reproduces the Wakelin line used by Solorzano-Lopez et al. (2011). |
| `Qian_Example.m` | Reproduces the Wakelin comparison line used by Qian et al. (1996), including the `K2 = 7.5` comparison line discussed there. |
| `Nordquist_Example.m` | Reproduces the Wakelin equation listed by Nordquist et al. (2006) and maps selected normalized predictions to a representative lance height. |


## Run Tests

From the repository root, run:

```matlab
results = runtests("tests");
assert(all([results.Passed]))
```

From a system shell with MATLAB on the path:

```text
matlab -batch "results = runtests('tests'); assert(all([results.Passed]));"
```

The tests check the zero-momentum limit, the default `K2` value, monotonicity
with increasing jet momentum, equation residuals, and invalid-input handling.

## Important Assumptions


Assumptions:

- All quantities must use a consistent unit system. SI units are recommended.
- `P` is a momentum flux expressed as force. It is not ordinary momentum.
- `P_star` must be supplied by the user. The function does not calculate it.
- The physical validity range of the Wakelin correlation must be checked from
  the original experimental context or from a suitable validation study.
- The implementation accepts scalar inputs only. It does not process arrays or
  time series directly.


## References

Wakelin, D. H. (1966). *The interaction between gas jets and the surfaces of
liquids, including molten metals*. PhD thesis, University of London.

Davenport, W. G., Wakelin, D. H., and Bradshaw, A. V. (1966). Interaction with
bubbles and gas jets with liquids. In *Heat and Mass Transfer in Process
Metallurgy*, pp. 207-244.

Qian, F., Mutharasan, R., and Farouk, B. (1996). Studies of interface
deformations in single- and multi-layered liquid baths due to an impinging gas
jet. *Metallurgical and Materials Transactions B*, 27(6), 911-920.
https://doi.org/10.1007/s11663-996-0004-0

Nordquist, A., Kumbhat, N., Jonsson, L., and Jonsson, P. (2006). The effect of
nozzle diameter, lance height and flow rate on penetration depth in a top-blown
water model. *steel research international*, 77(2), 82-90.
https://doi.org/10.1002/srin.200606358

Solorzano-Lopez, J., Zenit, R., and Ramirez-Argaez, M. A. (2011). Mathematical
and physical simulation of the interaction between a gas jet and a liquid free
surface. *Applied Mathematical Modelling*, 35(10), 4991-5005.
https://doi.org/10.1016/j.apm.2011.04.012
