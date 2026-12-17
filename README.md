# RISC-V Chip Design Workshop

### VSD (VLSI System Design) --- Training Notes, Labs and Execution Evidence

A collection of learning notes, practical exercises and simulation
results from the **RISC-V workshop conducted by VSD**. This repository
documents the progression from RISC-V architectural fundamentals and
software toolchain usage to assembly programming, ABI-based C/assembly
integration and introductory RTL verification.

The workshop connects software-level programming with processor-level
execution, providing practical exposure to how C code is compiled into
RISC-V instructions and how those instructions can be exercised on a
simulated CPU.

------------------------------------------------------------------------

## Author

**D. Srinivas Rao**\
ECE-A \| 3rd Year, 2nd Semester

------------------------------------------------------------------------

## **Workshop Contents**

| Module       | Main Topics                                                                                                       | Documentation     |
| ------------ | ----------------------------------------------------------------------------------------------------------------- | ----------------- |
| **RV Day 1** | RISC-V ISA, RV32I/RV64I, Integer Representation, ABI, Floating-Point Extensions, GNU Toolchain, Spike             | [**Open RV Day 1 →**](./RV%20Day%201) |
| **RV Day 2** | ABI, Register Usage, Memory Layout, Little Endian, Instruction Formats, C-to-Assembly, PicoRV32, RTL Verification | [**Open RV Day 1 →**](./RV%20Day%202) |

------------------------------------------------------------------------

## About the Workshop

RISC-V is an open-standard Instruction Set Architecture (ISA) based on
the Reduced Instruction Set Computer (RISC) design philosophy. Its
modular architecture makes it useful for learning processor design,
low-level programming, embedded systems and hardware-software
interaction.

The VSD workshop introduces the RISC-V ecosystem through a combination
of theory and hands-on activities, including:

-   RISC-V ISA fundamentals, base instruction sets and extensions.
-   RV32I and RV64I architecture concepts.
-   RISC-V assembly instructions and pseudo instructions.
-   Application Binary Interface (ABI), register conventions and
    function calls.
-   Integer and floating-point data representation.
-   GNU RISC-V compiler toolchain and cross-compilation.
-   Assembly inspection, disassembly and Spike simulation.
-   C and assembly integration.
-   Introductory RTL simulation and CPU verification using PicoRV32 and
    Icarus Verilog.

------------------------------------------------------------------------

## Tools and Technologies

-   **RISC-V ISA** --- processor instruction-set architecture.
-   **C and RISC-V Assembly** --- high-level programming and low-level
    instruction analysis.
-   **RISC-V GNU Compiler Toolchain** --- compilation, assembly and
    linking.
-   **GNU objdump / objcopy** --- disassembly and executable-to-binary
    conversion.
-   **Spike** --- RISC-V ISA simulation and debugging.
-   **PicoRV32** --- lightweight RISC-V processor core.
-   **Icarus Verilog** --- RTL and testbench simulation.
-   **Linux** --- development and execution environment.

------------------------------------------------------------------------

## Repository Structure

``` text
RISC-V-Workshop/
│
├── README.md
│
├── Module-1/
│   ├── README.md
│   └── images/
│
└── Module-2/
    ├── README.md
    └── images/
```

*Folder names may be adjusted to match the actual repository layout.*

------------------------------------------------------------------------

## Learning Objectives

The overall objective is to build a practical understanding of the
RISC-V software and hardware ecosystem:

1.  Understand how an ISA defines processor-visible instructions and
    registers.
2.  Relate ABI conventions to function calls and register usage.
3.  Read and write basic RISC-V assembly.
4.  Understand how compilers translate C programs into machine
    instructions.
5.  Use GNU tools to compile, inspect and convert RISC-V executables.
6.  Simulate RISC-V programs and examine their execution.
7.  Understand the path from compiled software to instruction memory and
    RTL CPU verification.

------------------------------------------------------------------------

## References

-   [VLSI System Design (VSD)](https://www.vlsisystemdesign.com/)
-   [RISC-V International ---
    Specifications](https://riscv.org/technical/specifications/)
-   [RISC-V GNU
    Toolchain](https://github.com/riscv-collab/riscv-gnu-toolchain)
-   [Spike RISC-V ISA
    Simulator](https://github.com/riscv-software-src/riscv-isa-sim)
-   [PicoRV32 --- RISC-V CPU Core](https://github.com/YosysHQ/picorv32)
-   [Icarus Verilog](https://github.com/steveicarus/iverilog)

------------------------------------------------------------------------

## Acknowledgement

I would like to thank **VSD (VLSI System Design)** for conducting the
RISC-V workshop and providing the opportunity to explore processor
architecture, low-level programming, compiler tools and hardware
verification through practical exercises.

This repository serves as a record of the concepts studied, experiments
performed and progress made throughout the workshop.

------------------------------------------------------------------------

**Author: D. Srinivas Rao \| ECE-A \| 3rd Year, 2nd Semester**\
**RISC-V Workshop --- VSD**
