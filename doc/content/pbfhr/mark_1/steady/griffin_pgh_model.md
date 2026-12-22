# FHR Steady-State Model

!tag name=FHR Core Steady-State Model
       description=Steady state multiphysics model of the Mk1-FHR using Griffin and Pronghorn in 2D-RZ geometry
       image=https://mooseframework.inl.gov/virtual_test_bed/media/pbfhr/steady/thermal_flux.png
       pairs=reactor_type:PB-FHR
                       reactor:Mk1-FHR
                       geometry:core
                       simulation_type:multiphysics
                       input_features:multiapps
                       transient:steady_state
                       V_and_V:demonstration
                       codes_used:BlueCrab;Griffin;Pronghorn
                       computing_needs:Workstation
                       fiscal_year:2020
                       sponsor:NRIC
                       institution:INL

!vtb_model_summary github_url=https://github.com/idaholab/virtual_test_bed/tree/main/pbfhr/mark1/steady
                   contributor_names=Guillaume Giudicelli;Mustafa Jaradat;Samuel Walker
                   contributor_emails=guillaume.giudicelli@inl.gov;Mustafa.Jaradat@inl.gov;samuel.walker@inl.gov
                   contributor_roles=Model development;Documentation;Documentation
                   acknowledgment=The pebble model work was sponsored by Dr. Steve Bajorek (NRC).

These input files may be used to perform a coupled multiphysics steady state simulation of the
Mk1-FHR. Each physics is solved by the relevant MOOSE application: the [neutronics](steady/griffin.md) by Griffin, the
[thermal hydraulics](steady/pronghorn.md) by Pronghorn and the [fuel performance](steady/pebble.md) by the combined usage of Pronghorn and the MOOSE heat conduction module. A
combined application, Direwolf (all users) or BlueCRAB (NRC only), is currently necessary to run the multiphysics coupled problem.

The physics coupling is performed using the MultiApp system. In MOOSE vocabulary, the neutronics application is
the main application, the thermal hydraulics and heat conduction are sub-apps. The coupling scheme is
shown in Figure 1. Applications are run successively with Picard fixed-point iterations to converge
the multiphysics problem. They are said to be tightly coupled, as opposed to loose coupling if the scheme was not
iterated, and fully-coupled if a single calculation/matrix was used to solve the multiphysics problem.

!media media/pbfhr/coupling_scheme_current.png
       style=width:70%;margin-left:15%
       caption=Figure 1: Current multiphysics computation scheme for the Mk1-FHR model steady state model

!alert note
To request access to Direwolf, Pronghorn or Griffin, please submit a request on the
[INL modeling and software website](https://inl.gov/ncrc/).

!vtb_model_nav
    [Griffin Model](steady/griffin.md)
    [Pronghorn Model](steady/pronghorn.md)
    [Pebble Heat Conduction Model](steady/pebble.md)
    [TRISO Heat Conduction Model](steady/triso.md)
    [Griffin-Pronghorn Results](steady/griffin_pgh_results.md)
