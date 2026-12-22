`timescale 1ns / 1ps
module credit_reg(clk_p, rst, add_coin, clear_credit, coin, credit);
input clk_p, rst;
input add_coin, clear_credit;
input [7:0] coin;
output [7:0] credit;
wire [8:0] sum;
reg [7:0] cs;
reg [7:0] ns;

assign sum = {1'b0, cs} + {1'b0, coin};

// NSL - next state
always @(*)
begin
  ns = cs;
  if (clear_credit)
    ns = 0;
  else if (add_coin && sum <= 9'd99)
    ns = sum[7:0];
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
assign credit = cs;
endmodule
