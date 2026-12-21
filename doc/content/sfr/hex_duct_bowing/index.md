# Hexagonal Duct IAEA Benchmarks

!tag name=Hexagonal Duct IAEA Benchmarks
    description=Thermomechanics simulation of a sodium fast reactor hexagonal assembly following IAEA VP benchmarks
    image=https://mooseframework.inl.gov/virtual_test_bed/media/hex_duct_bowing/vp3a_mesh.png
    pairs=reactor_type:SFR
          geometry:assembly_duct
          simulation_type:component_analysis;thermo_mechanics
          V_and_V:verification
          codes_used:MOOSE_Solid_Mechanics
          transient:steady_state
          computing_needs:Workstation
          open_source:fully
          fiscal_year:2022
          sponsor:NEAMS
          institution:ANL

!vtb_model_summary github_url=https://github.com/idaholab/virtual_test_bed/tree/main/sfr/hex_duct_bowing
                   contributor_names=Nick Wozniak
                   contributor_emails=nwozniak@anl.gov

!vtb_model_nav
    [Hexagonal Duct Bowing - Linear Thermal Gradient (IAEA VP1)](hex_duct_bowing/hex_duct_linear.md)
    [Symmetric Sector Bowing - Linear Thermal Gradient (IAEA VP3A)](hex_duct_bowing/iaea_vp3a_symmetric_sector.md)
