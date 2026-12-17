# 2D gHPMR Reactor Mesh

!tag name=gHPMR Model
     description=2D mesh of a generic heat pipe microreactor
     image=https://mooseframework.inl.gov/virtual_test_bed/media/gHPMR/final_core.png
     pairs=reactor_type:microreactor
            reactor:gHPMR
            geometry:core
            codes_used:MOOSE_Reactor
            computing_needs:Workstation
            input_features:reactor_meshing
            fiscal_year:2024
            sponsor:NEAMS
            institution:INL;ANL
            simulation_type:mesh-only

!vtb_model_summary
  contributor_names=Olin Calvin;Kylee Swanson
  contributor_emails=olin.calvin@inl.gov;-
  contributor_roles=Model development;Documentation
  github_url=https://github.com/idaholab/virtual_test_bed/tree/main/microreactors/gHPMR

!vtb_model_nav
    [Reactor Description](gHPMR/gHPMR_reactor_description.md)
    [Mesh](gHPMR/gHPMR_mesh.md)
