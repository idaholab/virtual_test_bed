# =============================================================================
# Steady-state conduction model for the rHPMR
# Authors : Namjae Choi, Mustafa Jaradat, Vincent Laboure, Jason Christensen,
#	  Alex Nellis, Stefano Terlizzi
# =============================================================================
[Mesh]
  [mesh]
    type = FileMeshGenerator
    file = '../mesh_conduction_in.e'
  []
[]

[Variables]
  [T]
  []
[]

[AuxVariables]
  [power_density]
    family = L2_LAGRANGE
    order = FIRST
  []
[]

[Kernels]
  [conduction]
    type = HeatConduction
    variable = T
  []
  [heat]
    type = CoupledForce
    variable = T
    v = power_density
  []
[]

[Materials]
  [fuel]
    type = HeatConductionMaterial
    block = 'FUEL_11 FUEL_12 FUEL_13 FUEL_21 FUEL_22 FUEL_23
             FUEL_TRI_11 FUEL_TRI_12 FUEL_TRI_13 FUEL_TRI_21 FUEL_TRI_22 FUEL_TRI_23'
    thermal_conductivity = 1000
  []
  [monolith]
    type = HeatConductionMaterial
    block = 'MONOLITH MONOLITH_TRI'
    thermal_conductivity = 1830
  []
  [reflector]
    type = HeatConductionMaterial
    block = 'REFLECTOR REFLECTOR_TRI'
    thermal_conductivity = 200
  []
  [absorber]
    type = GenericFunctionMaterial
    block = 'POISON_STRIP'
    prop_names = 'thermal_conductivity thermal_conductivity_dT'
    prop_values = 'drum_k 0'
  []
[]

[ThermalContact]
  [fuel]
    type = GapHeatTransfer
    variable = T
    primary = 'fuel_inner'
    secondary = 'fuel_outer'
    gap_conductivity = 0.08
    emissivity_primary = 0.8
    emissivity_secondary = 0.8
    quadrature = true
  []
  [reflector]
    type = GapHeatTransfer
    variable = T
    primary = 'monolith'
    secondary = 'reflector'
    gap_conductivity = 0.08
    emissivity_primary = 0.8
    emissivity_secondary = 0.6
    quadrature = true
  []
  [drum_refl]
    type = GapHeatTransfer
    variable = T
    primary = 'drum_inner'
    secondary = 'drum_outer'
    gap_conductivity = 0.08
    emissivity_primary = 0.9 #0.6
    emissivity_secondary = 0.6
    quadrature = true
  []
[]

[BCs]
  [htpipe]
    type = CoupledConvectiveHeatFluxBC
    variable = T
    boundary = 'htpipe'
    T_infinity = 800
    htc = 372
  []
  [convection]
    type = ConvectiveHeatFluxBC
    variable = T
    boundary = 'bottom top outer'
    T_infinity = 300
    heat_transfer_coefficient = 30
  []
  [radiation]
    type = RadiativeHeatFluxBC
    variable = T
    boundary = 'bottom top outer'
    Tinfinity = 300
    boundary_emissivity = 0.7
  []
[]

[Functions]
  [cos_theta_hat]
    type = ParsedFunction
    expression = '(cos(theta*pi/180) * (0.917630 - x) + sin(theta*pi/180) * (0.245878 - y)) / (sqrt((0.917630 - x)^2 + (0.245878 - y)^2))'
    symbol_names = 'theta'
    symbol_values = 'drum_pos'
  []
  [drum_k]
    type = ParsedFunction
    expression = 'if(cost < 0.5, 200, 20)'
    symbol_names = 'cost'
    symbol_values = 'cos_theta_hat'
  []
[]

[Executioner]
  type = Transient
  steady_state_detection = true
  steady_state_tolerance = 1e-8

  petsc_options_iname = '-pc_type -pc_hypre_type -ksp_gmres_restart'
  petsc_options_value = 'hypre boomeramg 300'
  line_search = 'none'
  automatic_scaling = true
  l_tol = 1e-6
  nl_abs_tol = 1e-11
  nl_rel_tol = 1e-4
[]

[Postprocessors]
  [drum_pos]
    type = Receiver
    default = 97
  []
[]

[Outputs]
  [cp]
    type = Checkpoint
    execute_on = FINAL
  []
[]
