`timescale 1ns / 1ps
module timer_1ms(clk_p, rst, tick);
input clk_p, rst;
output tick;
parameter [15:0] SCAN = 16'd50000;
reg [15:0] cs;
reg [15:0] ns;

// NSL - next state
always @(*)
begin
  ns = (cs == SCAN - 1'b1) ? 16'd0 : cs + 1'b1;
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
assign tick = (cs == SCAN - 1'b1);
endmodule
