# DOME Shield Air Cavity Model

*Contact: Mohamed Elkamash (me21&#64;illinois.edu), and April Novak (ajnovak2&#64;illinois.edu)*

!tag name=DOME air cavity laminar natural convection
     description=High fidelity coupled natural convection and surface radiation simulation for the DOME shield air cavity.
     image=https://mooseframework.inl.gov/virtual_test_bed/media/dome/cavity/cavity.png
     pairs=geometry:Radiation shield cavity
           simulation_type:CFD
           codes_used:Cardinal;NekRS;MOOSE_HeatTransfer
           input_features:multiapps
           computing_needs:HPC
           open_source:fully
           fiscal_year:2026
           institution:UIUC;INL
           sponsor:NRIC

A key component of the DOME testbed is the reactor supplemental shielding (RSS), which encloses the microreactor and reduces radiation exposure outside the system. During operation, some of the heat not removed by the primary cooling system is transferred to the RSS. Predicting the peak shield temperature is therefore important for verifying that the shielding remains within its allowable thermal limits. This tutorial demonstrates the setup and simulation of coupled natural convection and surface-to-surface radiation within the DOME shield air cavity. The material is organized into three tutorials that progressively introduce additional physical complexity.

[Laminar Natural Convection](laminar_convection/index.md)

