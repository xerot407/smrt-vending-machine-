`timescale 1ns / 1ps
module counter_20ms(clk_p, rst, strt, cnt_p);
input clk_p, rst;
input strt;
output cnt_p;
parameter [19:0] STABLE = 20'd1000000; // 20 ms, minimum 3 samples
reg [19:0] cs;
reg [19:0] ns;

// NSL - next state
always @(*)
begin
  // First sample enters High1 or Low1. strt marks sample two.
  if (strt)
    ns = 20'd2;
  else if (cs == STABLE - 1'b1)
    ns = 0;
  else if (cs != 0)
    ns = cs + 1'b1;
  else
    ns = cs;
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
assign cnt_p = (cs == STABLE - 1'b1);
endmodule
