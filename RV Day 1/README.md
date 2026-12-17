# RISC-V Workshop — Module 1
## RISC-V ISA Fundamentals, GNU Toolchain and Data Representation

This module explores the fundamentals of the RISC-V Instruction Set Architecture (ISA), its base instruction sets and extensions, assembly programming conventions, and the software toolchain used to compile, inspect and execute RISC-V programs.

The practical sessions connect high-level C programming with low-level RISC-V assembly, covering cross-compilation, instruction-level analysis, simulation and integer representation.

---

## 1. Understanding the RISC-V ISA

### Basics
![Image Description](images/basics.png)

RISC-V (Reduced Instruction Set Computer – Five) is an open-standard Instruction Set Architecture designed around a modular instruction set.

An ISA defines the instructions a processor can execute, its programmer-visible registers, data types, memory operations and control-flow behaviour.

Unlike a processor implementation, the ISA specifies *what* a processor must support rather than *how* its internal hardware is designed.

### 1.1 Base Integer Instruction Sets

RISC-V provides different base integer architectures depending on the processor's register width.

| Architecture | Register Width | Address Space |
|---|---:|---|
| RV32I | 32-bit | 32-bit |
| RV64I | 64-bit | 64-bit |

- **RV32I:** The base 32-bit integer instruction set.
- **RV64I:** The base 64-bit integer instruction set, supporting 64-bit integer registers and operations.

Both architectures share the fundamental RISC-V instruction philosophy, while differing in register width, supported operations and certain instruction behaviours.

### 1.2 Instruction Categories

The base integer ISA provides instructions for several fundamental operations.

| Category | Instructions | Purpose |
|---|---|---|
| Arithmetic | `add`, `sub`, `addi` | Addition and subtraction |
| Logical | `and`, `or`, `xor` | Bitwise operations |
| Shift | `sll`, `srl`, `sra` | Bit shifting |
| Memory | `lw`, `sw`, `ld`, `sd` | Load and store |
| Branch | `beq`, `bne`, `blt` | Conditional execution |
| Jump | `jal`, `jalr` | Control-flow transfer |
| Comparison | `slt`, `slti` | Set less than |

*Note: `ld` and `sd` are available in RV64I, whereas RV32I uses word-sized load and store operations.*

Example: `addi` instruction
![addi](images/addi.png)

### 1.3 Basic Assembly Example

```asm
addi a0, zero, 10
addi a1, zero, 20
add  a2, a0, a1
```

**Execution:**
- Load 10 into `a0`.
- Load 20 into `a1`.
- Add both values and store the result in `a2`.

Final result: `a2 = 30`.

---

## 2. RISC-V Instruction Set Extensions

RISC-V follows a modular architecture. Additional functionality is introduced through extensions rather than requiring every processor to implement every instruction.

### 2.1 M Extension — Integer Multiplication and Division

The M extension provides hardware-supported multiplication, division and remainder operations.

| Instruction | Function |
|---|---|
| `mul` | Integer multiplication |
| `mulh` | Signed multiplication, upper product bits |
| `mulhu` | Unsigned multiplication, upper product bits |
| `div` / `divu` | Signed / unsigned division |
| `rem` / `remu` | Signed / unsigned remainder |

Example:

```asm
mul a0, a1, a2
```

Multiplies the values in `a1` and `a2`, storing the lower XLEN bits of the result in `a0`.

### 2.2 Floating-Point Extensions

RISC-V provides dedicated floating-point extensions for numerical computation.

| Extension | Precision | Data Width |
|---|---|---:|
| F | Single precision | 32-bit |
| D | Double precision | 64-bit |

These extensions introduce floating-point registers and arithmetic instructions.

**Common floating-point instructions:**

| Instruction | Operation |
|---|---|
| `flw` / `fld` | Load single / double precision |
| `fsw` / `fsd` | Store single / double precision |
| `fadd.s` / `fadd.d` | Addition |
| `fsub.s` / `fsub.d` | Subtraction |
| `fmul.s` / `fmul.d` | Multiplication |
| `fdiv.s` / `fdiv.d` | Division |
| `fsqrt.s` / `fsqrt.d` | Square root |

Example:

```asm
fadd.s fa0, fa1, fa2
```

Adds two single-precision floating-point values and stores the result in `fa0`.

### 2.3 Single vs Double Precision — IEEE 754

Floating-point numbers are represented using the IEEE 754 standard.

| Property | Single Precision | Double Precision |
|---|---:|---:|
| Total bits | 32 | 64 |
| Sign bit | 1 | 1 |
| Exponent bits | 8 | 11 |
| Fraction bits | 23 | 52 |
| Approximate decimal precision | 7 digits | 15–16 digits |

The general floating-point representation is:

`(-1)^S × 1.F × 2^(E - Bias)`

For normalised values:
- Single precision uses an exponent bias of 127.
- Double precision uses an exponent bias of 1023.

Double precision provides greater numerical precision and a wider dynamic range, at the cost of increased storage requirements.

---

## 3. Assembly Language and Pseudo Instructions

RISC-V assembly uses human-readable mnemonics to represent machine instructions.

An important distinction exists between **real instructions** and **pseudo instructions**.

Pseudo instructions are assembler-supported shortcuts that are translated into one or more actual ISA instructions during assembly.

### Common Pseudo Instructions

| Pseudo Instruction | Equivalent / Purpose |
|---|---|
| `li rd, imm` | Load an immediate value |
| `mv rd, rs` | Register copy |
| `nop` | No operation |
| `ret` | Return from function |
| `j label` | Unconditional jump |
| `beqz rs, label` | Branch if zero |
| `bnez rs, label` | Branch if non-zero |

Examples:

**Register copy:**

```asm
mv a0, a1
```

Equivalent to:

```asm
addi a0, a1, 0
```

**Loading a small immediate:**

```asm
li a0, 10
```

Equivalent to:

```asm
addi a0, zero, 10
```

*Important: Not every pseudo instruction maps to a single machine instruction. For example, loading a large immediate may require multiple instructions.*

---

## 4. Application Binary Interface (ABI)

The Application Binary Interface defines the conventions that allow separately compiled programs and functions to interact correctly.

It specifies:
- Register usage and preservation.
- Function argument passing.
- Return-value handling.
- Stack organisation and alignment.
- Function-call and return conventions.

### 4.1 RISC-V Register Convention

RISC-V provides 32 general-purpose integer registers.

| Register | ABI Name | Purpose |
|---|---|---|
| x0 | `zero` | Always contains zero |
| x1 | `ra` | Return address |
| x2 | `sp` | Stack pointer |
| x3 | `gp` | Global pointer |
| x4 | `tp` | Thread pointer |
| x5–x7 | `t0–t2` | Temporary registers |
| x8–x9 | `s0–s1` | Saved registers |
| x10–x17 | `a0–a7` | Function arguments |
| x18–x27 | `s2–s11` | Saved registers |
| x28–x31 | `t3–t6` | Temporary registers |

Key conventions:
- `a0–a7` are used for function arguments.
- `a0–a1` are used for return values.
- `ra` stores the return address.
- `sp` tracks the stack.
- Saved registers must be restored by the function if modified.
- Temporary registers do not need to be preserved across function calls.

### 4.2 Function Calls and Stack Management

The stack stores temporary data, local variables and saved registers during function execution.

The stack grows towards lower memory addresses.

Example:

```asm
# Function Prologue
addi sp, sp, -32
sd   ra, 24(sp)
sd   s0, 16(sp)

# Function Epilogue
ld   ra, 24(sp)
ld   s0, 16(sp)
addi sp, sp, 32
ret
```

**Prologue:** Reserves stack space and saves registers.

**Epilogue:** Restores saved registers, releases stack space and returns to the caller.

*Note: This is a simplified RV64 example. Actual stack frames depend on the function and ABI requirements.*

---

## 5. GNU RISC-V Compiler Toolchain

The GNU Compiler Toolchain provides the software utilities required to transform C source code into executable RISC-V machine code.

Cross-compilation allows programs to be developed on a host machine and compiled for a different target architecture.

### 5.1 Toolchain Components

| Tool | Purpose |
|---|---|
| GCC | Compiles C source code |
| GNU Assembler | Converts assembly into machine code |
| GNU Linker | Combines object files and libraries |
| GNU objdump | Disassembles and examines executable files |
| GNU readelf | Displays ELF executable information |
| Spike | Executes RISC-V programs through ISA simulation |

### 5.2 Compilation Workflow

The general compilation process is:

1. **Source Code:** Write the program in C.
2. **Compilation:** GCC translates the C code into assembly.
3. **Assembly:** The assembler generates object files.
4. **Linking:** The linker creates the executable.
5. **Disassembly:** GNU objdump reveals the generated instructions.
6. **Simulation:** Spike executes the compiled RISC-V program.

### 5.3 Native vs Cross Compilation

**Native GCC:** Compiles a program for the host machine's architecture.

**RISC-V GCC:** Cross-compiles the program for a RISC-V target.

Example:

```bash
gcc sum.c -o sum
./sum
```

RISC-V cross-compilation:

```bash
riscv64-unknown-elf-gcc -march=rv64imafd -mabi=lp64d sum.c -o sum.elf
```

Inspect the generated instructions:

```bash
riscv64-unknown-elf-objdump -d sum.elf
```

*The selected ISA extensions and ABI must match the intended target environment.*

---

## 6. Spike — RISC-V ISA Simulator

Spike is a functional RISC-V ISA simulator that allows developers to execute and debug RISC-V programs without requiring physical RISC-V hardware.

It is useful for:
- Executing compiled RISC-V binaries.
- Observing register values.
- Inspecting memory.
- Stepping through assembly instructions.
- Understanding program execution at the ISA level.

Example execution:

```bash
spike pk sum.elf
```

Here:
- `spike` launches the simulator.
- `pk` refers to the proxy kernel.
- `sum.elf` is the compiled RISC-V executable.

---

## 7. Practical Lab — Sum of Natural Numbers

The practical exercise connects C programming, compiler output and RISC-V instruction execution.

The task is to calculate the sum of the first `N` natural numbers.

**Mathematical expression:**

`Sum = N × (N + 1) / 2`

### Lab Workflow

1. Write a C program to calculate the sum.
2. Compile and execute it using native GCC.
3. Cross-compile the same program using the RISC-V GNU toolchain.
4. Disassemble the executable using GNU objdump.
5. Examine the RISC-V instructions generated by the compiler.
6. Execute the RISC-V binary using Spike.
7. Compare the native and simulated execution results.

### C Source Code and Output

![C program to calculate the sum of natural numbers](images/sum1ton.png)

### Generated RISC-V Assembly Instructions

![RISC-V disassembly of the sum program](images/mainints.png)

### RISC-V Execution Output

![Spike execution output](images/gccvsriscv.png)

This exercise demonstrates how a high-level C program is translated into architecture-specific instructions and executed by a RISC-V processor simulator.

---

## 8. Integer Representation and Data Types

Computer systems represent integers using binary digits (bits). The number of bits determines the range of values that can be represented.

### 8.1 Signed and Unsigned Integers

**Unsigned representation:** All bits represent the magnitude of a non-negative number.

**Signed representation:** Uses two's complement to represent both positive and negative numbers.

For an `n`-bit integer:

- Unsigned range: `0` to `2^n - 1`
- Signed range: `-2^(n-1)` to `2^(n-1) - 1`

### 8.2 Integer Ranges

| Representation | Minimum | Maximum |
|---|---:|---:|
| Signed 32-bit | -2,147,483,648 | 2,147,483,647 |
| Unsigned 32-bit | 0 | 4,294,967,295 |
| Signed 64-bit | -9,223,372,036,854,775,808 | 9,223,372,036,854,775,807 |
| Unsigned 64-bit | 0 | 18,446,744,073,709,551,615 |

### 8.3 Two's Complement Representation

Two's complement is the standard representation used for signed integer arithmetic in RISC-V.

To obtain the negative representation of a binary number:

1. Invert all bits.
2. Add 1 to the result.

The most significant bit indicates the sign in the signed interpretation.

### Integer Representation — Practical Exercise

## Additional Lab Exercises

### Exercise 1: Finding the Maximum Value of `unsigned long long int`

**C Program:**

```c
#include <stdio.h>
#include <math.h>

int main(){
    unsigned long long int max = (unsigned long long int) (pow(2,64)-1);
    printf("Highest number represented by unsigned long long int is %llu\n",max);
    return 0;
}
```

### Exercise 2: Finding the Maximum and Minimum Values of `signed long long int`

**C Program:**

```c
#include <stdio.h>
#include <math.h>

int main(){
    long long int max = (long long int)(pow(2,63)-1);
    long long int min = (long long int)(-pow(2,63));

    printf("Highest positive number represented by signed long long int is %lld\n",max);
    printf("Highest negative magnitude represented by signed long long int is %lld\n",min);

    return 0;
}
```

### Output for both, for 64-bit:

![](images/out.png)

**Key Observation:**
- `unsigned long long int` represents only non-negative values.
- `signed long long int` represents both positive and negative values.
- Both typically occupy 64 bits in the target environment.

---

## 9. Module 1 — Additional Practical Evidence

The following screenshots document the remaining workshop activities, experiments and execution results.

### Spike Debugging

![Spike debugging session](images/debugging.png)


## 10. Learning Outcomes

Upon completing Module 1, the following concepts and practical skills were covered:

- Understanding the RISC-V ISA and its modular architecture.
- Differentiating RV32I and RV64I base instruction sets.
- Identifying arithmetic, logical, memory and control-flow instructions.
- Understanding M, F and D extensions.
- Working with assembly instructions and assembler pseudo instructions.
- Understanding the RISC-V ABI, register conventions and function calls.
- Learning stack allocation, function prologues and epilogues.
- Understanding IEEE 754 single- and double-precision floating-point representation.
- Using the GNU RISC-V compiler toolchain for cross-compilation.
- Inspecting generated machine instructions using GNU objdump.
- Executing and debugging RISC-V programs using Spike.
- Understanding signed, unsigned and two's complement integer representation.

---

## Tools and Technologies

- C Programming Language
- RISC-V ISA and Assembly
- RISC-V GNU Compiler Toolchain
- GCC and GNU Assembler
- GNU objdump and readelf
- Spike RISC-V ISA Simulator
- Linux Development Environment

---

**Module 1 Complete — RISC-V ISA, GNU Toolchain, Assembly Fundamentals and Data Representation.**
