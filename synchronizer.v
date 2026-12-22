`timescale 1ns / 1ps
module synchronizer(clk_p, rst, async_in, sync_out);
input clk_p, rst;
input async_in;
output sync_out;
(* ASYNC_REG = "TRUE" *) reg [1:0] cs;
reg [1:0] ns;

// NSL - next state
always @(*)
begin
  ns = {cs[0], async_in};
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
assign sync_out = cs[1];
endmodule
