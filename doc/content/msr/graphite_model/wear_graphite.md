# Wear analysis

!tag name=Wear effects on graphite in MSR
     description=Wear effects on graphite in MSR
     image=https://mooseframework.inl.gov/virtual_test_bed/media/msr/graphite_model/wear/4_block.png
     pairs=reactor_type:MSR
           reactor:gFHR
           geometry:reflector
           simulation_type:multiphysics
           transient:transient
           codes_used:MOOSE_Combined
           computing_needs:HPC
           fiscal_year:2025
           sponsor:NRC
           institution:INL

!vtb_model_summary github_url=https://github.com/idaholab/virtual_test_bed/tree/main/msr/graphite_model/wear
                   contributor_names=V Prithivirajan;Ben Spencer
                   contributor_emails=veerappan.prithivirajan@inl.gov;benjamin.spencer@inl.gov

!vtb_model_nav
    [Baseline simulation with combined thermal and radiation effects](graphite_model/baseline.md)
    [Simulation with a pit profile](graphite_model/pit_profile.md)
    [Simulation with a groove profile](graphite_model/groove_profile.md)

Wear of graphite components used in MSRs can occur due to abrasion and erosion mechanisms. In
the pebble-bed MSRs design, graphite fuel pebbles can rub against each other and reactor structures due to
coolant circulation and pebble cycling, which can result in material loss and surface defects. Additionally,
wear might occur due to the circulation of dust/particulates carried by molten salt from other areas of the
reactor.
The severity of wear is influenced by various factors, including temperature, environment, and the presence
of lubricants. For instance, tribological studies have shown that wear and friction are more pronounced at
lower temperatures and in dry conditions. Conversely, higher temperature environments with molten salt,
such as FLiBe, significantly reduce friction and wear rates, highlighting the protective role of the salt. A
detailed review can be found in reference ([!citep](Prithivi2024)).

The impact of wear extends beyond material loss, as it can introduce surface defects that act as stress concentrators, potentially leading to structural failure. These defects, formed over the component’s lifetime, can compromise the integrity and performance of graphite components in MSRs. In this section, workflows and input files are provided to perform wear analysis with idealized pit and groove profiles.

In pebble-bed MSRs, the graphite reflector is composed of numerous modular blocks. This study primarily focuses on the blocks forming the inner surface of the reflector, where the pebbles slide over them. These blocks are assembled using interlocking mechanisms such as keys or dowels. A schematic of an individual reflector block is shown in [block].

!media msr/graphite_model/wear/4_block.png
      id=block
      style=width:50%
      caption= (a) A top section view of the side reflector, and (b) a schematic of a single reflector block with geometrical parameters.
