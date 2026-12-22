`timescale 1ns / 1ps
module display_mux(clk_p, rst, tick, left_bcd, right_bcd, digit, an);
input clk_p, rst;
input tick;
input [7:0] left_bcd, right_bcd;
output reg [3:0] digit, an;
reg [1:0] cs;
reg [1:0] ns;

// NSL - next state
always @(*)
begin
  ns = tick ? cs + 1'b1 : cs;
end

// CSL - state register
always @(posedge clk_p or posedge rst)
begin
  if (rst)
    cs <= 0;
  else
    cs <= ns;
end

// OPL - output logic
always @(*)
begin
  case (cs)
    0: begin an = 4'b1110; digit = right_bcd[3:0]; end
    1: begin an = 4'b1101; digit = right_bcd[7:4]; end
    2: begin an = 4'b1011; digit = left_bcd[3:0]; end
    3: begin an = 4'b0111; digit = left_bcd[7:4]; end
    default: begin an = 4'b1111; digit = 0; end
  endcase
end


endmodule
