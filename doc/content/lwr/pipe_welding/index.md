# Multi-Pass Pipe Welding and Cooldown Residual Stress Model

!tag name=Multi-Pass Pipe Welding and Cooldown Residual Stress Model
     description=Grizzly 3D thermomechanical model of an 8-pass girth weld in a 40 mm thick pipe wall, followed by cooldown, for weld residual stresses
     image=https://mooseframework.inl.gov/virtual_test_bed/media/lwr/pipe_welding/fig3_vonmises_after_cooldown.png
     pairs=reactor_type:LWR
                       geometry:pipe_weld
                       simulation_type:component_analysis;thermo_mechanics
                       input_features:element_activation;restart
                       transient:welding;cooldown
                       codes_used:Grizzly;MOOSE_Solid_Mechanics;MOOSE_HeatTransfer
                       computing_needs:Workstation
                       V_and_V:demonstration
                       open_source:partially
                       fiscal_year:2026
                       institution:ANL
                       sponsor:NRC

!vtb_model_summary github_url=https://github.com/idaholab/virtual_test_bed/tree/main/lwr/pipe_welding
                   contributor_names=Bipul Barua;Cheng-Hau Yang
                   contributor_emails=barau@anl.gov;chenghau.yang@anl.gov
                   contributor_roles=Model development;VTB integration and validation
                   vv_summary=Through-thickness axial residual stresses compared with the measurements and analysis of the R5 sample problem by Barua and Messner (2024), see [the welding page](pipe_welding_welding.md)
                   acknowledgment=This work was sponsored by the U.S. Nuclear Regulatory Commission (NRC), Office of Nuclear Regulatory Research (RES).

## High Level Summary of Model

Welding introduces residual stresses that affect the integrity of pressure-retaining components
in light water reactors, including the primary piping and the welds connecting it to the reactor
pressure vessel. Welding residual stresses result from strongly non-uniform heating and cooling
during welding, in combination with temperature-dependent plasticity of the weld and base metal.
They are a key input to integrity assessments of welded components.

This demonstration case models a 3D multi-pass welding and cooldown simulation with element
activation and restart. The residual stress field it computes can be used as the initial state of
structural integrity assessments, such as the
[reactor pressure vessel probabilistic fracture mechanics model](lwr/rpv_fracture/index.md).

### Model Background

The model is based on the eight-pass circumferential weld simulation of a Type 316H stainless
steel cylindrical vessel with a 40 mm thick wall described by [!citet](barua2024assessment). The
study adapted a sample problem from the R5 procedure and modeled progressive weld-metal
deposition with a moving ellipsoidal heat source. The authors compared their predicted
through-thickness axial residual-stress profiles with the experimental measurements and numerical
results reported in R5.

The VTB example implements the model in BlackBear in two stages:

1. +Welding+: Eight weld passes are deposited one after another from t = 0 to 9625 s.
2. [+Cooldown+](pipe_welding_cooldown.md): The analysis restarts from the final welding state,
   releases the welding clamps, and cools the pipe to ambient temperature from t = 9625 to
   720000 s.

The welding stage is a coupled transient heat-conduction and quasi-static solid-mechanics
analysis. The heat input of the welding torch is represented by a moving ellipsoidal heat source
that follows the torch path, and the deposition of weld metal by progressively activating the
elements of each weld pass as the torch passes over them.

!vtb_model_nav
    [Stage 1: 3D Multi-Pass Welding Model](pipe_welding/pipe_welding_welding.md)
    [Stage 2: 3D Cooldown Model](pipe_welding/pipe_welding_cooldown.md)
