# Single-Cycle RISC-V (RV32I) Processor in SystemVerilog

NED University of Engineering & Technology, Department of Telecommunications Engineering
Course: Digital Logic Design (TC-205), Fall 2026, Instructor: Dr Fahim ul Haq

A single-cycle processor that supports the 37 RV32I base instructions. It was verified
in ModelSim and the results were compared with the RARS simulator.

## Group members and tasks

| Member | Roll no | Task |
|---|---|---|
| Nabira Faheem | TC-005 | _fill in_ |
| Hafsa Azam | TC-007 | _fill in_ |
| Wajiha Waqar | TC-016 | _fill in_ |
| Muneeb Lodhi | TC-033 | _fill in_ |

## Folder structure

```
rtl/   pc, instr_mem, reg_file, alu, imm_gen, control, branch_comp, data_mem, mux, core_top
tb/    tb_pc, tb_reg_file, tb_alu, tb_imm_gen, tb_control, tb_data_mem, tb_core, tb_core2
       waves/ (ModelSim waveform screenshots)
sw/    asm_tests/ (test1.asm, test2.asm) and compiled_hex/ (program.hex, program2.hex)
doc/   architecture_diagram (pdf, jpeg), decoding_table.xlsx, verification_report.pdf
```

## How to run (Quartus + ModelSim)

1. Open Quartus and create a project with `core_top` as the top-level entity. Add all files from `rtl/`.
2. Do **not** add the testbenches as design files. Add them under
   Assignments > Settings > EDA Tool Settings > Simulation > Test Benches.
3. Copy `sw/compiled_hex/program.hex` (and `program2.hex`) into the ModelSim simulation folder.
4. Run RTL simulation with `tb_core` (Test 1) or `tb_core2` (Test 2), then `run -all`.
   The transcript ends with `ALL TESTS PASSED`.

`tb_core` runs `program.hex`. `tb_core2` loads `program2.hex` itself.

## Results

Test 1 and Test 2 together use all 37 instructions. The final register values in
ModelSim match the values from RARS (Compact, Text at Address 0).
See the report in `doc/` for the tables and waveforms.
