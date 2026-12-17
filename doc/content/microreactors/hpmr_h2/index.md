# Heat Pipe Microreactor with Hydrogen Redistribution (HPMR-H$_2$)

!tag name=HPMR Steady State Model with moderator hydrogen redistribution
     description=Heat Pipe Microreactor core multiphysics model with neutronics, thermal physics and hydrogen redistribution
     image=https://mooseframework.inl.gov/virtual_test_bed/media/hpmr_h2/hpmr_h2_geometry.jpeg
     pairs=reactor_type:microreactor
           reactor:HPMR_H2
           geometry:core
           simulation_type:multiphysics
           V_and_V:demonstration
           input_features:multiapps;reactor_meshing
           codes_used:DireWolf;Griffin;BISON;Sockeye
           computing_needs:HPC
           fiscal_year:2024
           institution:INL
           sponsor:INL-LDRD

!vtb_model_summary
  contributor_names=Stefano Terlizzi;Mustafa Jaradat
  contributor_emails=sbt5572@psu.edu;Mustafa.Jaradat@inl.gov
  github_url=https://github.com/idaholab/virtual_test_bed/tree/main/microreactors/hpmr_h2
  vv_summary=Verified Griffin neutronics against Serpent for a fixed temperature profile, in the [neutronics verification](hpmr_h2/hpmr_h2_results.md)

!vtb_model_nav
    [Reactor Description](hpmr_h2/hpmr_h2_description.md)
    [Multiphysics Model](hpmr_h2/hpmr_h2_model.md)
    [Multiphysics Results](hpmr_h2/hpmr_h2_results.md)
