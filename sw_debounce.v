`timescale 1ns / 1ps
module sm_debounce(clk, rst_p, b_in, cnt, strt, db_out);
input clk, rst_p, b_in, cnt;
output strt, db_out;
localparam Idle=3'b000, High1=3'b001, High2=3'b010,
           High3=3'b011, Low1=3'b100, Low2=3'b101;
reg [2:0] cs, ns;
reg strt, db_out;

// CSL - Current state logic
always@(posedge clk or posedge rst_p)
begin
  if (rst_p)
    cs <= Idle;
  else
    cs <= ns;
end

// NSL - Next state logic. A bounce restarts qualification.
always@(*)
begin
  ns=cs;
  case(cs)
    Idle:  if (b_in) ns=High1;
    High1:
    begin
      if (b_in) ns=High2;
      else ns=Idle;
    end
    High2:
    begin
      if (!b_in) ns=Idle;
      else if (cnt) ns=High3;
    end
    High3: if (!b_in) ns=Low1;
    Low1:
    begin
      if (b_in) ns=High3;
      else ns=Low2;
    end
    Low2:
    begin
      if (b_in) ns=High3;
      else if (cnt) ns=Idle;
    end
    default: ns=Idle;
  endcase
end

// OPL - Moore outputs. Stay pressed while checking a possible release.
always@(cs)
begin
  strt=(cs==High1 || cs==Low1);
  db_out=(cs==High3 || cs==Low1 || cs==Low2);
end
endmodule
