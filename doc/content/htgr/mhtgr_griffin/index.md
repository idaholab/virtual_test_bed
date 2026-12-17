# Griffin MHTGR Benchmark Model, Model Inputs, and Results

!tag name=MHTGR Griffin Benchmark
     description=Neutronics benchmark of the MHTGR using one-sixth assembly homogenization and 26-group diffusion
     image=https://mooseframework.inl.gov/virtual_test_bed/media/mhtgr/radial_core_layout.png
     pairs=reactor_type:HTGR
                       reactor:MHTGR
                       geometry:core
                       simulation_type:neutronics
                       transient:steady_state
                       V_and_V:verification
                       codes_used:Griffin
                       computing_needs:Workstation
                       fiscal_year:2023
                       institution:INL
                       sponsor:ART

!vtb_model_summary
  contributor_names=Javier Ortensi
  contact_names=Olin Calvin
  contact_emails=olin.calvin@inl.gov
  github_url=https://github.com/idaholab/virtual_test_bed/tree/main/htgr/mhtgr/mhtgr_griffin

!vtb_model_nav
    [Benchmark Model](mhtgr_griffin/mhtgr350_model.md)
    [Model Inputs](mhtgr_griffin/mhtgr350_model_inputs.md)
    [Results](mhtgr_griffin/mhtgr350_results.md)
