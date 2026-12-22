`timescale 1ns / 1ps
module timer_1s(clk_p, rst, timer_en, tick);
input clk_p, rst;
input timer_en;
output tick;
parameter [25:0] SECOND = 26'd50000000;
reg [25:0] cs;
reg [25:0] ns;

// NSL - next state
always @(*)
begin
  if (!timer_en || cs == SECOND - 1'b1)
    ns = 0;
  else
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
assign tick = timer_en && (cs == SECOND - 1'b1);
endmodule
