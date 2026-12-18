# MRAD HPMR Multiphysics Model

!tag name=MRAD HPMR Multiphysics model
     description=A core multiphysics model with steady state and three accidental transient simulations
     image=https://mooseframework.inl.gov/virtual_test_bed/media/mrad/hpmr_mesh_proc.png
     pairs=reactor_type:microreactor
           reactor:HPMR
           geometry:core
           simulation_type:multiphysics
           V_and_V:demonstration
           input_features:multiapps;reactor_meshing;mixed_restart
           transient:steady_state;overpower;load_follow;ULOC
           codes_used:BlueCrab;Griffin;BISON;Sockeye
           computing_needs:HPC
           fiscal_year:2023
           sponsor:NEAMS
           institution:ANL

!vtb_model_summary
  contributor_names=Nicolas Stauff;Yinbin Miao
  contributor_emails=nstauff@anl.gov;ymiao@anl.gov
  github_url=https://github.com/idaholab/virtual_test_bed/tree/main/microreactors/mrad
  acknowledgment=This HP-MR model was built upon earlier work performed under ARPA-E MEITNER project and reported in the journal paper [!citep](matthews2021coupled), and some parts of the inputs are coming from these original models.

!vtb_model_nav
    [K-HPMR Model](mrad/multiphysics/mrad_model.md)
    [K-HPMR Results](mrad/multiphysics/mrad_results.md)
    [Na-HPMR Model](mrad/multiphysics/mrad_na_hpmr_model.md)
    [Na-HPMR Results](mrad/multiphysics/mrad_na_hpmr_results.md)
