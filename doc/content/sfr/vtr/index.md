# VTR Core Model and Results

!tag name=Versatile Test Reactor Core model
     description=Coupled multiphysics model of the VTR  core using homogenized diffusion neutronics, a homogenized support plate thermal expansion model and distributed thermal-hydraulics channels
     image=https://mooseframework.inl.gov/virtual_test_bed/media/vtr/vtr_core.png
     pairs=reactor_type:SFR
           reactor:VTR
           geometry:core
           simulation_type:multiphysics
           transient:steady_state
           V_and_V:verification
           codes_used:BlueCrab;Griffin;BISON;SAM
           computing_needs:Workstation
           input_features:multiapps
           fiscal_year:2022
           institution:INL
           sponsor:VTR

!vtb_model_summary github_url=https://github.com/idaholab/virtual_test_bed/tree/main/sfr/vtr
                   contributor_names=Nicolas Martin;Thomas Folk
                   contributor_emails=nicolas.martin@inl.gov;-
                   contributor_roles=-;Model import
                   acknowledgment=This model is adapted from [!citep](vtr_martin).

!vtb_model_nav
    [VTR Model Description](vtr/vtr_model.md)
    [VTR Model Inputs](vtr/vtr_model_inputs.md)
    [VTR Results](vtr/vtr_results.md)
