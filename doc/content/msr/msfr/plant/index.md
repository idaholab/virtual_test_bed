# Molten Salt Fast Reactor Coupled Model

!tag name=MSFR Steady-State Griffin-Pronghorn-SAM Coupling
     description=Multiphysics model of the Euratom EVOL MSFR using Griffin, Pronghorn and SAM for core neutronics, fluid dynamics and the balance of plant thermal hydraulics respectively
     image=https://mooseframework.inl.gov/virtual_test_bed/media/msr/msfr/plant/MSFR_coupling_domain_overlap.png
     pairs=reactor_type:MSR
           reactor:MSFR
           geometry:primary_loop
           simulation_type:multiphysics
           V_and_V:demonstration
           codes_used:BlueCrab;Griffin;Pronghorn;SAM
           input_features:multiapps
           transient:steady_state
           computing_needs:HPC
           fiscal_year:2023
           institution:INL
           sponsor:NEAMS;NRIC

!vtb_model_summary github_url=https://github.com/idaholab/virtual_test_bed/tree/main/msr/msfr/plant
                   contributor_names=Mauricio Tano;Jun Fang
                   contributor_emails=mauricio.tanoretamales@inl.gov;fangj@anl.gov

- [Description of the reactor](msfr/reactor_description.md)
- [Griffin-Pronghorn steady-state model](msfr/griffin_pgh_model.md)

!vtb_model_nav
    [Griffin-Pronghorn-SAM steady-state model](msfr/plant/steady_state_coupling.md)
    [Griffin-Pronghorn-SAM steady-state results](msfr/plant/griffin_pgh_SAM_steady_results.md)

