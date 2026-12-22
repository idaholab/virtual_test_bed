# =============================================================================
# Unprotected Loss of Heat Sink conduction model for the rHPMR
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
  [htc]
  []
[]

[Kernels]
  [time_derivative]
    type = HeatConductionTimeDerivative
    variable = T
  []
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

[AuxKernels]
  [htc_fn]
    type = FunctionAux
    variable = htc
    function = htc_ramp
  []
[]

[Materials]
  [fuel]
    type = HeatConductionMaterial
    block = 'FUEL_11 FUEL_12 FUEL_13 FUEL_21 FUEL_22 FUEL_23
             FUEL_TRI_11 FUEL_TRI_12 FUEL_TRI_13 FUEL_TRI_21 FUEL_TRI_22 FUEL_TRI_23'
    thermal_conductivity = 1000
    specific_heat = 1900
  []
  [monolith]
    type = HeatConductionMaterial
    block = 'MONOLITH MONOLITH_TRI'
    thermal_conductivity = 1830
    specific_heat = 1930
  []
  [reflector]
    type = HeatConductionMaterial
    block = 'REFLECTOR REFLECTOR_TRI'
    thermal_conductivity = 200
    specific_heat = 1883
  []
  [absorber]
    type = GenericFunctionMaterial
    block = 'POISON_STRIP'
    prop_names = 'thermal_conductivity thermal_conductivity_dT specific_heat density'
    prop_values = 'drum_k 0 drum_cp drum_rho'
  []
  [fuel_density]
    type = Density
    block = 'FUEL_11 FUEL_12 FUEL_13 FUEL_21 FUEL_22 FUEL_23
             FUEL_TRI_11 FUEL_TRI_12 FUEL_TRI_13 FUEL_TRI_21 FUEL_TRI_22 FUEL_TRI_23'
    density = 2000
  []
  [monolith_density]
    type = Density
    block = 'MONOLITH MONOLITH_TRI'
    density = 1800
  []
  [reflector_density]
    type = Density
    block = 'REFLECTOR REFLECTOR_TRI'
    density = 1850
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
  [drum]
    type = GapHeatTransfer
    variable = T
    primary = 'drum_inner'
    secondary = 'drum_outer'
    gap_conductivity = 0.08
    emissivity_primary = 0.9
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
    htc = htc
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
  [drum_cp]
    type = ParsedFunction
    expression = 'if(cost < 0.5, 1883, 950)'
    symbol_names = 'cost'
    symbol_values = 'cos_theta_hat'
  []
  [drum_rho]
    type = ParsedFunction
    expression = 'if(cost < 0.5, 1850, 2520)'
    symbol_names = 'cost'
    symbol_values = 'cos_theta_hat'
  []
  [htc_ramp]
    type = ParsedFunction
    expression = 'if(t < 10, 372, if(t < 20, 372 - 33.2*(t - 10), 40))'
  []
[]

[Executioner]
  type = Transient

  petsc_options_iname = '-pc_type -pc_hypre_type -ksp_gmres_restart'
  petsc_options_value = 'hypre boomeramg 300'
  line_search = 'none'
  automatic_scaling = true
  l_tol = 1e-4
  nl_abs_tol = 1e-8
  nl_rel_tol = 1e-7

  start_time = 0
  end_time = 15.0E3
  
  [TimeSteppers]
    [adapt]
      type = IterationAdaptiveDT
      dt = 0.1
      growth_factor = 1.04
    []
  []
  dtmin = 1.0E-4
[]

[Postprocessors]
  [drum_pos]
    type = Receiver
    default = 0
  []
  [htc_pp]
    type = FunctionValuePostprocessor
    function = htc_ramp
    execute_on = LINEAR
  []
  [temp_max]
    type = ElementExtremeValue
    variable = T
  []
  [fuel_avg]
    type = ElementAverageValue
    variable = T
    block = 'FUEL_11 FUEL_12 FUEL_13 FUEL_21 FUEL_22 FUEL_23
             FUEL_TRI_11 FUEL_TRI_12 FUEL_TRI_13 FUEL_TRI_21 FUEL_TRI_22 FUEL_TRI_23'
  []
  [mono_avg]
    type = ElementAverageValue
    variable = T
    block = 'MONOLITH MONOLITH_TRI'
  []
  [ref_avg]
    type = ElementAverageValue
    variable = T
    block = 'REFLECTOR REFLECTOR_TRI'
  []
[]
