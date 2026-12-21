# Seven Assembly Thermal Bowing Model

!tag name=Seven Assembly Thermal Bowing Model
    description=Coupled subchannel, heat conduction, and thermal bowing model for seven ABR-1000 assemblies
    pairs=reactor_type:SFR
          reactor:ABR-1000
          geometry:multi_assembly
          simulation_type:thermal_hydraulics;thermo_mechanics;multiphysics
          V_and_V:demonstration
          codes_used:MOOSE_Subchannel;MOOSE_HeatTransfer;MOOSE_Solid_Mechanics
          transient:steady_state
          computing_needs:Workstation
          open_source:fully
          fiscal_year:2026
          sponsor:NEAMS
          institution:ANL

[Seven Assembly Thermal Bowing Model](7_assembly_bowing.md)
