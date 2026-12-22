`timescale 1ns / 1ps
module power_reset(clk_p, boot);
input clk_p;
output boot;
reg [3:0] cs, ns;

// NSL
always @(*)
  ns = {cs[2:0], 1'b0};

// CSL - FPGA configuration starts a four-cycle reset.
initial cs = 4'b1111;
always @(posedge clk_p)
  cs <= ns;

// OPL
assign boot = cs[3];
endmodule
