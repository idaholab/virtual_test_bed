# Molten Salt Reactor Depletion

!tag name=MSR Depletion Model
     description=Spatial depletion of the molten fuel in a generic molten salt reactor with HALEU fuel
     image=https://mooseframework.inl.gov/virtual_test_bed/media/htgr/pulse/refcube.png
     pairs=reactor_type:MSR
           reactor:generic_MSR
           geometry:mini-core
           simulation_type:depletion
           V_and_V:verification
           codes_used:Griffin
           computing_needs:Workstation
           fiscal_year:2023
           sponsor:ART
           institution:INL

!vtb_model_summary github_url=https://github.com/idaholab/virtual_test_bed/tree/main/msr/generic_msr/depletion
                   contributor_names=Olin Calvin
                   contributor_emails=Olin.Calvin@inl.gov

!vtb_model_nav
    [Model](generic_msr/depletion/model.md)
    [Results](generic_msr/depletion/results.md)
