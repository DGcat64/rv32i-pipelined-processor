# 5-Stage RV32I RISC-V Processor

A 5-stage pipelined RV32I processor designed in SystemVerilog and implemented on a Digilent Nexys A7-100T FPGA.

The processor uses a classic five-stage pipeline:

- Instruction Fetch (IF)
- Instruction Decode (ID)
- Execute (EX)
- Memory (MEM)
- Write Back (WB)

The design includes forwarding, hazard detection, branch handling, byte/halfword/word memory operations, and FPGA integration.

## Features

- RV32I integer instruction support
- 5-stage pipelined architecture
- 32-register integer register file
- Forwarding for data hazards
- Pipeline stall logic
- Conditional branch support
- Separate instruction and data memories
- Byte, halfword, and word loads/stores
- Signed and unsigned load support
- SystemVerilog verification testbenches
- Synthesized and implemented for the Nexys A7-100T
- FPGA top-level clock and reset integration

## Processor Pipeline

```text
        IF            ID            EX           MEM           WB
   ┌──────────┐   ┌──────────┐   ┌──────────┐ ┌──────────┐ ┌──────────┐
   │ Program  │   │ Register │   │   ALU    │ │   Data   │ │ Register │
   │ Counter  │──▶│   File   │──▶│ Branch   │▶│  Memory  │▶│ Writeback│
   │ + IMEM   │   │ Control  │   │  Logic   │ │          │ │          │
   └──────────┘   └──────────┘   └──────────┘ └──────────┘ └──────────┘
        │              │              │            │
      IF/ID          ID/EX          EX/MEM       MEM/WB

