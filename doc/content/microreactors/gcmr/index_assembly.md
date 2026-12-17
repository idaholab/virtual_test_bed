# Gas-Cooled Microreactor Assembly

!tag name=Gas-Cooled Microreactor Assembly
     image=https://mooseframework.inl.gov/virtual_test_bed/media/gcmr/Fig_1.jpg
     pairs=reactor_type:microreactor
                       reactor:GCMR
                       geometry:assembly
                       simulation_type:neutronics;multiphysics
                       codes_used:BlueCrab;Griffin;SAM;BISON
                       input_features:multiapps
                       transient:steady_state;RIA;flow_blockage
                       computing_needs:HPC
                       fiscal_year:2023
                       institution:ANL
                       sponsor:NEAMS

!vtb_model_summary
  contributor_names=Ahmed Abdelhameed
  contact_names=Yinbin Miao;Nicolas Stauff
  contact_emails=ymiao@anl.gov;nstauff@anl.gov
  github_url=https://github.com/idaholab/virtual_test_bed/tree/main/microreactors/gcmr/assembly

!vtb_model_nav
    [Assembly Design](gcmr/GCMR_Assembly_Model_Description.md)
    [Multiphysics Models](gcmr/GCMR_Multiphysics_models.md)
    [Flow Blockage Transient](gcmr/GCMR_results_FlowBlockage.md)
    [Reactivity Insertion Accident](gcmr/GCMR_results_RIA.md)
