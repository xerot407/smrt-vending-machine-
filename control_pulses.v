`timescale 1ns / 1ps
module control_pulses(clk_p, rst_n, current, following, dec_stock, calc_change, refund, clear_credit);
input clk_p, rst_n;
input [2:0] current, following;
output dec_stock, calc_change, refund, clear_credit;
localparam SELECT_ITEM=2, CHECK_CREDIT=3, DISPENSE=4, RETURN_CHANGE=5;
reg [3:0] cs;
reg [3:0] ns;

// NSL - next state
always @(*)
begin
  ns[3] = (current == CHECK_CREDIT && following == DISPENSE);
  ns[2] = (current == DISPENSE && following == RETURN_CHANGE);
  ns[1] = (current == SELECT_ITEM && following == RETURN_CHANGE);
  ns[0] = (current != RETURN_CHANGE && following == RETURN_CHANGE);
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
assign {dec_stock, calc_change, refund, clear_credit} = cs;
endmodule
