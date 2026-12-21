!tag name=Lotus Griffin-Pronghorn Steady State Model
     description=Multiphysics, neutronics and computational fluid dynamics, model of the primary molten fuel loop of a generic molten chloride reactor in the LOTUS test bed
     image=https://mooseframework.inl.gov/virtual_test_bed/media/msr/lotus/MCR_geometry.jpg
     pairs=reactor_type:MSR
           reactor:generic_MSR
           geometry:core
           simulation_type:multiphysics
           input_features:multiapps
           transient:steady_state
           V_and_V:demonstration
           codes_used:BlueCrab;Griffin;Pronghorn;MOOSE_NavierStokes
           open_source:partially
           computing_needs:HPC
           fiscal_year:2024
           institution:INL
           sponsor:NEAMS

!vtb_model_summary
  github_url=https://github.com/idaholab/virtual_test_bed/tree/main/msr/lotus/steady_state
  contributor_names=Mauricio Tano;Rodrigo de Oliveira;Samuel Walker
  contributor_emails=mauricio.tanoretamales@inl.gov;-;samuel.walker@inl.gov
  contributor_roles=-;Documentation;Documentation

!vtb_model_nav
  [Model](lotus/multiphysics/model.md)
  [Results](lotus/multiphysics/results.md)
