# Laminar Natural Convection

*Model link: [DOME shield air cavity (laminar natural convection)](https://github.com/idaholab/virtual_test_bed/tree/devel/dome/cavity/laminar_convection)*

The DOME shield air cavity is represented using the two-dimensional geometry shown in [dome_computational_domain]. NekRS is used to solve the incompressible Navier--Stokes and energy equations, with buoyancy modeled using the Boussinesq approximation. Cardinal is used as a wrapper for postprocessing. More information about the NEAMS tool Cardinal can be found on [GitHub](https://github.com/neams-th-coe/cardinal) or on the [Cardinal website](https://cardinal.cels.anl.gov/).

!media laminar_convection/dome_computational_domain.png
      style=width:40%;display:block;margin-left:auto;margin-right:auto;
      id=dome_computational_domain
      caption=DOME shield cavity computational domain

## Model Parameters

The model parameters are shown in [dome_properties].

!table id=dome_properties caption=Thermophysical properties and geometric parameters used for the DOME simulations.
| Parameter | Symbol | Unit | Value |
| :- | :- | :- | :- |
| Density | $\rho_0$ | $kg/m^3$ | $1.1614$ |
| Specific heat capacity | $c_{p,0}$ | $J/(kg\cdot K)$ | $1007$ |
| Thermal conductivity | $k_0$ | $W/(m\cdot K)$ | $2.62\times10^{-2}$ |
| Kinematic viscosity | $\nu_0$ | $m^2/s$ | $1.59\times10^{-5}$ |
| Reference temperature | $T_{\mathrm{ref}}$ | $K$ | $300$ |
| Thermal expansion coefficient | $\beta_0$ | $K^{-1}$ | $3.33\times10^{-3}$ |
| Prandtl number | $Pr$ | $-$ | $0.71$ |
| Cavity length | $L$ | $m$ | $4.572$ |
| Cavity height | $H$ | $m$ | $3.9624$ |
| Reactor axial length | $L_{\mathrm{reactor}}$ | $m$ | $4.2672$ |
| Reactor diameter | $D_{\mathrm{reactor}}$ | $m$ | $2.4384$ |
| Gravitational acceleration | $g$ | $m/s^2$ | $9.81$ |

## Governing Equations

NekRS solves the incompressible Navier--Stokes and energy conservation equations. 
For the present natural convection problem, the incompressible equations with the 
Boussinesq approximation are

\begin{equation}
\label{eq:NS}
\begin{aligned}
\frac{\partial u_i}{\partial x_i} &= 0, \\[4pt]
\rho_0
\left[
\frac{\partial u_i}{\partial t}
+
\frac{\partial}{\partial x_j}(u_i u_j)
\right]
&=
-\frac{\partial p}{\partial x_i}
+
\frac{\partial}{\partial x_j}
\left[
\mu_0
\left(
\frac{\partial u_i}{\partial x_j}
+
\frac{\partial u_j}{\partial x_i}
\right)
\right]
-
\rho_0 g_i \beta_0 (T-T_{\mathrm{ref}}), \\[4pt]
\frac{\partial T}{\partial t}
+
\frac{\partial}{\partial x_j}(u_j T)
&=
\frac{\partial}{\partial x_j}
\left(
\frac{\nu_0}{Pr}
\frac{\partial T}{\partial x_j}
\right).
\end{aligned}
\end{equation}

Here, $u_i$ is the fluid velocity, $\rho_0$ is the reference fluid density,
$p$ is the pressure, $\mu_0$ is the reference dynamic viscosity, $\beta_0$ is
the reference volumetric thermal expansion coefficient, $T$ is the fluid
temperature, $T_{\mathrm{ref}}$ is the reference temperature, $g_i$ is the
gravitational acceleration vector, $\nu_0$ is the reference kinematic
viscosity, and $Pr$ is the Prandtl number. Under the Boussinesq approximation, density
variations are neglected everywhere except in the buoyancy term.

The governing equations are nondimensionalized using the characteristic length
$L$, velocity $U$, temperature difference $\Delta T$, and reference pressure
$\rho_0 U^2$. The dimensionless variables are defined as

\begin{equation}
x_i^* = \frac{x_i}{L},
\qquad
u_i^* = \frac{u_i}{U},
\qquad
t^* = \frac{tU}{L},
\qquad
\theta = \frac{T-T_{\mathrm{ref}}}{\Delta T},
\qquad
p^* = \frac{p}{\rho_0 U^2}.
\end{equation}

Substituting these dimensionless variables into the governing equations gives

\begin{equation}
\frac{\partial u_i^*}{\partial x_i^*} = 0,
\end{equation}

\begin{equation}
\frac{\partial u_i^*}{\partial t^*}
+
\frac{\partial}{\partial x_j^*}
\left(
u_j^* u_i^*
\right)
=
-\frac{\partial p^*}{\partial x_i^*}
+
\frac{1}{Re}
\frac{\partial}{\partial x_j^*}
\left(
\frac{\partial u_i^*}{\partial x_j^*}
+
\frac{\partial u_j^*}{\partial x_i^*}
\right)
+
Ri\,\theta\,\delta_{i2},
\end{equation}

\begin{equation}
\frac{\partial \theta}{\partial t^*}
+
\frac{\partial}{\partial x_j^*}
\left(
u_j^* \theta
\right)
=
\frac{1}{Pe}
\frac{\partial^2 \theta}
{\partial x_j^* \partial x_j^*}.
\end{equation}

The Reynolds, Péclet, and Richardson numbers are defined as

\begin{equation}
Re = \frac{UL}{\nu_0},
\qquad
Pe = \frac{UL}{\alpha_0},
\qquad
Ri = \frac{g\beta_0\Delta T L}{U^2}.
\end{equation}

Using the free-fall velocity,

\begin{equation}
U = \sqrt{g\beta_0\Delta T L},
\end{equation}

the Richardson number becomes $Ri=1$, while

\begin{equation}
Re = \sqrt{\frac{Ra}{Pr}},
\qquad
Pe = \sqrt{Ra\,Pr}.
\end{equation}

## Setup

For this case, the mesh file is provided through github Large File Storage (LFS) system.
It can be downloaded in the following way

```language=bash
$ cd virtual_test_bed/dome/cavity/laminar_convection
$ git lfs fetch cavity.re2
```

The mesh is shown in [cavity_mesh]. The mesh consists of 4083 HEX8 elements.

!media laminar_convection/cavity_mesh.png
       style=width:50%;display:block;margin-left:auto;margin-right:auto;
       id=cavity_mesh
       caption=DOME shield cavity mesh

In this tutorial, we simulate a laminar natural-convection case at a Rayleigh number of $10^8$. The corresponding nondimensional parameters and dimensional scales are summarized in [simulation_parameters].

!table id=simulation_parameters caption=Nondimensional parameters and reference scales.
| Parameter | Value |
| :- | :- |
| $Ra$ | $1.00\times10^8$ |
| $Re$ | $1.19\times10^4$ |
| $Pe$ | $8.43\times10^3$ |
| $\Delta T$ (K) | $1.14\times10^{-2}$ |
| $U$ (m/s) | $4.13\times10^{-2}$ |

The +.par+ file lists the necessary input parameters to nekRS simulations.

!listing /dome/cavity/laminar_convection/cavity.par language=ini

The +.udf+ file defines the initial conditions, boundary conditions, and the buoyancy kernel. 

!listing /dome/cavity/laminar_convection/cavity.udf language=cpp

The +nek.i+ file contains the postprocessors and reference scales.

!listing /dome/cavity/laminar_convection/nek.i 

## Results

!media laminar_convection/vel_x.png
       style=width:50%;display:block;margin-left:auto;margin-right:auto;
       id=vel_x
       caption=Non dimensional horizontal velocity field

!media laminar_convection/vel_y.png
       style=width:50%;display:block;margin-left:auto;margin-right:auto;
       id=vel_y
       caption=Non dimensional vertical velocity field

!media laminar_convection/temp.png
       style=width:50%;display:block;margin-left:auto;margin-right:auto;
       id=temp
       caption=Non dimensional temperature contours