`timescale 1ns / 1ps
module tb_Debouncer();
reg tb_clk, tb_rst, tb_btn;
wire tb_pulse;
integer pulses, errors, checks;
reg [5:0] db_seen;
reg [2:0] pulse_seen;
parameter integer STABLE=8;
Debouncer #(.STABLE(STABLE[19:0])) B0(.clk_p(tb_clk), .rst(tb_rst),
                                .btn(tb_btn), .pulse(tb_pulse));
always #10 tb_clk=~tb_clk;

always@(posedge tb_clk)
begin
  if (!tb_rst)
  begin
    if (tb_pulse) pulses=pulses+1;
    db_seen[B0.Debounce1.SM_de_1.cs]=1'b1;
    pulse_seen[B0.L2P_1.cs]=1'b1;
  end
end

task check;
  input ok;
  begin
    checks=checks+1;
    if (ok !== 1'b1)
    begin
      errors=errors+1;
      $display("FAIL check %d at %t",checks,$time);
    end
  end
endtask

task drive;
  input value;
  input integer clocks;
  begin
    tb_btn=value;
    repeat(clocks) @(negedge tb_clk);
  end
endtask

initial
begin
  tb_clk=0; tb_rst=1; tb_btn=0;
  errors=0; checks=0; pulses=0; db_seen=0; pulse_seen=0;
  #40 tb_rst=0;
  drive(0,5);
  check(!tb_pulse && pulses==0);
  drive(1,STABLE-1);
  drive(0,5);
  check(!B0.db_btn && pulses==0);
  drive(1,1);
  drive(0,1);
  drive(1,STABLE+1);
  check(!B0.db_btn && pulses==0);
  drive(1,1);
  check(B0.db_btn && !tb_pulse);
  drive(1,1);
  check(tb_pulse);
  drive(1,1);
  check(!tb_pulse && pulses==1);
  drive(1,STABLE+10);
  check(pulses==1);
  drive(0,STABLE-1);
  drive(1,6);
  check(B0.db_btn && pulses==1);
  drive(0,STABLE+3);
  check(!B0.db_btn && pulses==1);
  drive(1,STABLE+5);
  check(pulses==2 && !tb_pulse);
  drive(0,STABLE+4);
  drive(1,4);
  #2 tb_rst=1;
  #2 check(!B0.db_btn && !tb_pulse);
  tb_btn=0;
  #16 tb_rst=0;
  drive(0,STABLE+5);
  check(pulses==2);
  check(db_seen==6'b111111 && pulse_seen==3'b111);
  if (errors==0)
    $display("PASS: Debouncer %d checks, STABLE=%d",checks,STABLE);
  else
    $display("FAIL: %d errors",errors);
  #50 $stop;
end
endmodule
