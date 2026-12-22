# Light-Water Reactor Pressure Vessel Probabilistic Fracture Mechanics Model

!tag name=Light-Water Reactor Pressure Vessel Probabilistic Fracture Mechanics Model
     description=Grizzly 3D Light-Water Reactor Pressure Vessel Probabilistic Fracture Mechanics Model
     image=https://mooseframework.inl.gov/virtual_test_bed/media/lwr/rpv_fracture/rpv_mesh.png
     pairs=reactor_type:LWR
                       geometry:RPV
                       simulation_type:component_analysis;thermo_mechanics
                       codes_used:Grizzly;MOOSE_StochasticTools
                       computing_needs:Workstation;HPC
                       open_source:partially
                       fiscal_year:2024;2025
                       institution:INL
                       sponsor:NEAMS;LWRS

!vtb_model_summary github_url=https://github.com/idaholab/virtual_test_bed/tree/main/lwr/rpv_fracture
                   contributor_names=Ben Spencer;Will Hoffman
                   contributor_emails=benjamin.spencer@inl.gov;-

!vtb_model_nav
    [3D Thermomechanical Model](rpv_fracture/rpv_thermomechanical_3d.md)
    [3D Probabilistic Fracture Model](rpv_fracture/rpv_pfm_3d.md)
