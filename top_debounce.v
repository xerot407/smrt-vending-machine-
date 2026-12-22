`timescale 1ns / 1ps
module top_debounce(clk, rst_p, bounce_in, debounce_out);
input clk, rst_p, bounce_in;
output debounce_out;
parameter [19:0] STABLE = 20'd1000000;
wire strt_w, cnt_w;

sm_debounce SM_de_1(.clk(clk), .rst_p(rst_p), .b_in(bounce_in),
                    .cnt(cnt_w), .strt(strt_w), .db_out(debounce_out));
counter_20ms #(.STABLE(STABLE)) C20_1(
  .clk_p(clk), .rst(rst_p), .strt(strt_w), .cnt_p(cnt_w));
endmodule
