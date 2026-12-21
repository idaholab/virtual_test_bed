# CAD-based Workflow for Multiphysics modeling of a simplified tokamak model

*Documentation link: [CAD Multiphysics example workflow](https://salamander.inl.gov/verification_validation_examples/cad_workflow/cad_workflow.html)*

!tag name=Divertor Monoblock
     image=https://mooseframework.inl.gov/virtual_test_bed/media/fusion/mcf/salamander_external/temp_coupl.png
     description=CAD-based Workflow for Multiphysics of a simplified tokamak model
     pairs=reactor_type:fusion_MCF
            simulation_type:multiphysics
            geometry:simplified_tokamak
            transient:steady_state
            V_and_V:demonstration
            codes_used:Salamander;OpenMC
            open_source:fully
            computing_needs:Workstation
            fiscal_year:2024
            sponsor:LDRD
            institution:INL

!vtb_model_summary github_url=https://github.com/idaholab/salamander/tree/main/test/tests/neutronics/cad_workflow
                   contributor_names=Mahmoud Eltawila;Pierre-Clement Simon
                   contributor_emails=tawila@illinois.edu;pierreclement.simon@inl.gov

This model and its documentation is externally hosted on the [Salamander repository](https://salamander.inl.gov/index.html). It is maintained
similarly as models on the Virtual Test Bed.
