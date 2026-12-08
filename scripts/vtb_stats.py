#!/usr/bin/env python3
"""VTB statistics from doc/summary.csv.

Prints the share of models that use MOOSE-based codes and the share that can
run on a personal computer, and generates a pie chart of model counts by
reactor type and a line plot of the cumulative number of models by fiscal year
(a model spanning multiple fiscal years is counted in the first one).

Usage: python scripts/vtb_stats.py [-o PIE_OUTPUT] [--cumulative-output OUTPUT] [--show]
"""
import argparse
import csv
import sys
from datetime import datetime
from collections import Counter
from pathlib import Path

import matplotlib

import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "python"))
CSV_PATH = ROOT / "doc" / "summary.csv"

# NRIC palette (doc/content/css/vtb_theme.css) plus lighter/slate variants of
# the NRIC hues, since there are more reactor types than NRIC colors.
# Each type keeps a fixed color (color follows the entity, not its rank).
NRIC_BLUE = "#006e97"
NRIC_DARK_BLUE = "#122736"
NRIC_TEAL = "#00bfb2"
NRIC_DARK_TEAL = "#00555e"
NRIC_YELLOW = "#e3e935"
COLORS = {
    "HTGR": NRIC_BLUE,
    "MSR": NRIC_TEAL,
    "microreactor": NRIC_DARK_TEAL,
    "SFR": NRIC_DARK_BLUE,
    "PB-FHR": NRIC_YELLOW,
    "LWR": "#4fa3c7",  # light NRIC blue
    "LFR": "#8fe0d8",  # light NRIC teal
    "Other": "#5b7184",  # slate (NRIC dark blue, lightened)
}
# Label text color on wedges: white on dark fills, NRIC dark blue on light fills
LIGHT_FILLS = {NRIC_TEAL, NRIC_YELLOW}

# NRIC fonts (doc/content/css/vtb_theme.css): Montserrat body, Josefin Sans headings
plt.rcParams["font.family"] = "sans-serif"
plt.rcParams["font.sans-serif"] = [
    "Montserrat", "Josefin Sans", "Helvetica Neue", "Helvetica", "Arial", "DejaVu Sans",
]
# Types with a single model are folded into "Other" to keep the chart readable
MIN_COUNT = 2
# Wedges smaller than this fraction of the pie get an outside label with an arrow
INSIDE_FRACTION = 0.10
DISPLAY_NAMES = {"microreactor": "MR"}
LABEL_SIZE, COUNT_SIZE, LABEL_WEIGHT = 12, 9, "bold"
COUNT_OFFSET_PT = 14  # distance of the count below its label, in points


def load_counts(path=CSV_PATH):
    counts, unspecified = Counter(), 0
    with open(path, newline="") as f:
        for row in csv.DictReader(f):
            rtype = row["reactor_type"].strip()
            if rtype in ("", "-"):
                unspecified += 1
            else:
                counts[rtype] += 1
    grouped = Counter()
    for k, v in counts.items():
        grouped[k if v >= MIN_COUNT else "Other"] += v
    return grouped, unspecified


# Codes in the summary.csv "codes_used" column, categorized as MOOSE-based or not.
# Every code in the CSV must be in one of these sets (or be a MOOSE_* module);
# a new, uncategorized code makes print_stats() raise an error.
MOOSE_CODES = {
    "BISON", "BlueCrab", "Cardinal", "DireWolf", "Griffin", "Grizzly",
    "MASTODON", "Pronghorn", "RELAP-7", "SAM", "Sabertooth", "Salamander", "Sockeye", "TMAP8",
}
MOOSE_MODULE_PREFIX = "MOOSE_"  # MOOSE modules, e.g. MOOSE_HeatTransfer
NON_MOOSE_CODES = {"MCC3", "MCNP", "Nek5000", "NekRS", "OpenMC", "Serpent_2", "Shift"}
NO_CODE = {"-", ""}  # placeholder when a model lists no code


def is_moose_code(code):
    """True/False for a categorized code; raises ValueError for an unknown one."""
    if code in MOOSE_CODES or code.startswith(MOOSE_MODULE_PREFIX):
        return True
    if code in NON_MOOSE_CODES:
        return False
    raise ValueError(
        f"Code '{code}' in {CSV_PATH.name} is not categorized as MOOSE-based or not. "
        "Add it to MOOSE_CODES or NON_MOOSE_CODES in scripts/vtb_stats.py."
    )


def codes_of(row):
    """The codes listed for a model, excluding the '-' placeholder."""
    codes = [c.strip() for c in row["codes_used"].split(";")]
    return [c for c in codes if c not in NO_CODE]


def print_stats(path=CSV_PATH):
    """Print % of models using a MOOSE-based code and % runnable on a workstation."""
    with open(path, newline="") as f:
        rows = list(csv.DictReader(f))
    n = len(rows)
    # Categorize every code (a list, not a short-circuiting any()) so that an
    # uncategorized code anywhere in the CSV raises an error
    moose = sum(any([is_moose_code(c) for c in codes_of(r)]) for r in rows)
    # "Workstation" in computing_needs means a personal computer is sufficient
    # (models listed as "Workstation;HPC" can run on either)
    pc = sum("Workstation" in r["computing_needs"] for r in rows)
    print(f"Total models: {n}")
    print(f"Models using MOOSE-based codes: {moose} ({100 * moose / n:.1f}%)")
    print(f"Models runnable on a personal computer: {pc} ({100 * pc / n:.1f}%)")


def make_cumulative_plot(output, path=CSV_PATH):
    """Line plot of the cumulative number of models vs. fiscal year (via VTBPlot)."""
    from virtual_test_bed.plotting import VTBPlot  # imported late: it sets global rcParams

    per_year = Counter()
    with open(path, newline="") as f:
        for row in csv.DictReader(f):
            fy = row["fiscal_year"].split(";")[0].strip()
            if fy.isdigit():
                per_year[int(fy)] += 1
    years = list(range(min(per_year), max(per_year) + 1))
    cumulative = np.cumsum([per_year[y] for y in years])

    plot = VTBPlot("Fiscal year", "Cumulative number of models")
    plot.plot(years, cumulative, marker="o", color=NRIC_BLUE)
    for y, c in zip(years, cumulative):
        plot.ax.annotate(str(c), (y, c), xytext=(0, 8), textcoords="offset points",
                         ha="center", fontsize=9)
    plot.ax.set_xticks(years)
    plot.set_ylim(0, cumulative[-1] * 1.12)
    plot.finish(output)
    print(f"Wrote {output}")


def make_reactor_plot(output, show=False):
    counts, _ = load_counts()
    # Largest wedges first (top half), then the smallest ones grouped together
    # so they end up centered on the bottom of the pie.
    big = ["HTGR", "MSR"]
    small = ["PB-FHR", "LWR", "Other", "LFR"]
    rest = ["SFR", "microreactor"]
    labels = [k for k in big + small + rest if k in counts]
    values = [counts[k] for k in labels]
    total = sum(values)

    # Rotate so the middle of the small-wedge block sits at 6 o'clock
    small_vals = [counts[k] for k in small if k in counts]
    before = sum(values[: labels.index(small[0])])
    mid_deg = 360 * (before + sum(small_vals) / 2) / total  # clockwise from start
    startangle = 90 + (mid_deg - 180)

    fig, ax = plt.subplots(figsize=(7, 6.5))
    wedges, _ = ax.pie(
        values,
        colors=[COLORS.get(k, "#8c8c8c") for k in labels],
        startangle=startangle,
        counterclock=False,
        wedgeprops=dict(edgecolor="white", linewidth=2),
    )
    # Round joins keep the white outline from spiking past thin wedge tips
    for wedge in wedges:
        wedge.set_joinstyle("round")

    # Outside labels for the small wedges: evenly spaced in a row below the pie
    # (ordered by wedge position so the arrows never cross)
    info = []
    for wedge, label, value in zip(wedges, labels, values):
        ang = np.deg2rad((wedge.theta1 + wedge.theta2) / 2)
        info.append((label, value, np.cos(ang), np.sin(ang)))
    outside = sorted((i for i in info if i[1] / total < INSIDE_FRACTION),
                     key=lambda i: i[2])
    row_x = np.linspace(-0.9, 0.9, len(outside))
    row_pos = {i[0]: (px, -1.3) for i, px in zip(outside, row_x)}

    for label, value, x, y in info:
        name = DISPLAY_NAMES.get(label, label)
        if label in row_pos:
            color = NRIC_DARK_BLUE
            pos = row_pos[label]
            ax.annotate(
                "", xy=(0.95 * x, 0.95 * y), xytext=(pos[0], pos[1] + 0.1),
                arrowprops=dict(arrowstyle="-", color=NRIC_DARK_BLUE,
                                linewidth=1, shrinkA=0, shrinkB=0),
            )
        else:
            color = NRIC_DARK_BLUE if COLORS[label] in LIGHT_FILLS else "white"
            pos = (0.62 * x, 0.62 * y)
        ax.text(*pos, name, ha="center", va="center", fontsize=LABEL_SIZE,
                fontweight=LABEL_WEIGHT, color=color)
        ax.annotate(
            str(value), xy=pos, xytext=(0, -COUNT_OFFSET_PT),
            textcoords="offset points", ha="center", va="center",
            fontsize=COUNT_SIZE, fontweight=LABEL_WEIGHT, color=color,
        )
    ax.set(xlim=(-1.25, 1.25), ylim=(-1.55, 1.15))
    ax.set_title("Models by Reactor Type", fontsize=16, fontweight="bold",
                 color=NRIC_DARK_BLUE, pad=26)
    ax.text(0.5, 1.01, f"Total Models: {total} ({datetime.now():%B %Y})",
            transform=ax.transAxes, ha="center", va="bottom",
            fontsize=11, color=NRIC_DARK_BLUE)
    fig.tight_layout()
    fig.savefig(output, dpi=200, bbox_inches="tight")
    print(f"Wrote {output}")
    if show:
        plt.show()


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("-o", "--output", default="reactor_breakdown.png")
    p.add_argument("--cumulative-output", default="cumulative_models.png")
    p.add_argument("--show", action="store_true")
    a = p.parse_args()
    if not a.show:
        matplotlib.use("Agg")
    print_stats()
    make_reactor_plot(a.output, a.show)
    # After the pie chart: VTBPlot changes global matplotlib styling
    make_cumulative_plot(a.cumulative_output)
