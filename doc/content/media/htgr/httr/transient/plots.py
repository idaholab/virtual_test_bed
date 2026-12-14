"""Recreate the five-panel HTTR LOFC results figure.

The script consumes the CSV files written by ``A02b_Griffin.i``,
``C02_Pronghorn.i``, and the Griffin depletion output.
"""

from __future__ import annotations

import argparse
from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd


def column(frame: pd.DataFrame, *names: str) -> pd.Series:
    """Return the first matching column, with a useful error if absent."""
    for name in names:
        if name in frame:
            return frame[name]
    raise KeyError(f"None of {names!r} found in columns: {list(frame)}")


def time_column(frame: pd.DataFrame) -> pd.Series:
    return column(frame, "time", "Time")


def load_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--results", type=Path, default=Path("results/A02b.csv"))
    parser.add_argument("--pronghorn", type=Path, default=Path("LOFC2.csv"))
    parser.add_argument(
        "--densities",
        type=Path,
        default=Path("A02b_Griffin_out_Mat_1_number_densities.csv"),
    )
    parser.add_argument("--output", type=Path, default=Path("Results.png"))
    return parser.parse_args()


def main() -> None:
    args = load_args()
    results = pd.read_csv(args.results)
    pronghorn = pd.read_csv(args.pronghorn)
    densities = pd.read_csv(args.densities)

    plt.rcParams.update(
        {
            "font.size": 7,
            "axes.titlesize": 9,
            "axes.labelsize": 7,
            "xtick.labelsize": 6,
            "ytick.labelsize": 6,
            "legend.fontsize": 6,
        }
    )
    fig = plt.figure(figsize=(7.4, 6.95))
    # Match the panel placement of the original 740 x 695 pixel figure.
    ax_atoms = fig.add_axes((56 / 740, (695 - 219) / 695, 230 / 740, 182 / 695))
    ax_rho = fig.add_axes((414 / 740, (695 - 219) / 695, 230 / 740, 182 / 695))
    ax_temp = fig.add_axes((56 / 740, (695 - 442) / 695, 230 / 740, 183 / 695))
    ax_flow = fig.add_axes((414 / 740, (695 - 442) / 695, 230 / 740, 183 / 695))
    ax_power = fig.add_axes((56 / 740, (695 - 664) / 695, 588 / 740, 182 / 695))

    t_density = time_column(densities)
    # Convert the depletion output to the total inventory normalization used
    # by the published figure.
    inventory_scale = 1.0e27
    ax_atoms.plot(t_density, column(densities, "I135", "I-135") * inventory_scale, label="Iodine 135")
    ax_atoms.plot(t_density, column(densities, "XE135", "Xe135", "XE-135") * inventory_scale, label="Xenon 135")
    ax_atoms.set_title("1. Nuclide Inventory Over Time")
    ax_atoms.set_xlabel("Time (s)")
    ax_atoms.set_ylabel("Nuclide inventory (atoms)")
    ax_atoms.legend(loc="center left", bbox_to_anchor=(1.01, 0.5), frameon=False)

    t_results = time_column(results)
    ax_rho.plot(t_results, column(results, "pp_reactivity_fuel", "reactivity_fuel"), label="Fuel")
    ax_rho.plot(t_results, column(results, "pp_reactivity_total", "reactivity_total"), label="Total")
    ax_rho.plot(t_results, column(results, "pp_xenon_reactivity", "xenon_reactivity"), label="ΔXenon")
    ax_rho.plot(t_results, column(results, "pp_reactivity_modr", "reactivity_modr"), label="Moderator")
    ax_rho.set_title("2. Reactivity over time")
    ax_rho.set_xlabel("Time (s)")
    ax_rho.set_ylabel("Reactivity (dollars)")
    ax_rho.legend(loc="center left", bbox_to_anchor=(1.01, 0.5), frameon=False)

    t_pronghorn = time_column(pronghorn)
    ax_temp.plot(t_pronghorn, column(pronghorn, "T_mod_avg", "T_mod"), label="Moderator")
    ax_temp.plot(t_pronghorn, column(pronghorn, "T_fuelCompact_avg", "Tfuel"), label="Fuel Compact")
    ax_temp.plot(t_pronghorn, column(pronghorn, "T_fuelBlock_avg", "TfuelBlock"), label="Fuel Block")
    ax_temp.set_title("3. Average Temperatures over time")
    ax_temp.set_xlabel("Time (s)")
    ax_temp.set_ylabel("Temperature (K)")
    ax_temp.legend(loc="center left", bbox_to_anchor=(1.01, 0.5), frameon=False)

    flow_window = t_pronghorn <= 300
    ax_flow.plot(t_pronghorn[flow_window], column(pronghorn, "inlet_mfr")[flow_window], label="Inlet mfr")
    ax_flow.plot(t_pronghorn[flow_window], column(pronghorn, "outlet_mfr")[flow_window], label="Outlet mfr")
    ax_flow.set_title("4. Mass Flow rates over time")
    ax_flow.set_xlabel("Time (s)")
    ax_flow.set_ylabel("Mass flow rate (kg/s)")
    ax_flow.set_xlim(0, 300)
    ax_flow.legend(loc="center left", bbox_to_anchor=(1.01, 0.5), frameon=False)

    ax_power.semilogy(t_results, column(results, "power"), label="Power")
    ax_power.semilogy(t_results, column(results, "fission_power"), label="Fission Power")
    ax_power.set_title("5. Power over time")
    ax_power.set_xlabel("Time (s)")
    ax_power.set_ylabel("Power (W)")
    ax_power.legend(loc="center left", bbox_to_anchor=(1.01, 0.5), frameon=False)

    for axis in (ax_atoms, ax_rho, ax_temp, ax_flow, ax_power):
        axis.grid(True, color="0.9", linewidth=0.5)
        axis.tick_params(pad=1)
        axis.set_title(axis.get_title(), pad=2)
        axis.xaxis.labelpad = 1
        axis.yaxis.labelpad = 1

    fig.suptitle("Simulation Results", fontweight="bold", fontsize=10)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(args.output, dpi=100)


if __name__ == "__main__":
    main()
