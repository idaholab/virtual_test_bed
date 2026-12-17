# Kilopower Reactor Using Stirling TechnologY (KRUSTY)

!tag name=Kilopower Reactor Using Stirling TechnologY (KRUSTY)
     description=Steady state multiphysics simulation of the core of the Kilopower Reactor Using Stirling TechnologY using NEAMS tools
     image=https://mooseframework.inl.gov/virtual_test_bed/media/KRUSTY/krusty_quarter_mesh.png
     pairs=reactor_type:microreactor
           reactor:KRUSTY
           geometry:core
           simulation_type:neutronics;multiphysics
           input_features:reactor_meshing;cross_section_generation;multiapps
           transient:steady_state
           V_and_V:demonstration
           codes_used:Griffin;BISON;BlueCrab
           computing_needs:Workstation
           fiscal_year:2024
           sponsor:NEAMS
           institution:ANL

!vtb_model_summary
  contributor_names=Yan Cao;Yinbin Miao;Kun Mo;Nicolas Stauff
  contributor_emails=ycao@anl.gov;ymiao@anl.gov;kunmo@anl.gov;nstauff@anl.gov
  github_url=https://github.com/idaholab/virtual_test_bed/tree/main/microreactors/KRUSTY
  vv_summary=Simplified MCNP6 model verified against the ICSBEP benchmark HEU-MET-FAST-101, and Serpent against MCNP6, in [the Monte Carlo model](Simplified_KRUSTY_Monte_Carlo_Model.md);
             Griffin k-eff, fuel Doppler reactivity and axial power density verified against Serpent reference results in [the neutronic results](Neutronic_Multiphysics_Steady_State_Results.md);
             Validated against the measured power of the KRUSTY warm critical experiments, for the [15 cent](Griffin-BISON_Multiphysics_15C_Reactivity_Insertion_Test.md) and [30 cent](Griffin-BISON_Multiphysics_30C_Reactivity_Insertion_Test.md) reactivity insertion tests
  acknowledgment=This VTB model was developed based on the International Criticality Safety Benchmark Evaluation Project (ICSBEP) benchmark model HEU-MET-FAST-101 [!citep](Smith2019) and has also referenced the prior multiphysics modeling work by B. Wilkerson, J. Galloway and C. Matthews.

!vtb_model_nav
    KRUSTY/Model_Description.md
    KRUSTY/Simplified_KRUSTY_Monte_Carlo_Model.md
    KRUSTY/Griffin-BISON_Multiphysics_Steady_State_Model.md
    KRUSTY/Neutronic_Multiphysics_Steady_State_Results.md
    KRUSTY/Griffin-BISON_Multiphysics_15C_Reactivity_Insertion_Test.md
    KRUSTY/Griffin-BISON_Multiphysics_30C_Reactivity_Insertion_Test.md
