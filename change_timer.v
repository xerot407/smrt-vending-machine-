`timescale 1ns / 1ps
module change_timer(clk_p, rst_n, enable, count);
input clk_p, rst_n;
input enable;
output [31:0] count;
reg [31:0] cs;
reg [31:0] ns;

// NSL - next state
always @(*)
begin
  ns = enable ? cs + 1'b1 : 32'd0;
end

// CSL - state register
always @(posedge clk_p or negedge rst_n)
begin
  if (!rst_n)
    cs <= 0;
  else
    cs <= ns;
end

// OPL - output logic
assign count = cs;
endmodule
