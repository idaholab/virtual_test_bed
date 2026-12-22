# Southwest Experimental Fast Oxide Reactor (SEFOR) Numerical Models

!tag name=Southwest Experimental Fast Oxide Reactor (SEFOR)
     description=Simulation of SEFOR core I-E and core I-I isothermal experiments using the NEAMS tools
     image=https://mooseframework.inl.gov/virtual_test_bed/media/sefor/Core_IE_mesh_model.png
     pairs=reactor_type:SFR
           reactor:SEFOR
           geometry:core
           simulation_type:neutronics
           input_features:reactor_meshing;cross_section_generation
           transient:steady_state
           V_and_V:verification
           codes_used:MOOSE_Reactor;Griffin;Shift;MCC3
           computing_needs:HPC
           fiscal_year:2025
           sponsor:NEAMS
           institution:ORNL;ANL

!vtb_model_summary github_url=https://github.com/idaholab/virtual_test_bed/tree/main/sfr/sefor
                   contributor_names=Donny Hartanto;Yan Cao;Eva Davidson;Emily Shemon
                   contributor_emails=hartantod@ornl.gov;ycao@anl.gov;davidsonee@ornl.gov;eshemon@anl.gov

!vtb_model_nav
    [Model Description](sefor/Model_description.md)
    [Shift Reference Models](sefor/index_Shift.md)
    [Cross Section Generations](sefor/index_xs.md)
    [Mesh Generations](sefor/index_mesh.md)
    [Griffin Models](sefor/index_griffin.md)
    [SEFOR Tests](sefor/index_sefor_tests.md)
