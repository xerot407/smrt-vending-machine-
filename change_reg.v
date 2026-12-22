`timescale 1ns / 1ps
module change_reg(clk_p, rst, calc_change, refund, credit, price, change);
input clk_p, rst;
input calc_change, refund;
input [7:0] credit, price;
output [7:0] change;
reg [7:0] cs;
reg [7:0] ns;

// NSL - next state
always @(*)
begin
  ns = cs;
  if (refund)
    ns = credit;
  else if (calc_change)
    ns = credit - price;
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
assign change = cs;
endmodule
