# LEU Fuel Pulse Model and Results

!tag name=LEU Fuel Pulse
     description=Reactivity Insertion Transient in a simplified cubic reactor to demonstrate multiphysics coupling capabilities
     image=https://mooseframework.inl.gov/virtual_test_bed/media/htgr/pulse/refcube.png
     pairs=reactor_type:HTGR
           geometry:mini-core
           simulation_type:multiphysics
           transient:RIA
           V_and_V:demonstration
           codes_used:Griffin;MOOSE_HeatTransfer
           computing_needs:Workstation
           fiscal_year:2023
           sponsor:NRIC
           institution:INL

!vtb_model_summary
  contributor_names=Adam Zabriskie
  contributor_emails=adam.zabriskie@inl.gov
  github_url=https://github.com/idaholab/virtual_test_bed/tree/main/htgr/leu_pulse

!vtb_model_nav
    [Model](leu_pulse/treat_leu_model.md)
    [Results](leu_pulse/treat_leu_results.md)
