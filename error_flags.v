`timescale 1ns / 1ps
module error_flags(clk_p, rst_n, load, clear, credit_ok, stock_ok, low_credit, no_stock);
input clk_p, rst_n;
input load, clear, credit_ok, stock_ok;
output low_credit, no_stock;
reg [1:0] cs;
reg [1:0] ns;

// NSL - next state
always @(*)
begin
  ns = cs;
  if (load)
    ns = {stock_ok && !credit_ok, !stock_ok};
  else if (clear)
    ns = 0;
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
assign low_credit = cs[1];
assign no_stock = cs[0];
endmodule
