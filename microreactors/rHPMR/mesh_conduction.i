# =============================================================================
# realistic Heat Pipe-cooled MicroReactor conduction mesh
# Authors : Namjae Choi, Mustafa Jaradat, Vincent Laboure, Jason Christensen,
#	Alex Nellis, Stefano Terlizzi
# Comments : Identical to the neutronics mesh without the heat pipes and 
#	reflector gap
# =============================================================================
[Mesh]
  [input]
    type = FileMeshGenerator
    file = mesh_in.e
  []
  [delete]
    type = BlockDeletionGenerator
    input = input
    block = 'HTPIPE GAP'
  []
[]