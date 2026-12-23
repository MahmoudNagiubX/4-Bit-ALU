// Behavioural models of the 74HC / CD4511 parts used in the build plan.
// Port names follow the datasheets, so each instance in alu.v can be
// compared directly with the pin tables in docs/wiring.md.
`timescale 1ns/1ps

module ic74hc08 (input [3:0] a, b, output [3:0] y); assign y = a & b; endmodule
module ic74hc32 (input [3:0] a, b, output [3:0] y); assign y = a | b; endmodule
module ic74hc86 (input [3:0] a, b, output [3:0] y); assign y = a ^ b; endmodule

// 4-bit full adder with carry
module ic74hc283 (input [3:0] a, b, input c0, output [3:0] s, output c4);
  assign {c4, s} = a + b + c0;
endmodule

// Quad 2-to-1 multiplexer, active-low enable
module ic74hc157 (input [3:0] a, b, input sel, e_n, output [3:0] y);
  assign y = e_n ? 4'b0000 : (sel ? b : a);
endmodule

// BCD to 7-segment decoder for common-cathode displays. seg = {g,f,e,d,c,b,a}
module cd4511 (input [3:0] d, input lt_n, bi_n, le, output reg [6:0] seg);
  reg [3:0] q;
  always @* if (!le) q = d;
  always @*
    if (!lt_n)      seg = 7'b1111111;
    else if (!bi_n) seg = 7'b0000000;
    else case (q)
      4'd0: seg = 7'b0111111;
      4'd1: seg = 7'b0000110;
      4'd2: seg = 7'b1011011;
      4'd3: seg = 7'b1001111;
      4'd4: seg = 7'b1100110;
      4'd5: seg = 7'b1101101;
      4'd6: seg = 7'b1111100;  // CD4511 draws 6 without the top bar
      4'd7: seg = 7'b0000111;
      4'd8: seg = 7'b1111111;
      4'd9: seg = 7'b1100111;  // and 9 without the bottom bar
      default: seg = 7'b0000000;  // blank for 10-15
    endcase
endmodule
