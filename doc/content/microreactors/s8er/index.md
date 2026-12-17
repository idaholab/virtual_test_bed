# SNAP 8 Experimental Reactor (S8ER)

!tag name=SNAP 8 Experimental Reactor Multiphysics model
     description=Core steady-state multipysics model of the SNAP8 experimental reactor
     image=https://mooseframework.inl.gov/virtual_test_bed/media/s8er/SNAP8ER_C3_2D_NODRUMS_WET_3_4.i_geom1.png
     pairs=reactor_type:microreactor
           reactor:SNAP-8
           geometry:core
           input_features:multiapps
           simulation_type:multiphysics
           transient:steady_state
           V_and_V:demonstration
           codes_used:Griffin;BISON;Serpent_2
           computing_needs:Workstation
           fiscal_year:2023
           sponsor:NRIC;NEUP
           institution:INL

!vtb_model_summary
  contributor_names=Isaac Naupa;Stefano Terlizzi
  contributor_emails=iaguirre6@gatech.edu;sbt5572@psu.edu
  github_url=https://github.com/idaholab/virtual_test_bed/tree/main/microreactors/s8er
  citation=s8er_garcia2022;s8er_naupa2022

!vtb_model_nav
    [Reactor Description](s8er/s8er_reactor_description.md)
    [Multiphysics Model](s8er/s8er_multiphysics_model.md)
    [Multiphysics Results](s8er/s8er_multiphysics_results.md)
