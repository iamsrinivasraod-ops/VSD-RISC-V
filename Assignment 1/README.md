# Assignment 2 - Student-ID-Based Pipelined Arithmetic Using TL-Verilog

**Student Name:** `D. Srinivas Rao`
**Student Roll Number:** `24EG104A06`

## 1. Student-ID-Based Parameters

The original roll number is used for Questions 1-3. For Question 4, the alphabets are removed and five digits are selected as requested.

### 1.1 Arithmetic operation

The last digit of `24EG104A06` is **6**.

According to the assignment table, digits 6 and 7 select:

\[
Y = (A x B) + C
\]

### 1.2 Pipeline depth

The second-last digit is **0**. Digits 0, 1 and 2 require a **two-stage pipeline**.

### 1.3 Valid-control condition

The first digit is **2**. Digits 0, 1 and 2 require the circuit to **accept input data every cycle**.

Therefore, `valid_in` is kept at `1` for every cycle and is propagated to `valid_out` through the pipeline.

## 2. Derivation of A, B, C and D

For Question 4, remove the alphabets from the roll number:

`24EG104A06` -> `2410406`

The instruction allows any five digits to be selected. I selected the **first five digits**, in the same order:

`24104`

So, the five digits are:

- d1 = 2
- d2 = 4
- d3 = 1
- d4 = 0
- d5 = 4

Using the formulas in the assignment:

| Operand | Calculation | Value |
|---|---:|---:|
| A | (10 x 2) + 4 | **24** |
| B | Middle digit = 1 | **1** |
| C | (10 x 0) + 4 | **4** |
| D | 2 + 4 + 1 + 0 + 4 | **11** |

`D` is derived as required, but it is not used in the selected operation `Y = (A x B) + C`.

## 3. Expected Arithmetic Result

Substitute the operands into the assigned operation:

\[
Y = (A x B) + C
\]

\[
Y = (24 x 1) + 4 = 28
\]

**Expected result: `Y = 28`**

## 4. TL-Verilog Design

The design uses exactly two pipeline stages:

- **Stage 1 (`@1`):** Store the selected operands and calculate `A x B`.
- **Stage 2 (`@2`):** Add `C` to the registered product and produce `Y`.

The valid signal is set to `1` at the input because the assigned condition is to accept data every cycle. It is passed from Stage 1 to Stage 2 so that `valid_out` stays aligned with the result.

### Complete TL-Verilog Source Code

Paste this code into the TL-Verilog editor in Makerchip:

```tlv
\m4_TLV_version 1d: tl-x.org
\SV
   m4_makerchip_module
\TLV
   // Connect Makerchip reset.
   $reset = *reset;

   |calc
      @1
         // Fixed operands derived from 24104.
         $op_a[6:0] = 7'd24;
         $op_b[3:0] = 4'd1;
         $op_c[6:0] = 7'd4;

         // The assigned condition is to accept data every cycle.
         $valid_in = 1'b1;

         // Stage 1: multiplication.
         $product[9:0] = $op_a * $op_b;
         $valid_stage1 = $valid_in;

      @2
         // Stage 2: addition.
         $result[9:0] = $product + $op_c;
         $valid_out = $valid_stage1;

   *passed = 1'b0;
   *failed = 1'b0;
\SV
   endmodule
```

### Signal Widths

- `A` and `C` use 7 bits because each is formed from two decimal digits and can be at most 99.
- `B` uses 4 bits because it is one decimal digit and can be at most 9.
- `product` and `Y` use 10 bits. The largest possible result from these operand rules is `(99 x 9) + 99 = 990`, which fits in 10 bits.
- `D` uses 6 bits because the sum of five decimal digits can be at most 45.

## 5. Questionnaire / Submission Requirements

### 1. Show the Student ID and derive all arithmetic operands.

Student Roll Number: `24EG104A06`.

For Question 4, removing the alphabets gives `2410406`. The first five digits, `24104`, were selected. This gives `A = 24`, `B = 1`, `C = 4` and `D = 11`.

### 2. Identify the assigned arithmetic operation.

The last digit is 6. Therefore, the assigned operation is:

\[
Y = (A \times B) + C
\]

### 3. Determine the required pipeline depth.

The second-last digit is 0. Therefore, the required pipeline depth is **two stages**.

### 4. Implementing the specified valid-control condition.

The first digit is 2. Therefore, input data must be accepted **every cycle**. The code sets `valid_in = 1` and propagates it to `valid_out` through the two pipeline stages.

### 5. Calculating the expected arithmetic result manually.

`Y = (24 x 1) + 4 = 28`.

### 6. Waveform and diagram screenshot.

**Waveform screenshot:**
[Makerchip waveform](images/waveform.png)

**Diagram screenshot:**
[Makerchip diagram](images/diagram.png)

### 7. Conclusion

The expected waveform shows the multiplication result `24` in Stage 1. In the following cycle, Stage 2 adds `C = 4` and produces `Y = 28`. The valid signal moves through the same pipeline boundary, so `valid_out` becomes 1 when the corresponding result is available.

When checking the Makerchip waveform, the expected steady-state values are:

- `product = 24`
- `Y = 28`
- `valid_in = 1`
- `valid_stage1 = 1`
- `valid_out = 1`

The output must be treated as meaningful only when `valid_out = 1`. 

### 8. Cycle-by-cycle propagation of data and valid signals.

| Cycle | Stage 1 | Stage 2 |
|---|---|---|
| First cycle | Accept `A = 24`, `B = 1`, `C = 4`; calculate `product = 24`; `valid_stage1 = 1` | The first transaction has not yet reached the output stage. |
| Next cycle | Accept the next input transaction; the same values are used in this example. | Receive the previous product and `C`; calculate `Y = 24 + 4 = 28`; `valid_out = 1`. |
| Following cycles | Continue accepting inputs every cycle and calculating the product. | Continue producing `Y = 28` every cycle with `valid_out = 1`. |

The data and valid signals pass through the same stage boundary, keeping the result and its valid indication aligned.

### 9. Justify the selected pipeline partitioning.

The assignment requires two stages. Multiplication is placed in Stage 1 and addition is placed in Stage 2. This divides the assigned operation into two simple steps, follows the required pipeline depth and allows a new input to be accepted every cycle.

## 10. Final Parameter Summary

| Parameter | Assigned value |
|---|---|
| Student Roll Number | `24EG104A06` |
| Five selected digits for Question 4 | `24104` |
| A | 24 |
| B | 1 |
| C | 4 |
| D | 11 |
| Operation | `Y = (A x B) + C` |
| Pipeline depth | 2 stages (`@1`, `@2`) |
| Valid condition | Accept input every cycle |
| Expected output | **28** |

