# 3D mesh of the mHTGR

!tag name=3D-MHTGR Mesh
     description=3D mesh of the mHTGR
     image=https://mooseframework.inl.gov/virtual_test_bed/media/htgr/mhtgr/3D_mesh/ring_boundary.png
     pairs=reactor_type:HTGR
            reactor:MHTGR
            geometry:core
            codes_used:MOOSE_Reactor
            computing_needs:Workstation
            input_features:reactor_meshing
            fiscal_year:2024
            sponsor:NEAMS
            institution:INL
            simulation_type:mesh-only

!vtb_model_summary
  contributor_names=Olin Calvin;Kylee Swanson
  contributor_emails=olin.calvin@inl.gov;-
  contributor_roles=Model development;Documentation
  github_url=https://github.com/idaholab/virtual_test_bed/tree/main/htgr/mhtgr/3D_mesh

!vtb_model_nav
    [Reactor Description](3D_MHTGR/3D_mhtgr_reactor_description.md)
    [Mesh](3D_MHTGR/3D_mhtgr_mesh.md)
