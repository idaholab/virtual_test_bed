# Griffin Open Xe-100 Model and Results

!tag name=Griffin Open Xe-100 Model
     description=Generation of local reactivity coefficients using IQS method in Griffin.
     image=https://mooseframework.inl.gov/virtual_test_bed/media/htgr/open-xe100/ss_flux_distributions.png
     pairs=reactor_type:HTGR
                       reactor:open-xe100
                       geometry:core
                       simulation_type:neutronics
                       transient:steady_state;null;reactivity_maneuver
                       codes_used:Griffin
                       computing_needs:Workstation
                       fiscal_year:2021
                       institution:INL
                       sponsor:NEAMS

!vtb_model_summary
  contributor_names=Ryan Stewart
  contributor_emails=ryan.stewart@inl.gov
  github_url=https://github.com/idaholab/virtual_test_bed/tree/main/htgr/open-xe100

!vtb_model_nav
    [Model](open-xe100/open-xe100_model.md)
    [Steady-State](open-xe100/open-xe100_ss.md)
    [Null Transient](open-xe100/open-xe100_null.md)
    [IQS Transient](open-xe100/open-xe100_iqs.md)
    [PKE Transient](open-xe100/open-xe100_pke.md)
    [Results](open-xe100/open-xe100_results.md)
