# Task 02 - Write Verilog (Swynex VLSI Internship, Curriculum V2)

## What this is
A small synthesizable combinational module (`src/controller.v`) that reproduces the
16-row truth table in `data/practice-data.csv` (synthetic practice data).

    out = (~reset) & enable & input_a & input_b

Only T08 (reset=0, enable=1, a=1, b=1) gives 1; every other row gives 0.

## Files
| Path | Purpose |
|---|---|
| `data/practice-data.csv`, `data-dictionary.csv`, `validation-template.csv` | Original inputs, unchanged |
| `src/controller.v` | Design (synthesizable Verilog-2001) |
| `tb/tb_controller.v` | Self-checking testbench: all 16 CSV rows + 3 validation cases |
| `results/simulation_log.txt` | Simulation output (all PASS) |
| `results/synthesis_log.txt` | Yosys synthesis log |
| `results/waves.vcd`, `results/waveform.png` | Waveform dump and rendered image of the full run |
| `results/mutation_check.txt` | Proof the testbench fails on a deliberately broken design (reset ignored) |
| `data/vectors.mem` | Generated from the CSV by `tools/csv_to_mem.py`; the testbench reads expected values from it |
| `tools/` | `csv_to_mem.py` (CSV -> vectors), `plot_waveform.py` (VCD -> PNG) |
| `results/validation.csv` | Completed validation template |

## Workflow (original -> output)
1. Read `practice-data.csv` and the data dictionary; the 16 rows cover every combination of reset/enable/a/b.
2. Derive the logic: reset has priority; output is 1 only for enable & a & b with reset low.
3. Convert the CSV to `data/vectors.mem` (script rejects missing/invalid values), write `controller.v`, and let the testbench compare every CSV row's expected_output to the DUT output.
4. Run the three validation cases and record them in `results/validation.csv`.
5. Check synthesizability with Yosys.

## How to reproduce (run from this folder)
    python3 tools/csv_to_mem.py
    iverilog -g2005 -Wall -o results/sim.out src/controller.v tb/tb_controller.v
    vvp results/sim.out
    yosys -p "read_verilog src/controller.v; synth -top controller; stat"
    python3 tools/plot_waveform.py      # optional, needs matplotlib

Tools used: Icarus Verilog (simulation), Yosys (synthesis check), Python 3.

## Assumptions and constraints
- A1: all ports are 1 bit; `reset` is active-high (the data dictionary only says "Reset").
- A2: no clock appears in the data, so the module is combinational. If your Task 01 spec
  assumed a clocked design, the output would instead be registered (see Limitations).
- A3: reset overrides enable, input_a and input_b (rows T09-T16 all expect 0).
- A4: missing/unknown inputs are not silently replaced by 0. In simulation an X/Z input
  gives X on the output unless reset=1 (then 0).

## Limitations
- Missing-input behaviour (A4) is a simulation concept; real hardware has no "missing" value, only 0 or 1.
- No timing, clocking or multi-bit behaviour is modelled.
- The mutation check overwrites `results/waves.vcd`; re-run the simulation before plotting.
- Validated by simulation and a Yosys synthesis run only; no FPGA/ASIC flow.
