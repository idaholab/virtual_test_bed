#set dimensional scales
#Ra = 1e8
dT = 1.140e-02
U = 4.128e-02

dz = 0.0064873 #non dimensional mesh extrusion distance
L = 4.572      #length scale (cavity length)
T0 = 300       #refernce temperature
rho = 1.1614   #air density
Cp = 1007      #air specefic heat
k = 0.0262     #air thermal conductivity

[Mesh]
  type = NekRSMesh
  volume = true
  scaling = ${L}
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
    [P]
      type = NekFieldVariable
      direction = from_nek
      field = pressure
    []
    [vel_x]
      type = NekFieldVariable
      direction = from_nek
      field = velocity_x
    []
    [vel_y]
      type = NekFieldVariable
      direction = from_nek
      field = velocity_y
    []
    [vel_z]
      type = NekFieldVariable
      direction = from_nek
      field = velocity_z
    []
  []
  [Dimensionalize]
    L = ${L}
    U = ${U}
    T = ${T0}
    dT = ${dT}
    rho = ${rho}
    Cp = ${Cp} 
  []
[]

[Executioner]
  type = Transient
  [TimeStepper]
    type = NekTimeStepper
  []
[]

[Postprocessors]
  [heat_source]
    type = NekHeatFluxIntegral
    boundary = '7'
  []
  [heat_sink]
    type = NekHeatFluxIntegral
    boundary = '2'
  []
  [T_max_bottom]
    type = NekSideExtremeValue
    field = temperature
    boundary = 3
  []
  [T_max_top]
    type = NekSideExtremeValue
    field = temperature
    boundary = 4
  []
  [T_max_cylinder]
    type = NekSideExtremeValue
    field = temperature
    boundary = 7
  []
  [T_min]
    type = NekVolumeExtremeValue
    field = temperature
    value_type = min
  []
  [vx_max]
    type = NekVolumeExtremeValue
    field = velocity_x
    value_type = max
  []
  [vx_min]
    type = NekVolumeExtremeValue
    field = velocity_x
    value_type = min
  []
  [vy_max]
    type = NekVolumeExtremeValue
    field = velocity_y
    value_type = max
  []
  [vy_min]
    type = NekVolumeExtremeValue
    field = velocity_y
    value_type = min
  []
  [vz_max]
    type = NekVolumeExtremeValue
    field = velocity_z
    value_type = max
  []
  [vz_min]
    type = NekVolumeExtremeValue
    field = velocity_z
    value_type = min
  []
  [max_yp]
    type = NekYPlus
    boundary = '2 3 4 7'
    mesh = 'fluid'
  []
[]

[Outputs]
  csv=true
  time_step_interval = 1000
[]

