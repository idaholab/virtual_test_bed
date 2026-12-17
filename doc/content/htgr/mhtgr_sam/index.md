# SAM MHTGR Model and Results

!tag name=MHTGR SAM Model
     description=Simulation of the MHTGR primary loop during steady-state operation
     image=https://mooseframework.inl.gov/virtual_test_bed/media/mhtgr/mhtgr_sam_model.png
     pairs=reactor_type:HTGR
                       reactor:MHTGR
                       geometry:primary_loop
                       simulation_type:balance_of_plant
                       input_features:checkpoint_restart
                       V_and_V:demonstration
                       codes_used:SAM
                       computing_needs:Workstation
                       fiscal_year:2022
                       sponsor:NEAMS
                       institution:ANL

!vtb_model_summary
  contributor_names=Thanh Hua
  contributor_emails=hua@anl.gov
  github_url=https://github.com/idaholab/virtual_test_bed/tree/main/htgr/mhtgr/mhtgr_sam

!vtb_model_nav
    [Model](mhtgr_sam/sam_mhtgr_model.md)
    [Results](mhtgr_sam/sam_mhtgr_results.md)
