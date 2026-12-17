# HTR-10 Griffin Model and Results

!tag name=HTR-10 Griffin Neutronics Model
     description=HTR-10 core neutronics eigenvalue simulation
     image=https://mooseframework.inl.gov/virtual_test_bed/media/htr10/htr-10-with-vessel.png
     pairs=reactor_type:HTGR
           reactor:HTR-10
           geometry:core
           simulation_type:neutronics
           transient:steady_state
           V_and_V:verification
           codes_used:Griffin
           computing_needs:Workstation
           fiscal_year:2021
           sponsor:NRC
           institution:INL

!vtb_model_summary
  contributor_names=Javier Ortensi
  contact_names=Joshua Hanophy
  contact_emails=joshua.hanophy@inl.gov
  github_url=https://github.com/idaholab/virtual_test_bed/tree/main/htgr/htr10

!vtb_model_nav
    [Model](htr10/griffin_htr10_model.md)
    [Results](htr10/griffin_htr10_results.md)
