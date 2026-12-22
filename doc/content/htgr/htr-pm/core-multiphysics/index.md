# HTR-PM Multiphysics Model

!tag name=HTR-PM Core multiphysics
     description=Steady state and transient core model
     image=https://mooseframework.inl.gov/virtual_test_bed/media/htrpm_coremultiphysics/solid-temperature-dist.png
     pairs=reactor_type:HTGR
           reactor:HTR_PM
           geometry:core
           simulation_type:thermal_hydraulics;neutronics
           transient:steady_state;DLOFC
           codes_used:Pronghorn;Griffin
           input_features:multiapps
           V_and_V:verification
           computing_needs:Workstation
           fiscal_year:2025
           sponsor:NRC
           institution:INL

!vtb_model_summary
  contributor_names=Mustafa Jaradat;Sebastian Schunert;Javier Ortensi
  contributor_emails=mustafa.jaradat@inl.gov;-;-
  contributor_roles=Neutronics model development, Multiphysics analysis;Conceptual development, Code development, Thermal fluids model development;Conceptual development, Cross sections, Principal investigator
  github_url=https://github.com/idaholab/virtual_test_bed/tree/main/htgr/htr-pm/core-multiphysics

!vtb_model_nav
    [Model Description](htr-pm/core-multiphysics/model-description.md)
    [Neutronics Model](htr-pm/core-multiphysics/neutronics-model.md)
    [Thermal Fluids Model](htr-pm/core-multiphysics/thermal-fluid-model.md)
    [DLOFC Transient](htr-pm/core-multiphysics/transient.md)
