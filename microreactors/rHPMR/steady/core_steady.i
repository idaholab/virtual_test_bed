# =============================================================================
# Steady-state multiphysics model for the rHPMR
# Authors : Namjae Choi, Mustafa Jaradat, Vincent Laboure, Jason Christensen,
#	  Alex Nellis, Stefano Terlizzi
# =============================================================================

[Mesh]
  [mesh]
    type = FileMeshGenerator
    file = '../mesh_in.e'
    exodus_extra_element_integers = 'material_id'
  []
  [coarse_mesh]
    type = CartesianMeshGenerator
    dim = 3
    dx = 1.2
    dy = 0.6
    dz = 2.0
    ix = 24
    iy = 12
    iz = 20
  []
  [cmfd_mesh]
    type = CoarseMeshExtraElementIDGenerator
    input = mesh
    coarse_mesh = coarse_mesh
    extra_element_id_name = 'coarse_element_id'
  []
[]

[AuxVariables]
  [temperature]
    family = MONOMIAL
    order = FIRST
  []
  [CD]
    family = MONOMIAL
  []
[]

[ICs]
  [ic_f_temp]
    type = ConstantIC
    value = 1000
    variable = temperature
    block = 'FUEL_11 FUEL_12 FUEL_13 FUEL_21 FUEL_22 FUEL_23
             FUEL_TRI_11 FUEL_TRI_12 FUEL_TRI_13 FUEL_TRI_21 FUEL_TRI_22 FUEL_TRI_23'
  []
  [ic_m_temp]
    type = ConstantIC
		value=1000
    variable = temperature
    block = 'MONOLITH MONOLITH_TRI'
  []
  [ic_r_temp]
    type = ConstantIC
		value=800
    variable = temperature
    block = 'REFLECTOR REFLECTOR_TRI POISON_STRIP'
  []
  [ic_gap_temp]
    type = ConstantIC
    value = 800
    variable = temperature
    block = 'GAP'
  []
[]

[GlobalParams]
  library_file = '../11_group.xml'
  library_name = 'New_XS'
  grid_names = 'Temp'
  grid_variables = 'temperature'
  is_meter = true
  plus = true
[]

[Materials]
  [fuel]
    type = CoupledFeedbackMatIDNeutronicsMaterial
    block = 'FUEL_11 FUEL_12 FUEL_13 FUEL_21 FUEL_22 FUEL_23
             FUEL_TRI_11 FUEL_TRI_12 FUEL_TRI_13 FUEL_TRI_21 FUEL_TRI_22 FUEL_TRI_23'
    isotopes = 'O16
                O17
                O18
                U235
                U238
                SI28
                SI29
                SI30
                C12
                C13'
    densities = '2.59371545E-03
                 1.05004397E-06
                 5.99797186E-06
                 2.59885326E-04
                 1.04049396E-03
                 2.76954169E-03
                 1.40694868E-04
                 9.28556098E-05
                 7.31619752E-02
                 7.58819416E-04'
  []
  [htpipe]
    type = CoupledFeedbackMatIDNeutronicsMaterial
    block = 'HTPIPE'
    isotopes = 'SI28 
                SI29 
                SI30 
                CR50 
                CR52 
                CR53 
                CR54 
                MN55 
                FE54 
                FE56 
                FE57 
                FE58 
                NI58 
                NI60 
                NI61 
                NI62 
                NI64 
                MO92 
                MO94 
                MO95 
                MO96 
                MO97 
                MO98 
                MO100
                NA23'
    densities = '4.11552E-04
                 2.08976E-05
                 1.37758E-05
                 1.77806E-04
                 3.42886E-03
                 3.88795E-04
                 9.67787E-05
                 4.56726E-04
                 8.58252E-04
                 1.34726E-02
                 3.11151E-04
                 4.14072E-05
                 1.74225E-03
                 6.71125E-04
                 2.91727E-05
                 9.30147E-05
                 2.36883E-05
                 4.83027E-05
                 3.01072E-05
                 5.18174E-05
                 5.42900E-05
                 3.10836E-05
                 7.85385E-05
                 3.13435E-05
                 4.92833E-03'
  []
  [monolith]
    type = CoupledFeedbackMatIDNeutronicsMaterial
    block = 'MONOLITH MONOLITH_TRI'
    isotopes = 'C12
                C13'
    densities = '8.08738E-02
                 8.74709E-04'
  []
  [absorber]
    type = CoupledFeedbackRoddedNeutronicsMaterial
    block = 'POISON_STRIP'
    isotopes = 'C12
                C13
                B10
                B11; 
                BE9'
    densities = '2.71675E-02
                 2.93837E-04
                 2.15846E-02
                 8.82608E-02
                 1.23619E-01'
    rod_withdrawn_direction = z
    front_position_function = drum_fun
    rod_segment_length = '120 240'
    rotation_center = '0.917630 0.245878 0'
    mesh_alignment_tolerance = 1e-2
    segment_material_ids = '18 20'
  []
  [gap]
    type = CoupledFeedbackMatIDNeutronicsMaterial
    block = 'GAP'
    isotopes = 'HE4'
    densities = '1.0E-10'
  []
  [reflector]
    type = CoupledFeedbackMatIDNeutronicsMaterial
    block = 'REFLECTOR REFLECTOR_TRI'
    isotopes = 'BE9'
    densities = '1.23619E-01'
  []
[]

[Functions]
  [offset]
    type = ConstantFunction
    value = -60
  []
  [drum_pos]
    type = ConstantFunction
    value = 0 
  []
  [drum_fun]
    type = ParsedFunction
    expression = 'drum_pos + offset'
    symbol_names = 'drum_pos offset'
    symbol_values = 'drum_pos offset'
  []
[]

[AuxKernels]
  [CD_aux]
    type = FunctionAux
    variable = CD
    function = drum_pos
  []
[]

[Decusping]
  level = 2
  block = POISON_STRIP
[]

[TransportSystems]
  particle = neutron
  equation_type = eigenvalue
  G = 11
  ReflectingBoundary = 'side'
  VacuumBoundary = 'bottom top outer'

  [sn]
    scheme = DFEM-SN
    AQtype = Gauss-Chebyshev
    
    n_delay_groups = 6
    flux_moment_primal_variable = true

    NPolar = 3
    NAzmthl = 6
    NA = 3
  []
[]

[Executioner]
  type = SweepUpdate

  richardson_abs_tol = 1e-9
  richardson_rel_tol = 1e-2
  richardson_max_its = 10
  richardson_value = eigenvalue
  inner_solve_type = GMRes
  max_inner_its = 4

  cmfd_acceleration = true
  coarse_element_id = coarse_element_id
  prolongation_type = multiplicative

  fixed_point_solve_outer = true
  fixed_point_min_its = 2
  fixed_point_max_its = 20
  custom_pp = eigenvalue
  custom_abs_tol = 1e-11
  custom_rel_tol = 1e-10

  disable_fixed_point_residual_norm_check = false
[]

[PowerDensity]
  power = 416666.67
  power_density_variable = power_density
[]

[MultiApps]
 [conduction]
   type = FullSolveMultiApp
   input_files = solid_steady.i
   execute_on = TIMESTEP_END
   keep_solution_during_restore = true
 []
[]

[Transfers]
 [power]
   type = MultiAppGeneralFieldNearestLocationTransfer
   to_multi_app = conduction
   source_variable = power_density
   variable = power_density
   from_blocks = 'FUEL_11 FUEL_12 FUEL_13 FUEL_21 FUEL_22 FUEL_23
                  FUEL_TRI_11 FUEL_TRI_12 FUEL_TRI_13 FUEL_TRI_21 FUEL_TRI_22 FUEL_TRI_23'
   to_blocks = 'FUEL_11 FUEL_12 FUEL_13 FUEL_21 FUEL_22 FUEL_23
                FUEL_TRI_11 FUEL_TRI_12 FUEL_TRI_13 FUEL_TRI_21 FUEL_TRI_22 FUEL_TRI_23'
 []
 [temperature]
   type = MultiAppGeneralFieldNearestLocationTransfer
   from_multi_app = conduction
   source_variable = T
   variable = temperature
   execute_on = TIMESTEP_END
 []
 [dp_to_conduction]
   type = MultiAppReporterTransfer
   to_multi_app = conduction
   from_reporters = dp/value
   to_reporters = drum_pos/value
   execute_on = 'INITIAL LINEAR TIMESTEP_END'
 []
[]

[Postprocessors]
  [fission]
    type = TransportReactionRateIntegral
    reaction_type = fission
  []
  [nu_fission]
    type = TransportReactionRateIntegral
    reaction_type = nu_fission
  []
  [absorp]
    type = TransportReactionRateIntegral
    reaction_type = absorption
  []
  [flux]
    type = TransportReactionRateIntegral
    reaction_type = flux
  []
[]

[Postprocessors]
 [dp]
   type = FunctionValuePostprocessor
   function = drum_pos
   execute_on = 'INITIAL LINEAR TIMESTEP_END'
 []
 [Tmax]
   type = ElementExtremeValue
   variable = temperature
   execute_on = TIMESTEP_BEGIN
 []
[]

[Outputs]
  [exodus]
    type = Exodus
    execute_on = FINAL
  []
  [csv]
    type = CSV
    execute_on = TIMESTEP_END
  []
  [cp]
    type = Checkpoint
    execute_on = FINAL
  []
[]

