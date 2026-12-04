# HTTR Loss-of-Forced-Cooling Transient

This directory contains the coupled HTTR loss-of-forced-cooling model documented in
`doc/content/htgr/httr/transient.md`.

- `case/` contains the steady-state initialization and transient simulation inputs.
- `supporting_files/` contains the tracked proxy mesh, Xenon cross-section and decay
  data, and `compact_mesh.i`, which generates the ignored `compact_mesh_in.e`
  fuel-pin mesh.

Run the steady-state inputs before the corresponding transient inputs. In particular,
`C01_Pronghorn.i` generates `case/LOFC2_Steady.e`, which `C02_Pronghorn.i` consumes.
The generated Exodus file and restart/output directories are intentionally not tracked.

## Plotting

After a transient run, the five-panel results figure can be regenerated with
the checked-in Matplotlib script:

```bash
python doc/content/media/htgr/httr/transient/plots.py \
  --results htgr/httr/lofc_transient/case/results/A02b.csv \
  --pronghorn htgr/httr/lofc_transient/case/LOFC2.csv \
  --densities htgr/httr/lofc_transient/case/A02b_Griffin_out_Mat_1_number_densities.csv \
  --output doc/content/media/htgr/httr/transient/Results.png
```
