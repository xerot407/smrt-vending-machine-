`timescale 1ns / 1ps
module timer_3s(clk_p, rst, timer_en, tick, done);
input clk_p, rst;
input timer_en, tick;
output done;
reg [1:0] cs;
reg [1:0] ns;

// NSL - next state
always @(*)
begin
  ns = cs;
  if (!timer_en)
    ns = 0;
  else if (tick)
    ns = cs + 1'b1;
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
// Assert on tick three so the controller exits S4 on that edge.
assign done = timer_en && tick && (cs == 2);
endmodule
