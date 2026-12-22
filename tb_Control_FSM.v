`timescale 1ns / 1ps
module tb_Control_FSM();
reg tb_clk, tb_rst, tb_coin, tb_buy, tb_cancel;
reg tb_credit_ok, tb_stock_ok, tb_done;
wire [2:0] tb_state;
wire tb_add, tb_latch, tb_dec, tb_timer, tb_calc, tb_refund;
wire tb_clear, tb_show, tb_dispense, tb_low, tb_empty;
integer errors;

Control_FSM #(.HOLD_CYCLES(3)) F0(
  .clk_p(tb_clk), .rst_n(tb_rst), .coin_pulse(tb_coin),
  .buy_pulse(tb_buy), .cancel_pulse(tb_cancel),
  .credit_ok(tb_credit_ok), .stock_ok(tb_stock_ok), .timer_done(tb_done),
  .add_coin(tb_add), .latch_item(tb_latch), .dec_stock(tb_dec),
  .timer_en(tb_timer), .calc_change(tb_calc), .refund(tb_refund),
  .clear_credit(tb_clear), .show_change(tb_show), .dispense_led(tb_dispense),
  .low_credit_led(tb_low), .out_stock_led(tb_empty), .state(tb_state)
);

always #10 tb_clk=~tb_clk;

task check;
  input [2:0] expected;
  input ok;
  begin
    if (tb_state !== expected || ok !== 1'b1)
    begin
      errors = errors + 1;
      $display("FAIL time=%t expected=%d actual=%d", $time, expected, tb_state);
    end
  end
endtask

initial
begin
  errors = 0;
  tb_clk = 0;
  tb_rst = 1;
  tb_coin = 0;
  tb_buy = 0;
  tb_cancel = 0;
  tb_credit_ok = 0;
  tb_stock_ok = 1;
  tb_done = 0;

  // Apply an active-low pulse between rising clock edges.
  #20 tb_rst = 1'b0;
  #5 tb_rst = 1'b1;
  #15;
  check(0, !tb_dispense);
  tb_coin = 1;
  #20 tb_coin = 0;
  check(1, tb_add);
  #20 check(2, tb_latch && !tb_add);

  // Insufficient credit, then another coin
  tb_buy = 1;
  #20 tb_buy = 0;
  check(3, !tb_dec);
  #20 check(2, tb_low && !tb_empty && !tb_dec);
  tb_coin = 1;
  #20 tb_coin = 0;
  check(1, tb_add && !tb_low);
  #20 tb_credit_ok = 1;

  // Empty item, then a successful purchase
  tb_stock_ok = 0;
  tb_buy = 1;
  #20 tb_buy = 0;
  #20 check(2, tb_empty && !tb_dec);
  tb_stock_ok = 1;
  tb_buy = 1;
  #20 tb_buy = 0;
  #20 check(4, tb_dec && tb_dispense && tb_timer);
  #20 check(4, !tb_dec && tb_dispense);
  tb_done = 1;
  #20 tb_done = 0;
  check(5, tb_show && tb_calc && tb_clear && !tb_refund);
  #20 check(5, !tb_calc && !tb_clear && tb_show);
  #60 check(0, !tb_show);

  // Cancel and full refund
  tb_coin = 1;
  #20 tb_coin = 0;
  #20 tb_cancel = 1;
  #20 tb_cancel = 0;
  check(5, tb_refund && tb_clear && !tb_calc && !tb_dec);
  #20 check(5, !tb_refund && !tb_clear);
  #2 tb_rst = 1'b0;
  #2 check(0, !tb_show && !tb_dispense);
  if (errors == 0)
    $display("PASS: Control_FSM");
  else
    $display("FAIL: %d errors", errors);
  #50 $stop;
end
endmodule
