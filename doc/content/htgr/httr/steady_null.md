# HTTR Steady and Null Transient Models

!tag name=High Temperature Engineering Test Reactor Steady State Model
     description=This model of the HTTR core solves neutronics, heat conduction and thermal-hydraulics to perform a null-transient simulation, preliminary to transient analysis
     image=https://mooseframework.inl.gov/virtual_test_bed/media/htgr/httr/CoreLayout.png
     pairs=reactor_type:HTGR
           reactor:HTTR
           geometry:core
           V_and_V:demonstration
           simulation_type:multiphysics
           input_features:multiapps
           transient:steady_state;null
           codes_used:Sabertooth;Griffin;MOOSE_HeatTransfer;RELAP-7
           computing_needs:Workstation
           fiscal_year:2023

!vtb_model_summary
  contact_names=Joshua Hanophy
  contact_emails=joshua.hanophy@inl.gov
  contributor_names=Vincent Laboure;Javier Ortensi;Kylee Swanson
  contributor_emails=-;-;-
  contributor_roles=Model development;Model development;Documentation
  github_url=https://github.com/idaholab/virtual_test_bed/tree/main/htgr/httr
  citation=laboure2023httr;osti_1893099

!vtb_model_nav
    [Steady-State Model Description](httr/httr_steady_state_model_description.md)
    [Null-Transient Model Description](httr/httr_null_transient_model_description.md)
    [Results](httr/httr_model_results.md)
