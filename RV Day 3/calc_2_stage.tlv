\m4_TLV_version 1d: tl-x.org
\SV
  m4_makerchip_module
\TLV
  |calc
     @1
        // Reset and single-bit alternate cycle counter
        $reset = *reset;
        $cnt = $reset ? 1'b0 : >>1$cnt + 1'b1;
        $valid = $cnt;

        // Calculator inputs mapped from Makerchip random variables
        $val1[31:0] = {28'b0, $rand1[3:0]};
        $val2[31:0] = {28'b0, $rand2[3:0]};

        // Operation selector
        $op[1:0] = $rand3[1:0]; // Using $rand3 for decorrelated op selection

        // Pre-compute arithmetic operations in parallel for high efficiency
        $sum[31:0]  = $val1 + $val2;
        // Optimized: Absolute difference
        $diff[31:0] = ($val1 >= $val2) ? ($val1 - $val2) : ($val2 - $val1);
        $prod[31:0] = $val1 * $val2;
        $quot[31:0] = ($val2 != 0) ? ($val1 / $val2) : 32'b0;

     @2
        // Optimized Output Multiplexer
        $out[31:0] = ($reset || !$valid) ? 32'b0 :
                     ($op == 2'b00) ? $sum :
                     ($op == 2'b01) ? $diff :
                     ($op == 2'b10) ? $prod :
                                      $quot;

  // Simulation control & assertions
  *passed = *cyc_cnt > 40;
  *failed = 1'b0;

\SV
  endmodule
