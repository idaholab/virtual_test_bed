[Mesh]
  type = NekRSMesh
  volume = true
[]

[Problem]
  type = NekRSProblem
  casename = 'cavity'
  [FieldTransfers]
    [T]
      type = NekFieldVariable
      direction = from_nek
      field = temperature
    []
  []
[]

[AuxVariables]
  [Nu]
    family = LAGRANGE
    order = FIRST
  []
[]

[AuxKernels]
  [compute_Nu]
    type = ParsedAux
    variable = Nu
    coupled_variables = 'T'
    expression = '1/T'
  []
[]

[Executioner]
  type = Transient
  [TimeStepper]
    type = NekTimeStepper
  []
[]

[Postprocessors]
  [Nu_avg]
    type = SideAverageValue
    variable = Nu
    boundary = 7
  []
  [heat_source]
    type = NekHeatFluxIntegral
    boundary = '7'
  []
  [heat_sink]
    type = NekHeatFluxIntegral
    boundary = '1 2 3 4 5 6'
  []
[]

[Outputs]
  #exodus=true
  csv=true
  time_step_interval = 100
[]

