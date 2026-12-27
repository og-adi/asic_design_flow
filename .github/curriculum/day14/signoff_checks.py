#!/usr/bin/env python3
"""Day 14 helper: Sample foundry metal-density & signoff gate checker."""


def check_density(layer: str, densities_pct: list[float], low: float = 20.0, high: float = 70.0) -> bool:
    bad = [(i, d) for i, d in enumerate(densities_pct, start=1) if not (low <= d <= high)]
    status = "PASS" if not bad else f"FAIL ({len(bad)} window(s) out of [{low:.0f}%, {high:.0f}%])"
    print(f"  {layer:<4} windows={densities_pct} -> {status}")
    return not bad


def main() -> None:
    print("=== Metal Density Window Check (20% - 70%) ===")
    ok_m2 = check_density("met2", [38.2, 44.5, 51.0, 29.8])
    ok_m4 = check_density("met4", [14.5, 22.1, 48.0, 72.4])  # needs fill in win 1, slotting in win 4

    print("\n=== Tapeout Physical Verification Gate Summary ===")
    gates = [
        ("DRC (geometry rules)", 0),
        ("LVS (netlist match)", 0),
        ("ERC (floating / well ties)", 0),
        ("Antenna checks", 0),
        ("met2 density", 0 if ok_m2 else 1),
        ("met4 density", 0 if ok_m4 else 1),
    ]
    for name, errs in gates:
        print(f"  [{'PASS' if errs == 0 else 'FAIL'}] {name} (violations: {errs})")


if __name__ == "__main__":
    main()
