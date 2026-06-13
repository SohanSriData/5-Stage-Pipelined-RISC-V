# RISC-V 5-Stage Pipelined Processor

A 32-bit RISC-V (RV32I) processor with support for 37 base-integer Instructions implemented in SystemVerilog with a classic 5-stage pipeline.

---

## Features

- 5-stage pipeline: IF → ID → EX → MEM → WB
- Data forwarding (EX-MEM and MEM-WB bypass paths)
- Load-use hazard detection with automatic 1-cycle stall
- Branch resolution in EX stage with 2-cycle flush (BEQ, BNE, BLT, BGE, BLTU, BGEU)
- JAL / JALR with PC+4 writeback
- LUI / AUIPC via dedicated ALUSrcA muxing
- Byte-granular loads and stores (LB, LH, LBU, LHU, LW / SB, SH, SW)
- Same-cycle register file write-to-read forwarding

---

## Supported Instructions (RV32I)

| Type   | Instructions |
|--------|-------------|
| R-type | ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU |
| I-type | ADDI, ANDI, ORI, XORI, SLLI, SRLI, SRAI, SLTI, SLTIU |
| Load   | LW, LH, LB, LHU, LBU |
| Store  | SW, SH, SB |
| Branch | BEQ, BNE, BLT, BGE, BLTU, BGEU |
| Jump   | JAL, JALR |
| Upper  | LUI, AUIPC |

---

## Pipeline Overview

| Stage | Key Modules | Notes |
|-------|-------------|-------|
| **IF** | `PC`, `PC_adder`, `instruction_mem` | 1 KB ROM, loaded from `imem.mem` |
| **ID** | `instruction_parser`, `main_control_unit`, `Imm_Gen`, `register_file` | Decodes all formats; RF has write-forwarded reads |
| **EX** | `ALU`, `ALU_control`, `branch_unit`, `forwarding_unit`, `hazard_unit` | Branch resolved here; forwarding and stall logic live here |
| **MEM** | `data_memory` | 4 KB byte-enable SRAM, loaded from `dmem.mem` |
| **WB** | mux in `top.sv` | Selects ALU result / load data / PC+4 |

---

## Hazard Handling

**Data hazards — forwarding**
The forwarding unit resolves RAW hazards on both ALU operands without stalling. `ForwardA/B = 10` forwards from MEM stage (EX hazard); `01` from WB stage (MEM hazard). Store data has its own forwarding path.

**Load-use hazard — stall**
When a load in EX is followed by a dependent instruction in ID, the hazard unit freezes the PC and IF/ID register for one cycle and inserts a NOP bubble into ID/EX.

**Control hazards — flush**
Branches and jumps resolve in EX. Any taken branch or jump asserts `Flush_Pipeline`, zeroing both IF/ID and ID/EX registers (2-cycle penalty for taken branches; not-taken is free).

---

## Project Structure

```
├── rtl/
│   ├── top.sv                    # Top-level processor wrapper
│   ├── include/
│   │   └── alu_types.sv          # Shared package (compile first)
│   ├── control/
│   │   ├── ALU_control.sv
│   │   ├── branch_unit.sv
│   │   ├── forwarding_unit.sv
│   │   ├── hazard_unit.sv
│   │   ├── instruction_parser.sv
│   │   └── main_control_unit.sv
│   ├── datapath/
│   │   ├── ALU.sv
│   │   ├── Imm_Gen.sv
│   │   ├── PC.sv
│   │   ├── PC_adder.sv
│   │   └── register_file.sv
│   ├── mem/
│   │   ├── data_memory.sv
│   │   └── instruction_mem.sv
│   ├── pipeline_regs/            # IF/ID, ID/EX, EX/MEM, MEM/WB
│   └── utils/                    # Muxes
├── tb/
│   └── tb_top.sv
└── sim_data/
    ├── imem.mem                  # Hex machine code (currently loaded with a fibonacci sequence calculation program)
    └── dmem.mem                  # Hex initial data memory 
```

> `rtl/include/alu_types.sv` must be compiled before all other files.

---

## Simulation

`imem.mem` and `dmem.mem` use standard `$readmemh` hex format — one 32-bit word per line. The testbench `tb_top.sv` drives clock and reset and monitors the pipeline cycle by cycle.
