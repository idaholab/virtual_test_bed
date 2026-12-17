# MRAD HPMR Legacy Multiphysics Model

!tag name=MRAD HPMR Legacy Multiphysics model
     description=A legacy steady-state thermal multiphysics model of the heat-pipe microreactor core, coupling BISON and Sockeye
     image=https://mooseframework.inl.gov/virtual_test_bed/media/mrad/legacy/mrad_results/mrad_3d.png
     pairs=reactor_type:microreactor
           reactor:HPMR
           geometry:core
           simulation_type:multiphysics
           input_features:multiapps
           transient:steady_state
           codes_used:BISON;Sockeye
           computing_needs:Workstation
           fiscal_year:2023
           sponsor:NEAMS
           institution:ANL

!vtb_model_summary
  contributor_names=Nicolas Stauff
  contributor_emails=nstauff@anl.gov
  github_url=https://github.com/idaholab/virtual_test_bed/tree/main/microreactors/mrad/legacy

!vtb_model_nav
    [Model Description](mrad/legacy_multiphysics/model.md)
    [Results](mrad/legacy_multiphysics/results.md)
