# Multiphysics RZ Model of MSRE

!tag name=MSRE Griffin-Pronghorn Steady State Model
     description=Multiphysics steady-state model of the MSRE core using 2D RZ geometry with Griffin for neutronics and Pronghorn for fluid dynamics.
     image=https://mooseframework.inl.gov/virtual_test_bed/media/msr/msre/MSRE_pgh_fields.png
     pairs=reactor_type:MSR
           reactor:MSRE
           geometry:core
           simulation_type:multiphysics
           transient:steady_state
           input_features:multiapps
           V_and_V:demonstration
           codes_used:BlueCrab;Griffin;Pronghorn
           computing_needs:Workstation
           fiscal_year:2023
           institution:INL
           sponsor:NEAMS;NRIC

!vtb_model_summary github_url=https://github.com/idaholab/virtual_test_bed/tree/main/msr/msre/multiphysics_core_model
                   contributor_names=Mauricio Tano;Andres Fierro;Samuel Walker
                   contributor_emails=mauricio.tanoretamales@inl.gov;-;-
                   contributor_roles=-;Documentation;Documentation

!vtb_model_nav
    [Model](msre/multiphysics_rz_model/msre_multiphysics_core_model.md)
    [Results](msre/multiphysics_rz_model/msre_multiphysics_results.md)
