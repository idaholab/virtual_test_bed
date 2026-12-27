# Solid mechanics subapp for the seven-assembly ABR-1000 case.
# HC_master.i transfers T_wrapper into temp, and this input ramps the mapped
# temperature from the 650 K stress-free state over t = 0..1.
# The MOOSE Reactor module generates the seven ducts and their above core and
# top load pads directly from the Mesh block.

hot_nominal_temp = 650

# units are cm - do not forget to convert to meter
duct_length = 477.52 	# [cm] including nozzle, minus handling socket at top
duct_outer_ftf = 15.71 	# [cm]
duct_inner_ftf = 14.922 # [cm]
duct_gap = 0.432 		# [cm]


aclp_location = 251.46 	# [cm]
tlp_location = 439.42 	# [cm]
lp_outer_ftf = 16.1 	# [cm]
lp_length = 10.16 		# [cm]

# discretization
duct_n_ax = 188
lp_n_ax = 4

ns = 4
duct_intervals_perishperic =  '1 1' 

[GlobalParams]
  displacements = 'disp_x disp_y disp_z'
[]

[Mesh]
  [duct1]
    type = PolygonConcentricCircleMeshGenerator
    num_sides = 6
    num_sectors_per_side = '${ns} ${ns} ${ns} ${ns} ${ns} ${ns}'
    background_intervals = 1
    background_block_ids = '10'
	polygon_size_style = 'apothem'
    polygon_size = ${fparse duct_outer_ftf /2/100 + duct_gap /2 /100}
	duct_sizes_style = apothem
    duct_sizes = '${fparse duct_inner_ftf /2 /100} ${fparse duct_outer_ftf /2 /100}'
    duct_intervals = ${duct_intervals_perishperic}
    duct_block_ids = '1 10'
	preserve_volumes = on
	quad_center_elements = true
    outward_interface_boundary_names = 'dummy duct'
    interface_boundary_id_shift = 10
  []
  [duct]
    type = PolygonConcentricCircleMeshGenerator
    num_sides = 6
    num_sectors_per_side = '${ns} ${ns} ${ns} ${ns} ${ns} ${ns}'
    background_intervals = 1
    background_block_ids = '10'
	polygon_size_style = 'apothem'
    polygon_size = ${fparse duct_outer_ftf /2/100 + duct_gap /2 /100}
	duct_sizes_style = apothem
    duct_sizes = '${fparse duct_inner_ftf /2 /100} ${fparse duct_outer_ftf /2 /100}'
    duct_intervals = ${duct_intervals_perishperic}
    duct_block_ids = '1500 10'
	preserve_volumes = on
	quad_center_elements = true
    outward_interface_boundary_names = 'dummy duct'
    interface_boundary_id_shift = 10
  []
  [duct_pattern]
    type = PatternedHexMeshGenerator
    inputs = 'duct duct1'
    pattern =
              '0 0 ;
              0 1 0 ;
               0 0 '
    pattern_boundary = none
  []
  [duct_center_removal]
    type = BlockDeletionGenerator
	input = duct_pattern
    block = '10'
  []
  [duct_extrude]
    type = AdvancedExtruderGenerator
	input = duct_center_removal
    direction = '0 0 1'
    heights = '${fparse duct_length/100}'
    num_layers = '${duct_n_ax}'
  []
  [duct_boundary]
    type = RenameBoundaryGenerator
	input = duct_extrude
    old_boundary = '14  15'
    new_boundary = 'duct_bottom duct_top'
  []

  [aclp]
    type = PolygonConcentricCircleMeshGenerator
    num_sides = 6
    num_sectors_per_side = '${ns} ${ns} ${ns} ${ns} ${ns} ${ns}'
    background_intervals = 1
    background_block_ids = '10'
	polygon_size_style = 'apothem'
    polygon_size = ${fparse duct_outer_ftf /2/100 + duct_gap /2 /100}
	duct_sizes_style = apothem
    duct_sizes = '${fparse duct_outer_ftf /2 /100} ${fparse lp_outer_ftf /2 /100}'
    duct_intervals = ${duct_intervals_perishperic}
    duct_block_ids = '1600 10'
	preserve_volumes = on
	quad_center_elements = true
    create_inward_interface_boundaries = True
    interface_boundary_id_shift = 20
  []
  [aclp1]
    type = PolygonConcentricCircleMeshGenerator
    num_sides = 6
    num_sectors_per_side = '${ns} ${ns} ${ns} ${ns} ${ns} ${ns}'
    background_intervals = 1
    background_block_ids = '10'
	polygon_size_style = 'apothem'
    polygon_size = ${fparse duct_outer_ftf /2/100 + duct_gap /2 /100}
	duct_sizes_style = apothem
    duct_sizes = '${fparse duct_outer_ftf /2 /100} ${fparse lp_outer_ftf /2 /100}'
    duct_intervals = ${duct_intervals_perishperic}
    duct_block_ids = '1 10'
	preserve_volumes = on
	quad_center_elements = true
    create_inward_interface_boundaries = True
    interface_boundary_id_shift = 20
  []
  [aclp_pattern]
    type = PatternedHexMeshGenerator
    inputs = 'aclp aclp1'
    pattern =
              '0 0 ;
              0 1 0 ;
               0 0 '
	interface_boundary_id_shift_pattern =
               '400 300 ;
              500 100 200 ;
                600 700 '
    pattern_boundary = none
  []
  [aclp_center_removal]
    type = BlockDeletionGenerator
	input = aclp_pattern
    block = '10'
  []
  [aclp_translate]
    type = TransformGenerator
    #input = aclp_rename_boundary
	input = aclp_center_removal
	transform = translate
    vector_value = '0 0 ${fparse aclp_location/100 - lp_length/2/100}'
  [] 
  [aclp_extrude]
    type = AdvancedExtruderGenerator
	input = aclp_translate
    direction = '0 0 1'
    heights = '${fparse lp_length/100}'
    num_layers = '${lp_n_ax}'
  []
  [aclp_boundary]
    type = RenameBoundaryGenerator
	input = aclp_extrude
    old_boundary = '122 222 322 422 522 622 722 '
				   '123 223 323 423 523 623 723 '
				   '724 725'
    new_boundary = 'aclp_inside aclp_inside aclp_inside aclp_inside aclp_inside aclp_inside aclp_inside '
				   'aclp_1 aclp_2 aclp_3 aclp_4 aclp_5 aclp_6 aclp_7 '
				   'aclp_bottom aclp_top'
  []

  [tlp]
    type = PolygonConcentricCircleMeshGenerator
    num_sides = 6
    num_sectors_per_side = '${ns} ${ns} ${ns} ${ns} ${ns} ${ns}'
    background_intervals = 1
    background_block_ids = '10'
	polygon_size_style = 'apothem'
    polygon_size = ${fparse duct_outer_ftf /2/100 + duct_gap /2 /100}
	duct_sizes_style = apothem
    duct_sizes = '${fparse duct_outer_ftf /2 /100} ${fparse lp_outer_ftf /2 /100}'
    duct_intervals = ${duct_intervals_perishperic}
    duct_block_ids = '1700 10'
	preserve_volumes = on
	quad_center_elements = true
    create_inward_interface_boundaries = True
    interface_boundary_id_shift = 30
  []
  [tlp1]
    type = PolygonConcentricCircleMeshGenerator
    num_sides = 6
    num_sectors_per_side = '${ns} ${ns} ${ns} ${ns} ${ns} ${ns}'
    background_intervals = 1
    background_block_ids = '10'
	polygon_size_style = 'apothem'
    polygon_size = ${fparse duct_outer_ftf /2/100 + duct_gap /2 /100}
	duct_sizes_style = apothem
    duct_sizes = '${fparse duct_outer_ftf /2 /100} ${fparse lp_outer_ftf /2 /100}'
    duct_intervals = ${duct_intervals_perishperic}
    duct_block_ids = '1 10'
	preserve_volumes = on
	quad_center_elements = true
    create_inward_interface_boundaries = True
    interface_boundary_id_shift = 30
  []
  [tlp_pattern]
    type = PatternedHexMeshGenerator
    inputs = 'tlp tlp1'
    pattern =
              '0 0 ;
              0 1 0 ;
               0 0 '
	interface_boundary_id_shift_pattern =
               '400 300 ;
              500 100 200 ;
                600 700 '
    pattern_boundary = none
  []
  [tlp_center_removal]
    type = BlockDeletionGenerator
	input = tlp_pattern
    block = '10'
  []
  [tlp_translate]
    type = TransformGenerator
	input = tlp_center_removal
	transform = translate
    vector_value = '0 0 ${fparse tlp_location/100 - lp_length/2/100}'
  [] 
  [tlp_extrude]
    type = AdvancedExtruderGenerator
	input = tlp_translate
    direction = '0 0 1'
    heights = '${fparse lp_length/100}'
    num_layers = '${lp_n_ax}'
  []
  [tlp_boundary]
    type = RenameBoundaryGenerator
	input = tlp_extrude
    old_boundary = '132 232 332 432 532 632 732 '
	               '133 233 333 433 533 633 733 '
				   '734 735'
    new_boundary = 'tlp_inside tlp_inside tlp_inside tlp_inside tlp_inside tlp_inside tlp_inside '
				   'tlp_1 tlp_2 tlp_3 tlp_4 tlp_5 tlp_6 tlp_7 '
				   'tlp_bottom tlp_top'
  []
  
  ## Stitching with Sidesets
  [tlp_stitching]
    type = StitchMeshGenerator
	inputs = 'duct_boundary tlp_boundary'
	stitch_boundaries_pairs = 'duct tlp_inside'
	clear_stitched_boundary_ids = False
	prevent_boundary_ids_overlap = False
  []
  [aclp_stitching]
    type = StitchMeshGenerator
	inputs = 'tlp_stitching aclp_boundary'
	stitch_boundaries_pairs = 'duct aclp_inside'
	clear_stitched_boundary_ids = False
	prevent_boundary_ids_overlap = False
  []
  #final_generator = tlp_extrude
[]

[Problem]
   type = ReferenceResidualProblem
   extra_tag_vectors = 'ref'
   reference_vector = 'ref'
   group_variables = 'disp_x disp_y disp_z'
   acceptable_multiplier = 10
[]

[Variables]
  [disp_x]
  []
  [disp_y]
  []
  [disp_z]
  []
[]

[Physics/SolidMechanics/QuasiStatic]
  [ducts]
    strain = SMALL
    add_variables = false
    volumetric_locking_correction = true
    eigenstrain_names = thermal_expansion
    decomposition_method = EigenSolution
    generate_output = 'vonmises_stress'
    temperature = temp_scaled
    extra_vector_tags = 'ref'
    block = '1 1500 1600 1700'
    displacements = 'disp_x disp_y disp_z'
    incremental = false
  []
[]

[AuxKernels]
  [scaled_temp]
    type = ParsedAux
    variable = temp_scaled
    coupled_variables = temp
    use_xyzt = true
    expression = '${hot_nominal_temp} + (temp - ${hot_nominal_temp}) * t'
    execute_on = 'initial timestep_begin'
  []
[]

[AuxVariables]
  [temp]
    order = FIRST
    family = LAGRANGE
  []
  [temp_scaled]
    order = FIRST
    family = LAGRANGE
  []

  [aclp1_2_force]
  []
  [aclp1_3_force]
  []
  [aclp1_4_force]
  []
  [aclp1_5_force]
  []
  [aclp1_6_force]
  []
  [aclp1_7_force]
  []
  [aclp2_3_force]
  []
  [aclp2_7_force]
  []
  [aclp3_4_force]
  []
  [aclp4_5_force]
  []
  [aclp5_6_force]
  []
  [aclp6_7_force]
  []
  
  [tlp1_2_force]
  []
  [tlp1_3_force]
  []
  [tlp1_4_force]
  []
  [tlp1_5_force]
  []
  [tlp1_6_force]
  []
  [tlp1_7_force]
  []
  [tlp2_3_force]
  []
  [tlp2_7_force]
  []
  [tlp3_4_force]
  []
  [tlp4_5_force]
  []
  [tlp5_6_force]
  []
  [tlp6_7_force]
  []
[]

[AuxKernels]
  [aclp1_2]
    type = PenetrationAux
    variable = aclp1_2_force
    boundary = 'aclp_2'
    paired_boundary = 'aclp_1'
    quantity = normal_force_magnitude
  []
  [aclp1_3]
    type = PenetrationAux
    variable = aclp1_3_force
    boundary = 'aclp_3'
    paired_boundary = 'aclp_1'
    quantity = normal_force_magnitude
  []
  [aclp1_4]
    type = PenetrationAux
    variable = aclp1_4_force
    boundary = 'aclp_4'
    paired_boundary = 'aclp_1'
    quantity = normal_force_magnitude
  []
  [aclp1_5]
    type = PenetrationAux
    variable = aclp1_5_force
    boundary = 'aclp_5'
    paired_boundary = 'aclp_1'
    quantity = normal_force_magnitude
  []
  [aclp1_6]
    type = PenetrationAux
    variable = aclp1_6_force
    boundary = 'aclp_6'
    paired_boundary = 'aclp_1'
    quantity = normal_force_magnitude
  []
  [aclp1_7]
    type = PenetrationAux
    variable = aclp1_7_force
    boundary = 'aclp_7'
    paired_boundary = 'aclp_1'
    quantity = normal_force_magnitude
  []
  [aclp2_3]
    type = PenetrationAux
    variable = aclp2_3_force
    boundary = 'aclp_3'
    paired_boundary = 'aclp_2'
    quantity = normal_force_magnitude
  []
  [aclp2_7]
    type = PenetrationAux
    variable = aclp2_7_force
    boundary = 'aclp_7'
    paired_boundary = 'aclp_2'
    quantity = normal_force_magnitude
  []
  [aclp3_4]
    type = PenetrationAux
    variable = aclp3_4_force
    boundary = 'aclp_4'
    paired_boundary = 'aclp_3'
    quantity = normal_force_magnitude
  []
  [aclp4_5]
    type = PenetrationAux
    variable = aclp4_5_force
    boundary = 'aclp_5'
    paired_boundary = 'aclp_4'
    quantity = normal_force_magnitude
  []
  [aclp5_6]
    type = PenetrationAux
    variable = aclp5_6_force
    boundary = 'aclp_6'
    paired_boundary = 'aclp_5'
    quantity = normal_force_magnitude
  []
  [aclp6_7]
    type = PenetrationAux
    variable = aclp6_7_force
    boundary = 'aclp_7'
    paired_boundary = 'aclp_6'
    quantity = normal_force_magnitude
  []

  [tlp1_2]
    type = PenetrationAux
    variable = tlp1_2_force
    boundary = 'tlp_2'
    paired_boundary = 'tlp_1'
    quantity = normal_force_magnitude
  []
  [tlp1_3]
    type = PenetrationAux
    variable = tlp1_3_force
    boundary = 'tlp_3'
    paired_boundary = 'tlp_1'
    quantity = normal_force_magnitude
  []
  [tlp1_4]
    type = PenetrationAux
    variable = tlp1_4_force
    boundary = 'tlp_4'
    paired_boundary = 'tlp_1'
    quantity = normal_force_magnitude
  []
  [tlp1_5]
    type = PenetrationAux
    variable = tlp1_5_force
    boundary = 'tlp_5'
    paired_boundary = 'tlp_1'
    quantity = normal_force_magnitude
  []
  [tlp1_6]
    type = PenetrationAux
    variable = tlp1_6_force
    boundary = 'tlp_6'
    paired_boundary = 'tlp_1'
    quantity = normal_force_magnitude
  []
  [tlp1_7]
    type = PenetrationAux
    variable = tlp1_7_force
    boundary = 'tlp_7'
    paired_boundary = 'tlp_1'
    quantity = normal_force_magnitude
  []
  [tlp2_3]
    type = PenetrationAux
    variable = tlp2_3_force
    boundary = 'tlp_3'
    paired_boundary = 'tlp_2'
    quantity = normal_force_magnitude
  []
  [tlp2_7]
    type = PenetrationAux
    variable = tlp2_7_force
    boundary = 'tlp_7'
    paired_boundary = 'tlp_2'
    quantity = normal_force_magnitude
  []
  [tlp3_4]
    type = PenetrationAux
    variable = tlp3_4_force
    boundary = 'tlp_4'
    paired_boundary = 'tlp_3'
    quantity = normal_force_magnitude
  []
  [tlp4_5]
    type = PenetrationAux
    variable = tlp4_5_force
    boundary = 'tlp_5'
    paired_boundary = 'tlp_4'
    quantity = normal_force_magnitude
  []
  [tlp5_6]
    type = PenetrationAux
    variable = tlp5_6_force
    boundary = 'tlp_6'
    paired_boundary = 'tlp_5'
    quantity = normal_force_magnitude
  []
  [tlp6_7]
    type = PenetrationAux
    variable = tlp6_7_force
    boundary = 'tlp_7'
    paired_boundary = 'tlp_6'
    quantity = normal_force_magnitude
  []
[]

[BCs]
  [fixed_x]
    type = DirichletBC
    variable = disp_x
    boundary = 'duct_bottom'
    value = 0.0
  []
  [fixed_y]
    type = DirichletBC
    variable = disp_y
    boundary = 'duct_bottom'
    value = 0.0
  []
  [fixed_z]
    type = DirichletBC
    variable = disp_z
    boundary = 'duct_bottom'
    value = 0.0
  []
[]

[Materials]
  [elasticity_tensor]
    type = ComputeIsotropicElasticityTensor
    youngs_modulus = 1.7e11
    poissons_ratio = 0.3
    block = '1 1500 1600 1700'
  []
  [small_stress]
    type = ComputeLinearElasticStress
    block = '1 1500 1600 1700'
  []
  [thermal_expansion_strain]
    type = ComputeThermalExpansionEigenstrain
    stress_free_temperature = ${hot_nominal_temp}
    thermal_expansion_coeff = 18.0e-6
    temperature = temp_scaled
    eigenstrain_name = thermal_expansion
    block = '1 1500 1600 1700'
  []
[]

[Contact]
  [aclp]
    primary =   'aclp_1 aclp_1 aclp_1 aclp_1 aclp_1 aclp_1 '
	            'aclp_2 aclp_2 aclp_3 aclp_4 aclp_5 aclp_6'
    secondary = 'aclp_2 aclp_3 aclp_4 aclp_5 aclp_6 aclp_7 '
	            'aclp_3 aclp_7 aclp_4 aclp_5 aclp_6 aclp_7'
    model = frictionless
    formulation = penalty
    normalize_penalty = true
    penalty = 1e10
    tangential_tolerance = 0.0
    normal_smoothing_distance = 0.0
  []
  [tlp]
    primary =   'tlp_1 tlp_1 tlp_1 tlp_1 tlp_1 tlp_1 '
	            'tlp_2 tlp_2 tlp_3 tlp_4 tlp_5 tlp_6'
    secondary = 'tlp_2 tlp_3 tlp_4 tlp_5 tlp_6 tlp_7 '
	            'tlp_3 tlp_7 tlp_4 tlp_5 tlp_6 tlp_7'
    model = frictionless
    formulation = penalty
    normalize_penalty = true
    penalty = 5e10
    tangential_tolerance = 0.0
    normal_smoothing_distance = 0.0
  []
[]

[Postprocessors]
  [aclp_force_1_2]
    type = NodalSum
    variable = aclp1_2_force
    boundary = 'aclp_2'
  []
  [aclp_force_1_3]
    type = NodalSum
    variable = aclp1_3_force
    boundary = 'aclp_3'
  []
  [aclp_force_1_4]
    type = NodalSum
    variable = aclp1_4_force
    boundary = 'aclp_4'
  []
  [aclp_force_1_5]
    type = NodalSum
    variable = aclp1_5_force
    boundary = 'aclp_5'
  []
  [aclp_force_1_6]
    type = NodalSum
    variable = aclp1_6_force
    boundary = 'aclp_6'
  []
  [aclp_force_1_7]
    type = NodalSum
    variable = aclp1_7_force
    boundary = 'aclp_7'
  []
  [aclp_force_2_3]
    type = NodalSum
    variable = aclp2_3_force
    boundary = 'aclp_3'
  []
  [aclp_force_2_7]
    type = NodalSum
    variable = aclp2_7_force
    boundary = 'aclp_7'
  []
  [aclp_force_3_4]
    type = NodalSum
    variable = aclp3_4_force
    boundary = 'aclp_4'
  []
  [aclp_force_4_5]
    type = NodalSum
    variable = aclp4_5_force
    boundary = 'aclp_5'
  []
  [aclp_force_5_6]
    type = NodalSum
    variable = aclp5_6_force
    boundary = 'aclp_6'
  []
  [aclp_force_6_7]
    type = NodalSum
    variable = aclp6_7_force
    boundary = 'aclp_7'
  []
  
  [tlp_force_1_2]
    type = NodalSum
    variable = tlp1_2_force
    boundary = 'tlp_2'
  []
  [tlp_force_1_3]
    type = NodalSum
    variable = tlp1_3_force
    boundary = 'tlp_3'
  []
  [tlp_force_1_4]
    type = NodalSum
    variable = tlp1_4_force
    boundary = 'tlp_4'
  []
  [tlp_force_1_5]
    type = NodalSum
    variable = tlp1_5_force
    boundary = 'tlp_5'
  []
  [tlp_force_1_6]
    type = NodalSum
    variable = tlp1_6_force
    boundary = 'tlp_6'
  []
  [tlp_force_1_7]
    type = NodalSum
    variable = tlp1_7_force
    boundary = 'tlp_7'
  []
  [tlp_force_2_3]
    type = NodalSum
    variable = tlp2_3_force
    boundary = 'tlp_3'
  []
  [tlp_force_2_7]
    type = NodalSum
    variable = tlp2_7_force
    boundary = 'tlp_7'
  []
  [tlp_force_3_4]
    type = NodalSum
    variable = tlp3_4_force
    boundary = 'tlp_4'
  []
  [tlp_force_4_5]
    type = NodalSum
    variable = tlp4_5_force
    boundary = 'tlp_5'
  []
  [tlp_force_5_6]
    type = NodalSum
    variable = tlp5_6_force
    boundary = 'tlp_6'
  []
  [tlp_force_6_7]
    type = NodalSum
    variable = tlp6_7_force
    boundary = 'tlp_7'
  []
[]

[VectorPostprocessors]
  [duct_1_disp]
    type = AverageSectionValueSampler
    axis_direction = '0 0 1'
    require_equal_node_counts = false
    block = '1'
    variables = 'disp_x disp_y disp_z'
    reference_point = '0.0 0.0 0.0'
  []
[]

[Preconditioning]
  active = 'smp1'
  [smp1]
    type = SMP
	full = true
  []
[]

[Executioner]
  automatic_scaling = true
  off_diagonals_in_auto_scaling = true
  solve_type = 'PJFNK'
  
  type = Transient
  petsc_options = '-ksp_snes_ew'
  petsc_options_iname = '-pc_type -pc_factor_mat_solver_package'
  petsc_options_value = 'lu       superlu_dist'
  line_search = basic

  l_max_its = 15
  nl_max_its = 15
  nl_rel_tol = 1e-6
  nl_abs_tol = 1e-20

  start_time = 0.0
  dt = 0.1
  end_time = 1.0

  dtmax = 1
  dtmin = 0.01

  [Predictor]
    type = SimplePredictor
    scale = 1.0
  []
[]

[Outputs]
  exodus = true
  perf_graph = true
  [aclp_force]
    type = CSV
    file_base = aclp_force_
    execute_on = timestep_end
    show = 'aclp_force_1_2 aclp_force_1_3 aclp_force_1_4 aclp_force_1_5 '
		   'aclp_force_1_6 aclp_force_1_7 aclp_force_2_3 aclp_force_2_7 '
		   'aclp_force_3_4 aclp_force_4_5 aclp_force_5_6 aclp_force_6_7 '
  []
  [tlp_force]
    type = CSV
    file_base = tlp_force_
    execute_on = timestep_end
    show = 'tlp_force_1_2 tlp_force_1_3 tlp_force_1_4 tlp_force_1_5 '
		   'tlp_force_1_6 tlp_force_1_7 tlp_force_2_3 tlp_force_2_7 '
		   'tlp_force_3_4 tlp_force_4_5 tlp_force_5_6 tlp_force_6_7 '
  []
[]
