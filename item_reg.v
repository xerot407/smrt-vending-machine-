`timescale 1ns / 1ps
module item_reg(clk_p, rst, load, selection, item);
input clk_p, rst;
input load;
input [1:0] selection;
output [1:0] item;
reg [1:0] cs;
reg [1:0] ns;

// NSL - next state
always @(*)
begin
  ns = load ? selection : cs;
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
assign item = cs;
endmodule
