[← Day 8](../day8/README.md) · [Main README](../README.md) · [Next: Day 10 →](../day10/README.md)

# Day 9: Power Planning / PDN (Rings, Stripes, Rails, IR Drop & EM)

**Stage:** Physical Design — Power Distribution Network (PDN)  
**Goal:** Design a robust power grid that supplies clean VDD/VSS across the entire core without excessive **IR drop** or **electromigration (EM)** failures.

---

## Files in This Folder

| File | Role |
|---|---|
| [`pdn.tcl`](pdn.tcl) | Annotated OpenROAD `pdngen` script defining rings, vertical/horizontal stripes, rails, and macro straps |
| [`ir_drop_calc.py`](ir_drop_calc.py) | Python calculator illustrating static IR drop, sheet resistance, and EM current density checks |

---

## Power Grid Hierarchy

```text
  Upper Metals (M6–M8, thick & low R)  ──▶  Core Power Rings (VDD/VSS loop)
                                                   │
  Mid/Upper Metals (M4–M5, stripes)    ──▶  Vertical & Horizontal Stripes
                                                   │  (via stacks down)
  Lower Metal (M1, standard-cell rows) ──▶  Follow-pin Rails (VDD / VSS)
                                                   │
                                           Standard Cells & Macros
```

- **Rings:** Thick outer straps encircling the core (or macros) to evenly feed stripes from IO/bump pads.
- **Stripes / Mesh:** Regular grid across the core cutting resistance from edge to center.
- **Follow-pin rails (M1):** Continuous horizontal VDD/VSS rails shared along alternating standard-cell rows.
- **Vias:** Multi-cut via arrays connect upper stripes down to lower rails so via resistance doesn't bottleneck current.

---

## Key Electrical Equations

### 1. Static IR Drop
$$\Delta V = I \times R_{\text{grid}}$$
- Typically budget **≤ 2%–5% of $V_{DD}$** across supply + ground combined.
- Higher IR drop **slows down cells** (lower effective $V_{DD}$) and can trigger setup violations in the center of the chip!

### 2. Dynamic IR Drop (Switching Noise)
$$\Delta V_{\text{dyn}} = L \frac{di}{dt} + i(t) R$$
- Simultaneous clock-edge switching creates sharp current spikes (`di/dt`).
- **Decoupling capacitors (decaps)** placed near high-activity logic act as tiny local charge reservoirs.

### 3. Electromigration (EM)
$$J = \frac{I}{W \times T} \le J_{\max}$$
- Excess current density physically pushes metal atoms, causing **voids (opens)** or **hillocks (shorts)** over time.
- Fix by widening stripes, adding parallel stripes, or reducing switching density.

---

## Common Pitfalls

1. **Too sparse upper-metal stripes:** Saves routing tracks but leaves high IR drop in the center of the die.
2. **Weak via stacks at stripe intersections:** Single vias add huge resistance and fail EM long before the wide stripe itself.
3. **Forgetting macro power connections:** Macros placed without connecting their PG pins to the global mesh cause LVS opens and floating supplies.
4. **Over-sizing the PDN:** Extremely dense stripes choke signal routing layers, causing severe congestion during detailed routing (Day 12).

---

## Try It Locally

```bash
cd day9
python3 ir_drop_calc.py
# In OpenROAD (after floorplanning):
# openroad -exit pdn.tcl
```

---

## Self-Check Questions

1. Why are power **rings and main stripes** placed on the **uppermost thick metal layers** instead of M1/M2?
2. How does excessive **IR drop** affect setup timing on a critical path?
3. What is the difference between **static IR drop** and **dynamic IR drop**, and which one do **decap cells** help mitigate?
