`timescale 1ns / 1ps
module Datapath(clk_p, rst, tick_1Hz, item_sel, coin_sel, add_coin,
                latch_item, dec_stock, timer_en, calc_change, refund,
                clear_credit, credit_ok, stock_ok, timer_done, credit, price, change);
input clk_p, rst, tick_1Hz, add_coin, latch_item, dec_stock, timer_en;
input calc_change, refund, clear_credit;
input [1:0] item_sel, coin_sel;
output credit_ok, stock_ok, timer_done;
output [7:0] credit, price, change;

reg [7:0] coin, price;
reg [3:0] stock_sel;
wire [3:0] stock_a, stock_b, stock_c, stock_d;
wire [1:0] item;

credit_reg CR(clk_p, rst, add_coin, clear_credit, coin, credit);
item_reg IR(clk_p, rst, latch_item, item_sel, item);
stock_reg A(clk_p, rst, dec_stock && item == 0, stock_a);
stock_reg B(clk_p, rst, dec_stock && item == 1, stock_b);
stock_reg C(clk_p, rst, dec_stock && item == 2, stock_c);
stock_reg D(clk_p, rst, dec_stock && item == 3, stock_d);
change_reg CH(clk_p, rst, calc_change, refund, credit, price, change);
timer_3s T(clk_p, rst, timer_en, tick_1Hz, timer_done);

// Combinational coin decoder
always @(*)
begin
  case (coin_sel)
    2'b01: coin = 5;
    2'b10: coin = 10;
    2'b11: coin = 25;
    default: coin = 0;
  endcase
end
// Price and stock multiplexers
always @(*)
begin
  case (item)
    2'b00: begin price = 15; stock_sel = stock_a; end
    2'b01: begin price = 20; stock_sel = stock_b; end
    2'b10: begin price = 25; stock_sel = stock_c; end
    2'b11: begin price = 30; stock_sel = stock_d; end
    default: begin price = 0; stock_sel = 0; end
  endcase
end
assign credit_ok = (credit >= price);
assign stock_ok = (stock_sel > 0);

endmodule
