# RISC-V MYTH Workshop — Day 3: Digital Logic with TL-Verilog

A hands-on guide to building digital circuits in the Makerchip IDE using Transaction-Level Verilog (TL-Verilog). This day covers the logic foundations you'll need before building a RISC-V processor.

---

## What You'll Learn

By the end of this session you'll be able to:

- Build combinational circuits: gates, multiplexers, adders, and a four-function calculator
- Add state with registers, clocks, and feedback to create counters and sequential logic
- Split work across pipeline stages to improve timing and throughput
- Use validity signals to distinguish real transactions from pipeline bubbles
- Add a single-word memory with store/recall operations

---

## Getting Started

### Makerchip IDE

[Makerchip](https://makerchip.com/) runs in your browser — no installation needed. It provides:
- Code editor with syntax highlighting
- Live compilation and error reporting
- Waveform viewer for debugging
- Auto-generated circuit diagrams

### Minimal Starter Template

```tl-verilog
\m4_TLV_version 1d: tl-x.org
\SV
   m4_makerchip_module
\TLV
   // Your logic goes here
   *passed = *cyc_cnt > 40;
   *failed = 1'b0;
\SV
endmodule
```

**Key conventions:**
- `\SV` / `\TLV` switch between SystemVerilog and TL-Verilog contexts
- Use **three spaces** per indentation level (not tabs)
- `$name` declares a TL-Verilog signal
- `*reset` comes from the simulation harness

---

## Part 1: Combinational Logic

### Gates & Boolean Operations

Combinational circuits have no memory — output depends only on current inputs.

| Operation | Symbol | Description |
|-----------|--------|-------------|
| NOT | `~a` | Inverts the input |
| AND | `a & b` | High only when both inputs are high |
| OR | `a \| b` | High when either input is high |
| XOR | `a ^ b` | High when inputs differ |

Bitwise operators (`&`, `|`, `^`, `~`) work per-bit on vectors. Logical operators (`&&`, `||`, `!`) treat the whole value as a single boolean.

```tl-verilog
$out_and = $a & $b;
$out_or  = $a | $b;
$out_not = ~$a;
$out_xor = $a ^ $b;
```

### Multiplexers (MUX)

A MUX selects between inputs based on a control signal.

```tl-verilog
// 2-to-1 MUX
$out = $sel ? $in1 : $in2;

// 4-to-1 using chained ternary (priority order)
$out[7:0] = $sel[1:0] == 2'b00 ? $a[7:0] :
            $sel[1:0] == 2'b01 ? $b[7:0] :
            $sel[1:0] == 2'b10 ? $c[7:0] :
                                    $d[7:0];
```

### Vectors

Group bits into a single signal: `[7:0]` = 8 bits, `[31:0]` = 32 bits.

```tl-verilog
$a[7:0] = $rand1[7:0];
$b[7:0] = $rand2[7:0];
$out[7:0] = $a ^ $b;  // Bitwise XOR across all 8 bits
```

Width mismatches cause truncation — keep inputs and outputs aligned.

### Adders

**Half adder** (2 inputs):
```tl-verilog
$sum   = $a ^ $b;
$carry = $a & $b;
```

**Full adder** (3 inputs — includes carry-in):
```tl-verilog
$sum   = $a ^ $b ^ $cin;
$carry = ($a & $b) | ($cin & ($a ^ $b));
```

Chain full adders for multi-bit addition.

### Combinational Calculator

Four operations in parallel, selected by a 2-bit opcode:

| Opcode | Operation |
|--------|-----------|
| `00` | Add |
| `01` | Subtract |
| `10` | Multiply |
| `11` | Divide |

```tl-verilog
$val1[31:0] = $rand1[3:0];
$val2[31:0] = $rand2[3:0];
$op[1:0]    = $rand3[1:0];

$sum[31:0]  = $val1 + $val2;
$diff[31:0] = $val1 - $val2;
$prod[31:0] = $val1 * $val2;
$quot[31:0] = ($val2 != 0) ? ($val1 / $val2) : 32'b0;

$out[31:0] = ($op == 2'b00) ? $sum :
             ($op == 2'b01) ? $diff :
             ($op == 2'b10) ? $prod : $quot;
```

> **Note:** Division by zero returns 0. Subtraction wraps modulo 2³² (unsigned).

---

## Part 2: Sequential Logic

Sequential circuits store state between clock cycles using registers.

### Core Concepts

- **Clock** — timing signal that triggers register updates
- **Reset** — forces a known initial state (usually zero)
- **Feedback** — using a previous output as the next input
- **`>>1$signal`** — value from the previous cycle
- **`>>2$signal`** — value from two cycles ago

### Free-Running Counter

```tl-verilog
$reset = *reset;
$cnt[31:0] = $reset ? 32'b0 : (>>1$cnt + 32'd1);
```

On reset: counter = 0. Otherwise: counter = previous + 1. Wraps at 2³².

### Fibonacci Generator

Each value is the sum of the previous two:

```tl-verilog
$reset = *reset;
$num[31:0] = $reset ? 32'd1 : (>>1$num + >>2$num);
```

Requires two-cycle feedback (`>>1` and `>>2`).

### Sequential Calculator

Unlike the combinational version, this remembers the last result and uses it as the first operand for the next operation — like a desk calculator.

```tl-verilog
$reset = *reset;
$val1[31:0] = >>1$out;          // Feedback: previous output
$val2[31:0] = $rand2[3:0];      // New operand
$op[1:0]    = $rand3[1:0];      // Operation select

$sum[31:0]  = $val1 + $val2;
$diff[31:0] = $val1 - $val2;
$prod[31:0] = $val1 * $val2;
$quot[31:0] = ($val2 != 0) ? $val1 / $val2 : 32'b0;

$out[31:0] = $reset ? 32'b0 :
             ($op == 2'b00) ? $sum :
             ($op == 2'b01) ? $diff :
             ($op == 2'b10) ? $prod : $quot;
```

After reset: `out = 0`. Next add(4) → `out = 4`. Next add(3) → `out = 7`.

---

## Part 3: Pipelining

Long combinational chains limit clock speed. Pipelining breaks work into stages separated by registers.

### Why Pipeline?

- **Shorter logic per stage** → higher clock frequency
- **Overlapped execution** → multiple operations in flight
- **Clear timing boundaries** → easier reasoning about data flow

### Stage Syntax

```tl-verilog
|calc
   @1
      $aa_sq[31:0] = $aa * $aa;
      $bb_sq[31:0] = $bb * $bb;
   @2
      $cc_sq[31:0] = $aa_sq + $bb_sq;
   @3
      // Square root would go here
```

- `@1`, `@2`, `@3` = pipeline stages
- Signals automatically flow forward across stage boundaries
- Makerchip infers pipeline registers

### Retiming

Moving logic between stages without changing functionality. All dependent signals, feedback paths, and consumers must stay aligned.

### Two-Cycle Calculator

Split the calculator across two stages:
- **Stage 1**: Compute all four arithmetic results
- **Stage 2**: Select output based on opcode

Feedback changes from `>>1$out` to `>>2$out` because output is now two cycles downstream.

```tl-verilog
|calc
   @1
      $reset = *reset;
      $phase = $reset ? 1'b0 : ~>>1$phase;  // Alternates 0/1
      $val1[31:0] = >>2$out;                // Two-cycle feedback
      $val2[31:0] = $rand2[3:0];
      $op[1:0]    = $rand3[1:0];
      $sum[31:0]  = $val1 + $val2;
      $diff[31:0] = $val1 - $val2;
      $prod[31:0] = $val1 * $val2;
      $quot[31:0] = ($val2 != 0) ? $val1 / $val2 : 32'b0;
   @2
      $out[31:0] = ($reset || !$phase) ? 32'b0 :
                   ($op == 2'b00) ? $sum :
                   ($op == 2'b01) ? $diff :
                   ($op == 2'b10) ? $prod : $quot;
```

`$phase` toggles each cycle — only every other cycle produces a meaningful output.

---

## Part 4: Validity & Conditional Execution

### The Problem

Pipeline stages sometimes hold "bubble" data — values that don't represent real transactions. Without a validity signal, you might accidentally treat garbage as a result.

### Validity Signal

- `valid = 1` → this cycle carries real data
- `valid = 0` → ignore the numeric value on this cycle

### `when` Scopes

```tl-verilog
?$valid
   @1
      $result[31:0] = $a + $b;
```

Logic inside `?$valid` only executes when valid is true. Downstream logic automatically inherits validity.

### Reset + Validity

Reset must work even when valid is false:

```tl-verilog
$valid_or_reset = $valid || $reset;
```

Use `?$valid_or_reset` for state initialization.

### Total Distance Accumulator

Adds valid distance samples to a running total; ignores invalid ones.

```tl-verilog
$total[31:0] = $reset ? 32'b0 :
               $valid ? (>>1$total + $distance) : >>1$total;
```

Example: distances [3, invalid, 5] → totals [3, 3, 8]

### Validated Two-Cycle Calculator

Replace the `$phase` hack with explicit validity:

```tl-verilog
|calc
   @1
      $reset = *reset;
      $cnt = $reset ? 1'b0 : ~>>1$cnt;
      $valid = $cnt;
      $valid_or_reset = $valid || $reset;
   ?$valid_or_reset
      @1
         $val1[31:0] = >>2$out;
         $val2[31:0] = $rand2[3:0];
         $op[1:0]    = $rand3[1:0];
         $sum[31:0]  = $val1 + $val2;
         $diff[31:0] = $val1 - $val2;
         $prod[31:0] = $val1 * $val2;
         $quot[31:0] = ($val2 != 0) ? $val1 / $val2 : 32'b0;
      @2
         $out[31:0] = $reset ? 32'b0 :
                      ($op == 2'b00) ? $sum :
                      ($op == 2'b01) ? $diff :
                      ($op == 2'b10) ? $prod : $quot;
```

Now only valid cycles produce meaningful outputs.

---

## Part 5: Single-Word Memory

Add a 32-bit register that can be explicitly stored and recalled.

### Operations (3-bit opcode)

| Opcode | Mnemonic | Behavior |
|--------|----------|----------|
| `000` | ADD | `val1 + val2` |
| `001` | SUB | `val1 - val2` |
| `010` | MUL | `val1 * val2` |
| `011` | DIV | `val1 / val2` |
| `100` | RECALL | Load memory value to output |
| `101` | STORE | Save `val1` into memory |

### Memory Update Logic

```tl-verilog
$op[2:0] = $rand3[2:0];

// Memory: hold, store, or clear on reset
$mem[31:0] = $reset ? 32'b0 :
             ($op == 3'b101) ? $val1 : >>2$mem;

// Output: arithmetic, recall, or pass-through
$out[31:0] = $reset ? 32'b0 :
             ($op == 3'b000) ? $sum :
             ($op == 3'b001) ? $diff :
             ($op == 3'b010) ? $prod :
             ($op == 3'b011) ? $quot :
             ($op == 3'b100) ? >>2$mem :
                                 $val1;
```

**Verification checklist:**
- [ ] Reset clears memory to 0
- [ ] Arithmetic operations work normally
- [ ] STORE captures the intended value
- [ ] Non-STORE cycles retain the stored value
- [ ] RECALL returns the stored value
- [ ] Validity and feedback delays stay aligned

---

## TL-Verilog Quick Reference

| Syntax | Meaning |
|--------|---------|
| `$name` | Signal declaration |
| `[31:0]` | 32-bit vector |
| `|calc` | Pipeline scope |
| `@1`, `@2` | Pipeline stages |
| `>>1$sig` | Value from 1 cycle ago |
| `>>2$sig` | Value from 2 cycles ago |
| `?$valid` | Conditional (when) scope |
| `?:` | Ternary select |
| `*reset` | External reset from harness |
| `2'b10` | 2-bit binary constant |
| `32'd1` | 32-bit decimal constant |

---

## Debugging Workflow

1. **Compile** — check the log for the first error (later errors cascade)
2. **Diagram** — verify signal connections and stage placement
3. **Waveform** — plot `reset`, `valid`, `op`, `val1`, `val2`, `out`
4. **Timing** — confirm producer/consumer stage alignment
5. **Edge cases** — test reset, divide-by-zero, invalid cycles

### Common Issues

| Symptom | Likely Cause |
|---------|--------------|
| Compile error near `@` | Indentation/scope mismatch |
| Output stuck at 0 | Reset stuck active or valid suppressed |
| Wrong cycle result | Stage timing mismatch (`>>1` vs `>>2`) |
| Huge number after subtract | Unsigned wraparound — check signedness |
| Division garbage | Zero divisor not guarded |
| Memory changes unexpectedly | Missing hold path in update mux |
| Waveform shows data on invalid cycles | Normal — gate observation with valid signal |

---

## Key Takeaways

1. **Combinational first** — gates, MUXes, vectors, adders, calculator
2. **Add state** — registers, clock, reset, feedback (`>>1`, `>>2`)
3. **Pipeline for speed** — stages (`@1`, `@2`), retiming, overlapped work
4. **Track validity** — distinguish real transactions from bubbles
5. **Explicit memory** — store/recall with controlled update logic

These patterns — combinational datapaths, sequential state, pipelined timing, validity gating, and addressable storage — are the building blocks for the RISC-V processor coming in later days.

---

*Based on the RISC-V MYTH Workshop by Steve Hoover. Original materials at [stevehoover/RISC-V_MYTH_Workshop](https://github.com/stevehoover/RISC-V_MYTH_Workshop).*
