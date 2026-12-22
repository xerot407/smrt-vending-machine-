`timescale 1ns / 1ps
module tb_Top_Module();
reg tb_clk;
reg [3:0] tb_btn, tb_sw;
wire [7:0] tb_led;
wire [6:0] tb_seg;
wire [3:0] tb_an;
wire tb_dp;
integer errors, i, cycles, checks;
reg [5:0] seen;
reg [3:0] digits;

// Short delays for simulation only. One simulated second = 20 clocks.
Top_Module #(.SECOND(26'd20), .SCAN(16'd2), .STABLE(20'd3),
             .HOLD_CYCLES(30)) T0(
  .clk_p(tb_clk), .btn(tb_btn), .sw(tb_sw), .led(tb_led),
  .seg(tb_seg), .an(tb_an), .dp(tb_dp));

always #10 tb_clk=~tb_clk;

task check;
  input ok;
  input [8*48-1:0] label;
  begin
    checks = checks + 1;
    if (ok !== 1'b1)
    begin
      errors = errors + 1;
      $display("FAIL %t %s", $time, label);
    end
  end
endtask

always @(negedge tb_clk)
begin
  if (T0.state < 6)
    seen[T0.state] = 1;
  if (tb_led[0])
    cycles = cycles + 1;
end

task press;
  input [1:0] key;
  begin
    tb_btn[key] = 1;
    #140 tb_btn[key] = 0;
    #140;
  end
endtask

task purchase;
  input [7:0] expected;
  begin
    cycles = 0;
    press(1);
    check(tb_led[0] && T0.state == 4, "dispense starts");
    tb_sw[1:0] = ~tb_sw[1:0];
    #1200;
    check(cycles == 60, "exactly three seconds");
    check(T0.state == 5 && T0.credit == 0 && T0.change == expected,
          "change and credit after purchase");
    check(T0.S0.right_bcd == {4'd0,expected[3:0]} && T0.show_change,
          "change display");
    #600;
    check(T0.state == 0 && T0.S0.right_bcd == 0, "return to idle");
  end
endtask

initial
begin
  $dumpfile("Vending_Machine.vcd");
  $dumpvars(0,tb_Top_Module);
  tb_clk = 0;
  tb_sw = 0;
  tb_btn = 0;
  errors = 0;
  checks = 0;
  cycles = 0;
  seen = 0;
  digits = 0;
  #200;
  check(T0.state == 0 && T0.credit == 0 && tb_dp, "power up");
  repeat (8)
  begin
    #20;
    digits = digits | ~tb_an;
    check(tb_seg == 7'b0000001, "idle reads zero");
  end
  check(digits == 15, "all four anodes scanned");
  press(0);
  check(T0.state == 0, "invalid coin ignored");

  tb_sw = 4'b0110;
  tb_btn[0] = 1;
  #20 tb_btn[0] = 0;
  #160 check(T0.credit == 0, "bounce rejected");
  tb_btn[0] = 1;
  #500 tb_btn[0] = 0;
  #140 check(T0.credit == 5 && T0.price == 25, "held button adds once");
  press(1);
  check(tb_led[1] && !tb_led[0] && T0.credit == 5, "low credit");
  tb_sw = 4'b1110;
  press(0);
  check(T0.S0.left_bcd == 8'h30 && T0.S0.right_bcd == 8'h25, "BCD 3025");
  purchase(5);
  check(T0.D0.stock_c == 4 && T0.D0.stock_b == 5, "locked item C");

  tb_sw = 4'b1000;
  press(0);
  tb_sw = 4'b0100;
  press(0);
  purchase(0);
  check(T0.D0.stock_a == 4, "exact payment A");

  tb_sw = 4'b1111;
  press(0);
  tb_sw = 4'b0111;
  press(0);
  purchase(0);
  check(T0.D0.stock_d == 4, "exact payment D");

  for (i = 0; i < 5; i = i + 1)
  begin
    tb_sw = 4'b1101;
    press(0);
    purchase(5);
  end
  tb_sw = 4'b1101;
  press(0);
  press(1);
  check(tb_led[2] && T0.D0.stock_b == 0 && T0.credit == 25, "sold out B");
  press(2);
  check(T0.change == 25 && T0.credit == 0 && T0.S0.right_bcd == 8'h25,
        "full refund after failed purchase");
  #600;
  repeat (3) press(0);
  tb_sw = 4'b1000;
  repeat (2) press(0);
  check(T0.credit == 95, "credit reaches 95");
  press(0);
  check(T0.credit == 95, "reject totals over 99");
  press(2);
  check(T0.change == 95 && T0.credit == 0, "refund 95");
  #600;
  tb_sw = 4'b1100;
  press(0);
  press(1);
  press(3);
  check(tb_led == 0 && T0.credit == 0 && T0.change == 0, "reset in dispense");
  check({T0.D0.stock_a,T0.D0.stock_b,T0.D0.stock_c,T0.D0.stock_d}
        == 16'h5555, "restock all items");
  check(seen == 6'b111111, "all states visited");
  if (errors == 0)
    $display("PASS: %d checks, all six states", checks);
  else
    $display("FAIL: %d errors", errors);
  #50 $stop;
end
endmodule
