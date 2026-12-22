`timescale 1ns / 1ps
module switch_sampler(clk_p, rst, sw, insert, sampled, coin_code);
input clk_p, rst;
input [3:0] sw;
input insert;
output [3:0] sampled;
output [1:0] coin_code;
// cs[3:0] first stage, cs[7:4] second stage, cs[9:8] stored coin.
reg [9:0] cs;
reg [9:0] ns;

// NSL - next state
always @(*)
begin
  ns[3:0] = sw;
  ns[7:4] = cs[3:0];
  ns[9:8] = insert ? cs[7:6] : cs[9:8];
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
assign sampled = cs[7:4];
assign coin_code = cs[9:8];
endmodule
