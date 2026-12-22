`timescale 1ns / 1ps
// Push Button architecture adapted from tariqjaved06/Verilog_DLD.
// This wrapper takes the role of top_button and keeps the vending-machine ports.
module Debouncer(clk_p, rst, btn, pulse);
input clk_p, rst, btn;
output pulse;
parameter [19:0] STABLE = 20'd1000000;
wire sync_btn, db_btn;

synchronizer Sync1(.clk_p(clk_p), .rst(rst), .async_in(btn),
                   .sync_out(sync_btn));
top_debounce #(.STABLE(STABLE)) Debounce1(
  .clk(clk_p), .rst_p(rst), .bounce_in(sync_btn), .debounce_out(db_btn));
lev_puls_conv L2P_1(.clk(clk_p), .rst_p(rst), .level_in(db_btn),
                    .pulse_out(pulse));
endmodule
