# RISC-V Workshop --- Module 2

## ABI, Assembly Programming and RTL Verification

Module 2 focuses on how C programs interact with RISC-V assembly through
the **Application Binary Interface (ABI)**, how instructions access
registers and memory, and how compiled software can be tested on a
simulated RTL CPU.

The practical workflow covers C-to-assembly translation, ABI-based
function calls, RV32I cross-compilation, machine-code generation and
PicoRV32 simulation using Icarus Verilog.

------------------------------------------------------------------------

## 1. ISA, ABI and the Software-to-Hardware Connection

![ABI overview](images/abi.png)

The **Instruction Set Architecture (ISA)** defines the instructions and
programmer-visible state supported by a processor. The **ABI** defines
the conventions compiled programs follow when using that ISA.

| Concept | Defines                                                                                           |
| ------- | ------------------------------------------------------------------------------------------------- |
| **ISA** | Instructions, registers, memory operations, and execution behaviour.                              |
| **ABI** | Function calls, argument and return registers, saved registers, stack rules, and data layout.     |
| **RTL** | Hardware implementation that executes the ISA, including the register file and memory interfaces. |

The ABI is a software contract, not a separate hardware block. For
example, the ABI specifies that the first integer arguments are passed
in `a0` and `a1`. The compiler or assembly programmer places values in
those architectural registers using normal instructions. The RTL CPU
implements the register file and instructions that read and write those
registers. Therefore, software can use ABI-defined registers directly
without a special ABI access mechanism.


### Register width and XLEN

RISC-V has 32 integer registers (`x0`--`x31`). **XLEN** is the width of
these registers.

  Base architecture     XLEN   Register width
  ------------------- ------ ----------------
  RV32                    32          32 bits
  RV64                    64          64 bits

A **doubleword** is 64 bits (8 bytes) in RV64. The `ld` and `sd`
instructions load and store 64-bit values. RV32I does not provide these
RV64 doubleword instructions.

### **Integer Registers and ABI Names**

| Register  | ABI Name      | Main Role                                           |
| --------- | ------------- | --------------------------------------------------- |
| `x0`      | `zero`        | Constant zero                                       |
| `x1`      | `ra`          | Return address                                      |
| `x2`      | `sp`          | Stack pointer                                       |
| `x3–x4`   | `gp`, `tp`    | Global and thread pointers                          |
| `x5–x7`   | `t0–t2`       | Temporary registers                                 |
| `x8–x9`   | `s0/fp`, `s1` | Saved registers                                     |
| `x10–x17` | `a0–a7`       | Argument registers; `a0–a1` also hold return values |
| `x18–x27` | `s2–s11`      | Saved registers                                     |
| `x28–x31` | `t3–t6`       | Temporary registers                                 |

**Argument and Return Conventions:**

- The first eight integer arguments are normally passed through `a0–a7`.
- Integer return values are placed in `a0` and, when required, `a1`.

![RV64 register width and register array](images/instruct.png)

------------------------------------------------------------------------

## 2. ABI Function Calls and Register Preservation

Consider a C function:

``` c
int add(int x, int y)
{
    return x + y;
}
```

Under the standard integer calling convention, the caller passes `x` in
`a0` and `y` in `a1`. The assembly function can therefore use those
registers directly:

``` asm
# Caller
li   a0, 10
li   a1, 20
call add

# Function
add:
    add a0, a0, a1
    ret
```

The result, `30`, is returned in `a0`.

### Caller-saved and callee-saved registers

-   **Caller-saved:** `a0–a7` and `t0–t6`. The caller must preserve any
    values it still needs after a call.
-   **Callee-saved:** `s0–s11`. A function that modifies these must
    restore their original values before returning.
-   `sp` must be restored before the function returns. `ra` must be
    saved when a function needs to preserve its return address across
    another call.

Example of preserving a temporary register:

``` asm
addi sp, sp, -16
sd   t0, 0(sp)
call func
ld   t0, 0(sp)
addi sp, sp, 16
```

*This is an RV64 example; stack allocation and alignment must follow the
selected ABI.*

------------------------------------------------------------------------

## 3. Memory Layout, Endianness and Doubleword Loads

A program commonly uses these memory regions:

### **Program Memory Layout**

| Region    | Purpose                                                                 |
| --------- | ----------------------------------------------------------------------- |
| **Text**  | Stores executable instructions.                                         |
| **Data**  | Stores initialized global and static variables.                         |
| **BSS**   | Stores zero-initialized or uninitialized global and static variables.   |
| **Heap**  | Used for dynamically allocated memory.                                  |
| **Stack** | Stores function call information, saved registers, and local variables. |

The RISC-V standard uses **little-endian** memory organisation by
default in the common RISC-V software environment: the least significant
byte of a multi-byte value is stored at the lowest memory address.

For example, the 32-bit value `0x12345678` is stored as:

  Address   Byte
  --------- --------
  0x1000    `0x78`
  0x1001    `0x56`
  0x1002    `0x34`
  0x1003    `0x12`

### How `ld` works in RV64

`ld rd, offset(rs1)` calculates the effective address by adding the
signed offset to the base register, then loads 8 consecutive bytes from
memory into the destination register.

``` asm
ld x8, 16(x23)
```

-   Base address: value in `x23`
-   Effective address: `x23 + 16`
-   Data read: 8 bytes (64 bits)
-   Destination: `x8`

The processor interprets those bytes as one 64-bit value according to
the configured memory endianness. `sd` performs the reverse operation,
storing the 64-bit register value into 8 consecutive bytes.

------------------------------------------------------------------------

## 4. RISC-V Instruction Formats: R, I and S Types

![IRS](images/irs.png)

RISC-V instructions are encoded in fixed-width 32-bit instruction words
in the base integer ISA. Different formats place register fields and
immediate values in different bit positions.

### R-type --- Register operations

Used for operations involving two source registers and one destination
register, such as `add`.

### **R-Type Instruction Format**

| Field    | Bit Positions |
| -------- | ------------- |
| `funct7` | 31–25         |
| `rs2`    | 24–20         |
| `rs1`    | 19–15         |
| `funct3` | 14–12         |
| `rd`     | 11–7          |
| `opcode` | 6–0           |

Example: `add x8, x24, x8`

### I-type --- Immediate and load operations

Used by instructions such as `addi` and `ld`. The immediate is encoded
in the upper 12 bits.

  Field         Bits
  ------------- --------
  `imm[11:0]`   31--20
  `rs1`         19--15
  `funct3`      14--12
  `rd`          11--7
  `opcode`      6--0

Example: `ld x8, 16(x23)`

### S-type --- Store operations

Used by store instructions such as `sw` and `sd`. The immediate is split
between two fields in the instruction.

  Field         Bits
  ------------- --------
  `imm[11:5]`   31--25
  `rs2`         24--20
  `rs1`         19--15
  `funct3`      14--12
  `imm[4:0]`    11--7
  `opcode`      6--0

Example: `sd x8, 8(x23)`

### Load, add and store example

``` asm
ld   x8, 16(x23)
add  x8, x24, x8
sd   x8, 8(x23)
```

1.  Load a doubleword from address `x23 + 16` into `x8`.
2.  Add `x24` to `x8`.
3.  Store the result at address `x23 + 8`.

For example, if `x23 = 1000`, the loaded value is `50`, and `x24 = 30`,
the result `80` is stored at address `1008`.

------------------------------------------------------------------------

## 5. Converting C Logic into RISC-V Assembly

![abi2c](images/rewritec.png)

A C program expresses operations at a high level. Assembly makes the
underlying register operations, branches and memory accesses explicit.

Example C function:

``` c
int add(int x, int y)
{
    return x + y;
}
```

Equivalent RISC-V assembly using the ABI:

``` asm
add:
    add a0, a0, a1
    ret
```

The ABI determines where the arguments arrive and where the result must
be returned. The ISA supplies the actual `add` and return-control
instructions.

### Practical ABI exercise

The workshop uses a C program that calls an assembly routine to
calculate the sum of natural numbers. The assembly routine uses
registers for the input limit, loop counter and accumulated result, then
returns the result in `a0`.

### **Exercise 3: Implementing a C Function Using RISC-V Assembly**

This exercise demonstrates how a C program calls an external RISC-V assembly function using the ABI. The assembly function calculates the sum of integers from 1 to 10 and returns the result to the C program.

**1. C Source Code —&#x20;**`1ton_custom.c`

```
#include <stdio.h>

extern int load(int x, int y);

int main() {
    int result = 0;
    int count = 9;
    result = load(0x0, count+1);
    printf("Sum of number from 1 to %d is %d\n", count, result);

}
```

**2. RISC-V Assembly Code —&#x20;**`load.S`

```
.section .text
.global load
.type load, @function

load:
    add  a4, a0, zero    // Initialize sum register a4 with 0x0
    add  a2, a0, a1      // Store count of 10 in register a2
    add  a3, a0, zero    // Initialize intermediate sum register a3 by 0

loop:
    add  a4, a3, a4      // Incremental addition
    addi a3, a3, 1       // Increment intermediate register by 1
    blt  a3, a2, loop    // If a3 is less than a2, branch to loop

    add  a0, a4, zero    // Store final result in a0 for the C program
    ret
```

**3. Expected Output**

```
Sum of number from 1 to 9 is 55
```

**Key Concepts Demonstrated:**

- `extern` declaration to link a C function with assembly.
- ABI-based argument passing through `a0` and `a1`.
- Returning the function result through `a0`.
- RISC-V arithmetic and branching instructions: `add`, `addi`, and `blt`.
- Interoperability between C and RISC-V assembly.

**Note:** The assembly code calculates the sum from 1 to 10 because `count + 1` is passed as the second argument.

**Spike simulation output**

![ABI C and assembly program simulation
output](images/ldout.png)

**Generated assembly disassembly**

![ABI C and assembly program simulation
output](images/dissa.png)

The disassembly was examined to identify the loop operations and ABI
return behaviour.

-   `add` --- register arithmetic.
-   `addi` --- immediate arithmetic, including counter updates.
-   `blt` --- conditional branch.
-   `ret` --- return to the caller (assembler pseudoinstruction).

------------------------------------------------------------------------

## 6. Basic RTL Verification with PicoRV32

RTL verification checks whether a hardware design behaves as expected in
simulation. This module takes the process one step beyond ISA simulation
by running compiled program instructions on a simulated RISC-V CPU.

### Software-to-RTL flow

``` text
C source program
      |
      v
RISC-V cross compiler
      |
      v
ELF executable
      |
      v
Binary / hexadecimal machine code
      |
      v
Instruction memory
      |
      v
PicoRV32 RTL + testbench
      |
      v
Icarus Verilog simulation
      |
      v
Memory activity and result verification
```

-   **PicoRV32:** A compact RISC-V CPU core used for the hardware
    simulation.
-   **Icarus Verilog:** Compiles and runs the Verilog RTL and testbench.
-   **Testbench:** Observes CPU activity, including instruction fetches
    and memory transactions.

------------------------------------------------------------------------

## 7. RV32I Firmware Compilation and CPU Verification

A freestanding C program was cross-compiled for RV32I and executed on
the simulated CPU.

### Key compiler options

  Option             Meaning
  ------------------ -------------------------------------------------
  `-march=rv32i`     Target the RV32I instruction set
  `-mabi=ilp32`      Use the ILP32 ABI
  `-O1`              Enable level-one optimisation
  `-ffreestanding`   Compile without assuming a hosted C environment
  `-nostdlib`        Do not link the standard system libraries
  `-Wl,-Ttext=0`     Place the text section at address zero
  `-Wl,-e,_start`    Set `_start` as the entry point

The generated ELF was identified as a 32-bit little-endian RISC-V
executable.

### Machine-code preparation

The ELF executable was converted into a raw binary using `objcopy`. The
binary was then represented as hexadecimal instruction words and loaded
into the CPU instruction memory.

### RTL execution result

The program calculates the sum from 1 to 9.

  Verification item               Result
  ----------------------- --------------
  Input                          `n = 9`
  Expected sum                      `45`
  Actual sum                        `45`
  Result memory address     `0x000003FC`
  Status                        **PASS**

``` text
C PROGRAM: Sum from 1 to 9 = 45
PASS: RISC-V CPU verification successful
```

------------------------------------------------------------------------

## Learning Outcomes

-   Understand the relationship between the RISC-V ISA, ABI and RTL
    implementation.
-   Explain how ABI conventions map function arguments and return values
    to architectural registers.
-   Understand RV32/RV64 register widths and ABI register names.
-   Apply caller-saved and callee-saved register conventions.
-   Explain little-endian byte ordering and RV64 doubleword load/store
    operations.
-   Identify R-type, I-type and S-type instruction formats.
-   Translate simple C functions into RISC-V assembly using ABI
    conventions.
-   Inspect compiler-generated assembly and disassembly.
-   Cross-compile freestanding C programs for RV32I using the ILP32 ABI.
-   Convert ELF output into machine-code files for instruction memory.
-   Simulate and verify a RISC-V RTL CPU using PicoRV32 and Icarus
    Verilog.

## Tools and Technologies

-   C programming language
-   RISC-V ISA and assembly
-   RISC-V GNU Compiler Toolchain
-   GNU objdump and objcopy
-   Spike RISC-V ISA Simulator
-   PicoRV32 CPU core
-   Icarus Verilog
-   Verilog RTL testbench
-   Linux environment

**Module 2 Complete --- ABI, C/Assembly Integration and RISC-V RTL
Verification.**
