#!/usr/bin/env python3
"""Day 9 helper: Simple static IR drop & electromigration (EM) checker."""


def check_stripe(
    label: str,
    vdd_v: float,
    current_ma: float,
    sheet_res_ohm_per_sq: float,
    length_um: float,
    width_um: float,
    thickness_um: float,
    j_max_ma_per_um2: float,
    num_parallel_stripes: int = 1,
) -> None:
    i_per_stripe_ma = current_ma / num_parallel_stripes
    r_ohm = sheet_res_ohm_per_sq * (length_um / width_um)
    ir_drop_mv = i_per_stripe_ma * r_ohm  # mA * Ohm = mV
    ir_pct = (ir_drop_mv / 1000.0) / vdd_v * 100.0
    j_actual = i_per_stripe_ma / (width_um * thickness_um)

    print(f"--- {label} ---")
    print(f"  Stripes: {num_parallel_stripes}, R/stripe = {r_ohm:.2f} ohm, I/stripe = {i_per_stripe_ma:.2f} mA")
    print(f"  IR drop: {ir_drop_mv:.2f} mV ({ir_pct:.2f}% of {vdd_v:.2f} V)")
    print(f"  EM J   : {j_actual:.2f} mA/um^2  (limit: {j_max_ma_per_um2:.2f}) -> {'PASS' if j_actual <= j_max_ma_per_um2 else 'VIOL'}")
    print()


def main() -> None:
    check_stripe("Thin M1 rail (bad!)", 1.0, 20.0, 0.12, 100.0, 0.48, 0.15, 2.0, 1)
    check_stripe("Single wide M5 stripe", 1.0, 20.0, 0.04, 100.0, 2.0, 0.50, 2.0, 1)
    check_stripe("4 parallel M5 stripes (clean)", 1.0, 20.0, 0.04, 100.0, 2.0, 0.50, 2.0, 4)


if __name__ == "__main__":
    main()
