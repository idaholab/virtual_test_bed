# Heat-conduction mesh for the seven-assembly ABR-1000 bowing model.
# sqrt(3) / 2 is by how much flat to flat is smaller than corner to corner
f = '${fparse sqrt(3) / 2}'

# units are cm - do not forget to convert to meter
outer_duct_out = 15.71 # outer flat-to-flat duct dimension
outer_duct_in = 14.922 # inner flat-to-flat duct dimension
inter_wrapper_width = 0.432
height = 477.52

# discretization
n_ax = 50
ns = 10
duct_intervals_perishperic = '4 4'

[Mesh]
  [A00]
    type = PolygonConcentricCircleMeshGenerator
    num_sides = 6
    num_sectors_per_side = '${ns} ${ns} ${ns} ${ns} ${ns} ${ns}'
    background_intervals = 1
    background_block_ids = '12'
    background_block_names = 'porous_flow_00'
    polygon_size = '${fparse outer_duct_out / 2 + inter_wrapper_width / 2}'
    duct_sizes = '${fparse outer_duct_in / f /2} ${fparse outer_duct_out / f / 2}'
    duct_intervals = ${duct_intervals_perishperic}
    duct_block_names = 'duct_wall inter_wrapper'
    create_outward_interface_boundaries = false
  []

  [A01]
    type = PolygonConcentricCircleMeshGenerator
    num_sides = 6
    num_sectors_per_side = '${ns} ${ns} ${ns} ${ns} ${ns} ${ns}'
    background_intervals = 1
    background_block_ids = '13'
    background_block_names = 'porous_flow_01'
    polygon_size = '${fparse outer_duct_out / 2 + inter_wrapper_width / 2}'
    duct_sizes = '${fparse outer_duct_in / f /2} ${fparse outer_duct_out / f / 2}'
    duct_intervals = ${duct_intervals_perishperic}
    duct_block_names = 'duct_wall  inter_wrapper'
    create_outward_interface_boundaries = false
  []

  [A02]
    type = PolygonConcentricCircleMeshGenerator
    num_sides = 6
    num_sectors_per_side = '${ns} ${ns} ${ns} ${ns} ${ns} ${ns}'
    background_intervals = 1
    background_block_ids = '14'
    background_block_names = 'porous_flow_02'
    polygon_size = '${fparse outer_duct_out / 2 + inter_wrapper_width / 2}'
    duct_sizes = '${fparse outer_duct_in / f /2} ${fparse outer_duct_out / f / 2}'
    duct_intervals = ${duct_intervals_perishperic}
    duct_block_names = 'duct_wall  inter_wrapper'
    create_outward_interface_boundaries = false
  []

  [A03]
    type = PolygonConcentricCircleMeshGenerator
    num_sides = 6
    num_sectors_per_side = '${ns} ${ns} ${ns} ${ns} ${ns} ${ns}'
    background_intervals = 1
    background_block_ids = '15'
    background_block_names = 'porous_flow_03'
    polygon_size = '${fparse outer_duct_out / 2 + inter_wrapper_width / 2}'
    duct_sizes = '${fparse outer_duct_in / f /2} ${fparse outer_duct_out / f / 2}'
    duct_intervals = ${duct_intervals_perishperic}
    duct_block_names = 'duct_wall  inter_wrapper'
    create_outward_interface_boundaries = false
  []

  [A04]
    type = PolygonConcentricCircleMeshGenerator
    num_sides = 6
    num_sectors_per_side = '${ns} ${ns} ${ns} ${ns} ${ns} ${ns}'
    background_intervals = 1
    background_block_ids = '16'
    background_block_names = 'porous_flow_04'
    polygon_size = '${fparse outer_duct_out / 2 + inter_wrapper_width / 2}'
    duct_sizes = '${fparse outer_duct_in / f /2} ${fparse outer_duct_out / f / 2}'
    duct_intervals = ${duct_intervals_perishperic}
    duct_block_names = 'duct_wall  inter_wrapper'
    create_outward_interface_boundaries = false
  []

  [A05]
    type = PolygonConcentricCircleMeshGenerator
    num_sides = 6
    num_sectors_per_side = '${ns} ${ns} ${ns} ${ns} ${ns} ${ns}'
    background_intervals = 1
    background_block_ids = '17'
    background_block_names = 'porous_flow_05'
    polygon_size = '${fparse outer_duct_out / 2 + inter_wrapper_width / 2}'
    duct_sizes = '${fparse outer_duct_in / f /2} ${fparse outer_duct_out / f / 2}'
    duct_intervals = ${duct_intervals_perishperic}
    duct_block_names = 'duct_wall  inter_wrapper'
    create_outward_interface_boundaries = false
  []

  [A06]
    type = PolygonConcentricCircleMeshGenerator
    num_sides = 6
    num_sectors_per_side = '${ns} ${ns} ${ns} ${ns} ${ns} ${ns}'
    background_intervals = 1
    background_block_ids = '18'
    background_block_names = 'porous_flow_06'
    polygon_size = '${fparse outer_duct_out / 2 + inter_wrapper_width / 2}'
    duct_sizes = '${fparse outer_duct_in / f /2} ${fparse outer_duct_out / f / 2}'
    duct_intervals = ${duct_intervals_perishperic}
    duct_block_names = 'duct_wall  inter_wrapper'
    create_outward_interface_boundaries = false
  []

  [pattern]
    type = PatternedHexMeshGenerator
    inputs = 'A00 A01 A02 A03 A04 A05 A06'
    pattern = '5 4 ;
              6 0 3 ;
               1 2'
    pattern_boundary = none
  []

  [extrude]
    type = AdvancedExtruderGenerator
    direction = '0 0 1'
    input = pattern
    heights = '${height}'
    num_layers = '${n_ax}'
  []

  [inlet_interwrapper]
    type = ParsedGenerateSideset
    input = extrude
    combinatorial_geometry = 'abs(z) < 1e-6'
    included_subdomains = 'inter_wrapper duct_wall'
    normal = '0 0 -1'
    new_sideset_name = inlet_interwrapper
  []

  [outlet_interwrapper]
    type = ParsedGenerateSideset
    input = inlet_interwrapper
    included_subdomains = 'inter_wrapper duct_wall'
    combinatorial_geometry = 'abs(z - ${fparse height}) < 1e-6'
    normal = '0 0 1'
    new_sideset_name = outlet_interwrapper
  []

  # turn into meters
  [scale]
    type = TransformGenerator
    vector_value = '0.01 0.01 0.01'
    transform = SCALE
    input = outlet_interwrapper
  []

  [new_wall_boundary_00]
    type = SideSetsBetweenSubdomainsGenerator
    input = scale
    new_boundary = 'scm_interface_00'
    primary_block = 'duct_wall'
    paired_block = 'porous_flow_00'
  []

  [new_wall_boundary_01]
    type = SideSetsBetweenSubdomainsGenerator
    input = new_wall_boundary_00
    new_boundary = 'scm_interface_01'
    primary_block = 'duct_wall'
    paired_block = 'porous_flow_01'
  []

  [new_wall_boundary_02]
    type = SideSetsBetweenSubdomainsGenerator
    input = new_wall_boundary_01
    new_boundary = 'scm_interface_02'
    primary_block = 'duct_wall'
    paired_block = 'porous_flow_02'
  []

  [new_wall_boundary_03]
    type = SideSetsBetweenSubdomainsGenerator
    input = new_wall_boundary_02
    new_boundary = 'scm_interface_03'
    primary_block = 'duct_wall'
    paired_block = 'porous_flow_03'
  []

  [new_wall_boundary_04]
    type = SideSetsBetweenSubdomainsGenerator
    input = new_wall_boundary_03
    new_boundary = 'scm_interface_04'
    primary_block = 'duct_wall'
    paired_block = 'porous_flow_04'
  []

  [new_wall_boundary_05]
    type = SideSetsBetweenSubdomainsGenerator
    input = new_wall_boundary_04
    new_boundary = 'scm_interface_05'
    primary_block = 'duct_wall'
    paired_block = 'porous_flow_05'
  []

  [new_wall_boundary_06]
    type = SideSetsBetweenSubdomainsGenerator
    input = new_wall_boundary_05
    new_boundary = 'scm_interface_06'
    primary_block = 'duct_wall'
    paired_block = 'porous_flow_06'
  []

  [delete_assemblies]
    type = BlockDeletionGenerator
    block = 'porous_flow_00 porous_flow_01 porous_flow_02 porous_flow_03 porous_flow_04 porous_flow_05 porous_flow_06'
    input = 'new_wall_boundary_06'
  []
[]
