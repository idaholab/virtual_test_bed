# Molten Salt Reactor Experiment (MSRE) Lower Plenum CFD Investigation

!tag name=Molten Salt Reactor Experiment nekRS Model
     description=High fidelity computational fluid dynamics model of the MSRE lower plenum using NekRS using LES
     image=https://mooseframework.inl.gov/virtual_test_bed/media/msr/msre/lp_cfd/lp_cad.png
     pairs=reactor_type:MSR
                       reactor:MSRE
                       geometry:plenum
                       codes_used:NekRS
                       computing_needs:HPC
                       V_and_V:demonstration
                       fiscal_year:2023
                       sponsor:NEAMS
                       institution:ANL

!vtb_model_summary github_url=https://github.com/idaholab/virtual_test_bed/tree/main/msr/msre/lp_cfd
                   contributor_names=Jun Fang
                   contributor_emails=fangj@anl.gov

## Model Overview

The MSRE was a graphite moderated flowing salt type reactor with a design maximum operating power of 10 MW(th) developed by Oak Ridge National Laboratory [!citep](Robertson1965).
The fuel salt was a mixture of lithium, beryllium, and zirconium fluoride containing uranium or thorium and uranium fluoride.
The coolant salt was a mixture of lithium fluoride and beryllium fluoride.
The reactor consisted of two flow loops: a primary loop and a secondary loop.
The primary loop connected the reactor vessel to a fuel salt centrifugal pump and the shell side of the shell-and-tube heat exchanger.
The secondary loop connected the tube-side of the shell-and-tube heat exchanger to a coolant salt centrifugal pump and the tube side of an air-cooled radiator.
Two axial blowers supplied cooling air to the radiator. Piping, drain tanks and “freeze valves” made up the remaining components of the heat transport circuits.
The heat generated in the core was transferred to the secondary loop through the heat exchanger and ultimately rejected to the atmosphere through the radiator.

Detailed inflow conditions are essential for accurately modeling the three-dimensional reactor physics and thermal fluid behavior within the core region of the MSRE. However, this task is hindered by the lack of comprehensive information about the MSRE's lower plenum. In the MSRE, molten salt flowed from the downcomer into the lower plenum of the reactor core, an area characterized by complex geometries and poorly understood flow patterns.
[lp_cad] illustrates the lower core region, comprising a lower vessel head with anti-swirl vanes and a drain line attachment. When the salt entered the lower plenum from the downcomer annulus, it retained a tangential component to its flow. Without correction, this would have caused a significant pressure gradient in the lower head, leading to an uneven distribution of flow throughout the core. To address this issue, anti-swirl vanes were introduced to the lower vessel head. These vanes consisted of 48 plates, starting approximately 2 inches up in the core wall cooling annulus and extending radially into the lower head for about 38% of the radial distance to the core centerline.
More detailed geometric information can be found in the ORNL report by [!cite](Kedl1970).

!media msr/msre/lp_cfd/lp_cad.png
       style=width:60%
       id=lp_cad
       caption=Geometric model of MSRE lower plenum: (a) the bottom view with MSRE lower head surface hidden to show internal structures such as anti-swirl fans, support grid, etc.; (b) the top view to show the annulus inlet from downcomer and outlet channels into the MSRE core region; (c) a slice view through MSRE lower plenum.

The discretization and numerical models used by the CFD flow solver Nek5000/RS can be found on [MSFR CFD documentation webpage](https://mooseframework.inl.gov/virtual_test_bed/msr/msfr/nek5000_cfd_model.html).

## CFD Case Setups

### Model creation and meshing style=font-size:125%

A geometric model of the MSRE full core was obtained through the collaboration with Copenhagen Atomics [!citep](Stubsgaard2023). As shown in [lp_cad], the lower plenum portion is taken out from the full core model and prepared for the meshing process. A computational mesh consisting of tetrahedral and wedge cells is first created using 3rd party meshing software, ANSYS Mesh. Due to the presence of numerous small features within the original CAD model, several adjustments were made to facilitate practical mesh generation. This involved removing minor structures, such as the narrow gaps between mounting rods and the horizontal plates to which the rods are connected. Since the nekRS spectral element code requires a pure hexahedral mesh for calculations, an additional step was necessary to convert the initial mesh, created in Exodus format by ANSYS Mesh, into the nekRS-supported re2 format.

To maintain the accuracy of geometric features, the latest quadratic tet-to-hex converter was employed, improving upon the previous linear tet-to-hex converter and enhancing the resolution of surface curvature, particularly along circular boundaries. It's important to note that, due to technical challenges associated with implementing a boundary layer mesh, the computational grid shown in [lp_mesh] does not feature a more refined mesh near the wall surfaces. This was a deliberate compromise to maintain reasonable mesh quality and cell count. While this choice may impact simulation accuracy with respect to capturing near-wall flow physics, it is deemed justifiable, given that the primary objective is to analyze velocity distribution in the lower plenum outlet channels. Additionally, it's expected that the velocity gradient will be relatively modest on most of the lower plenum walls. The resulting mesh comprises 23.6 million cells, and with a polynomial order of 3, the total number of unique grid points amounts to approximately 664 million in actual nekRS calculations.

!media msr/msre/lp_cfd/lp_mesh.png
       style=width:60%
       id=lp_mesh
       caption=Overview and detailed views of the computational mesh for MSRE lower plenum.

For the MSRE lower plenum CFD simulations, the choice of salt composition is Salt C (LiF-BeF4-ZrF4-UF4) as reported by [!cite](Beall1964). [fuel_salt_properties] provides the relevant material properties for this fuel salt. With an anticipated volume flow rate of 1200 gallons per minute (gpm) for the MSRE system, we can expect the average velocity of the salt as it enters the lower plenum from the annulus downcomer to be approximately 0.6553 m/s. This results in an estimated Reynolds number of approximately 4321.57, indicating that the flow is in a transitional state between laminar and turbulent regimes. Given the larger flow areas in the lower plenum, the local Reynolds number may be even lower within that region. Consequently, it has been decided to employ a LES approach instead of utilizing RANS modeling techniques.

!table id=fuel_salt_properties caption=MSRE fuel salt properties and lower plenum flow conditions.
|   |   | Unit  | LiF-BeF$_4$-ZrF$_4$-UF$_4$  |
| :- | :- | :- | :- |
| Salt density | $\rho$ | $kg/m^3$  | $2146.47$ |
| Salt dynamic viscosity | $\mu$ | $Pa\bullet s$ | $0.0083$ |
| Salt kinematic viscosity | $\nu$ | $m^2/s$ | $3.85 \times 10^{-6}$ |
| Downcomer annulus thickness | $D_{dc}$ | $m$ | $0.0254$ |
| Mean salt velocity | $U_{salt}$ | $m/s$ | $0.6553$ |
| Reynolds number at downcomer | $Re$ | $-$ | $4321.57$ |

### Diving into nekRS case files style=font-size:125%

The MSRE lower plenum case was tested on Aurora with nekRS v26.1.1. For general setup instructions, see the [nekRS tutorial](https://nekrs.readthedocs.io/en/latest/index.html).

Retrieve the mesh archives with Git LFS and unpack them as described in the case README. The file +msre.re2+ contains grid coordinates and sideset IDs, and +msre.co2+ contains mesh connectivity.

The four main input files control the simulation.

- +msre.udf+ collects time-averaged statistics and writes them at checkpoints.
- +msre.oudf+ defines the inlet velocity and outlet pressure conditions.
- +msre.usr+ contains the Nek5000 routines that initialize the flow, prepare the mesh, and check the CFL number.
- +msre.par+ sets the fluid properties, time step, and checkpoint interval.

By default, +useric+ in +msre.usr+ initializes the fluid at rest. To start from the original checkpoint, supply +msre.run10+ separately and uncomment +startFrom+ in +msre.par+. This option resets the simulation time to zero.

There are also supportive scripts in the case folder. +linearize_bad_elements.f+ and +BAD_ELEMENTS+ are used to fix the mesh cells that potentially have negative Jacobian values from the quadratic tet-to-hex conversion.

Now let's first explore the key case file +msre.usr+. The sideset ids contained in the mesh file are  translated into nekRS boundary condition information in +usrdat2+ block.
It is preferred to conduct nekRS CFD simulations in a non-dimensional manner. Thus, we also did the geometry rescaling here such that the reference length, which is the downcomer annulus thickness, is 1.0.

!listing msr/msre/lp_cfd/msre.usr start=subroutine usrdat2() end=subroutine usrdat3 include-end=False

The fixes to the possible negative Jacobian errors in mesh file is called in +usrdat+

!listing msr/msre/lp_cfd/msre.usr start=subroutine usrdat end=subroutine usrdat2() include-end=False

The intended LES simulations can be readily configured in the simulation input file +msre.par+ using the code snippet below. For more information on Nek5000/nekRS LES filtering, interested readers are referred to [Nek5000 tutorial](https://nek5000.github.io/NekDoc/problem_setup/filter.html).

```language=bash
regularization = hpfrt + nModes=1 + scalingCoeff=10
advectionSubCyclingSteps = 2

```

The simulation uses Operator-Integration-Factor Splitting (OIFS) to relax the CFL restriction imposed by small mesh cells. The time step starts at $2.0 \times 10^{-5}$ and adapts to target a CFL number of 3.

```language=bash
dt = targetCFL=3 + initial=2e-5

```

The +udfDirichlet+ function sets a uniform downward velocity at the downcomer inlet and applies a pressure condition to stabilize backflow at the outlets.

!listing msr/msre/lp_cfd/msre.oudf language=cpp

The +nrs_t::tavg+ object accumulates statistics after each converged time step. The default checkpoint interval is 2.0 nondimensional time units.

!listing msr/msre/lp_cfd/msre.udf start=void UDF_Setup language=cpp

## Results

[lp_vel01] provides an instantaneous snapshot of the velocity distribution in the lower plenum. The flow of molten salt into the lower plenum occurs through an annulus downcomer in the peripheral region. Upon entry, the salt comes into contact with anti-swirl fans that are installed on the MSRE lower head. These 48 fans are designed to effectively eliminate most of the circumferential velocity components that develop in the downcomer. It's important to note that in the bulk region of the lower plenum, the velocity magnitude is quite low. This suggests that using a Reynolds-Averaged Navier-Stokes (RANS) model may not be necessary for modeling this flow behavior. Above the anti-swirl fans, there is the main support grid, which bears the weight of the MSRE core. Some flow recirculations are observed as the salt flows past the bottom tips of the support grid. Moving further above the main support grid, there are two layers of horizontal plates that serve to secure the graphite stringers in place. These plates often have small gaps, which further restrict the lateral movement of the molten salt. Due to the presence of anti-swirl fans and other structures in the lower plenum, the circumferential fluid motion is completely eliminated by the time the salt reaches the outlet channels. Regarding the vertical velocity component, it's noteworthy that the central region experiences the highest upward flow.

!media msr/msre/lp_cfd/lp_vel_view01.png
       style=width:60%
       id=lp_vel01
       caption=Instantaneous velocity distribution in MSRE lower plenum.

For a more detailed insight into the radial distribution of upward flow from the MSRE lower plenum, [lp_vel02] provides a clearer perspective. As the molten salt enters the lower plenum through the peripheral annulus inlet, it carries a higher magnitude of velocity. [lp_vel02] also offers a distinct view of the main support grid. In this context, a high-velocity area is discernible in the central region, while a relatively lower-velocity area is evident in the middle section. To provide a more quantitative description of this radial distribution of upward flow as the salt reaches the outlet channels, additional post-processing has been performed on the time averaged data.

!media msr/msre/lp_cfd/lp_vel_view02.png
       style=width:60%
       id=lp_vel02
       caption=Radial distribution of instantaneous velocity in MSRE lower plenum.

Additional nekRS simulations were conducted to gather time-averaged flow data within the MSRE lower plenum. The complete MSRE core possesses a diameter of 28 inches, and to organize the flow channels effectively, they have been categorized into five groups based on their radial positions: 0-5, 5-10, 10-15, 15-20, and 20-28 inches, as depicted in [lp_grps]. To calculate group-averaged outlet velocities for each of these groups, a post-processing algorithm for surface averaging was developed within nekRS. These velocities are subsequently normalized using the mean vertical velocity across all outlet channels. The resulting quantitative outlet channel profiles are presented in [lp_vels]. Notably, the central group, referred to as Group 1, exhibits the highest averaged velocity, surpassing the mean outlet velocity by 58%. In contrast, the middle section, comprising groups 2, 3, and 4, exhibits velocities approximately 10% lower than the mean value. The averaged velocity then increases again in the outermost peripheral group. This velocity profile data plays a crucial role in defining more accurate inlet boundary conditions for subsequent multiphysics simulations within the MSRE core region.

!media msr/msre/lp_cfd/lp_radial_groups.png
       style=width:40%
       id=lp_grps
       caption=Grouping of the outlet channels based on radial locations.

!media msr/msre/lp_cfd/lp_radial_vel.png
       style=width:60%
       id=lp_vels
       caption=Group averaged velocities into the MSRE core region.
