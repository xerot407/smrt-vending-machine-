`timescale 1ns / 1ps
module Top_Module(clk_p, btn, sw, led, seg, an, dp);
input clk_p;
input [3:0] btn, sw;
output [7:0] led;
output [6:0] seg;
output [3:0] an;
output dp;

parameter [25:0] SECOND = 26'd50000000;
parameter [15:0] SCAN = 16'd50000;
parameter [19:0] STABLE = 20'd1000000;
parameter HOLD_CYCLES = 100000000;

wire [3:0] sw2;
wire [1:0] coin_code;
wire rst_n;
wire boot, rst, reset_pulse, insert, buy, cancel, coin_pulse;
wire tick_1Hz, tick_1kHz, credit_ok, stock_ok, timer_done;
wire add_coin, latch_item, dec_stock, timer_en, calc_change, refund;
wire clear_credit, show_change, dispense_led, low_credit_led, out_stock_led;
wire [2:0] state;
wire [7:0] credit, price, change, display_price;

power_reset POR(clk_p, boot);
switch_sampler SW(clk_p, rst, sw, insert, sw2, coin_code);
assign rst = boot || reset_pulse;
assign rst_n = ~rst; // Only the FSM uses active-low reset.

// The reset button must not reset its own debouncer.
Debouncer #(.STABLE(STABLE)) B3(clk_p, boot, btn[3], reset_pulse);
Debouncer #(.STABLE(STABLE)) B2(clk_p, rst, btn[2], cancel);
Debouncer #(.STABLE(STABLE)) B1(clk_p, rst, btn[1], buy);
Debouncer #(.STABLE(STABLE)) B0(clk_p, rst, btn[0], insert);

assign coin_pulse = insert && (sw2[3:2] != 0);

Clock_Divider #(.SECOND(SECOND), .SCAN(SCAN)) C0(
  .clk_p(clk_p), .rst(rst), .timer_en(timer_en),
  .tick_1Hz(tick_1Hz), .tick_1kHz(tick_1kHz));

Control_FSM #(.HOLD_CYCLES(HOLD_CYCLES)) F0(
  .clk_p(clk_p), .rst_n(rst_n), .coin_pulse(coin_pulse),
  .buy_pulse(buy), .cancel_pulse(cancel), .credit_ok(credit_ok),
  .stock_ok(stock_ok), .timer_done(timer_done), .add_coin(add_coin),
  .latch_item(latch_item), .dec_stock(dec_stock), .timer_en(timer_en),
  .calc_change(calc_change), .refund(refund), .clear_credit(clear_credit),
  .show_change(show_change), .dispense_led(dispense_led),
  .low_credit_led(low_credit_led), .out_stock_led(out_stock_led), .state(state));

Datapath D0(
  .clk_p(clk_p), .rst(rst), .tick_1Hz(tick_1Hz), .item_sel(sw2[1:0]),
  .coin_sel(coin_code), .add_coin(add_coin), .latch_item(latch_item),
  .dec_stock(dec_stock), .timer_en(timer_en), .calc_change(calc_change),
  .refund(refund), .clear_credit(clear_credit), .credit_ok(credit_ok),
  .stock_ok(stock_ok), .timer_done(timer_done), .credit(credit),
  .price(price), .change(change));

assign display_price = (state == 0) ? 8'd0 : price;
SevenSeg_Driver S0(
  .clk_p(clk_p), .rst(rst), .tick_1kHz(tick_1kHz),
  .show_change(show_change), .credit(credit), .price(display_price),
  .change(change), .seg(seg), .an(an));

assign led = {state, 2'b00, out_stock_led, low_credit_led, dispense_led};
assign dp = 1'b1;
endmodule
