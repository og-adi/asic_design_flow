#!/usr/bin/env python3
"""Day 5 helper: Setup vs. hold slack & F_max calculator (units: ps, MHz).

Demonstrates the STA equations on illustrative scenarios modeled after
day3/tutorial_day3/top.v:
  - F1 -> F2 (longer combinational chain: setup-critical candidate)
  - F2 -> F3 (direct flop-to-flop path: hold-critical candidate)

Note: Delay numbers below are illustrative study values in picoseconds (ps),
not extracted directly from OpenSTA.
"""

from dataclasses import dataclass


@dataclass
class TimingPath:
    name: str
    t_clk: float          # clock period (ps)
    t_launch: float       # launch clock arrival at FF1/CLK (ps)
    t_capture: float      # capture clock arrival at FF2/CLK (ps)
    t_cq_max: float       # max clock-to-Q delay (ps)
    t_cq_min: float       # min clock-to-Q delay (ps)
    t_comb_max: float     # max combinational delay (ps)
    t_comb_min: float     # min combinational delay (ps)
    t_setup: float        # capture FF setup requirement (ps)
    t_hold: float         # capture FF hold requirement (ps)
    t_unc_setup: float    # setup clock uncertainty (jitter + skew margin, ps)
    t_unc_hold: float     # hold clock uncertainty (skew margin, ps)

    @property
    def t_skew(self) -> float:
        return self.t_capture - self.t_launch

    @property
    def setup_slack(self) -> float:
        arrival_max = self.t_launch + self.t_cq_max + self.t_comb_max
        required_max = self.t_capture + self.t_clk - self.t_setup - self.t_unc_setup
        return required_max - arrival_max

    @property
    def hold_slack(self) -> float:
        arrival_min = self.t_launch + self.t_cq_min + self.t_comb_min
        required_min = self.t_capture + self.t_hold + self.t_unc_hold
        return arrival_min - required_min

    @property
    def min_period(self) -> float:
        return (
            self.t_cq_max
            + self.t_comb_max
            + self.t_setup
            + self.t_unc_setup
            - self.t_skew
        )

    @property
    def f_max_mhz(self) -> float:
        return 1e6 / self.min_period  # 1 / (ps * 1e-12) in MHz = 1e6 / ps


def report(path: TimingPath) -> None:
    setup_status = "PASS" if path.setup_slack >= 0 else "VIOL"
    hold_status = "PASS" if path.hold_slack >= 0 else "VIOL"
    print(f"--- {path.name} ---")
    print(f"  T_clk = {path.t_clk:.1f} ps ({1e6 / path.t_clk:.1f} MHz), T_skew = {path.t_skew:+.1f} ps")
    print(f"  Setup slack : {path.setup_slack:+7.1f} ps [{setup_status}]")
    print(f"  Hold slack  : {path.hold_slack:+7.1f} ps [{hold_status}]")
    print(f"  Min period  : {path.min_period:7.1f} ps (F_max = {path.f_max_mhz:.1f} MHz)")
    print()


def main() -> None:
    scenarios = [
        TimingPath(
            name="F1 -> F2 (baseline, 1 GHz, zero skew)",
            t_clk=1000, t_launch=100, t_capture=100,
            t_cq_max=110, t_cq_min=60,
            t_comb_max=780, t_comb_min=420,
            t_setup=60, t_hold=15,
            t_unc_setup=50, t_unc_hold=15,
        ),
        TimingPath(
            name="F1 -> F2 (same path, faster 1.25 GHz -> setup fails)",
            t_clk=800, t_launch=100, t_capture=100,
            t_cq_max=110, t_cq_min=60,
            t_comb_max=780, t_comb_min=420,
            t_setup=60, t_hold=15,
            t_unc_setup=50, t_unc_hold=15,
        ),
        TimingPath(
            name="F2 -> F3 (direct FF->FF, +60 ps skew -> hold fails)",
            t_clk=1000, t_launch=100, t_capture=160,
            t_cq_max=80, t_cq_min=45,
            t_comb_max=0, t_comb_min=0,
            t_setup=60, t_hold=15,
            t_unc_setup=50, t_unc_hold=15,
        ),
        TimingPath(
            name="F2 -> F3 (slowed clock to 500 MHz -> hold STILL fails!)",
            t_clk=2000, t_launch=100, t_capture=160,
            t_cq_max=80, t_cq_min=45,
            t_comb_max=0, t_comb_min=0,
            t_setup=60, t_hold=15,
            t_unc_setup=50, t_unc_hold=15,
        ),
        TimingPath(
            name="F2 -> F3 (+80 ps delay buffer added -> hold fixed)",
            t_clk=1000, t_launch=100, t_capture=160,
            t_cq_max=80, t_cq_min=45,
            t_comb_max=110, t_comb_min=80,
            t_setup=60, t_hold=15,
            t_unc_setup=50, t_unc_hold=15,
        ),
    ]
    for s in scenarios:
        report(s)


if __name__ == "__main__":
    main()
