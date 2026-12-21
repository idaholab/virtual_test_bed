# Generic fluoride-cooled high-temperature reactor (gFHR)

!tag name=gFHR Griffin-Pronghorn Steady State Model
     description=Multiphysics simulation of the generic FHR core, with 2D-cylindrical neutronics, thermal hydraulics, and distributed pebble heat transfer simulations
     image=https://mooseframework.inl.gov/virtual_test_bed/media/gFHR/gFHR_neutronics_mesh.png
     pairs=reactor_type:PB-FHR
           reactor:gFHR
           geometry:core
           simulation_type:multiphysics
           transient:steady_state
           V_and_V:demonstration
           input_features:multiapps;physics_syntax
           codes_used:BlueCrab;Griffin;Pronghorn
           computing_needs:Workstation
           sponsor:NRC
           institution:INL
           fiscal_year:2024

!vtb_model_summary github_url=https://github.com/idaholab/virtual_test_bed/tree/main/pbfhr/gFHR/steady_state
                   contributor_names=Mustafa Jaradat;Samuel Walker
                   contributor_emails=Mustafa.Jaradat@inl.gov;samuel.walker@inl.gov
                   contributor_roles=Documentation;Documentation
                   acknowledgment=This work was sponsored by Dr. Steve Bajorek (NRC).

!vtb_model_nav
    [Description of the reactor](g_fhr/reactor_description.md)
    [Griffin steady state neutronics model](g_fhr/griffin.md)
    [Pronghorn steady state thermal hydraulics model](g_fhr/pronghorn.md)
    [Pebble - Triso steady state heat conduction model](g_fhr/pebble_triso.md)
    [Griffin-Pronghorn Results](g_fhr/griffin_pgh_results.md)
