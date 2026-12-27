#!/usr/bin/env python3
"""Day 8 helper: Floorplan area, core/die dimensions, and utilization calculator."""

import math


def compute_floorplan(
    name: str,
    stdcell_area_um2: float,
    macro_area_um2: float,
    halo_overhead_um2: float,
    utilization: float,
    aspect_ratio_h_over_w: float = 1.0,
    core_margin_um: float = 10.0,
) -> None:
    core_stdcell_area = stdcell_area_um2 / utilization
    core_area = core_stdcell_area + macro_area_um2 + halo_overhead_um2
    core_w = math.sqrt(core_area / aspect_ratio_h_over_w)
    core_h = core_w * aspect_ratio_h_over_w
    die_w = core_w + 2 * core_margin_um
    die_h = core_h + 2 * core_margin_um
    die_area = die_w * die_h

    print(f"--- {name} ---")
    print(f"  Std-cell area   : {stdcell_area_um2:,.1f} um^2  (target util: {utilization*100:.0f}%)")
    print(f"  Macro + halo    : {macro_area_um2:,.1f} + {halo_overhead_um2:,.1f} um^2")
    print(f"  Core area       : {core_area:,.1f} um^2  ({core_w:.1f} x {core_h:.1f} um, AR={aspect_ratio_h_over_w})")
    print(f"  Die area        : {die_area:,.1f} um^2  ({die_w:.1f} x {die_h:.1f} um, margin={core_margin_um} um)")
    print(f"  Core/Die ratio  : {core_area / die_area * 100:.1f}%")
    print()


def main() -> None:
    compute_floorplan("Small logic block (60% util, square)", 40_000, 0, 0, 0.60, 1.0, 10.0)
    compute_floorplan("Same block pushed to 80% util (tight!)", 40_000, 0, 0, 0.80, 1.0, 10.0)
    compute_floorplan("Block + 2 SRAM macros + halo (65% util)", 60_000, 28_000, 6_000, 0.65, 1.0, 15.0)
    compute_floorplan("Rectangular core (AR=0.5, wider block)", 60_000, 28_000, 6_000, 0.65, 0.5, 15.0)


if __name__ == "__main__":
    main()
