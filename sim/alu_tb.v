// Checks every input the switches can produce: 16 x 16 operands x 8 opcodes = 2048 cases.
`timescale 1ns/1ps

module alu_tb;
  reg  [3:0] a, b;
  reg  [2:0] op;
  wire [3:0] result;
  wire       zero, sign, carry, borrow;
  wire [6:0] seg_tens, seg_units, seg_op;

  alu dut (a, b, op, result, zero, sign, carry, borrow, seg_tens, seg_units, seg_op);

  integer i, errors = 0;
  reg [3:0] want;
  reg       want_c, want_b;

  function [3:0] digit(input [6:0] seg);
    case (seg)
      7'b0111111: digit = 0;  7'b0000110: digit = 1;  7'b1011011: digit = 2;
      7'b1001111: digit = 3;  7'b1100110: digit = 4;  7'b1101101: digit = 5;
      7'b1111100: digit = 6;  7'b0000111: digit = 7;  7'b1111111: digit = 8;
      7'b1100111: digit = 9;  default:    digit = 15;
    endcase
  endfunction

  initial begin
    for (i = 0; i < 2048; i = i + 1) begin
      {op, a, b} = i[10:0];
      #1;
      want_c = 0; want_b = 0;
      casez (op)
        3'b000: begin want = a + b; want_c = ({1'b0, a} + {1'b0, b}) > 15; end
        3'b001: begin want = a - b; want_b = a < b; end
        3'b010: want = a & b;
        3'b011: want = a | b;
        default: want = a ^ b;
      endcase
      if (result !== want || zero !== (want == 0) || sign !== want[3] ||
          carry !== want_c || borrow !== want_b ||
          digit(seg_tens) !== want / 10 || digit(seg_units) !== want % 10 ||
          digit(seg_op) !== (op > 4 ? 4 : op)) begin
        errors = errors + 1;
        $display("FAIL op=%b a=%0d b=%0d got=%0d want=%0d", op, a, b, result, want);
      end
    end
    if (errors) begin $display("%0d of 2048 cases failed", errors); $fatal(1); end
    $display("All 2048 cases passed");
    $finish;
  end
endmodule
