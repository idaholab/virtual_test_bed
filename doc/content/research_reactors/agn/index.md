# Aerojet General Nucleonics 201 (AGN-201) Research Reactor Mesh

!tag name=AGN-201 Model
     description=3D mesh of the AGN-201 generated using the MOOSE Reactor module
     image=https://mooseframework.inl.gov/virtual_test_bed/media/research_reactors/agn_meshes/extrude.png
     pairs=reactor_type:research_reactor
           reactor:AGN-201
           geometry:core
           codes_used:MOOSE_Reactor
           computing_needs:Workstation
           input_features:reactor_meshing
           fiscal_year:2024
           sponsor:NNSA
           institution:INL
           simulation_type:mesh-only

!vtb_model_summary github_url=https://github.com/idaholab/virtual_test_bed/tree/main/research_reactors/agn
                   contributor_names=Olin Calvin;Kylee Swanson
                   contributor_emails=Olin.Calvin@inl.gov;-
                   contributor_roles=Mesh Creation;Documentation

!vtb_model_nav
    [AGN-201 Model Reactor Description](agn/agn_reactor_description.md)
    [AGN-201 Model Mesh](agn/agn_mesh.md)
