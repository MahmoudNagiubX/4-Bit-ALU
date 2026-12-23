// 4-bit ALU, wired chip by chip as in the five-board plan (docs/wiring.md).
//   op 000 ADD, 001 SUB, 010 AND, 011 OR, 1xx XOR
`timescale 1ns/1ps

module alu (
  input  [3:0] a, b,
  input  [2:0] op,
  output [3:0] result,
  output       zero, sign, carry, borrow,
  output [6:0] seg_tens, seg_units, seg_op
);
  // Board 2: arithmetic. SUB inverts B and adds 1.
  wire [3:0] b_inv, arith;
  wire       cout;
  ic74hc86  u_binv  (.a(b), .b({4{op[0]}}), .y(b_inv));
  ic74hc283 u_adder (.a(a), .b(b_inv), .c0(op[0]), .s(arith), .c4(cout));

  // Board 3: logic
  wire [3:0] and_out, or_out, xor_out;
  ic74hc08 u_and (.a(a), .b(b), .y(and_out));
  ic74hc32 u_or  (.a(a), .b(b), .y(or_out));
  ic74hc86 u_xor (.a(a), .b(b), .y(xor_out));

  // Board 4: selector
  wire [3:0] logic_sel, mid;
  ic74hc157 u_mux1 (.a(and_out), .b(or_out),    .sel(op[0]), .e_n(1'b0), .y(logic_sel));
  ic74hc157 u_mux2 (.a(arith),   .b(logic_sel), .sel(op[1]), .e_n(1'b0), .y(mid));
  ic74hc157 u_mux3 (.a(mid),     .b(xor_out),   .sel(op[2]), .e_n(1'b0), .y(result));

  // Board 5: binary to decimal. Results 10-15 get +6 so the units digit is valid BCD.
  wire       tens = result[3] & (result[2] | result[1]);
  wire [3:0] units;
  wire       unused_c4;
  ic74hc283 u_bcd (.a(result), .b({1'b0, tens, tens, 1'b0}), .c0(1'b0), .s(units), .c4(unused_c4));
  cd4511 u_tens  (.d({3'b000, tens}), .lt_n(1'b1), .bi_n(1'b1), .le(1'b0), .seg(seg_tens));
  cd4511 u_units (.d(units),          .lt_n(1'b1), .bi_n(1'b1), .le(1'b0), .seg(seg_units));
  cd4511 u_op    (.d({1'b0, op[2], ~op[2] & op[1], ~op[2] & op[0]}),
                  .lt_n(1'b1), .bi_n(1'b1), .le(1'b0), .seg(seg_op));

  // Flags
  assign zero   = ~|result;
  assign sign   = result[3];
  assign carry  =  cout & ~op[2] & ~op[1] & ~op[0];
  assign borrow = ~cout & ~op[2] & ~op[1] &  op[0];
endmodule
