`timescale 1ns / 1ps
// Smart vending machine. FSM structure follows design_SM_SD.v.
module Control_FSM(clk_p, rst_n, coin_pulse, buy_pulse, cancel_pulse,
                   credit_ok, stock_ok, timer_done, add_coin, latch_item,
                   dec_stock, timer_en, calc_change, refund, clear_credit,
                   show_change, dispense_led, low_credit_led, out_stock_led, state);

input clk_p, rst_n, coin_pulse, buy_pulse, cancel_pulse;
input credit_ok, stock_ok, timer_done;
output add_coin, latch_item, dec_stock, timer_en, calc_change, refund;
output clear_credit, show_change, dispense_led, low_credit_led, out_stock_led;
output [2:0] state;

parameter HOLD_CYCLES = 100000000; // 2 seconds at 50 MHz, minimum 1
localparam s0 = 3'b000; // IDLE
localparam s1 = 3'b001; // ACCEPT_COIN
localparam s2 = 3'b010; // SELECT_ITEM
localparam s3 = 3'b011; // CHECK_CREDIT
localparam s4 = 3'b100; // DISPENSE
localparam s5 = 3'b101; // RETURN_CHANGE

reg [2:0] cs, ns;
wire [31:0] count;
reg add_coin, latch_item, timer_en, show_change, dispense_led;

control_pulses CP(clk_p, rst_n, cs, ns, dec_stock, calc_change, refund, clear_credit);
error_flags EF(clk_p, rst_n, cs == s3, ns != s2, credit_ok, stock_ok,
               low_credit_led, out_stock_led);
change_timer CT(clk_p, rst_n, cs == s5 && ns == s5, count);

assign state = cs;

// CSL - Current state logic (Sequential logic)
always@(posedge clk_p or negedge rst_n)
begin
  if (rst_n==1'b0)
    cs <= s0;
  else
    cs <= ns;
end

// NSL - Next state logic (Combinational logic)
always@(*)
begin
  ns=cs;
  case(cs)
    s0:
    begin
      if (coin_pulse==1'b1)
        ns=s1;
      else
        ns=s0;
    end

    s1:
    begin
      ns=s2;
    end

    s2:
    begin
      if (cancel_pulse==1'b1)
        ns=s5;
      else if (coin_pulse==1'b1)
        ns=s1;
      else if (buy_pulse==1'b1)
        ns=s3;
      else
        ns=s2;
    end

    s3:
    begin
      if (credit_ok==1'b1 && stock_ok==1'b1)
        ns=s4;
      else
        ns=s2;
    end

    s4:
    begin
      if (timer_done==1'b1)
        ns=s5;
      else
        ns=s4;
    end

    s5:
    begin
      if (count==HOLD_CYCLES)
        ns=s0;
      else
        ns=s5;
    end

    default: ns=s0;
  endcase
end

// OPL - Output combinational logic
always@(cs)
begin
  add_coin=1'b0;
  latch_item=1'b0;
  timer_en=1'b0;
  dispense_led=1'b0;
  show_change=1'b0;

  if (cs==s1)
    add_coin=1'b1;
  if (cs==s2)
    latch_item=1'b1;
  if (cs==s4)
  begin
    timer_en=1'b1;
    dispense_led=1'b1;
  end
  if (cs==s5)
    show_change=1'b1;
end

endmodule
