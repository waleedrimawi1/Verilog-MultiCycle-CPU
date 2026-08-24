# Verilog Multi-Cycle CPU

A custom 16-bit multi-cycle processor implemented in Verilog, built for a Computer Architecture / Advanced Digital Design course project. Simulated and verified in Aldec **Active-HDL**.

## Overview

The processor implements a small custom instruction set (not MIPS) with four instruction formats — **R-Type**, **I-Type**, **J-Type**, and **S-Type** — executed over a classic five-state multi-cycle datapath:

```
FETCH -> DECODE -> EXECUTE -> MEMACCESS -> WRITEBACK
```

Each instruction only visits the states it needs (e.g. register-register ALU ops skip `MEMACCESS`, branches return straight to `FETCH` after `EXECUTE`), which is what makes this a *multi-cycle* design rather than a single-cycle one — control decisions are re-evaluated every clock edge based on the current FSM state and opcode.

## Instruction Set

| Opcode | Mnemonic | Type | Description |
|---|---|---|---|
| `0000` | AND | R | Bitwise AND |
| `0001` | ADD | R | Addition |
| `0010` | SUB | R | Subtraction |
| `0011` | ADDI | I | Add immediate |
| `0100` | ANDI | I | AND immediate |
| `0101` | LW | I | Load word |
| `0110` | LB(U/S) | I | Load byte (signed/unsigned, via `m` bit) |
| `0111` | SW | I | Store word |
| `1000` | BGT | I | Branch if greater than |
| `1001` | BLT | I | Branch if less than |
| `1010` | BEQ | I | Branch if equal |
| `1011` | BNE | I | Branch if not equal |
| `1100` | JMP | J | Unconditional jump |
| `1101` | CALL | J | Call (saves return address to R7) |
| `1110` | RET | J | Return |
| `1111` | SV | S | Store variant |

## Architecture

- **`src/core.v`** — top-level `ProcessorCore`, wires the datapath and control unit together and resolves the next-PC source (branch/jump targets vs. sequential control).
- **`src/control_unit.v`** — FSM-based control unit; drives every datapath control signal (`AluSrc`, `AluOp`, register write/dest, memory read/write, PC source, sign-extension mode, etc.) as a function of opcode and current state.
- **`src/data_path.v`** — register file, ALU, pipeline latches (implemented as explicit D flip-flops between stages), and the mux network for operand/PC/writeback selection.
- **`src/alu.v`** — 16-bit ALU (AND, ADD, SUB, pass-through) with zero/carry/overflow/negative flags.
- **`src/register_file.v`**, **`src/program_counter.v`**, **`src/instruction_buffer.v`**, **`src/extender.v`**, **`src/multiplexer_2x1.v`**, **`src/multiplexer_4x1.v`**, **`src/d_flip_flop.v`** — supporting structural building blocks.
- **`src/instruction_memory.v`**, **`src/data_memory.v`**, **`src/data_buffer.v`** — memory-side modules.
- **`src/top.v`** — top-level wrapper tying the core to instruction/data memory.
- **`src/*_tb.v`** — testbenches (`control_unit_tb.v`, `processor_core_tb.v`, `top_tb.v`) used to simulate and verify instruction execution in Active-HDL.

## Tools

- **Language:** Verilog HDL
- **Simulation:** Aldec Active-HDL (Student Edition)

## Notes

This was originally developed as coursework and is shared here as-is (project files/simulation artifacts trimmed, source kept intact) to showcase the design.
