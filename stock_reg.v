`timescale 1ns / 1ps
module stock_reg(clk_p, rst, decrement, stock);
input clk_p, rst;
input decrement;
output [3:0] stock;
reg [3:0] cs;
reg [3:0] ns;

// NSL - next state
always @(*)
begin
  ns = cs;
  if (decrement && cs != 0)
    ns = cs - 1'b1;
end

// CSL - state register
always @(posedge clk_p or posedge rst)
begin
  if (rst)
    cs <= 4'd5;
  else
    cs <= ns;
end

// OPL - output logic
assign stock = cs;
endmodule
