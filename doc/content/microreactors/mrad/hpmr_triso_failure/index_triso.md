# MRAD HPMR TRISO Failure Model

!tag name=MRAD Micro-Reactor Multiphysics TRISO Failure model
     description=A core multiphysics model with steady state and TRISO failures.
     image=https://mooseframework.inl.gov/virtual_test_bed/media/mrad/hpmr_mesh_proc.png
     pairs=reactor_type:microreactor
                       reactor:HPMR
                       geometry:core;TRISO
                       simulation_type:multiphysics
                       input_features:multiapps;reactor_meshing
                       transient:steady_state
                       codes_used:BlueCrab;Griffin;BISON;Sockeye
                       computing_needs:Workstation
                       fiscal_year:2024;2025
                       sponsor:NEAMS
                       institution:ANL

!vtb_model_summary
  contributor_names=Soon Lee
  contributor_emails=soon.lee@anl.gov
  github_url=https://github.com/idaholab/virtual_test_bed/tree/main/microreactors/mrad/triso_failure
  acknowledgment=This HP-MR model was built upon earlier work performed under ARPA-E MEITNER project and reported in the journal paper [!citep](matthews2021coupled), and some parts of the inputs are coming from these original models. The TRISO failure analysis BISON input files were adapted from inputs available in the BISON repository and reported in [!citep](bison_triso_model).

!vtb_model_nav
    [Problem Description](mrad/hpmr_triso_failure/problem_description.md)
    [Models](mrad/hpmr_triso_failure/problem_models.md)
    [Results](mrad/hpmr_triso_failure/problem_results.md)
