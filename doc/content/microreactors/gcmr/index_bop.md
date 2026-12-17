# GCMR Balance of Plant

!tag name=Gas-Cooled Microreactor Balance of Plant
     description=Startup and load follow transient simulation of the GCMR balance of plant coupled with core multiphysics
     image=https://mooseframework.inl.gov/virtual_test_bed/media/gcmr/balance_of_plant/system_diagram.png
     pairs=reactor_type:microreactor
                       reactor:GCMR
                       geometry:plant
                       simulation_type:multiphysics
                       codes_used:BlueCrab;Griffin;MOOSE_ThermalHydraulics
                       input_features:control_logic
                       transient:startup;load_follow
                       open_source:partially
                       computing_needs:Workstation
                       fiscal_year:2023
                       institution:INL
                       sponsor:NRIC

!vtb_model_summary
  contributor_names=Lise Charlot;Joshua Hansel
  contributor_emails=lcharlot@sawtoothsim.com;joshua.hansel@inl.gov
  github_url=https://github.com/idaholab/virtual_test_bed/tree/main/microreactors/gcmr/balance_of_plant

!vtb_model_nav
    [System Description](gcmr/BOP_system_description.md)
    [Model Description](gcmr/BOP_model_description.md)
    [Results](gcmr/BOP_results.md)
