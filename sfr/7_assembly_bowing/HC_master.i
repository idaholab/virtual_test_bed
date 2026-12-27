# Main application for the ABR-1000 seven-assembly thermal bowing model.
# The heat conduction domain contains the seven solid ducts and the sodium
# interwrapper region. It exchanges duct heat flux and duct temperature with
# seven MOOSE Subchannel (SCM) subapps. At the final execution stage, the
# converged duct temperature is transferred to the mechanics subapp.
# Generate abr_7assemblies_in.e before running this input. Units are SI.

#### physics parameters
inlet_temperature = 653.15

k_sodium = 73.8

# wrapper properties
k_wrapper = 15

wrapper_blocks = 'duct_wall'
inter_wrapper_blocks = 'inter_wrapper'

[Mesh]
  [fmesh]
    type = FileMeshGenerator
    file = 'abr_7assemblies_in.e'
  []
  coord_type = XYZ
[]

[Materials]
  [wall_heat_conductor]
    type = HeatConductionMaterial
    thermal_conductivity = ${k_wrapper}
    block = ${wrapper_blocks}
  []
  [sodium_heat_conductor]
    type = HeatConductionMaterial
    thermal_conductivity = ${k_sodium}
    block = ${inter_wrapper_blocks}
  []
[]

[Variables]
  [T_wrapper]
    order = FIRST
    family = LAGRANGE
  []
[]


[Kernels]
  [heat_conduction]
    type = HeatConduction
    variable = T_wrapper
    block = '${wrapper_blocks} ${inter_wrapper_blocks}'
  []
[]

[BCs]
  [T_wrapper_inside_wall]
    type = MatchedValueBC
    variable = T_wrapper
    boundary = 'scm_interface_00 scm_interface_01 scm_interface_02 scm_interface_03
                scm_interface_04 scm_interface_05 scm_interface_06'
    v = duct_surface_temperature
  []
  [outside_bc]
   type = NeumannBC
   variable = T_wrapper
   boundary = '10000 inlet_interwrapper outlet_interwrapper'
  []
[]

[AuxVariables]
  [duct_surface_temperature]
    initial_condition = ${inlet_temperature}
  []

  [duct_heat_flux]
    order = CONSTANT
    family = MONOMIAL
    block = ${wrapper_blocks}
    initial_condition = 0
  []
[]

[AuxKernels]
  [HEAT_FLUX]
    type = DiffusionFluxAux
    diffusivity = ${k_wrapper}
    variable = duct_heat_flux
    diffusion_variable = T_wrapper
    component = normal
    boundary = 'scm_interface_00 scm_interface_01 scm_interface_02 scm_interface_03
                scm_interface_04 scm_interface_05 scm_interface_06'
    execute_on = 'initial timestep_end'
  []
[]

[Executioner]
  type = Steady
  solve_type = 'PJFNK'
  petsc_options_iname = '-pc_type -pc_factor_mat_solver_package'
  petsc_options_value = 'lu superlu_dist'
  fixed_point_max_its = 3
  fixed_point_rel_tol = 1e-3
  fixed_point_abs_tol = 1e-3

  [Quadrature]
    order = THIRD
    side_order = FOURTH
  []
[]

[Postprocessors]
  # Total diffusive heat loss through central duct and the rest
  [center_duct_heat_loss_00]
    type        = ADSideDiffusiveFluxIntegral
    variable    = T_wrapper
    boundary    = scm_interface_00
    diffusivity = ${k_wrapper}
    execute_on='timestep_end'
  []
  [center_duct_heat_loss_01]
    type        = ADSideDiffusiveFluxIntegral
    variable    = T_wrapper
    boundary    = scm_interface_01
    diffusivity = ${k_wrapper}
    execute_on='timestep_end'
  []
  [center_duct_heat_loss_02]
    type        = ADSideDiffusiveFluxIntegral
    variable    = T_wrapper
    boundary    = scm_interface_02
    diffusivity = ${k_wrapper}
    execute_on='timestep_end'
  []
  [center_duct_heat_loss_03]
    type        = ADSideDiffusiveFluxIntegral
    variable    = T_wrapper
    boundary    = scm_interface_03
    diffusivity = ${k_wrapper}
    execute_on='timestep_end'
  []
  [center_duct_heat_loss_04]
    type        = ADSideDiffusiveFluxIntegral
    variable    = T_wrapper
    boundary    = scm_interface_04
    diffusivity = ${k_wrapper}
    execute_on='timestep_end'
  []
  [center_duct_heat_loss_05]
    type        = ADSideDiffusiveFluxIntegral
    variable    = T_wrapper
    boundary    = scm_interface_05
    diffusivity = ${k_wrapper}
    execute_on='timestep_end'
  []
  [center_duct_heat_loss_06]
    type        = ADSideDiffusiveFluxIntegral
    variable    = T_wrapper
    boundary    = scm_interface_06
    diffusivity = ${k_wrapper}
    execute_on='timestep_end'
  []
[]

[Outputs]
  exodus = true
  csv = true
  print_linear_residuals = false
[]

################################################################################
######    A multiapp that couples heat conduction to subchannel via duct interface
################################################################################
[MultiApps]
  [subchannel]
    type = FullSolveMultiApp
    input_files = 'fuel_assembly_0.i fuel_assembly_1.i fuel_assembly_1.i fuel_assembly_1.i fuel_assembly_1.i fuel_assembly_1.i fuel_assembly_1.i'
    execute_on = 'timestep_end'
    positions = '0         0           0
                 0.139794 -0.08071     0
                 0.139794  0.08071     0
                 0         0.16142     0
                -0.139794  0.08071     0
                -0.139794 -0.08071     0
                 0        -0.16142     0'
    max_procs_per_app = 1
    output_in_position = true
    bounding_box_padding = '0 0 0.1'
  []
  [mechanics]
    type = FullSolveMultiApp
    execute_on = 'FINAL'
    positions = '0 0 0'
    input_files = mechanics.i
  []
[]

[Transfers]
  [q_duct] # send duct heat flux from heat conduction to SCM
    type = MultiAppGeneralFieldNearestLocationTransfer
    to_multi_app = subchannel
    source_variable = duct_heat_flux
    variable = duct_heat_flux
    greedy_search = true
    from_boundaries = 'scm_interface_00 scm_interface_01  scm_interface_02 scm_interface_03
                       scm_interface_04 scm_interface_05 scm_interface_06'
    execute_on = 'timestep_end'
    from_postprocessors_to_be_preserved = 'center_duct_heat_loss_00 center_duct_heat_loss_01 center_duct_heat_loss_02 center_duct_heat_loss_03 center_duct_heat_loss_04 center_duct_heat_loss_05 center_duct_heat_loss_06'
    to_postprocessors_to_be_preserved = 'Total_Net_Power_Through_Duct'
    allow_skipped_adjustment = true
  []

  [T_duct] 
    type = MultiAppGeneralFieldNearestLocationTransfer
    from_multi_app = subchannel
    source_variable = Tduct
    variable = duct_surface_temperature
    greedy_search = true
    to_boundaries = 'scm_interface_00 scm_interface_01  scm_interface_02 scm_interface_03
                     scm_interface_04 scm_interface_05 scm_interface_06'
    execute_on = 'timestep_end'
  []
  [T_mechanics] 
    type = MultiAppGeneralFieldNearestLocationTransfer
    to_multi_app = mechanics
    source_variable = T_wrapper
    variable = temp
    greedy_search = true
  []
[]
