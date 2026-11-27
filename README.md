# Single-Cycle RISC-V (RV32I) Processor in SystemVerilog

NED University of Engineering & Technology, Department of Telecommunications Engineering
Course: Digital Logic Design (TC-205), Fall 2026, Instructor: Dr Fahim ul Haq

A single-cycle processor that supports the 37 RV32I base instructions. It was verified
in ModelSim and the results were compared with the RARS simulator.

## Group members and tasks

| Member | Roll no | Task | Files |
|---|---|---|---|
| Nabira Faheem | TC-005 | Register file and control unit | rtl/reg_file.sv, rtl/control.sv, tb/tb_reg_file.sv, tb/tb_control.sv |
| Wajiha Waqar | TC-016 | ALU and top module (core_top) | rtl/alu.sv, rtl/core_top.sv, tb/tb_alu.sv, tb/tb_core.sv |
| Muneeb Lodhi | TC-033 | Data memory, instruction memory, assembly test programs, RARS verification, block diagram | rtl/data_mem.sv, rtl/instr_mem.sv, tb/tb_data_mem.sv, tb/tb_core2.sv, sw/, doc/architecture_diagram |
| Hafsa Azam | TC-007 | Program counter, immediate generator, branch comparator, multiplexers, decoding table, report | rtl/pc.sv, rtl/imm_gen.sv, rtl/branch_comp.sv, rtl/mux.sv, tb/tb_pc.sv, tb/tb_imm_gen.sv, doc/decoding_table.xlsx, doc/verification_report.pdf |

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
![Full waveform of Test 1](tb/waves/core_full_wave.png)
![Block diagram](doc/architecture_diagram.jpeg)
