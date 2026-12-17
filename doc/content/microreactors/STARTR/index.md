# Sodium-cooled Thermal-spectrum Advanced Research Test Reactor (STARTR)

!tag name=Sodium-cooled Thermal-spectrum Advanced Research Test Reactor (STARTR)
     description=A starter sodium-cooled thermal reactor model based on MARVEL geometry
     image=https://mooseframework.inl.gov/virtual_test_bed/media/STARTR/MCNP_STARTR_xy_radial.png
     pairs=reactor_type:microreactor
           reactor:STARTR
           geometry:core
           simulation_type:neutronics
           transient:steady_state
           codes_used:OpenMC;MCNP
           open_source:fully
           computing_needs:Workstation
           fiscal_year:2025
           institution:INL
           sponsor:NRIC

!vtb_model_summary
  contributor_names=Travis Lange;Daniel Grammer
  contributor_emails=Travis.Lange@inl.gov;grammer_daniel@berkeley.edu
  github_url=https://github.com/idaholab/virtual_test_bed/tree/main/microreactors/STARTR

!vtb_model_nav
    [Model Description](STARTR/STARTR_Model_Description.md)
    [OpenMC Model](STARTR/OpenMC_Model.md)
    [MCNP Model](STARTR/MCNP_Model.md)
    [Results](STARTR/Results.md)
