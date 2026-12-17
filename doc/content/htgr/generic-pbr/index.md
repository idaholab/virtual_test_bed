# SAM Generic PBR Model and Results

!tag name=SAM Generic PBR Model
     description=Load follow simulation of a generic PBR core using SAM to solve thermal hydraulics and thermal conduction
     image=https://mooseframework.inl.gov/virtual_test_bed/media/generic-pbr/core-geometry.png
     pairs=reactor_type:HTGR
                       reactor:generic_PBR
                       geometry:core
                       simulation_type:multiphysics
                       transient:load_follow
                       input_features:checkpoint_restart
                       codes_used:SAM
                       V_and_V:verification
                       computing_needs:Workstation
                       fiscal_year:2021
                       sponsor:NEAMS
                       institution:ANL

!vtb_model_summary
  contributor_names=Zhiee Jhia Ooi
  contributor_emails=zooi@anl.gov
  github_url=https://github.com/idaholab/virtual_test_bed/tree/main/htgr/generic-pbr

!vtb_model_nav
    [Model](generic-pbr/generic-pbr_model.md)
    [Results](generic-pbr/generic-pbr_results.md)
